"""What the eight worlds are made of. For each: one or two whole grounds (1600 x 1200, they meet at the edges) and the pieces
set on them. The layouts are drawn up by scripts/atlas_tools.gd and put together by scripts/ground.gd. Run through make_art.py."""
import math
import os
import random
import re
from itertools import accumulate
from operator import add

import make_art as A
from make_art import Img, blend, ramp, rgb

GW, GH = 1600, 1200
with open(os.path.join(A.ROOT, "scripts", "atlas_tools.gd"), encoding="utf-8") as _f:
    _plan = _f.read()
# footprints in game units, read from where the game keeps them
SIZES = {k: (int(w), int(h)) for k, w, h in re.findall(r'"(\w+)": Vector2\((\d+), (\d+)\)', _plan[_plan.index("const PROPS"):_plan.index("const ROOFS")])}
ROOFS = {k: [(int(w), int(h)) for w, h in re.findall(r"Vector2\((\d+), (\d+)\)", v)] for k, v in re.findall(r'\t"(\w+)": \[(Vector2.*)\],', _plan[_plan.index("const ROOFS"):])}

# ---- painting --------------------------------------------------------------------------------------------------------
BAYER = (0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5)
FULL, LEFT = int.from_bytes(b"\1" * GW, "big"), 1 << (8 * (GW - 1))


def field(seed, cell):
    """Smooth random values from 0 to 1 for the whole picture, about one hill per `cell` pixels."""
    rnd = random.Random(seed)
    nx, ny = max(2, round(GW / cell)), max(2, round(GH / cell))
    grid = [[rnd.random() for _ in range(nx)] for _ in range(ny)]
    grid = [r + r[:1] for r in grid + grid[:1]]  # the far edge meets the near one, so the picture can be slid round
    ease = lambda v: v * v * (3 - 2 * v)
    where = [(x * nx // GW, ease(x * nx % GW / GW)) for x in range(GW)]
    out = []
    for y in range(GH):
        k, j = ease(y * ny % GH / GH), y * ny // GH
        line = [a + (b - a) * k for a, b in zip(grid[j], grid[j + 1])]
        out.append([line[i] + (line[i + 1] - line[i]) * f for i, f in where])
    return out


def mixed(a, b, k):
    return [[p * (1 - k) + q * k for p, q in zip(r, s)] for r, s in zip(a, b)]


def relief(rows, gain, level=0.5, base=0.0, step=2):
    """Heights turned into light from the upper left."""
    out = []
    for y, row in enumerate(rows):
        up = rows[y - step]
        out.append([level + (v - up[x - step]) * gain + base * v for x, v in enumerate(row)])
    return out


def runs(row):
    x = row.find(1)
    while x >= 0:
        end = row.find(0, x)
        end = GW if end < 0 else end
        yield x, end
        x = row.find(1, end)


def lay(img, rows, tones, where=None, grain=0.35):
    """Paints values 0-1 as a few flat tones, broken up only where two meet."""
    n, pal = len(tones), [bytes(c) for c in tones]
    for y in range(GH):
        spans = [(0, GW)] if where is None else list(runs(where[y]))
        if not spans:
            continue
        d = [(BAYER[(y & 3) * 4 + i] / 16 - 0.47) * grain for i in range(4)]
        row = rows[y]
        for a, b in spans:
            img.p[(y * GW + a) * 4:(y * GW + b) * 4] = b"".join([pal[max(0, min(n - 1, int(row[x] * n + d[x & 3])))] for x in range(a, b)])


def box(img, x, y, w, h, c):
    x0, x1 = max(0, x), min(img.w, x + w)
    if x1 > x0:
        line = bytes(c) * (x1 - x0)
        for yy in range(max(0, y), min(img.h, y + h)):
            img.p[(yy * img.w + x0) * 4:(yy * img.w + x1) * 4] = line


def tint(img, x, y, c, k):
    if 0 <= x < img.w and 0 <= y < img.h:
        img.put(x, y, blend(img.get(x, y), c, k))


def mask(rects):
    out = [bytearray(GW) for _ in range(GH)]
    for x, y, w, h in rects:
        for yy in range(y // 2, min(GH, (y + h) // 2)):
            out[yy][x // 2:(x + w) // 2] = b"\1" * (w // 2)
    return out


def shape(test):
    """A mask from a test in picture pixels."""
    return [bytearray(1 if test(x, y) else 0 for x in range(GW)) for y in range(GH)]


def invert(m):
    return [bytearray((FULL ^ int.from_bytes(r, "big")).to_bytes(GW, "big")) for r in m]


def depth(m, n):
    """How far inside the mask each point is, counted up to n. The edge of the picture is not an edge."""
    rows = [int.from_bytes(r, "big") for r in m]
    total = rows[:]
    for step in range(n - 1):
        side = [r & ((r >> 8) | LEFT) & (((r << 8) & (FULL * 255)) | 1) for r in rows]
        if step % 2:  # every other step also looks across the corners, which keeps the contours round
            rows = [side[y] & side[max(0, y - 1)] & side[min(GH - 1, y + 1)] for y in range(GH)]
        else:
            rows = [side[y] & rows[max(0, y - 1)] & rows[min(GH - 1, y + 1)] for y in range(GH)]
        total = list(map(add, total, rows))
    return [t.to_bytes(GW, "big") for t in total]


def shade(img, m, reach, c, k):
    """What stands tall throws a shadow down and to the right."""
    rows = [int.from_bytes(r, "big") for r in m]
    for y in range(GH):
        cast = 0
        for s in range(1, reach + 1):
            if y >= s:
                cast |= rows[y - s] >> (8 * s)
        cast &= FULL ^ rows[y]
        if cast:
            for a, b in runs(cast.to_bytes(GW, "big")):
                for x in range(a, b):
                    img.put(x, y, tuple(c[:3]) + (k,))


def rim(img, m, light, dark, wide=2):
    """A lit upper left edge and a dark lower right one. Swap the two colours for something sunken."""
    for y in range(GH):
        up, dn = m[max(0, y - wide)], m[min(GH - 1, y + wide)]
        row = m[y]
        for a, b in runs(row):
            for x in range(a, b):
                if not up[x] or (x >= wide and not row[x - wide]):
                    img.put(x, y, light)
                elif not dn[x] or (x < GW - wide and not row[x + wide]):
                    img.put(x, y, dark)


def pal(*c):
    return [rgb(v) for v in c]


def water(over, m, tones, foam, seed, stretch=26):
    """Sunken water: bands of swell, a pale line along the shore, shadow under the near bank."""
    swell, chop = field(seed, stretch), field(seed + 1, 9)
    d = depth(m, 12)
    rows = [[0.44 + math.sin(y * 0.16 + a * 13) * 0.17 + (b - 0.5) * 0.35 + max(0, 7 - v) * 0.045 for a, b, v in zip(p, q, r)] for y, (p, q, r) in enumerate(zip(swell, chop, d))]
    lay(over, rows, tones, m, 0.3)
    for y in range(GH):
        for a, b in runs(m[y]):
            for x in range(a, b):
                if d[y][x] in (4, 5) and chop[y][x] > 0.42:
                    over.put(x, y, foam)
    rim(over, m, blend(tones[0], rgb("04060a"), 0.6), blend(tones[-1], foam, 0.4), 2)


def bank(img, m, reach, c, k):
    """What lies below lights the ground around it."""
    out = invert(m)
    d = depth(out, reach + 1)
    for y in range(GH):
        for a, b in runs(out[y]):
            row = d[y]
            for x in range(a, b):
                if row[x] <= reach:
                    tint(img, x, y, c, k * (1 - row[x] // 4 * 4 / (reach + 1)))


def plates(img, area, pw, ph, tones, rnd, light, seam, rivets=True):
    """Metal deck: plates with a lit edge, some grated, some patched."""
    x0, y0, x1, y1 = area
    for y in range(y0, y1, ph):
        for x in range(x0, x1, pw):
            c = rnd.choice(tones)
            w, h = min(pw, x1 - x), min(ph, y1 - y)
            box(img, x, y, w, h, seam)
            box(img, x + 1, y + 1, w - 1, h - 1, blend(c, light, 0.22))
            box(img, x + 2, y + 2, w - 3, h - 3, c)
            kind = rnd.random()
            if kind < 0.07 and w > 12 and h > 12:  # a grate
                for k in range(4, h - 4, 3):
                    box(img, x + 4, y + k, w - 8, 1, seam)
            elif kind < 0.12 and w > 16 and h > 12:  # a hatch
                box(img, x + 5, y + 4, w - 10, h - 8, blend(c, light, 0.16))
                box(img, x + 6, y + 5, w - 12, h - 10, blend(c, seam, 0.35))
            elif rivets:
                for a, b in ((3, 3), (w - 4, 3), (3, h - 4), (w - 4, h - 4)):
                    box(img, x + a, y + b, 1, 1, blend(c, light, 0.4))


def scratches(img, n, length, c, seed, bend=0.9, lit=None):
    rnd = random.Random(seed)
    for _ in range(n):
        x, y, a = rnd.randrange(GW), rnd.randrange(GH), rnd.random() * math.tau
        for _ in range(rnd.randrange(*length)):
            a += (rnd.random() - 0.5) * bend
            x += math.cos(a)
            y += math.sin(a)
            if lit:
                tint(img, int(x), int(y) + 1, lit, 0.3)
            img.put(int(x), int(y), c)


def fan(over, cx, cy, r, body, dark, light):
    for y in range(-r, r + 1):
        for x in range(-r, r + 1):
            d = math.hypot(x, y)
            if d <= r:
                blade = int((math.atan2(y, x) / math.tau + 1) * 10 + d * 0.12) % 2
                over.put(cx + x, cy + y, light if d > r - 1 and x + y < 0 else dark if d > r - 2 or blade and d > 2 else body)


def dome(over, cx, cy, r, tones, ribs=0, crown=None):
    """A round roof."""
    for y in range(-r, r + 1):
        for x in range(-r, r + 1):
            d = math.hypot(x, y)
            if d > r:
                continue
            v = 0.62 - (x * 0.5 + y * 0.6) / r * 0.42 - (d / r) ** 6 * 0.3
            if ribs and d > r * 0.3 and abs(math.sin(math.atan2(y, x) * ribs / 2)) < 1.6 / d * ribs / 2:
                v -= 0.18
            if abs(d - r * 0.72) < 1:
                v -= 0.15
            over.put(cx + x, cy + y, tones[max(0, min(len(tones) - 1, int(v * len(tones) + (BAYER[(y & 3) * 4 + (x & 3)] / 16 - 0.5) * 0.4)))])
    if crown:
        k = max(4, r // 5)
        for y in range(-k, k + 1):
            for x in range(-k, k + 1):
                d = math.hypot(x, y)
                if d <= k:
                    over.put(cx + x, cy + y, crown[0] if d > k - 2 else crown[2] if x + y < -k * 0.5 else crown[1])


NEON = pal("38d8e8", "b060f0", "f0b048", "58e0a0")


def roof(over, r, rnd, look, accent=None):
    """The top of a building: a parapet, then bays with machinery, skylights, a landing pad or solar panels."""
    x, y, w, h = [v // 2 for v in r]
    body, seam, light, dark = look
    box(over, x, y, w, h, light)
    box(over, x + 2, y + 2, w - 2, h - 2, dark)
    box(over, x + 2, y + 2, w - 4, h - 4, seam)
    box(over, x + 4, y + 4, w - 7, h - 7, body)
    for k in range(y + 14, y + h - 6, 12):
        box(over, x + 5, k, w - 10, 1, blend(body, seam, 0.45))
    wide = w >= h
    long_ = w if wide else h
    n = max(1, round(long_ / 62))
    pads = 0
    for i in range(n):
        a, b = 6 + (long_ - 12) * i // n, 6 + (long_ - 12) * (i + 1) // n
        bx, by, bw, bh = (x + a, y + 6, b - a, h - 12) if wide else (x + 6, y + a, w - 12, b - a)
        if i:
            box(over, *((bx - 1, by, 1, bh) if wide else (bx, by - 1, bw, 1)), seam)
        kind = rnd.choice(("pad", "sky", "vents", "solar", "tower")) if min(bw, bh) > 34 else rnd.choice(("vents", "duct"))
        if kind == "pad" and pads:
            kind = "vents"
        cx, cy = bx + bw // 2, by + bh // 2
        if kind == "pad":
            pads = 1
            q = min(bw, bh) // 2 - 4
            for yy in range(-q, q + 1):
                for xx in range(-q, q + 1):
                    d = math.hypot(xx, yy)
                    if d <= q:
                        mark = q - 5 <= d <= q - 3 or (abs(abs(xx) - yy * 0.6 - 4) < 2 and abs(yy) < q * 0.42)
                        over.put(cx + xx, cy + yy, blend(accent or light, body, 0.25) if mark else blend(body, dark, 0.5))
            for k in range(8):
                box(over, int(cx + math.cos(k * math.pi / 4) * q), int(cy + math.sin(k * math.pi / 4) * q), 2, 2, accent or light)
        elif kind == "sky":  # lit from the rooms below
            box(over, bx + 5, by + 5, bw - 10, bh - 10, dark)
            for yy in range(by + 7, by + bh - 10, 7):
                for xx in range(bx + 7, bx + bw - 10, 9):
                    box(over, xx, yy, 7, 5, rgb(rnd.choice(("c89a50", "8a6c40", "3a4a5a", "2a3644", "e8c070", "2a3644"))))
                    box(over, xx, yy, 7, 1, blend(light, body, 0.4))
        elif kind == "solar":
            for yy in range(by + 5, by + bh - 14, 16):
                box(over, bx + 7, yy + 2, bw - 10, 12, dark)
                box(over, bx + 5, yy, bw - 10, 12, rgb("1c3a64"))
                for xx in range(bx + 5, bx + bw - 6, 6):
                    box(over, xx, yy, 1, 12, rgb("3a6490"))
                box(over, bx + 5, yy, bw - 10, 1, rgb("7aa8d0"))
                box(over, bx + 5, yy + 6, bw - 10, 1, rgb("3a6490"))
        elif kind == "tower":  # a mast on its plinth, with stays
            q = min(bw, bh) // 2 - 6
            for k in range(4):
                for d in range(6, q):
                    over.put(int(cx + math.cos(k * math.pi / 2 + 0.78) * d), int(cy + math.sin(k * math.pi / 2 + 0.78) * d), light if k in (1, 2) else dark)
            box(over, cx - 9, cy - 9, 20, 20, dark)
            box(over, cx - 10, cy - 10, 19, 19, blend(body, light, 0.45))
            box(over, cx - 7, cy - 7, 13, 13, body)
            box(over, cx - 3, cy - 3, 6, 6, accent or light)
            box(over, cx - 1, cy - 1, 2, 2, rgb("ffffff"))
        else:
            for k in range(rnd.randrange(2, 5)):
                ww, hh = rnd.randrange(12, 23), rnd.randrange(10, 19)
                if bw - ww < 8 or bh - hh < 8:
                    ww, hh = min(ww, bw - 6), min(hh, bh - 4)
                vx, vy = bx + 2 + rnd.randrange(max(1, bw - ww - 4)), by + 1 + rnd.randrange(max(1, bh - hh - 3))
                box(over, vx + 2, vy + 3, ww, hh, dark)
                box(over, vx, vy, ww, hh, blend(body, light, 0.4))
                box(over, vx + 1, vy + 1, ww - 2, hh - 2, blend(body, light, 0.18))
                if min(ww, hh) > 9:
                    fan(over, vx + ww // 2, vy + hh // 2, min(ww, hh) // 2 - 2, blend(body, light, 0.25), dark, light)
    if accent:  # a tube of light along two sides
        for k in range(x + 8, x + w - 8):
            if (k // 26) % 4:
                over.put(k, y + 3, accent)
                over.put(k, y + 4, blend(accent, body, 0.55))
        for k in range(y + 8, y + h - 8):
            if (k // 26) % 4:
                over.put(x + w - 4, k, accent)
                over.put(x + w - 5, k, blend(accent, body, 0.55))


def pipe(over, r, metal, brass, hot):
    """A main with flanges, seen from above."""
    x, y, w, h = [v // 2 for v in r]
    wide = w >= h
    long_, thick = (w, h) if wide else (h, w)
    tones = [metal[2], metal[0], metal[1], metal[0], metal[2]]
    for t in range(thick):
        half = thick // 2
        k = t % half / half
        c = tones[min(4, int(k * 5))] if t % half else rgb("0c0a10")
        box(over, *((x, y + t, w, 1) if wide else (x + t, y, 1, h)), c)
    for s in list(range(4, long_ - 6, 34)) + [long_ - 8]:
        for t in range(0, thick):
            box(over, *((x + s, y + t, 6, 1) if wide else (x + t, y + s, 1, 6)), blend(brass[0], brass[1] if t < thick // 3 else brass[2], 0.6))
        box(over, *((x + s + 5, y, 1, h) if wide else (x, y + s + 5, w, 1)), rgb("1a1014"))
    for s in range(24, long_ - 10, 68):
        box(over, *((x + s, y + thick // 2 - 2, 5, 4) if wide else (x + thick // 2 - 2, y + s, 4, 5)), hot)


def oval(x, y, cx, cy, rx, ry):
    return ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 < 1


# ---- pieces ----------------------------------------------------------------------------------------------------------
def cut(name, size, draw, strength=1.0, rings=()):
    """Something large set into the ground, on its own see-through picture. No outline or shadow, so it never reads as an obstacle.
    rings: (radius, width, colour, strength, gaps)."""
    img = Img(size, size)
    for r, wide, c, k, gaps in rings:
        for y in range(size):
            for x in range(size):
                dx, dy = x - size / 2, y - size / 2
                if abs(math.hypot(dx, dy) - r) <= wide / 2 and (not gaps or int((math.atan2(dy, dx) / math.tau + 1) * gaps) % 2 == 0):
                    img.put(x, y, c[:3] + (int(k * 255),))
    if draw:
        cell = Img(size, size)
        draw(A.Pen(cell, size / 2, size / 2, 0.0))
        cell.parts = [(pts, r, False, shade_, True) for pts, r, _edge, shade_, _flat in cell.parts]
        cell.render()
        for i in range(0, len(cell.p), 4):
            if cell.p[i + 3]:
                img.p[i:i + 4] = bytes(cell.p[i:i + 3]) + bytes((int(255 * strength),))
    img.save(name)


def sets_common():
    lamp = Img(180, 180)  # lamplight in four flat steps, coloured when it is drawn
    for y in range(180):
        for x in range(180):
            k = 1 - math.hypot(x - 90, y - 90) / 90 + ((x * 3 + y * 5) % 4 - 1.5) * 0.02
            if k > 0:
                lamp.put(x, y, (255, 255, 255, int(255 * (int(k * 4) + 1) / 5 * min(1.0, k * 4))))
    lamp.save("set_pool")
    rnd = random.Random(8)
    for r in (50, 60):
        img = Img(r * 2 + 8, r * 2 + 8)
        for _ in range(r * r // 3):
            a, d, s = rnd.random() * math.tau, r * math.sqrt(rnd.random()), rnd.randrange(1, 4)
            img.rect(int(r + 4 + math.cos(a) * d), int(r + 4 + math.sin(a) * d), s, s, (136, 170, 50, rnd.randrange(50, 120)))
        img.save("set_spore_%d" % (r * 2))


def strip(name, tones_, joint, lit, every, seed, extra=None):
    """Masonry seen from above, long enough to cut any wall from: one lying, one standing."""
    long_ = 400
    grain = field(seed, 14)
    rnd = random.Random(seed)
    for wide in (True, False):
        img = Img(long_ if wide else 20, 20 if wide else long_)
        at = (lambda a, b: (a, b)) if wide else (lambda a, b: (b, a))
        for a in range(long_):
            for b in range(20):
                x, y = at(a, b)
                v = 0.5 + (grain[y + 40][x + 40] - grain[y + 38][x + 38]) * 1.8
                img.put(x, y, tones_[max(0, min(len(tones_) - 1, int(v * len(tones_))))])
        for a in range(0, long_, every):
            for b in range(20):
                img.put(*at(a, b), joint)
                img.put(*at(a + 1, b), lit)
        if extra:
            extra(img, at, long_, rnd)
        for a in range(long_):
            for t in range(2):
                img.put(*at(a, t), lit)
                img.put(*at(a, 19 - t), joint)
        img.save("%s_%s" % (name, "h" if wide else "v"))


# ---- the eight -------------------------------------------------------------------------------------------------------
def ground_ruins():
    img = Img(GW, GH)
    rnd = random.Random(11)
    worn, fine = field(5, 64), field(8, 17)
    moss = (lambda x, y: worn[y][x] * 0.72 + fine[y][x] * 0.28 if 0 <= x < GW and 0 <= y < GH else 0.0, rgb("33502f"))
    A.pave(img, (0, 0, GW, GH), 40, 30, pal("2f342f", "12160f", "8f957c"), rnd, moss)
    img.save("ground_ruins")
    img = Img(GW, GH)
    A.pave(img, (0, 0, GW, GH), 50, 50, pal("38372f", "16150f", "a39c80"), rnd, moss)  # the sanctum's great flags
    img.save("ground_ruins_b")


def sets_ruins():
    gold, stone, blue = rgb("b08a42"), rgb("7c8270"), rgb("2c6a70")

    def seal(p):
        for k in range(12):
            a = k * math.tau / 12
            q = A.Pen(p.img, p.cx + math.cos(a) * 168, p.cy + math.sin(a) * 168, a)
            q.poly([(14, 0), (0, 6), (-14, 0), (0, -6)], ramp("b08a42", "d8b468", "6c5028"))
            q.limb((-112, 0), (-64, 0), 1.0, 1.0, ramp("7c6c42", "7c6c42", "7c6c42"), shade=False)
    cut("stamp_seal", 470, seal, 0.66, [(226, 9, stone, 0.5, 0), (216, 2, gold, 0.8, 0), (184, 6, gold, 0.6, 64), (150, 3, blue, 0.8, 0), (112, 5, stone, 0.55, 0),
        (105, 2, gold, 0.8, 0), (52, 7, gold, 0.65, 14), (40, 2, blue, 0.9, 0)])
    way = Img(98, 240)  # the processional way, with steps at its foot
    fine = field(8, 17)
    for y in range(240):
        for x in range(98):
            b = min(x, 97 - x)
            if fine[y][x] < 0.72:
                v = abs(x - 49) + abs(y % 40 - 20)
                c = gold if b in (3, 4) or (b > 8 and v % 40 in (0, 1)) else blue if b > 4 else stone
                way.put(x, y, c[:3] + (153 if b in (3, 4) else 107,))
    way.save("stamp_way")
    cut("stamp_colossus", 240, A.colossus, 0.5)
    cut("stamp_fissure", 270, A.fissure, 0.62)
    lily = Img(48, 12)
    for i, r in enumerate((3, 4, 5, 4)):
        for y in range(-r, r + 1):
            for x in range(-r, r + 1):
                a = math.atan2(y, x) - i * 1.7
                if math.hypot(x, y) <= r and math.cos(a) < 0.93:
                    lily.put(i * 12 + 6 + x, 6 + y, rgb("6a9c50") if x + y < -r * 0.6 else rgb("3f6e3c"))
    lily.save("set_lily")

    def carve(img, at, long_, r):
        for k in range(0, long_ - 16, 22):  # a band of blocks down the middle, moss here and there
            for a in range(8):
                for b in range(6):
                    inner = 1 <= a < 7 and 1 <= b < 5
                    img.put(*at(k + 7 + a, 7 + b), blend(gold, rgb("3c4034"), 0.35) if inner else rgb("3c4034"))
        for _ in range(long_ // 3):
            x, y = at(r.randrange(long_ - 3), r.randrange(18))
            box(img, x, y, 3, 2, rgb(r.choice(("4c6e38", "4c6e38", "769c50"))))
    strip("strip_ruins", pal("565a4c", "686c5a", "7a7e68"), rgb("2c2f26"), rgb("b4b89c"), 22, 61, carve)


def ground_rime():
    img = Img(GW, GH)
    high, fine = mixed(field(71, 120), field(72, 34), 0.35), field(73, 11)
    drift = [[a * 5 + math.sin((y / GH * 17 + x / GW * 8) * math.tau + a * 16) * 0.13 + b * 0.16 for x, (a, b) in enumerate(zip(p, q))] for y, (p, q) in enumerate(zip(high, fine))]
    snow = pal("233247", "2b3d53", "334960", "3e576f", "517087")
    lay(img, relief(drift, 1.5, 0.36, 0.035), snow)
    scratches(img, 260, (5, 18), rgb("2a3c50"), 5, 0.4, rgb("8fb2c8"))
    img.save("ground_rime")
    ice = Img(GW, GH)
    glass = mixed(field(81, 60), field(82, 15), 0.3)
    lay(ice, [[v * 0.9 + (0.13 if (x - y) % 200 < 16 or 30 < (x - y) % 200 < 34 else 0) for x, v in enumerate(r)] for y, r in enumerate(glass)], pal("123048", "183c58", "204a68", "2c5c7c"))
    scratches(ice, 230, (20, 80), rgb("6fa8c8"), 9, 0.7, rgb("0c2234"))
    ice.save("ground_rime_b")


def sets_rime():
    cut("stamp_leviathan", 480, leviathan)
    rnd = random.Random(9)
    step = Img(260, 40)  # tracks of something with two great feet
    for k in range(14):
        fx, fy = 14 + k * 17, 20 + (9 if k % 2 else -9)
        for y in range(-6, 7):
            for x in range(-6, 7):
                if math.hypot(x, y) < 6:
                    step.put(fx + x, fy + y, rgb("1f2e42") if math.hypot(x + 1, y + 1) < 5 else rgb("587890"))
    step.save("stamp_tracks")
    deck = Img(GW, GH)
    plates(deck, (0, 0, 420, 270), 24, 20, pal("333c48", "38424e", "2e3743"), rnd, rgb("8ca4b4"), rgb("1a222c"))
    fine, yard = field(73, 11), Img(420, 270)
    for y in range(270):
        for x in range(420):
            if fine[y][x] < 0.92 - 0.55 * math.hypot((x - 210) / 210, (y - 135) / 135) ** 2:
                yard.put(x, y, deck.get(x, y))
    yard.save("stamp_yard")

    def snowed(img, w, h):
        for y in range(h):  # snow lies along the upper edges
            for x in range(w):
                if min(x, y) + fine[y][x] * 26 < 17:
                    img.put(x, y, rgb("b8d6e4") if (x + y) % 3 else rgb("94b4c8"))
    roofs("rime", [pal("4a5866", "252e38", "9cb4c4", "1a222c")] * 3, [rgb("f0b048")] * 3, snowed)


def ground_dunes():
    img = Img(GW, GH)
    warp, wide = field(101, 150), field(102, 70)
    tau = math.tau
    high = [[(1 - abs(math.sin((x / GW * 4 + y / GH * 8) * math.pi + a * 7 + b * 1.4))) ** 1.5 * 1.6 + math.sin((y / GH * 118 + x / GW * 41) * tau + b * 30) * 0.07 for x, (a, b) in enumerate(zip(p, q))]
            for y, (p, q) in enumerate(zip(warp, wide))]
    lay(img, relief(high, 1.7, 0.42, 0.05), pal("35261b", "443122", "523c29", "624a32", "7a5f40"))
    rnd = random.Random(12)
    for _ in range(1500):  # pebbles
        x, y = rnd.randrange(GW), rnd.randrange(GH)
        box(img, x, y + 1, 3, 1, rgb("2c1f16"))
        box(img, x, y, 2, 1, rgb("8c7050"))
    img.save("ground_dunes")
    town = Img(GW, GH)
    A.pave(town, (0, 0, GW, GH), 25, 20, pal("574531", "35281b", "8c7350"), rnd)
    town.save("ground_dunes_b")


def sets_dunes():
    cut("stamp_leviathan_bone", 480, lambda p: leviathan(p, ramp("8a7656", "ac9872", "5c4a34")))
    rnd = random.Random(12)
    furrow = Img(620, 260)  # what the wreck ploughed up, and its scatter
    for _ in range(90):
        x, y, w, h = int(310 + rnd.gauss(0, 130)), int(130 + rnd.gauss(0, 48)), rnd.randrange(3, 11), rnd.randrange(2, 7)
        box(furrow, x + 1, y + 2, w, h, rgb("241a14"))
        box(furrow, x, y, w, h, rgb(rnd.choice(("55565a", "6e7074", "7c4c30", "44464c"))))
        box(furrow, x, y, w, 1, rgb("9a9ca0"))
    furrow.save("stamp_debris")
    for size in (110, 130, 150):  # ground that swallows: smooth rings running down to a dark throat
        r = size // 2
        img = Img(r * 2 + 10, r * 2 + 10)
        for y in range(-r - 4, r + 5):
            for x in range(-r - 4, r + 5):
                d = math.hypot(x, y)
                if d < r + 4:
                    v = 0.12 + d / r * 0.62 + (x + y) / (d + 1) * 0.13 + math.sin(d * 0.75 - math.atan2(y, x) * 2) * 0.08
                    img.put(r + 5 + x, r + 5 + y, pal("1a110c", "2a1c13", "3d2b1d", "523c29", "6c5238", "8c6e4a")[max(0, min(5, int(v * 6)))] if d < r else rgb("8c6e4a"))
        img.save("set_sink_%d" % size)
    for i, (w, h) in enumerate(((420, 160), (300, 140), (160, 100))):
        img = Img(w // 2, h // 2)
        hull(img, (0, 0, w, h), rnd, i)
        img.save("roof_hull%d_0" % i)
    hut = Img(100, 60)
    box(hut, 0, 0, 100, 60, rgb("c09c6c"))
    box(hut, 3, 3, 97, 57, rgb("5a4028"))
    box(hut, 3, 3, 94, 54, rgb("94744c"))
    for k in range(8, 92, 10):
        box(hut, k, 6, 2, 48, rgb("7a5c3a"))
    box(hut, 41, 23, 20, 16, rgb("5a4028"))
    box(hut, 40, 22, 19, 15, rgb("3c8a8c"))  # an awning
    for k in range(0, 19, 6):
        box(hut, 40 + k, 22, 3, 15, rgb("b8b088"))
    hut.save("roof_hut_0")
    for size in (100, 120, 140):
        r = size // 2 + 3
        img = Img(r * 2 + 1, r * 2 + 1)
        dome(img, r, r, r, pal("5c432c", "7c5e3e", "9c7a50", "bc9a68", "dcc090"), 0, pal("5a4028", "2c5a60", "5cb0b4"))
        for k in range(3):  # small vents and a lit door
            a = size * 0.7 + k * 2.1
            x, y = int(r + math.cos(a) * size * 0.34), int(r + math.sin(a) * size * 0.34)
            box(img, x - 3, y - 2, 8, 7, rgb("4c3622"))
            box(img, x - 3, y - 3, 7, 6, rgb("ecc070") if k == 0 else rgb("a88658"))
        img.save("set_dome_dunes_%d" % size)


def hull(over, r, rnd, part):
    """A length of the wreck: plating, a dark spine, torn ends."""
    x, y, w, h = [v // 2 for v in r]
    plate = pal("4c5058", "565b64", "444850", "60666e")
    plates(over, (x, y, x + w, y + h), 26, 16, plate, rnd, rgb("b4bcc4"), rgb("22252c"))
    for t, c in ((0, "a8b0b8"), (1, "8c949c"), (h - 3, "2c3038"), (h - 2, "22252c"), (h - 1, "181a20")):
        box(over, x, y + t, w, 1, rgb(c))
    box(over, x + 8, y + h // 2 - 7, w - 16, 14, rgb("1c1e26"))
    for k in range(x + 12, x + w - 14, 14):
        box(over, k, y + h // 2 - 5, 9, 10, rgb("353a44"))
        box(over, k, y + h // 2 - 5, 9, 1, rgb("6c7480"))
    box(over, x + 6, y + 8, w - 12, 4, rgb("9a5a30"))  # what is left of a painted stripe
    for _ in range(w // 9):
        k = rnd.randrange(x + 4, x + w - 12)
        box(over, k, y + 8, rnd.randrange(2, 8), 4, rgb("4c5058"))
    if part == 0:  # three dead engines
        for k in range(3):
            fan(over, x + 14, y + h * (2 * k + 1) // 6, h // 6 - 1, rgb("2a2c34"), rgb("121318"), rgb("8c949c"))
    for _ in range(9 if part < 2 else 5):  # holes, burnt round the edge
        cx, cy, q = rnd.randrange(x + 24, x + w - 10), rnd.randrange(y + 6, y + h - 6), rnd.randrange(4, 9)
        for yy in range(-q, q + 1):
            for xx in range(-q, q + 1):
                d = math.hypot(xx, yy * 1.2) + ((xx * 7 + yy * 5) % 5) * 0.5
                if d < q and x < cx + xx < x + w and y < cy + yy < y + h:
                    over.put(cx + xx, cy + yy, rgb("0e0c10") if d < q * 0.6 else rgb("3a2a24"))
    for yy in range(h):  # sand has blown against it
        for xx in range(w):
            if h - yy + abs((xx * 37 % 23) - 11) * 0.5 < 9 + 6 * math.sin(xx * 0.06):
                over.put(x + xx, y + yy, rgb("7a5f40") if (xx + yy) % 4 else rgb("8c6e4a"))


def roofs(name, looks, accents, extra=None):
    """Every size of building in three versions."""
    for i, (w, h) in enumerate(ROOFS[name]):
        for v in range(3):
            img = Img(w // 2, h // 2)
            roof(img, (0, 0, w, h), random.Random(i * 7 + v * 31 + len(name)), looks[(v + i) % len(looks)], accents[(v + i) % len(accents)])
            if extra:
                extra(img, w // 2, h // 2)
            img.save("roof_%s_%d_%d" % (name, i, v))


def ground_city():
    img = Img(GW, GH)
    rnd = random.Random(21)
    wet, fine, grime = field(121, 48), field(122, 10), field(123, 90)
    road = pal("10141d", "151b26", "1b2330", "232d3c", "33445a")
    lay(img, [[a * 0.45 + b * 0.28 + 0.06  for a, b in zip(p, q)] for p, q in zip(wet, fine)], road)
    for _ in range(70):  # manholes
        x, y = rnd.randrange(30, GW - 30), rnd.randrange(30, GH - 30)
        A.ring(img, x, y, 5, 2, rgb("0c1018"))
        A.ring(img, x, y, 3, 1, rgb("4a586c"))
    neon = [NEON[0], NEON[1], NEON[0], NEON[2]]
    for y in range(GH):  # puddles hold the colour of the signs
        for x in range(GW):
            v = grime[y][x] * 0.55 + wet[y][x] * 0.45
            if v > 0.66:
                tint(img, x, y, neon[(x // 320 + y // 300) % 4], 0.07 if v < 0.69 or (y + int(fine[y][x] * 9)) % 6 else 0.26)
    img.save("ground_city")
    square = Img(GW, GH)
    plates(square, (0, 0, GW, GH), 32, 30, pal("252c3e", "2a3146", "222838"), rnd, rgb("8c98c0"), rgb("12151f"), False)
    square.save("ground_city_b")


def sets_city():
    cyan, violet, amber, grey = NEON[0], NEON[1], NEON[2], rgb("5a6a90")

    def compass(p):
        for i in range(3):
            q = A.Pen(p.img, p.cx, p.cy, i * math.tau / 3)
            q.poly([(30, 0), (8, 7), (0, 0), (8, -7)], ramp("4c88b0", "80c4e0", "2c4c70"))
        for k in range(6):
            q = A.Pen(p.img, p.cx, p.cy, k * math.tau / 6 + math.tau / 12)
            q.limb((46, 0), (184, 0), 0.8, 0.8, (cyan,) * 3, shade=False)
    cut("stamp_plaza", 390, compass, 0.5, [(190, 2, cyan, 0.75, 0), (184, 6, grey, 0.4, 40), (140, 3, violet, 0.6, 0), (96, 2, cyan, 0.6, 0), (90, 8, grey, 0.5, 24), (40, 3, cyan, 0.75, 0)])
    stripes = Img(72, 84)
    for k in range(8):
        box(stripes, 0, k * 11, 72, 6, rgb("4c5a70"))
    stripes.save("stamp_crossing")
    rnd = random.Random(23)
    w, h = 100, 80
    img = Img(w + 6, h + 6)  # the lower city, far down, behind a striped kerb
    for y in range(h + 6):
        for x in range(w + 6):
            img.put(x, y, amber if (x + y) // 6 % 2 else rgb("14161c"))
    box(img, 3, 3, w, h, rgb("06080e"))
    for _ in range(w * h // 26):
        img.put(rnd.randrange(7, w - 2), rnd.randrange(8, h - 1), rgb(rnd.choice(("f0b048", "8a6830", "38a0b8", "6a4890", "2a3648", "2a3648"))))
    for k in range(12, w - 8, 22):
        box(img, 3 + k, 7, 2, h - 6, rgb("141c2a"))
    for k in range(14, h - 6, 24):
        box(img, 6, 3 + k, w - 6, 2, rgb("182234"))
    box(img, 3, 3, w, 5, rgb("020306"))
    box(img, 3, 3, 4, h, rgb("020306"))
    img.save("set_shaft")
    roofs("city", [pal("353f52", "1a202c", "8296b0", "0f131b"), pal("40394e", "201b29", "988cae", "120f18"), pal("324750", "182329", "80a4ac", "0e1518"), pal("463f42", "231e20", "a89894", "141112")], list(NEON))


def ground_ember():
    img = Img(GW, GH)
    wide, mid, fine = field(161, 100), field(162, 30), field(163, 8)
    rnd = random.Random(41)
    lay(img, relief(mixed(mid, fine, 0.4), 2.2, 0.44, 0.1), pal("191315", "231a1b", "2e2223", "3b2c2b", "4c3a36"), None, 0.5)
    for y in range(GH):  # cooled crust: plates with a little light left in the joints
        for x in range(GW):
            v = abs(wide[y][x] * 0.45 + mid[y][x] * 0.55 - 0.5)
            if v < 0.006:
                img.put(x, y, rgb("b04c1c") if fine[y][x] > 0.5 else rgb("5a2414"))
            elif v < 0.018:
                img.put(x, y, rgb("140e10"))
    img.save("ground_ember")
    steel = Img(GW, GH)
    plates(steel, (0, 0, GW, GH), 32, 30, pal("333138", "39363d", "2d2b32"), rnd, rgb("94888a"), rgb("16141a"))
    steel.save("ground_ember_b")


def sets_ember():
    cut("stamp_gear", 270, gear, 0.6, [(130, 4, rgb("a8742e"), 0.6, 40), (104, 2, rgb("a8742e"), 0.5, 0)])
    cut("stamp_cog", 150, gear, 0.5)
    vent = Img(80, 80)
    for y in range(-39, 39):
        for x in range(-39, 39):
            d = math.hypot(x, y)
            if d < 39:
                vent.put(40 + x, 40 + y, rgb("a06a44") if d > 36 else rgb("160c0c") if y % 6 < 3 else rgb("7a3c20"))
    vent.save("set_vent")
    iron, brass = ramp("6a6068", "a89ca0", "3a3440"), ramp("a87038", "e0aa60", "5c3a24")
    for wide in (True, False):
        img = Img(210 if wide else 30, 30 if wide else 210)
        pipe(img, (0, 0, img.w * 2, img.h * 2), iron, brass, rgb("ffb450"))
        img.save("strip_ember_" + ("h" if wide else "v"))
    round_roofs("tank", pal("332d36", "4a424c", "625862", "80747a", "aca0a0"), 8, pal("5c3a24", "e08830", "ffd880"))


def round_roofs(name, tones_, ribs, lamp):
    for size in (100, 120):
        r = size // 2 + 3
        img = Img(r * 2 + 1, r * 2 + 1)
        dome(img, r, r, r, tones_, ribs, lamp)
        img.save("set_%s_%d" % (name, size))


def ground_tide():
    img = Img(GW, GH)
    rnd = random.Random(51)
    plates(img, (0, 0, GW, GH), 32, 24, pal("2c3843", "313e4a", "28333d"), rnd, rgb("9cb4c0"), rgb("141b22"))
    img.save("ground_tide")


def sets_tide():
    roofs("tide", [pal("5c6f7c", "2c3841", "c4d8e0", "1a232b")] * 3, [rgb("50d0e8")] * 3)
    round_roofs("dome_tide", pal("42525e", "5e7280", "8096a2", "a8bcc6", "d4e4ea"), 12, pal("22303a", "38b0cc", "c0f8ff"))


def ground_rift():
    img = Img(GW, GH)
    rnd = random.Random(61)
    mid, fine = field(201, 34), field(202, 9)
    high = mixed(mid, fine, 0.3)
    for _ in range(210):  # craters: a dent with a raised lip
        cx, cy, r = rnd.randrange(GW), rnd.randrange(GH), rnd.choice((5, 7, 9, 13, 18, 30))
        for y in range(max(0, cy - r * 3 // 2), min(GH, cy + r * 3 // 2 + 1)):
            for x in range(max(0, cx - r * 3 // 2), min(GW, cx + r * 3 // 2 + 1)):
                d = math.hypot(x - cx, y - cy) / r
                if d < 1.5:
                    high[y][x] += (d * d - 1) * 0.5 + 0.22 if d < 1 else (1.5 - d) * 0.44
    lay(img, relief(high, 1.7, 0.44, 0.07), pal("1b1926", "252333", "302e42", "3e3b54", "565270"), None, 0.4)
    scratches(img, 240, (8, 40), rgb("14131e"), 63, 0.7, rgb("565270"))
    img.save("ground_rift")
    deck = Img(GW, GH)
    plates(deck, (0, 0, GW, GH), 32, 24, pal("272c40", "2c3147", "232739"), rnd, rgb("8c98c8"), rgb("10121e"))
    deck.save("ground_rift_b")


def sets_rift():
    cut("stamp_orrery", 270, orrery, 0.8, [(126, 3, rgb("7c68d0"), 0.6, 36)])
    amber = rgb("d89c3c")
    bay = Img(384, 226)  # bays marked out in paint, a lit runway to the drop
    for x, y, w, h in ((0, 0, 382, 2), (0, 220, 382, 2), (0, 0, 2, 220), (380, 0, 2, 222), (190, 0, 2, 220)):
        box(bay, x, y, w, h, blend(amber, rgb("272c40"), 0.3))
    for k in range(12):
        box(bay, 10 + k * 32, 12, 14, 4, amber)
    bay.save("stamp_hangar")
    roofs("rift", [pal("4a5074", "24273e", "aab2e0", "14162a")] * 3, [rgb("48c8e8")] * 3)


def ground_bloom():
    img = Img(GW, GH)
    wide, mid, fine = field(131, 110), field(132, 36), field(133, 9)
    rnd = random.Random(31)
    base = [[a * 0.5 + b * 0.32 + c * 0.18 for a, b, c in zip(p, q, r)] for p, q, r in zip(wide, mid, fine)]
    lay(img, [[(v - 0.5) * 1.25 + 0.46 for v in r] for r in base], pal("141c16", "1a271b", "223421", "2c4427", "3b5a30"), None, 0.6)
    trail = shape(lambda x, y: wide[y][x] * 0.35 + mid[y][x] * 0.45 + fine[y][x] * 0.2 < 0.40)
    lay(img, relief(mixed(mid, fine, 0.5), 1.6, 0.48), pal("241e16", "2f271b", "3a3022", "483c2a"), trail)
    for _ in range(11000):  # ground cover, thick where the soil is green
        x, y = rnd.randrange(3, GW - 3), rnd.randrange(3, GH - 3)
        if trail[y][x] or base[y][x] < 0.36 + rnd.random() * 0.3:
            continue
        c = rgb(rnd.choice(("36562a", "446c34", "2a4422", "547e3a")))
        for k in (-2, 0, 2):
            img.put(x + k, y - abs(k) // 2, c)
        img.put(x, y + 1, rgb("121a12"))
    for _ in range(260):  # ferns: a star of fronds
        x, y, n, r = rnd.randrange(20, GW - 20), rnd.randrange(20, GH - 20), rnd.randrange(6, 9), rnd.randrange(6, 12)
        c, lit = rgb(rnd.choice(("38642e", "2e5a38", "4a7030"))), rgb("6c9c44")
        for i in range(n):
            a = i * math.tau / n + x
            for d in range(2, r):
                px, py = x + math.cos(a) * d, y + math.sin(a) * d
                w = 2 * (1 - abs(d / r - 0.45))
                for s in (-w, 0, w):
                    img.put(int(px - math.sin(a) * s), int(py + math.cos(a) * s), c if s else lit)
    scratches(img, 210, (30, 90), rgb("3e3022"), 33, 0.5, rgb("0e130e"))  # roots
    for _ in range(420):
        x, y = rnd.randrange(GW), rnd.randrange(GH)
        box(img, x, y, 2, 2, rgb(rnd.choice(("c070a8", "d8c060", "8898d8", "e09060"))))
    for y in range(GH):  # light that finds a way through the leaves
        for x in range(GW):
            if wide[y][x] * 0.4 + mid[y][x] * 0.6 > 0.665:
                tint(img, x, y, rgb("c8d878"), 0.13)
    img.save("ground_bloom")
    slabs = Img(GW, GH)
    A.pave(slabs, (0, 0, GW, GH), 32, 24, pal("394036", "171c15", "98a284"), rnd, (lambda x, y: mid[y][x] * 0.7 + fine[y][x] * 0.3 + 0.12 if 0 <= x < GW and 0 <= y < GH else 0.0, rgb("355a2c")))
    slabs.save("ground_bloom_b")


def sets_bloom():
    cut("stamp_rose", 270, rose, 0.7, [(128, 5, rgb("8a9070"), 0.5, 36)])
    rnd = random.Random(35)
    ford = Img(250, 90)  # flat stones across the water
    for k in range(-7, 8):
        for s in (-26, 0, 26):
            cx, cy, r = 125 + k * 15 + rnd.randrange(-3, 4), 45 + s + rnd.randrange(-3, 4), rnd.randrange(7, 11)
            for yy in range(-r, r + 1):
                for xx in range(-r, r + 1):
                    d = math.hypot(xx, yy * 1.25)
                    if d < r:
                        ford.put(cx + xx, cy + yy, rgb("2a322a") if d > r - 1.6 and xx + yy > 0 else rgb("8c947c") if d > r - 1.6 else rgb("5a624e"))
    ford.save("stamp_ford")

    def moss(img, at, long_, r):
        for _ in range(long_ * 20 // 14):
            x, y = at(r.randrange(long_ - 2), r.randrange(19))
            box(img, x, y, 2, 2, rgb(r.choice(("4c7434", "3c602c"))))
    strip("strip_bloom", pal("5c624c", "6e755a", "82896a"), rgb("2c3226"), rgb("bcc49c"), 18, 155, moss)


# ---- things set into the ground --------------------------------------------------------------------------------------
def leviathan(p, r=ramp("6a94b0", "8cb4cc", "42647e")):
    """The bones of something vast."""
    spine = [(-190 + i * 17, math.sin(i / 3.2) * 24) for i in range(20)]
    for i, (x, y) in enumerate(spine):
        p.oval(x, y, 8, 9 - abs(i - 13) * 0.45, r)
        if 5 <= i < 18:
            length = 58 - abs(i - 12) * 6
            for side in (-1, 1):
                bend = (x - 16, y + side * length * 0.62)
                p.limb((x, y), bend, 3.4, 2.8, r)
                p.limb(bend, (x - 38, y + side * length), 2.8, 0.8, r)
    p.poly([(212, 0), (182, -24), (146, -28), (132, 0), (146, 28), (182, 24)], r)
    for side in (-1, 1):
        p.oval(168, side * 14, 7, 5, ramp("16283a", "16283a", "16283a"))
        p.poly([(-190, 14), (-226, side * 40), (-210, 6)], r)


def gear(p):
    r = ramp("584a50", "7a6a6c", "342a32")
    for i in range(14):
        a = i * math.tau / 14
        p.limb((math.cos(a) * 52, math.sin(a) * 52), (math.cos(a) * 70, math.sin(a) * 70), 8, 6, r)
    p.oval(0, 0, 58, 58, r, n=40)
    p.oval(0, 0, 47, 47, ramp("241c22", "2e252a", "1a1418"), n=40)
    for i in range(5):
        a = i * math.tau / 5
        p.limb((0, 0), (math.cos(a) * 49, math.sin(a) * 49), 6, 6, r)
    p.oval(0, 0, 15, 15, ramp("84503a", "bc7e5c", "4a2c20"), n=24)


def rose(p):
    """An old garden mosaic."""
    for ring_, (n, d, w, r) in enumerate(((12, 84, 18, "3e6a4a"), (10, 62, 18, "9a5a84"), (8, 40, 16, "b87aa0"))):
        for i in range(n):
            a = i * math.tau / n + ring_ * 0.3
            p.poly([(math.cos(a) * d, math.sin(a) * d), (math.cos(a + 0.24) * (d - w * 0.7), math.sin(a + 0.24) * (d - w * 0.7)), (math.cos(a) * (d - w * 1.3), math.sin(a) * (d - w * 1.3)),
                    (math.cos(a - 0.24) * (d - w * 0.7), math.sin(a - 0.24) * (d - w * 0.7))], ramp(r, r, r))
    p.oval(0, 0, 13, 13, ramp("c8b45c", "c8b45c", "c8b45c"), n=24)


def orrery(p):
    c, night = ramp("5c5298", "5c5298", "5c5298"), ramp("5c569a", "9088d0", "322e60")
    for r in (30, 56, 84):
        for i in range(60):
            a, b = i * math.tau / 60, (i + 1) * math.tau / 60
            p.limb((math.cos(a) * r, math.sin(a) * r), (math.cos(b) * r, math.sin(b) * r), 1.2, 1.2, c, shade=False)
    for r, a, s, t in ((30, 0.6, 5, "5a5490"), (56, 2.4, 8, "6a4478"), (84, 4.1, 6, "4a5c8c"), (84, 1.0, 4, "6a649c")):
        p.oval(math.cos(a) * r, math.sin(a) * r, s, s, ramp(t, t, t))
    for i in range(8):
        a = i * math.tau / 8
        p.poly([(math.cos(a) * (18 if i % 2 else 25), math.sin(a) * (18 if i % 2 else 25)), (math.cos(a + 0.4) * 7, math.sin(a + 0.4) * 7), (math.cos(a - 0.4) * 7, math.sin(a - 0.4) * 7)], night, shade=False)
    p.oval(0, 0, 8, 8, night)




LANDS = {n: (globals()["ground_" + n], globals()["sets_" + n]) for n in ("ruins", "rime", "dunes", "city", "bloom", "ember", "tide", "rift")}


def build(name):
    for job in LANDS[name]:
        job()
