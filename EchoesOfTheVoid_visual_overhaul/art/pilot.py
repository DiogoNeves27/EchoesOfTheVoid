from ink import *
from roster import boss


@boss("ember/decks", "Crane Nine", 168, "1c1420", "ffe0a8")
def crane(p, a):
    paint = Mat("iron", "b8862c", "6a3a22", 0.42, 8)
    iron, dark = Mat("iron", "5c5a60", "7a4428", 0.34, 6), Mat("iron", "35343c")
    # left side still has its track, the right walks on two stilts
    p.plate([(-34, -36), (30, -36), (36, -31), (36, -21), (30, -17), (-34, -17), (-39, -22), (-39, -31)], dark, 2)
    for i in range(13):
        x = -35 + (i * 5.6 + a.t * 5.6) % 72
        p.line([(x, -35), (x, -18)], 0.28)
        p.line([(x + 1.4, -35), (x + 1.4, -18)], -0.3)
    for i, x in enumerate((-22, 16)):
        lift = a.sway(i * 0.5, 4)
        f = leg(p, (x, 14), 1.15 + i * 0.25, 17, 17, -0.5 + 0.2 * i, 4.6, iron, dark)
        p.plate([(f[0] - 7 + lift, f[1] - 4), (f[0] + 7 + lift, f[1] - 5), (f[0] + 9 + lift, f[1] + 3), (f[0] - 6 + lift, f[1] + 5)], iron, None, 2)
    p.plate([(-32, -20), (20, -20), (27, -12), (27, 12), (16, 19), (-26, 19), (-34, 10)], iron, 6, 2.5)
    p.seam([(-30, -4), (24, -4)])
    p.rivets([(x, -16) for x in range(-26, 20, 8)] + [(x, 15) for x in range(-22, 16, 8)])
    # counterweights, stacked crooked
    for i, (x, y) in enumerate(((-40, 3), (-36, 1), (-31, 4))):
        p.plate([(x - 5, y - 17), (x + 5, y - 16), (x + 5, y + 16), (x - 5, y + 17)], Mat("stone", "6e6a66", "3c3430", 0.3, seed=i), 8 + i * 2, 1.6)
    # cab on the left shoulder
    p.plate([(6, -27), (25, -27), (30, -21), (30, -9), (6, -8)], paint, 12, 2.5)
    p.plate([(20, -24), (27, -23), (27, -13), (20, -12)], Mat("glass", "2c3440"), 14, 1)
    p.lamp(23.5, -18, 3.2, Lit("ffb030"))
    p.seam([(12, -26), (12, -9)])
    # turntable and boom
    p.oval(-4, 3, 13, 13, dark, 12, high=0.3)
    p.oval(-4, 3, 9, 9, iron, 14, high=0.3)
    b = 0.32 - a.w * 0.5 + a.s * 0.5
    p.move(-4, 3, b)
    for s in (-1, 1):
        p.tube([(-16, s * 6), (62, s * 3.4)], [2.4, 1.8], paint, 19, smooth=False)
    for i in range(9):
        x = -10 + i * 8
        w = 5.6 - i * 0.26
        p.tube([(x, -w), (x + 8, w)], 1.1, paint, 18, smooth=False)
        p.tube([(x, w), (x + 8, -w)], 1.1, paint, 18, smooth=False)
    p.plate([(-24, -8), (-12, -8), (-12, 8), (-24, 8)], paint, 21, 2)
    p.plate([(56, -6), (66, -4), (66, 4), (56, 6)], iron, 21, 1.5)
    r = 62
    g = 7 + a.w * 4 - a.s * 4
    for t in (0.5, 2.6, 4.7):  # three jaws hang from the end
        p.tube([(r, 0), on(t, g, r, 0), on(t + 0.5, g * 1.75, r, 0)], [3.4, 3, 1], dark, 15)
    p.oval(r, 0, 4, 4, iron, 24)
    p.move()


@boss("rime/rampart", "Hoarfrost Bull", 152, "0e1c38", "f0fbff")
def bull(p, a):
    fur, mane = Mat("fur", "4a5a74", "8fa4b8", 0.22, 9), Mat("fur", "33405c", "6d87a4", 0.2)
    ice, bone, hoof = Mat("glass", "8cc8dc"), Mat("bone", "cfc4a8"), Mat("chitin", "26283a")
    for x, s, i in ((-26, -1, 0), (-28, 1, 0.5), (15, 1, 0), (17, -1, 0.5)):
        d = a.sway(i, 5)
        p.tube([(x, s * 13), (x + 3 + d * 0.5, s * 25), (x + 9 + d, s * 29)], [9, 6.5, 4.5], fur)
        p.oval(x + 12 + d, s * 30, 5, 4, hoof)
    p.tube([(-40, 1), (-52, 3 + a.sway(0, 3)), (-62, -2 + a.sway(0.2, 5))], [4, 2.5, 3.5], mane)
    p.plate([(-42, -10), (-22, -19), (6, -25), (24, -17), (27, 0), (24, 19), (4, 29), (-24, 19), (-42, 9)], fur, 6, smooth=True, puff=0.8)
    p.plate([(-12, -24), (8, -30), (25, -20), (28, 2), (20, 22), (4, 27), (-10, 16), (-16, -4)], mane, 13, smooth=True, puff=0.75)
    # frost has grown over the left shoulder only
    for i, q in enumerate(([(-20, -22), (-4, -34), (6, -24), (-4, -13)], [(0, -34), (18, -35), (18, -20), (6, -19)], [(-34, -15), (-19, -25), (-14, -12), (-26, -6)],
                           [(-6, -15), (9, -20), (12, -9), (0, -5)])):
        p.plate(q, ice, 22 + i, 3, tip=(-0.1, -0.1 * i))
    x = 30 - a.w * 6 + a.s * 8
    p.plate([(x - 10, -10), (x + 5, -10), (x + 17, -6), (x + 21, 0), (x + 17, 7), (x + 4, 11), (x - 10, 10)], mane, 14, smooth=True, puff=0.7)
    p.plate([(x + 10, -5), (x + 19, -5), (x + 23, 0), (x + 19, 5), (x + 10, 5)], hoof, 18, smooth=True, puff=0.5)
    p.tube([(x, 7), (x + 1, 21), (x + 10, 30), (x + 22, 30)], [5.5, 5, 3.6, 0.8], bone, 20)  # the whole horn
    p.tube([(x, -8), (x - 1, -17), (x + 3, -23)], [5.5, 5, 4], bone, 20)  # the other broke, and ice grew a ram on the stump
    p.plate([(x - 8, -20), (x + 8, -40), (x + 26, -33), (x + 30, -16), (x + 14, -17), (x + 6, -12)], ice, 24, 4)
    p.seam([(x + 2, -24), (x + 17, -30)])
    p.lamp(x + 7, 7, 1.6, Lit("7ff4ff"))
    p.lamp(x + 8, -6, 1.6, Lit("7ff4ff"))


@boss("ruins/vault", "The Archivist", 160, "160f2c", "fff0c8")
def archivist(p, a):
    robe, paper = Mat("cloth", "3e3558", "2a2440", 0.3), Mat("paper", "cdbb8c", "8f7a50", 0.28, 5)
    brass, skin, wood = Mat("iron", "a07c3c", "4c7a68", 0.34, 5), Mat("bone", "b8a88c"), Mat("wood", "5e4230")
    for i, (y, l) in enumerate(((16, 58), (9, 66), (2, 52))):  # scrolls trail from the full side
        w = a.sway(i * 0.2, 3)
        p.tube([(-12, y), (-30, y + 6 + w), (-46, y + 2 - w), (-l, y + 9 + w * 1.5)], [4.6, 4.4, 4.2, 4], paper, i, round_=0.35, flat=0.2)
        p.oval(-l, y + 9 + w * 1.5, 2.6, 5, wood, i + 1)
    p.plate([(-34, -20), (-24, -26), (2, -20), (16, -12), (18, 6), (8, 19), (-18, 24), (-38, 14), (-31, 6), (-41, -1), (-33, -8)], robe, 4, smooth=True, puff=0.6)
    # the cabinet it wears on the left shoulder
    p.move(-10, -20, 0.22)
    p.plate([(-17, -13), (17, -13), (17, 11), (-17, 11)], wood, 14, 2)
    for i in range(3):
        for j in range(2):
            x, y = -11 + i * 11, -7 + j * 11
            out = 3 if (i, j) == (2, 1) else 0
            p.plate([(x - 4.4, y - 4.4 + out), (x + 4.4, y - 4.4 + out), (x + 4.4, y + 4.4 + out), (x - 4.4, y + 4.4 + out)], Mat("wood", "86603c"), 17, 1.2)
            p.rivets([(x, y + out)], 0.4)
    p.move()
    # one short arm holds the ledger, one very long arm the stamp
    p.tube([(4, -14), (15, -20), (24, -17)], [5, 4, 2.6], robe, 10)
    p.plate([(17, -27), (33, -24), (31, -10), (15, -13)], Mat("cloth", "6c2f3a"), 14, 1.2)
    p.plate([(19, -25), (31, -23), (29.5, -12), (17, -14)], paper, 15, 1)
    p.seam([(25, -24), (23, -13)])
    d = a.w * -14 + a.s * 12
    e = (31 + d * 0.3, 38)
    p.tube([(2, 14), (16, 30), e], [6.5, 5, 3.4], robe, 11)
    h = (52 + d, 23 - d * 0.2)
    p.tube([e, h], [3, 2.2], skin, 14)
    claws(p, h, 0.1, 4, 9, 1.4, skin, 0.42, 15)
    p.oval(h[0] + 5, h[1], 7, 7, brass, 18, high=0.5)
    p.lamp(h[0] + 5, h[1], 3, Lit("d59cff"))
    # hood, long and bent to its reading
    p.plate([(-4, -9), (10, -10), (24, -5), (31, 1), (23, 5), (9, 10), (-5, 9)], robe, 18, smooth=True, puff=0.75)
    p.pit([(16, -3), (27, 0.5), (16, 4)], True)
    p.tube([(16, 0), (25, 0.5), (32, 3)], [3, 2.6, 1], skin, 20)
    p.line([(-3, 0), (12, 0)], -0.25)
    for y in (-2, 2.4):
        p.tube([(-2, y * 3), (-10, y * 5)], [1.4, 1], brass, 24)


@boss("tide/spiral", "The Winding Eel", 176, "08202c", "f0ffe8")
def eel(p, a):
    back, belly, fin = Mat("scale", "2f7a68", "1c4c50", 0.3, 9), Mat("plain", "c8c89c"), Mat("cloth", "9a4a5a")
    wood, rope = Mat("wood", "6a5240", "3c6450", 0.35), Mat("bone", "b09a70")
    w = lambda i: a.sway(i, 3)
    spine = [(-66, 22 + w(0)), (-52, 38 + w(0.1)), (-28, 34 + w(0.2)), (-20, 10), (-34, -14 + w(0.3)), (-22, -36), (6, -36 + w(0.5)), (18, -14), (6, 6), (18, 22 - a.w * 4), (40 - a.w * 12 + a.s * 8, 16)]
    wide = [1, 5, 9, 11.5, 13, 14, 14, 13.5, 12.5, 11.5, 10]
    line = curve([s + (q,) for s, q in zip(spine, wide)], step=6)
    ribs = []
    for i in range(4, len(line) - 6):  # a torn fin along its left side only
        (x, y, q), (x2, y2, _) = line[i], line[i + 1]
        d = math.hypot(x2 - x, y2 - y) or 1
        nx, ny = (y2 - y) / d, -(x2 - x) / d
        out = q + (8 if i % 3 else 11) * min(1, i / 14)
        ribs.append((x + nx * out, y + ny * out))
    p.plate([q[:2] for q in line[4:-6]] + ribs[::-1], fin, 1, 1)
    for i in range(0, len(ribs), 3):
        p.line([line[4 + i][:2], ribs[i]], 0.3)
    p.tube(spine, wide, back, 4)
    side = [(x, y) for x, y, _ in line]
    p.tube([(x + (y2 - y) * -0.55, y + (x2 - x) * 0.55) for (x, y), (x2, y2) in zip(side[8:], side[9:])][::3], [2.2] * len(side[8:-1][::3]), belly, 14, flat=0.2)
    # it still wears two posts of the pier
    for (x, y, t) in ((-27, 14, 0.5), (12, -27, -0.8)):
        p.move(x, y, t)
        p.tube([(-20, 0), (21, 0)], 3.6, wood, 24, smooth=False)
        p.tube([(-4, -5), (-3, 5)], 2, rope, 27, smooth=False)
        p.tube([(1, -5), (2, 5)], 2, rope, 27, smooth=False)
        p.move()
    x, y = spine[-1]
    g = 0.12 + a.w * 0.35 - a.s * 0.1
    p.tube([(x - 2, y + 3), on(g, 16, x, y + 4), on(g * 0.6, 34, x, y + 5)], [7, 4.6, 1.6], back, 13)
    p.tube([(x - 2, y - 3), on(-g, 16, x, y - 4), on(-g * 0.5, 38, x, y - 5)], [8.5, 6, 2], back, 16)
    for i in range(6):
        for s, z in ((-1, 0), (1, 1)):
            q = on(s * g * 0.85, 13 + i * 4, x, y + s * 2.4)
            p.tube([q, (q[0] + 1.5, q[1] - s * 4)], [1.2, 0.5], belly, 12)
    p.lamp(x + 7, y - 6, 2.4, Lit("c8ffff"))
    p.tube([(x - 6, y - 9), (x - 18, y - 17 + w(0.2)), (x - 27, y - 16 + w(0.4))], [3, 1.6, 0.8], fin, 18)


@boss("sovereign", "The Hollow Sovereign", 208, "140f24", "fff0c4")
def sovereign(p, a):
    stone, wet = Mat("stone", "7d7f7c", "4f7a5c", 0.36, 9), Mat("stone", "56606a", "3e6858", 0.3, 8)
    gold, cloth = Mat("iron", "b08a3c", "3f7a6c", 0.36, 6), Mat("cloth", "4a3466", "33244c", 0.3)
    glow = Lit("ee60f4")
    o = a.x * 7
    # a train of drowned cloth, torn on the left
    p.plate([(-6, -36), (-34, -46), (-52, -40), (-60, -28), (-70, -30), (-66, -12), (-84, -8 + a.sway(0, 2)), (-70, 6), (-82, 20 + a.sway(0.3, 2)), (-62, 27), (-52, 38), (-28, 34), (0, 30)], cloth, 0, smooth=True, puff=0.35)
    # small arm, withered, still holding the orb of office
    p.tube([(4, -30), (22, -42), (38, -34 + a.sway(0.1, 2))], [6, 4, 3], wet, 5)
    p.oval(42, -31 + a.sway(0.1, 2), 6.5, 6.5, gold, 9)
    p.seam([(37, -31), (48, -31)])
    # great arm: masonry in the shape of a gauntlet
    d = -18 * a.w + 16 * a.s
    k, h = (24 + d * 0.4, 52), (58 + d, 40 - a.s * 6)
    p.tube([(-2, 34), k], [15, 13], stone, 8, smooth=False)
    p.tube([k, h], [12, 15], wet, 11, smooth=False)
    p.oval(k[0], k[1], 13, 12, gold, 17, high=0.5)
    p.plate([(h[0] - 12, h[1] - 16), (h[0] + 8, h[1] - 17), (h[0] + 14, h[1] - 6), (h[0] + 14, h[1] + 12), (h[0] - 8, h[1] + 17)], stone, 22, 3.5)
    for i in range(4):
        p.tube([(h[0] + 11, h[1] - 11 + i * 8), (h[0] + 23 - a.s * 4, h[1] - 12 + i * 7.4), (h[0] + 28 - a.s * 8, h[1] - 9 + i * 6)], [4.6, 4, 2.4], stone if i % 2 else wet, 20)
    p.seam([(h[0] - 8, h[1] - 6), (h[0] + 10, h[1] - 4)])
    # mantle: broken slabs round nobody
    slabs = [[(-44, -8), (-38, -33), (-16, -44), (-12, -24), (-22, -8)], [(-14, -45), (12, -42), (18, -25), (-9, -23)],
             [(-46, -5), (-23, -5), (-18, 14), (-36, 30), (-48, 16)], [(-33, 32), (-15, 16), (4, 22), (6, 44), (-16, 46)],
             [(20, -26), (31, -12), (22, -5), (8, -18)]]
    for i, q in enumerate(slabs):
        mx, my = sum(v[0] for v in q) / len(q), sum(v[1] for v in q) / len(q)
        f = o / (math.hypot(mx, my) or 1)
        p.plate([(x + mx * f, y + my * f) for x, y in q], stone if i % 2 == 0 else wet, 24 + i % 3, 4, tip=(mx / 260, my / 260))
        p.seam([(q[0][0] * 0.94 + mx * f, q[0][1] * 0.94 + my * f), (mx * (1 + f), my * (1 + f)), (q[2][0] * 0.94 + mx * f, q[2][1] * 0.94 + my * f)])
    # the collar, and the dark inside it
    p.plate([(-22, -20), (4, -24), (20, -8), (18, 12), (0, 21), (-20, 14), (-26, -2)], gold, 30, 4, smooth=True)
    p.pit([(-16, -14), (3, -17), (13, -6), (11, 8), (-1, 14), (-15, 9), (-19, -2)], True)
    for i in range(3 + int(a.x * 4)):
        q = on(i * 2.4 + a.t * T * 0.3, 5 + i, -3, -1)
        p.line([q, (q[0] + 2, q[1])], glow, 2)
    # the crown has slipped to one side
    c = [on(-0.35 + i * T / 9, 17, 9 + o, -9 - o) for i in range(9)]
    if a.x > 0.5:
        c = c[:7]
    p.tube(c + ([c[0]] if a.x <= 0.5 else []), 3.2, gold, 36)
    for i, q in enumerate(c):
        if i not in (2, 5):
            t = math.atan2(q[1] + 9 + o, q[0] - 9 - o)
            p.tube([q, on(t, 9 if i % 2 else 13, *q)], [3, 0.7], gold, 38)
    p.rivets(c, 0.4)
