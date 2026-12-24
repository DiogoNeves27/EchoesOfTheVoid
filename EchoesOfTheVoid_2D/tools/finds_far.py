"""The stranger things to be found in a level, 48x48 each, seen from above."""
import math

import make_art as A
from make_art import ramp
from icons import BLOOD, GOLD, HOT, ICE, OAK, WHITE
from icons_far import LEAF, PINK, SEA, SKIN, Hand

NAMES = "parcel duel wager captive ally chime chime_lit tear grave thaw oasis terminal flower forge race gate strikes page bell honey".split()


def draw(name, p):
    h = Hand(p)
    STONE, GUN, DEEP, STEEL, VOID, CYAN, BONE = A.STONE, A.GUN, A.DEEP, A.STEEL, A.VOID, A.CYAN, A.BONE
    if name == "parcel":  # a corded box with a wax seal, on a folded blanket
        p.poly([(-17, -9), (13, -14), (18, 10), (-12, 15)], VOID, flat=True)
        h.box(-11, -9, 11, 9, OAK)
        h.box(-1.4, -9, 1.4, 9, BONE)
        h.box(-11, -1.4, 11, 1.4, BONE)
        p.oval(0, 0, 4, 4, BLOOD)
        p.oval(-0.6, -0.8, 1.4, 1.4, HOT, edge=False)
    elif name == "duel":  # two blades set crosswise in a round slab
        p.oval(0, 0, 17, 17, STONE, n=10)
        p.oval(0, 0, 12, 12, GUN, n=10)
        for k in (-1, 1):
            h.line([(k * -9, -12), (k * 7, 9)], 1.8, STEEL)
            h.line([(k * 3, 10), (k * 10, 5)], 1.4, GOLD)
            h.line([(k * 7, 8), (k * 10, 13)], 1.4, OAK)
        p.oval(0, -1.5, 2.6, 2.6, BLOOD)
    elif name == "wager":  # a gambler's cloth: dice, a cup, a few motes
        p.poly([(-18, -13), (18, -13), (20, 13), (-20, 13)], BLOOD, flat=True)
        for x0, y0, x1, y1 in ((-17, -11, 17, -11), (-18, 11, 18, 11)):
            h.line([(x0, y0), (x1, y1)], 0.7, GOLD)
        h.die(-6, 2, 4.4, 6)
        h.die(5, -3, 4.4, 1)
        p.oval(12, 5, 5, 5, OAK)
        p.oval(12, 5, 3, 3, DEEP, edge=False)
        for x, y in ((-13, -5), (-10, -8), (-14, -9)):
            p.oval(x, y, 2, 2, VOID)
    elif name == "captive":  # a round cage from above, somebody inside
        p.oval(0, 0, 18, 18, GUN, n=14)
        p.oval(0, 0, 14, 14, DEEP, n=14)
        p.oval(0, 1, 7, 9, ramp("4c7c8c", "7cb8c4", "284854"))
        p.oval(0, 0, 4.6, 4.6, SKIN)
        for i in range(4):
            a = i * math.pi / 4
            h.line([(math.cos(a) * -16, math.sin(a) * -16), (math.cos(a) * 16, math.sin(a) * 16)], 1.0, STEEL)
        p.oval(0, 0, 3, 3, GOLD)
    elif name == "ally":  # the one who was in it, facing right
        p.poly([(-10, -6), (-2, -8), (3, -5), (3, 5), (-2, 8), (-10, 6), (-7, 0)], ramp("4c7c8c", "7cb8c4", "284854"))
        for k in (-1, 1):
            p.limb((0, k * 6), (9, k * 4), 2.2, 1.6, ramp("4c7c8c", "7cb8c4", "284854"))
            p.oval(10, k * 3.8, 1.8, 1.8, SKIN)
        p.oval(0, 0, 5, 5, OAK)
        p.oval(1.6, 0, 3.4, 3.8, SKIN, edge=False)
        h.arc(9, 1, GOLD, -1.1, 1.1, 5)
    elif name.startswith("chime"):
        lit = name.endswith("lit")
        p.oval(0, 0, 13, 12, STONE, n=9)
        p.oval(0, 0, 9, 8, GUN, n=9)
        h.arc(5.4, 1.1, WHITE if lit else SEA, 0.4, 5.6)
        p.oval(0, 0, 2.2, 2.2, ICE if lit else DEEP)
        if lit:
            for i in range(8):
                h.spike(i * math.tau / 8, 14, 19, 1.1, ICE)
    elif name == "tear":  # a rip in the ground with light behind it
        p.poly([(-20, -3), (-9, -7), (-3, -4), (4, -9), (12, -4), (20, 2), (9, 6), (2, 4), (-6, 9), (-12, 3)], VOID)
        p.poly([(-14, -2), (-7, -4), (-2, -2), (4, -5), (10, -1), (14, 1), (7, 3), (1, 1), (-5, 5), (-9, 1)], ramp("d8b8ff", "ffffff", "8a5cf0"), edge=False)
        for x, y in ((-15, 8), (13, -11), (15, 9), (-12, -12)):
            p.poly([(x - 3, y), (x, y - 3), (x + 3, y), (x, y + 3)], STONE)
    elif name == "grave":  # a cairn, a blade standing in it, a scarf
        for i in range(9):
            a = i * math.tau / 9
            p.oval(math.cos(a) * 11, math.sin(a) * 8 + 5, 4.6, 4, STONE)
        p.oval(0, 5, 8, 6, GUN)
        p.poly([(-2, 6), (2, 6), (1.6, -13), (0, -18), (-1.6, -13)], STEEL)
        h.box(-6, 1, 6, 3.4, GOLD)
        p.poly([(2, 3), (13, 6), (17, 12), (10, 10), (2, 6)], BLOOD)
    elif name == "thaw":  # a figure under clear ice
        p.poly([(-13, -16), (5, -19), (16, -9), (17, 9), (6, 18), (-11, 16), (-18, 3)], ICE)
        p.oval(0, 1, 7, 10, ramp("6a88b4", "8cb0d8", "485c84"), edge=False)
        p.oval(0, -4, 4.4, 4.4, SKIN, edge=False)
        for a, b in (((-12, -12), (-3, -15)), ((8, -10), (13, -4)), ((-14, 5), (-9, 13))):
            h.line([a, b], 0.9, WHITE)
        p.poly([(6, 18), (17, 9), (20, 15), (12, 21)], ICE)
    elif name == "oasis":
        p.poly([(-20, -4), (-10, -14), (6, -15), (19, -6), (18, 8), (5, 15), (-11, 13)], ramp("d8b070", "f4d49c", "9c7844"))
        p.poly([(-15, -3), (-7, -10), (6, -11), (14, -4), (13, 6), (3, 10), (-9, 9)], SEA)
        p.poly([(-9, -3), (-4, -7), (5, -7), (8, -3), (0, -1)], ICE, edge=False)
        for x, y, t in ((-16, 8, 0.3), (15, -10, 2.0)):
            for k in range(5):
                h.spike(t + k * math.tau / 5, 0, 8, 1.8, LEAF, x, y)
    elif name == "terminal":  # a slanted street desk with a lit map on it
        p.poly([(-16, -12), (16, -12), (18, 12), (-18, 12)], GUN, flat=True)
        h.box(-13, -9, 13, 5, DEEP)
        for x0, y0, x1, y1 in ((-11, -6, 11, -6), (-11, 0, 4, 0), (-6, -8, -6, 4), (4, -8, 4, 4), (4, 2, 11, 2)):
            h.line([(x0, y0), (x1, y1)], 0.6, CYAN)
        p.oval(4, -6, 1.8, 1.8, HOT, edge=False)
        for x in (-10, -5, 0, 5, 10):
            h.box(x - 1.6, 7, x + 1.6, 9.6, STEEL)
    elif name == "flower":  # closed teeth around a pale heart
        for k in range(6):
            a = k * math.tau / 6
            p.poly([(math.cos(a) * 21, math.sin(a) * 21), (math.cos(a + 0.42) * 11, math.sin(a + 0.42) * 11), (math.cos(a - 0.42) * 11, math.sin(a - 0.42) * 11)], LEAF)
        for k in range(6):
            a = k * math.tau / 6 + 0.5
            p.poly([(math.cos(a) * 15, math.sin(a) * 15), (math.cos(a + 0.6) * 6, math.sin(a + 0.6) * 6), (math.cos(a - 0.6) * 6, math.sin(a - 0.6) * 6)], PINK)
        p.oval(0, 0, 6, 6, BONE)
        p.oval(0, 0, 3, 3, BLOOD, edge=False)
    elif name == "forge":  # a coal bed, an anvil and tongs
        p.oval(-7, 0, 13, 14, STONE, n=10)
        p.oval(-7, 0, 9, 10, HOT)
        for x, y in ((-10, -3), (-4, 2), (-9, 5), (-5, -6)):
            p.oval(x, y, 2.2, 2, GOLD, edge=False)
        p.poly([(7, -9), (17, -7), (17, 7), (7, 9), (9, 0)], STEEL)
        h.line([(-2, 14), (12, 12)], 1, GUN)
        h.line([(-2, 11), (12, 14)], 1, GUN)
    elif name == "race":  # a pennant post with streamers
        for k in range(4):
            y = -9 + k * 6
            p.poly([(0, y - 2.4), (18 - k * 2, y - 4 + k * 2), (20 - k * 2, y + k * 2), (0, y + 2.4)], (ICE, GOLD, SEA, BONE)[k])
        h.line([(0, -14), (0, 16)], 2, OAK)
        p.oval(0, -14, 3.4, 3.4, GOLD)
    elif name == "gate":
        for k in (-1, 1):
            p.oval(k * 17, 0, 4.4, 4.4, OAK)
            p.oval(k * 17, 0, 2.2, 2.2, GOLD)
            p.poly([(k * 17, -4), (k * 12, -14), (k * 21, -12)], SEA)
        h.line([(-13, 0), (13, 0)], 0.7, ICE)
    elif name == "strikes":  # an iron mast ringed with coils
        p.oval(0, 0, 15, 15, GUN, n=8)
        for r, c in ((11.5, GOLD), (8, STEEL)):
            h.arc(r, 1.2, c)
        p.oval(0, 0, 4, 4, ICE)
        p.poly([(2, -19), (-6, -4), (-1, -4), (-4, 6), (7, -8), (1, -8), (6, -18)], GOLD)
    elif name == "page":
        p.poly([(-7, -10), (6, -11), (9, 8), (4, 11), (-6, 10)], BONE)
        for y in (-6, -2, 2):
            h.line([(-4, y), (5, y - 0.6)], 0.6, VOID)
        p.poly([(9, 8), (4, 11), (4, 6)], OAK)
    elif name == "bell":  # a bronze bell lying in weed
        for a in (0.6, 2.6, 4.2, 5.4):
            h.spike(a, 8, 21, 2.4, LEAF)
        p.oval(0, 0, 15, 15, ramp("5c9484", "a4d4b4", "30584c"))
        h.arc(11, 1.2, GOLD)
        p.oval(0, 0, 6, 6, ramp("5c9484", "a4d4b4", "30584c"))
        h.box(-9, -1.6, 9, 1.6, OAK)
        p.oval(0, 0, 2.6, 2.6, GOLD)
    elif name == "honey":  # a wax bowl brimming over
        p.poly([(math.cos(k * math.pi / 3) * 18, math.sin(k * math.pi / 3) * 18) for k in range(6)], ramp("d89c3c", "f8d078", "8c5c20"))
        p.poly([(math.cos(k * math.pi / 3) * 13, math.sin(k * math.pi / 3) * 13) for k in range(6)], GOLD)
        p.oval(-3, -3, 4.4, 3, WHITE, edge=False)
        p.poly([(6, 11), (11, 9), (12, 18), (8, 20)], GOLD)
        h.bee(-10, 12, 0.9, 0.7)
