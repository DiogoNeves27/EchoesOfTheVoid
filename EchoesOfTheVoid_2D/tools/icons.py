"""Icons of the later weapons, disciplines, artifacts, heroes' signs and events, 24x24 each."""
import math

import make_art as A
from make_art import ramp, rgb

VENOM = ramp("7ab83c", "d0f078", "3c6828")
ICE = ramp("9cd4ec", "f0ffff", "4c86b0")
GOLD = ramp("f0b040", "ffeaa0", "a8642a")
OAK = ramp("8a5630", "c48a50", "542e28")
HOT = ramp("e8862c", "ffd27a", "9c4416")
WHITE = (rgb("d8fbff"), rgb("ffffff"), rgb("ffffff"))
BLOOD = ramp("a83c4c", "e87c80", "5c2034")
INK = (8, 9, 12, 255)

NAMES = ["rampart", "wake", "glyph", "legion", "rebound", "blight", "citadel", "comet", "seal", "host", "pinwheel", "plague",
         "riposte", "momentum", "overload", "harvest", "piercing", "cruelty",
         "glass", "ledger", "moons", "boots", "seed", "bell", "lantern", "ash", "hourglass", "knot", "scale", "stone",
         "mend", "train", "lock", "skull", "clock", "relic", "coin", "gate", "blood", "curse", "leave", "star",
         "beacon", "nest", "storm", "lord", "chest", "crown"]


def draw(name, p):
    def bar(x0, y0, x1, y1, r, **k):
        p.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], r, flat=True, **k)

    def ring(r, w, c, a0=0.0, a1=math.tau, x=0, y=0):
        n = 16
        for i in range(n):
            a, b = a0 + (a1 - a0) * i / n, a0 + (a1 - a0) * (i + 1) / n
            p.limb((x + math.cos(a) * r, y + math.sin(a) * r), (x + math.cos(b) * r, y + math.sin(b) * r), w, w, c, edge=False, shade=False)

    def spike(a, r0, r1, w, c, x=0, y=0):
        co, si = math.cos(a), math.sin(a)
        p.poly([(x + co * r1, y + si * r1), (x + co * r0 - si * w, y + si * r0 + co * w), (x + co * r0 + si * w, y + si * r0 - co * w)], c)

    def star(r, c, n=4, x=0, y=0, turn=0.0):
        for i in range(n):
            spike(turn + i * math.tau / n, r * 0.1, r, r * 0.3, c, x, y)
        p.oval(x, y, r * 0.3, r * 0.3, c, edge=False)

    def skull(x, y, s, c):
        p.oval(x, y - 1.5 * s, 6 * s, 5.4 * s, c)
        bar(x - 3 * s, y + 2 * s, x + 3 * s, y + 6 * s, c)
        for side in (-1, 1):
            p.oval(x + side * 2.4 * s, y - 0.8 * s, 1.5 * s, 1.7 * s, A.DEEP, edge=False)
        p.limb((x, y + 3 * s), (x, y + 6 * s), 0.5 * s, 0.5 * s, A.DEEP, edge=False)

    def shield(x, y, s, c, core):
        p.poly([(x - 7 * s, y - 8 * s), (x + 7 * s, y - 8 * s), (x + 7 * s, y + 1 * s), (x, y + 9 * s), (x - 7 * s, y + 1 * s)], c)
        p.poly([(x - 4 * s, y - 5 * s), (x + 4 * s, y - 5 * s), (x + 4 * s, y), (x, y + 5 * s), (x - 4 * s, y)], core)

    def drop(x, y, s, c):
        p.poly([(x, y - 9 * s), (x + 5 * s, y), (x + 4 * s, y + 4.5 * s), (x, y + 6.5 * s), (x - 4 * s, y + 4.5 * s), (x - 5 * s, y)], c)
        p.oval(x - 1.5 * s, y + 1.5 * s, 1.2 * s, 1.8 * s, WHITE, edge=False)

    if name == "rampart":
        ring(13, 1.9, A.AMBER, -0.85, 0.85, -7)
        ring(8.6, 0.9, GOLD, -0.8, 0.8, -7)
        p.oval(-6.5, 0, 3.2, 3.2, A.STEEL)
    elif name == "citadel":
        for i in range(4):
            ring(9.4, 2.0, A.AMBER, i * math.pi / 2 + 0.2, i * math.pi / 2 + 1.35)
        star(5, WHITE)
    elif name in ("wake", "comet"):
        for i in range(4):
            x = -8 + i * 5
            y = 8 - i * 4.8
            p.poly([(x - 3.6, y - 3.4), (x + 0.8, y - 1), (x + 4, y + 3.6), (x - 1, y + 1.4)], A.CYAN if name == "wake" else HOT)
        if name == "comet":
            star(5.5, GOLD, x=5, y=-5)
        else:
            p.oval(9, -9, 1.6, 1.6, WHITE, edge=False)
    elif name in ("glyph", "seal"):
        ring(9.6, 1.1, A.VOID)
        n = 3 if name == "glyph" else 4
        pts = [(math.cos(-math.pi / 2 + i * math.tau / n) * 8.4, math.sin(-math.pi / 2 + i * math.tau / n) * 8.4) for i in range(n)]
        for i in range(n):
            p.limb(pts[i], pts[(i + 1) % n], 0.9, 0.9, A.GLOW, edge=False)
        if n == 4:
            ring(5.6, 0.9, A.GLOW)
        p.oval(0, 0, 2.2, 2.2, WHITE, edge=False)
    elif name == "legion":
        skull(0, 0, 1.25, A.CYAN)
    elif name == "host":
        for x, y in ((-5.6, 3), (5.6, 3), (0, -4)):
            skull(x, y, 0.86, A.CYAN)
    elif name in ("rebound", "pinwheel"):
        for a, b in (((-11, 9), (-3, -9)), ((-3, -9), (4, 7))):
            p.limb(a, b, 0.7, 0.7, ICE, edge=False)
        star(6.6 if name == "rebound" else 8, ICE if name == "rebound" else GOLD, 4 if name == "rebound" else 6, 5, 2)
    elif name in ("blight", "plague"):
        if name == "blight":
            for i in (-1, 0, 1):
                p.limb((-8, 5 + i * 3), (7, -7 + i * 5), 1.5, 0.3, VENOM)
            drop(5, 5, 0.6, VENOM)
        else:
            for i in range(6):
                a = i * math.tau / 6
                p.oval(math.cos(a) * 6.5, math.sin(a) * 6.5, 3.6, 3.6, VENOM)
            skull(0, 0, 0.8, A.BONE)
    elif name == "riposte":
        shield(-2, 0, 0.85, A.GUN, A.STEEL)
        p.limb((-7, 8), (9, -9), 1.4, 0.6, A.AMBER)
    elif name == "momentum":
        for i, (y, x) in enumerate(((-6, -4), (0, -9), (6, -5))):
            p.limb((x, y), (3, y), 0.5, 1.1, A.CYAN, edge=False)
        p.poly([(1, -9), (11, 0), (1, 9), (4, 0)], A.CYAN)
    elif name == "overload":
        p.oval(0, 0, 8.5, 8.5, A.DEEP)
        for i in range(3):
            a = i * math.tau / 3 - 0.5
            p.limb((math.cos(a) * 2, math.sin(a) * 2), (math.cos(a + 0.4) * 10, math.sin(a + 0.4) * 10), 1.6, 0.6, A.GLOW, edge=False)
        p.oval(0, 0, 3, 3, WHITE, edge=False)
    elif name == "harvest":
        p.limb((-7, 10), (5, -8), 1.2, 1.2, OAK)
        ring(8.6, 1.9, A.STEEL, -2.9, -0.4, 0, 0)
    elif name == "piercing":
        for y in (-5, 5):
            ring(4.2, 1.2, A.GUN, x=0, y=y * 0.0 + y)
        p.limb((-11, 0), (6, 0), 1.2, 1.2, A.AMBER)
        p.poly([(12, 0), (5, 4), (5, -4)], GOLD)
    elif name == "cruelty":
        for i in (-1, 0, 1):
            p.limb((-5 + i * 5, -9), (-1 + i * 5, 9), 1.7, 0.3, A.GLOW)
    elif name == "glass":
        p.poly([(-9, 6), (-9, -6), (-4, 0), (0, -9), (4, 0), (9, -6), (9, 6)], ICE)
        p.limb((1, -3), (-2, 6), 0.6, 0.6, WHITE, edge=False)
    elif name == "ledger":
        bar(-7, -9, 7, 9, BLOOD)
        bar(-5, -9, -3.4, 9, GOLD, edge=False)
        drop(1.5, 1, 0.6, GOLD)
    elif name == "moons":
        for x, y, c in ((-4, 2, A.BONE), (5, -4, ICE)):
            p.oval(x, y, 5.4, 5.4, c)
            p.oval(x + 2.4, y - 1, 4, 4.2, A.DEEP, edge=False)
    elif name == "boots":
        p.poly([(-6, -10), (1, -10), (1, 1), (9, 4), (9, 8), (-6, 8)], OAK, flat=True)
        for x in (-5, 0, 5):
            p.limb((x, 9), (x + 1.4, 11), 1.5, 0.6, HOT, edge=False)
    elif name == "seed":
        p.oval(0, 1, 6.4, 8, A.DEEP)
        for a, b in (((2, -8), (-3, 0)), ((-3, 0), (3, 1)), ((3, 1), (-1, 9))):
            p.limb(a, b, 1.1, 0.9, A.CYAN, edge=False)
    elif name == "bell":
        p.poly([(-2, -9), (2, -9), (6, -2), (8, 6), (-8, 6), (-6, -2)], A.BRONZE)
        p.oval(0, 8, 2.4, 2.2, GOLD)
    elif name == "lantern":
        bar(-6, -6, 6, 8, A.GUN)
        bar(-4, -4, 4, 6, ICE, edge=False)
        ring(4, 0.9, A.STEEL, math.pi, math.tau, 0, -6)
        p.oval(0, 1, 2, 3, WHITE, edge=False)
    elif name == "ash":
        p.poly([(0, -3), (-10, -9), (-7, 1), (-2, 5), (0, 10), (2, 5), (7, 1), (10, -9)], HOT)
        p.oval(0, -4, 2.4, 2.8, GOLD)
    elif name == "hourglass":
        p.poly([(-6, -8), (6, -8), (0, 0)], ICE)
        p.poly([(-6, 8), (6, 8), (0, 0)], GOLD)
        for y in (-9, 9):
            p.limb((-7, y), (7, y), 1.4, 1.4, OAK)
    elif name == "knot":
        ring(5, 1.6, A.VOID, x=-3, y=-2)
        ring(5, 1.6, A.GLOW, x=3, y=-2)
        ring(5, 1.6, A.VOID, 0.2, math.pi - 0.2, 0, 3)
    elif name == "scale":
        p.limb((0, -9), (0, 8), 1.1, 1.1, A.BRONZE)
        p.limb((-8, -6), (8, -6), 1.0, 1.0, A.BRONZE)
        for x in (-7, 7):
            p.poly([(x - 4, 1), (x + 4, 1), (x + 2, 4), (x - 2, 4)], GOLD)
            p.limb((x, -6), (x, 1), 0.4, 0.4, A.STEEL, edge=False)
        p.limb((-4, 9), (4, 9), 1.4, 1.4, A.BRONZE)
    elif name == "stone":
        p.poly([(-5, -9), (5, -8), (8, 2), (3, 9), (-6, 8), (-8, -1)], A.STONE)
        ring(4, 0.9, A.CYAN)
        p.oval(0, 0, 1.4, 1.4, WHITE, edge=False)
    elif name == "mend":
        p.poly([(0, 9), (-9, 0), (-9, -5), (-5, -8), (0, -4), (5, -8), (9, -5), (9, 0)], A.AMBER)
        bar(-1.2, -3, 1.2, 4, WHITE, edge=False)
        bar(-3.5, -0.7, 3.5, 1.7, WHITE, edge=False)
    elif name == "train":
        for y, c in ((5, A.STEEL), (-3, A.AMBER)):
            p.poly([(0, y - 6), (9, y + 2), (9, y + 5), (0, y - 1), (-9, y + 5), (-9, y + 2)], c)
    elif name == "lock":
        ring(4.6, 1.5, A.STEEL, math.pi, math.tau, 0, -3)
        bar(-7, -2, 7, 9, A.BRONZE)
        p.oval(0, 2.4, 1.7, 1.7, A.DEEP, edge=False)
        p.limb((0, 3), (0, 6), 0.8, 0.8, A.DEEP, edge=False)
    elif name == "skull":
        skull(0, 0, 1.3, A.BONE)
    elif name == "clock":
        p.oval(0, 0, 9, 9, A.STEEL)
        p.oval(0, 0, 6.8, 6.8, A.DEEP, edge=False)
        p.limb((0, 0), (0, -5), 0.8, 0.8, WHITE, edge=False)
        p.limb((0, 0), (4, 2), 0.8, 0.8, A.AMBER, edge=False)
    elif name == "relic":
        p.poly([(0, -10), (7, -3), (4, 9), (-4, 9), (-7, -3)], GOLD)
        p.poly([(0, -6), (3.4, -2), (0, 6), (-3.4, -2)], A.CYAN)
    elif name == "coin":
        p.oval(0, 0, 8, 8, A.VOID)
        p.oval(0, 0, 5.4, 5.4, A.GLOW)
        star(4, WHITE)
    elif name == "gate":
        ring(8.6, 1.8, A.STEEL)
        ring(5.6, 1.4, A.CYAN, 0.4, 5.2)
        p.oval(0, 0, 2.6, 2.6, WHITE, edge=False)
    elif name == "blood":
        drop(0, 1, 1.15, BLOOD)
    elif name == "curse":
        skull(0, 1, 1.0, BLOOD)
        for side in (-1, 1):
            p.limb((side * 5, -5), (side * 9, -10), 1.8, 0.4, A.BONE)
    elif name == "leave":
        p.limb((-3, 0), (10, 0), 1.7, 1.7, A.STONE)
        p.poly([(-11, 0), (-3, -7), (-3, 7)], A.STONE)
    elif name == "beacon":
        p.poly([(-6, 10), (6, 10), (3, 1), (-3, 1)], A.STEEL)
        p.oval(0, -3, 4.6, 5.4, A.AMBER)
        p.oval(0, -4, 2, 2.6, WHITE, edge=False)
        ring(9.4, 0.9, GOLD, -2.6, -0.5, 0, -2)
    elif name == "nest":
        p.oval(0, 2, 9.4, 7.6, A.HIDE)
        for x, y in ((-4, 1), (3, -1), (1, 5)):
            p.oval(x, y, 2.8, 2.8, A.GLOW)
        for side in (-1, 1):
            p.limb((side * 6, -3), (side * 9, -9), 1.8, 0.5, A.CHITIN)
    elif name == "storm":
        for x, y, r in ((-5, -4, 4.6), (1, -6, 5.4), (6, -3, 4.2)):
            p.oval(x, y, r, r * 0.86, A.GUN)
        p.poly([(1, -2), (-5, 4), (-1, 4), (-3, 11), (5, 2), (1, 2), (4, -2)], GOLD)
    elif name == "lord":
        skull(0, 2, 1.0, A.BONE)
        p.poly([(-8, -4), (-8, -11), (-4, -7), (0, -12), (4, -7), (8, -11), (8, -4)], GOLD, flat=True)
    elif name == "chest":
        bar(-9, -6, 9, 8, OAK)
        bar(-10, -1, 10, 1, GOLD)
        p.oval(0, 1, 2.6, 3, A.CYAN)
    elif name == "crown":
        p.poly([(-10, 7), (-10, -7), (-5, -1), (0, -10), (5, -1), (10, -7), (10, 7)], GOLD, flat=True)
        for x in (-5, 0, 5):
            p.oval(x, 3, 1.6, 1.6, BLOOD, edge=False)
    else:  # star
        star(10, GOLD, 4)
        star(5, WHITE, 4, turn=0.785)


# ---- what waits in the worlds, 48x48 --------------------------------------------------------------------------------
THINGS = ["merchant", "altar", "altar_used", "spring", "spring_used", "cache", "fallen", "coin", "post", "beacon", "beacon_lit", "cache_open"]


def thing(name, p):
    STONE, GUN = A.STONE, A.GUN
    if name == "merchant":  # a traveller under a wide hat, a pack taller than they are behind them
        p.poly([(-20, -13), (-6, -14), (-5, 14), (-20, 13)], OAK, flat=True)
        for y in (-9, 0, 9):
            p.limb((-20, y), (-6, y), 1.2, 1.2, GOLD, edge=False)
        p.oval(-16, -13, 4, 4, A.VOID)
        p.oval(-14, 14, 3.6, 3.6, A.CYAN)
        p.oval(0, 0, 9, 13, ramp("5a3c78", "8e68b0", "342048"))
        for side in (-1, 1):
            p.limb((3, side * 10), (12, side * 7), 3, 2.2, ramp("5a3c78", "8e68b0", "342048"))
            p.oval(13, side * 6.6, 2.4, 2.4, ramp("d08c60", "f4bc8c", "8c5040"))
        p.oval(1.5, 0, 9.6, 9.6, OAK, n=22)
        p.oval(0.5, 0, 5, 5, ramp("a86a38", "e0a866", "6a3a2a"))
        p.limb((-3.6, -3), (-3.6, 3), 0.9, 0.9, GOLD, edge=False)
        p.oval(15, 6.4, 2.2, 2.2, GOLD)
    elif name.startswith("altar"):
        used = name.endswith("used")
        p.poly([(-17, -12), (17, -12), (17, 12), (-17, 12)], STONE, flat=True)
        p.poly([(-13, -8), (13, -8), (13, 8), (-13, 8)], GUN, flat=True)
        for x in (-17, 17):
            for y in (-12, 12):
                p.oval(x, y, 4, 4, GUN)
                p.oval(x, y, 1.8, 1.8, STONE if used else GOLD, edge=False)
        p.oval(0, 0, 7, 6, STONE)
        p.oval(0, 0, 4.6, 3.8, A.DEEP if used else BLOOD, edge=False)
        for side in (-1, 1):
            p.limb((side * 9, -5), (side * 9, 5), 0.9, 0.9, STONE if used else BLOOD, edge=False)
    elif name.startswith("spring"):
        used = name.endswith("used")
        for i in range(10):
            a = i * math.tau / 10
            p.oval(math.cos(a) * 17, math.sin(a) * 17, 5, 5, STONE)
        p.oval(0, 0, 14, 14, A.DEEP if used else A.CYAN)
        if not used:
            p.oval(0, 0, 9, 9, ramp("a8f4f4", "ffffff", "4fe0ea"), edge=False)
            p.oval(-2, -2, 3, 2.4, WHITE, edge=False)
        for a in (0.7, 3.5, 5.2):
            p.oval(math.cos(a) * 18, math.sin(a) * 18, 3, 2.4, A.MOSS)
    elif name.startswith("cache"):  # an iron-bound box half dug out; open, its lid lies back and light comes out
        LID = ramp("a86a38", "e0a866", "6a3a2a")
        for i in range(11):
            a = i * math.tau / 11
            p.oval(math.cos(a) * 15, math.sin(a) * 11 + 2, 3.8, 3.2, OAK, edge=False)
        p.poly([(-13, -4), (13, -4), (13, 10), (-13, 10)], OAK, flat=True)
        if name == "cache":
            p.poly([(-13, -9), (13, -9), (13, 2), (-13, 2)], LID, flat=True)
            for x in (-9, 6):
                p.poly([(x, -10), (x + 3, -10), (x + 3, 11), (x, 11)], GOLD, flat=True)
            p.poly([(-14, 0), (14, 0), (14, 2.4), (-14, 2.4)], GOLD, flat=True)
            p.oval(0, 1.5, 3.6, 4.0, GOLD)
            p.oval(0, 1.5, 1.7, 2.1, A.CYAN, edge=False)
        else:
            p.poly([(-14, -17), (14, -17), (13, -7), (-13, -7)], LID, flat=True)
            for x in (-9, 6):
                p.poly([(x, -17), (x + 3, -17), (x + 3, -7), (x, -7)], GOLD, flat=True)
            p.poly([(-11, -5), (11, -5), (11, 4), (-11, 4)], A.DEEP, flat=True)
            p.poly([(-14, 4), (14, 4), (14, 6.2), (-14, 6.2)], GOLD, flat=True)
    elif name == "fallen":  # a star in its crater
        p.oval(0, 0, 20, 20, GUN, n=14)
        p.oval(0, 0, 15, 15, A.DEEP, n=12)
        for i in range(6):
            a = i * math.tau / 6 + 0.3
            p.poly([(math.cos(a) * 13, math.sin(a) * 13), (math.cos(a + 0.5) * 5, math.sin(a + 0.5) * 5), (math.cos(a - 0.5) * 5, math.sin(a - 0.5) * 5)], GOLD)
        p.oval(0, 0, 6, 6, WHITE, edge=False)
    elif name == "coin":
        p.oval(0, 0, 5, 5, A.VOID)
        p.oval(0, 0, 3.2, 3.2, A.GLOW, edge=False)
        p.dot(-1, -2, (255, 255, 255, 255))
    elif name.startswith("beacon"):
        lit = name.endswith("lit")
        for i in range(3):
            a = i * math.tau / 3 + 0.5
            p.limb((0, 0), (math.cos(a) * 19, math.sin(a) * 19), 3.4, 2.2, GUN)
            p.oval(math.cos(a) * 18, math.sin(a) * 18, 3.4, 3.4, A.STEEL)
        p.oval(0, 0, 12, 12, A.STEEL, n=8)
        p.oval(0, 0, 8.4, 8.4, A.AMBER if lit else GUN)
        p.oval(0, 0, 4.4, 4.4, WHITE if lit else A.DEEP, edge=False)
    else:  # a post that marks a trial ring
        p.oval(0, 0, 6, 6, STONE, n=8)
        p.oval(0, 0, 3.4, 3.4, A.VOID)
        p.oval(0, 0, 1.4, 1.4, WHITE, edge=False)
