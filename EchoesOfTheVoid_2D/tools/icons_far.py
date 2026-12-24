"""Icons of the second half of the forge: weapons, evolutions, disciplines and artifacts, 24x24 each."""
import math

import make_art as A
from make_art import ramp, rgb
from icons import BLOOD, GOLD, HOT, ICE, OAK, VENOM, WHITE

STEEL, GUN, BONE, DEEP, VOID, GLOW, AMBER, CYAN, MOSS = A.STEEL, A.GUN, A.BONE, A.DEEP, A.VOID, A.GLOW, A.AMBER, A.CYAN, A.MOSS
SEA = ramp("3a9cb0", "a8f0ec", "1c5468")
LEAF = ramp("5c9c4c", "b0e07c", "2c5830")
SKIN = ramp("d08c60", "f4bc8c", "8c5040")
PINK = ramp("e8749c", "ffc4d8", "8c3458")

NAMES = """lash anvil mortar rimefan tether cinder outpost gong hornets sunder mirror railbow briar dice orb scythe
riptide moonfall barrage winter webwork pyre bastille reckoning swarmlord faultline gallery horizon wildwood jackpot maelstrom harvester
thorns stoneheart vigil kinship secondwind bounty quickdraw farsight wisdom fortune swiftdash wrath frostbite kindling gluttony closeness
compass mask hook chalice wick toss spurs thimble feather atlas tooth candle salve drum key hermit lens ring sandal oath
cadence edge breadth bane nature sinew layers medic balm lastlight slip footing wellspring purse sense eye student friends beacon2 kindled bounties prelude heirloom fresh
breaker posts stampede debt deluge cradle wildhunt bloodmoon
offbalance homestead runup stillwater
splinter warding barbed slowhand brand thirst livewire shotbreaker scorch tailwind gleaning lastword relay kingslayer aftershock twoedged""".split()


class Hand:
    """A few shapes the icons share."""

    def __init__(self, p):
        self.p = p

    def line(self, pts, w, c, w2=None, edge=False):
        for i in range(len(pts) - 1):
            a = w if w2 is None else w + (w2 - w) * i / (len(pts) - 1)
            b = w if w2 is None else w + (w2 - w) * (i + 1) / (len(pts) - 1)
            self.p.limb(pts[i], pts[i + 1], a, b, c, edge=edge, shade=False)

    def arc(self, r, w, c, a0=0.0, a1=math.tau, x=0, y=0, w2=None, n=14):
        self.line([(x + math.cos(a0 + (a1 - a0) * i / n) * r, y + math.sin(a0 + (a1 - a0) * i / n) * r) for i in range(n + 1)], w, c, w2)

    def box(self, x0, y0, x1, y1, c, **k):
        self.p.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], c, flat=True, **k)

    def spike(self, a, r0, r1, w, c, x=0, y=0):
        co, si = math.cos(a), math.sin(a)
        self.p.poly([(x + co * r1, y + si * r1), (x + co * r0 - si * w, y + si * r0 + co * w), (x + co * r0 + si * w, y + si * r0 - co * w)], c)

    def star(self, r, c, n=4, x=0, y=0, turn=-math.pi / 2, fat=0.3):
        for i in range(n):
            self.spike(turn + i * math.tau / n, r * 0.1, r, r * fat, c, x, y)
        self.p.oval(x, y, r * fat, r * fat, c, edge=False)

    def flame(self, x, y, s, c=HOT, core=GOLD):
        self.p.poly([(x, y - 9 * s), (x + 3 * s, y - 3 * s), (x + 6 * s, y - 4 * s), (x + 5.5 * s, y + 4 * s), (x, y + 8 * s), (x - 5.5 * s, y + 4 * s), (x - 5 * s, y - 2 * s), (x - 2 * s, y - 3 * s)], c)
        self.p.poly([(x, y - 2 * s), (x + 3 * s, y + 3 * s), (x, y + 7 * s), (x - 3 * s, y + 3 * s)], core, edge=False)

    def heart(self, x, y, s, c):
        self.p.poly([(x - 8 * s, y - 2 * s), (x + 8 * s, y - 2 * s), (x, y + 8 * s)], c)
        for k in (-1, 1):
            self.p.oval(x + k * 4 * s, y - 3 * s, 4.4 * s, 4.4 * s, c, edge=False)

    def die(self, x, y, s, n, c=BONE):
        self.box(x - s, y - s, x + s, y + s, c)
        spots = {1: [(0, 0)], 2: [(-1, -1), (1, 1)], 3: [(-1, -1), (0, 0), (1, 1)], 6: [(-1, -1), (-1, 0), (-1, 1), (1, -1), (1, 0), (1, 1)]}[n]
        for a, b in spots:
            self.p.oval(x + a * s * 0.52, y + b * s * 0.52, 0.8, 0.8, DEEP, edge=False)

    def bee(self, x, y, s, a=0.0, c=GOLD):
        co, si = math.cos(a), math.sin(a)
        for k in (-1, 1):
            self.p.oval(x - si * k * 3.4 * s, y + co * k * 3.4 * s, 2.6 * s, 2.6 * s, ICE, edge=False)
        self.p.limb((x - co * 4 * s, y - si * 4 * s), (x + co * 3 * s, y + si * 3 * s), 1.6 * s, 2.6 * s, c)
        self.p.limb((x - co * 1.4 * s + si * 2 * s, y - si * 1.4 * s - co * 2 * s), (x - co * 1.4 * s - si * 2 * s, y - si * 1.4 * s + co * 2 * s), 0.6 * s, 0.6 * s, DEEP, edge=False)

    def scythe(self, x, y, s, flip, c=STEEL):
        self.p.limb((x - 5 * s * flip, y + 10 * s), (x + 3 * s * flip, y - 8 * s), 1.1 * s, 1.1 * s, OAK)
        self.p.poly([(x + 5 * s * flip, y - 9 * s), (x - 3 * s * flip, y - 10 * s), (x - 10 * s * flip, y - 3 * s), (x - 3 * s * flip, y - 5.5 * s), (x + 3 * s * flip, y - 5 * s)], c)


def draw(name, p):
    h = Hand(p)
    if name in ("lash", "riptide"):
        c = SEA if name == "lash" else CYAN
        h.line([(-9, 9), (-4, 6), (-5, 0), (1, -2), (6, 2), (9, -3), (6, -9)], 1.9, c, 0.6)
        if name == "riptide":
            h.line([(-9, 9), (0, 9), (7, 9), (10, 4)], 1.6, SEA, 0.5)
            h.line([(-9, 9), (-10, 0), (-6, -7), (0, -9)], 1.6, SEA, 0.5)
        p.limb((-11, 11), (-6, 7), 2, 1.6, OAK)
        h.star(3.2, WHITE, x=6, y=-9)
    elif name == "anvil":
        for i in range(4):
            p.oval(-9 + i * 2.6, 9 - i * 2.6, 1.5, 1.5, STEEL)
        p.poly([(-3, -7), (10, -7), (8, -2), (5, -1), (5, 2), (9, 5), (-2, 5), (1, 2), (1, -1), (-5, -3)], GUN)
        p.limb((-2, -6), (9, -6), 0.7, 0.7, STEEL, edge=False)
    elif name == "moonfall":
        for x, y, r in ((-6, 5, 5), (5, -4, 6.5)):
            p.oval(x, y, r, r, BONE)
            p.oval(x + 1.6, y - 1.2, 1.5, 1.2, STEEL, edge=False)
            p.oval(x - 1.8, y + 1.4, 1.1, 1.0, STEEL, edge=False)
        h.arc(10.5, 0.7, GOLD, 0.2, 1.3)
        h.arc(10.5, 0.7, GOLD, 3.4, 4.5)
    elif name in ("mortar", "barrage"):
        p.limb((-7, 7), (1, -1), 4.4, 4.0, GUN)
        p.oval(1, -1, 3.6, 3.6, DEEP, edge=False)
        p.limb((-9, 10), (0, 10), 1.4, 1.4, STEEL)
        for i, (x, y) in enumerate([(7, -7)] if name == "mortar" else [(9, -2), (6, -8), (-2, -9)]):
            p.oval(x, y, 3.4 - i * 0.4, 3.4 - i * 0.4, HOT)
            p.dot(x - 1, y - 1, rgb("fff0b0"))
    elif name in ("rimefan", "winter"):
        if name == "rimefan":
            for a in (-0.75, -0.38, 0, 0.38, 0.75):
                h.spike(a, 3, 17 - abs(a) * 4, 1.9, ICE, -8, 0)
            p.oval(-8, 0, 2.6, 2.6, WHITE)
        else:
            for i in range(6):
                a = i * math.tau / 6
                p.limb((0, 0), (math.cos(a) * 10.5, math.sin(a) * 10.5), 1.1, 0.8, ICE, edge=False)
                for s in (-0.42, 0.42):
                    p.limb((math.cos(a) * 6, math.sin(a) * 6), (math.cos(a + s) * 9, math.sin(a + s) * 9), 0.7, 0.6, WHITE, edge=False)
            p.oval(0, 0, 2.4, 2.4, WHITE)
    elif name in ("tether", "webwork"):
        pts = [(-8, 6), (0, -8), (8, 5)] if name == "tether" else [(math.cos(i * math.tau / 6) * 10, math.sin(i * math.tau / 6) * 10) for i in range(6)]
        for i in range(len(pts)):
            h.line([pts[i], pts[(i + 1) % len(pts)]], 0.8, GLOW)
            if name == "webwork":
                h.line([pts[i], (0, 0)], 0.6, VOID)
        for x, y in pts:
            p.oval(x, y, 2.8 if name == "tether" else 2.0, 2.8 if name == "tether" else 2.0, VOID)
            p.dot(x, y, rgb("ffffff"))
        if name == "webwork":
            p.oval(0, 0, 2.6, 2.6, GLOW)
    elif name == "cinder":
        p.poly([(-10, 1), (4, -8), (11, 0), (4, 8)], HOT)
        p.poly([(-8, 0.6), (3, -4.6), (7, 0), (3, 4.6)], GOLD, edge=False)
        p.limb((-6, 0), (3, 0), 0.8, 1.6, WHITE, edge=False)
    elif name == "pyre":
        h.flame(-5, 2, 0.8)
        h.flame(6, 2, 0.8)
        h.flame(0, 0, 1.2)
    elif name in ("outpost", "bastille"):
        if name == "outpost":
            for x in (-7, 0, 7):
                p.limb((0, 1), (x, 10), 1.2, 0.9, GUN)
            p.oval(0, -1, 5, 5, STEEL)
            p.limb((1, -2), (10, -6), 1.9, 1.5, GUN)
            p.oval(-0.5, -1.5, 1.8, 1.8, AMBER, edge=False)
        else:
            h.box(-9, -3, 9, 10, STEEL)
            for x in (-9, -2.5, 4):
                h.box(x, -8, x + 5, -2, STEEL)
            h.box(-2.5, 3, 2.5, 10, DEEP)
            for x in (-6, 6):
                p.oval(x, 1.5, 1.6, 1.6, AMBER, edge=False)
    elif name in ("gong", "reckoning"):
        p.oval(0, 1, 9, 9, GOLD)
        h.arc(6, 0.7, HOT, y=1)
        p.oval(0, 1, 2.8, 2.8, HOT)
        if name == "gong":
            h.line([(-8, -10), (8, -10)], 1.1, OAK)
            h.line([(-5, -10), (-5, -6)], 0.5, BONE)
            h.line([(5, -10), (5, -6)], 0.5, BONE)
        else:
            for i in range(8):
                h.spike(i * math.tau / 8 + 0.39, 8, 12, 1.8, WHITE, 0, 1)
    elif name == "hornets":
        h.bee(-4, 5, 1.0, -0.6)
        h.bee(4, -4, 1.25, -0.6)
    elif name == "swarmlord":
        for x, y in ((-7, 6), (7, 6), (-7, -5), (7, -5)):
            h.bee(x, y, 0.72, -math.pi / 2)
        h.bee(0, 1, 1.5, -math.pi / 2, HOT)
        p.poly([(-4, -6), (-4, -11), (-1.5, -8), (0, -12), (1.5, -8), (4, -11), (4, -6)], GOLD)
    elif name in ("sunder", "faultline"):
        h.box(-10, -10, 10, 10, OAK)
        h.line([(-9, 9), (-4, 4), (-5, 0), (1, -2), (1, -6), (8, -10)], 2.2, DEEP, 1.3)
        h.line([(-9, 9), (-4, 4), (-5, 0), (1, -2), (1, -6), (8, -10)], 0.9, HOT, 0.5)
        if name == "faultline":
            h.line([(-5, 0), (-9, -5)], 1.3, HOT, 0.4)
            h.line([(1, -2), (6, 2), (9, 1)], 1.3, HOT, 0.4)
            h.line([(-4, 4), (3, 9)], 1.3, HOT, 0.4)
    elif name in ("mirror", "gallery"):
        for x, s in (((0, 1.0),) if name == "mirror" else ((-7, 0.72), (7, 0.72), (0, 1.0))):
            p.oval(x, -1, 6 * s, 9 * s, GOLD)
            p.oval(x, -1, 4.4 * s, 7.2 * s, ICE, edge=False)
            p.limb((x - 2 * s, 2), (x + 2 * s, -5), 0.6, 0.6, WHITE, edge=False)
            p.oval(x, 10 * s, 3 * s, 1.4, GOLD)
    elif name in ("railbow", "horizon"):
        if name == "railbow":
            h.arc(9, 1.5, GUN, -1.35, 1.35, -5)
            h.line([(-3, -9), (-8, 0), (-3, 9)], 0.5, ICE)
            p.limb((-9, 0), (7, 0), 1.0, 1.0, CYAN)
            p.poly([(12, 0), (6, 3.4), (6, -3.4)], WHITE)
        else:
            p.oval(0, 0, 7.5, 7.5, DEEP)
            h.arc(7.5, 1.0, GOLD)
            p.limb((-12, 0), (12, 0), 1.8, 1.8, WHITE, edge=False)
            h.line([(-12, -2.4), (12, -2.4)], 0.6, HOT)
            h.line([(-12, 2.4), (12, 2.4)], 0.6, HOT)
    elif name in ("briar", "wildwood"):
        h.line([(-9, 9), (-6, 2), (0, 2), (2, -4), (8, -9)], 1.8, LEAF, 0.7)
        for x, y, a in ((-7, 5, 3.6), (-3, 2, -1.6), (1, -1, 0.3), (4, -6, 3.8)):
            h.spike(a, 1, 6, 1.4, OAK, x, y)
        if name == "wildwood":
            h.line([(-9, 9), (0, 8), (8, 5)], 1.7, LEAF, 0.6)
            h.line([(-9, 9), (-10, -1), (-6, -9)], 1.7, LEAF, 0.6)
            for x, y in ((8, 4), (-6, -9), (8, -9)):
                p.oval(x, y, 2.6, 2.6, PINK)
    elif name in ("dice", "jackpot"):
        h.die(-4, 4, 5.4, 3)
        h.die(5, -4, 5.4, 3 if name == "jackpot" else 2, GOLD if name == "jackpot" else BLOOD)
        if name == "jackpot":
            h.die(6, 7, 4, 3)
            h.star(4, WHITE, x=-6, y=-7)
    elif name in ("orb", "maelstrom"):
        p.oval(0, 0, 6.6 if name == "orb" else 7.6, 6.6 if name == "orb" else 7.6, CYAN if name == "orb" else VOID)
        p.oval(-1.4, -1.4, 3, 3, WHITE, edge=False)
        for i in range(4 if name == "orb" else 3):
            a = i * math.tau / (4 if name == "orb" else 3) + 0.4
            if name == "orb":
                h.line([(math.cos(a) * 6, math.sin(a) * 6), (math.cos(a + 0.3) * 9, math.sin(a + 0.3) * 9), (math.cos(a) * 11.5, math.sin(a) * 11.5)], 0.7, ICE)
            else:
                h.arc(10, 1.5, GLOW, a, a + 1.5, w2=0.3)
    elif name in ("scythe", "harvester"):
        if name == "harvester":
            h.scythe(1, 1, 1, -1, GLOW)
        h.scythe(0, 1, 1.05, 1)
    # ---- disciplines
    elif name == "thorns":
        for i in range(8):
            h.spike(i * math.tau / 8, 4, 11.5, 2.2, LEAF)
        p.oval(0, 0, 5.2, 5.2, OAK)
    elif name == "stoneheart":
        h.heart(0, 0, 1.15, STEEL)
        h.line([(-2, -5), (1, -1), (-1, 2), (2, 6)], 0.6, DEEP)
    elif name == "vigil":
        p.poly([(-11, 0), (-4, -6), (4, -6), (11, 0), (4, 6), (-4, 6)], BONE)
        p.oval(0, 0, 4.4, 4.4, AMBER)
        p.oval(0, 0, 1.8, 1.8, DEEP, edge=False)
    elif name == "kinship":
        for x, y, c in ((-6, 3, CYAN), (6, 3, CYAN), (0, -2, AMBER)):
            p.oval(x, y + 5, 4.4, 3.6, c)
            p.oval(x, y - 1.5, 2.9, 2.9, c)
    elif name == "secondwind":
        for y, r in ((-5, 3.6), (4, 4.2)):
            h.line([(-11, y + r * 0.5), (3, y + r * 0.5)], 1.2, ICE, 1.2)
            h.arc(r, 1.2, ICE, math.pi / 2, -2.6, 3, y - r * 0.5, 0.4)
        h.line([(-9, 10), (-1, 10)], 0.8, WHITE)
    elif name == "bounty":
        p.poly([(-9, 1), (-4, -1), (3, 1), (10, -2), (6, 7), (-3, 9), (-9, 7)], SKIN)
        h.heart(1, -6, 0.62, BLOOD)
    elif name == "quickdraw":
        p.poly([(3, -11), (-6, 1), (-0.5, 1), (-3, 11), (7, -3), (1.4, -3)], GOLD)
    elif name == "farsight":
        p.limb((-9, 7), (-2, 1), 2.4, 2.8, OAK)
        p.limb((-2, 1), (6, -6), 3.2, 4, GUN)
        p.oval(7, -7, 3, 3, CYAN)
    elif name == "wisdom":
        p.poly([(-11, -6), (-4, -8), (3, -5), (11, -8), (11, 6), (3, 9), (-4, 6), (-11, 8)], BONE)
        h.line([(-8, 3), (-4, -1), (1, 2), (5, -3)], 0.6, BLOOD)
        h.line([(5, -5), (8, -1)], 0.7, BLOOD)
        h.line([(8, -5), (5, -1)], 0.7, BLOOD)
    elif name == "fortune":
        for i in range(4):
            a = i * math.tau / 4 + math.pi / 4
            p.oval(math.cos(a) * 5, math.sin(a) * 5 - 1, 4.2, 4.2, LEAF)
        h.line([(0, 0), (3, 11)], 0.8, LEAF)
        p.oval(0, -1, 1.4, 1.4, GOLD, edge=False)
    elif name == "swiftdash":
        for i, x in enumerate((-9, -2, 5)):
            p.poly([(x, -8), (x + 6, 0), (x, 8), (x + 1.6, 0)], (SEA, CYAN, WHITE)[i])
    elif name == "wrath":
        h.star(12, BLOOD, 8, fat=0.24)
        p.oval(0, 0, 4.6, 4.6, HOT)
        p.oval(0, 0, 2, 2, WHITE, edge=False)
    elif name == "frostbite":
        p.poly([(-8, -9), (8, -9), (5, 0), (1.5, 11), (-1, 2), (-4, 8), (-6, 0)], ICE)
        h.line([(-4, -7), (-3, 1)], 0.7, WHITE)
    elif name == "kindling":
        h.flame(0, -2, 0.9)
        p.limb((-9, 10), (8, 6), 1.5, 1.5, OAK)
        p.limb((-8, 6), (9, 10), 1.5, 1.5, OAK)
    elif name == "gluttony":
        p.oval(0, 0, 10, 9, BLOOD)
        p.oval(0, 0, 7, 5.6, DEEP, edge=False)
        for x in (-5, -1.7, 1.7, 5):
            p.poly([(x - 1.7, -6), (x + 1.7, -6), (x, -1)], BONE, edge=False)
            p.poly([(x - 1.7, 6), (x + 1.7, 6), (x, 1.4)], BONE, edge=False)
    elif name == "closeness":
        p.limb((-10, 5), (-2, 1), 3, 3.8, SKIN)
        p.limb((10, -5), (2, -1), 3, 3.8, GUN)
        h.star(5.4, WHITE, 6)
    # ---- artifacts
    elif name == "compass":
        p.oval(0, 0, 10, 10, GOLD)
        p.oval(0, 0, 7.4, 7.4, BONE, edge=False)
        p.poly([(5, -6), (1.6, 1.6), (-1.6, -1.6)], BLOOD, edge=False)
        p.poly([(-5, 6), (1.6, 1.6), (-1.6, -1.6)], GUN, edge=False)
    elif name == "mask":
        p.poly([(-8, -9), (8, -9), (9, 0), (4, 9), (0, 11), (-4, 9), (-9, 0)], BONE)
        for x in (-4, 4):
            p.poly([(x - 2.6, -2), (x, -4), (x + 2.6, -2), (x, -0.6)], DEEP, edge=False)
        h.line([(-3, 5), (3, 5)], 0.7, BLOOD)
    elif name == "hook":
        h.line([(3, -11), (3, 3)], 1.4, STEEL)
        h.arc(5, 1.4, STEEL, 0, math.pi, -2, 3)
        h.spike(-math.pi / 2, 0, 6, 2.2, STEEL, -7, 3)
        p.oval(3, -10, 2, 2, GOLD)
    elif name == "chalice":
        p.poly([(-8, -9), (8, -9), (5, 0), (1.5, 3), (-1.5, 3), (-5, 0)], GOLD)
        p.oval(0, -8.6, 6.6, 1.8, BLOOD, edge=False)
        h.box(-1.4, 2, 1.4, 8, GOLD)
        p.oval(0, 9, 5.5, 2, GOLD)
        h.line([(3, -7), (1, -3), (3, -1)], 0.6, DEEP)
    elif name == "wick":
        h.arc(5, 1.5, BONE, 0.4, 5.6, -2, 5)
        h.line([(2, 6), (2, -1)], 1.4, BONE)
        h.flame(2, -5, 0.62)
    elif name == "toss":
        p.oval(0, 0, 10, 10, GOLD)
        h.arc(7.6, 0.6, HOT)
        for x in (-3, 3):
            p.oval(x, -1, 2.7, 3.6, HOT, edge=False)
        h.line([(0, -7), (0, 7)], 0.6, HOT)
    elif name == "spurs":
        h.arc(6, 1.5, STEEL, 1.7, 4.6, -3, 0)
        h.line([(-3, 0), (3, 0)], 1.2, STEEL)
        h.star(6.4, WHITE, 6, 5, 0)
    elif name == "thimble":
        p.poly([(-5, -8), (5, -8), (8, 8), (-8, 8)], STEEL)
        p.oval(0, -8, 5, 2.4, STEEL)
        for y in (-4, 0, 4):
            for x in (-3, 0, 3):
                p.dot(x + (y % 8) * 0.2, y, rgb("2c3440"))
        h.line([(-8, 8), (8, 8)], 1.2, GOLD)
    elif name == "feather":
        p.poly([(9, -11), (8, 0), (-3, 8), (-6, 3), (0, -6)], STEEL)
        h.line([(8, -9), (-9, 11)], 0.7, WHITE)
        h.line([(1, 0), (4, 2)], 0.5, DEEP)
    elif name == "atlas":
        p.poly([(-10, -8), (10, -9), (9, -1), (6, 2), (9, 5), (4, 9), (-9, 9)], BONE)
        p.oval(-3, 0, 4, 3.4, LEAF, edge=False)
        p.oval(4, -5, 2.4, 1.8, LEAF, edge=False)
        h.line([(-8, 6), (0, 5), (4, -1)], 0.5, BLOOD)
    elif name == "tooth":
        p.poly([(-7, -10), (6, -10), (8, -4), (3, 3), (-5, 11), (-2, 2), (-8, -4)], BONE)
        h.line([(-6, -8), (5, -8)], 1.2, BLOOD)
    elif name == "candle":
        h.box(-4, -2, 4, 10, GUN)
        p.poly([(-4, -2), (-1, 3), (1, -2), (3, 4), (4, -2)], STEEL, edge=False)
        h.flame(0, -7, 0.55, VOID, GLOW)
    elif name == "salve":
        h.box(-7, -3, 7, 10, SEA)
        h.box(-8, -8, 8, -4, OAK)
        h.box(-1.2, 0, 1.2, 7, WHITE, edge=False)
        h.box(-3.6, 2.4, 3.6, 4.8, WHITE, edge=False)
    elif name == "drum":
        h.box(-9, -4, 9, 7, BLOOD)
        p.oval(0, 7, 9, 3, BLOOD)
        p.oval(0, -4, 9, 3.6, BONE)
        h.line([(-9, -2), (-4, 8), (0, 0), (4, 8), (9, -2)], 0.5, GOLD)
        h.line([(-2, -5), (8, -12)], 0.9, OAK)
    elif name == "key":
        p.oval(-5, -5, 5, 5, BONE)
        for x in (-6.8, -3.2):
            p.oval(x, -5.4, 1.2, 1.4, DEEP, edge=False)
        h.line([(-2, -2), (9, 9)], 1.4, BONE)
        h.line([(6, 6), (9, 3)], 1.2, BONE)
        h.line([(9, 9), (11, 6)], 1.2, BONE)
    elif name == "hermit":
        p.oval(1, 1, 9, 8, HOT)
        h.arc(6.4, 0.7, OAK, 0, 5.2, 1, 1, 0.5)
        h.arc(3.2, 0.7, OAK, 0, 5.2, 1, 1, 0.4)
        for y in (6, 9):
            h.line([(-5, y - 1), (-11, y + 1)], 1, SKIN)
    elif name == "lens":
        p.oval(-3, 0, 6.4, 9, ICE)
        p.oval(4.5, 0, 6.4, 9, CYAN)
        h.line([(1, -11), (0, -3), (2, 2), (0.6, 11)], 0.8, DEEP)
    elif name == "ring":
        h.arc(7, 1.7, GOLD, y=3)
        p.poly([(0, -11), (4.6, -7), (0, -2), (-4.6, -7)], VOID)
        p.dot(-1, -8, rgb("ffffff"))
    elif name == "sandal":
        p.poly([(-4, -10), (3, -10), (5, -3), (3, 4), (4, 10), (-3, 11), (-5, 4), (-6, -3)], OAK)
        h.line([(-5, -4), (0, 0), (4, -4)], 1.1, GOLD)
        h.line([(0, 0), (0, 7)], 0.9, GOLD)
    elif name == "oath":
        p.poly([(-10, 7), (-10, -6), (-5, 0), (-2, -9), (1, -1)], GOLD)
        p.poly([(3, 0), (6, -8), (7, -1), (12, -4), (9, 8), (1, 7)], GOLD)
        p.oval(-6, 4, 1.4, 1.4, BLOOD, edge=False)
        p.oval(6, 4, 1.4, 1.4, CYAN, edge=False)
    # the Sanctum
    elif name == "cadence":
        for k in range(3):
            h.arc(4 + k * 3, 1, STEEL if k % 2 else GOLD, -1.1, 1.1, -5)
        h.line([(-9, 0), (-3, 0)], 2, BONE)
    elif name == "edge":
        p.poly([(-9, 9), (-6, 3), (7, -10), (10, -10), (10, -7), (-3, 6)], STEEL)
        h.star(4, WHITE, x=5, y=-5)
        h.line([(-10, 10), (-6, 6)], 1.8, OAK)
    elif name == "breadth":
        for k, c in ((0, CYAN), (1, STEEL), (2, GOLD)):
            h.arc(4 + k * 3.4, 1.1, c, -2.6, -0.5, 0, 6)
        p.oval(0, 6, 2.4, 2.4, WHITE)
    elif name == "bane":
        p.oval(0, -1, 8, 7, BONE)
        h.box(-4, 5, 4, 10, BONE)
        for k in (-1, 1):
            p.oval(k * 3.4, 0, 2.2, 2.4, DEEP, edge=False)
        h.line([(-9, -10), (9, 9)], 1.5, BLOOD)
    elif name == "nature":
        h.line([(0, 10), (0, -3)], 1.4, OAK)
        for k in (-1, 1):
            p.poly([(0, 2), (k * 8, -2), (k * 9, -9), (k * 2, -5)], LEAF)
        h.star(4, GOLD, y=-8)
    elif name == "sinew":
        h.heart(0, 0, 1.05, BLOOD)
        h.line([(-8, 0), (-3, 0), (-1, -5), (2, 5), (4, 0), (8, 0)], 0.9, WHITE)
    elif name == "layers":
        for k, c in ((2, GUN), (1, STEEL), (0, CYAN)):
            p.poly([(-8 + k * 2, -8 + k * 3), (8 - k * 2, -8 + k * 3), (7 - k * 2, 2 + k * 3), (0, 8 + k), (-7 + k * 2, 2 + k * 3)], c)
    elif name == "medic":
        h.box(-9, -5, 9, 9, OAK)
        h.arc(4, 1.1, OAK, math.pi, math.tau, 0, -5)
        h.box(-1.6, -2, 1.6, 6, WHITE)
        h.box(-4, 0.4, 4, 3.6, WHITE)
    elif name == "balm":
        h.box(-7, -3, 7, 9, ICE)
        h.box(-8, -8, 8, -4, OAK)
        h.box(-5, 1, 5, 7, LEAF)
    elif name == "lastlight":
        h.box(-3, 0, 3, 11, BONE)
        h.flame(0, -4, 0.75, HOT, WHITE)
        h.arc(10, 0.7, GOLD, 3.6, 5.8, 0, -1)
    elif name == "slip":
        for k in range(3):
            h.line([(-11, -6 + k * 6), (2 - k * 2, -6 + k * 6)], 0.9, CYAN, 0.3)
        p.poly([(1, -9), (11, 0), (1, 9), (4, 0)], ICE)
    elif name == "footing":
        p.poly([(-5, -10), (2, -10), (3, 0), (10, 4), (10, 7), (-6, 7)], OAK)
        for k in range(4):
            h.spike(math.pi / 2, 0, 5, 1.6, STEEL, -4 + k * 4, 6)
    elif name == "wellspring":
        p.poly([(0, -11), (5, -3), (0, 1), (-5, -3)], CYAN)
        h.arc(6, 1.2, SEA, 0.2, 2.9, 0, 2)
        h.arc(9.6, 1.2, SEA, 0.3, 2.8, 0, 1)
    elif name == "purse":
        p.oval(0, 3, 8.6, 7.6, OAK)
        h.line([(-4, -5), (4, -5)], 1.5, GOLD)
        p.poly([(-4, -6), (-6, -11), (0, -8), (6, -11), (4, -6)], OAK)
        p.oval(0, 3, 3, 3, VOID)
    elif name == "sense":
        p.poly([(0, -10), (7, -3), (0, 10), (-7, -3)], AMBER)
        for a in (-0.4, math.pi + 0.4, -2.6, -0.55):
            h.spike(a, 8, 12, 0.9, GOLD, y=-1)
    elif name == "eye":
        p.poly([(-11, 0), (-5, -6), (5, -6), (11, 0), (5, 6), (-5, 6)], BONE)
        p.oval(0, 0, 4.6, 4.6, CYAN)
        p.oval(0, 0, 1.8, 1.8, DEEP, edge=False)
    elif name == "student":
        p.poly([(-11, -6), (0, -3), (11, -6), (11, 6), (0, 9), (-11, 6)], BONE)
        h.line([(0, -3), (0, 9)], 0.9, OAK)
        for y in (-1, 3):
            h.line([(-8, y - 1), (-3, y + 0.4)], 0.5, VOID)
            h.line([(3, y + 0.4), (8, y - 1)], 0.5, VOID)
    elif name == "friends":
        p.limb((-11, 3), (0, 0), 3.4, 2.8, SKIN)
        p.limb((11, 3), (0, 0), 3.4, 2.8, OAK)
        p.oval(0, 0, 4, 3.6, SKIN)
        h.star(3, GOLD, y=-8)
    elif name == "beacon2":
        p.poly([(-4, 11), (4, 11), (2, -3), (-2, -3)], GUN)
        p.oval(0, -5, 3.4, 3.4, GOLD)
        for k in (-1, 1):
            p.poly([(k * 3, -6), (k * 12, -11), (k * 12, -2)], AMBER)
    elif name == "kindled":
        h.arc(9, 1.1, VOID)
        h.flame(0, 1, 0.8, VOID, GLOW)
    elif name == "bounties":
        h.box(-7, -10, 7, 10, BONE)
        p.oval(0, -3, 3.6, 3.6, BLOOD)
        h.line([(-4, 4), (4, 4)], 0.6, OAK)
        h.line([(-4, 7), (2, 7)], 0.6, OAK)
        p.oval(0, -10, 1.6, 1.6, STEEL)
    elif name == "prelude":
        for k, c in ((-1, VOID), (1, CYAN), (0, GOLD)):
            p.poly([(k * 5 - 4 + k, -8), (k * 5 + 4 + k, -8), (k * 5 + 4, 8), (k * 5 - 4, 8)], c)
        h.star(3.4, WHITE)
    elif name == "heirloom":
        h.box(-9, -1, 9, 9, OAK)
        p.poly([(-9, -2), (-7, -8), (7, -8), (9, -2)], OAK)
        h.line([(-9, -1), (9, -1)], 1, GOLD)
        h.star(5, GLOW, y=1)
    elif name == "fresh":
        h.arc(8.4, 1.5, LEAF, 0.4, 5.2)
        h.spike(1.7, 0, 6, 3.4, LEAF, 5, -8)
        h.die(0, 0, 4, 3)
    # ---- what turns up farther out
    elif name in ("breaker", "deluge"):
        c = SEA if name == "breaker" else VOID
        for i, x in enumerate((-6, 1) if name == "breaker" else (-7, 0)):
            h.line([(x, 10), (x + 5, 4), (x + 5, -3), (x, -8), (x - 4, -9)], 2.6 - i * 0.2, c if i else DEEP, 1.1)
        h.line([(6, 7), (9, 0), (6, -7)], 0.8, WHITE)
        for x, y in ((9, -8), (11, 5), (4, -11)):
            p.oval(x, y, 1.3, 1.3, ICE if name == "breaker" else GLOW, edge=False)
    elif name in ("posts", "cradle"):
        spots = ((-8, 6), (0, -7), (8, 6)) if name == "posts" else ((-8, 7), (-8, -6), (8, -6), (8, 7))
        for i, a in enumerate(spots):
            for b in spots[i + 1:]:
                if name == "cradle" or spots.index(b) == i + 1:
                    h.line([a, b], 0.9, GOLD if name == "posts" else GLOW)
        for x, y in spots:
            h.box(x - 1.5, y - 1, x + 1.5, y + 5, OAK)
            p.oval(x, y - 1, 2.6, 2.6, AMBER)
    elif name in ("stampede", "wildhunt"):
        c = CYAN if name == "stampede" else VOID
        p.oval(-2, 1, 7, 4.4, c)
        p.poly([(2, -3), (6, -8), (11, -3), (10, 1), (4, 2)], c)
        for x in (-7, -3, 1, 4):
            p.limb((x, 4), (x + (3 if x in (-7, 1) else -2), 10), 1.4, 0.8, c)
        h.spike(-1.1, 0, 6, 1.4, BONE, 6, -7)
        h.spike(-2.0, 0, 6, 1.4, BONE, 5, -6)
        p.oval(8, -4, 0.9, 0.9, WHITE if name == "stampede" else HOT, edge=False)
        h.line([(-11, -4), (-6, -4)], 0.6, WHITE)
        h.line([(-12, 1), (-9, 1)], 0.6, WHITE)
    elif name in ("debt", "bloodmoon"):
        if name == "bloodmoon":
            p.oval(0, 0, 10.5, 10.5, BLOOD)
            p.oval(4, -3, 8, 8, DEEP, edge=False)
            for a in (0.5, 1.6, 2.7):
                h.spike(a + 0.6, 3, 10, 1.7, HOT)
        else:
            p.poly([(0, -11), (6, 0), (6, 5), (0, 10), (-6, 5), (-6, 0)], BLOOD)
            p.oval(0, 3, 3.8, 3.8, GOLD)
            h.line([(0, 0.6), (0, 5.4)], 0.6, OAK)
    elif name == "offbalance":
        h.line([(-10, 8), (9, -2)], 1.7, OAK)
        p.poly([(-4, 10), (0, 3), (4, 10)], GUN)
        p.oval(-7, 2, 3.4, 3.4, STEEL)
        p.oval(8, -7, 2.4, 2.4, VOID)
        h.arc(5, 0.7, GLOW, 3.6, 5.4, 7, -3)
    elif name == "homestead":
        p.poly([(-11, 0), (0, -10), (11, 0)], BLOOD)
        h.box(-8, 0, 8, 9, BONE)
        h.box(-2, 3, 2, 9, OAK)
        p.oval(5, 4, 1.6, 1.6, GOLD, edge=False)
    elif name == "runup":
        p.poly([(-3, -9), (3, -9), (4, 2), (11, 5), (11, 9), (-4, 9)], OAK)
        h.line([(-4, 9), (11, 9)], 1.1, GOLD)
        for y in (-5, 0, 5):
            h.line([(-12, y), (-6, y)], 0.8, CYAN)
    elif name == "stillwater":
        for r, c in ((10.5, SEA), (7, CYAN), (3.4, ICE)):
            p.oval(0, 3, r, r * 0.55, c)
        p.poly([(0, -11), (3, -5), (0, -2), (-3, -5)], ICE)
    # ---- augments: a gold rim, and what the weapon learns
    elif name in NAMES[-16:]:
        p.poly([(math.cos(i * math.tau / 8 + 0.39) * 11.6, math.sin(i * math.tau / 8 + 0.39) * 11.6) for i in range(8)], GOLD)
        p.poly([(math.cos(i * math.tau / 8 + 0.39) * 9.4, math.sin(i * math.tau / 8 + 0.39) * 9.4) for i in range(8)], DEEP, edge=False)
        if name == "splinter":
            for i in range(5):
                h.spike(i * math.tau / 5 - 1.57, 2.4, 8.4, 1.8, GLOW)
        elif name == "warding":
            p.poly([(0, -7), (6, -4), (5, 3), (0, 8), (-5, 3), (-6, -4)], CYAN)
        elif name == "barbed":
            h.arc(4.6, 1.3, STEEL, -1.0, 2.7, 0, 1)
            h.spike(-1.57, 0, 5, 2, STEEL, -4.2, 3.4)
            h.line([(2.4, -3), (2.4, -8)], 1.2, STEEL)
        elif name == "slowhand":
            h.arc(6.4, 0.9, BONE)
            h.line([(0, 0), (0, -5)], 0.9, WHITE)
            h.line([(0, 0), (3.6, 2)], 0.9, HOT)
        elif name == "brand":
            h.arc(5, 1.2, HOT)
            for i in range(4):
                h.spike(i * math.tau / 4, 3, 8, 1.2, HOT)
        elif name == "thirst":
            p.poly([(0, -8), (5, 1), (4, 5), (0, 7.4), (-4, 5), (-5, 1)], BLOOD)
            p.oval(-1.6, 2, 1.2, 1.6, WHITE, edge=False)
        elif name == "livewire":
            p.poly([(2, -8), (-5, 1), (-0.5, 1), (-2, 8), (5, -2), (1, -2)], CYAN)
        elif name == "shotbreaker":
            p.oval(0, 0, 4, 4, HOT)
            h.line([(-7, 7), (7, -7)], 1.3, WHITE)
        elif name == "scorch":
            h.flame(0, 0, 0.82)
        elif name == "tailwind":
            for i, x in enumerate((-6, -1, 4)):
                p.poly([(x - 1, -6), (x + 4, 0), (x - 1, 6), (x + 0.6, 0)], (SEA, CYAN, WHITE)[i], edge=False)
        elif name == "gleaning":
            h.line([(0, 8), (0, -4)], 0.9, LEAF)
            for y in (-6, -2.5, 1):
                for k in (-1, 1):
                    p.oval(k * 2.6, y, 1.9, 1.4, GOLD, edge=False)
        elif name == "lastword":
            h.heart(0, 0, 0.8, BLOOD)
            h.line([(-1, -4), (1.4, -1), (-1.4, 1.4), (0.6, 5)], 0.8, WHITE)
        elif name == "relay":
            for i in range(3):
                a = i * math.tau / 3 - 1.57
                p.oval(math.cos(a) * 5, math.sin(a) * 5, 2.2, 2.2, CYAN)
                h.arc(5.4, 0.7, WHITE, a + 0.5, a + 1.5)
        elif name == "kingslayer":
            p.poly([(-7, -2), (-4, 1), (0, -5), (4, 1), (7, -2), (5, 5), (-5, 5)], GOLD)
            h.line([(-6, 7), (6, -7)], 1.1, BLOOD)
        elif name == "aftershock":
            for r in (3, 6, 8.4):
                h.arc(r, 0.9, HOT, 0.5, 2.6, 0, -3)
            h.line([(0, -7), (0, -3)], 1.5, STEEL)
        elif name == "twoedged":
            p.poly([(0, -8.6), (2.6, 0), (0, 8.6), (-2.6, 0)], STEEL)
            h.line([(-4.4, 0), (4.4, 0)], 1, BLOOD)
