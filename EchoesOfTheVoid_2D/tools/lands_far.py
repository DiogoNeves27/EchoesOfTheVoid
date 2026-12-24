"""What the eight worlds of the far arm are made of: grounds, places below them, walls and what is set into the floor.
Same rules as lands.py: pictures of 1600 x 1200 that meet at the edges."""
import math
import random

import make_art as A
from lands import BAYER, GH, GW, box, cut, dome, field, lay, mixed, pal, plates, relief, scratches, shape, strip, tint
from make_art import Img, blend, ramp, rgb

T = math.tau


def tone(tones, v, x, y, grain=0.4):
    n = len(tones)
    return tones[max(0, min(n - 1, int(v * n + (BAYER[(y & 3) * 4 + (x & 3)] / 16 - 0.47) * grain)))]


def hexes(cols, rows):
    """For every pixel: which cell it is in, how near the edge (0 at the edge), and where in it."""
    w, h = GW / cols, GH / rows
    out = []
    for y in range(GH):
        j = int(y // h)
        line = []
        for x in range(GW):
            best, second, who, at = 1e9, 1e9, None, None
            for q in (j - 1, j, j + 1):
                off = 0.5 if q & 1 else 0.0
                i = math.floor(x / w - off)
                for k in (i, i + 1):
                    dx, dy = x - (k + off) * w, y - q * h
                    d = dx * dx + dy * dy
                    if d < best:
                        best, second, who, at = d, best, (k % cols, q % rows), (dx, dy)
                    elif d < second:
                        second = d
            line.append((who, (math.sqrt(second) - math.sqrt(best)) * 0.5, at))
        out.append(line)
    return out


def seeded(who, salt=0):
    return random.Random(who[0] * 7919 + who[1] * 104729 + salt).random()


# ---- the steppe
def grass(name, tones, seed, dry):
    """Long grass laid over by the wind, in waves."""
    img = Img(GW, GH)
    wide, mid, fine = field(seed, 150), field(seed + 1, 34), field(seed + 2, 7)
    rows = []
    for y in range(GH):
        a, b, c = wide[y], mid[y], fine[y]
        rows.append([0.28 + a[x] * 0.34 + math.sin((x + a[x] * 160 + b[x] * 26) * T / 80 + y * T / 300) * 0.1 + (c[(x + y // 3) % GW] - 0.5) * 0.34 + (b[x] - 0.5) * 0.2 for x in range(GW)])
    lay(img, rows, tones, None, 0.5)
    rnd = random.Random(seed)
    for _ in range(9000):  # blades, all leaning the same way
        x, y = rnd.randrange(GW), rnd.randrange(GH)
        c = tones[-1] if wide[y][x] > 0.5 else tones[-2]
        for q in range(rnd.randrange(3, 8)):
            img.put((x + q) % GW, (y - q // 3) % GH, blend(c, dry, 0.2 + q * 0.07))
    for _ in range(420):
        x, y = rnd.randrange(GW), rnd.randrange(GH)
        img.rect(x, y, 2, 1, rgb(rnd.choice(("d86a48", "f0d088", "b8d0c0"))))
    img.save(name)


def ground_steppe():
    grass("ground_steppe", pal("33201a", "48291c", "643c20", "825528", "9c6c32"), 401, rgb("b8924c"))
    img = Img(GW, GH)
    wide, mid, fine = field(411, 120), field(412, 26), field(413, 8)
    lay(img, relief(mixed(mid, fine, 0.4), 1.9, 0.46, 0.06), pal("33241c", "412e23", "50392a", "604633", "715440"), None, 0.45)
    scratches(img, 420, (20, 70), rgb("2a1d17"), 41, 0.5, rgb("8c6a4c"))
    for y in range(GH):
        for x in range(GW):
            if wide[y][x] > 0.68 and fine[y][x] > 0.46:
                img.put(x, y, tone(pal("643c20", "825528", "9c6c32"), fine[y][x], x, y))
    img.save("ground_steppe_b")


def deep_barrow():
    img = Img(GW, GH)
    A.pave(img, (0, 0, GW, GH), 64, 50, pal("332b22", "17120e", "78684e"), random.Random(421))
    wide = field(421, 140)
    for i in range(0, GW, 200):  # spirals cut into every fourth slab
        for j in range(0, GH, 200):
            if (i // 200 + j // 200) % 3 == 0:
                for q in range(150):
                    a, r = q * 0.16, 4 + q * 0.17
                    tint(img, int(i + 100 + math.cos(a) * r) % GW, int(j + 100 + math.sin(a) * r) % GH, rgb("a88c5c"), 0.45)
    for y in range(GH):
        for x in range(GW):
            if wide[y][x] > 0.64:
                tint(img, x, y, rgb("6c5030"), min(0.6, (wide[y][x] - 0.64) * 5))
    img.save("ground_deep_barrow")


# ---- the hive
def wax(name, cols, rows, body, edge, lit, seed, full):
    img = Img(GW, GH)
    fine = field(seed, 10)
    grid = hexes(cols, rows)
    size = GW / cols
    for y in range(GH):
        for x, (who, e, at) in enumerate(grid[y]):
            r = seeded(who, seed)
            if e < 1.1:
                c = edge
            elif e < 2.4:
                c = lit if at[0] + at[1] < 0 else blend(edge, body[0], 0.5)
            else:
                v = 0.36 + r * 0.3 + (fine[y][x] - 0.5) * 0.3 - (at[0] + at[1]) / size * 0.12
                c = tone(body, v, x, y)
                if r < full and e > 4:  # a cell with honey left in it
                    c = tone(pal("6c4208", "8c5a10", "a8741c", "c89234"), 0.4 + (fine[y][x] - 0.5) * 0.6 - at[1] / size * 0.5, x, y)
            img.put(x, y, c)
    img.save(name)


def ground_hive():
    wax("ground_hive", 32, 28, pal("3a2810", "4a3416", "5c421c", "6c4e22", "7c5c2a"), rgb("241808"), rgb("8c6a34"), 431, 0.05)
    img = Img(GW, GH)
    wide, fine = field(441, 60), field(442, 12)
    lay(img, relief(mixed(wide, fine, 0.3), 2.4, 0.48, 0.08), pal("4c3818", "5e4720", "70562a", "846836", "987c46"), None, 0.4)
    for y in range(GH):
        for x in range(GW):
            if abs(wide[y][x] - 0.5) < 0.008:
                img.put(x, y, rgb("3a2a12"))
    img.save("ground_hive_b")


def deep_nursery():
    wax("ground_deep_nursery", 50, 44, pal("6a5836", "7c6a44", "8e7c54", "a08e66"), rgb("483a20"), rgb("c4b488"), 451, 0.09)


# ---- the thunder
def ground_thunder():
    img = Img(GW, GH)
    fine, wide = field(461, 8), field(462, 170)
    grid = hexes(50, 44)
    dark = pal("14181f", "1a1f29", "222935", "2b3443", "364153")
    for y in range(GH):
        for x, (who, e, at) in enumerate(grid[y]):
            r = seeded(who, 46)
            v = 0.18 + r * 0.42 + wide[y][x] * 0.24 + (fine[y][x] - 0.5) * 0.2
            c = rgb("0c0f14") if e < 1 else (dark[4] if at[0] + at[1] < 0 and r > 0.35 else dark[0]) if e < 2 else tone(dark, v, x, y)
            if r > 0.985 and e > 2:  # fused by a strike
                c = blend(c, rgb("8cb8f0"), 0.45)
            img.put(x, y, c)
    img.save("ground_thunder")
    img = Img(GW, GH)
    plates(img, (0, 0, GW, GH), 40, 40, pal("4a3a34", "544038", "3e322e", "5a483c"), random.Random(47), rgb("c89468"), rgb("1c1614"))
    rnd = random.Random(48)
    for _ in range(90):
        x, y = rnd.randrange(40) * 40 + 20, rnd.randrange(30) * 40
        box(img, x, y, 2, 120, rgb("b07848"))
        box(img, x + 2, y, 1, 120, rgb("241a16"))
    img.save("ground_thunder_b")


def deep_dynamo():
    img = Img(GW, GH)
    plates(img, (0, 0, GW, GH), 50, 50, pal("1e2832", "24303c", "1a222b"), random.Random(49), rgb("7c98b4"), rgb("0a0e14"))
    for j in range(100, GH, 200):  # windings under glass
        for y in range(j - 9, j + 9):
            for x in range(GW):
                k = (x + (y - j) // 3) % 8
                img.put(x, y, rgb(("4c2c20", "7c4a30", "b87448", "e0a070", "b87448", "7c4a30", "4c2c20", "1c1210")[k]) if abs(y - j) < 8 else rgb("0a0e14"))
    rnd = random.Random(50)
    for _ in range(160):
        x, y = rnd.randrange(32) * 50 + 6, rnd.randrange(24) * 50 + 6
        box(img, x, y, 4, 4, rgb("50b8f0"))
        box(img, x + 1, y + 1, 2, 2, rgb("e0f8ff"))
    img.save("ground_deep_dynamo")


# ---- the marrow
def ground_marrow():
    img = Img(GW, GH)
    wide, mid, fine = field(471, 100), field(472, 28), field(473, 8)
    lay(img, relief(mixed(mid, fine, 0.28), 2.6, 0.44, 0.1), pal("2e2430", "3d2f3d", "50404c", "64525c", "7a666c"), None, 0.45)
    for y in range(GH):
        for x in range(GW):
            v = abs(wide[y][x] * 0.62 + mid[y][x] * 0.38 - 0.5)
            if v < 0.006:
                img.put(x, y, rgb("3c7c70"))
            elif v < 0.012:
                img.put(x, y, rgb("241a26"))
            elif wide[y][x] > 0.72 and fine[y][x] > 0.6:
                img.put(x, y, rgb("8c787c"))
    img.save("ground_marrow")
    img = Img(GW, GH)
    fine = field(482, 9)
    grid = hexes(16, 14)
    bone = pal("7c6e5e", "90826e", "a4967e", "b8aa90", "c8bca2")
    for y in range(GH):
        for x, (who, e, at) in enumerate(grid[y]):
            e += (fine[y][x] - 0.5) * 9
            v = 0.3 + seeded(who, 48) * 0.3 + (fine[y][x] - 0.5) * 0.35 + (0.12 if e > 6 else 0)
            img.put(x, y, rgb("54463e") if e < 1.2 else rgb("d8ccb0") if e < 2.6 and at[0] + at[1] < 0 else tone(bone, v, x, y))
    img.save("ground_marrow_b")


def deep_vault():
    img = Img(GW, GH)
    wide, mid, fine = field(491, 80), field(492, 22), field(493, 7)
    lay(img, relief(mixed(mid, fine, 0.3), 2.4, 0.44, 0.08), pal("201a2c", "2c243c", "3a304e", "4c4064", "60527c"), None, 0.45)
    for y in range(GH):  # the honeycomb inside a bone
        for x in range(GW):
            v = mid[y][x]
            if v > 0.7:
                img.put(x, y, rgb("0e0a18") if v > 0.74 else rgb("8c7ca8"))
            elif wide[y][x] > 0.7 and fine[y][x] > 0.66:
                img.put(x, y, rgb("6c54a4"))
    img.save("ground_deep_vault")


# ---- the clock
def inlay(img, cx, cy, r, c, ticks):
    """A ring of brass let into the floor, round the edges of the picture."""
    n = int(r * 7)
    for i in range(n):
        a = i * T / n
        for w in (0, 1):
            img.put(int(cx + math.cos(a) * (r + w)) % GW, int(cy + math.sin(a) * (r + w)) % GH, c)
    for i in range(ticks):
        a = i * T / ticks
        for d in range(4, 9 if i % 5 else 16):
            img.put(int(cx + math.cos(a) * (r - d)) % GW, int(cy + math.sin(a) * (r - d)) % GH, c)


def ground_orrery():
    img = Img(GW, GH)
    fine, wide = field(501, 9), field(502, 130)
    enamel = pal("14282c", "19323a", "1f3c42", "26484c", "30565a")
    for y in range(GH):
        for x in range(GW):
            u, v = x % 80, y % 80
            who = (x // 80, y // 80)
            e = min(u, v, 79 - u, 79 - v)
            c = tone(enamel, 0.24 + seeded(who, 5) * 0.3 + wide[y][x] * 0.22 + (fine[y][x] - 0.5) * 0.2, x, y)
            if e < 1:
                c = rgb("0c181c")
            elif e < 2:
                c = rgb("7c6230") if u + v < 80 else rgb("4c3c20")
            elif abs(u - 39.5) + abs(v - 39.5) < 9 and (who[0] + who[1]) % 2:
                c = rgb("a88440") if abs(u - 39.5) + abs(v - 39.5) > 6.5 else enamel[4]
            img.put(x, y, c)
    for cx, cy, r, t in ((400, 300, 260, 60), (400, 300, 170, 24), (1200, 900, 300, 60), (1200, 300, 120, 12), (400, 900, 150, 30)):
        inlay(img, cx, cy, r, rgb("8c7038"), t)
    img.save("ground_orrery")
    img = Img(GW, GH)
    plates(img, (0, 0, GW, GH), 40, 30, pal("5c4a2a", "665230", "524226", "705a36"), random.Random(51), rgb("ecd090"), rgb("261e10"))
    img.save("ground_orrery_b")


def deep_escapement():
    img = Img(GW, GH)
    plates(img, (0, 0, GW, GH), 64, 48, pal("2a241c", "322a20", "241e18"), random.Random(52), rgb("b89860"), rgb("0e0b08"))
    for gx, gy, r in ((200, 200, 96), (800, 340, 140), (1300, 180, 84), (420, 820, 130), (1100, 860, 110), (1480, 640, 70)):
        for y in range(-r - 8, r + 9):  # wheels under a grate
            for x in range(-r - 8, r + 9):
                d, a = math.hypot(x, y), math.atan2(y, x)
                edge = r + (7 if math.sin(a * r / 5) > 0 else 0)
                if d < edge and (x + gx) % 6 and (d > r * 0.72 or d < r * 0.24 or abs(math.sin(a * 2.5)) < 0.2):
                    img.put((gx + x) % GW, (gy + y) % GH, rgb("8c6c34") if x + y < 0 else rgb("5c4624"))
    img.save("ground_deep_escapement")


# ---- the archive
def ground_archive():
    img = Img(GW, GH)
    fine, wide = field(511, 7), field(512, 160)
    wood = pal("33291e", "3e3224", "4a3c2a", "574732", "64533a")
    for y in range(GH):  # herringbone
        for x in range(GW):
            u, v = x % 80, y % 40
            left = u < 40
            q = (x + y if left else y - x) % 20
            plank = ((x + y) // 20 if left else (y - x) // 20, x // 40)
            r = seeded((plank[0] % 60, plank[1]), 51)
            g = fine[y][(x * 2) % GW]
            c = rgb("241c14") if q < 1 or u in (0, 40) else wood[4] if q < 2 else tone(wood, 0.22 + r * 0.42 + (g - 0.5) * 0.28 + wide[y][x] * 0.14, x, y)
            img.put(x, y, c)
    img.save("ground_archive")
    img = Img(GW, GH)
    fine = field(521, 5)
    blue = pal("171b32", "1c2140", "242a50", "2e3662")
    for y in range(GH):  # a carpet
        for x in range(GW):
            u, v = x % 100 - 50, y % 100 - 50
            d, m = abs(u) + abs(v), max(abs(u), abs(v))
            c = tone(blue, 0.42 + (fine[y][x] - 0.5) * 0.6, x, y)
            if d in (46, 47) or d in (20, 21) or m in (3, 4) and d < 9:
                c = rgb("8c7444")
            elif d < 20 and d > 10:
                c = tone(pal("4a2230", "5c2c38"), fine[y][x], x, y)
            elif m > 46 and (u * v) % 5 == 0:
                c = rgb("5c5c80")
            img.put(x, y, blend(c, rgb("0a0a14"), 0.12 if y % 2 else 0.0))
    img.save("ground_archive_b")


def deep_redacted():
    img = Img(GW, GH)
    fine = field(531, 6)
    rnd = random.Random(53)
    grey = pal("26262b", "2e2e34", "37373e", "404048")
    for y in range(GH):
        for x in range(GW):
            u, v = x % 160, y % 200
            img.put(x, y, rgb("121216") if u < 2 or v < 2 else tone(grey, 0.35 + seeded((x // 160, y // 200), 53) * 0.3 + (fine[y][x] - 0.5) * 0.2, x, y))
    for i in range(10):  # floors laid with pages: every line of them struck out
        for j in range(6):
            y = j * 200 + 20
            while y < j * 200 + 180:
                x = i * 160 + 16
                while x < i * 160 + 140:
                    w = min(rnd.randrange(10, 46), i * 160 + 144 - x)
                    if rnd.random() < 0.5:
                        box(img, x, y, w, 7, rgb("08080a"))
                    elif rnd.random() < 0.5:
                        box(img, x, y + 3, w, 1, rgb("7c7c88"))
                    x += w + 5
                y += 14
    img.save("ground_deep_redacted")


# ---- the glass
def leaded(name, tones_by, lead, lit, seed, cols=20, rows=16):
    """Panes in lead: a net of triangles, bent a little."""
    img = Img(GW, GH)
    fine = field(seed, 26)
    pts = {}
    for i in range(-1, cols + 2):
        for j in range(-1, rows + 2):
            rnd = random.Random((i % cols) * 31 + (j % rows) * 977 + seed)
            pts[i, j] = ((i + (0.5 if j % 2 else 0) + (rnd.random() - 0.5) * 0.62) * GW / cols, (j + (rnd.random() - 0.5) * 0.62) * GH / rows)
    inv = []
    for j in range(-1, rows + 1):
        for i in range(-1, cols + 1):
            o = j % 2
            for tri in (((i, j), (i + 1, j), (i + o, j + 1)), ((i + 1 - 0, j), (i + o, j + 1), (i + 1 + o, j + 1))):
                if all(t in pts for t in tri):
                    inv.append(((i % cols, j % rows, len(inv) % 2), [pts[t] for t in tri]))
    for who, tri in inv:
        r = random.Random(who[0] * 131 + who[1] * 7 + who[2] * 3 + seed)
        fam = tones_by[int(r.random() ** 1.4 * len(tones_by))]
        k = r.random()
        (ax, ay), (bx, by), (cx, cy) = tri
        area = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
        if abs(area) < 1:
            continue
        ls = [math.hypot(bx - cx, by - cy), math.hypot(cx - ax, cy - ay), math.hypot(ax - bx, ay - by)]
        for y in range(max(0, int(min(ay, by, cy)) - 1), min(GH, int(max(ay, by, cy)) + 2)):
            for x in range(max(0, int(min(ax, bx, cx)) - 1), min(GW, int(max(ax, bx, cx)) + 2)):
                w0 = ((bx - x) * (cy - y) - (by - y) * (cx - x)) / area
                w1 = ((cx - x) * (ay - y) - (cy - y) * (ax - x)) / area
                w2 = 1 - w0 - w1
                if w0 < -0.001 or w1 < -0.001 or w2 < -0.001:
                    continue
                e = min(w * abs(area) / l for w, l in zip((w0, w1, w2), ls))
                if e < 1.5:
                    c = lead
                elif e < 2.5:
                    c = lit
                else:
                    c = tone(fam, 0.3 + k * 0.32 + (fine[y][x] - 0.5) * 0.5 + (0.22 if (x + y + int(k * 90)) % 90 < 9 else 0), x, y)
                img.put(x, y, c)
    img.save(name)


def ground_glass():
    leaded("ground_glass", [pal("1a3440", "204252", "285262", "346474"), pal("2c2440", "382e50", "463a62", "564876"), pal("1c3c3c", "244c4a", "2e5e5a", "3a706a"), pal("402440", "50304e", "623e5e")], rgb("10121c"), rgb("5c6c80"), 541)
    img = Img(GW, GH)
    wide, fine = field(551, 70), field(552, 6)
    lay(img, relief(mixed(wide, fine, 0.45), 1.7, 0.46, 0.08), pal("46626e", "52707c", "5e7e8a", "6e909a", "80a2aa"), None, 0.5)
    scratches(img, 300, (10, 60), rgb("a8c8d0"), 55, 0.3)
    img.save("ground_glass_b")


def deep_kiln():
    img = Img(GW, GH)
    A.pave(img, (0, 0, GW, GH), 40, 24, pal("3c2c2c", "1a1214", "8c6860"), random.Random(561))
    wide, fine = field(561, 60), field(562, 8)
    for y in range(GH):
        for x in range(GW):
            v = wide[y][x]
            if v > 0.7:  # glass that ran and set
                img.put(x, y, tone(pal("5c2c30", "8c4838", "c87850", "f0b888"), (v - 0.7) * 3 + fine[y][x] * 0.4, x, y))
            elif v > 0.685:
                img.put(x, y, rgb("1a1214"))
    img.save("ground_deep_kiln")


# ---- the nadir
def ground_nadir():
    img = Img(GW, GH)
    fine, wide = field(571, 9), field(572, 180)
    grey = pal("101014", "16161b", "1d1d23", "25252c", "2f2f38")
    for y in range(GH):
        for x in range(GW):
            row = y // 60
            u, v = (x + (row % 2) * 80) % 160, y % 60
            r = seeded(((x + (row % 2) * 80) // 160 % 10, row), 57)
            e = min(u, v, 159 - u, 59 - v)
            c = rgb("08080a") if e < 1 else grey[4] if e < 2 and (u < 3 or v < 3) else tone(grey, 0.2 + r * 0.36 + wide[y][x] * 0.3 + (fine[y][x] - 0.5) * 0.24, x, y)
            if r > 0.9 and v == 29 and 20 < u < 140 or r < 0.06 and abs(math.hypot(u - 80, v - 30) - 18) < 0.8:
                c = rgb("a8a4b8")
            img.put(x, y, c)
    img.save("ground_nadir")
    img = Img(GW, GH)
    fine, wide = field(581, 7), field(582, 50)
    lay(img, relief(mixed(wide, fine, 0.4), 1.8, 0.44, 0.08), pal("26262e", "30303a", "3a3a46", "464654", "545464"), None, 0.5)
    rnd = random.Random(58)
    for _ in range(240):  # ash that is still a little warm
        img.rect(rnd.randrange(GW), rnd.randrange(GH), 2, 1, rgb(rnd.choice(("8c88a0", "c0b8d4", "6c6880"))))
    img.save("ground_nadir_b")


def deep_dawn():
    img = Img(GW, GH)
    A.pave(img, (0, 0, GW, GH), 80, 60, pal("84745a", "4c4230", "dccca0"), random.Random(591))
    wide, fine = field(591, 100), field(592, 7)
    rnd = random.Random(59)
    for y in range(GH):
        for x in range(GW):
            if wide[y][x] > 0.6:
                tint(img, x, y, tone(pal("5c7444", "7c9450", "a8b868"), fine[y][x], x, y), min(0.8, (wide[y][x] - 0.6) * 8))
    for _ in range(900):
        x, y = rnd.randrange(GW), rnd.randrange(GH)
        if wide[y][x] > 0.6:
            img.rect(x, y, 2, 2, rgb(rnd.choice(("fff4c8", "ffd880", "ffffff", "f0a8a0"))))
    img.save("ground_deep_dawn")


# ---- what is set into them ---------------------------------------------------------------------------------------------
def flat(c):
    return ramp(c, c, c)


def star(p, n, r0, r1, c, turn=0.0):
    p.poly([(math.cos(turn + i * T / n / 2) * (r1 if i % 2 else r0), math.sin(turn + i * T / n / 2) * (r1 if i % 2 else r0)) for i in range(n * 2)], flat(c), shade=False)


def sets_steppe():
    def spiral(p):
        for arm in range(2):
            last = None
            for i in range(90):
                a, d = arm * T / 2 + i * 0.13, 8 + i * 0.98
                at = (math.cos(a) * d, math.sin(a) * d)
                if last:
                    p.limb(last, at, 2.6, 2.6, flat("9c8864" if i % 9 else "c8a868"), shade=False)
                last = at
    cut("stamp_spiral", 210, spiral, 0.72, [(100, 3, rgb("8c7650"), 0.7, 40)])


def sets_hive():
    def seal(p):
        for q in range(-3, 4):
            for r in range(max(-3, -q - 3), min(3, -q + 3) + 1):
                x, y = 27 * (q + r / 2), 23.4 * r
                n = max(abs(q), abs(r), abs(q + r))
                p.poly([(x + math.cos(T / 12 + i * T / 6) * 14, y + math.sin(T / 12 + i * T / 6) * 14) for i in range(6)], flat(("f0c050", "a87020", "c88c30", "7c5018")[n]), shade=False)
                p.poly([(x + math.cos(T / 12 + i * T / 6) * 8, y + math.sin(T / 12 + i * T / 6) * 8) for i in range(6)], flat(("fff0b0", "8c5a18", "a87428", "684210")[n]), shade=False)
    cut("stamp_queenseal", 220, seal, 0.8)
    strip("strip_hive", pal("7c5820", "946c2a", "ac8236"), rgb("402c0c"), rgb("ecc468"), 18, 601)


def sets_thunder():
    def circuit(p):
        c = flat("a8683c")
        for i in range(8):
            a = i * T / 8
            u, v = (math.cos(a), math.sin(a)), (math.cos(a + 0.3), math.sin(a + 0.3))
            p.limb((u[0] * 24, u[1] * 24), (u[0] * 60, u[1] * 60), 2.4, 2.4, c, shade=False)
            p.limb((u[0] * 60, u[1] * 60), (v[0] * 82, v[1] * 82), 2.4, 2.4, c, shade=False)
            p.oval(v[0] * 86, v[1] * 86, 6, 6, flat("80b0f0"))
        p.oval(0, 0, 24, 24, c, n=24)
        p.oval(0, 0, 18, 18, flat("222935"), n=24)
        star(p, 4, 15, 5, "a8d0ff")
    cut("stamp_circuit", 200, circuit, 0.75, [(94, 3, rgb("a8683c"), 0.7, 0)])


def sets_marrow():
    def spinal(p):
        for i in range(9):
            x = (i - 4) * 22
            w = 26 - abs(i - 4) * 2
            for s in (-1, 1):
                p.poly([(x - 4, s * 6), (x + 6, s * 6), (x + 2, s * w), (x - 6, s * (w + 5))], flat("a89a80"), shade=False)
            p.oval(x, 0, 9, 8, flat("c4b698"))
            p.oval(x, 0, 3.4, 3.4, flat("3c8c7c"))
    cut("stamp_spinal", 220, spinal, 0.62)
    strip("strip_marrow", pal("8c7e68", "a49680", "bcb096"), rgb("4a3e36"), rgb("f0e6cc"), 26, 611)


def sets_orrery():
    def dial(p):
        for i in range(60):
            a = i * T / 60
            r = 86 if i % 5 else 78
            p.limb((math.cos(a) * r, math.sin(a) * r), (math.cos(a) * 93, math.sin(a) * 93), 1.6 if i % 5 else 3.6, 1.6 if i % 5 else 3.6, flat("c8a050"), shade=False)
        star(p, 8, 62, 22, "8c7038")
        star(p, 4, 54, 16, "d8b464", T / 8)
        p.oval(0, 0, 14, 14, flat("1f3c42"), n=20)
        p.oval(0, 0, 8, 8, flat("5cd0c4"), n=20)
    cut("stamp_dial", 210, dial, 0.72, [(98, 4, rgb("c8a050"), 0.75, 0), (74, 2, rgb("c8a050"), 0.6, 0)])
    strip("strip_orrery", pal("6c5630", "846a3c", "9c8048"), rgb("2c2212"), rgb("ecd090"), 20, 621)
    r = 50
    img = Img(r * 2 + 8, r * 2 + 8)
    dome(img, r + 4, r + 4, r, pal("4a3a1c", "6c5630", "8c7040", "b09050", "e0c078"), 12, pal("1c3034", "48b8b0", "c8fff4"))
    img.save("set_bigwheel_%d" % (r * 2))


def sets_archive():
    def sigil(p):
        star(p, 7, 84, 50, "8c7444")
        star(p, 7, 74, 44, "2c3460")
        for i in range(7):
            a = i * T / 7
            p.oval(math.cos(a) * 58, math.sin(a) * 58, 6, 6, flat("d8b868"))
        p.poly([(-28, -20), (0, -15), (28, -20), (28, 18), (0, 23), (-28, 18)], flat("d8c8a0"), shade=False)
        p.limb((0, -15), (0, 23), 1.4, 1.4, flat("5c4a30"), shade=False)
        for i in range(5):
            for s in (-1, 1):
                p.limb((s * 5, -10 + i * 6), (s * 23, -12 + i * 6), 0.9, 0.9, flat("5c4a30"), shade=False)
    cut("stamp_sigil", 200, sigil, 0.75, [(94, 3, rgb("8c7444"), 0.7, 0)])

    def spines(img, at, long_, rnd):
        a = 2
        while a < long_ - 4:
            w = rnd.randrange(3, 7)
            c = rgb(rnd.choice(("6c2c34", "2c4468", "3c5a40", "7c5c30", "4c3458", "8c7c5c")))
            for q in range(a, min(long_, a + w - 1)):
                for b in range(3, 17):
                    if b not in (9, 10):
                        img.put(*at(q, b), blend(c, rgb("ffffff"), 0.16) if q == a else c)
                img.put(*at(q, 5), rgb("d8b868")) if w > 4 else None
            a += w
    strip("strip_archive", pal("3c2c1e", "4a3826", "5a442e"), rgb("1c140e"), rgb("947450"), 60, 631, spines)


def sets_glass():
    cs = ("c868a8", "48b0b8", "6c78d8", "d8a848")

    def rosace(p):
        for i in range(12):
            a = i * T / 12
            at = lambda r, t: (math.cos(a + t) * r, math.sin(a + t) * r)
            p.poly([at(92, -0.22), at(96, 0), at(92, 0.22), at(66, 0.2), at(66, -0.2)], flat(cs[i % 4]), shade=False)
            p.poly([at(60, 0), at(46, 0.24), at(24, 0), at(46, -0.24)], flat(cs[(i * 3 + 1) % 4]), shade=False)
        star(p, 6, 20, 9, "f0f8ff")
    cut("stamp_rosace", 210, rosace, 0.6, [(99, 3, rgb("10121c"), 0.9, 0), (63, 3, rgb("10121c"), 0.9, 0)])

    def panes(img, at, long_, rnd):
        for a in range(2, long_ - 2):
            for b in range(4, 16):
                img.put(*at(a, b), blend(rgb(cs[a // 25 % 4]), rgb("f8ffff"), 0.55 if (a + b) % 25 < 4 else 0.12))
    strip("strip_glass", pal("2c3444", "384456", "46566c"), rgb("10121c"), rgb("a8c4d4"), 25, 641, panes)


def sets_nadir():
    def disc(p):
        for i in range(24):
            a = i * T / 24
            r = 96 if i % 2 else 84
            p.poly([(math.cos(a) * r, math.sin(a) * r), (math.cos(a + 0.09) * 62, math.sin(a + 0.09) * 62), (math.cos(a - 0.09) * 62, math.sin(a - 0.09) * 62)], flat("9c98b0" if i % 2 else "6c6880"), shade=False)
        p.oval(0, 0, 60, 60, flat("d8d4e8"), n=40)
        p.oval(4, 3, 55, 55, flat("0c0c10"), n=40)
    cut("stamp_eclipse", 210, disc, 0.7)
    strip("strip_nadir", pal("24242c", "30303a", "3c3c48"), rgb("0a0a0c"), rgb("a8a4b8"), 34, 651)


NAMES = ("steppe", "hive", "thunder", "marrow", "orrery", "archive", "glass", "nadir")
LANDS = {n: (globals()["ground_" + n], globals()["sets_" + n]) for n in NAMES}
DEEPS = {n[5:]: globals()[n] for n in list(globals()) if n.startswith("deep_")}
