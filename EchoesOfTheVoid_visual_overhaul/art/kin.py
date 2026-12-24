"""The creatures the showcase had no picture of: a way of being built for each kind, and for each planet what it is built from and wears for a head.
python kin.py out.png zoom planet..."""
import math
import sys
from multiprocessing import Pool

import foes as F
from ink import Fig, Lit, Mat, Pose, chain, claws, hand, leg, on, show

T = math.tau
KINDS = {}
HOLE = Mat("plain", "1c1824")


def kind(family, size):
    def keep(fn):
        KINDS[family] = (size, fn)
        return fn
    return keep


class Kit:
    """skin: limbs and soft bodies; hard: armour and tools; soft: cloth and packs; lit: its one light; head(p, x, y, r)."""
    def __init__(self, skin, hard, soft, trim, lit, head):
        self.skin, self.hard, self.soft, self.trim, self.lit, self.head = skin, hard, soft, trim, Lit(lit), head


# ---- heads, each the thing its planet is known by
def h_ruins(p, x, y, r):  # a votive candle on a mossy stone
    p.plate([on(i * T / 7 + 0.2, r * (1 if i % 2 else 0.86), x, y) for i in range(7)], F.MOSSY, 12, 1.6)
    p.oval(x - r * 0.15, y, r * 0.46, r * 0.42, Mat("wax", "cfc2a0"), None, high=1.1)
    p.pit([(x + r * 0.62, y - r * 0.5), (x + r * 0.95, y - r * 0.1), (x + r * 0.62, y)])
    p.pit([(x + r * 0.62, y + r * 0.2), (x + r * 0.9, y + r * 0.3), (x + r * 0.55, y + r * 0.6)])


def h_rime(p, x, y, r):  # a block of pond ice with a cap of snow
    p.plate([(x + r, y - r * 0.6), (x + r * 0.7, y + r * 0.7), (x - r * 0.8, y + r * 0.8), (x - r, y - r * 0.6), (x, y - r)], F.ICE, 12, 1.6)
    p.plate([(x + r * 0.3, y - r * 0.8), (x + r * 0.1, y + r * 0.7), (x - r * 0.9, y + r * 0.7), (x - r, y - r * 0.6)], F.SNO, None, smooth=True, puff=0.9)


def h_dunes(p, x, y, r):  # a jar, mouth forward
    p.oval(x - r * 0.1, y, r, r * 0.92, F.CLA, 12, high=0.9)
    p.tube([(x + r * 0.5, y), (x + r * 1.15, y)], [r * 0.5, r * 0.6], F.CLA, 13, smooth=False)
    p.oval(x + r * 1.2, y, r * 0.3, r * 0.42, HOLE, None, high=0.1)


def h_city(p, x, y, r):  # one lamp of a traffic light, under its hood
    p.plate([(x + r, y - r * 0.8), (x + r, y + r * 0.8), (x - r * 0.9, y + r * 0.7), (x - r * 0.9, y - r * 0.7)], F.PLA, 12, 1.4)
    p.plate([(x + r * 1.2, y - r * 0.9), (x + r * 0.4, y - r * 1.05), (x + r * 0.4, y - r * 0.55), (x + r * 1.1, y - r * 0.5)], F.TAR, 14, 1)


def h_bloom(p, x, y, r):  # a cap with a bite out of it
    p.oval(x, y, r * 1.05, r, F.CAP, 12, high=0.9)
    for a, d in ((0.6, 0.55), (2.4, 0.5), (4.0, 0.6), (5.2, 0.4)):
        p.oval(*on(a, r * d, x, y), r * 0.2, r * 0.17, Mat("wax", "f0dcb8"), None, high=0.4)
    p.pit([(x + r * 0.7, y - r * 0.2), (x + r * 1.1, y + r * 0.1), (x + r * 0.6, y + r * 0.35)])


def h_ember(p, x, y, r):  # a welder's mask
    p.plate([(x + r, y - r * 0.5), (x + r, y + r * 0.5), (x + r * 0.2, y + r), (x - r * 0.8, y + r * 0.6), (x - r * 0.8, y - r * 0.6), (x + r * 0.2, y - r)], F.PNT, 12, 1.6)
    p.pit([(x + r * 0.55, y - r * 0.6), (x + r * 0.85, y - r * 0.6), (x + r * 0.85, y + r * 0.6), (x + r * 0.55, y + r * 0.6)])


def h_tide(p, x, y, r):  # a tin with the lid bent up
    p.oval(x, y, r, r * 0.96, F.TIN, 12, high=0.5)
    p.oval(x, y, r * 0.7, r * 0.66, HOLE, None, high=0.1)
    p.plate([on(i * T / 8, r * 0.8, x - r * 0.9, y - r * 0.5) for i in range(8)], F.TIN, 15, 1)


def h_rift(p, x, y, r):  # half of a helmet
    p.plate([on(-0.2 + i * math.pi / 7, r * 1.1, x, y - r * 0.2) for i in range(8)], F.HUL, 12, 1.6)
    p.plate([(x + r * 0.9, y - r * 0.6), (x + r * 0.1, y - r * 1.0), (x - r * 0.4, y - r * 0.5)], F.VOI, 9, 1)


def h_steppe(p, x, y, r):  # a straw hat
    p.oval(x - r * 0.1, y, r * 1.2, r * 1.15, F.GRA, 12, high=0.35)
    p.oval(x - r * 0.15, y, r * 0.55, r * 0.52, F.GRA, None, high=1)
    p.tube([on(i * T / 8, r * 0.58, x - r * 0.15, y) for i in range(9)], 0.9, F.REE, None)


def h_hive(p, x, y, r):  # one cell of comb, sealed
    p.plate([on(i * T / 6, r * 1.05, x, y) for i in range(6)], F.GOL, 12, 1.8)
    p.plate([on(i * T / 6, r * 0.6, x, y) for i in range(6)], F.WAX, None, 1)
    for s in (-1, 1):
        p.tube([(x + r * 0.8, y + s * r * 0.4), (x + r * 1.7, y + s * r * 0.9)], [0.9, 0.6], F.DRK, 11)


def h_thunder(p, x, y, r):  # an insulator seen from its end
    p.oval(x, y, r, r, F.CER, 12, high=0.4)
    p.oval(x, y, r * 0.68, r * 0.68, F.COP, None, high=0.5)
    p.oval(x, y, r * 0.42, r * 0.42, F.CER, None, high=0.9)


def h_marrow(p, x, y, r):  # a back tooth
    p.plate([(x + r, y - r * 0.8), (x + r * 0.7, y), (x + r, y + r * 0.8), (x - r * 0.7, y + r * 0.9), (x - r, y), (x - r * 0.7, y - r * 0.9)], F.BOA, 12, 1.8, smooth=True, puff=0.6)
    p.crack([(x + r * 0.6, y), (x, y - r * 0.2), (x - r * 0.5, y + r * 0.2)], None, 1)


def h_orrery(p, x, y, r):  # a small dial, still going
    p.oval(x, y, r, r, F.BRA, 12, high=0.4)
    p.oval(x, y, r * 0.74, r * 0.74, F.ENA, None, high=0.2)
    p.line([(x, y), (x + r * 0.55, y)], "2c2838")
    p.line([(x, y), (x + r * 0.1, y - r * 0.5)], "2c2838")


def h_archive(p, x, y, r):  # an open book, face down
    p.plate([(x + r, y - r * 1.05), (x + r, y - 0.4), (x - r * 0.9, y - 0.4), (x - r * 0.9, y - r)], F.LEA, 12, 1.2)
    p.plate([(x + r, y + 0.4), (x + r * 0.9, y + r * 1.1), (x - r * 0.9, y + r), (x - r * 0.9, y + 0.4)], F.LEA, 12, 1.2)
    p.tube([(x + r * 1.1, y - r * 0.9), (x + r * 1.1, y + r * 0.9)], 0.9, F.PAG, 11, smooth=False)


def h_glass(p, x, y, r):  # panes in lead
    p.oval(x, y, r * 1.05, r, F.LEAD, 12, high=0.3)
    for i in range(4):
        a = i * T / 4 + 0.3
        p.plate([on(a + 0.1, r * 0.2, x, y), on(a + 0.15, r * 0.9, x, y), on(a + 1.35, r * 0.9, x, y)], F.PANE[i], None, 0.8)


def h_nadir(p, x, y, r):  # a lampshade with nothing in it
    p.oval(x, y, r * 1.1, r * 1.05, F.FOL, 12, high=0.6)
    p.oval(x + r * 0.1, y, r * 0.5, r * 0.46, HOLE, None, high=0.1)
    p.oval(x + r * 0.1, y, r * 0.16, r * 0.16, F.ASH, None, high=0.6)


KITS = {
    "ruins": Kit(F.WETST, F.MOSSY, F.CLO, F.BRZ, "e07cf0", h_ruins), "rime": Kit(F.SKN, F.ICE, F.WOL, F.SNO, "a8f0ff", h_rime),
    "dunes": Kit(F.SND, F.CLA, F.WRP, F.BON, "7cf0e0", h_dunes), "city": Kit(Mat("chitin", "605c84"), Mat("iron", "98a4c0", "8a5a44", 0.24, 4), Mat("cloth", "6870a4"), F.CHR, "ff78cc", h_city),
    "bloom": Kit(F.VIN, F.BRK, F.LEF, F.CAP, "e8ff90", h_bloom), "ember": Kit(F.SLG, F.IRO, F.PNT, F.IRO, "ff8a30", h_ember),
    "tide": Kit(F.WETS, F.TIN, F.TARR, F.SHE, "a8fff0", h_tide), "rift": Kit(Mat("iron", "8480a8", "5c5478", 0.3, 5), F.HUL, Mat("cloth", "6c64a0", "4c4474", 0.3, 5), F.HUL, "c8a4ff", h_rift),
    "steppe": Kit(F.WOO, F.WOO, F.LIN, F.REE, "ffd070", h_steppe), "hive": Kit(F.DRK, F.GOL, F.FUZ, F.WAX, "ffe890", h_hive),
    "thunder": Kit(F.STE, F.COP, F.CLD, F.CER, "fff48c", h_thunder), "marrow": Kit(F.GRI, F.BOA, F.SIN, F.OLD, "8cf0d8", h_marrow), "orrery": Kit(F.STL, F.BRA, F.OAK, F.ENA, "9cf0c8", h_orrery),
    "archive": Kit(F.INK, F.LEA, F.CLT, F.PAG, "ffc070", h_archive), "glass": Kit(F.LEAD, F.PANE[1], F.SAN, F.WHI, "ffb0e0", h_glass),
    "nadir": Kit(Mat("cloth", "64648c", "4c4c70", 0.3, 5), Mat("stone", "8888a0", "5c5c7c", 0.3, 5), Mat("cloth", "706ca4"), F.ASH, "ffe8b0", h_nadir)}


# ---- ways of being built
@kind("crawler", 48)
def _(p, a, k):
    for i, x in enumerate((6, 0, -6)):
        for s in (-1, 1):
            leg(p, (x, s * 3), s * (1.1 + i * 0.35) + a.sway(i * 0.3 + (s > 0) * 0.5, 0.25), 5, 5, -s * 0.8, 1.3, k.skin, z=0)
    p.oval(-3, 0, 8, 6, k.soft, 3)
    k.head(p, 6, 0, 4)


@kind("shardling", 40)
def _(p, a, k):
    """What a shell lets go of when it breaks."""
    for i, x in enumerate((3, -4)):
        for s in (-1, 1):
            leg(p, (x, s * 2), s * (0.9 + i * 0.8) + a.sway(i * 0.5 + (s > 0) * 0.5, 0.3), 4, 4, -s * 0.8, 1.2, k.skin, z=0)
    p.plate([(8 + a.s * 4, 0), (1, -5), (-8, -2), (-5, 4), (2, 5)], k.hard, 4, 1.4)
    p.lamp(1, 0, 1, k.lit)


@kind("enforcer", 54)
def _(p, a, k):
    """Walks upright, one arm far too big for it."""
    F.feet(p, a, (0,), 5, 6, 2.4, k.skin, 5)
    p.plate([(5, -7), (-6, -8), (-9, 0), (-6, 7), (5, 7)], k.soft, 3, smooth=True, puff=0.8)
    e = on(0.75 + a.w * 0.9 - a.s * 0.75, 13 + a.s * 4, 0, 6)
    p.tube([(0, 7), e], [3, 4.4], k.skin, 7, smooth=False)
    p.move(*e, 0.15 + a.w * 0.6 - a.s * 0.4)
    p.plate([(-3, -4), (6, -5), (9, 0), (6, 5), (-3, 4)], k.hard, 9, 1.6)
    p.move()
    p.tube([(1, -7), (8, -9 + a.sway(0, 2))], [2.2, 1.6], k.skin, 5)
    k.head(p, 4, -1, 4.8)


@kind("caster", 66)
def _(p, a, k):
    p.plate([(5, -7), (-7, -9), (-19, -6 + a.sway(0, 2)), (-15, -1), (-23, 3 + a.sway(0.3, 2)), (-8, 9), (5, 7)], k.soft, 2, smooth=True, puff=0.7)
    for s in (-1, 1):
        e = (12 - a.w * 5 + a.s * 7, s * (11 - a.w * 2 - a.s * 5))
        p.tube([(1, s * 6), (7, s * 12), e], [2.6, 2.2, 1.6], k.skin, 6)
        claws(p, e, -s * 0.5, 3, 5, 1.2, k.trim, 0.5)
    p.oval(16 + a.s * 6, 0, 3 + a.w * 1.6, 3 + a.w * 1.6, k.trim, 7, high=0.9)
    p.lamp(16 + a.s * 6, 0, 1.4 + a.w * 1.2, k.lit)
    k.head(p, 3, 0, 5.4)


@kind("wisp", 60)
def _(p, a, k):
    """Hangs in the air: a hood, and what trails from it."""
    for i, y in enumerate((-5, 0, 5)):
        p.tube([(-2, y), (-12, y * 1.3 + a.sway(i * 0.3, 3)), (-21 + abs(y), y * 1.1 + a.sway(i * 0.3 + 0.2, 5))], [3, 2, 0.7], k.soft, 1)
    p.oval(1, 0, 9 + a.w, 8 + a.w, k.soft, 4, high=0.9)
    p.oval(6, 0, 5, 5.4, HOLE, None, high=0.1)
    p.lamp(6 + a.s * 4, 0, 1.8 + a.w * 1.4, k.lit)
    k.head(p, -3, 0, 4.4)


@kind("gunner", 66)
def _(p, a, k):
    F.feet(p, a, (-3,), 5, 6, 2.6, k.skin, 5)
    p.plate([(4, -7), (-8, -8), (-10, 7), (4, 7)], k.soft, 3, 1.4, smooth=True, puff=0.6)
    x = 2 - a.s * 5
    p.tube([(-6 + x, 5), (6 + x, 5)], [3.4, 2.8], k.hard, 9, smooth=False)
    p.tube([(6 + x, 5), (24 + x, 4)], 1.7, k.trim, 9, smooth=False)
    p.tube([(22 + x, 4), (25 + x, 4)], 2.5, k.hard, 10, smooth=False)
    if a.s:
        p.lamp(27 + x, 4, 2.4, k.lit)
    p.tube([(1, -6), (9, -5), (13 + x, 3)], [2.4, 2.2, 1.6], k.skin, 11)
    p.tube([(-2, 7), (4, 9), (3 + x, 6)], [2.4, 2, 1.6], k.skin, 8)
    k.head(p, 2, -2, 4.8)


@kind("spitter", 66)
def _(p, a, k):
    b = 1 + a.w * 0.22 - a.s * 0.16 + a.sway(0, 0.03)
    F.feet(p, a, (4, -8), 9, 6, 2, k.skin, 3)
    p.oval(-6, 0, 13 * b, 11.6 * b, k.soft, 3, high=0.9)
    for y in (-6, 0, 6):
        p.tube([(-16 * b, y * 0.7), (-6, y * 1.2 * b), (4, y * 0.7)], [0.7, 1.2, 0.7], k.trim, None)
    p.tube([(4, 0), (13 + a.s * 5, 0)], [5.4, 4.2 + a.s], k.skin, 8, smooth=False)
    p.oval(14 + a.s * 5, 0, 2.6 + a.s, 3.6 + a.s * 1.4, HOLE, None, high=0.1)
    k.head(p, 4, -6, 3.8)


@kind("blinker", 60)
def _(p, a, k):
    """Thin and torn, with a blade for each hand."""
    p.plate([(6, -4), (-4, -7), (-17, -10 + a.sway(0, 2)), (-11, -3), (-22, 1 + a.sway(0.4, 3)), (-10, 4), (-14, 9), (4, 5)], k.soft, 3, smooth=False, puff=0.5)
    for s in (-1, 1):
        q = a.w * 1.1 - a.s * 0.5
        e = on(s * (0.8 + q), 10 + a.s * 3, 1, s * 4)
        p.tube([(1, s * 4), e], [2, 1.5], k.skin, 6, smooth=False)
        t = s * (0.15 + q * 0.7)
        p.plate([on(t - 1.57, 1.4, *e), on(t, 14, *e), on(t + 1.57, 1.4, *e)], k.hard, 8, 0.8)
    k.head(p, 4, 0, 4.2)
    p.lamp(8, 0, 0.9, k.lit)


@kind("stalker", 70)
def _(p, a, k):
    """Low and long, forelegs like hooks."""
    for x, s, i in ((-12, -1, 0.5), (-12, 1, 0)):
        leg(p, (x, s * 4), s * 1.5, 8, 9 + a.sway(i, 3), s * 0.9, 2.4, k.skin, z=0)
    p.plate([(14, -4), (4, -7), (-8, -5), (-16, -4), (-18, 2), (-10, 5), (4, 6), (14, 4)], k.skin, 3, smooth=True, puff=0.8)
    p.tube([(-16, 0), (-25, -4 + a.sway(0, 3)), (-31, 0)], [2.4, 1.6, 0.6], k.skin, 2)
    for i in range(4):
        p.plate([(8 - i * 6, -4), (3 - i * 6, -6), (2 - i * 6, 6), (8 - i * 6, 4)], k.soft if i % 2 else k.hard, 8, 1)
    for s, i in ((-1, 0), (1, 0.5)):
        e = leg(p, (10, s * 5), s * (0.9 + a.w * 0.5 - a.s * 0.5), 9, 10 + a.sway(i, 3) + a.s * 4, -s * 0.9, 2.8, k.skin, z=6)
        claws(p, e, -s * 0.2, 3, 6, 1.4, k.trim, 0.4)
    k.head(p, 16 + a.s * 3 - a.w * 3, 0, 4.8)


@kind("diver", 72)
def _(p, a, k):
    """Two wings and a point."""
    f = a.sway(0, 3) + a.w * 7 - a.s * 9
    for s in (-1, 1):
        p.plate([(8, s * 3), (4 - f * 0.3, s * 15), (-6 - a.s * 6, s * (24 + f * 0.5)), (-8, s * 14), (-14, s * 10), (-10, s * 3)], k.soft, 3, 1.2, puff=0.4)
        p.tube([(7, s * 3), (4 - f * 0.3, s * 15), (-6 - a.s * 6, s * (24 + f * 0.5))], [2, 1.6, 0.7], k.skin, 6)
    p.tube([(10, 0), (-6, 0), (-19, a.sway(0.2, 3)), (-28, a.sway(0.4, 5))], [4.6, 4, 2, 0.6], k.skin, 7)
    p.plate([(10, -3), (28 + a.s * 3, 0), (10, 3)], k.hard, 9, 1.2)
    k.head(p, 8, 0, 4.6)


@kind("leaper", 72)
def _(p, a, k):
    """Mostly hind legs, folded."""
    o = a.s * 9 - a.w * 2
    for s in (-1, 1):
        kn = (-3 - o, s * (16 - a.s * 4))
        p.tube([(-9, s * 5), kn], [4.6, 3.4], k.skin, 5, smooth=False)
        p.tube([kn, (-15 - o, s * (12 + a.sway(s * 0.25, 1)))], [3, 2], k.skin, 4, smooth=False)
        p.tube([(-15 - o, s * 12), (-7 - o, s * 20)], [2, 1.2], k.trim, 3, smooth=False)
        leg(p, (8, s * 4), s * (1.0 - a.s * 0.6), 6, 6 + a.s * 3, -s * 0.8, 2, k.skin, z=2)
    p.plate([(13, -4), (3, -8), (-13, -6), (-15, 5), (3, 8), (13, 4)], k.soft, 7, smooth=True, puff=0.9)
    for x in (-10, -4, 2):
        p.plate([(x, -2), (x - 5, 0), (x, 2)], k.hard, 13, 0.8)
    k.head(p, 13, 0, 5)


@kind("hound", 82)
def _(p, a, k):
    st = a.s * 5 - a.w * 5
    for x, s, i in ((12, -1, 0), (12, 1, 0.5), (-13, -1, 0.5), (-13, 1, 0)):
        leg(p, (x + st * 0.4, s * 4), s * (0.7 if x > 0 else 1.6), 8, 9 + a.sway(i, 4), -s * 0.9, 2.1, k.skin, z=0)
    p.plate([(16 + st, -4), (6, -6), (-6, -4), (-17, -6), (-19, 4), (-6, 4), (6, 6), (16 + st, 4)], k.skin, 4, smooth=True, puff=0.8)
    for i, x in enumerate((10, 3, -4, -11)):
        p.plate([(x, -3.4), (x - 7, -1), (x - 9 - a.sway(i * 0.3, 1.5), 0), (x - 7, 1), (x, 3.4)], k.hard, 9, 1)
    p.lamp(-3, 0, 1.8 + a.w * 1.6, k.lit)
    p.tube([(-18, 0), (-27, 3 + a.sway(0, 5)), (-34, 0)], [2, 1.6, 0.6], k.trim, 3)
    k.head(p, 20 + st, 0, 5)


@kind("cinder", 58)
def _(p, a, k):
    """Runs under something that ought not to be carried."""
    F.feet(p, a, (4, -5), 6, 6, 2, k.skin, 5)
    b = 1 + a.w * 0.18
    p.tube([(-9 * b, 0), (6 * b, 0)], 8.4 * b, k.soft, 4, smooth=False)
    for x in (-8, -1, 6):
        p.tube([(x * b, -8 * b), (x * b, 8 * b)], 1.1, k.hard, None, smooth=False)
    p.tube([(-10, 2), (-16, 5), (-19, 1 + a.sway(0, 2))], [1.2, 1, 0.8], k.trim, 12)
    p.lamp(-19 + a.w * 5, 1, 1.7 + a.w * 1.4 + a.s * 2, k.lit)
    k.head(p, 11, 0, 4)


@kind("splitter", 88)
def _(p, a, k):
    """Two animals sharing a shell, for now."""
    g = a.w * 2.5 + a.s * 1
    for i, x in enumerate((12, 3, -6, -15)):
        for s in (-1, 1):
            leg(p, (x, s * 9), s * (1.0 + i * 0.3) + a.sway(i * 0.25 + (s > 0) * 0.5, 0.2), 9, 9, -s * 0.8, 2.2, k.skin, z=0)
    for s in (-1, 1):
        p.plate([(15, s * (1 + g)), (13, s * (11 + g)), (0, s * (17 + g)), (-15, s * (13 + g)), (-20, s * (4 + g)), (-12, s * (1 + g)), (0, s * (2.4 + g))], k.soft if s < 0 else k.hard, 5, 2.4, smooth=True, puff=0.8)
        for x in (6, -4):
            p.oval(x, s * (9 + g), 2.6, 2.4, k.trim, None, high=0.7)
        e = (25 + a.s * 6, s * (7 - a.s * 3 + a.w * 5))
        p.tube([(12, s * 8), (20, s * (13 + a.w * 3)), e], [3, 2.8, 1], k.skin, 3)
    p.lamp(-1, 0, 1.6 + g * 0.5, k.lit)
    k.head(p, 15, -4 - g, 4.4)
    k.head(p, 14, 5 + g, 3.8)


@kind("sentinel", 96)
def _(p, a, k):
    """All shoulders. The fists arrive first."""
    F.feet(p, a, (-4,), 9, 8, 4.6, k.skin, 5)
    p.plate([(8, -13), (-9, -15), (-15, 0), (-9, 15), (8, 13)], k.soft, 3, smooth=True, puff=0.7)
    for s in (-1, 1):
        r = a.w * 9 - a.s * 8
        q = a.sway(0.25 + s * 0.25, 2)
        e = (23 - a.w * 13 + a.s * 9 + q, s * (17 + r * 0.6))
        p.tube([(1, s * 17), e], [5, 4.6], k.skin, 7, smooth=False)
        p.move(*e, s * -0.15)
        p.plate([(-5, -6), (6, -7), (10, 0), (6, 7), (-5, 6)], k.hard, 10, 2)
        p.move()
        p.plate([on(i * T / 7 + s, (9.4 if s < 0 else 7.6) * (1 if i % 2 else 0.88), -2, s * 16) for i in range(7)], k.hard if s < 0 else k.trim, 13, 2)
    k.head(p, 5, 1, 6)
    p.lamp(12, 1, 1.3, k.lit)


@kind("mauler", 96)
def _(p, a, k):
    """What it carries is bigger than what it is."""
    st = a.s * 7 - a.w * 5
    for x, s, i in ((3, -1, 0), (3, 1, 0.5), (-13, -1, 0.5), (-13, 1, 0)):
        leg(p, (x, s * 8), s * (1.0 if x > 0 else 1.9), 8, 8 + a.sway(i, 3), -s * 0.7, 3.6, k.skin, z=0)
    p.plate([(10, -10), (-5, -13), (-20, -8), (-22, 3), (-16, 10), (0, 12), (10, 9)], k.skin, 3, smooth=True, puff=0.85)
    p.plate([(2, -9), (-14, -7), (-15, 5), (1, 9)], k.soft, 8, 1.6)
    for s in (-1, 1):
        p.tube([(5, s * 9), (15 + st, s * 12)], [4, 3], k.skin, 8, smooth=False)
    p.plate([(16 + st, -22), (23 + st, -20), (28 + st, -7), (28 + st, 8), (22 + st, 22), (15 + st, 20), (18 + st, 0)], k.hard, 14, 2.6)
    p.tube([(19 + st, -16), (23 + st, 0), (18 + st, 16)], 1.5, k.trim, None, smooth=False)
    p.crack([(27 + st, -3), (22 + st, 3), (24 + st, 10)], None, 1)
    k.head(p, 9, 0, 5.4)


@kind("warder", 92)
def _(p, a, k):
    """A robe under a hoop. What stands inside the hoop is its business."""
    r = 25 - a.w * 5 + a.s * 4
    p.plate([(9, -9), (-8, -13), (-22, -8 + a.sway(0, 2)), (-18, 1), (-24, 8 + a.sway(0.3, 2)), (-7, 13), (9, 9)], k.soft, 3, smooth=True, puff=0.8)
    for i in range(5):
        t = i * T / 5 + 0.35 + a.t * T / 5
        p.tube([on(t + q * 0.2, r) for q in range(5)], [1.4, 2.2, 2.4, 2.2, 1.4], k.hard, 14)
        p.oval(*on(t + 0.4, r), 2.8, 2.6, k.trim, 16, high=0.9)
    for s in (-1, 1):
        p.tube([(3, s * 9), (10, s * 15), on(s * 0.72, r)], [3, 2.6, 2], k.skin, 9)
    k.head(p, 4, 0, 6.4)
    p.lamp(12, 0, 1.6 + a.w, k.lit)


@kind("turret", 96)
def _(p, a, k):
    for i in range(3):
        t = i * T / 3 + math.pi / 3
        p.tube([(0, 0), on(t, 14), on(t + 0.12, 25)], [4, 3, 2], k.skin, 1, smooth=False)
        p.oval(*on(t + 0.12, 25), 4, 4, k.hard, 3, high=0.4)
    p.oval(-3, 0, 14, 13, k.soft, 5, high=0.6)
    x = a.w * -5 - a.s * 7
    for s in (-1, 1):
        p.tube([(-2, s * 5), (16 + x, s * 5)], 4.2, k.hard, 11, smooth=False)
        p.tube([(16 + x, s * 5), (31 + x, s * 5)], 2.8, k.trim, 11, smooth=False)
        p.oval(31 + x, s * 5, 1.4, 1.9, HOLE, None, high=0.1)
        if a.s:
            p.lamp(34 + x, s * 5, 2.4, k.lit)
    k.head(p, -4, 0, 6.4)


@kind("pod", 92)
def _(p, a, k):
    """Has put down roots, and has company."""
    for i in range(6):
        t = i * T / 6 + 0.3
        p.tube([on(t, 9), on(t + 0.2, 20), on(t + 0.5 + a.sway(i * 0.17, 0.08), 30)], [4, 2.6, 0.8], k.skin, 0)
    b = 1 + a.w * 0.12 + a.sway(0, 0.02)
    p.oval(0, 0, 17 * b, 16 * b, k.soft, 4, high=0.9)
    for i in range(5):
        t = i * T / 5
        o = 5 + a.w * 3 + a.s * 6
        p.plate([on(t - 0.5, 6 + o * 0.6), on(t - 0.35, 13 + o), on(t + 0.35, 13 + o), on(t + 0.5, 6 + o * 0.6)], k.hard, 11, 1.8, puff=0.3)
    p.oval(0, 0, 7 + a.s * 2, 7 + a.s * 2, HOLE, 12, high=0.1)
    for t in (0.4, 2.4, 4.5):
        p.oval(*on(t, 3.4), 2.4, 2.2, k.trim, 13, high=0.9)
    p.lamp(0, 0, 1.4 + a.w * 1.6, k.lit)
    k.head(p, 14, 0, 4.6)


@kind("kiter", 78)
def _(p, a, k):
    F.feet(p, a, (0,), 5, 6, 2.4, k.skin, 5)
    p.plate([(5, -7), (-7, -7), (-8, 7), (4, 7)], k.soft, 3, smooth=True, puff=0.7)
    x, y = -20 + a.s * 22 + a.w * -4, -12 + a.sway(0, 3) + a.s * 6
    p.line([(8, 6), (0, -2), (x, y)], "ecdcb4")
    p.tube([(0, 6), (8, 8)], [2.4, 1.8], k.skin, 6)
    p.plate([(x + 9, y), (x, y - 8), (x - 12, y), (x, y + 8)], k.trim, 18, 1)
    p.tube([(x + 9, y), (x - 12, y)], 0.8, k.skin, None, smooth=False)
    p.tube([(x - 12, y), (x - 17, y + 3 + a.sway(0.2, 3))], [1.2, 0.6], k.soft, 17)
    k.head(p, 3, 0, 5)


@kind("nurse", 78)
def _(p, a, k):
    """Carries the young on its back and feeds whatever is hurt."""
    for i, x in enumerate((6, 0, -6)):
        for s in (-1, 1):
            leg(p, (x, s * 5), s * (1.0 + i * 0.4) + a.sway(i * 0.3 + (s > 0) * 0.5, 0.2), 7, 7, -s * 0.8, 1.7, k.skin, z=0)
    p.plate([(9, -6), (-4, -10), (-19, -7), (-23, 0), (-19, 7), (-4, 10), (9, 6)], k.soft, 3, smooth=True, puff=0.8)
    for x, y in ((-2, -5), (-2, 4), (-9, 0), (-15, -4), (-16, 4)):
        p.oval(x, y, 3.8 + a.w * 0.6, 3.4 + a.w * 0.6, k.trim, 9, high=1)
    p.tube([(9, 4), (17, 6), (22 + a.s * 4, 2)], [2, 1.5, 1], k.skin, 7)
    p.lamp(22 + a.s * 4, 2, 1.6 + a.w, k.lit)
    k.head(p, 11, 0, 4.8)


@kind("cog", 72)
def _(p, a, k):
    """A wheel that has found a use for itself."""
    r = 15
    turn = a.t * T / 12 + a.w * -0.3 + a.s * 0.5
    for i in range(12):
        t = i * T / 12 + turn
        p.plate([on(t - 0.11, r - 1), on(t - 0.07, r + 5), on(t + 0.07, r + 5), on(t + 0.11, r - 1)], k.hard, 3, 1)
    p.oval(0, 0, r, r, k.hard, 4, high=0.3)
    p.oval(0, 0, r * 0.7, r * 0.7, k.soft, None, high=0.2)
    for i in range(4):
        p.tube([(0, 0), on(i * T / 4 + turn, r - 2)], 2, k.trim, 7, smooth=False)
    for s in (-1, 1):
        p.tube([(5, s * 4), (18 + a.s * 6, s * 8), (24 + a.s * 6, s * 3)], [2, 1.7, 0.8], k.skin, 9)
    k.head(p, 3, 0, 5.4)


@kind("scribe", 72)
def _(p, a, k):
    p.plate([(6, -7), (-7, -9), (-19, -5 + a.sway(0, 2)), (-21, 5), (-6, 9), (6, 7)], k.soft, 2, smooth=True, puff=0.7)
    p.plate([(17, -15), (22, -4), (9, -1), (5, -12)], k.trim, 6, 0.8)
    for i in range(3):
        p.line([(9 + i * 3.4, -11 - i), (12 + i * 3.2, -4 - i)], -0.5)
    e = (14 + a.s * 6 - a.w * 6, 7 - a.s * 6 + a.w * 6)
    p.tube([(1, 7), (8, 12), e], [2.4, 2, 1.5], k.skin, 8)
    p.tube([on(-0.7, -13, *e), on(-0.7, 2, *e), on(-0.7, 9, *e)], [2.6, 1.6, 0.6], Mat("feather", "e8e0d0"), 12)
    p.tube([(2, -7), (8, -10)], [2.4, 1.6], k.skin, 8)
    k.head(p, 3, 0, 5.4)


@kind("waxwall", 60)
def _(p, a, k):
    """Not alive: a piece of comb, put up in a hurry."""
    for i in range(3):
        for j in (-1, 0, 1):
            x, y = (i - 1) * 9, j * 10 + (i % 2) * 5 - 2
            p.plate([on(q * T / 6, 6.4, x, y) for q in range(6)], F.WAX if (i + j) % 2 else k.hard, 6, 1.8)
            p.oval(x, y, 3, 3, F.GOL, None, high=0.3)


@kind("egg", 40)
def _(p, a, k):
    b = 1 + a.sway(0, 0.05) + a.w * 0.12
    p.oval(0, 0, 9 * b, 7 * b, k.trim, 4, high=1)
    p.crack([(6, -2), (2, 1), (-2, -2)], None, 1)
    p.lamp(1, 1, 1.2 + a.w, k.lit)
    for i in range(5):
        p.tube([on(i * T / 5, 7), on(i * T / 5 + 0.2, 12)], [1.4, 0.7], k.skin, 0)


def pick(planet, family):
    """(size, drawing) of any creature, the showcase's own first."""
    for v in F.FOES.values():
        if v["planet"] == planet and v["family"] == family:
            fn = v["draw"]

            def shown(p, a):
                if not (a.w or a.s):
                    return fn(p, a)
                p.shift(a.s * 6 - a.w * 3)  # it draws back, then throws itself forward
                was = p.k
                p.k = was * (1 + a.w * 0.07)
                fn(p, Pose(a.t + 0.25 * a.s, a.w, a.s, a.x))
                p.k = was
            return v["size"] + 8, shown
    size, fn = KINDS[family]
    return size, lambda p, a: fn(p, a, KITS[planet])


def draw(job):
    planet, family, d, pose, shade, sun = job
    size, fn = pick(planet, family)
    p = Fig(size, d * math.pi / 4, shade, sun)
    fn(p, pose)
    return p.render()


if __name__ == "__main__":
    import game
    poses = (Pose(0.12), Pose(w=1), Pose(s=1))
    jobs = [(q, f, 2, a, *game.tone(q)) for q in sys.argv[3:] for f in game.families(q) for a in poses]
    with Pool(12) as pool:
        show(pool.map(draw, jobs, 2), sys.argv[1], 18, int(sys.argv[2]), cell_=(98, 98), back=(96, 92, 86))
