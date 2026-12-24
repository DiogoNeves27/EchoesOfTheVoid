"""The eight tyrants of the far arm, from straight above. 0-3 walk, 4-5 wind-up, 6 cast, 7 hurt. Within 78 units of the middle."""
import math

from foes import AMBER, ASH, BLACK, BONE, BRASS, CYAN, GLOW, HOTTEST, IRON, STONE, WHITE, bar, eyes, hook, on, spikes, step_of, swell, teeth
from lords import S2, T, beat
from make_art import ramp

TAWNY = ramp("a8663c", "e0a068", "5c3428")
STRAW = ramp("d8b070", "fff0c0", "8c6438")
RED = ramp("b8442c", "f08858", "6c2424")
WAX = ramp("e0a438", "ffdc84", "8c5820")
HONEY = ramp("f0a020", "ffe070", "a85410")
COMB = ramp("8c5a24", "c08c40", "4c2c18")
SLATE = ramp("48546c", "8894b4", "242c40")
COPPER = ramp("b87048", "f0b080", "6c3c2c")
SPARK = ramp("90b8ff", "ffffff", "4870d0")
FLESH = ramp("a85c6c", "e09c9c", "5c2c40")
LYMPH = ramp("38b494", "a8f8d8", "1c6458")
ENAMEL = ramp("24686c", "5cb4ac", "143c44")
PAPER = ramp("dcc89c", "fff8dc", "94805c")
INK = ramp("1c2854", "4058a0", "0c1028")
LEAD = ramp("343444", "6c6c84", "1c1c28")
PANES = (ramp("e070b0", "ffc0e8", "8c3870"), ramp("50d0d0", "c0fff8", "247880"), ramp("7888f0", "d0d8ff", "404898"), ramp("f0c050", "fff4b0", "a07020"))
VOIDS = ramp("1c1828", "3c3454", "0c0a14")
PALE = ramp("d8d4e8", "ffffff", "8884a4")


def stag(p, f):
    """A hill of a deer with a whole kite field caught in its antlers."""
    s0, k = step_of(f), swell(f)
    low = 7 if f == 6 else -k * 6
    for x, d in ((24, 1), (-28, -1)):
        for s in S2:
            foot = (x + s0 * s * d * 8 + 8, s * 27)
            p.limb((x, s * 14), foot, 6.4, 4.0, TAWNY)
            p.oval(*foot, 5.0, 4.0, BLACK)
    p.poly([(34, -9), (22, -20), (-6, -18), (-32, -23), (-46, -10), (-46, 10), (-32, 23), (-6, 18), (22, 20), (34, 9)], TAWNY)
    p.poly([(26, -8), (12, -13), (-26, -13), (-38, 0), (-26, 13), (12, 13), (26, 8)], RED, flat=True)
    for i in range(6):
        x = 18 - i * 10
        for s in S2:
            p.poly([(x, s * 1), (x - 5, s * (13 + i % 2 * 3)), (x - 13, s * (10 + i % 2 * 3)), (x - 8, s * 1)], STRAW)
    p.poly([(-42, -6), (-66, -3 + beat(f) * 4), (-60, beat(f) * 5), (-66, 4 + beat(f) * 4), (-42, 6)], STRAW)
    p.limb((30, 0), (46 + low, 0), 10, 7.4, TAWNY)
    p.poly([(62 + low, 0), (54 + low, -6), (42 + low, -8), (42 + low, 8), (54 + low, 6)], STRAW)
    p.oval(61 + low, 0, 2.6, 3.4, BLACK)
    for s in S2:
        b = (44 + low, s * 6)
        pts = [b, (40 + low, s * 22), (50 + low, s * 38), (66 + low * 0.6, s * 46)]
        for i, (a, c) in enumerate(zip(pts, pts[1:])):
            p.limb(a, c, 4.2 - i * 0.7, 3.4 - i * 0.7, BONE)
        for a, t in ((pts[1], (58 + low, s * 21)), (pts[1], (27 + low, s * 33)), (pts[2], (68 + low * 0.6, s * 32)), (pts[2], (40 + low, s * 55)), (pts[3], (75, s * 40)), (pts[3], (62, s * 60))):
            p.limb(a, t, 2.8, 0.5, BONE)
        for i, at in enumerate((pts[2], (30 + low, s * 36), (62, s * 56))):  # kites
            t = 2.6 * s + i + beat(f + i) * 0.2
            p.poly([on(t, 11, *at), on(t + T / 4, 6, *at), on(t + T / 2, 8, *at), on(t - T / 4, 6, *at)], (CYAN, RED, AMBER)[i])
        p.poly([(38 + low, s * 7), (30 + low, s * 15), (36 + low, s * 14)], TAWNY)
    eyes(p, 50 + low, 5.0, 2.6, CYAN)


def regent(p, f):
    """A queen who has become her own throne room."""
    k = swell(f)
    for i in range(3):
        for s in S2:
            a = s * (0.75 + i * 0.62) + step_of(f) * 0.1 * (1 if i % 2 else -1)
            hook(p, on(a, 20), on(a - s * 0.12, 42), on(a + s * 0.16, 62), 4.6, COMB, HONEY)
    for i, (x, r) in enumerate(((-18, 27), (-38, 23), (-56, 16))):
        w = r + beat(f + i) + k * 2
        p.oval(x, 0, w, w * 1.08, WAX)
        p.oval(x, 0, w * 0.8, w * 0.86, COMB, edge=False)
        for q in range(-2, 3):
            for c in range(-1, 2):
                y = q * 9.6 + (4.8 if c % 2 else 0)
                if abs(y) < w * 0.7 and abs(c) * 8 < w * 0.6:
                    p.poly([on(j * T / 6, 4.6, x + c * 8.2, y) for j in range(6)], HONEY if (q + c + f) % 3 else HOTTEST, flat=True, edge=False)
    for s in S2:
        w = s * (1.0 + beat(f) * 0.04 + k * 0.1)
        p.poly([(4, w * 12), (-14, w * 44), (-40, w * 58), (-50, w * 46), (-26, w * 22)], PALE)
        for q in ((-20, 40), (-34, 47), (-42, 44)):
            p.limb((2, w * 14), (q[0], w * q[1]), 1.1, 0.6, COMB, edge=False)
    p.oval(6, 0, 18, 20, COMB)
    p.oval(8, 0, 13, 15, WAX)
    for i in range(7):
        a = (i - 3) * 0.42
        spikes(p, [(*on(a, 19, 14), a, 13 + (3 if i % 2 else 0) + k * 4)], HONEY, 4.4)
    p.oval(25, 0, 12, 13, COMB)
    p.oval(27, 0, 8.4, 9.4, WAX)
    for s in S2:
        g = 5 if f == 6 else -k * 2
        hook(p, (32, s * 5), (45, s * (13 + g)), (55, s * (3 + g)), 3.4, COMB, BONE)
        p.oval(31, s * 8, 4.4, 5.4, BLACK)
        p.oval(32, s * 8, 1.8, 2.6, HOTTEST, edge=False)
        p.limb((36, s * 4), (56, s * 26 + beat(f) * 3), 1.5, 1.0, COMB)


def conductor(p, f):
    """A tall thing in tails with a storm for an orchestra."""
    k = swell(f)
    cast = f == 6
    for i in range(6):  # the tails, and what comes off them
        a = math.pi + (i - 2.5) * 0.24
        d = 58 + (i % 2) * 9 + beat(f + i) * 3
        p.poly([on(a - 0.12, 14), on(a - 0.09, d * 0.8), on(a, d), on(a + 0.09, d * 0.76), on(a + 0.12, 14)], SLATE if i % 2 else BLACK)
    for i in range(9):  # rods worn as a collar
        a = math.pi + (i - 4) * 0.36
        p.limb(on(a, 18), on(a, 38 - abs(i - 4) * 1.5), 2.2, 1.8, COPPER)
        p.oval(*on(a, 40 - abs(i - 4) * 1.5), 3.2 + k * 1.4, 3.2 + k * 1.4, SPARK)
    p.poly([(16, -14), (20, 0), (16, 14), (0, 24), (-16, 18), (-20, 0), (-16, -18), (0, -24)], SLATE)
    p.poly([(16, -9), (4, 0), (16, 9), (10, 12), (-8, 0), (10, -12)], PALE, flat=True)
    p.limb((2, 0), (-16, 0), 1.6, 1.6, COPPER, edge=False)
    up = {4: 0.5, 5: 0.9, 6: -0.5}.get(f, beat(f) * 0.25)
    for s in S2:
        e = on(s * (1.25 + up * (1 if s > 0 else 0.6)), 40)
        h = on(s * (0.62 + up * 0.7), 52)
        p.limb((2, s * 20), e, 6.4, 4.6, SLATE)
        p.limb(e, h, 4.6, 3.2, SLATE)
        p.oval(*h, 5, 5, PALE)
        for t in (-0.7, -0.2, 0.3, 0.8):
            p.limb(h, on(t, 9, *h), 1.6, 0.7, PALE)
        if s > 0:
            tip = on(0.1 - up * 0.9, 26, *h)
            p.limb(h, tip, 1.9, 0.8, BONE)
            p.oval(*tip, 3 + k * 4 + (4 if cast else 0), 3 + k * 4 + (4 if cast else 0), SPARK)
        else:
            z = [h, on(-0.5, 11, *h), on(0.1, 18, *h), on(-0.3, 27, *h)]
            for a, b in zip(z, z[1:]):
                p.limb(a, b, 1.5, 1.1, SPARK, edge=False)
    p.oval(12, 0, 13, 13, BLACK)
    p.oval(14, 0, 9.6, 10.4, PALE)
    p.poly([(26, 0), (16, 4.4), (14, 0), (16, -4.4)], PALE)
    eyes(p, 17, 5.2, 3.0, SPARK)
    for i in range(5):
        a = math.pi + (i - 2) * 0.5
        p.poly([on(a - 0.25, 8, 10), on(a + beat(f) * 0.08, 24, 10), on(a + 0.25, 8, 10)], PALE)


def king(p, f):
    """The bones of the thing they are standing in, with its marrow still warm."""
    s0, k = step_of(f), swell(f)
    open_ = k * 7 + (8 if f == 6 else 0)
    for i in range(7):  # the spine trailing behind
        x = -30 - i * 6.6
        y = math.sin(i * 0.7 + f * T / 8) * i * 1.4
        p.limb((x, y - 9 + i), (x, y + 9 - i), 2.4, 2.4, BONE)
        p.oval(x, y, 5.4 - i * 0.45, 5.4 - i * 0.45, BONE)
    p.oval(-4, 0, 30, 27, FLESH)
    r = 13 + (2 if f % 4 in (0, 1) else 0) + k * 5
    p.oval(-4, 0, 22, 19, BLACK, edge=False)
    p.oval(-3, 0, r, r * 0.95, LYMPH)
    p.oval(-3, 0, r * 0.5, r * 0.5, WHITE if k else LYMPH, edge=False)
    for i in range(5):  # ribs over it
        x = 17 - i * 10
        for s in S2:
            a, b, c = (x, s * 30), (x + 7, s * (21 + open_ * 0.6)), (x + 8, s * (5 + open_))
            p.limb((x - 4, s * 32), a, 4.4, 4.4, BONE)
            p.limb(a, b, 4.2, 3.4, BONE)
            p.limb(b, c, 3.4, 0.8, BONE)
    for s in S2:
        sh = (6, s * 34)
        el = (22 + s0 * s * 4 - k * 8, s * 54)
        h = (45 + s0 * s * 6 - k * 14 + (12 if f == 6 else 0), s * (42 - k * 4 - (10 if f == 6 else 0)))
        p.oval(*sh, 12, 11, BONE)
        p.oval(*sh, 6.4, 6, FLESH, edge=False)
        p.limb(sh, el, 6.4, 5.0, BONE)
        p.limb(el, h, 5.0, 4.2, BONE)
        p.oval(*el, 6, 6, FLESH)
        for t in (-0.7, -0.25, 0.2, 0.65):
            hook(p, h, on(t, 11, *h), on(t - s * 0.35, 20, *h), 2.7, BONE, LYMPH)
    p.poly([(56, 0), (50, -9), (36, -13), (24, -9), (22, 0), (24, 9), (36, 13), (50, 9)], BONE)
    p.poly([(55, -5), (44, -7), (44, 7), (55, 5)], BLACK, edge=False)
    for y in (-4.6, -1.6, 1.6, 4.6):
        p.poly([(56, y - 1.3), (56, y + 1.3), (47, y)], BONE, edge=False)
    for i in range(5):  # a crown that grew
        a = math.pi + (i - 2) * 0.62
        spikes(p, [(*on(a, 9, 32), a, 15 - abs(i - 2) * 2)], BONE, 3.6)
    eyes(p, 38, 6.4, 3.6, LYMPH)


def horologe(p, f):
    """A tower clock that came down to see what was keeping everyone."""
    k = swell(f)
    turn = f * T / 48
    for i in range(24):
        a = i * T / 24 + turn
        p.poly([on(a - 0.09, 54), on(a - 0.055, 63 + k * 3), on(a + 0.055, 63 + k * 3), on(a + 0.09, 54)], BRASS)
    p.oval(0, 0, 56, 56, BRASS)
    p.oval(0, 0, 50, 50, IRON)
    for i in range(3):  # what shows between the plates
        a = i * T / 3 - turn * 2 + 0.5
        c = on(a, 32)
        for j in range(9):
            t = j * T / 9 + turn * 4
            p.poly([on(t - 0.2, 13, *c), on(t, 18, *c), on(t + 0.2, 13, *c)], BRASS)
        p.oval(*c, 13.6, 13.6, BRASS)
        p.oval(*c, 7, 7, BLACK)
        p.oval(*c, 3.4, 3.4, HOTTEST if k else AMBER, edge=False)
    if f == 6:
        p.oval(0, 0, 45, 45, PALE)
    for i in range(12):
        a = i * T / 12
        slabw = 3.4 if i % 3 == 0 else 1.8
        p.limb(on(a, 46.6), on(a, 53), slabw, slabw, ENAMEL if i % 3 else CYAN, edge=False)
    p.poly([on(i * T / 12, 27 if i % 2 else 22) for i in range(12)], ENAMEL)
    p.oval(0, 0, 17, 17, BRASS)
    m = {4: -0.5, 5: -0.9, 6: 0.5}.get(f, f * T / 16)
    for a, d, w in ((m, 60, 4.0), (m * 0.3 + 2.2, 40, 5.4)):
        p.poly([on(a, d), on(a + 0.12, d * 0.72), on(a + 0.05, d * 0.66), on(a + 1.2, w), on(a + math.pi, 15), on(a - 1.2, w), on(a - 0.05, d * 0.66), on(a - 0.12, d * 0.72)], BLACK)
        p.limb(on(a, d * 0.2), on(a, d * 0.62), 0.9, 0.9, CYAN, edge=False)
    p.oval(0, 0, 9, 9, BRASS)
    p.oval(3, 0, 5.4, 7, BLACK)
    p.limb((4, -4), (4, 4), 1.4 + k, 1.4 + k, CYAN, edge=False)
    for s in S2:
        h = (38 - k * 10 + (10 if f == 6 else 0), s * (58 - k * 4))
        p.limb((8, s * 50), h, 5.4, 4.4, IRON)
        p.oval(*h, 8, 8, BRASS)
        p.poly([on(j * T / 6, 5, *h) for j in range(6)], ENAMEL, flat=True)


def redactor(p, f):
    """An editor's coat, all sleeves, and the bar it draws through things."""
    k = swell(f)
    for i in range(9):  # pages caught in the hem
        a = math.pi + (i - 4) * 0.32
        d = 46 + (i * 7 % 5) * 3.4 + beat(f + i) * 3
        t = a + (i % 3 - 1) * 0.3
        c = on(a, d)
        q = [on(t + j, 13, *c) for j in (0.6, 2.54, 3.74, 5.68)]
        p.poly(q, PAPER, flat=True)
        for j in (-3, 0, 3):
            p.limb(on(t + T / 4, j, *on(t, -5, *c)), on(t + T / 4, j, *on(t, 5, *c)), 0.6, 0.6, INK, edge=False)
    p.poly([(16, -18), (4, -31), (-20, -34), (-46, -22), (-52, 0), (-46, 22), (-20, 34), (4, 31), (16, 18)], INK)
    p.poly([(12, -9), (-10, -19), (-36, -11), (-40, 0), (-36, 11), (-10, 19), (12, 9)], BLACK, flat=True)
    for i in range(4):
        x = 4 - i * 10
        bar(p, x - 2, -14 + i * 2, x + 2, 14 - i * 2, PAPER if i % 2 else LEAD)
    a0 = {4: -0.4, 5: -0.75, 6: 0.55}.get(f, beat(f) * 0.12)
    for s in S2:
        e = (17, s * 41)
        h = on(s * (0.62 + a0 * s), 48)
        p.limb((-4, s * 27), e, 9.4, 7.4, INK)
        p.limb(e, h, 7.4, 5.4, INK)
        p.oval(*h, 5.4, 5.4, PAPER)
        for t in (-0.6, 0.0, 0.6):
            p.limb(h, on(t, 9, *h), 1.7, 0.8, PAPER)
    h = on(0.62 + a0, 48)
    c = on(0.62 + a0 - T / 4, 28)
    x, y = (h[0] + c[0]) / 2 + 10, (h[1] + c[1]) / 2
    d = 1.62 + a0
    for w, m in ((6.4, BLACK), (2.0, WHITE if k or f == 6 else LEAD)):
        u, v = on(d, 38), on(d + T / 4, w)
        p.poly([(x + u[0] + v[0], y + u[1] + v[1]), (x + u[0] - v[0], y + u[1] - v[1]), (x - u[0] - v[0], y - u[1] - v[1]), (x - u[0] + v[0], y - u[1] + v[1])], m, flat=True, edge=m is BLACK)
    p.oval(12, 0, 14, 15, INK)
    p.poly([(28, 0), (22, -10), (9, -12), (4, 0), (9, 12), (22, 10)], PAPER)
    bar(p, 14, -13, 21, 13, BLACK)
    p.limb((17.6, -9 + beat(f) * 2), (17.6, 9 + beat(f) * 2), 1.2 + k, 1.2 + k, GLOW, edge=False)


def window(p, f):
    """A cathedral window that got down off the wall."""
    k = swell(f)
    turn = f * T / 64 + k * 0.1
    for i in range(8):  # it walks on its tracery
        a = i * T / 8 + T / 16 + (0.05 if i % 2 else -0.05) * step_of(f)
        hook(p, on(a, 46), on(a + 0.1, 62), on(a - 0.06, 76), 4.0, LEAD, PALE)
    p.oval(0, 0, 58, 58, LEAD)
    for i in range(16):
        a = i * T / 16 + turn
        p.poly([on(a - 0.16, 54), on(a + 0.16, 54), on(a + 0.14, 41), on(a - 0.14, 41)], PANES[(i + (f // 2 if f < 6 else 1)) % 4], flat=True)
    for i in range(8):
        a = i * T / 8 - turn
        d = 37 + k * 2
        p.poly([on(a, d), on(a + 0.3, d * 0.8), on(a + 0.2, 17), on(a - 0.2, 17), on(a - 0.3, d * 0.8)], PANES[(i * 3 + 1) % 4], flat=True)
        p.limb(on(a, 20), on(a, d - 5), 0.8, 0.8, WHITE, edge=False)
    p.oval(0, 0, 16, 16, LEAD)
    for i in range(6):
        a = i * T / 6 + turn * 3
        p.poly([on(a - 0.4, 13), on(a + 0.4, 13), on(a, 3)], PANES[i % 4], flat=True)
    p.oval(0, 0, 5 + k * 5, 5 + k * 5, WHITE)
    if f == 6:
        for i in range(8):
            a = i * T / 8 + turn
            p.poly([on(a - 0.05, 18), on(a, 74), on(a + 0.05, 18)], WHITE, edge=False)
    p.poly([(70 + k * 2, 0), (58, -11), (48, -7), (48, 7), (58, 11)], PALE)
    eyes(p, 58, 4.4, 2.8, PANES[0])


def eclipse(p, f):
    """A black sun with a crown of what it has put out."""
    k = swell(f)
    for i in range(20):
        a = i * T / 20 + f * 0.05
        d = 66 + (i % 2) * 9 + math.sin(f * T / 4 + i * 1.9) * 3 * (f < 4) + k * 4
        p.poly([on(a - 0.13, 46), on(a + 0.05, d), on(a + 0.13, 46)], PALE if i % 2 else AMBER)
    p.oval(0, 0, 51, 51, PALE)
    p.oval(0, 0, 47.5, 47.5, WHITE, edge=False)
    p.oval(2, 0, 46, 46, VOIDS)
    p.oval(5, 0, 38, 38, BLACK, edge=False)
    for i in range(12):  # lamps it keeps
        a = i * T / 12 - f * 0.04
        p.oval(*on(a, 40, 2), 2.7, 2.7, HOTTEST if (i + f) % 4 else BLACK, edge=False)
    for s in S2:
        h = (48 - k * 16 + (12 if f == 6 else 0), s * (44 - k * 3 - (14 if f == 6 else 0)))
        p.limb((4, s * 34), (24 - k * 6, s * 54), 7, 5.4, VOIDS)
        p.limb((24 - k * 6, s * 54), h, 5.4, 4.4, VOIDS)
        for t in (-0.8, -0.35, 0.1, 0.55):
            hook(p, h, on(t, 12, *h), on(t - s * 0.4, 22, *h), 2.8, VOIDS, PALE)
    g = 4 + k * 9 + (7 if f == 6 else 0)
    p.poly([(12 - g * 0.55, -23), (12 - g, 0), (12 - g * 0.55, 23), (12 + g * 0.55, 23), (12 + g, 0), (12 + g * 0.55, -23)], PALE)
    p.poly([(12 - g * 0.35, -19), (12 - g * 0.66, 0), (12 - g * 0.35, 19), (12 + g * 0.35, 19), (12 + g * 0.66, 0), (12 + g * 0.35, -19)], AMBER, edge=False)
    p.limb((12, -13), (12, 13), 1.6 + k * 1.6, 1.6 + k * 1.6, BLACK, edge=False)


ACTORS = tuple((fn.__name__, 164, 8, fn, 0.88 if fn is stag else 1.0) for fn in (stag, regent, conductor, king, horologe, redactor, window, eclipse))
