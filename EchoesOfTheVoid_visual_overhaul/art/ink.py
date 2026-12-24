"""Draws figures seen from straight above, one art pixel at a time. Standard library only.

A figure is a pile of parts, each with a height. Light comes from the top left of the screen whichever way the figure faces.
What the old engine lacked: every material has its own surface, parts throw shadows on what lies under them, limbs can bend,
and a second colour (rust, moss, frost) can grow over the first. Frame: +x is where it faces, +y its right hand."""
import math
import struct
import zlib

T = math.tau
LIGHT = (-0.50, -0.62, 0.605)


# ---- colour
def rgb(h):
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16))


def mix(a, b, k):
    return tuple(a[i] + (b[i] - a[i]) * k for i in range(3))


def lum(c):
    return (c[0] * 0.3 + c[1] * 0.59 + c[2] * 0.11) / 255


def ramp(hexa, shade, sun, hard=1.0):
    """Seven tones round one colour: shadows drift to the world's shade, lights to its sun."""
    m = rgb(hexa)
    low, high = rgb(shade), rgb(sun)
    down = [mix(tuple(v * f for v in m), low, k) for f, k in ((0.24, 0.40), (0.44, 0.30), (0.70, 0.16))]
    up = [mix(m, high, k * hard) for k in (0.26, 0.55, 0.86)]
    return [tuple(int(max(0, min(255, v))) for v in c) for c in down + [m] + up]


# ---- noise that stays with the figure
def hsh(x, y, s=0):
    n = (x * 374761393 + y * 668265263 + s * 144665) & 0xffffffff
    n = ((n ^ (n >> 13)) * 1274126177) & 0xffffffff
    return ((n ^ (n >> 16)) & 0xffff) / 65535


def noise(x, y, s=0):
    xi, yi = math.floor(x), math.floor(y)
    fx, fy = x - xi, y - yi
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    a = hsh(xi, yi, s) * (1 - fx) + hsh(xi + 1, yi, s) * fx
    b = hsh(xi, yi + 1, s) * (1 - fx) + hsh(xi + 1, yi + 1, s) * fx
    return a * (1 - fy) + b * fy


def cell(x, y, s=0):
    """How close to the border between two cells: 0 on it."""
    xi, yi = math.floor(x), math.floor(y)
    best = second = 9.0
    for j in (-1, 0, 1):
        for i in (-1, 0, 1):
            px, py = xi + i + hsh(xi + i, yi + j, s), yi + j + hsh(xi + i, yi + j, s + 7)
            d = math.hypot(px - x, py - y)
            if d < best:
                best, second = d, best
            elif d < second:
                second = d
    return second - best


# ---- surfaces: (along, across, seed) -> change of tone. along and across are in art pixels on the part itself
def _iron(u, v, s):
    k = (noise(u / 5, v / 5, s) - 0.5) * 0.16
    return k - (0.13 if hsh(math.floor(v), math.floor(u / 7), s) > 0.94 else 0)


def _stone(u, v, s):
    k = (noise(u / 3.2, v / 3.2, s) - 0.5) * 0.34
    return k - (0.24 if cell(u / 11, v / 11, s) < 0.055 else 0)


def _bone(u, v, s):
    k = (noise(u / 7, v / 1.6, s) - 0.5) * 0.24
    return k - (0.2 if hsh(math.floor(u / 2), math.floor(v / 2), s) > 0.95 else 0)


def _chitin(u, v, s):
    return -0.20 if (u % 7.0) < 1.1 else (0.07 if (u % 7.0) < 2.4 else 0) + (noise(u / 6, v / 6, s) - 0.5) * 0.08


def _hide(u, v, s):
    w = math.sin(u * 1.15 + noise(u / 4, v / 4, s) * 5)
    return (-0.12 if w > 0.72 else 0) + (noise(u / 4, v / 4, s + 3) - 0.5) * 0.22


def _fur(u, v, s):
    lane = math.floor(v / 1.5)
    return (hsh(lane, math.floor((u + hsh(lane, 1, s) * 6) / 5.0), s) - 0.5) * 0.42


def _scale(u, v, s):
    row = math.floor(u / 4.0)
    x, y = (u % 4.0) / 4.0, ((v + (row % 2) * 2.5) % 5.0) / 5.0 - 0.5
    return -0.22 if x < 0.75 * (2 * y) ** 2 + 0.06 else 0.10 * x


def _cloth(u, v, s):
    return math.sin(v * 0.95 + noise(u / 11, v / 6, s) * 5.0) * 0.17


def _flesh(u, v, s):
    return (noise(u / 4.5, v / 4.5, s) - 0.5) * 0.26 - (0.15 if cell(u / 9, v / 7, s) < 0.05 else 0)


def _wood(u, v, s):
    return (noise(u / 14, v / 1.3, s) - 0.5) * 0.44


def _wax(u, v, s):
    return (noise(u / 9, v / 3.0, s) - 0.5) * 0.18


def _paper(u, v, s):
    return -0.14 if (v % 3.0) < 1.0 and hsh(math.floor(u / 2), math.floor(v / 3), s) > 0.25 else 0.03


def _plain(u, v, s):
    return 0.0


def _feather(u, v, s):
    row = math.floor(u / 6.0)
    x, y = (u % 6.0) / 6.0, ((v + (row % 2) * 1.5) % 3.0) / 3.0 - 0.5
    return -0.2 if x < 0.5 * (2 * y) ** 2 or abs(y) > 0.42 else 0.09


def _moss(u, v, s):
    return (hsh(math.floor(u / 2), math.floor(v / 2), s) - 0.5) * 0.4


def _glass(u, v, s):
    return (hsh(math.floor((u + v * 0.6) / 8), math.floor((v - u * 0.35) / 8), s) - 0.5) * 0.42


# surface, contrast, shine (where the brightest tone starts), how much its upper edge catches light
KINDS = {"iron": (_iron, 1.08, 0.90, 0.17), "stone": (_stone, 0.86, 9, 0.10), "bone": (_bone, 0.95, 9, 0.09), "chitin": (_chitin, 1.18, 0.86, 0.09),
         "hide": (_hide, 0.92, 9, 0.0), "fur": (_fur, 0.80, 9, 0.0), "scale": (_scale, 1.0, 0.94, 0.0), "cloth": (_cloth, 0.86, 9, 0.05),
         "flesh": (_flesh, 0.95, 0.92, 0.0), "wood": (_wood, 0.88, 9, 0.10), "wax": (_wax, 0.76, 0.96, 0.05), "paper": (_paper, 0.70, 9, 0.12),
         "plain": (_plain, 0.95, 9, 0.05), "feather": (_feather, 0.95, 9, 0.0), "moss": (_moss, 0.75, 9, 0.0), "glass": (_glass, 1.25, 0.80, 0.24)}


class Mat:
    def __init__(self, kind, hexa, stain=None, much=0.36, size=7.0, seed=0):
        self.kind, self.hexa, self.stain, self.much, self.size, self.seed = kind, hexa, stain, much, size, seed
        self.surface, self.hard, self.shine, self.edge = KINDS[kind]


class Lit:
    """Something that gives light: drawn flat, brightest in the middle, and written to the light picture."""
    def __init__(self, hexa):
        self.hexa = hexa


class Pose:
    """What the figure is doing. t walk 0..1, w gathering itself 0..1, s striking 0..1, x broken open (later phases) 0..1."""
    def __init__(self, t=0.0, w=0.0, s=0.0, x=0.0):
        self.t, self.w, self.s, self.x = t, w, s, x

    def sway(self, i=0.0, by=1.0):
        return math.sin(T * (self.t + i)) * by


class Img:
    def __init__(self, w, h, fill=None):
        self.w, self.h = w, h
        self.p = bytearray(bytes(fill + (255,)) * (w * h)) if fill else bytearray(w * h * 4)

    def get(self, x, y):
        i = (y * self.w + x) * 4
        return tuple(self.p[i:i + 4])

    def put(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h:
            i = (y * self.w + x) * 4
            if len(c) == 3 or c[3] == 255:
                self.p[i:i + 4] = bytes((int(c[0]), int(c[1]), int(c[2]), 255))
            elif c[3]:
                a = c[3] / 255
                for k in range(3):
                    self.p[i + k] = int(self.p[i + k] * (1 - a) + c[k] * a)
                self.p[i + 3] = max(self.p[i + 3], c[3])

    def blit(self, o, x, y, k=1, flat=None):
        for j in range(o.h):
            for i in range(o.w):
                c = o.get(i, j)
                if c[3]:
                    c = c if flat is None else flat + (c[3],)
                    for b in range(k):
                        for a in range(k):
                            self.put(x + i * k + a, y + j * k + b, c)

    def save(self, path):
        raw = b"".join(b"\0" + bytes(self.p[y * self.w * 4:(y + 1) * self.w * 4]) for y in range(self.h))
        chunk = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
        with open(path, "wb") as f:
            f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", self.w, self.h, 8, 6, 0, 0, 0))
                    + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def load(path):
    b = open(path, "rb").read()
    w, h, depth, kind = struct.unpack(">IIBB", b[16:26])
    n, at, data, pal, clear = {6: 4, 2: 3, 3: 1, 0: 1}[kind], 8, b"", None, b""
    assert depth == 8, path
    while at < len(b):
        size, tag = struct.unpack(">I4s", b[at:at + 8])
        body = b[at + 8:at + 8 + size]
        if tag == b"IDAT":
            data += body
        elif tag == b"PLTE":
            pal = body
        elif tag == b"tRNS":
            clear = body
        at += 12 + size
    raw, out, prev = zlib.decompress(data), Img(w, h), bytearray(w * n)
    for y in range(h):
        f, row = raw[y * (w * n + 1)], bytearray(raw[y * (w * n + 1) + 1:(y + 1) * (w * n + 1)])
        for i in range(len(row)):
            a, u, c = row[i - n] if i >= n else 0, prev[i], prev[i - n] if i >= n else 0
            if f == 1:
                row[i] = (row[i] + a) & 255
            elif f == 2:
                row[i] = (row[i] + u) & 255
            elif f == 3:
                row[i] = (row[i] + (a + u) // 2) & 255
            elif f == 4:
                q = a + u - c
                da, du, dc = abs(q - a), abs(q - u), abs(q - c)
                row[i] = (row[i] + (a if da <= du and da <= dc else u if du <= dc else c)) & 255
        prev = row
        for x in range(w):
            i = (y * w + x) * 4
            if n == 4:
                out.p[i:i + 4] = row[x * 4:x * 4 + 4]
            elif n == 3:
                out.p[i:i + 4] = row[x * 3:x * 3 + 3] + b"\xff"
            elif pal:
                q = row[x]
                out.p[i:i + 4] = pal[q * 3:q * 3 + 3] + bytes([clear[q] if q < len(clear) else 255])
            else:
                out.p[i:i + 4] = bytes([row[x]] * 3 + [255])
    return out


def curve(pts, closed=False, step=5):
    """A smooth line through the points."""
    n, out = len(pts), []
    if n < 3:
        return [tuple(p) for p in pts]
    at = (lambda i: pts[i % n]) if closed else (lambda i: pts[max(0, min(n - 1, i))])
    for i in range(n if closed else n - 1):
        a, b, c, d = at(i - 1), at(i), at(i + 1), at(i + 2)
        for j in range(step):
            t = j / step
            out.append(tuple(0.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t
                                    + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t * t * t) for k in range(len(b))))
    if not closed:
        out.append(tuple(pts[-1]))
    return out


class Fig:
    def __init__(self, size, turn, shade="140c2c", sun="fff2d0"):
        self.n, self.c, self.turn = size, size / 2, turn
        self.co, self.si = math.cos(turn), math.sin(turn)
        self.shade, self.sun = shade, sun
        self.own, self.high = [0] * (size * size), [-99.0] * (size * size)
        self.face, self.parts, self.over = [None] * (size * size), [None], {}
        self.beam, self.ox, self.oy, self.oa, self.k = {}, 0.0, 0.0, 0.0, 1.0
        self.sx, self.sy, self.under = 0.0, 0.0, False
        self.bx, self.by = 0.0, 0.0  # where its middle was put, after everything else

    # ---- frames
    def at(self, x, y):
        if self.oa:
            x, y = x * math.cos(self.oa) - y * math.sin(self.oa), x * math.sin(self.oa) + y * math.cos(self.oa)
        x, y = (x + self.ox + self.sx) * self.k + self.bx, (y + self.oy + self.sy) * self.k + self.by
        return self.c + x * self.co - y * self.si, self.c + x * self.si + y * self.co

    def move(self, x=0.0, y=0.0, a=0.0):
        """Everything after this is drawn from here, turned by a. Call with nothing to go back."""
        self.ox, self.oy, self.oa = x, y, a
        return self

    def shift(self, x=0.0, y=0.0):
        """Everything after this stands aside by this much, move() included."""
        self.sx, self.sy = x, y

    def face_to(self, a):
        """Turns the whole creature, for what is drawn after this."""
        self.turn += a
        self.co, self.si = math.cos(self.turn), math.sin(self.turn)

    def _put(self, i, x, y, hi, nx, ny, nz, u, v):
        q = y * self.n + x
        if self.under and self.own[q]:
            return
        self.own[q], self.high[q], self.face[q] = i, hi, (nx, ny, nz, u, v)
        self.over.pop(q, None)
        self.beam.pop(q, None)

    def _new(self, mat, z, pts):
        """No height given: it lies on whatever is under it."""
        self.parts.append(mat)
        if z is None:
            z = 1.0
            for q in pts:
                x, y = self.at(q[0], q[1])
                if 0 <= x < self.n and 0 <= y < self.n:
                    z = max(z, self.high[int(y) * self.n + int(x)] + 0.6)
        return len(self.parts) - 1, z

    # ---- parts
    def tube(self, pts, wide, mat, z=None, round_=0.8, flat=1.0, smooth=True):
        """A limb, tail, neck or body: a line with a width at each point. flat < 1 presses it towards the ground."""
        if not isinstance(wide, (list, tuple)):
            wide = [wide] * len(pts)
        if len(wide) != len(pts):
            wide = [wide[0] + (wide[-1] - wide[0]) * i / (len(pts) - 1) for i in range(len(pts))]
        i, z = self._new(mat, z, pts)
        line = curve([(p[0], p[1], w) for p, w in zip(pts, wide)], step=6) if smooth else [(p[0], p[1], w) for p, w in zip(pts, wide)]
        seg = [self.at(x, y) + (max(0.72, w * self.k),) for x, y, w in line]
        got, length = {}, 0.0
        for a, b in zip(seg, seg[1:]):
            dx, dy = b[0] - a[0], b[1] - a[1]
            d = math.hypot(dx, dy)
            if d < 1e-6:
                continue
            r = max(a[2], b[2])
            for y in range(max(0, int(min(a[1], b[1]) - r)), min(self.n, int(max(a[1], b[1]) + r) + 2)):
                for x in range(max(0, int(min(a[0], b[0]) - r)), min(self.n, int(max(a[0], b[0]) + r) + 2)):
                    px, py = x + 0.5 - a[0], y + 0.5 - a[1]
                    t = max(0.0, min(1.0, (px * dx + py * dy) / (d * d)))
                    ex, ey, w = px - dx * t, py - dy * t, a[2] + (b[2] - a[2]) * t
                    s = math.hypot(ex, ey) / w
                    if s < 1 and (y * self.n + x not in got or s < got[y * self.n + x][0]):
                        side = (px * -dy + py * dx) / d
                        got[y * self.n + x] = (s, ex / w, ey / w, length + d * t, side, w)
            length += d
        for q, (s, nx, ny, u, v, w) in got.items():
            nz = math.sqrt(1 - s * s)
            f = 1 / math.sqrt(s * s * round_ * round_ * 1.0 + (nz * nz + 1 - round_ * round_ + 0.0001)) if round_ < 1 else 1
            self._put(i, q % self.n, q // self.n, z + w * nz * flat, nx * round_ * f, ny * round_ * f, max(0.0, nz) * f if round_ >= 1 else math.sqrt(max(0.0, 1 - (s * round_ * f) ** 2)), u, v)
        return self

    def oval(self, x, y, rx, ry, mat, z=None, a=0.0, high=0.6, round_=0.9):
        """A rounded body part."""
        i, z = self._new(mat, z, [(x, y)])
        cx, cy = self.at(x, y)
        rx, ry = rx * self.k, ry * self.k
        b = self.turn + self.oa + a
        co, si, r = math.cos(b), math.sin(b), max(rx, ry) + 1
        for yy in range(max(0, int(cy - r)), min(self.n, int(cy + r) + 1)):
            for xx in range(max(0, int(cx - r)), min(self.n, int(cx + r) + 1)):
                dx, dy = xx + 0.5 - cx, yy + 0.5 - cy
                u, v = dx * co + dy * si, dy * co - dx * si
                s = (u / rx) ** 2 + (v / ry) ** 2
                if s < 1:
                    m = min(rx, ry)
                    nu, nv, nz = u / rx * m / rx, v / ry * m / ry, math.sqrt(1 - s) + 1 - round_
                    d = math.sqrt(nu * nu + nv * nv + nz * nz)
                    self._put(i, xx, yy, z + m * high * math.sqrt(1 - s), (nu * co - nv * si) / d, (nu * si + nv * co) / d, nz / d, u + rx, v)
        return self

    def plate(self, pts, mat, z=None, bevel=2.0, smooth=False, puff=0.0, grain=0.0, tip=(0.0, 0.0)):
        """A slab with this outline. bevel: width of its sloped edge; puff: how far it swells to the middle, for bodies; tip: it leans."""
        i, z = self._new(mat, z, pts + [(sum(q[0] for q in pts) / len(pts), sum(q[1] for q in pts) / len(pts))])
        line = curve(pts, True) if smooth else pts
        pix = [self.at(x, y) for x, y in line]
        n, ed = self.n, list(zip(pix, pix[1:] + pix[:1]))
        deep, lo, hi = {}, max(0, int(min(q[1] for q in pix))), min(n, int(max(q[1] for q in pix)) + 2)
        for y in range(lo, hi):
            cy = y + 0.5
            cuts = sorted(a[0] + (cy - a[1]) * (b[0] - a[0]) / (b[1] - a[1]) for a, b in ed if (a[1] > cy) != (b[1] > cy))
            for a, b in zip(cuts[::2], cuts[1::2]):
                for x in range(max(0, math.ceil(a - 0.5)), min(n, math.ceil(b - 0.5))):
                    best = 1e9
                    for (ax, ay), (bx, by) in ed:
                        dx, dy = bx - ax, by - ay
                        px, py = x + 0.5 - ax, cy - ay
                        t = max(0.0, min(1.0, (px * dx + py * dy) / (dx * dx + dy * dy + 1e-9)))
                        best = min(best, (px - dx * t) ** 2 + (py - dy * t) ** 2)
                    deep[y * n + x] = math.sqrt(best)
        if not deep:
            return self
        most = max(deep.values())
        if puff:
            top = {q: math.sqrt(max(0.0, 1 - (1 - min(1.0, d / most)) ** 2)) * most * puff for q, d in deep.items()}
            for _ in range(2):  # takes the crease out of the middle line
                top = {q: sum(top.get(q + o, 0.0) for o in (0, 1, -1, n, -n, n + 1, n - 1, 1 - n, -1 - n)) / 9 for q in top}
        else:
            top = {q: min(d, bevel) for q, d in deep.items()}
        ga = self.turn + self.oa + grain
        co, si = math.cos(ga), math.sin(ga)
        mx, my = self.at(0, 0)
        tx, ty = tip[0] * self.co - tip[1] * self.si, tip[0] * self.si + tip[1] * self.co
        for q, h in top.items():
            gx, gy = (top.get(q + 1, 0.0) - top.get(q - 1, 0.0)) * 0.5, (top.get(q + n, 0.0) - top.get(q - n, 0.0)) * 0.5
            nx, ny = -gx * 1.1 + tx, -gy * 1.1 + ty
            d = math.sqrt(nx * nx + ny * ny + 1)
            x, y = q % n, q // n
            u, v = (x - mx) * co + (y - my) * si, (y - my) * co - (x - mx) * si
            self._put(i, x, y, z + h, nx / d, ny / d, 1 / d, u + 100, v + 100)
        return self

    # ---- drawn on top of what is there
    def _dots(self, pts, wide):
        out = []
        for a, b in zip(pts, pts[1:]) if len(pts) > 1 else [(pts[0], pts[0])]:
            a, b = self.at(*a), self.at(*b)
            n = max(1, int(max(abs(a[0] - b[0]), abs(a[1] - b[1])) + 0.5))
            for j in range(n + 1):
                x, y = a[0] + (b[0] - a[0]) * j / n, a[1] + (b[1] - a[1]) * j / n
                if wide <= 1:
                    out.append((math.floor(x), math.floor(y)))
                else:
                    r = wide / 2
                    for yy in range(math.floor(y - r + 0.5), math.floor(y + r + 0.5)):
                        for xx in range(math.floor(x - r + 0.5), math.floor(x + r + 0.5)):
                            out.append((xx, yy))
        return [q for q in dict.fromkeys(out) if 0 <= q[0] < self.n and 0 <= q[1] < self.n]

    def line(self, pts, how, wide=1, smooth=False):
        """how: a number shifts the tone of what is under it, a Lit glows, a colour is painted."""
        for x, y in self._dots(curve(pts) if smooth else pts, wide):
            q = y * self.n + x
            if self.own[q]:
                self.over[q] = how
                self.beam.pop(q, None)
        return self

    def seam(self, pts, smooth=False):
        """A groove: dark, with light on its far lip."""
        dots = self._dots(curve(pts) if smooth else pts, 1)
        mine = set(dots)
        for x, y in dots:
            if self.own[y * self.n + x]:
                self.over[y * self.n + x] = -0.34
        for x, y in dots:
            q = (y + 1) * self.n + x + 1
            if (x + 1, y + 1) not in mine and x + 1 < self.n and y + 1 < self.n and self.own[q]:
                self.over.setdefault(q, 0.15)
        return self

    def rivets(self, pts, how=0.34):
        for x, y in pts:
            for px, py in self._dots([(x, y)], 1):
                q = py * self.n + px
                if self.own[q]:
                    self.over[q] = how
                    if py + 1 < self.n and px + 1 < self.n and self.own[q + self.n + 1]:
                        self.over[q + self.n + 1] = -0.3
        return self

    def lamp(self, x, y, r, lit, ry=None):
        """A light set into the body: ring of dark, colour, pale heart."""
        cx, cy = self.at(x, y)
        ry = r if ry is None else ry
        b = self.turn + self.oa
        co, si, m = math.cos(b), math.sin(b), max(r, ry) + 2
        for yy in range(int(cy - m), int(cy + m) + 1):
            for xx in range(int(cx - m), int(cx + m) + 1):
                if 0 <= xx < self.n and 0 <= yy < self.n:
                    dx, dy = xx + 0.5 - cx, yy + 0.5 - cy
                    u, v = dx * co + dy * si, dy * co - dx * si
                    s = math.sqrt((u / r) ** 2 + (v / ry) ** 2)
                    q = yy * self.n + xx
                    if s < 1 + 1.0 / min(r, ry) and self.own[q]:
                        self.over[q] = -0.6 if s >= 1 else (lit, 6 if s < 0.42 else 4 if s < 0.78 else 3)
        return self

    def pit(self, pts, smooth=False, ink=-0.75):
        """A hole into the dark."""
        line = [self.at(*p) for p in (curve(pts, True) if smooth else pts)]
        ed = list(zip(line, line[1:] + line[:1]))
        for y in range(max(0, int(min(p[1] for p in line))), min(self.n, int(max(p[1] for p in line)) + 2)):
            cuts = sorted(a[0] + (y + 0.5 - a[1]) * (b[0] - a[0]) / (b[1] - a[1]) for a, b in ed if (a[1] > y + 0.5) != (b[1] > y + 0.5))
            for a, b in zip(cuts[::2], cuts[1::2]):
                for x in range(max(0, math.ceil(a - 0.5)), min(self.n, math.ceil(b - 0.5))):
                    q = y * self.n + x
                    if self.own[q]:
                        self.over[q], self.high[q] = ink, self.high[q] - 6
        return self

    # ---- damage
    def tear(self, pts, x=0.0, y=0.0, a=0.0, inside=None, keep=True):
        """Breaks off what is drawn within pts and lays it x, y further on, turned by a. inside: what shows where it was."""
        n, ragged = self.n, []
        for j, (p, q) in enumerate(zip(pts, pts[1:] + pts[:1])):
            m = max(1, int(math.hypot(q[0] - p[0], q[1] - p[1]) / 5))
            ragged += [(p[0] + (q[0] - p[0]) * k / m + (k * 7 + j * 3) % 5 * 0.7 - 1.4, p[1] + (q[1] - p[1]) * k / m + (k * 5 + j) % 5 * 0.7 - 1.4) for k in range(m)]
        line = [self.at(*q) for q in ragged]
        ed, piece = list(zip(line, line[1:] + line[:1])), {}
        for yy in range(max(0, int(min(q[1] for q in line))), min(n, int(max(q[1] for q in line)) + 2)):
            cuts = sorted(p[0] + (yy + 0.5 - p[1]) * (q[0] - p[0]) / (q[1] - p[1]) for p, q in ed if (p[1] > yy + 0.5) != (q[1] > yy + 0.5))
            for lo, hi in zip(cuts[::2], cuts[1::2]):
                for xx in range(max(0, math.ceil(lo - 0.5)), min(n, math.ceil(hi - 0.5))):
                    q = yy * n + xx
                    if self.own[q]:
                        piece[xx, yy] = self.own[q], self.high[q], self.face[q], self.over.pop(q, None)
        if not piece:
            return self
        if inside is not None:
            self.parts.append(inside)
        for (xx, yy), (_, h, f, _) in piece.items():
            q = yy * n + xx
            self.own[q], self.high[q], self.face[q] = (0, -99.0, None) if inside is None else (len(self.parts) - 1, h - 5, (0.0, 0.0, 1.0, f[3], f[4]))
        if not keep:
            return self
        cx, cy = sum(q[0] for q in piece) / len(piece), sum(q[1] for q in piece) / len(piece)
        (ax, ay), (bx, by) = self.at(0, 0), self.at(x, y)
        dx, dy, co, si = bx - ax, by - ay, math.cos(a), math.sin(a)
        r = max(math.hypot(q[0] - cx, q[1] - cy) for q in piece) + 2
        new = {}
        for yy in range(max(0, int(cy + dy - r)), min(n, int(cy + dy + r) + 1)):
            for xx in range(max(0, int(cx + dx - r)), min(n, int(cx + dx + r) + 1)):
                u, v = xx - cx - dx, yy - cy - dy
                got = piece.get((round(cx + u * co + v * si), round(cy + v * co - u * si)))
                if got and not (self.under and self.own[yy * n + xx]):
                    i, h, (nx, ny, nz, fu, fv), over = got
                    if i not in new:
                        self.parts.append(self.parts[i])
                        new[i] = len(self.parts) - 1
                    self._put(new[i], xx, yy, h + 2, nx * co - ny * si, nx * si + ny * co, nz, fu, fv)
                    if over is not None:
                        self.over[yy * n + xx] = over
        return self

    def gone(self, pts, inside=None):
        return self.tear(pts, inside=inside, keep=False)

    def crack(self, pts, glow=None, wide=3):
        """A break through the surface: dark, with a colour in it when something shows through."""
        way = [q for i, (a, b) in enumerate(zip(pts, pts[1:])) for q in (a, ((a[0] + b[0]) / 2 + (2.4 if i % 2 else -2.4), (a[1] + b[1]) / 2 + (-1.8 if i % 2 else 1.8)))] + [pts[-1]]
        self.line(way, -0.8, wide)
        return self if glow is None else self.line(way, glow, max(1, wide - 2))

    # ---- light
    def render(self, maps=False, outline=True):
        n, own, high, face = self.n, self.own, self.high, self.face
        ramps, tone = {}, {}
        live = [q for q in range(n * n) if own[q]]
        xs, ys = [q % n for q in live], [q // n for q in live]
        mid = ((min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, max(max(xs) - min(xs), max(ys) - min(ys), 8) / 2)

        def ramp_of(hexa, hard=1.0):
            if (hexa, hard) not in ramps:
                ramps[hexa, hard] = ramp(hexa, self.shade, self.sun, hard)
            return ramps[hexa, hard]

        for q in range(n * n):
            i = own[q]
            if not i or isinstance(self.parts[i], Lit):
                continue
            m, (nx, ny, nz, u, v), h = self.parts[i], face[q], high[q]
            x, y = q % n, q // n
            l = nx * LIGHT[0] + ny * LIGHT[1] + nz * LIGHT[2]
            whole = ((x - mid[0]) * -0.5 + (y - mid[1]) * -0.62) / mid[2]  # first lit as one body, so it reads from afar
            k = 0.57 + (l - 0.605) * 0.78 * m.hard + whole * 0.13 + m.surface(u, v, m.seed + i) * 0.78
            dark = 0.0
            for j in (1, 2, 3, 4, 6, 8, 11):  # does anything towards the light stand in the way
                xx, yy = x - round(j * 0.62), y - round(j * 0.78)
                if xx < 0 or yy < 0:
                    break
                o = yy * n + xx
                if own[o] and own[o] != i and high[o] > h + j * 0.85 + 0.8:
                    dark = 0.25
                    break
            k -= dark
            near = 0
            for o in (q + 1, q - 1, q + n, q - n, q + 2, q - 2, q + 2 * n, q - 2 * n):
                if 0 <= o < n * n and own[o] and own[o] != i and high[o] > h + 1.6:
                    near += 1
            k -= min(0.2, near * 0.06)
            for o in (q + 1, q - 1, q + n, q - n):  # the line between two parts belongs to the lower one
                if 0 <= o < n * n and own[o] and own[o] != i and high[o] > h + 0.9:
                    k = min(k - 0.12, 0.13)
                    break
            else:
                for o in (q - 1, q - n):
                    if 0 <= o < n * n and own[o] != i and (not own[o] or high[o] < h - 0.5):
                        k += m.edge if own[o] else m.edge + 0.12
                        break
            d = self.over.get(q)
            if isinstance(d, (int, float)):
                k += d
            t = int(max(0, min(5, k * 6)))
            if k > m.shine and l > 0.8:
                t = 6
            stain = m.stain and noise(u / m.size, v / m.size, m.seed + 31 + i) * 0.75 + noise(u / 2.2, v / 2.2, m.seed + 5) * 0.25 > 1 - m.much
            tone[q] = (i, t, bool(stain))
        clean = {}
        for q, (i, t, st) in tone.items():  # no single pixel of another tone unless it was put there
            if q in self.over:
                clean[q] = (i, t, st)
                continue
            around = [tone[o][1:] for o in (q + 1, q - 1, q + n, q - n) if o in tone and tone[o][0] == i]
            if len(around) >= 3 and (t, st) not in around:
                clean[q] = (i,) + max(set(around), key=around.count)
            else:
                clean[q] = (i, t, st)
        out, norm, shine = Img(n, n), Img(n, n), Img(n, n)
        for q in range(n * n):
            i = own[q]
            if not i:
                continue
            x, y, m, d = q % n, q // n, self.parts[i], self.over.get(q)
            nx, ny, nz = face[q][:3]
            norm.put(x, y, (128 + 127 * nx, 128 + 127 * ny, 128 + 127 * nz))
            if isinstance(d, tuple) and isinstance(d[0], Lit) or isinstance(d, Lit) or isinstance(m, Lit) and d is None:
                lit, t = d if isinstance(d, tuple) else (d or m, 5 if d or nz > 0.8 else 4 if nz > 0.45 else 3)
                c = ramp_of(lit.hexa)[t]
                shine.put(x, y, c)
            elif isinstance(d, str):
                c = rgb(d)
            elif isinstance(m, Lit):
                c = ramp_of(m.hexa)[max(0, min(6, int(3 + d * 6)))]
            else:
                i, t, st = clean[q]
                c = ramp_of(m.stain if st else m.hexa, 1.0 if m.shine < 9 else 0.8)[t]
            out.put(x, y, c)
        if outline:
            rim = []
            for q in range(n * n):
                if not own[q]:
                    x, y = q % n, q // n
                    for a, b in ((x, y - 1), (x - 1, y), (x + 1, y), (x, y + 1)):
                        if 0 <= a < n and 0 <= b < n and own[b * n + a]:
                            c = out.get(a, b)
                            rim.append((x, y, tuple(int(rgb(self.shade)[k] * 0.45 + c[k] * 0.13) for k in range(3))))
                            break
            for x, y, c in rim:
                out.put(x, y, c)
                norm.put(x, y, (128, 128, 255))
        return (out, norm, shine) if maps else out


# ---- things many figures need
def on(a, d, x=0.0, y=0.0):
    return (x + math.cos(a) * d, y + math.sin(a) * d)


def leg(p, root, a, l1, l2, bend, w, mat, foot=None, z=None, taper=0.55):
    """Two joints from root: out at angle a, then turned by bend. Returns where it ends."""
    k = on(a, l1, *root)
    e = on(a + bend, l2, *k)
    p.tube([root, k], [w, w * 0.8], mat, z, smooth=False)
    p.tube([k, e], [w * 0.85, w * taper], foot or mat, z, smooth=False)
    return e


def claws(p, at, a, n, long_, w, mat, spread=0.5, z=None, curl=0.3):
    for i in range(n):
        b = a + (i - (n - 1) / 2) * spread
        p.tube([at, on(b, long_ * 0.6, *at), on(b + curl * (1 if b >= a else -1) * 0.5, long_, *at)], [w, w * 0.8, 0.5], mat, z)


def hand(p, at, a, s, mat, n=4, open_=0.32, wide=None):
    """A palm and fingers seen from above; the thumb is on the inner side."""
    q = on(a, s * 0.35, *at)
    p.tube([at, on(a, s * 0.7, *at)], [s * 0.42, s * 0.5], mat, smooth=False)
    for i in range(n):
        b = a + (i - (n - 1) / 2) * open_
        r = on(a + math.pi / 2, (i - (n - 1) / 2) * s * 0.24, *on(a, s * 0.6, *at))
        p.tube([r, on(b, s * 0.45, *r), on(b * 0.8 + a * 0.2, s * 0.85, *r)], [wide or s * 0.15, (wide or s * 0.15) * 0.9, 0.7], mat)
    return q


def chain(p, pts, mat, r=1.6):
    """Links laid along a line."""
    line = curve(pts, step=8)
    far = 0.0
    for a, b in zip(line, line[1:]):
        far += math.hypot(b[0] - a[0], b[1] - a[1])
        if far > r * 2.3:
            far = 0.0
            p.oval(b[0], b[1], r * 1.3, r, mat, a=math.atan2(b[1] - a[1], b[0] - a[0]), high=0.3)


def rows(p, x0, y0, x1, y1, n, how=-0.3, long_=3.0):
    """Small marks along a line, square to it: tallies, stitches, teeth of a scale."""
    a = math.atan2(y1 - y0, x1 - x0) + math.pi / 2
    for i in range(n):
        k = i / max(1, n - 1)
        q = (x0 + (x1 - x0) * k, y0 + (y1 - y0) * k)
        p.line([on(a, -long_ / 2, *q), on(a, long_ / 2, *q)], how)


def show(paths_or_imgs, out, cols, k=3, cell_=None, back=(38, 40, 46)):
    """A quick sheet to look at."""
    ims = [load(p) if isinstance(p, str) else p for p in paths_or_imgs]
    w, h = cell_ or (max(i.w for i in ims), max(i.h for i in ims))
    s = Img(w * k * cols, h * k * math.ceil(len(ims) / cols), back)
    for j, im in enumerate(ims):
        s.blit(im, j % cols * w * k + (w - im.w) // 2 * k, j // cols * h * k + (h - im.h) // 2 * k, k)
    s.save(out)
