"""Ordinary creatures at their true size: four to a planet. The crowd stays dull and low; the three others each have one shape of their own.
python foes.py out.png zoom [planet...]"""
import importlib
import math
import sys
from multiprocessing import Pool

import look
import roster
from ink import Fig, Lit, Mat, Pose, chain, claws, hand, leg, on, show

FOES = {}
ROLES = ("crowd", "ranged", "striker", "heavy")


def foe(planet, role, family, name, size, line):
    def keep(fn):
        FOES[planet, role] = dict(planet=planet, role=role, family=family, name=name, size=size, line=line, draw=fn)
        return fn
    return keep


def feet(p, a, xs, wide, long_, w, mat, by=3, z=0):
    """Short legs in pairs, seen from above: only the ends come out from under the body."""
    for i, x in enumerate(xs):
        for s in (-1, 1):
            q = a.sway(i * 0.3 + (s > 0) * 0.5, by)
            p.tube([(x, s * wide * 0.4), (x + q * 0.5, s * wide), (x + q + 1, s * (wide + long_))], [w, w, w * 0.6], mat, z)


# ---- ruins
MOSSY, WETST, BRZ, CLO = Mat("stone", "8a8c80", "4f7a4c", 0.36, 4), Mat("hide", "566a66"), Mat("iron", "a8823c", "3f7f70", 0.4, 4), Mat("cloth", "5a4c6c", "4c6c54", 0.25, 4)


@foe("ruins", "crowd", "crawler", "Candle Mite", 48, "Carries a stub of altar candle nobody has lit since.")
def f(p, a):
    feet(p, a, (7, 1, -6), 6, 6, 1.3, WETST)
    p.oval(-2, 0, 10, 7, WETST, 3)
    p.oval(8, 1, 4, 3.5, WETST, 4)
    p.oval(-4, -2, 5, 4.6, Mat("wax", "cfc2a0"), None, high=1)
    p.oval(-4, -2, 1.2, 1.2, Mat("plain", "3c3438"), None)


@foe("ruins", "ranged", "caster", "The Lector", 60, "Reads one tablet, badly, to anyone who comes near.")
def f(p, a):
    p.plate([(4, -8), (-8, -9), (-20, -4 + a.sway(0, 2)), (-23, 4), (-14, 9), (4, 8)], CLO, 2, smooth=True, puff=0.8)
    p.tube([(2, 8), (12, 9), (16, 4)], [3, 2.6, 2], WETST, 6)
    p.plate([(9, -13), (20, -11), (20, 5), (13, 7), (9, 3)], MOSSY, 9, 1.4)
    for y in (-9, -5, -1):
        p.line([(12, y), (17, y + 0.5)], -0.4)
    p.oval(3, -1, 6.5, 6, CLO, 10, high=0.9)
    p.pit([(6, -4), (9, -1), (6, 2)])


@foe("ruins", "striker", "stalker", "Pew Dog", 64, "Slept under the benches until the benches stopped being visited.")
def f(p, a):
    for x, s, i in ((10, -1, 0), (10, 1, 0.5), (-11, -1, 0.5), (-11, 1, 0)):
        leg(p, (x, s * 4), s * 0.7, 7, 8 + a.sway(i, 3), -s * 1.0, 2.2, WETST, z=0)
    p.plate([(17, -3), (6, -6), (-6, -4), (-16, -5), (-19, 1), (-14, 5), (2, 6), (16, 4)], WETST, 3, smooth=True, puff=0.8)
    p.tube([(-18, 0), (-25, 5), (-27, 11)], [2, 1.4, 0.8], WETST, 2)
    p.plate([(4, -5), (-9, -6), (-12, 2), (2, 5)], Mat("wood", "5e4438", "4f7a4c", 0.4, 4), 8, 1.2)
    p.oval(20, 0, 7, 4.4, MOSSY, 9)
    p.lamp(21, 2, 1, Lit("e07cf0"))


@foe("ruins", "heavy", "tollkeeper", "Buried Sexton", 80, "Drags the bell it was told never to put down.")
def f(p, a):
    feet(p, a, (6,), 11, 8, 4, WETST, 6)
    p.plate([(14, -12), (2, -17), (-14, -11), (-16, 6), (0, 15), (12, 10)], CLO, 3, smooth=True, puff=0.7)
    chain(p, [(-6, 6), (-18, 14), (-20, 18)], BRZ, 1.4)
    p.move(-18, 17, 0.4 + a.sway(0, 0.08))
    p.oval(0, 0, 13, 13, BRZ, 6, high=0.7)
    p.oval(0, 0, 9, 9, Mat("iron", "7c6230", "3f7f70", 0.5, 4), None, high=0.5)
    p.oval(0, 0, 2.6, 2.6, BRZ, None)
    p.move()
    p.tube([(4, -15), (16, -17), (24, -10)], [5.5, 5, 3.6], WETST, 6)
    p.tube([(10, -14), (31, -3)], 1.6, Mat("wood", "6c5040"), 9, smooth=False)
    p.oval(10, 0, 7, 6.6, MOSSY, 12)
    p.pit([(13, -3), (17, 0), (13, 3)])


# ---- rime
SNO, ICE, WOL, SKN = Mat("fur", "c4d6e4"), Mat("glass", "94d4e8"), Mat("cloth", "6c7c94", "c4d6e4", 0.35, 4), Mat("hide", "7090ac")


@foe("rime", "crowd", "crawler", "Snow Tick", 48, "Under a plate of pond ice it cut for itself.")
def f(p, a):
    feet(p, a, (7, 0, -7), 6, 6, 1.4, SKN)
    p.oval(0, 0, 10, 7, SKN, 3)
    p.plate([(4, -9), (-9, -7), (-11, 3), (-3, 8), (6, 4)], ICE, 6, 1.4)
    p.oval(9, 0, 4, 3.6, SNO, 5)


@foe("rime", "ranged", "wisp", "Bellows Carrier", 60, "Blows on a hearth that has been out for years.")
def f(p, a):
    feet(p, a, (0,), 7, 5, 2.6, WOL)
    p.oval(-3, 0, 11, 10, WOL, 3, high=0.8)
    p.plate([(-8, -14), (-20, -12), (-24, 0), (-19, 9), (-8, 6)], Mat("hide", "7c5c48"), 5, smooth=True, puff=0.7)
    for y in (-8, -3, 3):
        p.seam([(-21, y), (-9, y)])
    p.tube([(-4, 9), (10, 11), (20, 3), (26, 1)], [3, 2.6, 2, 2.6], Mat("iron", "78889c"), 8)
    p.oval(3, -1, 7, 6.6, SNO, 11, high=0.8)
    p.lamp(26, 1, 1.4, Lit("7ff4ff"))


@foe("rime", "striker", "skater", "Millpond Skater", 68, "One leg ends in a blade. The other is only for pushing.")
def f(p, a):
    p.tube([(-2, 4), (4, 13), (18, 13)], [3, 2.4, 1.8], WOL, 2)
    p.plate([(-2, 11), (24, 11), (29, 14), (22, 15.5), (-4, 15)], ICE, 4, 1)
    p.tube([(-4, -3), (-16, -9 + a.sway(0, 5)), (-27, -7 + a.sway(0, 7))], [3.4, 2.6, 1.6], WOL, 2)
    p.tube([(8, 0), (-10, -1)], [6, 5], WOL, 5)
    p.tube([(0, -5), (-12, -16), (-20, -14)], [2.6, 2, 1.2], WOL, 6)
    p.tube([(-2, 3), (-16, 8), (-25, 5 + a.sway(0, 3))], [3, 3, 1], Mat("cloth", "9c4c5c"), 7)
    p.oval(12, 0, 5.4, 5, SNO, 9, high=0.9)


@foe("rime", "heavy", "mauler", "Door Holder", 84, "The shield is the hut's front door, frozen shut.")
def f(p, a):
    feet(p, a, (-6,), 14, 7, 5, SKN, 5)
    p.oval(-7, 0, 15, 18, SNO, 3, high=0.8)
    p.oval(-14, -8, 7, 8, ICE, None)
    p.tube([(0, 15), (12, 18), (18, 10)], [6, 5, 4], SKN, 6)
    p.oval(3, 3, 7, 7, SKN, 12)
    p.plate([(14, -19), (22, -18), (24, 14), (17, 17)], Mat("wood", "6c5c58", "a8d0e4", 0.4, 5), 14, 1.6, grain=1.57)
    p.plate([(17, 5), (25, 3), (27, 16), (19, 20)], ICE, 18, 1.4)
    p.oval(21, -7, 1.5, 1.5, Mat("iron", "c8a050"), None)


# ---- dunes
SND, BON, CLA, WRP = Mat("hide", "c89058", "8c5a38", 0.3, 4), Mat("bone", "e4d4ac"), Mat("stone", "b4683c", "d8a868", 0.2, 5), Mat("cloth", "a8906c")


@foe("dunes", "crowd", "crawler", "Glass Roller", 48, "Rolls a ball of storm glass that only gets bigger.")
def f(p, a):
    feet(p, a, (2, -4, -10), 5, 6, 1.2, SND)
    p.oval(-6, 0, 9, 6, Mat("chitin", "845438"), 3)
    p.oval(3, 0, 4, 4, SND, 4)
    p.oval(12, 1, 7, 7, Mat("glass", "a4bca0"), 3, high=1)


@foe("dunes", "ranged", "spitter", "Pitcher Bearer", 60, "Somebody drank from it once. It has been refilling since.")
def f(p, a):
    for i, s in ((0, -1), (0.5, 1)):
        leg(p, (4, s * 7), s * 0.6, 7, 6 + a.sway(i, 2), s * 0.6, 2, SND, z=0)
        leg(p, (-8, s * 7), s * 2.3, 6, 6 + a.sway(i, 2), -s * 0.6, 2, SND, z=0)
    p.oval(-5, 0, 13, 11, CLA, 3, high=0.9)
    p.tube([(6, 1), (16, 2)], [6, 4], CLA, 7, smooth=False)
    p.oval(17, 2, 3, 5.4, CLA, 9)
    p.pit([(16, -1), (19, 2), (16, 5)])
    p.tube([(-4, -10), (4, -17), (13, -5)], 1.7, CLA, 8)
    p.line([(-15, -4), (-8, 0), (-2, -2), (5, 2)], -0.45)


@foe("dunes", "striker", "burrower", "Glasswind Sapper", 64, "Digs the same trench, wherever it happens to be.")
def f(p, a):
    p.tube([(8, 0), (-6, 0), (-18, 2), (-26, -1 + a.sway(0, 3))], [9, 10, 6, 1.6], SND, 3)
    for x in (-14, -8, -2):
        p.seam([(x, -8), (x - 2, 0), (x, 8)], True)
    for s, w in ((-1, 1.25), (1, 0.85)):
        p.tube([(4, s * 6), (11, s * 13)], [4 * w, 3.4 * w], SND, 5)
        claws(p, (12, s * 13), 0, 4, 9 * w, 2 * w, BON, 0.32, 6)
    p.plate([(18, 0), (11, -6), (3, -5), (3, 5), (11, 6)], SND, 9, smooth=True, puff=0.9)
    p.oval(18, 0, 2.4, 2, Mat("flesh", "c4746c"), 12)


@foe("dunes", "heavy", "sentinel", "Well Tortoise", 80, "The last well in the dunes grew legs and left.")
def f(p, a):
    for x, s, i in ((13, -1, 0), (13, 1, 0.5), (-14, -1, 0.5), (-14, 1, 0)):
        p.tube([(x * 0.6, s * 10), (x + a.sway(i, 4), s * 20)], [7, 5], SND, 0)
    p.tube([(12, 3), (26, 5)], [6, 5.6], SND, 3)
    for k in range(9):
        t = k * math.tau / 9
        p.plate([on(t - 0.32, 19), on(t + 0.32, 19), on(t + 0.3, 10), on(t - 0.3, 10)], CLA, 6 + k % 2, 1.4)
    p.oval(0, 0, 11, 11, Mat("plain", "241c24"), 5, high=0.1)
    p.oval(-3, 2, 5, 4, Mat("glass", "5c94a0"), None, high=0.1)
    p.tube([(-15, -17), (-4, -2), (9, 14)], 2, Mat("wood", "8c6440"), 14, smooth=False)
    p.oval(1, 4, 5, 4.6, Mat("wood", "a87848"), 17)


# ---- city
PLA, NAV, TAR, CHR = Mat("iron", "7e8aa8", "8a5a44", 0.24, 4), Mat("cloth", "3c4260"), Mat("chitin", "34304c"), Mat("iron", "c4c8d4", "8a5a44", 0.2, 4)


@foe("city", "crowd", "crawler", "Meter Crab", 48, "The time ran out long ago. It still comes to collect.")
def f(p, a):
    feet(p, a, (5, -1, -7), 6, 6, 1.3, TAR)
    p.plate([(8, -6), (-9, -7), (-11, 4), (-6, 7), (7, 6)], PLA, 3, 1.8)
    p.oval(-1, -1, 5, 5, CHR, 7, high=0.4)
    p.pit([(-3, -3), (2, -3), (2, 0), (-3, 0)])
    p.line([(-2, -1), (1, -3)], Lit("ffb04c"))


@foe("city", "ranged", "gunner", "Curfew Marksman", 64, "Stands where the corner was.")
def f(p, a):
    feet(p, a, (0,), 5, 5, 3, TAR, 4)
    p.plate([(4, -11), (-8, -12), (-13, 0), (-7, 10), (5, 9)], NAV, 3, smooth=True, puff=0.7)
    p.plate([(3, -14), (-7, -14), (-8, -6), (3, -6)], PLA, 8, 1.6)
    p.tube([(2, 8), (12, 8), (17, 3)], [3.4, 3, 2.4], NAV, 6)
    p.tube([(-2, 1), (14, 1)], 3, TAR, 9, smooth=False)
    p.tube([(12, 1), (29, 1)], 1.6, CHR, 9, smooth=False)
    p.oval(1, -3, 6, 5.6, TAR, 12, high=0.9)
    p.plate([(5, -8), (9, -5), (9, 0), (5, 2)], CHR, 14, 1)


@foe("city", "striker", "hound", "Kennel Unit 9", 64, "Three legs and a wheel from a shopping trolley.")
def f(p, a):
    for x, s, i in ((10, -1, 0), (-12, -1, 0.5), (-12, 1, 0)):
        leg(p, (x, s * 5), s * 0.8, 6, 8 + a.sway(i, 3), -s * 1.1, 2.2, TAR, CHR, z=0)
    p.oval(12, 9, 5, 2.4, Mat("plain", "24222c"), 2)
    p.tube([(8, 5), (12, 8)], 1.6, CHR, 5, smooth=False)
    p.plate([(12, -6), (-12, -7), (-17, 0), (-12, 6), (12, 5)], PLA, 5, 2.2)
    for x in (-10, -5, 0):
        p.seam([(x, -5), (x, 4)])
    p.tube([(-16, 0), (-24, -5)], [1.4, 0.8], TAR, 5)
    p.plate([(10, -5), (20, -4), (26, -1), (26, 2), (19, 5), (10, 5)], TAR, 10, 1.6)
    p.line([(20, -3), (22, 3)], Lit("ff78cc"))


@foe("city", "heavy", "jammer", "Public Address", 80, "Five loudspeakers, one of which still works.")
def f(p, a):
    feet(p, a, (6, -8), 11, 7, 3, TAR, 4)
    p.plate([(12, -11), (-12, -13), (-16, 2), (-10, 13), (12, 11)], PLA, 3, 2.4)
    for x, y, t, l in ((8, -12, -0.7, 17), (10, 0, 0.05, 20), (6, 12, 0.8, 13), (-10, -11, -2.2, 14), (-10, 10, 2.5, 9)):
        q, r = on(t, l * 0.35, x, y), on(t, l, x, y)
        p.tube([(x - 3 * math.cos(t), y - 3 * math.sin(t)), q, r], [2.5, 3.4, 7], CHR if l != 9 else PLA, 7, smooth=False)
        p.oval(*r, 2.6, 6, Mat("plain", "1c1a26"), 14, a=t, high=0.1)
    p.oval(-3, 0, 6, 6, TAR, 14)
    p.lamp(-1, 0, 1.4, Lit("ff78cc"))


# ---- bloom
LEF, BRK, VIN, CAP = Mat("moss", "6c9c48", "a4c45c", 0.3, 4), Mat("wood", "7c5c40", "5e8c44", 0.32, 4), Mat("chitin", "5c8c44"), Mat("hide", "b86c74", "e0b490", 0.3, 3)


@foe("bloom", "crowd", "crawler", "Leaf Louse", 48, "Walks under the leaf it is supposed to be eating.")
def f(p, a):
    feet(p, a, (6, 0, -6), 5, 6, 1.1, VIN)
    p.oval(0, 0, 9, 6, VIN, 2)
    p.plate([(9, 2), (1, -8), (-11, -6), (-16, 1), (-7, 7), (3, 7)], LEF, 5, smooth=True, puff=0.5)
    p.seam([(8, 1), (-14, 0)])
    p.pit([(-6, 3), (-3, 2), (-2, 5), (-5, 6)], True, -0.6)


@foe("bloom", "ranged", "spitter", "Pitcher Toad", 60, "Something drowned in its back and it has kept the soup.")
def f(p, a):
    for x, s, i in ((8, -1, 0), (8, 1, 0.5), (-10, -1, 0.5), (-10, 1, 0)):
        leg(p, (x, s * 8), s * (0.7 if x > 0 else 2.2), 5, 6 + a.sway(i, 2), s * 0.4, 2.6, CAP, z=0)
    p.oval(-2, 0, 14, 12, CAP, 3, high=0.7)
    p.oval(12, 0, 7, 8, CAP, 5)
    p.oval(-6, -2, 9, 8.4, VIN, 8, high=0.4)
    p.oval(-6, -2, 6.4, 6, Mat("glass", "c8b03c"), 12, high=0.1)
    p.plate([(-13, -7), (-21, -14), (-24, -4), (-15, 2)], LEF, 14, smooth=True, puff=0.5)
    p.rivets([(15, -5), (15, 5)], 0.8)


@foe("bloom", "striker", "puffer", "Thorn Puffer", 56, "Holds its breath out of habit.")
def f(p, a):
    r = 11 + a.w * 5
    for i in range(11):
        t = i * math.tau / 11 + 0.3
        p.tube([on(t, r - 3), on(t, r + 3 + (i * 5 % 4) * 1.6)], [1.8, 0.7], Mat("bone", "e4d8a8"), 1, smooth=False)
    p.oval(0, 0, r, r - 1, Mat("hide", "8ca04c", "5c7438", 0.4, 4), 3, high=0.9)
    p.oval(r - 1, 0, 3, 4, CAP, 8)
    p.tube([(-r, 0), (-r - 7, 4 + a.sway(0, 3))], [3, 1], VIN, 2)


@foe("bloom", "heavy", "pod", "Rooted Mother", 84, "It is not guarding the nest. It is the nest.")
def f(p, a):
    for i in range(7):
        t, l = i * 0.9 + 0.2, 24 + (i * 7 % 5) * 3
        p.tube([(0, 0), on(t + 0.2, l * 0.6), on(t - 0.1, l)], [5, 3, 1], BRK, 0)
    p.oval(-1, 1, 17, 15, BRK, 3, high=0.8)
    p.plate([(14, 0), (4, -9), (-9, -5), (-11, 5), (2, 10)], Mat("flesh", "c4687c"), 13, smooth=True, puff=0.4)
    for x, y, r in ((-4, 0, 4), (4, -3, 4.5), (4, 4, 3.6)):
        p.oval(x, y, r, r, Mat("wax", "e8e0a8"), 17, high=0.9)
    p.plate([(-6, -10), (-19, -17), (-25, -7), (-12, -2)], LEF, 12, smooth=True, puff=0.5)


# ---- ember
IRO, SLG, PNT, HOT = Mat("iron", "706c70", "94502c", 0.36, 4), Mat("stone", "5c4a48", "8a4c34", 0.26, 4), Mat("iron", "cc9632", "7c4426", 0.34, 5), Lit("ff8a30")


@foe("ember", "crowd", "crawler", "Clinker Crab", 48, "Slag that cooled in the wrong shape and got up.")
def f(p, a):
    feet(p, a, (5, -1, -7), 6, 5, 1.6, IRO)
    p.plate([(9, -3), (3, -9), (-8, -7), (-11, 2), (-4, 8), (7, 6)], SLG, 3, 2.6)
    p.plate([(3, -3), (-5, -4), (-6, 3), (2, 4)], SLG, 7, 1.4)
    p.line([(4, 5), (-1, 6), (-6, 4)], Lit("c8501c"))


@foe("ember", "ranged", "gunner", "Rivet Setter", 64, "Has one more plate to fasten. You will do.")
def f(p, a):
    feet(p, a, (-1,), 7, 5, 3.4, IRO, 4)
    p.plate([(6, -10), (-9, -11), (-13, 2), (-8, 11), (6, 8)], Mat("hide", "7c5844", "3c3034", 0.3, 4), 3, smooth=True, puff=0.7)
    p.oval(-11, 5, 6, 8, PNT, 8, high=0.8)
    p.tube([(-9, 10), (4, 17), (12, 10)], 1.5, Mat("chitin", "3c3438"), 7)
    p.tube([(4, 8), (24, 6)], [4.4, 3], IRO, 9, smooth=False)
    p.tube([(22, 6), (28, 6)], 1.7, PNT, 9, smooth=False)
    p.oval(3, -2, 6.6, 6.2, IRO, 12)
    p.line([(8, -5), (9, 1)], HOT)


@foe("ember", "striker", "cinder", "Coal Runner", 56, "Runs for the furnace. It does not know the furnace is cold.")
def f(p, a):
    for i, s in ((0, -1), (0.5, 1)):
        p.tube([(-3, s * 4), (a.sway(i, 9) - 2, s * 8)], [3, 2.4], IRO, 0, smooth=False)
    p.plate([(5, -10), (-12, -8), (-14, 7), (6, 9)], IRO, 3, 2)
    p.oval(-4, 0, 7, 6, Mat("plain", "2c2024"), 6, high=0.1)
    for x, y, r in ((-8, -3, 3.4), (-2, 2, 4), (-7, 4, 3)):
        p.oval(x, y, r, r - 0.4, SLG, 7, high=0.9)
    p.lamp(-3, -3, 2.2, HOT)
    p.oval(9, 1, 5, 4.6, SLG, 9)


@foe("ember", "heavy", "welder", "Cinder Tinker", 76, "Mends whatever stands still, and most things that don't.")
def f(p, a):
    feet(p, a, (7, -9), 9, 8, 2.6, IRO, 4)
    p.plate([(11, -10), (-12, -11), (-17, 0), (-11, 11), (10, 9)], Mat("hide", "8c6048", "4c3838", 0.3, 5), 3, smooth=True, puff=0.8)
    for y, m in ((-5, PNT), (5, IRO)):
        p.tube([(-18, y), (-5, y)], 4.4, m, 9, smooth=False)
    p.tube([(-6, -7), (6, -20), (22, -16)], 1.3, Mat("chitin", "3c3438"), 9)
    p.tube([(6, -9), (16, -15), (26, -11)], [4, 3.4, 2.4], IRO, 11)
    p.tube([(26, -11), (32, -8)], [1.6, 1], PNT, 13, smooth=False)
    p.tube([(6, 9), (17, 13)], [4.4, 5], IRO, 9, smooth=False)
    p.plate([(9, -6), (15, -5), (17, 0), (15, 6), (9, 6), (3, 0)], IRO, 14, 1.8)
    p.line([(14, -3), (14, 3)], Lit("bfe8ff"), 1)


# ---- tide
WETS, TARR, SHE, TIN = Mat("hide", "6f9c98", "4c7480", 0.3, 4), Mat("wood", "6a5644", "4c7a60", 0.32, 4), Mat("bone", "d8d4bc"), Mat("iron", "a8a8a0", "9c5c3c", 0.4, 4)


@foe("tide", "crowd", "crawler", "Tin Hermit", 48, "Grew out of its shell. Moved into lunch.")
def f(p, a):
    feet(p, a, (7, 3, -1), 5, 7, 1.3, Mat("chitin", "b46c50"))
    p.tube([(4, 0), (-12, -2)], 7, TIN, 4, smooth=False)
    p.seam([(-3, -8), (-2, 6)])
    p.oval(6, 0, 4, 5, Mat("chitin", "b46c50"), 6)
    p.tube([(7, 4), (14, 6)], [2, 3], Mat("chitin", "c87c5c"), 7, smooth=False)


@foe("tide", "ranged", "angler", "Pier Angler", 72, "Fishes from a pier that is mostly under it now.")
def f(p, a):
    feet(p, a, (0,), 7, 5, 3.4, TARR, 4)
    p.plate([(6, -9), (-9, -11), (-15, 0), (-9, 11), (7, 9)], Mat("cloth", "b89c3c", "4c7a60", 0.3, 5), 3, smooth=True, puff=0.8)
    p.tube([(4, 9), (13, 9)], [3, 2.4], WETS, 7, smooth=False)
    p.tube([(4, 11), (20, 7), (33, -4)], [1.7, 1.2, 0.8], TARR, 10)
    p.line([(33, -4), (30, -10), (24, -14)], "d8e8d8")
    p.tube([(24, -14), (21, -17), (24, -19)], 1, TIN, 3)
    p.oval(2, 0, 9, 9, Mat("cloth", "b89c3c", "4c7a60", 0.3, 5), 11, high=0.3)
    p.oval(1, 0, 5, 5, Mat("cloth", "a08830"), 13, high=0.8)


@foe("tide", "striker", "diver", "Torn Ray", 64, "One wing was a net for a while.")
def f(p, a):
    f_ = a.sway(0, 3)
    p.tube([(-12, 0), (-24, 4), (-30, -2)], [2, 1.2, 0.7], WETS, 1)
    p.plate([(17, 0), (6, -11), (-6, -24 - f_), (-10, -12), (-15, -3), (-15, 3), (-9, 9), (-10, 13), (-3, 15), (-2, 19), (5, 12)], WETS, 3, 2, True, puff=0.45)
    for q in ((-6, 10), (-1, 14)):
        p.line([(2, 6), q], "e4dcc0")
    p.oval(4, -1, 8, 4, WETS, None, high=0.6)
    p.rivets([(11, -4), (11, 3)], 0.9)


@foe("tide", "heavy", "warder", "Bell Hermit", 84, "Lives in a diving bell. Lets nobody else in, or out.")
def f(p, a):
    red = Mat("chitin", "a05c4c", "6c4448", 0.3, 4)
    feet(p, a, (12, 6, 0), 12, 10, 2.6, red, 4)
    p.oval(-6, 0, 18, 17, BRZ, 4, high=0.9)
    p.oval(-9, -1, 9, 9, BRZ, None, high=0.4)
    for k in range(8):
        p.rivets([on(k * math.tau / 8, 14, -6, 0)])
    p.oval(-9, -1, 3, 3, BRZ, None)
    p.oval(-2, 11, 5, 4, Mat("glass", "5c8c8c"), None, high=0.2)
    p.oval(13, 0, 5, 8, red, 6)
    p.tube([(12, -8), (22, -14)], [3.6, 5], red, 8, smooth=False)
    p.plate([(18, -20), (31, -17), (35, -10), (27, -12), (31, -5), (21, -8)], red, 10, 2, True, puff=0.6)
    p.tube([(13, 7), (21, 10)], [2.4, 2.8], red, 8, smooth=False)


# ---- rift
HUL, DUL, VOI, SOF = Mat("iron", "b4b4c8", "6c5c80", 0.24, 5), Mat("iron", "5c587c", "403c5c", 0.3, 5), Mat("plain", "2c2450"), Lit("c8a4ff")


@foe("rift", "crowd", "crawler", "Half Mite", 48, "The other half is somewhere, keeping step.")
def f(p, a):
    for i, x in enumerate((7, 1, -6)):
        p.tube([(x, -3), (x + a.sway(i * 0.3, 3), -12)], [1.4, 0.8], DUL, 0)
    p.plate([(10, 1), (6, -7), (-7, -7), (-11, 1), (-6, 2.5), (0, 0.5), (5, 2.5)], HUL, 3, 2)
    p.line([(9, 1), (5, 2), (0, 0), (-6, 2), (-10, 1)], SOF)
    for x, y in ((6, 7), (-1, 8), (-8, 6)):
        p.oval(x, y, 1.7, 1.4, HUL, 3)


@foe("rift", "ranged", "blinker", "Empty Suit", 60, "Still tethered. The tether is not attached to anything.")
def f(p, a):
    p.tube([(-9, 4), (-20, 12), (-25, 6), (-21, 1)], 1.2, Mat("cloth", "d0a45c"), 1)
    p.tube([(-4, -5), (-15, -9 + a.sway(0, 2))], [4, 3.4], HUL, 1, smooth=False)
    p.tube([(-4, 5), (-12, 7)], [4, 3], HUL, 1, smooth=False)
    p.plate([(7, -9), (-8, -9), (-9, 8), (6, 9)], HUL, 4, 2.6)
    p.plate([(-1, -7), (-12, -6), (-12, 5), (-1, 6)], DUL, 9, 1.6)
    p.tube([(4, 9), (15, 13), (22, 9)], [3.4, 3, 3], HUL, 6)
    p.tube([(4, -9), (8, -18)], [3.4, 3], HUL, 6, smooth=False)
    p.oval(9, 0, 7.4, 7.4, HUL, 11, high=0.8)
    p.oval(11, 0, 4.6, 5.4, VOI, None, high=0.3)
    p.rivets([(12, -2)], 1.4)


@foe("rift", "striker", "echoer", "Second Step", 64, "You were standing exactly there. So it is.")
def f(p, a):
    for k, (x, m) in enumerate(((-14, Mat("glass", "544c84")), (-6, Mat("glass", "7468a8")), (4, HUL))):
        y = (k - 2) * 3
        p.plate([(x + 9, y), (x + 1, y - 8), (x - 9, y - 5), (x - 8, y + 5), (x + 2, y + 7)], m, 2 + k * 5, 2.2)
        p.tube([(x + 2, y + 6), (x + 12, y + 8 - k)], [2.2, 1.2], m, 3 + k * 5, smooth=False)
    p.lamp(9, 0, 1.6, SOF)


@foe("rift", "heavy", "turret", "Dead Relay", 84, "Repeats the last message. It was a goodbye.")
def f(p, a):
    for t in (0.6, 2.4, 4.3):
        p.tube([(0, 0), on(t, 24)], [3, 2], DUL, 1, smooth=False)
        p.oval(*on(t, 25), 4, 4, DUL, 1, high=0.3)
    p.plate([(-6, -12), (-31, -17), (-33, -6), (-7, -2)], Mat("glass", "44548c"), 5, 1.2)
    for x in (-14, -21, -27):
        p.seam([(x, -15), (x, -4)])
    p.oval(0, 0, 11, 11, DUL, 5)
    p.oval(7, 2, 9, 14, HUL, 12, high=0.5, a=0.15)
    p.oval(9, 2, 5, 10, DUL, None, a=0.15, high=0.1)
    p.tube([(8, 2), (22, 4)], 1.4, HUL, 20, smooth=False)
    p.oval(22, 4, 2.4, 2.4, HUL, 21)
    p.lamp(22, 4, 1.3, SOF)


# ---- steppe
GRA, WOO, LIN, REE = Mat("fur", "d8a850", "a87038", 0.3, 4), Mat("wood", "94683c"), Mat("cloth", "ecdcb4"), Mat("cloth", "b84c3c")


@foe("steppe", "crowd", "enforcer", "Straw Hand", 48, "Made to scare birds. There are no birds.")
def f(p, a):
    p.tube([(0, -15), (1, 14)], 1.5, WOO, 3, smooth=False)
    for i, (y, l) in enumerate(((-15, 7), (14, 5))):
        claws(p, (0, y), 0.2, 4, l, 1.1, GRA, 0.4, 4)
    p.plate([(4, -8), (-10, -6), (-14, 2 + a.sway(0, 2)), (-8, 7), (4, 8)], LIN, 4, smooth=True, puff=0.5)
    p.plate([(1, -5), (-7, -3), (-6, 2), (1, 1)], REE, 7, 0.8)
    p.oval(2, 0, 5.4, 5.4, GRA, 9, high=0.8)


@foe("steppe", "ranged", "piper", "Kiteborn Piper", 76, "Calls a herd in. Something always comes.")
def f(p, a):
    feet(p, a, (-2,), 5, 5, 2.4, WOO, 4)
    p.plate([(4, -8), (-10, -9), (-18, 1), (-9, 9), (4, 8)], REE, 3, smooth=True, puff=0.7)
    p.tube([(3, 7), (12, 6)], [2.6, 2], LIN, 6, smooth=False)
    p.tube([(7, 0), (20, 2), (31, 7)], [1.4, 2, 4.4], WOO, 10)
    p.oval(32, 7.5, 2, 4, Mat("plain", "2c2020"), 14, a=0.4, high=0.1)
    p.oval(1, 0, 6, 6, GRA, 11, high=0.7)
    p.tube([(-2, -4), (-12, -12), (-17, -10)], [1.6, 1.4, 0.7], Mat("feather", "ecdcb4"), 13)


@foe("steppe", "striker", "trampler", "Drum Calf", 68, "Was the drum first. Now it runs towards the sound.")
def f(p, a):
    for x, s, i in ((10, -1, 0), (10, 1, 0.5), (-13, -1, 0.5), (-13, 1, 0)):
        p.tube([(x, s * 6), (x + a.sway(i, 5), s * 11)], [2.6, 2], Mat("hide", "5c4038"), 0, smooth=False)
    p.tube([(9, 0), (-14, 0)], [9, 9], GRA, 3, smooth=False)
    p.oval(-6, -1, 9, 8.6, Mat("hide", "e4c898"), 12, high=0.15)
    p.line([(-14, -6), (-9, -9), (-2, -9), (3, -5)], "b84c3c")
    p.line([(-14, 4), (-9, 7), (-2, 7), (3, 3)], "b84c3c")
    p.oval(17, 0, 7, 6, Mat("hide", "7c5444"), 8)
    p.tube([(17, -5), (21, -13), (30, -15)], [2.4, 2, 0.8], SHE, 10)
    p.tube([(17, 5), (20, 9)], [2.2, 1.8], SHE, 10, smooth=False)


@foe("steppe", "heavy", "mauler", "Hide Wall", 84, "Sews every hide it is given onto the same shield.")
def f(p, a):
    feet(p, a, (-4,), 11, 7, 4.4, Mat("hide", "6c4838"), 5)
    p.oval(-7, 0, 14, 15, REE, 3, high=0.7)
    p.tube([(-2, 13), (10, 20), (22, 18)], [5, 4.4, 3.4], Mat("hide", "a87454"), 7)
    p.tube([(18, 22), (36, 8)], [1.6, 1.6], WOO, 9, smooth=False)
    p.oval(-1, 3, 7, 7, GRA, 12, high=0.8)
    p.plate([(17, -24), (24, -17), (25, 4), (20, 9), (12, 3), (12, -18)], Mat("hide", "d0a878"), 14, 1.8)
    p.plate([(14, -16), (23, -13), (23, -5), (13, -4)], Mat("hide", "7c5444"), 17, 0.8)
    for y in (-15, -11, -7):
        p.line([(13, y), (11, y - 2)], "ecdcb4")


# ---- hive
GOL, DRK, WAX, FUZ, WIN = Mat("chitin", "e0a040", "8c5428", 0.3, 4), Mat("chitin", "6c4028"), Mat("wax", "f0d078"), Mat("fur", "e8c070"), Mat("glass", "f0e8c8")


@foe("hive", "crowd", "crawler", "Comb Grub", 48, "Too young to be working. Working.")
def f(p, a):
    for i, x in enumerate((-13, -8, -3, 2)):
        p.oval(x, a.sway(i * 0.2, 1.5), 5.4, 6 - abs(i - 2) * 0.4, WAX, 2 + i, high=0.7)
    feet(p, a, (6, 3), 3, 5, 1.1, DRK, 2, 5)
    p.oval(8, 0, 4.4, 4.2, DRK, 7)
    p.plate([(11, -2), (16, -3), (18, 1), (14, 4), (11, 2)], Mat("wax", "ffe49c"), 9, 1)


@foe("hive", "ranged", "spitter", "Honey Cask", 64, "So full it can no longer fly, or refuse.")
def f(p, a):
    feet(p, a, (12, 8, 3), 5, 8, 1.5, DRK, 3)
    p.oval(-10, 0, 16, 14, Mat("glass", "f0981c"), 3, high=0.9)
    for x in (-18, -11, -4):
        p.line([(x, -12), (x - 2, 0), (x, 12)], "8c5428", 2, True)
    p.oval(6, 0, 6, 6, FUZ, 9)
    p.oval(13, 0, 4.6, 5, DRK, 9)
    p.plate([(4, -4), (-6, -12), (-10, -6), (0, -1)], WIN, 15, smooth=True, puff=0.3)
    p.tube([(16, 0), (21, 1)], [1.6, 2], GOL, 9, smooth=False)


@foe("hive", "striker", "swarmer", "Mending Drone", 48, "Its queen is wax now. It still brings her things.")
def f(p, a):
    p.oval(-9, 1, 8, 4.6, GOL, 3)
    for x in (-13, -9, -5):
        p.line([(x, -4), (x, 5)], "6c4028", 1)
    b = a.sway(0, 3)
    p.plate([(2, -3), (-3, -14 - b), (-11, -15), (-7, -4)], WIN, 7, smooth=True, puff=0.3)
    p.plate([(2, 3), (0, 11 + b), (-6, 9), (-4, 3)], WIN, 7, smooth=True, puff=0.3)
    p.oval(1, 0, 5, 4.6, FUZ, 9)
    p.oval(7, 0, 3.6, 4, DRK, 9)
    p.tube([(-16, 1), (-22, 2)], [1.4, 0.6], DRK, 3, smooth=False)


@foe("hive", "heavy", "waxer", "The Capper", 80, "Seals what it finds. It has found the doors.")
def f(p, a):
    feet(p, a, (10, 3, -5), 11, 9, 2, DRK, 3)
    p.oval(-9, 0, 16, 14, DRK, 3, high=0.8)
    for k in range(9):
        x, y = -18 + (k % 3) * 8 + (k // 3 % 2) * 4, -8 + (k // 3) * 7
        p.plate([on(t * math.tau / 6, 4.4, x, y) for t in range(6)], WAX, 15 + (k * 5 % 4), 1.2)
    p.oval(9, 0, 8, 9, FUZ, 9)
    p.oval(18, 0, 6, 7, DRK, 10)
    p.plate([(20, -11), (33, -9), (33, 8), (20, 8)], Mat("iron", "c8a050"), 14, 1.4)
    p.plate([(27, -10), (35, -6), (35, 5), (28, 7)], WAX, 16, 1.6, True)


# ---- thunder
COP, STE, CER, CLD, SPA = Mat("iron", "cc7c50", "4c9484", 0.3, 4), Mat("iron", "7c88a8", "54486c", 0.26, 5), Mat("wax", "e0dcd0"), Mat("fur", "8490b8", "586088", 0.3, 4), Lit("fff48c")


@foe("thunder", "crowd", "crawler", "Insulator Crab", 48, "Safe to touch. It has never been touched.")
def f(p, a):
    feet(p, a, (5, -1, -7), 6, 6, 1.3, STE)
    p.oval(-1, 0, 9, 9, CER, 3, high=0.4)
    p.oval(-1, 0, 6, 6, CER, None, high=0.5)
    p.oval(-1, 0, 2.6, 2.6, COP, None, high=0.8)
    p.oval(9, 1, 3.6, 3, STE, 4)


@foe("thunder", "ranged", "rodman", "Skyburnt Lineman", 72, "Puts up poles. The sky takes them down.")
def f(p, a):
    feet(p, a, (-1,), 6, 5, 3, STE, 4)
    p.plate([(5, -9), (-9, -10), (-13, 0), (-8, 10), (5, 9)], Mat("cloth", "5c6088"), 3, smooth=True, puff=0.8)
    for y in (-7, -3, 1):
        p.tube([(-26, y - 2), (4, y)], 1.2, COP, 9, smooth=False)
    p.line([(-12, -9), (-12, 3)], "ecdcb4", 2)
    p.tube([(4, 9), (13, 14), (20, 11)], [3, 2.6, 2], Mat("cloth", "5c6088"), 7)
    p.tube([(14, 12), (33, 9)], 1.3, COP, 10, smooth=False)
    p.oval(3, 1, 6.6, 6.4, Mat("wax", "d8b83c"), 13, high=0.8)
    p.seam([(9, 1), (-3, 1)])


@foe("thunder", "striker", "arcer", "Loose End", 64, "Looks for the other end of the wire.")
def f(p, a):
    p.tube([(-4, 0), (-14, 5), (-20, -3), (-29, 1 + a.sway(0, 4))], [3, 2.4, 2, 1.4], Mat("chitin", "3c4060"), 2)
    for x, s, i in ((4, -1, 0), (4, 1, 0.5)):
        leg(p, (x, s * 4), s * 1.0, 7, 9 + a.sway(i, 3), -s * 1.2, 1.8, STE, z=1)
    p.tube([(8, 0), (-6, 0)], [6.4, 5], Mat("chitin", "3c4060"), 5, smooth=False)
    for x in (-3, 1, 5):
        p.line([(x, -6), (x, 6)], "cc7c50", 1)
    for i, y in enumerate((-6, -2, 3)):
        p.tube([(10, y * 0.4), (17, y), (23, y * 1.6)], [1.4, 1.2, 0.8], COP, 8)
    p.lamp(10, 0, 1.6, SPA)


@foe("thunder", "heavy", "thunderhead", "Storm Ewe", 84, "The flock went up one evening and only this came down.")
def f(p, a):
    for x, s, i in ((14, -1, 0), (10, 1, 0.5), (-14, 1, 0)):
        p.tube([(x, s * 8), (x + a.sway(i, 3), s * 18)], [2, 1.6], Mat("plain", "3c3c5c"), 0, smooth=False)
    for x, y, r in ((-16, -7, 9), (-18, 6, 8), (-6, -13, 9), (-4, 11, 10), (8, -9, 8), (9, 8, 7), (-4, 0, 13)):
        p.oval(x, y, r, r * 0.9, CLD, 3 + r * 0.4, high=0.8)
    p.oval(20, -1, 7, 5, Mat("hide", "4c4868"), 9)
    p.tube([(18, -5), (13, -13), (21, -16)], [2, 1.7, 0.8], COP, 13)
    p.tube([(18, 4), (15, 9)], [1.8, 1], COP, 13, smooth=False)
    p.line([(-14, 2), (-9, 5), (-11, 8), (-5, 11)], SPA)


# ---- marrow
BOA, OLD, GRI, SIN = Mat("bone", "ecdcb8", "b08c68", 0.24, 4), Mat("bone", "c4ac84", "8c6850", 0.3, 4), Mat("flesh", "c46c6c"), Mat("flesh", "8c4450")


@foe("marrow", "crowd", "crawler", "Milk Tooth", 48, "Fell out and kept going.")
def f(p, a):
    for i, s in enumerate((-1, 1)):
        p.tube([(-4, s * 3), (-12 + a.sway(i * 0.5, 3), s * 7)], [3.4, 1.2], OLD, 1, smooth=False)
        p.tube([(3, s * 4), (7 - a.sway(i * 0.5, 3), s * 10)], [2.4, 1], OLD, 1, smooth=False)
    p.plate([(9, -5), (1, -8), (-7, -5), (-7, 5), (0, 8), (9, 6), (6, 0)], BOA, 3, smooth=True, puff=0.9)
    p.pit([(1, 1), (4, 2), (3, 5), (0, 4)], True, -0.7)


@foe("marrow", "ranged", "caster", "The Knuckler", 60, "Throws its own fingers. They are growing back slower now.")
def f(p, a):
    p.tube([(-4, 0), (-14, 2), (-22, -2 + a.sway(0, 2))], [6, 4, 1.4], SIN, 1)
    for i in range(4):
        p.tube([(-1 - i * 3.4, 0), (-3 - i * 3.4, -9 + i), (2 - i * 3.4, -11 + i)], [1.6, 1.4, 0.8], BOA, 4)
        p.tube([(-1 - i * 3.4, 0), (-3 - i * 3.4, 8 - i)], [1.6, 1], BOA, 4)
    p.tube([(3, 6), (11, 10)], [3, 3], GRI, 5, smooth=False)
    hand(p, (11, 10), -0.15, 12, BOA, 3)
    p.tube([(3, -6), (9, -9)], [2.6, 2], GRI, 5, smooth=False)
    p.oval(5, 0, 6, 5.4, BOA, 10, high=0.9)
    p.pit([(8, -4), (10, -1), (7, -1)])
    p.pit([(8, 1), (10, 2), (7, 4)])


@foe("marrow", "striker", "leech", "Marrow Lamprey", 52, "Goes straight for the long bones.")
def f(p, a):
    p.tube([(9, 0), (0, a.sway(0, 5)), (-10, a.sway(0.25, 5)), (-22, a.sway(0.5, 5))], [5.4, 5.6, 4, 1], SIN, 2)
    p.tube([(-2, a.sway(0, 5)), (-10, a.sway(0.25, 5)), (-17, a.sway(0.4, 5))], [1.2, 1.2, 0.8], GRI, 9)
    p.oval(10, 0, 5.6, 6.4, GRI, 6, high=0.5)
    p.oval(11.5, 0, 3.4, 4.2, Mat("plain", "2c1420"), None, high=0.1)
    for k in range(6):
        p.rivets([on(k * math.tau / 6, 3.6, 11.5, 0)], "f4e8c8")


@foe("marrow", "heavy", "raiser", "Grave Porter", 84, "Carries the fallen back to their places. Any place will do.")
def f(p, a):
    feet(p, a, (2,), 9, 8, 4, OLD, 5)
    p.plate([(9, -13), (-8, -14), (-14, 0), (-7, 13), (9, 11)], Mat("cloth", "8c7c68", "6c4448", 0.3, 5), 3, smooth=True, puff=0.8)
    for i, (y, t) in enumerate(((-9, 0.15), (-1, -0.1), (7, 0.08))):
        p.move(-13, y, t)
        p.tube([(-13, 0), (11, 0)], 2, BOA, 11 + i, smooth=False)
        for x, r in ((-14, 2), (-12, -2), (12, 2), (11, -2)):
            p.oval(x, r, 2.8, 2.6, BOA, 12 + i)
        p.move()
    p.tube([(7, 11), (19, 15), (27, 9)], [4.6, 4, 3], GRI, 8)
    p.tube([(7, -11), (16, -14)], [4, 3], GRI, 8, smooth=False)
    p.oval(7, 0, 7.4, 6.6, BOA, 17)
    p.pit([(11, -4), (14, -1), (10, -1)])
    p.pit([(11, 1), (14, 2), (10, 4)])


# ---- orrery
BRA, STL, ENA, OAK = Mat("iron", "d0a04c", "6c7c5c", 0.26, 4), Mat("iron", "a8b4b8", "7c5c48", 0.24, 4), Mat("wax", "f4eedc"), Mat("wood", "7c5038")


def cog(p, x, y, r, n, mat, z, t=0.0):
    p.plate([on(t + i * math.pi / n, r if i % 2 else r * 0.78, x, y) for i in range(n * 2)], mat, z, 1)


@foe("orrery", "crowd", "crawler", "Mainspring Beetle", 48, "The key turns. Nobody is turning it.")
def f(p, a):
    feet(p, a, (6, 0, -6), 5, 6, 1.1, STL)
    p.oval(-1, 0, 10, 7, BRA, 3, high=0.8)
    p.seam([(8, 0), (-10, 0)])
    p.tube([(-9, 0), (-15, 0)], 1.4, STL, 5, smooth=False)
    b = a.sway(0, 5)
    p.tube([(-15, -b - 1), (-15, b + 1)], 2.4, STL, 5, smooth=False)
    p.oval(9, 0, 3.4, 3.4, STL, 5)


@foe("orrery", "ranged", "gunner", "Cuckoo Gun", 60, "On the hour, a bird. In between, warnings.")
def f(p, a):
    feet(p, a, (4, -7), 8, 6, 1.7, BRA, 3)
    p.plate([(9, -9), (-11, -9), (-16, 0), (-11, 9), (9, 9)], OAK, 3, 2)
    p.plate([(11, -11), (-3, -12), (-3, 0), (11, 0)], Mat("wood", "5c7c50"), 7, 3)
    p.plate([(11, 11), (-3, 12), (-3, 0), (11, 0)], Mat("wood", "4c6c48"), 7, 3)
    p.tube([(6, 0), (18, 0)], 1.4, STL, 11, smooth=False)
    p.oval(20, 0, 4, 3.4, Mat("wood", "c87c3c"), 12)
    p.tube([(23, 0), (27, 1)], [1.4, 0.6], BRA, 13, smooth=False)


@foe("orrery", "striker", "ticker", "Morning Call", 56, "Set for a morning that has not come yet.")
def f(p, a):
    for i, s in ((0, -1), (0.5, 1)):
        p.tube([(-2, s * 6), (a.sway(i, 6), s * 13), (4 + a.sway(i, 6), s * 14)], [2, 1.7, 2], STL, 0, smooth=False)
    p.oval(0, 0, 11, 11, Mat("iron", "4c8c84", "7c5c48", 0.3, 4), 3, high=0.5)
    p.oval(0, 0, 8, 8, ENA, None, high=0.1)
    p.line([(0, 0), (6, -2)], "2c2430")
    p.line([(0, 0), (-1, 4)], "2c2430")
    for t in range(4):
        p.rivets([on(t * math.pi / 2, 6)], "7c5038")
    p.oval(-10, -7, 4.6, 4.6, BRA, 7, high=0.8)
    p.oval(-11, 6, 4.6, 4.6, BRA, 7, high=0.8)


@foe("orrery", "heavy", "pendulum", "Overwound Pendulum", 92, "Has two seconds, and uses both.")
def f(p, a):
    feet(p, a, (7, -8), 9, 7, 2.4, BRA, 3)
    p.plate([(12, -8), (6, -12), (-12, -11), (-14, 10), (6, 11), (12, 6)], OAK, 3, 2.4)
    cog(p, -5, -4, 8, 9, BRA, 9, a.t * 0.7)
    cog(p, -4, 7, 5, 7, STL, 11, -a.t)
    p.move(4, 0, 0.7 - a.w * 1.3 - a.s * 2 + a.sway(0, 0.2))
    p.tube([(0, 0), (30, 0)], 1.5, STL, 14, smooth=False)
    p.oval(33, 0, 8, 8, BRA, 15, high=0.4)
    p.oval(33, 0, 4.6, 4.6, BRA, None, high=0.4)
    p.move()
    p.oval(4, 0, 4, 4, STL, 16)


# ---- archive
PAG, LEA, INK, CLT = Mat("paper", "f0e6cc"), Mat("hide", "8c4c40", "5c3438", 0.24, 4), Mat("chitin", "2c2c44"), Mat("cloth", "64587c")


@foe("archive", "crowd", "crawler", "Book Louse", 48, "Halfway through a history of itself.")
def f(p, a):
    feet(p, a, (6, 0, -6), 6, 5, 1.1, Mat("chitin", "9c8c70"))
    p.plate([(7, -7), (-9, -8), (-9, 7), (7, 8)], LEA, 3, 1)
    p.plate([(6, -6), (-8, -7), (-8, 6), (4, 7), (6, 3)], PAG, 5, 1)
    p.pit([(2, 1), (6, 1), (5, 5), (1, 4)], True, -0.6)
    p.oval(9, -1, 3.8, 3.4, Mat("chitin", "9c8c70"), 6)


@foe("archive", "ranged", "inker", "The Blotter", 60, "Knows one word and it is everywhere.")
def f(p, a):
    for i, s in ((0, -1), (0.5, 1)):
        p.tube([(-2, s * 6), (a.sway(i, 4), s * 13)], [2, 1.4], INK, 0, smooth=False)
    p.plate([(9, -8), (3, -12), (-12, -10), (-13, 8), (4, 11), (9, 7)], Mat("glass", "6c84a4"), 3, 2.4)
    p.oval(-2, 0, 7, 7, INK, None, high=0.2)
    p.tube([(4, 4), (14, 8), (22, 5)], [2.4, 2, 1.4], INK, 9)
    p.tube([(10, 12), (29, -2)], [1.2, 1.2], Mat("feather", "e8dcc0"), 12, smooth=False)
    p.tube([(-14, 4), (-20, 8), (-22, 4)], [2.6, 3, 1.4], INK, 1)


@foe("archive", "striker", "folder", "The Crease", 60, "Folded forty-two times. One more and it is through you.")
def f(p, a):
    p.plate([(21, 0), (-6, -15), (-1, 0)], PAG, 4, 1, tip=(0.2, -0.5))
    p.plate([(21, 0), (-1, 0), (-10, 12)], Mat("paper", "d4c8b0"), 4, 1, tip=(0.1, 0.5))
    p.plate([(-1, 0), (-6, -15), (-19, -5)], Mat("paper", "c0b49c"), 3, 1)
    p.plate([(-1, 0), (-19, -5), (-23, 6), (-10, 5)], PAG, 2, 1, tip=(-0.3, 0.1))
    p.seam([(20, 0), (-1, 0)])
    p.line([(4, -5), (-3, -9)], "9c3c44", 1)


@foe("archive", "heavy", "warder", "Drawer Keeper", 80, "Everything is filed under M.")
def f(p, a):
    feet(p, a, (6, -10), 13, 6, 3.4, Mat("wood", "5c4030"), 4)
    p.plate([(12, -15), (-16, -15), (-16, 14), (12, 14)], Mat("wood", "8c6040"), 3, 2.4)
    p.seam([(-14, 0), (11, 0)])
    for y, l in ((-8, 13), (7, 6)):
        p.plate([(11, y - 6), (13 + l, y - 6), (13 + l, y + 6), (11, y + 6)], Mat("wood", "a87448"), 5, 1.4)
        p.plate([(12, y - 4), (10 + l, y - 4), (10 + l, y + 4), (12, y + 4)], PAG, 7, 0.6, grain=1.57)
        p.rivets([(12 + l, y)], "e8b850")
    p.plate([(-2, -9), (-14, -8), (-13, 4), (-1, 5)], LEA, 9, 1.2)
    p.plate([(0, -4), (-9, -7), (-13, 2), (-3, 6)], PAG, 12, 0.8)


# ---- glass
LEAD, WHI, SAN = Mat("iron", "5c6480", "3c4460", 0.24, 4), Mat("glass", "d8ecf4"), Mat("cloth", "c8b8a8")
PANE = [Mat("glass", h) for h in ("e8889c", "7cb8e8", "f0c86c", "84d0a8", "b08ce0")]


@foe("glass", "crowd", "crawler", "Shard Hopper", 48, "Part of a sheep, from a window about sheep.")
def f(p, a):
    for i, s in ((0, -1), (0.5, 1)):
        leg(p, (-3, s * 4), s * 2.2, 6, 9 + a.sway(i, 2), -s * 1.5, 1.2, LEAD, z=0)
        p.tube([(5, s * 3), (9, s * 9)], [1.1, 0.7], LEAD, 0, smooth=False)
    p.plate([(9, -1), (1, -8), (-8, -2), (-1, 1)], WHI, 4, 1.4)
    p.plate([(9, -1), (-1, 1), (-10, 0), (-6, 7), (3, 7)], PANE[1], 4, 1.4)
    p.line([(9, -1), (-1, 1), (-9, -1)], "4c5470")


@foe("glass", "ranged", "mirage", "Clouded Glimmer", 64, "One of these is leaning on the light.")
def f(p, a):
    for x, y, m in ((-12, -13, Mat("glass", "7888a4")), (-14, 13, Mat("glass", "8c7ca0")), (0, 0, SAN)):
        p.plate([(x + 6, y - 5), (x - 8, y - 6), (x - 13, y + 1), (x - 7, y + 6), (x + 6, y + 5)], m, 3 if m is not SAN else 6, smooth=True, puff=0.6)
        p.oval(x + 4, y, 4.8, 4.6, m, 9 if m is not SAN else 13, high=0.8)
    p.tube([(4, 6), (14, 6)], [2.2, 1.6], SAN, 9, smooth=False)
    p.plate([(14, 0), (22, 2), (23, 10), (15, 11)], WHI, 11, 1.4)


@foe("glass", "striker", "shatterer", "Stained Breaker", 64, "Leaves pieces behind on purpose, to find the way back.")
def f(p, a):
    for x, s, i in ((7, -1, 0), (7, 1, 0.5), (-9, -1, 0.5), (-9, 1, 0)):
        leg(p, (x, s * 4), s * 0.7, 6, 9 + a.sway(i, 3), -s * 1.0, 1.5, LEAD, z=0)
    p.plate([(17, -1), (6, -7), (-4, -4), (1, 3)], PANE[0], 5, 1.6)
    p.plate([(17, -1), (1, 3), (6, 8)], PANE[2], 5, 1.4)
    p.plate([(1, 3), (-4, -4), (-16, -7), (-13, 4)], PANE[4], 4, 1.6)
    p.plate([(-13, 0), (-26, -8), (-22, 3)], PANE[1], 3, 1.2)
    p.line([(16, -1), (1, 3), (-4, -4)], "4c5470")
    p.line([(1, 3), (-13, 3)], "4c5470")


@foe("glass", "heavy", "refractor", "Pane Carrier", 84, "Delivering a window. Nobody has signed for it.")
def f(p, a):
    feet(p, a, (-4,), 9, 7, 4, LEAD, 5)
    p.plate([(4, -11), (-11, -12), (-17, 0), (-10, 12), (4, 10)], SAN, 3, smooth=True, puff=0.8)
    for s in (-1, 1):
        p.tube([(0, s * 11), (11, s * 13), (16, s * 9)], [4.4, 3.6, 3], SAN, 7)
    p.oval(-1, 1, 7, 7, LEAD, 12, high=0.8)
    p.plate([(14, -25), (21, -26), (22, 20), (15, 21)], LEAD, 13, 1)
    for i, (y0, y1) in enumerate(((-23, -13), (-12, -3), (-2, 8), (9, 18))):
        p.plate([(15.5, y0), (20.5, y0), (20.5, y1), (15.5, y1)], PANE[(i * 2 + 1) % 5], 15, 1)
    p.line([(20, -22), (20, 18)], 0.4)


# ---- nadir
NIG, FOL, BAS, ASH = Mat("cloth", "3c3c5c", "2c2c48", 0.3, 5), Mat("cloth", "4c4874"), Mat("stone", "64647c", "3c3c58", 0.3, 5), Mat("plain", "c8c0c8")


@foe("nadir", "crowd", "crawler", "Wick Moth", 48, "There used to be a lamp. It comes to wherever the lamp was.")
def f(p, a):
    b = a.sway(0, 3)
    p.plate([(5, -2), (1, -14 - b), (-9, -13), (-11, -3)], NIG, 3, smooth=True, puff=0.4)
    p.plate([(5, 2), (3, 10 + b), (-4, 11), (-9, 3)], FOL, 3, smooth=True, puff=0.4)
    p.tube([(6, 0), (-10, 0)], [3.4, 2.2], Mat("fur", "7c7488"), 6, smooth=False)
    for s in (-1, 1):
        p.tube([(8, s), (13, s * 5)], [0.9, 0.7], ASH, 6, smooth=False)


@foe("nadir", "ranged", "lampeater", "The Snuffer", 64, "Puts them out so they will last.")
def f(p, a):
    p.plate([(5, -8), (-9, -10), (-21, -2 + a.sway(0, 2)), (-15, 9), (4, 9)], NIG, 3, smooth=True, puff=0.8)
    p.tube([(3, 8), (11, 10)], [3, 2.2], NIG, 7, smooth=False)
    p.tube([(-3, 14), (24, 5)], 1.2, Mat("iron", "a88c54"), 9, smooth=False)
    p.plate([(23, 1), (32, 0), (32, 7), (24, 9)], Mat("iron", "c8a458"), 11, 2)
    p.oval(3, 0, 6, 6, FOL, 12, high=0.9)
    p.pit([(6, -4), (9, 0), (6, 4)])
    for x, y in ((-6, -5), (-10, 1), (-6, 5)):
        p.oval(x, y, 2.4, 2.4, Mat("wax", "a89ca0"), 12, high=0.9)


@foe("nadir", "striker", "shade", "The Hush", 64, "The dark under a door, with the door taken away.")
def f(p, a):
    p.plate([(20, 0), (9, -7), (-4, -5), (-14, -12), (-13, -3), (-27, -2 + a.sway(0, 3)), (-15, 4), (-19, 11), (-3, 7), (9, 6)], Mat("cloth", "302e4c"), 3, smooth=True, puff=0.5)
    p.tube([(8, 5), (17, 11), (25, 8)], [2.4, 1.8, 0.8], FOL, 5)
    p.tube([(8, -5), (15, -12), (24, -12)], [2.4, 1.8, 0.8], FOL, 5)
    p.oval(11, 0, 5.4, 4.6, FOL, 9)
    p.rivets([(14, -2), (14, 2)], "d8d0e0")


@foe("nadir", "heavy", "anchorite", "Sunless Drag", 88, "Holds the world where it is, so it cannot get any darker.")
def f(p, a):
    feet(p, a, (6,), 10, 7, 4.4, BAS, 5)
    p.plate([(12, -12), (-6, -15), (-15, -2), (-9, 13), (11, 11)], NIG, 3, smooth=True, puff=0.8)
    chain(p, [(-4, 9), (-14, 16), (-24, 12)], Mat("iron", "7c7488"), 1.7)
    p.move(-25, 6, 0.3)
    p.tube([(12, 0), (-8, 0)], 2.6, BAS, 6, smooth=False)
    p.tube([(-1, -13), (-9, -8), (-10, 0), (-9, 8), (-1, 13)], [1.2, 2.6, 3, 2.6, 1.2], BAS, 7)
    p.move()
    p.tube([(8, -12), (20, -15), (26, -9)], [4.6, 4, 3], BAS, 8)
    p.tube([(8, 11), (17, 12)], [4.6, 3.6], BAS, 8, smooth=False)
    p.oval(9, 0, 7.6, 7, FOL, 13, high=0.8)
    p.pit([(13, -4), (16, 0), (13, 4)])


# ---- marked ones: an elite wears something, it does not glow
def _badge(kind, p, a):
    if kind == "swift":
        for y in (-5, 5):
            p.tube([(-8, y), (-24, y * 1.6 + a.sway(0, 3)), (-34, y * 1.2)], [2, 1.8, 0.7], Mat("cloth", "9be7f2"), 13)
    elif kind == "armored":
        for x, y, t in ((8, -7, -0.4), (-2, 6, 0.3), (-9, -5, 0.1)):
            p.move(x, y, t)
            p.plate([(6, -5), (-6, -5), (-7, 4), (5, 6)], Mat("iron", "c6d2dc", "8a5a44", 0.2, 4), 13, 1.6)
            p.rivets([(4, -3), (-4, 2)])
            p.move()
    elif kind == "volatile":
        for x, y in ((-9, -6), (-12, 2), (-7, 8)):
            p.tube([(x - 5, y), (x + 5, y)], 2.6, Mat("wax", "d8703c"), 13, smooth=False)
        p.lamp(-3, -5, 1.6, Lit("ff8a4c"))
    elif kind == "rallying":
        p.tube([(-4, 0), (-18, -8)], 1.4, Mat("wood", "8c6440"), 14, smooth=False)
        p.plate([(-6, -2), (-19, -10), (-33, 0 + a.sway(0, 3)), (-25, 4), (-28, 11), (-14, 8)], Mat("cloth", "a86cd0"), 15, 1, True, puff=0.3)


ELITE = {"swift": "Streamers tied on, always behind it", "armored": "Plates bolted over its own hide", "volatile": "Fuel strapped to its back, the fuse lit", "rallying": "Carries a banner"}


def draw(job):
    """key: (planet, role[, elite][, pose][, direction])"""
    planet, role, mark, how = (tuple(job) + ("", ""))[:4]
    for f in look.FILES:
        importlib.import_module(f)
    b = FOES[planet, role]
    of = next(v for v in roster.ALL.values() if v["key"].startswith(planet + "/"))
    p = Fig(b["size"] + (30 if mark else 0), (int(how[1:]) if how.startswith("d") else 2) * math.pi / 4, of["shade"], of["sun"])
    a = Pose(t=0.12, w=float("w" in how), s=float("s" in how))
    b["draw"](p, a)
    if mark:
        _badge(mark, p, a)
    return p.render()


PLANETS = "ruins rime dunes city bloom ember tide rift steppe hive thunder marrow orrery archive glass nadir".split()
if __name__ == "__main__":
    want = sys.argv[3:] or PLANETS
    with Pool(12) as pool:
        ims = pool.map(draw, [(q, r) for q in want for r in ROLES])
    show(ims, sys.argv[1], 8, int(sys.argv[2]), cell_=(96, 92), back=(96, 92, 86))
