"""Weapons and what they turn into, at true size. python arms.py out_folder"""
import math
import os
import random
import sys
from multiprocessing import Pool

import foes
import heroes
import ink
from ink import Img, Lit, Mat, Pose, chain, hsh, load, noise, on, rgb
from places import BAYER, beam, box, compose, ragged, raw

T = math.tau
W, H = 220, 150
C = (W // 2, H // 2)
PAIRS = {}
STEEL = ("4c6470", "8cb4bc", "d4f0ec", "ffffff")
STORM = ("34489c", "6c98f0", "c4e4ff", "ffffff")
FIRE = ("6c2414", "c84c1c", "f8983c", "ffe49c")
VOID = ("3c2468", "7c50c0", "c49cf8", "ffffff")
SOOT = ("1c1820", "342c34", "504850", "746c70")
RUINS_SHADE, RUINS_SUN = "141c24", "ece8c8"


def pair(a, b, names, family, made, turns, who="wanderer"):
    def keep(fn):
        PAIRS[a] = dict(a=a, b=b, names=names, family=family, made=made, turns=turns, who=who, draw=fn)
        return fn
    return keep


# ---- marks that give light, drawn pixel by pixel
def put(o, x, y, hexa):
    o.put(int(x), int(y), rgb(hexa))


def band(pts, wide, cols, fade=True):
    """A thick stroke: the outside in the darkest tone, the heart in the lightest; its start breaks up."""
    def f(o):
        n = len(pts) - 1
        x0, x1 = int(min(p[0] for p in pts) - wide) - 1, int(max(p[0] for p in pts) + wide) + 2
        y0, y1 = int(min(p[1] for p in pts) - wide) - 1, int(max(p[1] for p in pts) + wide) + 2
        for y in range(max(0, y0), min(o.h, y1)):
            for x in range(max(0, x0), min(o.w, x1)):
                best, at = 9.0, 0
                for i in range(n):
                    (ax, ay), (bx, by) = pts[i], pts[i + 1]
                    dx, dy = bx - ax, by - ay
                    t = max(0, min(1, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy + 1e-6)))
                    k = (i + t) / n
                    r = max(0.6, wide * (k if fade else 1))
                    d = math.hypot(x - ax - dx * t, y - ay - dy * t) / r
                    if d < best:
                        best, at = d, k
                if best < 1 and (not fade or at > BAYER[(y % 4) * 4 + x % 4] / 40):
                    put(o, x, y, cols[min(len(cols) - 1, int((1 - best) * len(cols)))])
    return f


def smear(cx, cy, r0, r1, a0, a1, cols, seed=1):
    """What is left in the air behind a blade: thin and torn where it began, thick and white at the edge that cuts."""
    def f(o):
        for y in range(max(0, int(cy - r1) - 1), min(o.h, int(cy + r1) + 2)):
            for x in range(max(0, int(cx - r1) - 1), min(o.w, int(cx + r1) + 2)):
                r = math.hypot(x - cx, y - cy)
                t = (math.atan2(y - cy, x - cx) - a0) % T / (a1 - a0)
                if t > 1 or r > r1:
                    continue
                inner = r1 - (r1 - r0) * math.sin(min(1, t * 1.08) * math.pi * 0.62)
                if r < inner or t < hsh(int(r), 0, seed) * 0.42:
                    continue
                k = (r - inner) / (r1 - inner + 1e-6) * 0.62 + t * 0.55 - (0.25 if hsh(int(r), 3, seed) > 0.72 else 0)
                put(o, x, y, cols[max(0, min(len(cols) - 1, int(k * len(cols))))])
    return f


def bolt(a, b, seed, cols=STORM, wide=1, kids=2):
    """Lightning goes in short straight runs; it never curves."""
    rnd = random.Random(seed)
    def path(p, q, wild):
        pts = [p, q]
        for _ in range(4):
            out = [pts[0]]
            for u, v in zip(pts, pts[1:]):
                l = math.hypot(v[0] - u[0], v[1] - u[1])
                out += [((u[0] + v[0]) / 2 + rnd.uniform(-wild, wild) * l, (u[1] + v[1]) / 2 + rnd.uniform(-wild, wild) * l), v]
            pts = out
        return pts
    main = path(a, b, 0.2)
    kidl = []
    for i in range(kids):
        s = main[rnd.randrange(3, len(main) - 3)]
        t = math.atan2(b[1] - a[1], b[0] - a[0]) + rnd.choice((-1, 1)) * rnd.uniform(0.6, 1.1)
        kidl.append(path(s, on(t, rnd.uniform(12, 26), *s), 0.2))
    def f(o):
        for k in kidl:
            band(k, 0.9, cols[1:3], False)(o)
        band(main, wide + 1.2, cols[:2], False)(o)
        band(main, wide, cols[2:], False)(o)
    return f


def blast(x, y, r, seed, age=0.4, cols=FIRE):
    """A blast is lumps of burning stuff with smoke behind them, never a disc. age 0 flash, 0.5 fire, 1 smoke."""
    def f(o):
        for yy in range(int(y - r * 1.4), int(y + r * 1.4)):
            for xx in range(int(x - r * 1.4), int(x + r * 1.4)):
                d, t = math.hypot(xx - x, yy - y) / r, math.atan2(yy - y, xx - x)
                edge = 0.72 + 0.5 * (noise(math.cos(t) * 2.2 + 9, math.sin(t) * 2.2 + 9, seed) - 0.3)
                n = noise(xx / (r * 0.24), yy / (r * 0.24), seed + 2)
                if d > edge:
                    continue
                heat = (1 - d / edge) * 1.25 + (n - 0.5) * 1.1 - age * 0.75 + 0.35 + (y - yy) / r * 0.12
                if heat > 0.12:
                    put(o, xx, yy, cols[min(3, int(heat * 3.6))])
                elif n > 0.3 + d * 0.3:
                    put(o, xx, yy, SOOT[min(3, int(n * 3 + (1 if yy < y else 0)))])
        rnd = random.Random(seed)
        for i in range(int(r * 0.8)):
            t, l = rnd.uniform(0, T), r * rnd.uniform(0.95, 1.5)
            q = on(t, l, x, y)
            put(o, *q, cols[2 + i % 2])
            put(o, *on(t, l - 1.5, x, y), cols[1])
    return f


def scorch(x, y, r, seed=1, hexa="16141a"):
    def f(o):
        c = rgb(hexa)
        for yy in range(int(y - r * 1.5), int(y + r * 1.5)):
            for xx in range(int(x - r * 1.5), int(x + r * 1.5)):
                if 0 <= xx < o.w and 0 <= yy < o.h:
                    d, t = math.hypot(xx - x, yy - y) / r, math.atan2(yy - y, xx - x)
                    k = 1 - d * (0.7 + 0.6 * hsh(int(t * 7) + 30, 0, seed))
                    if k > 0:
                        k = min(0.8, math.ceil(k * 3) / 3)
                        p = o.get(xx, yy)
                        o.put(xx, yy, tuple(int(p[j] * (1 - k) + c[j] * k) for j in range(3)))
    return f


def crack(pts, wide=2, glow=None):
    def f(o):
        band(pts, wide + 1.4, ("0c0a0e",), False)(o)
        if glow:
            band(pts, wide * 0.55, (glow,), False)(o)
    return f


def thing(fn, x, y, size=64, tall=0.7, turn=0.0):
    return (raw(fn, size, RUINS_SHADE, RUINS_SUN, None, turn), x, y, tall)


def slabs(pts, seed, big=7, mat=None):
    """The floor broken up along a line, each piece tipped away from it."""
    rnd = random.Random(seed)
    m = mat or Mat("stone", "7c7a6c", "4a6c44", 0.3, 6)
    out = []
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        a = math.atan2(y1 - y0, x1 - x0)
        l = math.hypot(x1 - x0, y1 - y0)
        for s in (-1, 1):
            d = 0
            while d < l:
                r = big * rnd.uniform(0.6, 1.2)
                q = on(a + s * math.pi / 2, r * 0.9 + 2, x0 + (x1 - x0) * d / l, y0 + (y1 - y0) * d / l)
                def f(p, r=r, s=s, a=a, k=rnd.random()):
                    p.plate(ragged(r, 5, int(k * 999), 0.3), m, 3 + r * 0.5, 1.8, tip=(math.cos(a + s * 1.57) * 0.5, math.sin(a + s * 1.57) * 0.5))
                out.append(thing(f, *q, 32, 0.6))
                d += r * 1.7
    return out


def ring(n, r, off=0.0, x=C[0], y=C[1]):
    return [on(off + i * T / n, r, x, y) for i in range(n)]


FOE_AT = [(172, 40), (188, 82), (158, 118), (52, 118), (30, 74), (62, 34)]


# ---- the pairs: each gives (things, under, over, lamps)
@pair("arc", "glaive", ("Arc Blade", "Eclipse Glaive"), "Edge", "The smear left by a real blade: torn where it began, white where it cuts", "The blade never stops. A full wheel of steel, and it sheds crescents that keep turning")
def f(up):
    if not up:
        return [], [], [smear(*C, 26, 50, -0.9, 1.0, STEEL)], [(150, 76, 60, "8cd8dc", 0.35)]
    over = [smear(*C, 24, 46, 0.4 + k * T / 3, 0.4 + k * T / 3 + 1.95, STEEL, k + 2) for k in range(3)]
    over += [smear(*on(t, 60, *C), 6, 15, t + 0.4, t + 3.4, STEEL, 7 + i) for i, t in enumerate((-0.4, 1.3, 3.0, 4.6))]
    return [], [], over, [(*C, 90, "8cd8dc", 0.4)]


@pair("chain", "tempest", ("Storm Coil", "Tempest"), "Storm", "Lightning in straight broken runs that leaves a burnt print where it stood", "It stops jumping and starts falling: the sky itself strikes, and the burns join up", "nyx")
def f(up):
    if not up:
        q = [C, FOE_AT[1], FOE_AT[2], FOE_AT[3]]
        return [], [scorch(*p, 9, i) for i, p in enumerate(q[1:])], [bolt(a, b, i + 3) for i, (a, b) in enumerate(zip(q, q[1:]))], [(*p, 40, "8cb8ff", 0.5) for p in q[1:]]
    spots = [(172, 40), (158, 118), (52, 112), (62, 34), (190, 90), (24, 80)]
    over = []
    for i, (x, y) in enumerate(spots):
        for k in range(5):
            over.append(bolt((x, y), on(k * T / 5 + i, 15 + (k * 7 + i * 3) % 12, x, y), i * 9 + k, kids=0, wide=0.8))
        over.append(band([(x + 14 + i * 2, y - 78), (x + 3, y - 60), (x + 11, y - 54), (x - 4, y - 34), (x + 6, y - 29), (x - 3, y - 11), (x, y)], 3.6, STORM, False))
    return [], [scorch(x, y, 20, i) for i, (x, y) in enumerate(spots)], over, [(x, y, 54, "8cb8ff", 0.6) for x, y in spots]


def mine(p):
    p.oval(0, 0, 8, 8, foes.IRO, 2, high=0.6)
    for k in range(5):
        p.tube([on(k * T / 5, 6), on(k * T / 5, 11)], [2, 1.4], foes.PNT, 3, smooth=False)
    p.oval(0, 0, 4, 4, foes.PNT, _z(p))
    p.lamp(0, 0, 1.3, Lit("ff8a4c"))


def _z(p):
    return None


@pair("mines", "minefield", ("Void Mines", "Minefield"), "Blast", "Riveted pots you can count, set down with a thud", "The pots are wired together. One goes and the wire carries it round the ring", "brann")
def f(up):
    if not up:
        q = [(76, 104), (52, 70), (84, 38)]
        return [thing(mine, x, y, 32) for x, y in q], [scorch(168, 98, 22)], [blast(168, 98, 34, 5, 0.3)], [(168, 98, 60, "ff9a4c", 0.7)]
    q = ring(9, 52, 0.2)
    q = [(x * 1.0, C[1] + (y - C[1]) * 0.96) for x, y in q]
    def wire(o):
        for a, b in zip(q, q[1:] + q[:1]):
            band([a, ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2 + 3), b], 1.2, ("241c1c", "8c6438"), False)(o)
    gone = (0, 1, 2)
    return [thing(mine, *q[i], 32) for i in range(9) if i not in gone], [wire] + [scorch(*q[i], 24, i) for i in gone], [blast(*q[i], 33 - i * 4, 11 + i, 0.7 - i * 0.3) for i in gone] + [band([q[2], q[3]], 1.6, FIRE[1:], True)], [(*q[i], 66, "ff9a4c", 0.6) for i in gone]


def star(r, seed):
    def f(p):
        p.plate(ragged(r, 8, seed, 0.2), Mat("stone", "5c4c54", "a0502c", 0.3, 5), 12, r * 0.45)
        p.line([(-r * 0.5, r * 0.2), (0, -r * 0.1), (r * 0.4, r * 0.3)], Lit("ff9a3c"), 2)
    return f


@pair("meteor", "cataclysm", ("Starcall", "Cataclysm"), "Blast", "A stone with a shadow that grows before it lands. The floor breaks up around it", "The sky lets go of all of them. Between the craters the floor no longer lies flat")
def f(up):
    if not up:
        x, y = 166, 88
        return [thing(star(10, 3), x, y, 48)] + slabs([on(k * T / 7, 22, x, y) for k in range(8)], 4, 6), [scorch(x, y, 27)], [band([(x + 52, y - 80), (x + 26, y - 40), (x + 6, y - 9)], 7, FIRE)], [(x, y, 60, "ff9a4c", 0.7)]
    spots = [(170, 44, 13), (156, 112, 11), (48, 104, 14), (58, 36, 10)]
    things = [thing(star(r, i), x, y, 56) for i, (x, y, r) in enumerate(spots)]
    for i, (x, y, r) in enumerate(spots):
        things += slabs([on(k * T / 7, r * 2, x, y) for k in range(8)], i, 6)
    return things, [scorch(x, y, r * 2.7, i) for i, (x, y, r) in enumerate(spots)], [band([(x + 40, y - 62), (x + 20, y - 31), (x + 6, y - 8)], 8, FIRE) for x, y, r in spots[:3]] + [blast(58, 36, 20, 4, 0.8)], [(x, y, 66, "ff9a4c", 0.7) for x, y, r in spots]


def shard(l, hexa="5c4c94"):
    def f(p):
        p.plate([(l, 0), (l * 0.1, -l * 0.42), (-l * 0.7, -l * 0.1), (-l * 0.2, l * 0.36)], Mat("glass", hexa), 10, l * 0.26)
        p.line([(l * 0.8, 0), (-l * 0.4, -l * 0.02)], Lit("ffe49c"))
    return f


@pair("shards", "constellation", ("Void Shards", "Shard Constellation"), "Star", "Dark glass splinters with one lit vein. They hang in the air and throw a shadow", "Eight splinters of eight sizes hold a figure in the sky. Lines are drawn only when one fires", "aster")
def f(up):
    if not up:
        q = [on(t, 34, *C) for t in (0.4, 2.5, 4.6)]
        return [thing(shard(9), x, y, 32, 1.1, t) for (x, y), t in zip(q, (0.4, 2.5, 4.6))], [], [band([q[0], on(0.35, 62, *C)], 1.8, ("8c6c3c", "ffe49c", "ffffff"))], []
    rs = (40, 56, 34, 60, 44, 54, 36, 58)
    q = [on(i * T / 8 + 0.2, r * 1.05, C[0], C[1]) for i, r in enumerate(rs)]
    q = [(x, C[1] + (y - C[1]) * 0.92) for x, y in q]
    def lines(o):
        for a, b in ((0, 1), (1, 3), (3, 4), (4, 6), (6, 0)):
            (ax, ay), (bx, by) = q[a], q[b]
            n = int(math.hypot(bx - ax, by - ay))
            for i in range(8, n - 8):
                if i % 5 < 2:
                    put(o, ax + (bx - ax) * i / n, ay + (by - ay) * i / n, "e8cc94")
    return [thing(shard(8 + (i * 5 % 4) * 2.4, ("5c4c94", "44609c")[i % 2]), x, y, 44, 1.1, i * T / 8 + 0.2) for i, (x, y) in enumerate(q)], [], [lines] + [band([q[i], on(i * T / 8 + 0.2, 84, *C)], 2, ("8c6c3c", "ffe49c", "ffffff")) for i in (0, 3, 5)], [(*q[i], 30, "ffe49c", 0.4) for i in (0, 3, 5)]


@pair("rampart", "citadel", ("Rampart", "Citadel"), "Wall", "A slab of gate, iron and oak, that swings to where the danger is", "Four pieces of the same fallen gate walk round you with a tower at each corner", "cassia")
def f(up):
    def gate(n, tower):
        def g(p):
            for k in range(n):
                y = (k - (n - 1) / 2) * 11
                box(p, 0, y, 9, 10.4, Mat("wood", "7c5c44", "4a6c44", 0.2, 5), 6, 1.4)
            for y in (-n * 3.4, n * 3.4):
                box(p, 0, y, 11, 3, foes.PLA, 12, 0.8)
            if tower:
                box(p, 0, -n * 5.5 - 5, 15, 14, Mat("stone", "9c9a8c", "4a6c44", 0.3, 5), 8, 2.4)
                box(p, 0, -n * 5.5 - 5, 7, 6, Mat("plain", "2c2c30"), None, 1)
        return g
    if not up:
        x, y = on(0.1, 27, *C)
        return [thing(gate(4, False), x, y, 64, 0.8, 0.1)], [], [band([(196, 66), (172, 74), (150, 79)], 2.4, VOID), band([(148, 82), (170, 96), (190, 116)], 1.8, STEEL)], [(146, 80, 26, "c4e4ff", 0.5)]
    return [thing(gate(5, True), *on(k * T / 4 + 0.3, 42, *C), 96, 0.9, k * T / 4 + 0.3) for k in range(4)], [], [band([on(t, 50, *C), on(t + s * 0.12, 82, *C)], 1.8, STEEL) for t in (0.5, 2.0, 3.8) for s in (-1, 0, 1)], [(*on(t, 50, *C), 24, "c4e4ff", 0.5) for t in (0.5, 2.0, 3.8)]


@pair("anvil", "moonfall", ("Chain Anvil", "Moonfall"), "Weight", "An anvil on a chain. The chain has links, the floor gets scored", "The anvil has been traded for two dead moons, too heavy for the chain, and they leave a trench", "dorn")
def f(up):
    def arcline(r, a0, a1):
        return [on(a0 + (a1 - a0) * i / 14, r, *C) for i in range(15)]
    if not up:
        q = on(0.7, 48, *C)
        def ch(p):
            chain(p, [(-42, 0), (-20, 3), (-6, 0)], foes.IRO, 1.6)
            p.plate([(11, -8), (4, -5), (-4, -5), (-9, -9), (-9, 9), (-4, 5), (4, 5), (11, 8)], Mat("iron", "6c7084", "a05c38", 0.24, 4), 9, 2.4)
        return [thing(ch, *q, 112, 0.8, 0.7)], [crack(arcline(48, -1.4, 0.5), 1.6)], [smear(*C, 38, 58, -1.0, 0.5, ("5c5450", "8c8078", "b8a898"))], []
    def moon(seed, hexa):
        def g(p):
            chain(p, [(-46, 0), (-30, 4), (-14, 0)], foes.IRO, 2)
            p.oval(0, 0, 18, 18, Mat("stone", hexa, "8c8494", 0.3, 7), 8, high=0.9)
            for k in range(6):
                x, y = on(k * 2.4 + seed, 4 + k * 2.1)
                p.oval(x, y, 4.4 - k * 0.4, 4 - k * 0.4, Mat("stone", "a49c98"), None, high=0.1)
                p.line([on(2.3 + j * 0.3, 4 - k * 0.4, x, y) for j in range(6)], -0.35)
        return g
    things = [thing(moon(1, "d4ccb8"), *on(0.5, 52, *C), 132, 0.8, 0.5), thing(moon(3, "b4b0c0"), *on(3.7, 52, *C), 132, 0.8, 3.7)]
    for a in (-1.5, 1.7):
        things += slabs([on(a + k * 0.24, 53, *C) for k in range(8)], int(a * 9) + 30, 5)
    return things, [crack(arcline(53, a, a + 1.9), 5) for a in (-1.7, 1.5)], [smear(*C, 40, 70, a, a + 1.6, ("5c5450", "8c8078", "b8a898"), 4) for a in (-1.4, 1.8)], []


def spike(l, seed):
    def f(p):
        p.plate([(-l * 0.5, -l * 0.3), (l * 0.2, -l * 0.34), (l, 0), (l * 0.1, l * 0.3), (-l * 0.5, l * 0.24)], foes.ICE, 4 + l * 0.3, l * 0.3)
        p.line([(-l * 0.4, 0), (l * 0.8, 0)], 0.3)
    return f


@pair("rimefan", "winter", ("Rime Fan", "Dead of Winter"), "Cold", "Ice grows out of the floor in plates, away from you, and stays a moment", "A whole ring of it, thicker on the side the wind came from, with what it caught still inside")
def f(up):
    rnd = random.Random(4)
    out = []
    for r in ((26, 38, 51, 65) if not up else (26, 38, 50, 62)):
        n = int(r / 7) if not up else int(r / 4.4)
        for i in range(n):
            t = (0.15 + (i / max(1, n - 1) - 0.5) * 1.3) if not up else i * T / n + r
            l = 4 + r * 0.13 + rnd.uniform(-1, 3) + (3 * math.cos(t) if up else 0)
            out.append(thing(spike(l, i), *on(t, r + rnd.uniform(-3, 3), *C), 40, 0.8, t + rnd.uniform(-0.3, 0.3)))
    def frost(o):
        for y in range(o.h):
            for x in range(o.w):
                d, t = math.hypot(x - C[0], y - C[1]), math.atan2(y - C[1], x - C[0])
                if 18 < d < 74 and (up or abs(t - 0.15) < 0.75) and noise(x / 6, y / 6, 3) > 0.32 + d / 260:
                    p = o.get(x, y)
                    o.put(x, y, tuple(int(p[j] * 0.45 + (150, 196, 220)[j] * 0.45) for j in range(3)))
    return out, [frost], [], [(*C, 80, "8cd8f0", 0.25)]


@pair("legion", "host", ("Legion", "Host of Echoes"), "The fallen", "The dead stand up in salvage harness: grey, patched, with your lamp on their backs", "They march in ranks behind a standard, and go off one by one when their time is up", "maren")
def f(up):
    def risen(p, a):
        pal = dict(MOSSY=foes.MOSSY)
        foes.feet(p, a, (7, 1, -6), 6, 6, 1.3, Mat("hide", "6c8474"))
        p.oval(-2, 0, 10, 7, Mat("hide", "8ca494", "5c6c64", 0.3, 4), 3)
        p.oval(8, 1, 4, 3.5, Mat("hide", "8ca494"), 4)
        for x in (-6, 1):
            p.line([(x, -6), (x, 6)], "4c3c34", 2)
        p.oval(-3, 0, 3, 3, foes.BRA, None)
        p.lamp(-3, 0, 1.5, Lit("8cffc0"))
    q = [(148, 58, -0.4), (150, 92, 0.2), (76, 96, 2.8)] if not up else [(140 + i * 22, 34 + j * 26 + i * 4, 0.0) for i in range(3) for j in range(4)]
    th = [((raw(risen, 48, RUINS_SHADE, RUINS_SUN, Pose(t=i * 0.3 % 1), t)), x, y, 0.5) for i, (x, y, t) in enumerate(q)]
    if up:
        def flag(p):
            p.tube([(-20, 0), (16, 0)], 1.4, foes.WOO, 20, smooth=False)
            p.plate([(14, 1), (-4, 3), (-8, 20), (2, 16), (12, 22)], Mat("cloth", "4c9c74", "2c5c4c", 0.3, 5), 20, 1.4, True, puff=0.3)
        th.append(thing(flag, 128, 74, 64, 1.0, -0.4))
        return th, [scorch(196, 118, 17)], [blast(196, 118, 17, 3, 0.4, ("1c4c3c", "3c9c74", "8cf0bc", "f0fff4"))], [(196, 118, 40, "8cffc0", 0.5)]
    return th, [], [], []


@pair("sunder", "faultline", ("Earthsplitter", "Faultline"), "Ground", "Paving stands up along the crack and stays tipped", "The crack forks, and there is a drop under it with something moving at the bottom")
def f(up):
    a = [(118, 80), (140, 84), (160, 78), (182, 88), (206, 84)]
    if not up:
        return slabs(a, 3, 6), [crack(a, 1.8)], [], []
    b, c = [(160, 78), (174, 58), (194, 46), (212, 24)], [(160, 78), (172, 100), (192, 114), (206, 138)]
    d = [(102, 80), (80, 92), (56, 90), (30, 106), (8, 104)]
    e = [(56, 90), (44, 70), (22, 58)]
    allp = [a, b, c, d, e]
    return sum((slabs(q, i, 7.4) for i, q in enumerate(allp)), []), [crack(q, 4.6, "3c8c94") for q in allp], [], [(182, 86, 44, "5cd0d0", 0.35), (56, 90, 40, "5cd0d0", 0.35)]


def hornet(k):
    def f(p, a):
        p.oval(-6 * k, 0, 6 * k, 3.4 * k, foes.GOL, 10)
        for x in (-9, -6, -3):
            p.line([(x * k, -3 * k), (x * k, 3 * k)], "4c2c1c")
        p.plate([(1, -2 * k), (-3 * k, -9 * k), (-7 * k, -8 * k)], foes.WIN, 13, 1)
        p.plate([(1, 2 * k), (-3 * k, 9 * k), (-7 * k, 8 * k)], foes.WIN, 13, 1)
        p.oval(1.5 * k, 0, 3 * k, 2.8 * k, foes.DRK, 14)
        if k > 1:
            p.oval(1.5 * k, 0, 1.6 * k, 1.6 * k, foes.GOL, None)
        p.tube([(-11 * k, 0), (-15 * k, 0)], [1.2 * k, 0.6], foes.DRK, 10, smooth=False)
    return f


@pair("hornets", "swarmlord", ("Hornet Volley", "Swarmlord"), "Living", "Hornets you can tell apart, each with its own path and a drop of shadow under it", "Nine as big as cats, crowned, flying in a wedge. What they sting swells", "vesna")
def f(up):
    if not up:
        q = [(146, 52, -0.5), (156, 80, 0.1), (140, 104, 0.8), (74, 54, 3.6), (68, 92, 2.6)]
        return [(raw(hornet(0.8), 40, RUINS_SHADE, RUINS_SUN, Pose(), t), x, y, 1.0) for x, y, t in q], [], [], []
    q = [(182, 72, 0.0)] + [(182 - i * 17, 72 + s * i * 14, s * -0.1) for i in range(1, 5) for s in (-1, 1)]
    return [(raw(hornet(1.35), 60, RUINS_SHADE, RUINS_SUN, Pose(), t), x, y, 1.1) for x, y, t in q], [], [], []


@pair("briar", "wildwood", ("Briar Root", "Wildwood"), "Living", "A root comes up through the joints of the paving, takes hold, and looks for the next one", "The roots thicken into trunks and flower where something fell", "thessaly")
def f(up):
    def root(pts, w, seed, leaf):
        def g(p):
            q = [(x - C[0], y - C[1]) for x, y in pts]
            p.tube(q, [w, w * 0.8, w * 0.7, w * 0.3][:len(q)] if len(q) == 4 else w, foes.BRK, 3)
            cv = ink.curve(q, step=4)
            for i, (x, y) in enumerate(cv[1:-1]):
                t = i * 2.3 + seed
                p.tube([(x, y), on(t, w + 4, x, y)], [1.4, 0.6], Mat("bone", "d8cc9c"), 6, smooth=False)
                if leaf and i % 3 == 0:
                    p.plate(ragged(4 + w * 0.6, 7, i, 0.3, *on(t + 2, w + 2, x, y)), foes.LEF, 9, 1.4, True, puff=0.6)
                if leaf and i % 5 == 2:
                    x, y = on(t + 1, w, x, y)
                    p.oval(x, y, 3, 3, Mat("plain", "e484a4"), 14, high=0.4)
                    p.rivets([(x, y)], "fff0c0")
        return thing(g, *C, 220, 0.6)
    if not up:
        return [root([C, (134, 66), (156, 60), FOE_AT[0]], 3, 1, False), root([FOE_AT[0], (184, 56), (180, 68), FOE_AT[1]], 2.4, 2, False)], [], [], []
    return [root([C, on(t + 0.3, 26, *C), on(t - 0.25, 48, *C), on(t + 0.1, 74, *C)], 5, i, True) for i, t in enumerate((0.1, 0.95, 2.1, 3.0, 4.0, 5.3))], [], [], []


def dronefig(big):
    def f(p):
        k = 1.7 if big else 1
        p.oval(0, 0, 7 * k, 6 * k, foes.PLA, 10, high=0.7)
        for s in (-1, 1):
            p.tube([(0, s * 5 * k), (-3 * k, s * 11 * k)], 1.4 * k, foes.CHR, 11, smooth=False)
            p.oval(-3 * k, s * 12 * k, 4 * k, 4 * k, foes.CHR, 12, high=0.2)
        p.tube([(5 * k, 0), (12 * k, 0)], 1.8 * k, foes.TAR, 9, smooth=False)
        if big:
            p.plate([(10, -9), (-10, -10), (-13, 0), (-10, 10), (10, 9), (5, 0)], foes.PLA, 18, 2.4)
            p.plate([(2, -4), (-7, -4), (-7, 4), (2, 4)], Mat("iron", "b08c3c", "6c4c3c", 0.3, 4), 22, 1)
            p.tube([(5, -7), (17, -8)], 2, foes.TAR, 14, smooth=False)
        p.lamp(3 * k, 0, 1.5, Lit("7ff0e0"))
    return f


@pair("drone", "warden", ("Sentinel Drone", "Warden Drones"), "Machine", "One small patched machine with two fans and a shadow", "Two armoured carriers with a mending line between them and you")
def f(up):
    if not up:
        return [thing(dronefig(False), 134, 54, 48, 1.4, 0.3)], [], [band([(150, 59), (170, 66), (184, 71)], 1.6, STEEL), band([(168, 68), (186, 74)], 1.4, STEEL)], []
    def hose(o):
        for p in ((150, 44), (70, 108)):
            band([p, ((p[0] + C[0]) / 2 + 4, (p[1] + C[1]) / 2 + 7), C], 1.5, ("1c3c34", "5cc89c", "d8ffe8"), False)(o)
    return [thing(dronefig(True), 150, 44, 72, 1.4, 0.35), thing(dronefig(True), 70, 108, 72, 1.4, 2.9)], [], [hose, band([(172, 53), (198, 64)], 3, STEEL), band([(172, 46), (200, 55)], 2.4, STEEL), band([(48, 113), (22, 118)], 3, STEEL)], [(160, 48, 30, "8cf0e0", 0.35)]


@pair("orb", "maelstrom", ("Storm Orb", "Maelstrom"), "Storm", "A glass float with weather inside it. Sparks come off where it scrapes the floor", "The glass broke. Two holes, with paving, dust and whoever was near going round them")
def f(up):
    if not up:
        def g(p):
            p.oval(0, 0, 13, 13, Mat("glass", "5c84b4"), 6, high=1)
            p.oval(-1, 0, 8, 7, foes.CLD, None, high=0.5)
            p.line([(-4, -2), (0, 1), (-2, 3), (4, 5)], Lit("e4f4ff"))
        return [thing(g, 158, 82, 48, 1.0)], [scorch(150, 86, 14)], [bolt((166, 92), (184, 112), 2, kids=1), bolt((168, 76), (188, 58), 5, kids=1)], [(158, 82, 46, "8cb8ff", 0.5)]
    th, un, ov = [], [], []
    for cx, cy, s in ((160, 66, 1), (56, 88, 4)):
        un.append(scorch(cx, cy, 40, s, "0c0a18"))
        for i in range(17):
            t, r = i * 1.35, 13 + i * 1.7
            m = Mat("stone", "7c7a6c", "4a6c44", 0.3, 6)
            th.append(thing(lambda p, i=i: p.plate(ragged(2 + i % 4 * 1.4, 5, i, 0.3), m, 6, 1.2), *on(t, r, cx, cy), 20, 0.5 + i * 0.05))
        ov += [smear(cx, cy, 11, 32, s + k * T / 3, s + k * T / 3 + 1.7, VOID[:3], k + s) for k in range(3)]
        def hole(o, cx=cx, cy=cy):
            for y in range(cy - 10, cy + 11):
                for x in range(cx - 10, cx + 11):
                    if math.hypot(x - cx, y - cy) < 9.5:
                        put(o, x, y, "08060e" if math.hypot(x - cx, y - cy) < 8 else "c49cf8" if y < cy else "5c3c98")
        ov.append(hole)
    return th, un, ov, []


@pair("dice", "jackpot", ("Gambler's Dice", "Jackpot"), "Chance", "Two bone dice as big as heads. They bounce, and the pips are the damage", "Three, and when they agree the floor pays out")
def f(up):
    def die(n, hexa="e8dcbc"):
        spots = {1: [(0, 0)], 2: [(-1, -1), (1, 1)], 3: [(-1, -1), (0, 0), (1, 1)], 5: [(-1, -1), (1, -1), (0, 0), (-1, 1), (1, 1)], 6: [(-1, -1), (1, -1), (-1, 0), (1, 0), (-1, 1), (1, 1)]}[n]
        def g(p):
            box(p, 0, 0, 21, 21, Mat("bone", hexa, "b89c6c", 0.2, 5), 8, 3.6)
            for x, y in spots:
                p.oval(x * 5, y * 5, 2, 2, Mat("plain", "7c2c34"), None, high=0.05)
        return g
    if not up:
        return [thing(die(6), 150, 62, 44, 0.9, 0.4), thing(die(2), 170, 92, 44, 0.9, -0.5)], [scorch(150, 62, 14, 1, "4c463c"), scorch(170, 92, 14, 2, "4c463c")], [], []
    rnd = random.Random(2)
    def coin(p):
        p.oval(0, 0, 3.4, 3, foes.BRA, 4, high=0.4)
    th = [thing(coin, *on(rnd.uniform(0, T), rnd.uniform(16, 58), 152, 76), 14, 0.8) for _ in range(46)]
    return th + [thing(die(5), 140, 50, 44, 1.0, 0.3), thing(die(5), 176, 66, 44, 1.0, -0.4), thing(die(5), 146, 96, 44, 1.0, 0.9)], [scorch(154, 72, 44, 3, "4c463c")], [band([on(t, 20, 154, 72), on(t, 40 + i % 3 * 12, 154, 72)], 1.8, ("a87830", "ffdc7c", "ffffff")) for i, t in enumerate([k * T / 9 for k in range(9)])], [(154, 72, 70, "ffd880", 0.6)]


@pair("scythe", "harvester", ("Pale Scythe", "Last Harvest"), "Edge", "A farm tool: ash handle, notched blade, thrown end over end", "Two of them, built from the ribs of something big, reaping in step. What falls is laid out in rows")
def f(up):
    def scy(k, mat):
        def g(p):
            p.tube([(-16 * k, 5 * k), (0, 0), (13 * k, -2 * k)], 1.5 * k, foes.WOO, 9)
            p.plate([(12 * k, -4 * k), (17 * k, 3 * k), (13 * k, 14 * k), (2 * k, 21 * k), (9 * k, 11 * k), (11 * k, 3 * k)], mat, 13, 1.6, True)
        return g
    pale = ("5c5c6c", "a0a4b0", "e0e4e4", "ffffff")
    if not up:
        return [thing(scy(1, foes.CHR), 156, 80, 64, 0.9, 0.4)], [], [smear(156, 80, 16, 27, -2.8, -0.2, pale), smear(156, 80, 16, 25, 0.9, 2.5, pale, 5)], []
    q = [((152, 74), 0.2), ((66, 76), 3.3)]
    return [thing(scy(1.75, foes.BOA), *c, 104, 1.0, t) for c, t in q], [], [smear(*c, 27, 46, t + a, t + a + 2.3, pale, i + 3) for i, (c, t) in enumerate(q) for a in (1.6, 4.4)], []


REST = {  # the other sixteen, in words
    "chakram": ("Twin Chakram", "Eclipse Wheel", "Edge", "Two saw blades from a mill, notched, with a visible bite where they turn round", "Six wheels cut from one black disc. They pass over each other and put out the light under them"),
    "beam": ("Sunlance", "Solar Lattice", "Light", "A lens on a short arm. The line it burns stays on the floor as glass", "Four lenses on a turning frame, and the burnt lines cross into a grid that lasts"),
    "nova": ("Pulse Nova", "Singularity Nova", "Weight", "The paving jumps outward in a ring, stone by stone, dust behind it", "The stones go in first. Then they come out"),
    "lance": ("Rift Lance", "Starfall Lance", "Edge", "A long nail of dark iron. It stays in the wall it hits", "Three fence-posts of light with iron cores, and one behind you, standing where they landed"),
    "wake": ("Razor Wake", "Comet Trail", "Edge", "Every step leaves a blade standing in the floor, tilted the way you ran", "The blades burn down like fuses in two rows, and the last inch bursts"),
    "glyph": ("Binding Glyph", "Grand Seal", "Marks", "Chalk drawn at speed: strokes appear in writing order and the dust slides inward", "Cut into the stone and filled with lead. Three rings turn like a lock and it closes"),
    "rebound": ("Rebound Star", "Pinwheel", "Star", "A cast-iron star with bent points; it flattens for a moment at each wall", "Three stars geared together, throwing filings whenever they touch"),
    "blight": ("Blight Needles", "Plague Bloom", "Living", "Thorns that stay in. The skin round each one goes the colour of old copper", "What falls grows caps within the second, and the caps open"),
    "lash": ("Tidal Lash", "Riptide", "Water", "A rope of real water, thick at the hand and white at the tip, wet floor after it", "Three ropes that drag back like an undertow and leave the crowd in a heap at your feet"),
    "mortar": ("Sky Mortar", "Barrage", "Blast", "A shell with a shadow, a whistle and splinters that stick", "Five shells walk across the field in a line you can read before they land"),
    "tether": ("Pain Tether", "Webwork", "Marks", "Red-free cord sewn through three of them, pulled tight, with knots", "A net on pegs. It winds itself in and the pegs come out of the floor"),
    "cinder": ("Cinder Stream", "Walking Pyre", "Fire", "Burning coals thrown from a shovel, not a cone of colour: each lands and rolls", "A wall of fire with a front edge, which walks and leaves soot"),
    "outpost": ("Outpost", "Bastille", "Machine", "A folding gun on three legs with a crank, sandbags on one side", "Four small forts with a wall between them. Shots stick in the wall"),
    "gong": ("Hollow Gong", "Reckoning", "Marks", "Dust on the floor shows the note: rings of standing grit, no glow", "Every loose thing in the room jumps at once, and shots fall out of the air"),
    "mirror": ("Mirror Self", "Hall of Mirrors", "Glass", "You, half a second ago, in cracked glass with the left and right swapped", "Three panes walk behind you, each showing you older"),
    "railbow": ("Railbow", "Event Horizon", "Light", "Two rails, sparks between them while it draws, then a clean hole through the row", "The street itself is peeled up along the line, and the edges stay hot"),
}


def draw(job):
    key, up = job
    b = PAIRS[key]
    ground = Img(W, H)
    src = load("../originals/ground/0.png")
    for y in range(H):
        for x in range(W):
            ground.put(x, y, src.get(x + 380, y + 100))
    things, under, over, lamps = b["draw"](up)
    crowd = []
    v = foes.FOES["ruins", "crowd"]
    for i, (x, y) in enumerate(FOE_AT):
        t = math.atan2(C[1] - y, C[0] - x)
        crowd.append((raw(v["draw"], v["size"], RUINS_SHADE, RUINS_SUN, Pose(t=i * 0.27 % 1), t), x, y, 0.45))
    me = (raw(heroes.HEROES[b["who"]]["draw"], 104, heroes.DARK, heroes.SUN, Pose(t=0.1, s=0.6), 0.1), *C, 0.45)
    if key == "legion" and up:
        crowd = crowd[2:3] + crowd[3:]
    return compose(ground, crowd + things + [me], (0.86, 0.90, 0.94), lamps, under, over + [lambda o: o.blit(me[0][1], C[0] - 52, C[1] - 52)])  # whoever plays is never covered


def job(q):
    key, up, out = q
    draw((key, up)).save(f"{out}/{PAIRS[key]['b'] if up else key}.png")


if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    with Pool(12) as pool:
        pool.map(job, [(k, u, sys.argv[1]) for k in PAIRS for u in (False, True)], 1)
