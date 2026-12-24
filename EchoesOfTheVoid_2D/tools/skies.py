"""The galaxy map: its backdrop, the eight planets in two sizes and the ship. Also the grounds of the places hidden inside planets.
Run through make_art.py."""
import math
import random

import make_art as A
from lands import BAYER, GH, GW, box, field, lay, mixed, pal, plates, relief, scratches, shape, tint
from make_art import Img, Pen, blend, ramp, rgb


def _cell(x, y, z, s):
    n = (x * 374761393 + y * 668265263 + z * 2147483647 + s * 1274126177) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFF) / 65535


def cloud(x, y, z, s):
    """Smooth random value at a point in space."""
    i, j, k = math.floor(x), math.floor(y), math.floor(z)
    f, g, h = (v * v * (3 - 2 * v) for v in (x - i, y - j, z - k))
    mix = lambda a, b, t: a + (b - a) * t
    face = lambda kk: mix(mix(_cell(i, j, kk, s), _cell(i + 1, j, kk, s), f), mix(_cell(i, j + 1, kk, s), _cell(i + 1, j + 1, kk, s), f), g)
    return mix(face(k), face(k + 1), h)


def rough(x, y, z, s, f):
    return cloud(x * f, y * f, z * f, s) * 0.55 + cloud(x * f * 2.1, y * f * 2.1, z * f * 2.1, s + 1) * 0.3 + cloud(x * f * 4.3, y * f * 4.3, z * f * 4.3, s + 2) * 0.15


# land from dark to light, then the sea or gap, then the light round the rim
WORLDS = {
    "ruins": (pal("2b3a2a", "44523a", "68704e", "959470"), pal("0f3436", "1c5a5a", "2f8078"), "9fe0c8"),
    "rime": (pal("5a7c98", "86a8c0", "b4d0e0", "eaf6fa"), pal("0a1c34", "123a5c", "2a6488"), "d8f4ff"),
    "dunes": (pal("6a3c26", "965a34", "c08048", "e8b478"), pal("4c2a20", "6c3a26", "8a4c2e"), "ffd8a0"),
    "city": (pal("1a2234", "26324a", "384862", "566a88"), pal("101624", "161e30", "1e283e"), "8ac0ff"),
    "bloom": (pal("16341e", "265228", "3f7a34", "76a84c"), pal("0e3a40", "1a5c5c", "2f8478"), "c8f0a0"),
    "ember": (pal("241a1c", "3a2a2a", "54403c", "7a5c50"), pal("8c2c12", "d8601c", "ffc058"), "ff9a58"),
    "tide": (pal("0c2c42", "154a62", "24708a", "4c9cac"), pal("dcecf0", "a4c8d0", "78a8b8"), "a8f0f4"),
    "rift": (pal("2a2638", "423c56", "625a7c", "9088ac"), pal("120e1e", "1e1830", "2c2444"), "c8a8ff"),
    "steppe": (pal("4a2c1a", "7c4c26", "b07c3c", "e0b468"), pal("3a2a24", "523a2c", "6c4c36"), "ffd8a0"),
    "hive": (pal("6c4210", "a06818", "d49a30", "ffd878"), pal("4c2c0c", "7c4a10", "b87818"), "ffe8a0"),
    "thunder": (pal("12161e", "1e2634", "344058", "5c7094"), pal("4a5674", "7886a4", "b0bcd4"), "a8c8ff"),
    "marrow": (pal("5c4a50", "8c787c", "bcaa9c", "f0e4cc"), pal("0c3830", "1c6858", "44b094"), "a8f0d8"),
    "orrery": (pal("4c3a1c", "80622c", "b89044", "f0cc80"), pal("0c2024", "16383c", "246064"), "80e8dc"),
    "archive": (pal("4c3c28", "7c6644", "b89c6c", "ecd8a8"), pal("0a1028", "162048", "2c3c78"), "c0ccff"),
    "glass": (pal("1c5464", "3c98a0", "8ce0dc", "f0ffff"), pal("4c2458", "8c4480", "d880b8"), "d0fff8"),
    "nadir": (pal("08080c", "141418", "26262e", "4c4c5c"), pal("040406", "08080c", "101014"), "f4f0ff"),
}


def planet(name, r):
    """One planet, lit from the upper left. r: its radius in pixels."""
    n = r * 2 + (28 if r > 30 else 12)
    mid = n / 2 - 0.5
    img = Img(n, n)
    land, sea, air = WORLDS[name]
    air = rgb(air)
    s = sum(map(ord, name))
    fine = 1 if r > 30 else 0

    def dither(x, y):
        return BAYER[(y & 3) * 4 + (x & 3)] / 16 - 0.47

    def ring(front):  # rime and dunes wear one
        wide = {"rime": (1.32, 1.2, 0.26), "dunes": (1.4, 1.22, 0.2), "orrery": (1.42, 1.3, 0.16), "nadir": (1.3, 1.24, 0.3)}.get(name)
        if not wide:
            return
        for y in range(n):
            for x in range(n):
                px, py = (x - mid) / r, (y - mid) / r
                a = -0.38
                u, v = px * math.cos(a) - py * math.sin(a), (px * math.sin(a) + py * math.cos(a)) / wide[2]
                d = math.hypot(u, v)
                if wide[1] < d < wide[0] and (v > 0) == front:
                    lit = 0.45 + 0.4 * (-u) + (0.2 if int(d * r) % 3 else -0.1) + dither(x, y) * 0.3
                    img.put(x, y, land[max(1, min(3, int(lit * 4)))][:3] + (255,))

    ring(False)
    for y in range(n):
        for x in range(n):
            px, py = (x - mid) / r, (y - mid) / r
            d = math.hypot(px, py)
            edge = 1.0
            if name == "rift":  # a rock, not a ball
                a = math.atan2(py, px)
                edge = 0.76 + 0.26 * cloud(math.cos(a) * 1.6 + 5, math.sin(a) * 1.6 + 5, 1, 9)
            if d > edge:
                if name != "rift" and d < 1.0 + 3.0 / r * (1.6 if fine else 0.7):
                    k = max(0.0, 0.55 - 0.45 * (px + py))
                    img.put(x, y, air[:3] + (int(130 * k),))
                continue
            z = math.sqrt(max(0.0, 1 - (d / edge) ** 2))
            light = max(0.0, -px * 0.56 - py * 0.6 + z * 0.58)
            u, v = px * math.cos(0.35) - py * math.sin(0.35), px * math.sin(0.35) + py * math.cos(0.35)
            h = rough(u + 3, v + 3, z + 3, s, 2.2)
            wet, tone = False, h
            if name == "dunes":
                tone = 0.5 + math.sin(v * 13 + h * 7) * 0.22 + (h - 0.5) * 0.7
                wet = abs(rough(u + 7, v + 2, z, s + 5, 1.8) - 0.5) < 0.022
            elif name == "rime":
                wet = abs(rough(u + 4, v + 1, z + 2, s + 3, 1.7) - 0.5) < 0.028
                tone = h * 0.8 + 0.28
            elif name == "ember":
                wet = abs(rough(u + 2, v + 6, z + 1, s + 8, 2.0) - 0.5) < 0.034
            elif name == "bloom":
                wet = abs(rough(u + 1, v + 4, z + 2, s + 2, 1.5) - 0.5) < 0.036
            elif name == "ruins":
                wet = h < 0.47
            elif name == "tide":  # storms wound round their eyes
                q = min(((u - a) ** 2 + (v - b) ** 2) ** 0.5 / c for a, b, c in ((-0.25, -0.2, 0.5), (0.4, 0.35, 0.34)))
                turn = math.sin(q * 15 - math.atan2(v + 0.2, u + 0.25) * 2 + h * 3)
                wet = (q < 1 and turn > 0.35) or rough(u * 0.7 + 9, v * 2.4, z, s + 4, 2.4) > 0.63
                tone = h * 0.9 + 0.1
            elif name == "steppe":  # wind drawn out in long streaks
                tone = rough(u * 0.8 + 3, v * 3.4 + h, z, s, 2.6) * 1.05
                wet = abs(rough(u + 5, v + 2, z, s + 6, 1.4) - 0.5) < 0.02
            elif name == "hive":  # built all over, cell on cell
                gx, gy = u / (z + 0.62) * 7.5, v / (z + 0.62) * 8.6
                row = math.floor(gy)
                ex, ey = abs((gx + (row % 2) * 0.5) % 1 - 0.5), abs(gy % 1 - 0.5)
                wet = max(ex * 1.05 + ey * 0.6, ey) > 0.45
                tone = 0.3 + _cell(math.floor(gx + (row % 2) * 0.5), row, 1, s) * 0.62
            elif name == "thunder":  # peaks over a sea of cloud
                wet = rough(u * 1.2 + 9, v * 2.2, z, s + 4, 2.2) > 0.46
                tone = h
            elif name == "marrow":  # ribbed from pole to pole
                q = math.sin(u * 15 + math.sin(v * 2.6) * 1.6)
                tone = 0.5 + q * 0.3 + (h - 0.5) * 0.4
                wet = q < -0.86 or abs(v + 0.06 * math.sin(u * 9)) < 0.045
            elif name == "orrery":  # rings inside rings
                q = math.hypot(u + 0.12, v + 0.1)
                wet = (q * 7.4) % 1 < 0.34 and abs(math.sin(math.atan2(v + 0.1, u + 0.12) * (3 + int(q * 7.4)))) > 0.24
                tone = 0.42 + ((q * 7.4) % 1) * 0.4 + (h - 0.5) * 0.24
            elif name == "archive":  # shelf over shelf
                q = (v + 0.05 * math.sin(u * 4)) * 11
                wet = q % 1 < 0.2 or h < 0.36
                tone = 0.25 + _cell(math.floor(u * 15 + math.floor(q) * 3), math.floor(q), 1, s) * 0.7
            elif name == "glass":  # cut like a stone
                gx, gy = u / (z + 0.5) * 3.2, v / (z + 0.5) * 3.2
                half = (gx % 1 + gy % 1) > 1
                q = _cell(math.floor(gx), math.floor(gy), int(half) + 1, s)
                wet = q > 0.62
                tone = 0.2 + q * 0.95 + (gx % 1 - gy % 1) * 0.14
            else:
                tone = h * 1.1 - 0.05
            if name == "city":
                tone = 0.35 + (h - 0.5) * 0.7
            shade = light * 1.05 + 0.02 + dither(x, y) * 0.12
            glows = name == "ember" and wet
            base = sea if wet else land
            c = base[max(0, min(len(base) - 1, int((tone if not wet else 0.5 + h * 0.5 - 0.2) * len(base) + dither(x, y) * 0.6)))]
            k = 1.0 if glows else (0.26 if shade < 0.16 else 0.5 if shade < 0.34 else 0.78 if shade < 0.58 else 1.0 if shade < 0.88 else 1.18)
            c = tuple(min(255, int(q * k + (10 if k < 0.5 and i == 2 else 0))) for i, q in enumerate(c[:3]))
            if name == "city":  # districts and avenues, lit most where it is night
                gx, gy = int((u / (z + 0.6)) * r * 0.62 + 60), int((v / (z + 0.6)) * r * 0.62 + 60)
                road = gx % 6 == 0 or gy % 6 == 0
                if (road and (gx * 7 + gy * 5) % 3 and shade < 0.75) or (not road and _cell(gx, gy, 1, 4) > 0.84):
                    lamp = ((255, 206, 120), (120, 220, 240), (200, 140, 250))[int(_cell(gx // 6, gy // 6, 2, 5) * 2.99)]
                    c = tuple(int(a + (b - a) * (0.8 if road else 0.6)) for a, b in zip(c, lamp))
            if name == "ruins" and not wet and fine:  # what the builders left can be seen from orbit
                q = math.hypot(u + 0.18, (v + 0.12) * 1.15)
                if abs(q - 0.36) < 0.018 or abs(q - 0.5) < 0.012:
                    c = tuple(min(255, int(a * 1.35)) for a in c)
            if name == "nadir":  # it stands before its own sun
                k = max(0.0, (d - 0.86) / 0.14) ** 2 * max(0.15, 0.62 - 0.4 * (px + py))
                c = tuple(int(a + (b - a) * min(1.0, k)) for a, b in zip(c, (244, 240, 255)))
                if _cell(int(u * 40 + 50), int(v * 40 + 50), 3, 8) > 0.988:
                    c = (255, 232, 170)
            if d > edge - 1.6 / r and name != "rift" and px + py < 0.3:
                c = tuple(int(a + (b - a) * 0.5) for a, b in zip(c, air))
            img.put(x, y, c + (255,))
    if name == "tide" and fine:  # platforms
        for a, b in ((-20, 14), (-13, 20), (-24, 22), (12, -22), (20, -16), (26, 2)):
            x, y = int(mid + a * r / 48), int(mid + b * r / 48)
            box(img, x, y, 3, 3, rgb("c8d8dc"))
            box(img, x + 1, y + 1, 1, 1, rgb("ffd070"))
    if name == "rift":  # a base cut into the rock, and pieces that never fell back
        k = r / 48
        for a, b, w, h, c in ((-10, -6, 17, 3, "38405c"), (-4, -14, 3, 17, "38405c"), (-8, -5, 2, 1, "9be7f2"), (-2, -5, 2, 1, "9be7f2"), (3, -5, 2, 1, "ffd070"), (-3, -11, 1, 2, "9be7f2"), (-3, 0, 1, 2, "ffd070")):
            box(img, int(mid + a * k), int(mid + b * k), max(1, round(w * k)), max(1, round(h * k)), rgb(c))
        for a, b, w in ((46, -26, 5), (52, -14, 3), (40, -38, 3), (-48, 32, 4), (-54, 22, 2), (30, 46, 3)):
            x, y, q = int(mid + a * k), int(mid + b * k), max(1, round(w * k))
            box(img, x, y, q, q, land[1])
            box(img, x, y, q, 1, land[3])
    ring(True)
    return img


def planets():
    names = list(WORLDS)
    for r, name in ((48, "planets"), (17, "planets_small")):
        cells = [planet(w, r) for w in names]
        n = cells[0].w
        out = Img(n * len(names), n)
        for i, c in enumerate(cells):
            out.blit(c, i * n, 0)
        out.save(name)


def galaxy():
    """Eight hundred light years in 860 x 520: two arms, dust lanes and a warm heart, in flat tones."""
    w, h = 860, 520
    img = Img(w, h)
    cold = pal("05060c", "080a14", "0c1020", "12172e", "1a1f40", "262850")
    warm = pal("05060c", "0a0912", "14101e", "221730", "38233e", "5a3a48")
    rnd = random.Random(4)
    for y in range(h):
        for x in range(w):
            px, py = (x - 380) / 430, (y - 262) / 300
            d = math.hypot(px, py * 1.15) + 0.001
            a = math.atan2(py * 1.15, px)
            arm = 0.5 + 0.5 * math.cos(2 * (a + math.log(d + 0.12) * 2.3) + 0.9)
            puff = cloud(x / 70, y / 70, 1, 3) * 0.6 + cloud(x / 26, y / 26, 2, 4) * 0.28 + cloud(x / 9, y / 9, 3, 5) * 0.12
            grain = BAYER[(y & 3) * 4 + (x & 3)] / 16 - 0.47
            v = (arm ** 1.4 * 0.85 + 0.15) * max(0.0, 1.2 - d) * 0.8 * (0.35 + puff) + max(0.0, 0.4 - d) ** 1.4 * 1.9 + puff * 0.2 - 0.03
            tones = warm if cloud(x / 130 + 4, y / 130, 5, 6) * 0.7 + max(0.0, 0.75 - d) * 0.8 + grain * 0.4 > 0.62 else cold
            k = max(0, min(5, int(v * 6 + grain)))
            img.put(x, y, tones[k])
            if rnd.random() < 0.0022 + v * 0.014:
                b = rnd.random()
                img.put(x, y, rgb(rnd.choice(("4a5478", "5a5078", "6a5a68"))) if b < 0.72 else rgb(rnd.choice(("9aa8d0", "c8b8d8", "d8c8a8"))) if b < 0.965 else rgb("f4f4ff"))
    for _ in range(26):  # a few near ones, with rays
        x, y, c = rnd.randrange(6, w - 6), rnd.randrange(6, h - 6), rgb(rnd.choice(("cfe0ff", "ffe0b0", "e4c8ff")))
        for q in range(-2, 3):
            tint(img, x + q, y, c, 1 - abs(q) * 0.34)
            tint(img, x, y + q, c, 1 - abs(q) * 0.34)
    img.save("galaxy")
    ship = Img(32, 32)  # the hero's own: seen from above, nose to the right
    p = Pen(ship, 16, 16, 0.0)
    for side in (-1, 1):
        p.poly([(-2, side * 3), (-8, side * 11), (-12, side * 11), (-9, side * 3)], A.GUN)
        p.limb((-12, side * 10.5), (-4, side * 10.5), 1.4, 1.4, A.BRONZE)
        p.oval(-9, side * 3.6, 3.6, 2.2, A.STEEL)
    p.poly([(12, 0), (4, -4), (-9, -3.6), (-9, 3.6), (4, 4)], A.STEEL)
    p.oval(3, 0, 3.6, 2.0, A.CAPE)
    p.limb((-7, 0), (-1, 0), 0.9, 0.9, A.AMBER, edge=False)
    ship.outline()
    ship.save("ship")


# ---- the grounds of the hidden places --------------------------------------------------------------------------------
def _moss(seed, cell, c, more=0.0):
    a, b = field(seed, cell), field(seed + 1, 15)
    return (lambda x, y: a[y][x] * 0.7 + b[y][x] * 0.3 + more if 0 <= x < GW and 0 <= y < GH else 0.0, rgb(c))


def _dots(img, n, colours, seed, size=(1, 2)):
    rnd = random.Random(seed)
    for _ in range(n):
        s = rnd.choice(size)
        box(img, rnd.randrange(GW), rnd.randrange(GH), s, s, rgb(rnd.choice(colours)))


def _roots(img, n, dark, mid, lit, seed):
    """Thick roots, round in the light."""
    rnd = random.Random(seed)
    for _ in range(n):
        x, y, a, w = rnd.randrange(GW), rnd.randrange(GH), rnd.random() * math.tau, rnd.choice((2, 3, 3, 4))
        for i in range(rnd.randrange(70, 190)):
            a += (rnd.random() - 0.5) * 0.4
            x += math.cos(a)
            y += math.sin(a)
            r = w * (1 - i / 200)
            for q in range(-w, w + 1):
                if abs(q) <= r:
                    px, py = int(x - math.sin(a) * q) % GW, int(y + math.cos(a) * q) % GH
                    img.put(px, py, dark if q >= r - 1 else lit if q < -r * 0.2 and q > -r + 0.6 else mid)


def deep_crypt():
    img = Img(GW, GH)
    A.pave(img, (0, 0, GW, GH), 32, 40, pal("22252e", "0b0c12", "6a7288"), random.Random(301), _moss(301, 70, "4a3470"))
    _dots(img, 500, ("8c6cc8", "5c4890"), 5)
    img.save("ground_deep_crypt")


def deep_magma():
    img = Img(GW, GH)
    wide, mid, fine = field(311, 92), field(312, 30), field(313, 9)
    lay(img, relief(mixed(mid, fine, 0.35), 2.0, 0.42, 0.08), pal("12151c", "1b202a", "272e3a", "38424f", "50606e"), None, 0.5)
    for y in range(GH):
        for x in range(GW):
            v = abs(wide[y][x] * 0.5 + mid[y][x] * 0.5 - 0.5)
            if v < 0.007:
                img.put(x, y, rgb("f08a34") if fine[y][x] > 0.5 else rgb("b8461a"))
            elif v < 0.02:
                img.put(x, y, rgb("3a1814"))
            elif wide[y][x] > 0.74 and fine[y][x] > 0.42:  # ice that has not melted yet
                img.put(x, y, blend(img.get(x, y), rgb("8fc4dc"), 0.34))
    img.save("ground_deep_magma")


def deep_tomb():
    img = Img(GW, GH)
    A.pave(img, (0, 0, GW, GH), 50, 40, pal("4a3a2a", "1e1610", "a08050"), random.Random(321))
    drift, fine = field(321, 110), field(322, 14)
    for y in range(GH):  # sand comes in where the roof lets it
        for x in range(GW):
            v = drift[y][x] * 0.8 + fine[y][x] * 0.2
            if v > 0.6:
                img.put(x, y, rgb(("6a4c30", "7c5c3a", "8c6c46")[int((math.sin(y * 0.33 + drift[y][x] * 40) * 0.5 + 0.5) * 2.99)]))
            elif v > 0.57 and (x + y) % 2:
                img.put(x, y, rgb("5c4229"))
    rnd = random.Random(8)
    for _ in range(60):  # turquoise set into the floor
        x, y = rnd.randrange(32) * 50 + 25, rnd.randrange(30) * 40 + 20
        if drift[min(GH - 1, y)][min(GW - 1, x)] < 0.58:
            for q in range(6):
                box(img, x - q, y - 5 + q, q * 2 + 1, 1, rgb("2c7c80"))
                box(img, x - q, y + 5 - q, q * 2 + 1, 1, rgb("1f5c62"))
            box(img, x - 1, y - 1, 3, 3, rgb("9be0dc"))
    img.save("ground_deep_tomb")


def deep_overgrown():
    img = Img(GW, GH)
    A.pave(img, (0, 0, GW, GH), 40, 40, pal("2a3340", "11161e", "76869c"), random.Random(331), _moss(331, 85, "2c5a30", 0.2))
    _roots(img, 120, rgb("1c2414"), rgb("3c4a26"), rgb("5c7038"), 33)
    _dots(img, 700, ("6fa04a", "4a7c3a", "38d8e8", "d8e070"), 6)
    img.save("ground_deep_overgrown")


def deep_crystal():
    img = Img(GW, GH)
    rnd = random.Random(341)
    base = relief(mixed(field(341, 40), field(342, 10), 0.3), 2.1, 0.44, 0.06)
    lay(img, base, pal("171428", "211c3a", "2f2850", "443a6c", "5f5490"), None, 0.45)
    for _ in range(520):  # crystal lying flat in the rock, each with one lit face
        x, y, a, s = rnd.randrange(GW), rnd.randrange(GH), rnd.random() * math.tau, rnd.randrange(4, 13)
        co, si = math.cos(a), math.sin(a)
        c = rgb(rnd.choice(("4a9cb8", "7a5cc8", "5c78d0", "b868c8")))
        for i in range(-s, s + 1):
            w = int(max(1, s * 0.32) * (1 - (abs(i) / s) ** 2) + 0.6)
            for q in range(-w, w + 1):
                img.put(int(x + co * i - si * q), int(y + si * i + co * q), blend(c, rgb("f0f4ff"), 0.45) if q < 0 else blend(c, rgb("100c20"), 0.42))
    scratches(img, 150, (12, 40), rgb("100e1e"), 34, 0.5, rgb("7064a4"))
    img.save("ground_deep_crystal")


def deep_reactor():
    img = Img(GW, GH)
    rnd = random.Random(351)
    plates(img, (0, 0, GW, GH), 40, 40, pal("232b2c", "273132", "1e2627"), rnd, rgb("7c9490"), rgb("0c1212"))
    wide, fine = field(351, 120), field(352, 9)
    for y in range(GH):  # what leaked, and what it did to the floor
        for x in range(GW):
            v = abs(wide[y][x] - 0.5) + (fine[y][x] - 0.5) * 0.03
            if v < 0.007:
                img.put(x, y, rgb("b8ffb0"))
            elif v < 0.018:
                img.put(x, y, rgb("48c078"))
            elif v < 0.036:
                img.put(x, y, blend(img.get(x, y), rgb("1f6a4c"), 0.6))
    for _ in range(34):  # warning paint round what was sealed
        x, y = rnd.randrange(38) * 40, rnd.randrange(28) * 40
        for i in range(80):
            for q in range(5):
                c = rgb("b08a30") if (i + q) // 6 % 2 else rgb("16161a")
                img.put((x + i) % GW, y + q, c)
                img.put((x + i) % GW, (y + 75 + q) % GH, c)
    img.save("ground_deep_reactor")


def deep_coral():
    img = Img(GW, GH)
    wide, mid, fine = field(361, 100), field(362, 24), field(363, 8)
    lay(img, relief(mixed(mid, fine, 0.4), 2.0, 0.46, 0.06), pal("1c2434", "2a3044", "3c3c54", "564c68", "786480"), None, 0.5)
    reef = shape(lambda x, y: wide[y][x] * 0.6 + mid[y][x] * 0.4 > 0.55)
    lay(img, relief(mixed(mid, fine, 0.55), 2.6, 0.5), pal("4a2440", "6c3450", "94485e", "c06a72"), reef, 0.5)
    rnd = random.Random(361)
    for _ in range(900):  # polyps, and the holes they left
        x, y, r = rnd.randrange(GW), rnd.randrange(GH), rnd.choice((2, 2, 3, 4))
        c = rgb(rnd.choice(("e89888", "58b8b0", "d8b078", "8c6cb0")))
        for a in range(-r, r + 1):
            for b in range(-r, r + 1):
                if a * a + b * b <= r * r + 1:
                    img.put(x + a, y + b, rgb("1a1424") if a * a + b * b < r * r * 0.3 else blend(c, rgb("1a1828"), 0.15 if a + b < 0 else 0.5))
    img.save("ground_deep_coral")


def deep_garden():
    img = Img(GW, GH)
    wide, mid, fine = field(371, 100), field(372, 32), field(373, 8)
    lay(img, [[(a * 0.5 + b * 0.3 + c * 0.2 - 0.5) * 1.3 + 0.46 for a, b, c in zip(p, q, r)] for p, q, r in zip(wide, mid, fine)], pal("12222a", "183036", "214440", "2f5c4a", "467c58"), None, 0.6)
    rnd = random.Random(371)
    for _ in range(9000):
        x, y = rnd.randrange(3, GW - 3), rnd.randrange(3, GH - 3)
        c = rgb(rnd.choice(("3c7058", "2c5a50", "5c9868", "35607c")))
        for k in (-2, 0, 2):
            img.put(x + k, y - abs(k) // 2, c)
        img.put(x, y + 1, rgb("0e1a20"))
    for x in range(0, GW, 200):  # the beds are still laid out as they were planted
        plates(img, (x, 0, x + 24, GH), 24, 24, pal("363c54", "3c425c"), rnd, rgb("98a4d0"), rgb("141624"))
    for y in range(0, GH, 200):
        plates(img, (0, y, GW, y + 24), 24, 24, pal("363c54", "3c425c"), rnd, rgb("98a4d0"), rgb("141624"))
    _dots(img, 900, ("e8a8d8", "a8c8f8", "f0e0a0"), 7, (1, 2, 2))
    img.save("ground_deep_garden")


DEEPS = {n: globals()["deep_" + n] for n in ("crypt", "magma", "tomb", "overgrown", "crystal", "reactor", "coral", "garden")}
