"""What each miniboss carries that nothing else does: one part for every level. Drawn like the parts in foes.py, in four marker
materials (A hide, B second hide, C horn, L light), only at the largest size. +x is where it faces; keep within 36 units."""
import math

from foes import A, B, BLACK, C, L, bar, hook, on, spikes, step_of, swell, teeth

T = math.tau
S2 = (-1, 1)


def ring(n, d, turn=0.0):
    return [(turn + i * T / n, on(turn + i * T / n, d)) for i in range(n)]


def slab(p, at, a, long_, wide, r, **k):
    """A box turned to face a."""
    x, y = at
    f, s = on(a, long_), on(a + T / 4, wide)
    p.poly([(x + f[0] + s[0], y + f[1] + s[1]), (x + f[0] - s[0], y + f[1] - s[1]), (x - f[0] - s[0], y - f[1] - s[1]), (x - f[0] + s[0], y - f[1] + s[1])], r, flat=True, **k)


def beat(f):
    return math.sin(f / 4 * T) if f < 4 else 0.0


# ---- the drowned temple
def sig_tablets(p, f):  # carved stones drifting round it
    for i, (a, at) in enumerate(ring(5, 29 + swell(f) * 4 + beat(f), 0.5)):
        slab(p, at, a, 3.4, 6.4, A if i % 2 else C)
        for k in (-3, 0, 3):
            p.dot(*on(a + T / 4, k, *at), L[1])
        p.limb(on(a + T / 4, 3.6, *at), on(a - T / 4, 3.6, *at), 0.7, 0.7, L, edge=False)


def sig_gate(p, f):  # the two leaves of a gate worn as shoulders
    k = swell(f) * 5
    for s in S2:
        p.poly([(9, s * (12 + k)), (9, s * (31 + k)), (3, s * (34 + k)), (-7, s * (33 + k)), (-9, s * (12 + k))], C, flat=True)
        for y in (17, 22, 27):
            p.limb((8, s * (y + k)), (-7, s * (y + k)), 1.2, 1.2, B)
        p.oval(1, s * (22 + k), 2.6, 2.6, L)


def sig_scrolls(p, f):  # long strips of writing trailing from its back
    for i, a in enumerate((2.3, 2.75, 3.14, -2.75, -2.3)):
        w = beat(f + i) * 2
        p.limb(on(a, 8), on(a, 22), 3.0, 3.0, C)
        p.limb(on(a, 22), (on(a, 34)[0], on(a, 34)[1] + w), 3.0, 1.8, C)
        for d in (13, 18, 23, 28):
            p.limb(on(a - 0.07, d), on(a + 0.07, d), 0.5, 0.5, B, edge=False)
    p.oval(-8, 0, 5, 9, B)


def sig_bell(p, f):  # a cracked bell for a crown
    k = beat(f) * 1.5
    p.oval(-3 + k, 0, 17, 17, C)
    p.oval(-3 + k, 0, 12.5, 12.5, B)
    p.oval(-3 + k, 0, 8, 8, C)
    p.oval(-3 + k, 0, 3 + swell(f) * 2.5, 3 + swell(f) * 2.5, L, edge=False)
    p.poly([(12, 5), (7, 3), (8, 7), (2, 6), (9, 10)], BLACK, edge=False)


def sig_keys(p, f):  # a ring of great keys at the hip, and a doorway behind it
    p.poly([(-8, -20), (-14, -26), (-22, -18), (-22, 18), (-14, 26), (-8, 20), (-12, 12), (-14, 0), (-12, -12)], B, flat=True)
    for s in S2:
        for i, a in enumerate((0.4, 0.95, 1.5)):
            at = on(s * a, 13)
            e = on(s * a, 30 + swell(f) * 4)
            p.limb(at, e, 1.6, 1.6, C)
            p.oval(*at, 3.2, 3.2, C)
            slab(p, on(s * a + 0.1, 27), s * a, 1.2, 3.2, C)
    p.oval(-14, 0, 3.4, 3.4, L)


def sig_chalice(p, f):  # an overflowing cup held over its head
    p.poly([(4, -9), (20, -13), (24, 0), (20, 13), (4, 9), (0, 0)], C)
    p.oval(17, 0, 6, 11, L)
    p.oval(17, 0, 3.4 + swell(f) * 2, 7 + swell(f) * 2, B, edge=False)
    for s in S2:
        p.limb((4, s * 6), (-8, s * 14), 3.4, 2.4, B)
        for i in range(3):
            p.oval(8 - i * 9, s * (17 + i * 3 + (f + i) % 3), 2.4 - i * 0.4, 2.4 - i * 0.4, L)


# ---- the frozen planet
def sig_lantern(p, f):  # a cage of ice with a flame in it, on a crook
    hook(p, (-6, 8), (10, 22), (26, 14), 2.6, B)
    at = (26, 10 + beat(f))
    p.oval(*at, 8.4, 8.4, C)
    p.oval(*at, 6 + swell(f) * 2, 6 + swell(f) * 2, L)
    for a, q in ring(6, 8):
        p.limb((at[0] + q[0], at[1] + q[1]), (at[0] + q[0] * 0.5, at[1] + q[1] * 0.5), 1.1, 0.6, B)
    spikes(p, [(-4, -8, -2.4, 22), (-6, -3, -2.9, 18)], C, 3.0)


def sig_plough(p, f):  # a blade as wide as a road before its chest
    k = swell(f) * -4 + (5 if f == 6 else 0)
    p.poly([(20 + k, 0), (14 + k, -20), (4 + k, -32), (8 + k, -16), (10 + k, 0), (8 + k, 16), (4 + k, 32), (14 + k, 20)], C)
    p.poly([(12 + k, 0), (8 + k, -14), (4 + k, -20), (6 + k, 0), (4 + k, 20), (8 + k, 14)], B)
    for s in S2:
        p.limb((-4, s * 8), (8 + k, s * 15), 3, 2.4, A)


def sig_core(p, f):  # a cracked shell of ice round something burning
    for i, (a, at) in enumerate(ring(7, 15 + swell(f) * 7, 0.2)):
        p.poly([on(a - 0.4, 6, *at), on(a, 14, *at), on(a + 0.4, 6, *at), on(a + 2.2, 7, *at), on(a - 2.2, 7, *at)], C if i % 2 else A)
    p.oval(0, 0, 10 + swell(f) * 3, 10 + swell(f) * 3, L)
    for a, at in ring(7, 13, 0.65):
        p.limb((0, 0), at, 1.6, 0.4, L, edge=False)


def sig_antlers(p, f):  # a white crown that branches past its shoulders
    for s in S2:
        a, b, c = (6, s * 6), (2, s * 20), (14, s * 33)
        p.limb(a, b, 2.8, 2.4, C)
        p.limb(b, c, 2.4, 0.6, C)
        p.limb((3, s * 14), (17, s * 18), 1.8, 0.4, C)
        p.limb(b, (-10, s * 29), 2, 0.4, C)
        p.limb((8, s * 27), (20, s * 25), 1.6, 0.4, C)
        p.poly([(-4, s * 4), (-10, s * 14), (-30 + beat(f) * 2, s * 11), (-24, s * 4)], A)
    p.oval(9, 0, 2.4 + swell(f), 2.4 + swell(f), L)


def sig_ram(p, f):  # curled horns, frost breaking off them
    for s in S2:
        pts = [on(s * (0.5 + i * 0.55), 21 - i * 2.4, -2, s * 8) for i in range(7)]
        for i in range(6):
            p.limb(pts[i], pts[i + 1], 5.4 - i * 0.7, 4.8 - i * 0.7, C)
        spikes(p, [(-12, s * 9, s * 2.6, 20), (-15, s * 4, s * 2.9, 17)], A, 3.4)
    p.oval(14, 0, 4 + swell(f) * 2, 4 + swell(f) * 2, L)


def sig_skates(p, f):  # long runners of ice where its feet would be
    k = step_of(f) * 5
    for s in S2:
        x = k * s
        p.poly([(33 + x, s * 17), (24 + x, s * 21), (-22 + x, s * 20), (-30 + x, s * 17), (-22 + x, s * 15), (24 + x, s * 14)], C)
        p.limb((22 + x, s * 17.5), (-20 + x, s * 17.5), 0.8, 0.8, L, edge=False)
        p.limb((4, s * 5), (4 + x, s * 16), 2.6, 2.2, B)
    p.poly([(-6, -8), (-34, -5 + beat(f) * 3), (-28, 0), (-34, 5 + beat(f) * 3), (-6, 8)], A)


# ---- the desert
def sig_sails(p, f):  # ribbed ears that catch every sound
    k = beat(f) * 1.6 + swell(f) * 4
    for s in S2:
        p.poly([(6, s * 5), (18, s * (24 + k)), (4, s * (34 + k)), (-12, s * (30 + k)), (-14, s * 14), (-6, s * 4)], B)
        for q in ((18, 24), (4, 34), (-12, 30)):
            p.limb((0, s * 6), (q[0], s * (q[1] + k)), 1.8, 0.8, C)
        p.oval(0, s * 17, 3, 3, L)


def sig_hulk(p, f):  # half a ship for a shell
    p.poly([(12, -10), (6, -24), (-14, -27), (-31, -17), (-34, 0), (-31, 17), (-14, 27), (6, 24), (12, 10), (4, 0)], B, flat=True)
    for x in (-26, -16, -6):
        p.limb((x, -22 if x > -20 else -15), (x, 22 if x > -20 else 15), 1.4, 1.4, C)
    p.poly([(2, -7), (-22, -8), (-27, 0), (-22, 8), (2, 7)], A, flat=True)
    for y in (-15, 15):
        p.oval(-3, y, 3.2, 3.2, L)
    p.oval(-30, 0, 2.4 + swell(f) * 2, 4 + swell(f) * 2, L, edge=False)


def sig_coffin(p, f):  # a painted lid on its back, not quite shut
    k = swell(f) * 5
    p.poly([(13, -7), (13, 7), (2, 14), (-30, 8), (-30, -8), (2, -14)], BLACK, flat=True)
    p.poly([(13, -7 + k), (13, 7 + k), (2, 14 + k), (-30, 8 + k), (-30, -8 + k), (2, -14 + k)], C, flat=True)
    p.poly([(9, -4 + k), (9, 4 + k), (2, 8 + k), (-26, 4 + k), (-26, -4 + k), (2, -8 + k)], A, flat=True)
    p.oval(3, k, 4, 4, L)
    for x in (-6, -13, -20):
        p.limb((x, -4 + k), (x, 4 + k), 1, 1, C, edge=False)


def sig_crates(p, f):  # a stack of other people's goods, roped on
    for x, y, w, r in ((-14, -11, 9, B), (-14, 9, 10, A), (-25, -2, 8, B), (-6, 0, 8, A)):
        slab(p, (x, y), 0.1, w, w, r)
        p.limb((x - w, y), (x + w, y), 1.1, 1.1, C, edge=False)
        p.limb((x, y - w), (x, y + w), 1.1, 1.1, C, edge=False)
    p.oval(-6, 0, 3 + swell(f) * 2, 3 + swell(f) * 2, L)
    for s in S2:
        p.limb((8, s * 9), (22, s * 21), 2.4, 2, B)
        p.oval(23, s * 22, 3.6, 3.6, C)


def sig_ribcage(p, f):  # it rides inside the bones of something larger
    k = swell(f) * 3
    p.limb((24, 0), (-32, 0), 2.6, 1.8, C)
    for i, x in enumerate((14, 5, -4, -13, -22)):
        w = (24, 30, 30, 26, 18)[i] - k
        for s in S2:
            hook(p, (x, s * 2), (x + 3, s * w), (x + 13, s * (w - 7)), 2.2, C)
    p.poly([(36, 0), (26, -7), (22, 0), (26, 7)], C)
    for s in S2:
        p.oval(27, s * 3, 1.6, 1.6, L)


def sig_fin(p, f):  # a fin that breaks the sand long before the rest does
    k = beat(f) * 3
    p.poly([(20, 0), (4, -4), (-20, -3 + k), (-35, k * 2), (-20, 3 + k), (4, 4)], C)
    for s in S2:
        p.poly([(8, s * 8), (2, s * 31), (-12, s * 34), (-6, s * 20), (-10, s * 8)], B)
        p.limb((4, s * 10), (-2, s * 28), 1.2, 0.5, L, edge=False)
    p.oval(6, 0, 2 + swell(f) * 2, 3 + swell(f) * 2, L)


# ---- the city
def sig_lamps(p, f):  # street lamps in place of arms
    for i, a in enumerate((0.7, 1.5, -0.7, -1.5)):
        e = on(a, 31 + swell(f) * 3)
        hook(p, on(a, 8), on(a + 0.16, 22), e, 2.2, B)
        p.oval(*e, 6, 6, C)
        p.oval(*e, 3.8 + (1.2 if (f + i) % 4 == 0 else 0) + swell(f) * 2, 3.8 + swell(f) * 2, L)


def sig_siren(p, f):  # a light bar and two loudspeakers
    p.poly([(4, -22), (4, 22), (-6, 24), (-6, -24)], B, flat=True)
    for y in (-16, -6, 6, 16):
        p.oval(-1, y, 4, 4, L if (int(y > 0) + f) % 2 else C)
    for s in S2:
        p.poly([(10, s * 22), (24 + swell(f) * 4, s * 15), (26 + swell(f) * 4, s * 33), (10, s * 28)], C)
        p.oval(22 + swell(f) * 4, s * 24, 3, 7, BLACK, edge=False)
        p.limb((-2, s * 22), (10, s * 25), 2.4, 2.4, B)


def sig_scales(p, f):  # a balance across its shoulders, never level
    k = beat(f) * 5 + swell(f) * 5
    p.limb((-2 + k, -28), (-2 - k, 28), 2.2, 2.2, C)
    for s in S2:
        at = (-2 - s * k, s * 27)
        p.oval(*at, 9, 9, C)
        p.oval(*at, 6.6, 6.6, B)
        for i in range(4):
            p.oval(at[0] + on(i * 1.7, 3)[0], at[1] + on(i * 1.7, 3)[1], 2, 2, L)
    p.oval(-2, 0, 5, 5, C)


def sig_saws(p, f):  # four turning blades for pruning
    for i, (a, at) in enumerate(ring(4, 25, T / 8)):
        p.limb(on(a, 7), at, 3, 2.4, B)
        for q in range(8):
            t = q * T / 8 + f * 0.3 * (1 if i % 2 else -1)
            p.poly([on(t, 10 + swell(f) * 2, *at), on(t + 0.7, 6, *at), on(t - 0.2, 5, *at)], C)
        p.oval(*at, 6.4, 6.4, C)
        p.oval(*at, 2.6, 2.6, L)


def sig_engine(p, f):  # built like the thing that does not stop at this station
    p.poly([(34, 0), (28, -9), (10, -14), (-26, -14), (-32, -8), (-32, 8), (-26, 14), (10, 14), (28, 9)], A, flat=True)
    p.poly([(27, -6), (14, -9), (14, 9), (27, 6)], BLACK, flat=True)
    for s in S2:
        p.oval(30, s * 5, 2.6, 2.6, L)
        p.limb((8, s * 14), (-26, s * 14), 1.6, 1.6, C)
        p.poly([(-32, s * 4), (-36 - (f % 2) * 0 - swell(f) * 0, s * 7), (-32, s * 10)], L, edge=False)
    for x in (4, -8, -20):
        p.limb((x, -9), (x, 9), 1.5, 1.5, B)


def sig_badge(p, f):  # a star of office larger than a shield
    k = swell(f) * 2
    p.poly([on(i * T / 10 + 0.0, (26 + k) if i % 2 == 0 else 12, -4, 0) for i in range(10)], C, flat=True)
    p.oval(-4, 0, 9, 9, B)
    p.oval(-4, 0, 5 + k, 5 + k, L)
    for s in S2:
        p.limb((6, s * 12), (27, s * 13), 3.4, 2.8, A)
        p.limb((27, s * 13), (34, s * 13), 1.8, 1.8, C)


def sig_chains(p, f):  # chains with hooks, dragged or thrown
    for i, a in enumerate((0.9, 1.9, 2.8, -0.9, -1.9, -2.8)):
        reach = 34 if f == 6 else 29 + beat(f + i) * 2 - swell(f) * 4
        d = 9
        while d < reach - 3:
            p.oval(*on(a + math.sin(d * 0.3) * 0.08, d), 2.4, 2.4, C)
            d += 5
        e = on(a, reach)
        hook(p, e, on(a + 0.9, 6, *e), on(a + 1.9, 6, *e), 1.8, B)
    p.oval(0, 0, 13, 13, B)
    p.limb((0, -8), (0, 8), 1.4, 1.4, L, edge=False)


# ---- the jungle
def sig_mossback(p, f):  # a shell with a small wood on it
    p.oval(-4, 0, 26, 24, B)
    for a, at in ring(6, 14):
        slab(p, (at[0] - 4, at[1]), a, 6, 7, A)
    for x, y, r in ((-14, -10, 6), (-2, 12, 7), (-18, 6, 5), (4, -8, 5)):
        p.oval(x, y, r, r, L)
        p.oval(x - 1, y - 1, r * 0.55, r * 0.55, C, edge=False)
    p.limb((20, 0), (33 + swell(f) * 2, 0), 5, 3.4, A)


def sig_web(p, f):  # its own web, carried stretched between eight legs
    k = beat(f)
    legs = ring(8, 34 + k, T / 16)
    for d in (14, 21, 28):
        for i in range(8):
            p.limb(on(legs[i][0], d), on(legs[i][0] + T / 8, d), 0.6, 0.6, L if d == 21 else C, edge=False)
    for a, at in legs:
        hook(p, on(a, 6), on(a + 0.1, 22), at, 2.2, B, C)
    p.oval(-9, 0, 12 + swell(f) * 2, 10 + swell(f) * 2, A)
    p.limb((-14, 0), (-4, 0), 1.6, 0.6, L, edge=False)


def sig_pipes(p, f):  # a row of crystal pipes that sound when it breathes
    for i, y in enumerate((-24, -16, -8, 0, 8, 16, 24)):
        n = 30 - abs(y) * 0.55 + (swell(f) * 4 if i % 2 else 0)
        p.poly([(2, y - 3.4), (2, y + 3.4), (-n, y * 1.15 + 2.6), (-n - 4, y * 1.15), (-n, y * 1.15 - 2.6)], C if i % 2 else A, flat=True)
        p.limb((-2, y), (-n + 4, y * 1.1), 0.8, 0.8, L, edge=False)


def sig_caps(p, f):  # shelves of fungus grown over it
    for x, y, r in ((-20, -14, 11), (-22, 12, 12), (-6, 20, 9), (-4, -22, 10), (-8, 0, 14)):
        g = r + beat(f + x) * 0.6 + swell(f) * 2
        p.oval(x, y, g, g, A)
        p.oval(x - 1, y - 1, g * 0.62, g * 0.62, B)
        for a, at in ring(4, g * 0.7, x):
            p.oval(x + at[0], y + at[1], 1.5, 1.5, L, edge=False)


def sig_logs(p, f):  # a dam of driftwood with moss between
    for x, y, a in ((-16, 0, 1.5), (-10, -4, 1.75), (-22, 3, 1.3), (-4, 2, 1.62)):
        s, e = on(a, 30, x, y), on(a + math.pi, 30, x, y)
        p.limb(s, e, 4.4, 3.8, B)
        for q in (s, e):
            p.oval(*q, 3, 3, C)
    for y in (-18, -6, 8, 20):
        p.oval(-12, y, 4, 3.4, A)
    for s in S2:
        p.poly([(8, s * 5), (31 + swell(f) * 3, s * 12), (14, s * 13)], C)
    p.oval(-10, 0, 2.6, 2.6, L)


def sig_thorns(p, f):  # one spiral of thorn, wound right round it
    pts = [on(i * 0.5, 9 + i * 1.32 + swell(f) * 2) for i in range(20)]
    for i in range(19):
        p.limb(pts[i], pts[i + 1], 2.6, 2.6, B)
        if i % 2 and i > 3:
            spikes(p, [(*pts[i], i * 0.5 + 0.5, 8)], C, 1.8)
    for i in (6, 11, 16):
        p.oval(*pts[i], 3.4, 3.4, L)


# ---- the refinery
def sig_crane(p, f):  # a jib with a grab on the end
    k = 8 if f == 6 else -swell(f) * 6
    p.poly([(-20, -5), (24 + k, -3), (24 + k, 3), (-20, 5)], C, flat=True)
    for x in range(-16, 22, 6):
        p.limb((x, -4), (x + 4, 4), 0.8, 0.8, B, edge=False)
    for s in S2:
        hook(p, (24 + k, 0), (30 + k * 0.6, s * 10), (36, s * 3), 2.8, B, C)
        slab(p, (-20, s * 10), 0, 8, 5, A)
    p.oval(-20, 0, 7, 7, B)
    p.oval(-20, 0, 3.6, 3.6, L)


def sig_ladle(p, f):  # a ladle of metal, tilted a little more each time
    p.oval(13, 0, 16, 18, B)
    p.oval(14, 0, 12, 14, BLACK)
    p.oval(15 + swell(f) * 2, 0, 10.5, 12.5, L)
    p.oval(13, -2, 5, 6, C, edge=False)
    p.poly([(26, -5), (35, 0), (26, 5)], L)
    for s in S2:
        p.limb((8, s * 18), (-14, s * 15), 3, 3, C)


def sig_drums(p, f):  # barrels stacked on a rack, some already leaking
    for x, y in ((-10, -18), (-10, -6), (-10, 6), (-10, 18), (-23, -12), (-23, 0), (-23, 12)):
        p.oval(x, y, 6.6, 6.6, A if (x + y) % 4 else B)
        p.oval(x, y, 4.6, 4.6, B, edge=False)
        p.oval(x, y, 1.9 + swell(f) * 1.4, 1.9 + swell(f) * 1.4, L, edge=False)
    for s in S2:
        p.limb((8, s * 8), (24, s * 17), 3.6, 3, C)


def sig_rods(p, f):  # control rods, pulled out as it charges
    k = swell(f) * 7
    for i, (a, at) in enumerate(ring(8, 12, T / 16)):
        e = on(a, 25 + (k if i % 2 else beat(f) * 2))
        p.limb(at, e, 2.8, 2.8, C)
        p.oval(*e, 3.6, 3.6, B)
        p.limb(on(a, 15), on(a, 22), 1, 1, L, edge=False)
    p.oval(0, 0, 12, 12, B)
    p.oval(0, 0, 7 + swell(f) * 2, 7 + swell(f) * 2, L)


def sig_valves(p, f):  # wheels and nozzles
    for i, (a, at) in enumerate(ring(3, 22, math.pi / 3)):
        p.limb(on(a, 6), at, 4.4, 4, B)
        p.oval(*at, 9, 9, C)
        p.oval(*at, 6, 6, BLACK, edge=False)
        for q in range(3):
            t = q * T / 3 + f * 0.25
            p.limb(on(t, 8, *at), on(t + math.pi, 8, *at), 1.2, 1.2, C)
        p.oval(*at, 2.4, 2.4, L)
        n = a + math.pi / 3
        p.poly([on(n - 0.16, 14), on(n - 0.22, 30 + swell(f) * 4), on(n + 0.22, 30 + swell(f) * 4), on(n + 0.16, 14)], A)
        p.oval(*on(n, 29 + swell(f) * 4), 3, 3, L)


def sig_hardhat(p, f):  # two hammers and a brim
    k = {4: -8, 5: -12, 6: 7}.get(f, beat(f) * 2)
    for s in S2:
        h = (17 + k, s * 24)
        p.limb((-4, s * 10), h, 3, 2.6, B)
        slab(p, (h[0] + 4, h[1]), 0, 7, 9, C)
        p.limb((h[0] + 10, h[1] - 7), (h[0] + 10, h[1] + 7), 0.9, 0.9, L, edge=False)
    p.oval(0, 0, 15, 14, C)
    p.poly([(12, -11), (20, 0), (12, 11)], C)
    p.limb((10, 0), (-12, 0), 1.6, 1.6, B)


def sig_bellows(p, f):  # two lungs of leather and brass
    k = swell(f) * 7 + beat(f) * 1.5
    for s in S2:
        for i, r in enumerate((13, 11, 9)):
            p.oval(-6 - i * 6, s * (12 + k * 0.5), r + k * 0.4, 7 + k * 0.5, A if i % 2 == 0 else B)
        p.limb((4, s * 11), (30, s * 6), 3.4, 2, C)
        p.oval(31, s * 6, 2.6 + swell(f) * 2, 2.6 + swell(f) * 2, L)


# ---- the ocean
def sig_anchor(p, f):  # an anchor on a chain, taller than it is
    k = 6 if f == 6 else -swell(f) * 5
    p.limb((-24, 0), (22 + k, 0), 3, 3, C)
    p.oval(-27, 0, 5, 5, C)
    p.oval(-27, 0, 2.6, 2.6, BLACK, edge=False)
    p.limb((-14, -13), (-14, 13), 2.6, 2.6, B)
    for s in S2:
        pts = [(24 + k, 0), (18 + k, s * 14), (6 + k, s * 24)]
        p.limb(pts[0], pts[1], 4, 3.4, C)
        p.limb(pts[1], pts[2], 3.4, 2.4, C)
        spikes(p, [(*pts[2], s * 2.4, 11)], C, 4)
    p.oval(6, 0, 4, 4, L)


def sig_coils(p, f):  # its own length, wound under it
    n = 30
    pts = [on(i * 0.42 + beat(f) * 0.08, 32 - i * 0.74) for i in range(n)]
    for i in range(n - 1):
        p.limb(pts[i], pts[i + 1], 2.4 + i * 0.12, 2.5 + i * 0.12, A if (i // 2) % 2 else B)
    for i in range(3, n - 4, 5):
        p.oval(*pts[i], 1.8 + swell(f) * 1.4, 1.8 + swell(f) * 1.4, L, edge=False)


def sig_coral(p, f):  # a veil and a train of branching coral
    for i, a in enumerate((1.7, 2.2, 2.7, 3.14, -2.7, -2.2, -1.7)):
        b = on(a, 20)
        p.limb(on(a, 6), b, 3, 2.4, A if i % 2 else B)
        for t in (-0.5, 0.1, 0.6):
            e = on(a + t, 13 + swell(f) * 2, *b)
            p.limb(b, e, 2, 1.2, A if i % 2 else B)
            p.oval(*e, 1.8, 1.8, L)
    p.poly([on(0, 15), on(0.9, 13), on(1.5, 9), on(-1.5, 9), on(-0.9, 13)], C)


def sig_masts(p, f):  # lightning rods, already humming
    for i, (a, at) in enumerate(ring(5, 14, 0.3)):
        e = on(a, 33)
        p.limb(at, e, 2, 0.7, C)
        for d in (19, 24):
            p.limb(on(a - 0.16, d), on(a + 0.16, d), 1, 1, B, edge=False)
        if (f + i) % 2 or f in (4, 5, 6):
            q = on(a + T / 10, 25)
            p.limb(on(a, 28), q, 0.7, 0.7, L, edge=False)
            p.limb(q, on(a + T / 5, 28), 0.7, 0.7, L, edge=False)
    p.oval(0, 0, 13, 13, B)


def sig_wheel(p, f):  # a ship's wheel on its back, always hard over
    for i in range(8):
        a = i * T / 8 + f * 0.1 + swell(f) * 0.4
        p.limb(on(a, 5, -5, 0), on(a, 30, -5, 0), 1.6, 1.2, C)
    for i in range(20):
        p.limb(on(i * T / 20, 22, -5, 0), on((i + 1) * T / 20, 22, -5, 0), 2.4, 2.4, B)
    p.oval(-5, 0, 6, 6, C)
    p.oval(-5, 0, 3, 3, L)


def sig_lure(p, f):  # one light on a stalk, and too many teeth behind it
    k = beat(f) * 4
    hook(p, (-6, 0), (14, k), (31, k * 0.4), 2, B)
    p.oval(32, k * 0.4, 4.4 + swell(f) * 1.4, 4.4 + swell(f) * 1.4, L)
    p.oval(2, 0, 17, 21, A)
    p.oval(9, 0, 11, 16 + swell(f), BLACK)
    teeth(p, 17, 9, 11, C, 7, 0, 0.2)
    for s in S2:
        p.poly([(-8, s * 14), (-18, s * 33), (-24, s * 14)], B)


# ---- the station
def sig_orbits(p, f):  # three hoops at angles, each with its moon
    for i, (rx, ry, t) in enumerate(((32, 14, 0.4), (32, 14, 1.45), (32, 14, 2.5))):
        pts = []
        for q in range(24):
            x, y = math.cos(q * T / 24) * rx, math.sin(q * T / 24) * ry
            pts.append((x * math.cos(t) - y * math.sin(t), x * math.sin(t) + y * math.cos(t)))
        for q in range(24):
            p.limb(pts[q], pts[(q + 1) % 24], 0.9, 0.9, C, edge=False)
        p.oval(*pts[(f * 3 + i * 8) % 24], 4, 4, L)
    p.oval(0, 0, 12 + swell(f) * 2, 12 + swell(f) * 2, B)


def sig_split(p, f):  # cut in two, and still working
    k = 7 + swell(f) * 6 + beat(f)
    for s in S2:
        p.poly([(24, s * k), (20, s * (k + 12)), (-4, s * (k + 18)), (-26, s * (k + 11)), (-28, s * k)], A if s > 0 else B)
        p.limb((18, s * k), (-24, s * k), 1.4, 1.4, L, edge=False)
        p.poly([(16, s * (k + 4)), (34, s * (k + 3)), (14, s * (k + 9))], C)
    for x in (-18, -4, 10):
        p.limb((x, -k), (x + 3, k), 0.6, 0.6, L, edge=False)


def sig_glass(p, f):  # panes of a broken greenhouse, held like petals
    for i, (a, at) in enumerate(ring(7, 20 + swell(f) * 4)):
        p.poly([on(a, 14, *at), on(a + 1.3, 7, *at), on(a + math.pi, 11, *at), on(a - 1.3, 7, *at)], C if i % 2 else A, flat=True)
        p.limb(on(a, 9, *at), on(a + math.pi, 7, *at), 0.7, 0.7, L, edge=False)
    p.oval(0, 0, 9, 9, B)


def sig_mask(p, f):  # a face with nothing on it
    p.poly([(26, 0), (20, -14), (2, -21), (-18, -16), (-28, 0), (-18, 16), (2, 21), (20, 14)], B)
    p.poly([(23, 0), (18, -10), (4, -14), (-8, -8), (-10, 0), (-8, 8), (4, 14), (18, 10)], C)
    p.limb((8, -7), (8, -3), 1.2, 1.2, BLACK, edge=False)
    p.limb((8, 3), (8, 7), 1.2, 1.2, BLACK, edge=False)
    p.oval(1, 0, 1.4 + swell(f) * 3, 1.4 + swell(f) * 3, L, edge=False)


def sig_tethers(p, f):  # lines that hold it to nothing at all
    for i, a in enumerate((1.2, 2.0, 2.7, -1.2, -2.0, -2.7)):
        m = on(a + beat(f + i) * 0.12, 20)
        e = on(a - beat(f + i) * 0.1, 34)
        p.limb(on(a, 7), m, 1.1, 1.1, C)
        p.limb(m, e, 1.1, 0.9, C)
        slab(p, e, a, 2.4, 3, B)
    slab(p, (-14, 0), 0, 9, 13, B)
    for y in (-7, 7):
        p.oval(-22, y, 3 + swell(f) * 2, 3 + swell(f) * 2, L)
    p.oval(12, 0, 9, 9, C)
    p.oval(14, 0, 6, 6.4, BLACK, edge=False)


def sig_halo(p, f):  # light bent into a ring
    r = 28 + swell(f) * 5 + beat(f)
    for i in range(28):
        a, b = i * T / 28, (i + 1) * T / 28
        p.limb(on(a, r), on(b, r), 1.8 if i % 7 else 3.4, 1.8, L)
    p.oval(0, 0, 15, 15, BLACK)
    for a, at in ring(3, 19, f * 0.2):
        p.oval(*at, 2.4, 2.4, C)


def sig_batteries(p, f):  # a gun on every corner
    for i, (a, at) in enumerate(ring(4, 22, T / 8)):
        slab(p, at, a, 6, 7, B)
        for s in S2:
            q = on(a + T / 4, s * 3, *at)
            p.limb(q, on(a, 12 - (4 if f == 6 else 0), *q), 1.9, 1.7, C)
        p.oval(*at, 2.8 + swell(f) * 1.4, 2.8 + swell(f) * 1.4, L)
    p.poly([on(i * T / 8 + T / 16, 15) for i in range(8)], A, flat=True)


def sig_wings(p, f):  # six wings of something that was never a bird
    k = beat(f) * 0.08 - swell(f) * 0.16
    for s in S2:
        for i, a in enumerate((1.0, 1.7, 2.4)):
            t = s * (a + k)
            e = on(t, 35)
            p.poly([on(t, 6), on(t - s * 0.22, 21), e, on(t + s * 0.3, 24), on(t + s * 0.42, 12)], A if i % 2 else B)
            p.limb(on(t, 9), on(t, 31), 0.8, 0.5, L, edge=False)
            p.oval(*on(t + s * 0.05, 19), 2.2, 2.2, C)
    spikes(p, [(8, 0, 0, 14)], C, 3)


SIGNS = [n for n in list(globals()) if n.startswith("sig_")]
