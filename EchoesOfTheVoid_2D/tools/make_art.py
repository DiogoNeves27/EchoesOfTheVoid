"""Draws every image and the map layout. Standard library only:  python tools/make_art.py
Everything is seen from straight above. Sprites are drawn per direction from polygons (never rotated afterwards),
with rounded five-tone shading lit from the top left and a one pixel outline in a dark shade of the part it borders. 1 art pixel = 2 game units."""
import math
import os
import random
import re
import struct
import sys
import zlib

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
ART = os.path.join(ROOT, "assets", "art")


def rgb(h, a=255):
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def ramp(mid, light, dark):
    return (rgb(dark), rgb(mid), rgb(light))


OUTLINE = rgb("08090c")
# hue ownership: turquoise and amber are the Wanderer's, violet belongs to the void, red only warns
STEEL = ramp("8fa3b8", "dfe9f0", "4a5a78")
CAPE = ramp("1f8f9c", "4fd0d0", "145468")
BRONZE = ramp("b08048", "ecc070", "68442e")
AMBER = ramp("f0a83c", "ffe08a", "a85a24")
CYAN = ramp("4fe0ea", "d0ffff", "2090ac")
CHITIN = ramp("9060c0", "cc9cf0", "4e3078")
HIDE = ramp("c05c90", "f498c0", "6c2e5c")
VOID = ramp("8458dc", "bc98f8", "4c2c90")
GLOW = ramp("ee60f4", "ffccff", "942cac")
STONE = ramp("828c96", "bcc4c8", "4c5264")
GUN = ramp("4c586c", "8090a6", "2a3246")
BONE = ramp("dccca8", "fff4d8", "907c68")
MOSS = ramp("5a8a34", "9ac850", "2e5228")
LEG = ramp("4a2c66", "7a4c98", "2a1840")
DEEP = ramp("2c2244", "4c3e70", "1a1232")


class Img:
    def __init__(self, w, h, fill=(0, 0, 0, 0)):
        self.w, self.h = w, h
        self.p = bytearray(bytes(fill) * (w * h))
        self.parts, self.dots = [], []  # what the pens drew, until render()

    def get(self, x, y):
        if 0 <= x < self.w and 0 <= y < self.h:
            i = (y * self.w + x) * 4
            return tuple(self.p[i:i + 4])
        return (0, 0, 0, 0)

    def put(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h:
            i = (y * self.w + x) * 4
            if c[3] >= 255:
                self.p[i:i + 4] = bytes(c)
            elif c[3] > 0:
                a = c[3] / 255.0
                under = self.p[i + 3] / 255.0
                out = a + under * (1 - a)
                for k in range(3):
                    self.p[i + k] = int((c[k] * a + self.p[i + k] * under * (1 - a)) / out)
                self.p[i + 3] = int(out * 255)

    def rect(self, x, y, w, h, c):
        for yy in range(y, y + h):
            for xx in range(x, x + w):
                self.put(xx, yy, c)

    def blit(self, src, x, y):
        for yy in range(src.h):
            for xx in range(src.w):
                c = src.get(xx, yy)
                if c[3]:
                    self.put(x + xx, y + yy, c)

    def outline(self):
        """Renders the figure, then adds one pixel all round in a very dark shade of whatever it borders."""
        self.render()
        edge = []
        for y in range(self.h):
            for x in range(self.w):
                if self.p[(y * self.w + x) * 4 + 3] == 0:
                    near = [c for c in (self.get(x + 1, y), self.get(x - 1, y), self.get(x, y + 1), self.get(x, y - 1)) if c[3] == 255]
                    if near:
                        edge.append((x, y, tuple(int(OUTLINE[i] * 0.5 + near[0][i] * 0.17) for i in range(3)) + (255,)))
        for x, y, c in edge:
            self.put(x, y, c)

    def render(self):
        _render(self)
        for x, y, c in self.dots:
            self.put(x, y, c)
        self.parts, self.dots = [], []

    def save(self, name):
        raw = b"".join(b"\0" + bytes(self.p[y * self.w * 4:(y + 1) * self.w * 4]) for y in range(self.h))

        def chunk(tag, data):
            return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data))

        with open(os.path.join(ART, name + ".png"), "wb") as f:
            f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", self.w, self.h, 8, 6, 0, 0, 0))
                    + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def blend(a, b, k):
    return tuple(int(a[i] + (b[i] - a[i]) * k) for i in range(3)) + (255,)


K = 4  # each pixel is judged from K x K samples


def tones(r):
    """Five steps from a ramp: shadows lean to indigo, lights to cream. Five colours given are used as they are."""
    if len(r) == 5:
        return r
    return (blend(r[0], (16, 10, 44), 0.45), r[0], r[1], r[2], blend(r[2], (255, 246, 222), 0.55))


def _span_fill(img, own):
    """Paints every part into the sample grid, later parts on top; returns each part's middle, turn and radii."""
    wide, stats = img.w * K, []
    for index, (pts, *_rest) in enumerate(img.parts, 1):
        hi = [(x * K, y * K) for x, y in pts]
        n = sx = sy = sxx = syy = sxy = 0.0
        mark = bytes([index])
        for y in range(max(0, int(min(q[1] for q in hi))), min(img.h * K, int(max(q[1] for q in hi)) + 1)):
            cy, cuts = y + 0.5, []
            for (x0, y0), (x1, y1) in zip(hi, hi[1:] + hi[:1]):
                if (y0 > cy) != (y1 > cy):
                    cuts.append(x0 + (cy - y0) * (x1 - x0) / (y1 - y0))
            cuts.sort()
            for a, b in zip(cuts[::2], cuts[1::2]):
                a, b = max(0, round(a)), min(wide, round(b))
                c = b - a
                if c <= 0:
                    continue
                own[y * wide + a:y * wide + b] = mark * c
                m = (a + b) / 2
                n += c
                sx += c * m
                sy += c * cy
                sxx += c * m * m + c * c * c / 12
                syy += c * cy * cy
                sxy += c * m * cy
        if not n:
            stats.append(None)
            continue
        mx, my = sx / n, sy / n
        vx, vy, vxy = sxx / n - mx * mx, syy / n - my * my, sxy / n - mx * my
        turn = 0.5 * math.atan2(2 * vxy, vx - vy)
        spread = math.sqrt((vx - vy) ** 2 / 4 + vxy * vxy)
        stats.append((mx / K, my / K, math.cos(turn), math.sin(turn), 2 * math.sqrt((vx + vy) / 2 + spread) / K + 0.5,
                      2 * math.sqrt(max(0.0, (vx + vy) / 2 - spread)) / K + 0.5))
    return stats


def _render(img):
    own = bytearray(img.w * K * img.h * K)
    stats = _span_fill(img, own)
    wide, w, h = img.w * K, img.w, img.h
    blank = bytes(K)
    who = [0] * (w * h)
    for y in range(h):
        rows = [(y * K + j) * wide for j in range(K)]
        for x in range(w):
            got = b"".join(own[r + x * K:r + x * K + K] for r in rows)
            if got.count(0) * 2 >= K * K:
                continue
            best, top = 0, 0.0
            for i in set(got):
                if i:
                    score = got.count(i) * (1.7 if not img.parts[i - 1][2] else 1.0)  # small lit details survive the reduction
                    if score > top or (score == top and i > best):
                        best, top = i, score
            who[y * w + x] = best
    live = [(i % w, i // w) for i in range(w * h) if who[i]]
    if not live:
        return
    x0, x1 = min(q[0] for q in live), max(q[0] for q in live)
    y0, y1 = min(q[1] for q in live), max(q[1] for q in live)
    cx, cy, size = (x0 + x1) / 2, (y0 + y1) / 2, max(x1 - x0, y1 - y0, 4) / 2
    at = lambda x, y: who[y * w + x] if 0 <= x < w and 0 <= y < h else 0
    shades = [tones(q[1]) for q in img.parts]
    for x, y in live:
        i = at(x, y)
        _pts, r, edge, shade, flat = img.parts[i - 1]
        if not shade:
            img.put(x, y, shades[i - 1][2])
            continue
        whole = ((x - cx) * -0.46 + (y - cy) * -0.56) / size  # the figure is lit as one body first
        if flat or not stats[i - 1]:
            lit = 0.64 + 0.22 * whole
            if at(x - 1, y) != i or at(x, y - 1) != i:
                lit += 0.24
        else:
            mx, my, co, si, a, b = stats[i - 1]
            dx, dy = x + 0.5 - mx, y + 0.5 - my
            u, v = dx * co + dy * si, dy * co - dx * si
            nu, nv = u / (a * a), v / (b * b)
            nz = math.sqrt(max(0.0, 1 - u * nu - v * nv)) / b
            local = ((nu * co - nv * si) * -0.46 + (nu * si + nv * co) * -0.56 + nz * 0.69) / (math.hypot(nu, nv, nz) or 1)
            k = min(0.8, max(0.3, b / 9))  # then each part by its own roundness, the larger the more
            lit = local * k + 0.66 * (1 - k) + 0.32 * whole
        tone = 0 if lit < 0.12 else 1 if lit < 0.42 else 2 if lit < 0.76 else 3 if lit < 0.95 else 4
        if edge:
            for q in (at(x - 1, y - 1), at(x - 2, y - 2)):  # what lies on top throws a small shadow down and to the right
                if q > i and img.parts[q - 1][2] and img.parts[q - 1][1] is not r:
                    tone -= 1
                    break
            else:
                if (at(x + 1, y) != i or at(x, y + 1) != i) and tone > 1:
                    tone -= 1
        img.put(x, y, shades[i - 1][max(0, tone)])


class Pen:
    """Draws in a figure's own frame: +x is where it faces, +y its right hand side."""

    def __init__(self, img, cx, cy, angle, scale=1.0):
        self.img, self.cx, self.cy, self.s = img, cx, cy, scale
        self.co, self.si = math.cos(angle), math.sin(angle)

    def at(self, x, y):
        x, y = x * self.s, y * self.s
        return (self.cx + x * self.co - y * self.si, self.cy + x * self.si + y * self.co)

    def poly(self, pts, r, edge=True, shade=True, flat=False):
        self.img.parts.append(([self.at(x, y) for x, y in pts], r, edge, shade, flat))

    def oval(self, x, y, rx, ry, r, n=18, **k):
        self.poly([(x + math.cos(i * math.tau / n) * rx, y + math.sin(i * math.tau / n) * ry) for i in range(n)], r, **k)

    def limb(self, a, b, wa, wb, r, **k):
        dx, dy = b[0] - a[0], b[1] - a[1]
        d = math.hypot(dx, dy) or 1
        nx, ny = -dy / d, dx / d
        self.poly([(a[0] + nx * wa, a[1] + ny * wa), (b[0] + nx * wb, b[1] + ny * wb),
                   (b[0] - nx * wb, b[1] - ny * wb), (a[0] - nx * wa, a[1] - ny * wa)], r, **k)

    def dot(self, x, y, c):
        px, py = self.at(x, y)
        self.img.dots.append((int(px), int(py), c))


def sheet(name, size, frames, draw, scale=1.0):
    """Eight rows (east first, clockwise), one column per frame."""
    out = Img(size * frames, size * 8)
    for d in range(8):
        for f in range(frames):
            cell = Img(size, size)
            draw(Pen(cell, size / 2, size / 2, d * math.pi / 4, scale), f)
            cell.outline()
            out.blit(cell, f * size, d * size)
    out.save(name)


# ---- the hero's machines and shards ------------------------------------------------------------------------------------
def drone(p, f, crowned=False):
    """A brass wasp: spinning vanes, one lamp. Crowned, it carries blades of light."""
    r = 1.25 if crowned else 1.0
    for i in range(4):
        a = i * math.pi / 2 + math.pi / 4
        x, y = math.cos(a) * 7 * r, math.sin(a) * 7 * r
        p.limb((0, 0), (x, y), 1.6 * r, 1.2 * r, BRONZE)
        t = a + f * math.pi / 2
        p.limb((x - math.cos(t) * 3.6 * r, y - math.sin(t) * 3.6 * r), (x + math.cos(t) * 3.6 * r, y + math.sin(t) * 3.6 * r), 1.3, 1.3, STEEL)
    if crowned:
        for side in (-1, 1):
            p.poly([(13, side * 4), (2, side * 8), (-5, side * 5), (4, side * 4)], CYAN)
    p.poly([(7 * r, 0), (3 * r, -4.4 * r), (-5 * r, -3.4 * r), (-8 * r, 0), (-5 * r, 3.4 * r), (3 * r, 4.4 * r)], AMBER if crowned else BRONZE)
    p.oval(3 * r, 0, 2.6 * r, 2.6 * r, DEEP)
    p.oval(3.4 * r, 0, 1.6 * r, 1.6 * r, CYAN, edge=False)


def shard(p, f):
    s = 1.0 + 0.12 * f
    p.poly([(8.4 * s, 0), (1, 4), (-7.5, 0), (1, -4)], CYAN)
    p.poly([(8.4 * s, 0), (1, -4), (-7.5, 0)], (CYAN[1], CYAN[1], CYAN[0]), edge=False, shade=False)
    if f:
        p.oval(1, 0, 1.6, 1.6, AMBER, edge=False)


ACTORS = (("drone", 24, 2, drone), ("warden", 30, 2, lambda p, f: drone(p, f, True)), ("shard", 20, 2, shard))


# ---- icons: 24x24 ----------------------------------------------------------------------------------------------------
ICON_ORDER = ["arc", "glaive", "shards", "constellation", "nova", "singularity", "drone", "warden", "lance", "starfall",
              "bulwark", "vitality", "focus", "stride", "tempo", "surge", "hunger", "mote", "hearty", "sharp", "quick", "reach"]


def icon(name, p):
    def arc_(r, a0, a1, w, c):
        steps = 14
        for i in range(steps):
            a, b = a0 + (a1 - a0) * i / steps, a0 + (a1 - a0) * (i + 1) / steps
            p.limb((math.cos(a) * r, math.sin(a) * r), (math.cos(b) * r, math.sin(b) * r), w, w, c, edge=False, shade=False)

    def gem(x, y, sx, sy, c):
        p.poly([(x, y - sy), (x + sx, y), (x, y + sy), (x - sx, y)], c)

    def crystal(x, y, a, size, c):
        q = Pen(p.img, p.cx + x, p.cy + y, a)
        q.poly([(size, 0), (size * 0.25, size * 0.42), (-size * 0.8, 0), (size * 0.25, -size * 0.42)], c)
        q.poly([(size, 0), (size * 0.25, -size * 0.42), (-size * 0.8, 0)], (c[1], c[1], c[0]), edge=False, shade=False)

    if name == "arc":  # a blade of light and the cuts it leaves
        for d in (0, 1):
            p.limb((1 + d * 5, 7 - d), (7 + d * 2, 1 - d * 4), 0.4, 1.2, CYAN)
        p.limb((-3, 3), (7, -7), 2.4, 2.2, CYAN)
        p.limb((-3, 3), (6.4, -6.4), 1.0, 1.0, (rgb("ffffff"),) * 3, edge=False)
        p.limb((-9, 9), (-3.4, 3.4), 1.9, 1.9, STEEL)
        p.limb((-6.6, 6.6), (-5.2, 5.2), 1.9, 1.9, AMBER, edge=False)
    elif name == "glaive":
        for a in (0.4, 0.4 + math.pi):
            q = Pen(p.img, p.cx, p.cy, a)
            q.poly([(2, -3), (9, -6), (10, 1), (6, 7), (7, 0), (1, 3)], CYAN)
        p.limb((-6, -2), (6, 2), 1.6, 1.6, BRONZE)
        p.oval(0, 0, 3, 3, AMBER)
    elif name == "shards":
        crystal(-4, 3, -1.9, 8, CYAN)
        crystal(5, 5, -1.2, 6, CYAN)
        crystal(3, -4, -1.5, 7, CYAN)
    elif name == "constellation":
        for i in range(6):
            a = i * math.tau / 6
            crystal(math.cos(a) * 8, math.sin(a) * 8, a, 4, CYAN)
        gem(0, 0, 4, 5, AMBER)
    elif name == "nova":
        arc_(9.5, 0, math.tau, 0.9, CYAN)
        for i in range(8):
            a = i * math.tau / 8
            p.limb((0, 0), (math.cos(a) * 8, math.sin(a) * 8), 1.8, 0.5, AMBER, edge=False)
        p.oval(0, 0, 4, 4, AMBER)
    elif name == "singularity":
        arc_(8, -0.5, 2.2, 1.4, VOID)
        arc_(8, 2.7, 5.4, 1.4, VOID)
        p.oval(0, 0, 4.5, 4.5, DEEP)
        p.oval(0, 0, 2, 2, GLOW)
    elif name in ("drone", "warden"):
        drone(Pen(p.img, p.cx, p.cy, -math.pi / 2), 1, name == "warden")
    elif name in ("lance", "starfall"):
        q = Pen(p.img, p.cx, p.cy, -math.pi / 4)
        q.limb((-13, 0), (0, 0), 1.6, 1.6, BRONZE)
        q.poly([(14, 0), (4, -5), (-3, 0), (4, 5)], AMBER if name == "starfall" else CYAN)
        q.poly([(1, -6), (-2, 0), (1, 6), (-4, 0)], STEEL)
        if name == "starfall":
            gem(-6, -6, 3, 3, CYAN)
            gem(6, 6, 3, 3, CYAN)
    elif name == "bulwark":
        p.poly([(0, -9), (8, -5), (6, 4), (0, 9), (-6, 4), (-8, -5)], BRONZE)
        gem(0, 0, 3, 4, AMBER)
    elif name in ("vitality", "hearty"):
        c = AMBER if name == "vitality" else STEEL
        p.poly([(0, 9), (-8, 0), (-8, -5), (-4, -7), (0, -3), (4, -7), (8, -5), (8, 0)], c)
    elif name == "focus":
        p.poly([(-10, 0), (-4, -5), (4, -5), (10, 0), (4, 5), (-4, 5)], STEEL)
        p.oval(0, 0, 3.6, 3.6, CYAN)
        p.oval(0, 0, 1.4, 1.4, DEEP)
    elif name in ("stride", "quick"):  # a winged boot
        p.poly([(-3, -9), (4, -9), (4, 1), (10, 4), (10, 8), (-5, 8), (-5, 0)], BRONZE if name == "stride" else STEEL)
        p.limb((-5, 8.5), (10, 8.5), 1.0, 1.0, DEEP, edge=False)
        for i in range(3):
            p.limb((-3, -5 + i * 3), (-11 + i, -9 + i * 4), 1.7, 0.6, CYAN)
    elif name == "tempo":
        arc_(8, 0, math.tau, 1.2, STEEL)
        p.limb((0, 0), (0, -6), 1, 1, CYAN, edge=False)
        p.limb((0, 0), (4, 2), 1, 1, CYAN, edge=False)
    elif name == "surge":
        for i in range(8):
            a = i * math.tau / 8
            p.limb((0, 0), (math.cos(a) * (10 if i % 2 == 0 else 6), math.sin(a) * (10 if i % 2 == 0 else 6)), 1.6, 0.3, GLOW, edge=False)
        p.oval(0, 0, 3, 3, VOID)
    elif name in ("hunger", "reach"):
        arc_(7, 0.6, 5.7, 1.8, VOID if name == "hunger" else STEEL)
        gem(7, 0, 2.4, 3.4, AMBER)
    elif name == "sharp":
        gem(0, 0, 4, 10, GLOW)
    else:  # mote
        gem(0, 0, 3.6, 10, AMBER)
        gem(0, 0, 10, 3.6, AMBER)
        p.oval(0, 0, 2.4, 2.4, BONE, edge=False)


# ---- the capitals, figures and signs of the pixel font; the rest is in letters.py
FONT = """
.....|..#..|.#.#.|.#.#.|..#..|##...|.##..|..#..|...#.|.#...|.....|.....|.....|.....|.....|.....
.....|..#..|.#.#.|.#.#.|.####|##..#|#..#.|..#..|..#..|..#..|..#..|..#..|.....|.....|.....|....#
.....|..#..|.#.#.|#####|#.#..|...#.|#.#..|.....|.#...|...#.|#.#.#|..#..|.....|.....|.....|...#.
.....|..#..|.....|.#.#.|.###.|..#..|.#...|.....|.#...|...#.|.###.|#####|.....|#####|.....|..#..
.....|..#..|.....|#####|..#.#|.#...|#.#.#|.....|.#...|...#.|#.#.#|..#..|.##..|.....|.....|.#...
.....|.....|.....|.#.#.|####.|#..##|#..#.|.....|..#..|..#..|..#..|..#..|..#..|.....|.##..|#....
.....|..#..|.....|.#.#.|..#..|...##|.##.#|.....|...#.|.#...|.....|.....|.#...|.....|.##..|.....

.###.|..#..|.###.|####.|...#.|#####|..##.|#####|.###.|.###.|.....|.....|...#.|.....|.#...|.###.
#...#|.##..|#...#|....#|..##.|#....|.#...|....#|#...#|#...#|.##..|.##..|..#..|.....|..#..|#...#
#..##|..#..|....#|....#|.#.#.|####.|#....|...#.|#...#|#...#|.##..|.##..|.#...|#####|...#.|....#
#.#.#|..#..|...#.|.###.|#..#.|....#|####.|..#..|.###.|.####|.....|.....|#....|.....|....#|...#.
##..#|..#..|..#..|....#|#####|....#|#...#|.#...|#...#|....#|.##..|.##..|.#...|#####|...#.|..#..
#...#|..#..|.#...|....#|...#.|#...#|#...#|.#...|#...#|...#.|.##..|..#..|..#..|.....|..#..|.....
.###.|.###.|#####|####.|...#.|.###.|.###.|.#...|.###.|.##..|.....|.#...|...#.|.....|.#...|..#..

.###.|.###.|####.|.###.|###..|#####|#####|.###.|#...#|.###.|..###|#...#|#....|#...#|#...#|.###.
#...#|#...#|#...#|#...#|#..#.|#....|#....|#...#|#...#|..#..|...#.|#..#.|#....|##.##|#...#|#...#
#.###|#...#|#...#|#....|#...#|#....|#....|#....|#...#|..#..|...#.|#.#..|#....|#.#.#|##..#|#...#
#.#.#|#####|####.|#....|#...#|####.|####.|#.###|#####|..#..|...#.|##...|#....|#.#.#|#.#.#|#...#
#.###|#...#|#...#|#....|#...#|#....|#....|#...#|#...#|..#..|...#.|#.#..|#....|#...#|#..##|#...#
#....|#...#|#...#|#...#|#..#.|#....|#....|#...#|#...#|..#..|#..#.|#..#.|#....|#...#|#...#|#...#
.###.|#...#|####.|.###.|###..|#####|#....|.####|#...#|.###.|.##..|#...#|#####|#...#|#...#|.###.

####.|.###.|####.|.####|#####|#...#|#...#|#...#|#...#|#...#|#####|.###.|.....|.###.|..#..|.....
#...#|#...#|#...#|#....|..#..|#...#|#...#|#...#|#...#|#...#|....#|.#...|#....|...#.|.#.#.|.....
#...#|#...#|#...#|#....|..#..|#...#|#...#|#...#|.#.#.|.#.#.|...#.|.#...|.#...|...#.|#...#|.....
####.|#...#|####.|.###.|..#..|#...#|#...#|#.#.#|..#..|..#..|..#..|.#...|..#..|...#.|.....|.....
#....|#.#.#|#.#..|....#|..#..|#...#|#...#|#.#.#|.#.#.|..#..|.#...|.#...|...#.|...#.|.....|.....
#....|#..#.|#..#.|....#|..#..|#...#|.#.#.|#.#.#|#...#|..#..|#....|.#...|....#|...#.|.....|.....
#....|.##.#|#...#|####.|..#..|.###.|..#..|.#.#.|#...#|..#..|#####|.###.|.....|.###.|.....|#####
"""


# ---- ground: slabs, light and things set into the floor (the worlds themselves are in lands.py) ----------------------
def pave(img, area, pw, ph, look, rnd, growth=None, wear=0.12):
    """Lays slabs over an area: bevelled, some inlaid, some cracked, some gone. look: base, seam, light. growth: (noise, colour)
    creeps out of the joints wherever its noise runs high."""
    x0, y0, x1, y1 = area
    base, seam, light = look
    dark = blend(base, seam, 0.6)
    for row, py in enumerate(range(y0, y1, ph)):
        shift = pw // 2 if row % 2 else 0
        for px in range(x0 - shift, x1, pw):
            tone = blend(base, seam if rnd.random() < 0.5 else light, rnd.random() * wear)
            kind = rnd.random()
            up, down = blend(tone, light, 0.34), blend(tone, seam, 0.4)
            if kind < 0.05:  # gone: bare ground and pebbles
                tone = up = down = blend(base, seam, 0.55)
            for yy in range(max(py, y0), min(py + ph, y1)):
                for xx in range(max(px, x0), min(px + pw, x1)):
                    ex, ey = xx - px, yy - py
                    c = tone
                    if ex == 0 or ey == 0:
                        c = seam
                    elif ex == 1 or ey == 1:
                        c = up
                    elif ex == pw - 1 or ey == ph - 1:
                        c = down
                    elif kind > 0.95 and pw > 20:  # an inlaid slab
                        b = min(ex, ey, pw - ex, ph - ey)
                        c = down if b == 6 else up if b == 7 else tone
                    if growth:
                        near = min(ex, ey, pw - ex, ph - ey)
                        k = growth[0](xx, yy) + (0.2 if near < 2 else 0.12 if near < 4 else 0.03 if near < 7 else -0.06) + ((xx * 7 + yy * 13) % 5 - 2) * 0.012
                        if k > 0.84:
                            c = blend(growth[1], light, 0.18) if (xx * 5 + yy * 3) % 7 == 0 else growth[1]
                        elif k > 0.78:
                            c = blend(c, growth[1], 0.5)
                    img.put(xx, yy, c)
            if kind < 0.05:
                for _ in range(pw * ph // 60):
                    x, y = px + rnd.randrange(2, pw - 2), py + rnd.randrange(2, ph - 2)
                    if x0 <= x < x1 - 2 and y0 <= y < y1 - 2:
                        img.rect(x, y, 2, 1, up if rnd.random() < 0.4 else tone)
                        img.rect(x, y + 1, 2, 1, dark)
            elif kind < 0.15:  # cracked across
                x, y = px + rnd.randrange(3, pw - 3), py + 2
                while y < py + ph - 1:
                    if x0 <= x < x1 and y0 <= y < y1:
                        img.put(x, y, seam)
                        img.put(x + 1, y, up)
                    x += rnd.randrange(-1, 2)
                    y += 1


def pool(img, cx, cy, r, c, strength=0.5):
    """Lamplight on the ground, in four flat steps with a broken edge."""
    for y in range(int(cy - r), int(cy + r) + 1):
        for x in range(int(cx - r), int(cx + r) + 1):
            if 0 <= x < img.w and 0 <= y < img.h:
                k = 1 - math.hypot(x - cx, y - cy) / r + ((x * 3 + y * 5) % 4 - 1.5) * 0.02
                if k > 0:
                    img.put(x, y, blend(img.get(x, y), c, strength * (int(k * 4) + 1) / 5 * min(1.0, k * 4)))


def ring(img, cx, cy, r, wide, c, strength=1.0, squash=1.0, gaps=0):
    for y in range(int(cy - r - wide), int(cy + r + wide) + 1):
        for x in range(int(cx - r - wide), int(cx + r + wide) + 1):
            if abs(math.hypot(x - cx, (y - cy) / squash) - r) <= wide / 2 and 0 <= x < img.w and 0 <= y < img.h:
                if not gaps or int((math.atan2(y - cy, x - cx) / math.tau + 1) * gaps) % 2 == 0:
                    img.put(x, y, blend(img.get(x, y), c, strength))


def colossus(p):
    """A toppled guardian, worn down to an outline in the floor."""
    r = ramp("5c6a78", "8496a4", "3a4450")
    for side in (-1, 1):
        p.limb((-20, side * 12), (-78, side * 20), 12, 9, r)
        p.oval(-84, side * 21, 11, 9, r)
        p.limb((14, side * 26), (-12, side * 50), 9, 7, r)
        p.limb((-12, side * 50), (22, side * 62), 7, 6, r)
        p.oval(28, side * 64, 8, 8, r)
    p.poly([(30, -20), (30, 20), (4, 34), (-26, 18), (-26, -18), (4, -34)], r)
    p.oval(6, 0, 11, 11, BRONZE)
    p.oval(6, 0, 7, 7, DEEP)
    p.poly([(66, 0), (58, -15), (38, -13), (34, 0), (38, 13), (58, 15)], r)
    p.limb((52, -9), (52, 9), 2.4, 2.4, DEEP, edge=False)


def fissure(p):
    """A wound in the ground: jagged lips, violet light far down."""
    rnd = random.Random(4)
    top, low = [], []
    for i in range(23):
        x = -115 + i * 10.4
        w = 15 * (1 - (abs(x) / 118) ** 2) + 1
        y = math.sin(x / 31) * 17
        top.append((x + rnd.uniform(-3, 3), y - w * rnd.uniform(0.5, 1.2)))
        low.append((x + rnd.uniform(-3, 3), y + w * rnd.uniform(0.5, 1.2)))
        if i % 4 == 2:
            side = -1 if i % 8 == 2 else 1
            p.limb((x, y), (x + 16, y + side * (w + 24)), 5, 0.6, ramp("0c0818", "0c0818", "0c0818"), shade=False)
    mid = [((a[0] + b[0]) / 2, (a[1] + b[1]) / 2) for a, b in zip(top, low)]
    grow = lambda line, k: [(q[0] + (x - q[0]) * k, q[1] + (y - q[1]) * k) for (x, y), q in zip(line, mid)]
    for k, c in ((1.45, "3c2a5c"), (1.0, "0c0818"), (0.45, "5c36a0"), (0.18, "b48cf4")):
        p.poly(grow(top, k) + grow(low, k)[::-1], ramp(c, c, c), shade=False)


def prop(kind, w, h):
    """w x h is the solid footprint; the image adds a margin for the shadow and spikes."""
    m = 8
    img = Img(w + m * 2, h + m * 2)
    body = Img(w + m * 2, h + m * 2)
    p = Pen(body, m + w / 2, m + h / 2, 0.0)
    rnd = random.Random(len(kind) * 31)
    hw, hh = w / 2, h / 2
    box = lambda x0, y0, x1, y1, r, **k: p.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], r, flat=True, **k)
    ringed = lambda n, d, turn=0.0: [(math.cos(i * math.tau / n + turn) * d, math.sin(i * math.tau / n + turn) * d) for i in range(n)]
    if kind == "pillar":  # a fluted column seen end on, a brazier burning in its broken top
        for x, y in ringed(12, hw - 2.6):
            p.oval(x, y, 3.4, 3.4, STONE)
        p.oval(0, 0, hw - 2.5, hh - 2.5, STONE)
        p.oval(0, 0, hw - 5, hh - 5, BRONZE)
        p.oval(0, 0, hw - 7, hh - 7, DEEP)
        for i, (x, y) in enumerate(ringed(7, 5.4, 0.3)):
            p.oval(x, y, 2.6, 2.2, GUN if i % 2 else AMBER)
        p.oval(0, 0, 3.6, 3.6, AMBER)
        p.oval(-0.4, -0.4, 1.6, 1.6, BONE, edge=False)
    elif kind == "crystal":  # a cluster: long spikes outside, a bright heart
        p.oval(0, 0, hw, hh, DEEP)
        for a, d, s in ((0.3, 21, 5), (1.5, 18, 5), (2.6, 20, 5.5), (3.7, 21, 5), (4.8, 19, 5), (5.6, 17, 4.5), (0.9, 12, 5), (3.1, 12, 5), (5.2, 12, 5)):
            q = Pen(body, m + w / 2, m + h / 2, a)
            q.poly([(d, 0), (d * 0.45, s), (0, 0), (d * 0.45, -s)], VOID)
            q.poly([(d, 0), (d * 0.45, -s), (0, 0)], (VOID[1], VOID[1], VOID[0]), edge=False, shade=False)
        p.oval(0, 0, 3.4, 3.4, GLOW, edge=False)
    elif kind == "machine":  # a dead engine: twin coils, a cracked lamp, pipes round the edge
        box(-hw, -hh, hw, hh, GUN)
        for y in (-hh + 3.5, hh - 3.5):
            p.limb((-hw + 4, y), (hw - 4, y), 2.0, 2.0, BRONZE)
            for x in (-hw + 6, 0, hw - 6):
                box(x - 1.5, y - 3, x + 1.5, y + 3, STEEL)
        for x in (-hw + 13, hw - 13):
            p.oval(x, 0, 11, 11, STEEL)
            p.oval(x, 0, 8, 8, DEEP)
            for i in range(3):
                a = i * math.pi / 3 + x
                p.limb((x - math.cos(a) * 8, -math.sin(a) * 8), (x + math.cos(a) * 8, math.sin(a) * 8), 1.3, 1.3, BRONZE)
            p.oval(x, 0, 3, 3, STEEL)
        p.oval(0, 0, 6.5, 8.5, STEEL)
        p.oval(0, 0, 4.4, 6.4, CYAN)
        p.limb((-3, -4), (3, 3), 0.6, 0.6, DEEP, edge=False)
    elif kind == "shelf":  # a toppled case, some books still in it and some spilled across
        box(-hw, -hh, hw, hh, BRONZE)
        box(-hw + 3, -hh + 3, hw - 3, hh - 3, DEEP)
        x = -hw + 4
        while x < hw - 8:
            bw = rnd.randrange(4, 8)
            if rnd.random() < 0.8:
                c, drop = rnd.choice([CAPE, HIDE, GUN, BONE, VOID, MOSS]), rnd.randrange(0, 4)
                box(x, -hh + 4 + drop, x + bw, hh - 4, c)
                box(x + 1, -hh + 7 + drop, x + bw - 1, -hh + 8.4 + drop, AMBER, edge=False)
            x += bw + 1
        for x, t in ((-hw * 0.45, 0.5), (hw * 0.5, -0.6)):  # open pages
            q = Pen(body, m + w / 2 + x, m + h / 2, t)
            for side in (-1, 1):
                q.poly([(0, -5), (side * 7, -4), (side * 7, 5), (0, 4)], BONE)
    elif kind == "obelisk":  # a stepped plinth, bronze corners, a needle of light
        box(-hw, -hh, hw, hh, GUN)
        for x in (-hw + 3, hw - 3):
            for y in (-hh + 3, hh - 3):
                p.oval(x, y, 3, 3, BRONZE)
        box(-hw + 3, -hh + 3, hw - 3, hh - 3, STONE)
        d = hw - 5
        for tri, r in (([(-d, -d), (d, -d), (0, 0)], BONE), ([(-d, -d), (0, 0), (-d, d)], STONE), ([(d, -d), (d, d), (0, 0)], GUN), ([(-d, d), (0, 0), (d, d)], DEEP)):
            p.poly(tri, r, shade=False)
        for x, y in ((0, -6), (-6, 0), (6, 0), (0, 6)):
            p.oval(x, y, 1.1, 1.1, CYAN, edge=False)
        p.poly([(0, -4), (4, 0), (0, 4), (-4, 0)], CYAN)
    else:  # rubble: a fallen arch, its carved blocks still in a row
        p.oval(0, 0, hw - 2, hh - 1, GUN)
        for i in range(7):
            a = math.pi + (i + 0.5) * math.pi / 7
            q = Pen(body, m + w / 2 + math.cos(a) * (hw - 7), m + h / 2 + 7 + math.sin(a) * (hh + 1), a + rnd.uniform(-0.2, 0.2))
            q.poly([(5, -4.4), (5, 4.4), (-4, 3.4), (-4, -3.4)], STONE, flat=True)
            if i == 3:
                q.oval(0, 0, 2, 2, BRONZE)
        for x, y, r in ((-6, 6, 4.5), (4, 8, 5.4), (12, 4, 3.6), (-14, 8, 3.4), (1, 1, 3.4)):
            p.oval(x, y, r, r * 0.85, STONE, n=6)
        for x, y in ((-10, 3), (8, 2)):
            p.oval(x, y, 3, 2.4, MOSS)
    body.outline()
    for y in range(img.h):
        for x in range(img.w):
            if body.get(x, y)[3] == 255:
                img.put(x + 5, y + 5, (0, 0, 0, 130))
    img.blit(body, 0, 0)
    img.save("prop_" + kind)


def glows():
    for name, c, size in (("glow_cyan", (90, 220, 235), 64), ("glow_violet", (170, 100, 220), 96), ("glow_amber", (235, 165, 70), 96), ("glow_white", (150, 150, 150), 96),
                          ("vignette", (2, 3, 6), 640)):
        h = 360 if name == "vignette" else size
        img = Img(size, h)
        for y in range(h):
            for x in range(size):
                d = math.hypot((x - size / 2) / (size / 2), (y - h / 2) / (h / 2))
                k = max(0.0, d - 0.78) / 0.8 if name == "vignette" else max(0.0, 1 - d) ** 1.6
                if k > 0:
                    dither = ((x % 2) * 2 + (y % 2) * 3) % 4 / 4 - 0.375
                    a = int(min(1.0, k) * (190 if name == "vignette" else 120) / 16 + dither) * 16
                    if a > 0:
                        img.put(x, y, c + (min(a, 255),))
        img.save(name)


if __name__ == "__main__":
    os.makedirs(ART, exist_ok=True)
    import art_v2
    from concurrent.futures import ProcessPoolExecutor
    with ProcessPoolExecutor(min(10, os.cpu_count() or 1)) as pool:
        only = re.compile(sys.argv[1] if len(sys.argv) > 1 else "")  # some of it: python tools/make_art.py "part arms_"
        list(pool.map(art_v2.run, [job for job in art_v2.JOBS if only.search(job)]))
    print("art written to", os.path.abspath(ART))
