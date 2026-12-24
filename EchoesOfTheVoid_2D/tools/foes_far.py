"""What the creatures of one planet carry: the part that tells each of them from all the others. Drawn like the parts in foes.py, in
four marker materials (A hide, B second hide, C horn, L light). +x is where it faces; keep within 30 units."""
import math

from foes import A, B, BLACK, C, L, WHITE, bar, hook, on, spikes, step_of, swell, teeth

T = math.tau
S2 = (-1, 1)


def sway(f, by=1.0):
    return math.sin(f / 4 * T) * by if f < 4 else 0.0


def arms_bell(p, f):  # a bell as wide as its shoulders, and the hammer for it
    k = {4: -5.0, 5: -8.0, 6: 5.0}.get(f, 0.0)
    p.limb((-2, -11), (-2, 11), 3.0, 3.0, B)
    p.oval(-6 + sway(f), 0, 17, 17, C)
    p.oval(-6 + sway(f), 0, 13, 13, B)
    p.oval(-6 + sway(f), 0, 9.4, 9.4, C)
    p.oval(-6 + sway(f), 0, 5 + swell(f) * 3, 5 + swell(f) * 3, L)
    p.limb((2, 13), (17 + k, 12), 3.0, 2.4, B)
    p.limb((10 + k, 12), (27 + k, 12), 1.6, 1.6, BLACK)
    bar(p, 23 + k, 6, 29 + k, 18, C)


def arms_runners(p, f):  # two long blades it slides on
    for s in S2:
        p.poly([(29, s * 9), (22, s * 14), (-24, s * 14.6), (-28, s * 12), (20, s * 10)], C)
        for x in (-14, 6):
            p.limb((x, s * 5), (x + 2, s * 12), 2.0, 1.6, B)
        p.limb((-22, s * 13.6), (22, s * 12.4), 0.7, 0.7, L, edge=False)
    p.poly([(-10, -6), (-27 - swell(f) * 3, -3), (-22, 0), (-27 - swell(f) * 3, 3), (-10, 6)], B)


def arms_spades(p, f):  # shovels for hands
    s0, k = step_of(f), swell(f)
    for s in S2:
        h = (15 + s0 * s * 4 - k * 5 + (6 if f == 6 else 0), s * (13 + k * 3))
        p.limb((0, s * 9), h, 4.4, 3.4, A)
        p.poly([(h[0] - 4, h[1] - 6), (h[0] + 6, h[1] - 8), (h[0] + 13, h[1] - 3), (h[0] + 14, h[1] + 3), (h[0] + 6, h[1] + 8), (h[0] - 4, h[1] + 6)], C, flat=True)
        for y in (-4, 0, 4):
            p.limb((h[0] + 1, h[1] + y), (h[0] + 11, h[1] + y * 0.8), 0.6, 0.6, B, edge=False)
    spikes(p, [(12, 0, 0, 12)], C, 4)


def arms_dishes(p, f):  # three round ears that talk over everyone
    k = swell(f)
    for a in (0.0, 2.2, -2.2):
        at = on(a, 18)
        p.limb((0, 0), at, 2.4, 2.0, B)
        p.oval(*at, 10, 10, C)
        p.oval(*at, 7.4, 7.4, A)
        p.oval(*at, 4.6 + (f % 2) * 1.0, 4.6 + (f % 2) * 1.0, L, edge=False)
        p.oval(*at, 2.6, 2.6, BLACK, edge=False)
    p.limb((-4, 0), (-24, 0), 1.4, 1.0, C)
    p.oval(-25, 0, 2 + k * 2, 2 + k * 2, L)


def arms_bladder(p, f):  # skin stretched tight, with valves in it
    r = 19 + sway(f) + swell(f) * 5
    p.oval(-2, 0, r, r, A)
    p.oval(-4, 0, r * 0.76, r * 0.76, B)
    for i in range(7):
        a = i * T / 7 + 0.45
        at = on(a, r - 1, -2)
        p.oval(*at, 3.4, 3.4, C)
        p.oval(*at, 1.6 + swell(f), 1.6 + swell(f), L, edge=False)
    p.oval(-7, -5, 5, 3.4, L, edge=False)


def arms_torch(p, f):  # a mask's worth of flame on a hose, and the bottles it comes from
    k = swell(f)
    for s in S2:
        p.limb((-20, s * 5), (-7, s * 5), 4.4, 4.4, C)
        p.oval(-22, s * 5, 2.4, 2.4, L)
    p.limb((-8, 8), (4, 16), 1.6, 1.6, BLACK)
    p.limb((0, 9), (12, 12), 3.2, 2.6, A)
    p.limb((8, 13), (21, 9), 2.6, 2.0, B)
    p.poly([(21, 5), (30 + (f % 2) * 2 + k * 2, 8), (21, 12)], L)
    p.oval(22, 8.6, 2, 2, WHITE, edge=False)
    p.limb((0, -9), (13, -11), 3.2, 2.4, A)
    for t in (-0.5, 0.5):
        p.limb((13, -11), on(t, 8, 13, -11), 1.8, 1.0, C)


def arms_hook(p, f):  # a barbed gaff on a coil of line
    out = 6 if f == 6 else -swell(f) * 7
    p.limb((0, 10), (11 + out, 9), 3.4, 2.6, A)
    p.limb((-8, 12), (24 + out, 7), 1.5, 1.2, B)
    hook(p, (24 + out, 7), (31 + out * 0.4, 3), (24 + out, -3), 2.0, C)
    p.limb((0, -9), (8, -13), 3.2, 2.4, A)
    for r, m in ((8, C), (6, B), (4, C), (2, L)):
        p.oval(10, -15, r, r, m)


def arms_rings(p, f):  # the same shape again, a little behind, and again
    for i, r in ((3, 25), (2, 19), (1, 13)):
        x = -i * 4 + sway(f + i)
        for q in range(9):
            a = q * T / 9 + i * 0.3 + f * 0.1
            p.limb(on(a, r, x), on(a + 0.42, r, x), 1.3, 0.8, L if i == 1 else (C if i == 2 else B), edge=i == 1)
    for s in S2:
        hook(p, (0, s * 7), (14, s * 13), (22 + swell(f) * 3, s * 4), 2.4, A, C)


def arms_sail(p, f):  # a kite with a person's worth of claws under it
    b = sway(f, 2.0) - swell(f) * 5
    p.poly([(23, 0), (-2, 29 - b), (-9, 14), (-28, 0), (-9, -14), (-2, -29 + b)], A)
    p.poly([(16, 0), (-3, 21 - b), (-8, 10), (-20, 0), (-8, -10), (-3, -21 + b)], B, flat=True)
    p.limb((23, 0), (-28, 0), 1.2, 1.2, C)
    p.limb((-2, 28 - b), (-2, -28 + b), 1.2, 1.2, C)
    for s in S2:
        p.oval(-2, s * (24 - b), 2, 2, L)


def arms_antlers(p, f):  # a rack of tines held low
    k = -swell(f) * 4 + (4 if f == 6 else 0)
    for s in S2:
        p.limb((8 + k, s * 4), (14 + k, s * 14), 2.8, 2.2, C)
        p.limb((14 + k, s * 14), (29 + k * 0.4, s * 17), 2.2, 0.5, C)
        p.limb((14 + k, s * 14), (6 + k, s * 24), 2.0, 0.5, C)
        p.limb((18 + k, s * 15), (28 + k * 0.4, s * 9), 1.6, 0.4, C)
        p.limb((11 + k, s * 9), (24 + k * 0.5, s * 4), 1.6, 0.4, C)
        p.limb((-4, s * 9), (-18, s * 13), 1.4, 0.6, L, edge=False)


def arms_pipes(p, f):  # a fan of pipes held to the mouth
    k = swell(f)
    for i in range(5):
        a = (i - 2) * 0.24
        p.limb(on(a, 9), on(a, 25 - abs(i - 2) * 3 + k * 2), 2.6, 2.6, C if i % 2 else B)
        p.oval(*on(a, 25 - abs(i - 2) * 3 + k * 2), 1.4 + k, 1.4 + k, L, edge=False)
    p.limb(on(-0.7, 14), on(0.7, 14), 1.4, 1.4, A)
    for s in S2:
        p.limb((-1, s * 9), (12, s * 9), 2.8, 2.2, A)


def arms_stinger(p, f):  # a barb longer than the rest of it
    k = swell(f)
    p.poly([(28 + (4 if f == 6 else 0) - k * 4, 0), (10, 3), (6, 0), (10, -3)], C)
    p.oval(6, 0, 4 + k, 4 + k, L)
    for i, x in enumerate((-6, -13, -19)):
        p.oval(x, sway(f + i), 8 - i * 1.7, 8 - i * 1.7, B if i % 2 else A)


def arms_trowels(p, f):  # flat hands of wax, and a load of it on the back
    k = swell(f)
    for i in range(3):
        for q in range(2 + i % 2):
            p.poly([on(j * T / 6 + 0.5, 5.4, -8 - i * 7, (q - (1 + i % 2) / 2) * 10) for j in range(6)], C if (i + q) % 2 else L)
    for s in S2:
        h = (17 - k * 5 + (5 if f == 6 else 0), s * (15 - k * 2))
        p.limb((0, s * 10), h, 4.0, 3.2, A)
        p.poly([(h[0] - 3, h[1] - 7), (h[0] + 9, h[1] - 6), (h[0] + 12, h[1]), (h[0] + 9, h[1] + 6), (h[0] - 3, h[1] + 7)], C, flat=True)


def arms_eggsac(p, f):  # a string of eggs behind, some already lit
    for i, (x, y, r) in enumerate(((-12, 0, 11), (-22, 8, 7), (-23, -7, 8), (-13, 13, 6), (-13, -13, 6))):
        w = r + swell(f) + sway(f + i, 0.6)
        p.oval(x, y, w, w, B)
        p.oval(x, y, w * 0.62, w * 0.62, L if (i + f) % 3 == 0 else A, edge=False)
    for s in S2:
        hook(p, (4, s * 7), (14, s * 14), (22, s * 9), 2.2, A, C)


def arms_rods(p, f):  # a quiver of rods, and one ready to throw
    k = -swell(f) * 9 + (8 if f == 6 else 0)
    for i, a in enumerate((2.5, 2.8, 3.14, 3.5, 3.8)):
        p.limb((-2, 0), on(a, 27 - (i % 2) * 3), 1.3, 1.3, C)
        p.oval(*on(a, 27 - (i % 2) * 3), 2.2, 2.2, L)
    p.limb((0, 10), (9 + k, 14), 3.2, 2.6, A)
    if f != 6:
        p.limb((-6 + k, 14), (24 + k, 14), 1.5, 1.2, C)
        p.oval(25 + k, 14, 2.6, 2.6, L)
    p.limb((0, -10), (12, -9), 3.0, 2.2, A)


def arms_prongs(p, f):  # two copper forks with the air alive between them
    k = swell(f)
    for s in S2:
        p.limb((0, s * 9), (12, s * 13), 3.2, 2.4, A)
        p.limb((12, s * 13), (17, s * 9), 1.8, 1.8, C)
        for y in (6.5, 12):
            p.limb((16, s * 10), (28, s * y), 1.6, 1.2, C)
        p.oval(28, s * 6.5, 1.8 + k, 1.8 + k, L)
    z = [(28, -6), (24 + (f % 2) * 4, -2), (30 - (f % 2) * 4, 2), (28, 6)]
    for a, b in zip(z, z[1:]):
        p.limb(a, b, 0.9 + k * 0.6, 0.9 + k * 0.6, L, edge=False)


def arms_cloud(p, f):  # the weather it stands in
    for i in range(9):
        a = i * T / 9 + 0.2
        d = 17 + (i % 3) * 2.6 + sway(f + i, 0.8)
        p.oval(*on(a, d), 9 - (i % 2) * 1.6, 9 - (i % 2) * 1.6, B if i % 2 else A)
    p.oval(0, 0, 18, 18, A)
    for i in range(3):
        a = i * T / 3 + f * 0.7
        c, d, e = on(a, 9), on(a + 0.3, 15), on(a + 0.05, 23 + swell(f) * 4)
        p.limb(c, d, 1.4, 1.4, L, edge=False)
        p.limb(d, e, 1.4, 0.5, L, edge=False)


def arms_jaws(p, f):  # a trap worn as a collar
    g = {4: 4.0, 5: 7.0, 6: -4.0}.get(f, sway(f, 0.8))
    for s in S2:
        pts = [on(s * (0.35 + i * 0.27), 25 + g, -2, 0) for i in range(8)] + [on(s * (2.24 - i * 0.27), 20 + g, -2, 0) for i in range(8)]
        p.poly(pts, B, flat=True)
        for i in range(6):
            a = s * (0.45 + i * 0.32)
            p.poly([on(a - 0.12, 21 + g, -2), on(a, 12 + g, -2), on(a + 0.12, 21 + g, -2)], C)
    for s in S2:
        p.oval(-15, s * 12, 3.4, 3.4, L)


def arms_sucker(p, f):  # mostly mouth
    r = 11 + swell(f) * 2 + (3 if f == 6 else 0)
    p.oval(9, 0, r, r, A)
    p.oval(10, 0, r * 0.8, r * 0.8, BLACK, edge=False)
    teeth(p, r * 0.86, r * 0.4, 10, C, 10, 0, 0.2)
    p.oval(10, 0, 2.6, 2.6, L, edge=False)


def arms_censer(p, f):  # a smoking bowl on three chains, and a spade
    k = swell(f)
    c = (20 + k * 3, sway(f, 4.0))
    for y in (-10, 10):
        p.limb((2, y), (c[0] - 4, c[1] + y * 0.3), 1.0, 1.0, C)
    for s in S2:
        p.limb((0, s * 10), (8, s * 12), 3.4, 2.6, A)
    p.oval(*c, 8, 8, C)
    p.oval(*c, 5.4 + k, 5.4 + k, L)
    p.oval(*c, 2.4 + k, 2.4 + k, WHITE, edge=False)
    p.limb((-26, -14), (4, -17), 1.6, 1.6, B)
    p.poly([(-24, -20), (-30, -18), (-31, -12), (-24, -9)], C)


def arms_clock(p, f):  # a round face for a shell, hands moving
    p.oval(-2, 0, 18, 18, C)
    p.oval(-2, 0, 15, 15, A)
    for i in range(12):
        a = i * T / 12
        p.limb(on(a, 11.6, -2), on(a, 14, -2), 0.8 if i % 3 else 1.3, 0.8 if i % 3 else 1.3, C, edge=False)
    m = f * T / 8
    p.limb((-2, 0), on(m, 12, -2), 1.3, 0.8, L)
    p.limb((-2, 0), on(m * 0.25 - 1.2, 7, -2), 1.6, 1.2, L)
    for s in S2:
        p.oval(-14, s * 14, 5, 5, B)
        p.oval(-14, s * 14, 2.4 + swell(f) * 1.6, 2.4 + swell(f) * 1.6, L, edge=False)


def arms_weight(p, f):  # a tall case with a wheel at the top of it: the weight itself swings free
    for s in S2:
        p.poly([(11, s * 9), (8, s * 19), (-12, s * 19), (-16, s * 9)], B, flat=True)
        for x in (-8, -1, 6):
            p.limb((x, s * 11), (x, s * 17), 1.0, 1.0, C, edge=False)
    for i in range(12):
        a = i * T / 12 + f * 0.13
        p.poly([on(a - 0.13, 9), on(a - 0.08, 14), on(a + 0.08, 14), on(a + 0.13, 9)], C)
    p.oval(0, 0, 10, 10, C)
    p.oval(0, 0, 6.4, 6.4, A)
    p.oval(0, 0, 3 + swell(f), 3 + swell(f), L)


def arms_inkwell(p, f):  # a pot of ink on its back and a brush wet with it
    k = -swell(f) * 7 + (7 if f == 6 else 0)
    p.oval(-13, 0, 12, 12, C)
    p.oval(-13, 0, 8.6, 8.6, BLACK)
    p.oval(-15 + sway(f), -2, 3, 2, L, edge=False)
    p.limb((0, 9), (10 + k, 12), 3.0, 2.4, A)
    p.limb((2 + k, 15), (19 + k, 9), 1.5, 1.5, B)
    p.poly([(18 + k, 5), (29 + k * 0.4, 5), (20 + k, 12)], BLACK)
    p.oval(25 + k * 0.4, 6.4, 1.4, 1.4, L, edge=False)
    p.limb((0, -9), (11, -10), 3.0, 2.2, A)


def arms_folds(p, f):  # sheets creased to points; they open when it does
    g = {4: 5.0, 5: 9.0, 6: 10.0}.get(f, 0.0)
    for i, a in enumerate((0.55, 1.35, 2.2, 3.0)):
        for s in S2:
            t = s * (a + g * 0.012)
            d = 17 + g + (i % 2) * 4 + sway(f + i)
            p.poly([on(t, d), on(t + 0.42, d * 0.55), (0, 0)], C, flat=True)
            p.poly([on(t, d), on(t - 0.42, d * 0.55), (0, 0)], A if i % 2 else B, flat=True)
            p.limb((0, 0), on(t, d * 0.9), 0.5, 0.4, L, edge=False)


def arms_quill(p, f):  # a feather longer than its arm, and the page it answers to
    k = -swell(f) * 6 + (6 if f == 6 else 0)
    p.poly([(4, -19), (18, -17), (18, -5), (4, -6)], C, flat=True)
    for y in (-15.6, -12.6, -9.6):
        p.limb((7, y), (15, y + 1), 0.6, 0.6, B, edge=False)
    p.limb((0, 9), (11 + k, 11), 3.0, 2.4, A)
    p.poly([(26 + k * 0.5, 3), (12 + k, 9), (-6 + k, 24), (-16 + k, 27), (-10 + k, 20), (8 + k, 11)], C)
    p.limb((24 + k * 0.5, 4), (-12 + k, 25), 0.8, 0.6, B, edge=False)
    p.oval(26 + k * 0.5, 3, 2 + swell(f), 2 + swell(f), L)


def arms_mirror(p, f):  # one great pane carried before it
    x = 15 + (5 if f == 6 else 0) + sway(f)
    for s in S2:
        p.limb((-2, s * 11), (x - 2, s * 13), 4.0, 3.2, B)
    p.poly([(x + 5, -24), (x + 9, 0), (x + 5, 24), (x - 1, 24), (x + 2, 0), (x - 1, -24)], C, flat=True)
    for y0, y1, m in ((-22, -9, L), (-8, 7, A), (8, 22, L)):
        p.poly([(x + 5, y0), (x + 7, y0 + 2), (x + 7, y1 - 2), (x + 5, y1), (x + 2, y1), (x + 2, y0)], m, flat=True, edge=False)
    p.limb((x + 6, -12), (x + 7, 2), 0.8, 0.8, WHITE, edge=False)


def arms_shardfists(p, f):  # broken panes grown out of its forearms
    s0, k = step_of(f), swell(f)
    for s in S2:
        h = (12 + s0 * s * 3 - k * 5 + (7 if f == 6 else 0), s * 13)
        p.limb((0, s * 9), h, 4.0, 3.4, B)
        spikes(p, [(*h, s * t, d) for t, d in ((-0.5, 14), (0.1, 17), (0.8, 12), (1.6, 9))], C, 3)
        p.oval(*h, 3 + k, 3 + k, L)


def arms_veils(p, f):  # strips of light that do not quite agree where they are
    for i, a in enumerate((0.7, 1.3, 1.9, 2.5)):
        for s in S2:
            d = 24 + sway(f + i, 2.0) + swell(f) * 3
            p.poly([on(s * a, 7), on(s * (a + 0.16), d * 0.7), on(s * a, d), on(s * (a - 0.2), d * 0.7)], (A, L, B, C)[i])
    p.oval(8, 0, 6, 6, L)


def arms_sickles(p, f):  # two thin crescents
    k = swell(f)
    for s in S2:
        if f == 6:
            hook(p, (2, s * 8), (18, s * 14), (30, s * -4), 2.6, B, C)
        else:
            hook(p, (0, s * 8), (6 - k * 6, s * (20 + k * 3)), (24 - k * 10, s * (15 + k * 6)), 2.6, B, C)
        p.oval(6 - k * 6, s * (20 + k * 3) if f != 6 else s * 14, 1.6, 1.6, L, edge=False)


def arms_maws(p, f):  # a snuffer for a hand, and a throat full of what it took
    k = swell(f)
    p.oval(-4, 0, 15 + sway(f), 15 + sway(f), B)
    for i in range(3):
        p.oval(-9 + i * 5, (i - 1) * 6, 3.6 - i * 0.4, 3.6 - i * 0.4, L)
    p.limb((0, -10), (14, -13), 3.2, 2.4, A)
    p.poly([(14, -20), (27 + k * 2, -13), (14, -6)], C)
    p.limb((0, 10), (13, 12), 3.2, 2.4, A)
    p.oval(18, 12, 7 + k * 2, 7 + k * 2, C)
    p.oval(18, 12, 4.4 + k * 2, 4.4 + k * 2, BLACK, edge=False)


def arms_anchor(p, f):  # an anchor on a chain, dragged until it is wanted
    k = swell(f)
    x0 = 6 if f == 6 else -k * 4
    for s in S2:
        p.limb((0, s * 11), (10 + x0, s * 7), 4.0, 3.0, A)
    p.limb((6 + x0, 0), (27 + x0 * 0.5, 0), 2.6, 2.6, C)
    p.limb((11 + x0, -8), (11 + x0, 8), 1.8, 1.8, C)
    for s in S2:
        p.limb((27 + x0 * 0.5, 0), (20 + x0 * 0.5, s * 14), 3.0, 1.6, C)
        p.poly([(17 + x0 * 0.5, s * 11), (15 + x0 * 0.5, s * 20), (24 + x0 * 0.5, s * 15)], C)
    p.oval(6 + x0, 0, 3.6, 3.6, L)
    for i in range(4):
        p.oval(-8 - i * 5, sway(f + i, 1.5), 3, 2.2, C)


def body_waxwall(p, f):  # cells stacked across the way, cracking as they go
    for i, (x, y) in enumerate(((0, 0), (0, 13), (0, -13), (11, 6.5), (11, -6.5), (-11, 6.5), (-11, -6.5))):
        p.poly([on(j * T / 6, 8.4, x, y) for j in range(6)], A if i % 2 else C, flat=True)
        p.poly([on(j * T / 6, 5.2, x, y) for j in range(6)], L if i in (0, 3, 6) else B, flat=True)


def body_egg(p, f):  # it moves a little
    w = sway(f) + swell(f) * 1.5
    p.oval(0, 0, 14 + w, 11 + w * 0.6, A)
    p.oval(1, 0, 10 + w, 7.6 + w * 0.6, B)
    p.oval(3, 0, 5 + w, 4 + w * 0.5, L)
    p.limb((-8, -5), (4, -8), 1.0, 0.6, C, edge=False)
    p.oval(2 + w, 0, 2, 2, BLACK, edge=False)


def body_cog(p, f):  # a wheel that got away
    for i in range(10):
        a = i * T / 10 + f * T / 40
        p.poly([on(a - 0.2, 17), on(a - 0.13, 25), on(a + 0.13, 25), on(a + 0.2, 17)], C)
    p.oval(0, 0, 19, 19, C)
    p.oval(0, 0, 14, 14, A)
    for i in range(5):
        a = i * T / 5 + f * T / 40
        p.oval(*on(a, 9), 3.2, 3.2, BLACK)
    p.oval(0, 0, 5, 5, B)


SIGNS = [n for n in list(globals()) if n.startswith(("arms_", "body_"))]
