"""What each miniboss of the far arm carries that nothing else does: one part for every level. Drawn like those in lords.py: four
marker materials (A hide, B second hide, C horn, L light), +x is where it faces, within 36 units."""
import math

from foes import A, B, BLACK, C, L, WHITE, bar, hook, on, spikes, step_of, swell, teeth
from lords import S2, T, beat, ring, slab


def hexa(p, x, y, r, m, turn=0.0):
    p.poly([on(turn + i * T / 6, r, x, y) for i in range(6)], m, flat=True)


def line(p, pts, w, m, **k):
    for a, b in zip(pts, pts[1:]):
        p.limb(a, b, w, w, m, **k)


# ---- the steppe
def sig_kites(p, f):  # a flock of them on short strings
    for i, (a, at) in enumerate(ring(6, 27 + beat(f) + swell(f) * 4, 0.4)):
        p.limb(on(a, 6), at, 0.7, 0.7, C)
        t = a + beat(f + i) * 0.2
        p.poly([on(t, 8, *at), on(t + T / 4, 5.4, *at), on(t + T / 2, 7, *at), on(t - T / 4, 5.4, *at)], (A, C, L)[i % 3])


def sig_fence(p, f):  # woven hurdles roped over its back
    for x in (-24, -12, 0, 12):
        p.limb((x, -24 + abs(x) * 0.3), (x + beat(f), 24 - abs(x) * 0.3), 2.0, 2.0, C)
    for y in (-18, -9, 0, 9, 18):
        line(p, [(-27, y), (-18, y + 2), (-6, y - 2), (6, y + 2), (17, y - 1)], 1.6, B if y % 2 else A)
    p.oval(-4, 0, 4 + swell(f), 4 + swell(f), L)


def sig_strings(p, f):  # a cross of wood above it, and everything hanging from that
    k = beat(f) * 3
    for a, b in (((-26, -8), (24, 8)), ((-8, 25), (8, -25))):
        p.limb(a, b, 2.6, 2.6, C)
    for x, y in ((-26, -8), (24, 8), (-8, 25), (8, -25)):
        p.limb((x, y), (x * 0.45 + k, y * 0.45), 0.6, 0.6, L, edge=False)
        p.oval(x, y, 2.6, 2.6, L)
        hook(p, (x, y), (x * 1.18, y * 1.2 + k), (x * 1.3 + 4, y * 1.24), 1.6, A, C)


def sig_horn(p, f):  # a horn long enough to call from one hill to the next
    k = swell(f)
    pts = [(-30, 16), (-20, 23), (-6, 22), (6, 13), (18, 6)]
    for i, (a, b) in enumerate(zip(pts, pts[1:])):
        p.limb(a, b, 2.4 + i * 1.3, 3.6 + i * 1.3, C)
        p.oval(*b, 3.6 + i * 1.3, 3.6 + i * 1.3, B)
    p.oval(26, 2, 9 + k * 2, 9 + k * 2, C)
    p.oval(27, 2, 6 + k * 2, 6 + k * 2, BLACK, edge=False)
    p.oval(27, 2, 2.4 + k * 2, 2.4 + k * 2, L, edge=False)


def sig_drumset(p, f):  # five skins, one of them stretched too tight
    for i, (a, at) in enumerate(ring(5, 22, 0.0)):
        r = (10, 8.6, 7.6, 7.6, 8.6)[i]
        p.oval(*at, r, r, B)
        p.oval(*at, r * 0.8, r * 0.8, C)
        hit = f in (4, 5, 6) and i in (0, 2, 3) or f % 4 == i % 4
        p.oval(*at, r * (0.5 if hit else 0.24), r * (0.5 if hit else 0.24), L, edge=False)
    line(p, [on(i * T / 5, 13) for i in range(6)], 1.2, B)


def sig_lancer(p, f):  # a pole twice its length with a pennant at the shoulder
    k = 6 if f == 6 else -swell(f) * 5
    p.limb((-28 + k, 11), (26 + k * 0.6, 11), 1.8, 1.6, B)
    p.poly([(35, 11), (24 + k * 0.5, 15), (22 + k * 0.5, 11), (24 + k * 0.5, 7)], C)
    w = beat(f) * 2
    p.poly([(-4, 12), (-18, 17 + w), (-30, 14 - w), (-26, 21 + w), (-16, 25), (-4, 19)], L)
    p.poly([(8, -8), (17, -14), (12, -23), (-4, -24), (-9, -13)], C, flat=True)
    p.oval(3, -16, 3, 3, L)


# ---- the hive
def sig_uncapper(p, f):  # a hot knife on each side for taking lids off
    k = swell(f)
    for s in S2:
        h = (14 - k * 5 + (6 if f == 6 else 0), s * 16)
        p.limb((-2, s * 9), h, 4.0, 3.0, A)
        p.poly([(h[0], h[1] - 3), (h[0] + 21, h[1] - s * 9), (h[0] + 18, h[1] + s * 2), (h[0], h[1] + 4)], C)
        p.limb((h[0] + 4, h[1]), (h[0] + 17, h[1] - s * 4), 0.9 + k * 0.5, 0.9 + k * 0.5, L, edge=False)
    for i, (x, y) in enumerate(((-16, 0), (-22, 10), (-22, -10))):
        hexa(p, x, y, 7, C)
        hexa(p, x, y, 4.4, L if i == 0 else B)


def sig_jars(p, f):  # shelves of honey, labelled
    for x in (-24, -11, 2):
        for y in (-18, -6, 6, 18):
            r = 6.0 + beat(f + x) * 0.2
            p.oval(x, y, r, r, C)
            p.oval(x, y, r * 0.7, r * 0.7, L if (x + y) % 5 else A)
            p.oval(x - 1.4, y - 1.4, 1.2, 1.2, WHITE, edge=False)
    p.limb((-30, -24), (8, -24), 1.4, 1.4, B)
    p.limb((-30, 24), (8, 24), 1.4, 1.4, B)


def sig_drips(p, f):  # it has not finished coming out of it
    p.oval(-4, 0, 23, 20, L)
    for i, (a, at) in enumerate(ring(9, 24, 0.2)):
        d = 5 + (i % 3) * 3 + beat(f + i) * 1.4
        p.limb(on(a, 16), on(a, 21 + d), 4.6, 2.4, L)
        p.oval(*on(a, 22 + d), 3.0, 3.0, L)
    p.oval(-4, 0, 14, 12, A)
    p.oval(-9, -5, 5, 3, WHITE, edge=False)


def sig_cradle(p, f):  # a basket of the unborn held against it
    p.oval(6, 0, 20, 23, C)
    p.oval(6, 0, 16, 19, B)
    for i, (x, y) in enumerate(((6, 0), (14, 9), (14, -9), (0, 11), (0, -11), (6, 17), (6, -17))):
        w = 5.2 + beat(f + i) * 0.4 + swell(f)
        p.oval(x, y, w, w * 0.8, A)
        p.oval(x + 1, y, w * 0.5, w * 0.4, L, edge=False)
    for i in range(7):
        p.limb((-13 + abs(i - 3) * 2, (i - 3) * 6), (-22, (i - 3) * 8), 1.4, 0.8, C)


def sig_halberd(p, f):  # a comb cut into a blade
    k = 7 if f == 6 else -swell(f) * 6
    p.limb((-30 + k, 15), (22 + k * 0.6, 12), 2.0, 2.0, B)
    for i, (x, y) in enumerate(((21, 12), (28, 7), (28, 17), (21, 21))):
        hexa(p, x + k * 0.5, y, 5.4, C)
        hexa(p, x + k * 0.5, y, 2.8, L if i < 2 else B)
    for i in range(3):
        hexa(p, -14 - i * 7, -14 + i * 4, 7 - i, A)


def sig_spoons(p, f):  # one for every dish
    for i, a in enumerate((0.55, 1.1, 1.7, 2.3, -0.55, -1.1, -1.7, -2.3)):
        d = 27 + (4 if f == 6 and abs(a) < 1 else 0) + beat(f + i)
        p.limb(on(a, 8), on(a, d - 3), 1.2, 1.2, C)
        p.oval(*on(a, d), 5.0, 4.0, C)
        p.oval(*on(a, d), 3.0, 2.4, L if i % 3 == 0 else B, edge=False)


# ---- the thunder
def sig_rodpack(p, f):  # a hedgehog of lightning rods
    for i, a in enumerate([2.0 + k * 0.29 for k in range(8)]):
        d = 32 - (i % 2) * 6
        p.limb(on(a, 6), on(a, d), 1.5, 1.2, C)
        p.oval(*on(a, d), 2.6 + swell(f), 2.6 + swell(f), L)
    p.oval(-6, 0, 11, 13, B)
    p.oval(-6, 0, 6, 8, A)


def sig_pylon(p, f):  # arms of lattice and insulators in strings
    for s in S2:
        for x in (-16, 0, 16):
            p.limb((0, s * 8), (x, s * 31), 1.6, 1.6, C)
        p.limb((-20, s * 31), (20, s * 31), 2.2, 2.2, C)
        p.limb((-14, s * 20), (14, s * 20), 1.6, 1.6, B)
        for x in (-19, 0, 19):
            p.oval(x, s * 33, 2.8, 2.8, L)
    for i in range(2):
        z = [(-19 + j * 9.5, (33 if i else -33) - (4 if (j + f) % 2 else 0) * (1 if i else -1)) for j in range(5)]
        line(p, z, 0.7 + swell(f) * 0.6, L, edge=False)


def sig_scissorbill(p, f):  # a bill like a pair of shears, a wing's length long
    g = {4: 6, 5: 10, 6: 0}.get(f, 3 + beat(f))
    for s in S2:
        p.poly([(6, s * 2), (12, s * (6 + g * 0.5)), (36, s * g * 0.9), (14, s * 0.4)], C)
    p.oval(6, 0, 7, 7, A)
    for s in S2:
        p.poly([(0, s * 7), (-10, s * 28), (-22, s * 35), (-16, s * 22), (-30, s * 24), (-18, s * 11)], B)
        p.poly([(-2, s * 7), (-11, s * 22), (-13, s * 10)], A)
    p.oval(9, 0, 2, 2, L)


def sig_stormeye(p, f):  # arms of cloud turning round one clear place
    for arm in range(3):
        for i in range(8):
            a = arm * T / 3 + i * 0.36 + f * 0.13
            d = 11 + i * 3.1
            p.oval(*on(a, d), 7.2 - i * 0.62, 7.2 - i * 0.62, (A, B, C)[(i + arm) % 3])
    p.oval(0, 0, 10, 10, BLACK)
    p.oval(0, 0, 5 + swell(f) * 3, 5 + swell(f) * 3, L)


def sig_armature(p, f):  # copper windings on an iron star
    for i in range(6):
        a = i * T / 6 + f * 0.09
        p.limb(on(a, 9), on(a, 30), 4.4, 5.4, B)
        for d in (14, 18.5, 23, 27.5):
            p.limb(on(a - 5.4 / d, d), on(a + 5.4 / d, d), 1.7, 1.7, C)
        p.oval(*on(a, 32), 2.0 + swell(f), 2.0 + swell(f), L)
    p.oval(0, 0, 10, 10, A)


def sig_fiddle(p, f):  # carried at the chin; the bow is the dangerous half
    k = {4: -6, 5: -10, 6: 9}.get(f, beat(f) * 4)
    p.oval(-2, -15, 10, 8, A)
    p.oval(9, -17, 7.6, 6.4, A)
    p.limb((12, -17), (32, -21), 1.8, 1.4, B)
    p.oval(3, -16, 2, 2.6, BLACK, edge=False)
    p.limb((-4, -15), (30, -20.5), 0.6, 0.6, L, edge=False)
    p.limb((0, 9), (12, 5 + k * 0.4), 2.6, 2.0, B)
    p.limb((6 + k * 0.5, 24), (10 + k * 0.5, -29), 1.3, 1.3, C)
    p.limb((8.6 + k * 0.5, 23), (12 + k * 0.5, -28), 0.7, 0.7, L, edge=False)


# ---- the marrow
def sig_bonesaw(p, f):  # a frame saw with somebody's initials on it
    k = 8 if f == 6 else beat(f) * 3 - swell(f) * 6
    p.limb((-4, 10), (8 + k, 15), 3.6, 2.8, A)
    line(p, [(4 + k, 15), (4 + k, 27), (33 + k * 0.3, 27), (33 + k * 0.3, 14)], 2.0, B)
    p.poly([(4 + k, 13), (33 + k * 0.3, 13), (33 + k * 0.3, 17), (4 + k, 17)], C, flat=True)
    for i in range(8):
        x = 6 + k + i * 3.3
        p.poly([(x, 13), (x + 1.6, 9.6), (x + 3.2, 13)], C, flat=True, edge=False)
    p.limb((8 + k, 15), (30, 15), 0.6, 0.6, L, edge=False)
    p.limb((-2, -10), (10, -16), 3.4, 2.4, A)
    hook(p, (10, -16), (20, -19), (24, -11), 1.6, C)


def sig_valveheart(p, f):  # it wears its own outside
    r = 1 + (0.1 if f % 4 in (0, 1) else 0) + swell(f) * 0.12
    for s in S2:
        p.oval(-4, s * 9 * r, 14 * r, 12 * r, A)
    p.poly([(4, -18 * r), (24 * r, 0), (4, 18 * r)], A)
    for s, x in ((1, -14), (-1, -10), (1, 0)):
        p.limb((x, s * 14), (x - 9, s * 31), 4.6, 3.6, B)
        p.oval(x - 9, s * 31, 4.4, 4.4, C)
        p.oval(x - 9, s * 31, 2.2, 2.2, BLACK, edge=False)
    line(p, [(-14, 4), (-4, 1), (4, 6), (16, 2)], 1.2, L, edge=False)
    line(p, [(-10, -9), (0, -5), (9, -8)], 1.0, L, edge=False)


def sig_backbone(p, f):  # thirty bones in one long S
    pts = [(28 - i * 4.4, math.sin(i * 0.62 + f * 0.4) * (4 + i * 1.1)) for i in range(15)]
    for i, (x, y) in enumerate(pts):
        w = 6.4 - i * 0.28
        for s in S2:
            p.limb((x, y), (x - 3, y + s * w * 1.9), 1.5, 0.5, C)
        p.oval(x, y, w * 0.62, w * 0.8, C)
        if i % 3 == 0:
            p.oval(x, y, 1.5 + swell(f), 1.5 + swell(f), L, edge=False)


def sig_ampoules(p, f):  # glass, and what is kept in it
    for i, (a, at) in enumerate(ring(7, 24 + swell(f) * 2, 0.22)):
        t = a
        p.limb(on(t, -7, *at), on(t, 5, *at), 4.6, 4.6, C)
        p.limb(on(t, -5, *at), on(t, 3 + beat(f + i), *at), 3.0, 3.0, L if i % 2 else A, edge=False)
        p.limb(on(t, 6, *at), on(t, 10, *at), 1.8, 1.2, C)
        p.limb(on(a, 8), on(a, 16), 1.0, 1.0, B)


def sig_mandible(p, f):  # a jaw wider than the rest of it
    g = {4: 5, 5: 9, 6: -4}.get(f, beat(f))
    for s in S2:
        pts = [(-12, s * 14), (-2, s * (28 + g * 0.4)), (16, s * (30 + g * 0.7)), (33, s * (12 + g)), (30, s * (7 + g)), (14, s * (19 + g * 0.7)), (0, s * 14)]
        p.poly(pts, B, flat=True)
        for i, (x, y) in enumerate(((3, 18), (10, 20), (17, 18), (23, 14), (29, 9))):
            p.poly([(x - 2.6, s * (y + g * 0.7)), (x + 2.6, s * (y - 1 + g * 0.7)), (x + 0.6, s * (y - 10 + g * 0.6))], C)
        p.oval(-6, s * 18, 3.6, 3.6, L)


def sig_syringes(p, f):  # one hand for each complaint
    for i, a in enumerate((0.45, 1.0, 1.6, -0.45, -1.0, -1.6)):
        k = 4 if f == 6 else -swell(f) * 3 + beat(f + i)
        p.limb(on(a, 6), on(a, 15 + k), 2.2, 1.8, A)
        p.limb(on(a, 15 + k), on(a, 25 + k), 3.4, 3.4, C)
        p.limb(on(a, 18 + k), on(a, 24 + k), 2.0, 2.0, L, edge=False)
        p.limb(on(a, 25 + k), on(a, 34 + k * 0.4), 0.9, 0.4, C)


# ---- the clock
def sig_windkey(p, f):  # there is a key in its back and it is turning
    a = f * T / 16
    p.limb((-26, 0), (-8, 0), 3.4, 3.4, C)
    for s in S2:
        at = (-26 + math.sin(a) * 2, s * 13 * abs(math.cos(a)) + s * 4)
        p.oval(*at, 9, 9 * (0.5 + 0.5 * abs(math.cos(a))), C)
        p.oval(*at, 5, 5 * (0.5 + 0.5 * abs(math.cos(a))), BLACK)
    for s in S2:
        h = (18 + (6 if f == 6 else -swell(f) * 5), s * 12)
        p.limb((0, s * 11), h, 4.0, 3.2, A)
        p.oval(*h, 6, 6, B)
        p.oval(*h, 3, 3, L)


def sig_hand(p, f):  # a hand off a clock tower, used as one
    a = {4: -0.5, 5: -0.9, 6: 0.35}.get(f, f * 0.1 - 0.15)
    p.poly([on(a, 36), on(a + 0.12, 26), on(a + 0.2, 12), on(a + 2.8, 14), on(a + math.pi, 26), on(a - 2.8, 14), on(a - 0.2, 12), on(a - 0.12, 26)], C, flat=True)
    p.oval(*on(a, 17), 4.6, 4.6, BLACK)
    p.limb(on(a, 24), on(a, 33), 0.9, 0.7, L, edge=False)
    for i in range(12):
        t = i * T / 12
        p.limb(on(t, 11), on(t, 14), 1.0, 1.0, L if i % 3 == 0 else B, edge=False)
    p.oval(0, 0, 7, 7, B)


def sig_spring(p, f):  # wound flat and trying not to be
    prev = None
    for i in range(46):
        a = i * 0.36 + f * 0.2
        d = 5 + i * (0.56 + swell(f) * 0.1)
        at = on(a, d)
        if prev:
            p.limb(prev, at, 1.7, 1.7, C if i % 9 else L)
        prev = at
    p.oval(0, 0, 5, 5, B)


def sig_sundial(p, f):  # a plate of hours and a fin that throws the wrong shadow
    p.oval(-3, 0, 25, 25, C)
    p.oval(-3, 0, 21, 21, B)
    for i in range(12):
        a = i * T / 12
        p.limb(on(a, 16, -3), on(a, 20, -3), 1.2 if i % 3 else 2.0, 1.2 if i % 3 else 2.0, C, edge=False)
    a = 2.4 + f * 0.12
    p.poly([(-3, 0), on(a - 0.24, 19, -3), on(a + 0.24, 19, -3)], BLACK, edge=False)
    p.poly([(-13, -1.6), (13, 0), (-13, 1.6)], L)


def sig_anchorfork(p, f):  # the piece that lets one tooth by at a time
    k = beat(f) * 5 + {4: 5, 5: 8, 6: -6}.get(f, 0)
    for s in S2:
        line(p, [(-10, 0), (4 + s * k * 0.3, s * 17), (20 + s * k * 0.6, s * 25), (30 + s * k * 0.6, s * 15)], 3.6, C)
        p.poly([(30 + s * k * 0.6, s * 18), (35 + s * k * 0.4, s * 9), (27 + s * k * 0.6, s * 12)], L)
    p.oval(-10, 0, 8, 8, B)
    p.oval(-10, 0, 3.6, 3.6, L)


def sig_carillon(p, f):  # four figures round one bell
    p.oval(0, 0, 15, 15, C)
    p.oval(0, 0, 11, 11, B)
    p.oval(0, 0, 4 + swell(f) * 3, 4 + swell(f) * 3, L)
    for i in range(4):
        a = i * T / 4 + T / 8
        turn = f % 4 == i or f == 6
        at = on(a, 26)
        p.oval(*at, 7.4, 7.4, A)
        p.oval(*on(a, 27), 3.8, 3.8, C)
        h = on(a + 0.35, 15 if turn else 22)
        p.limb(on(a + 0.3, 25), h, 1.6, 1.4, B)
        p.oval(*h, 3.2, 3.2, L if turn else C)


# ---- the archive
def sig_bookload(p, f):  # as many as it can carry, and three more
    rows = ((-26, 0.1), (-15, -0.08), (-4, 0.06), (7, -0.04))
    for i, (x, a) in enumerate(rows):
        slab(p, (x, beat(f + i) * 0.8), a, 4.8, 24 - i * 2.4, (A, B, L, A)[i])
        for s in S2:
            p.limb((x, s * (12 - i)), (x + 0.4, s * (17 - i)), 0.8, 0.8, C, edge=False)
        p.limb((x - 3.6, -19 + i * 2), (x - 3.6, 19 - i * 2), 0.8, 0.8, C, edge=False)
    p.limb((-30, -7), (12, -7), 1.2, 1.2, C)
    p.limb((-30, 7), (12, 7), 1.2, 1.2, C)


def sig_openbook(p, f):  # open at the page about you
    w = swell(f) * 2 + beat(f)
    p.poly([(-13, 0), (-15, 30), (17, 30), (15, 0), (17, -30), (-15, -30)], B, flat=True)
    for s in S2:
        p.poly([(-11, s * 1), (-13, s * (27 + w)), (14, s * (27 + w)), (12, s * 1)], C, flat=True)
        for i in range(5):
            p.limb((-8 + i * 4.6, s * 5), (-9 + i * 4.8, s * (23 - (i * 7) % 9)), 0.7, 0.7, L if i == f % 5 else B, edge=False)
    p.limb((-12, 0), (14, 0), 1.0, 1.0, A)


def sig_globe(p, f):  # a world on its shoulders, not this one
    a = f * T / 8
    p.oval(-3, 0, 24, 24, C)
    p.oval(-3, 0, 21, 21, A)
    for i in range(4):
        t = a + i * 1.7
        at = on(t, 11, -3)
        p.poly([on(j * T / 7 + i, 5.6 + (j * 5 % 3) * 1.3, *at) for j in range(7)], L if i % 2 else B)
    p.limb(on(1.9, 25, -3), on(-1.2, 25, -3), 1.2, 1.2, C)
    p.oval(*on(1.9, 26, -3), 3, 3, C)
    p.oval(*on(-1.2, 26, -3), 3, 3, C)


def sig_bars(p, f):  # struck out
    for i, (y, x0, x1) in enumerate(((-22, -20, 14), (-13, -28, 24), (-4, -24, 33), (5, -30, 28), (14, -18, 32), (23, -24, 12))):
        k = beat(f + i) * 3 + swell(f) * (3 if i % 2 else -3)
        bar(p, x0 + k, y - 3.2, x1 + k, y + 3.2, BLACK)
        if i in (1, 4):
            p.limb((x0 + k + 3, y), (x0 + k + 11, y), 0.9, 0.9, L, edge=False)


def sig_drawers(p, f):  # one of them is always open
    for ix, x in enumerate((-24, -12, 0)):
        for iy, y in enumerate((-18, -6, 6, 18)):
            out = (6 + swell(f) * 4) if (ix * 4 + iy) % 4 == f % 4 else 0
            q = y + (out if y > 0 else -out)
            bar(p, x - 5.4, q - 5.4, x + 5.4, q + 5.4, B if out else A)
            p.limb((x - 2.4, q), (x + 2.4, q), 1.1, 1.1, L if out else C, edge=False)
            if out:
                p.limb((x - 4, y), (x + 4, y), 1.4, 1.4, C)


def sig_nibs(p, f):  # pens where the fingers should be
    for s in S2:
        h = (8 - swell(f) * 4 + (6 if f == 6 else 0), s * 17)
        p.limb((-2, s * 8), h, 3.6, 3.0, A)
        for t in (-0.55, -0.15, 0.25, 0.65):
            d = 19 - abs(t) * 6 + beat(f) * (1 if t > 0 else -1)
            a = t - s * 0.15
            p.limb(h, on(a, d * 0.55, *h), 1.7, 1.7, B)
            p.poly([on(a, d + 4, *h), on(a + 0.2, d * 0.6, *h), on(a - 0.2, d * 0.6, *h)], C)
            p.oval(*on(a, d + 2, *h), 0.9, 0.9, L, edge=False)


# ---- the glass
def sig_panecarrier(p, f):  # a rack of sheets on its back, sharp side out
    for i in range(5):
        y = (i - 2) * 10.4
        p.poly([(-30 + abs(i - 2) * 3, y - 3), (6 - abs(i - 2) * 4, y - 4.4), (9 - abs(i - 2) * 4, y + 1.6), (-28 + abs(i - 2) * 3, y + 3.6)], (L, A, C, A, L)[i], flat=True)
        p.limb((-22, y - 1), (-6, y - 2), 0.7, 0.7, WHITE, edge=False)
    p.limb((-20, -26), (-20, 26), 1.7, 1.7, B)
    p.limb((-2, -20), (-2, 20), 1.7, 1.7, B)


def sig_nimbus(p, f):  # a window for a halo
    k = swell(f)
    p.oval(-4, 0, 30, 30, BLACK)
    for i in range(12):
        a = i * T / 12
        p.poly([on(a - 0.2, 28 + k, -4), on(a + 0.2, 28 + k, -4), on(a + 0.18, 15, -4), on(a - 0.18, 15, -4)], (L, A, C)[(i + f // 2) % 3], flat=True, edge=False)
    p.oval(-4, 0, 14, 14, BLACK)
    p.oval(-4, 0, 12, 12, B)


def sig_reflection(p, f):  # the same bird, the wrong way up
    w = beat(f) * 2
    for s, m, n in ((1, A, B), (-1, L, C)):
        p.poly([(-4, s * 6), (6, s * 22 + w), (-6, s * 35), (-14, s * 24 + w), (-28, s * 26), (-16, s * 9)], m)
        p.poly([(-6, s * 8), (-2, s * 20 + w), (-13, s * 18)], n)
        line(p, [(4, s * 4), (16, s * (10 + swell(f) * 3)), (22, s * 5), (34, s * 3)], 1.7, m)
    p.limb((-30, 0), (34, 0), 0.6, 0.6, WHITE, edge=False)


def sig_biglens(p, f):  # held out in front, and the sun behind it
    x = 15 + swell(f) * 2
    for s in S2:
        p.limb((-4, s * 10), (x - 4, s * 17), 3.2, 2.4, B)
    p.oval(x, 0, 18, 18, B)
    p.oval(x, 0, 14.6, 14.6, C)
    p.oval(x, 0, 11.6, 11.6, A, edge=False)
    p.oval(x + 1, 0, 3 + swell(f) * 4, 3 + swell(f) * 4, L, edge=False)
    p.oval(x - 5, -6, 4, 2.4, WHITE, edge=False)


def sig_blowpipe(p, f):  # a long pipe with something half made on the end of it
    k = swell(f)
    p.limb((-26, 9), (18, 7), 2.0, 2.0, B)
    r = 7 + k * 5 + beat(f) * 0.6
    p.oval(26 - k * 2, 6, r, r, L)
    p.oval(26 - k * 2, 6, r * 0.62, r * 0.62, A, edge=False)
    p.oval(23 - k * 2, 3, 2.2, 1.5, WHITE, edge=False)
    for i, (x, y) in enumerate(((-12, -16), (-22, -10), (-2, -20))):
        p.oval(x, y, 5.4, 5.4, (C, L, A)[i])
        p.oval(x, y, 3, 3, B)


def sig_broom(p, f):  # and what it has swept up
    k = beat(f) * 6 + (8 if f == 6 else -swell(f) * 8)
    p.limb((-24, 18), (16, 12 + k * 0.5), 1.7, 1.7, B)
    for i in range(7):
        p.limb((16, 12 + k * 0.5), (33 - abs(i - 3), 12 + k + (i - 3) * 4), 1.6, 0.8, C)
    for i in range(8):
        a = 2.2 + i * 0.27
        spikes(p, [(*on(a, 22 + (i % 2) * 5), a + 0.6, 7)], (L, A, C)[i % 3], 3)


# ---- the nadir
def sig_lamppole(p, f):  # the one lamp it kept
    k = beat(f) * 2
    p.limb((-30, 13), (20, 12), 1.9, 1.9, B)
    line(p, [(20, 12), (28, 9), (28, 2 + k)], 1.5, B)
    p.poly([(23, -2 + k), (33, -2 + k), (35, -9 + k), (21, -9 + k)], C, flat=True)
    p.oval(28, -6 + k, 3.6 + swell(f) * 3, 3.6 + swell(f) * 3, L)
    for i, a in enumerate((2.3, 2.8, 3.3, 3.8)):
        at = on(a, 22)
        p.oval(*at, 4.4, 4.4, C)
        p.oval(*at, 2.6, 2.6, BLACK)


def sig_chisel(p, f):  # a mallet, a chisel and the stone it is working on
    k = {4: -6, 5: -10, 6: 5}.get(f, 0)
    p.poly([(-30, -14), (-12, -19), (-8, 0), (-12, 19), (-30, 14)], C, flat=True)
    for i in range(4):
        p.limb((-26 + i * 4.4, -9 + (i % 2) * 3), (-25 + i * 4.4, 9 - (i * 5) % 7), 0.8, 0.8, L if i == 3 else B, edge=False)
    p.limb((2, 14), (22, 10), 2.0, 2.0, B)
    p.poly([(22, 7), (34, 10), (22, 13)], C)
    p.limb((2, -14), (14 + k, -8), 2.4, 2.0, B)
    bar(p, 11 + k, -15, 21 + k, -2, A)
    p.oval(16 + k, -8.5, 2, 2, L)


def sig_sunrise(p, f):  # half a sun, carried like a lid
    k = swell(f)
    for i in range(9):
        a = T / 4 + i * T / 16
        d = 33 + k * 2 if i % 2 == (f // 2) % 2 else 27
        p.poly([on(a, d, -2), on(a + 0.14, 17, -2), on(a - 0.14, 17, -2)], L)
    p.poly([on(T / 4 + i * T / 24, 19, -2) for i in range(13)], C)
    p.poly([on(T / 4 + i * T / 24, 14, -2) for i in range(13)], L, edge=False)
    p.poly([on(T / 4 + i * T / 24, 7, -2) for i in range(13)], WHITE, edge=False)


def sig_crescent(p, f):  # what is left of it
    k = swell(f) * 2
    n = 15
    out = [on(0.9 + i * (T - 1.8) / (n - 1), 32 + k) for i in range(n)]
    inn = [on(1.1 + i * (T - 2.2) / (n - 1), 23, 4.5) for i in range(n)][::-1]
    p.poly(out + inn, C, flat=True)
    for i in range(5):
        p.oval(*on(1.7 + i * 0.72, 29 + k), 1.7, 1.7, L if i % 5 != f % 5 else WHITE)
    p.oval(0, 0, 9, 9, B)


def sig_bier(p, f):  # four bearers, one box
    s0 = step_of(f)
    for i, (x, y) in enumerate(((19, 20), (19, -20), (-21, 20), (-21, -20))):
        p.oval(x + s0 * (2 if i % 3 else -2), y, 8.4, 7.4, B)
        p.oval(x + 2 + s0 * (2 if i % 3 else -2), y, 4.6, 4.6, A)
        p.oval(x + 4 + s0 * (2 if i % 3 else -2), y, 1.4, 1.4, L, edge=False)
    for y in (-13, 13):
        p.limb((-32, y), (32, y), 1.8, 1.8, C)
    p.poly([(26, -7), (20, -13), (-26, -9), (-26, 9), (20, 13), (26, 7)], C, flat=True)
    p.poly([(22, -5), (17, -9), (-22, -6), (-22, 6), (17, 9), (22, 5)], A, flat=True)
    p.limb((-14, 0), (16, 0), 1.0 + swell(f), 1.0 + swell(f), L, edge=False)
    p.limb((7, -6), (7, 6), 1.0 + swell(f), 1.0 + swell(f), L, edge=False)


def sig_umbrella(p, f):  # it keeps the dark off, or in
    k = swell(f) * 3
    n = 10
    for i in range(n):
        a, b = i * T / n, (i + 1) * T / n
        p.poly([(0, 0), on(a, 30 + k), on((a + b) / 2, 26 + k), on(b, 30 + k)], A if i % 2 else B, flat=True)
        p.limb((0, 0), on(a, 32 + k), 0.8, 0.8, C, edge=False)
        p.oval(*on(a, 31 + k), 1.7, 1.7, L)
    p.oval(0, 0, 4, 4, C)


def sig_eyes(p, f):  # it kept looking
    for i, (a, at) in enumerate(ring(8, 25 + beat(f), 0.0)):
        shut = (i * 3 + f) % 8 == 0 and f < 4
        p.limb(on(a, 9), on(a, 19), 2.4, 2.0, B)
        p.oval(*at, 6.6, 6.6, C)
        if not shut:
            p.oval(*on(a, 1.6, *at), 3.8 + swell(f), 3.8 + swell(f), L, edge=False)
            p.oval(*on(a, 2.4, *at), 1.5, 1.5, BLACK, edge=False)
        else:
            p.limb(on(a + T / 4, 4, *at), on(a - T / 4, 4, *at), 1.0, 1.0, B, edge=False)


SIGNS = [n for n in list(globals()) if n.startswith("sig_")]
