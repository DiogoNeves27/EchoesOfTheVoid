"""What the weapons of the second half leave standing or flying, 48x48 each, pointing right."""
import math

from make_art import AMBER, BONE, CYAN, DEEP, GLOW, GUN, STEEL, VOID, Img, Pen, ramp, rgb
from icons_far import BLOOD, GOLD, HOT, ICE, OAK, WHITE, Hand

NAMES = ["gun_base", "gun_head", "fort_base", "fort_head", "anvil", "moon", "shell", "scythe", "reaper", "hornet", "hornet_b", "orb", "maelstrom", "die", "post", "cradle_post", "beast", "beast_b", "hound", "hound_b", "blood"]


def draw(name, p):
    h = Hand(p)
    if name == "gun_base":
        for i in range(3):
            a = i * math.tau / 3 + 0.5
            p.limb((0, 0), (math.cos(a) * 14, math.sin(a) * 14), 2.4, 1.8, GUN)
            p.oval(math.cos(a) * 14, math.sin(a) * 14, 2.8, 2.8, STEEL)
        p.oval(0, 0, 7, 7, GUN, n=8)
    elif name == "gun_head":
        p.limb((2, 0), (15, 0), 2.4, 2.0, GUN)
        h.box(12, -3, 16, 3, STEEL)
        p.poly([(-8, -6), (4, -6), (7, -2), (7, 2), (4, 6), (-8, 6)], STEEL)
        p.oval(-2, 0, 3.2, 3.2, AMBER)
        p.limb((-6, 5), (-6, 10), 1.6, 1.6, GOLD)
    elif name == "fort_base":
        p.poly([(math.cos(i * math.tau / 6) * 19, math.sin(i * math.tau / 6) * 19) for i in range(6)], GUN)
        p.poly([(math.cos(i * math.tau / 6) * 14, math.sin(i * math.tau / 6) * 14) for i in range(6)], STEEL)
        for i in range(6):
            a = i * math.tau / 6
            p.oval(math.cos(a) * 17, math.sin(a) * 17, 3.2, 3.2, STEEL)
            p.oval(math.cos(a) * 17, math.sin(a) * 17, 1.3, 1.3, AMBER, edge=False)
    elif name == "fort_head":
        for a in (-0.3, 0, 0.3):
            p.limb((0, 0), (math.cos(a) * 17, math.sin(a) * 17), 2.2, 1.9, GUN)
        p.oval(0, 0, 9, 9, STEEL, n=10)
        p.oval(-1, 0, 5, 5, HOT)
        p.oval(-2, -1.5, 2, 1.6, WHITE, edge=False)
    elif name == "anvil":
        p.poly([(-12, -9), (12, -9), (12, 9), (-12, 9), (-9, 0)], GUN)
        p.poly([(-9, -6), (9, -6), (9, 6), (-9, 6)], STEEL)
        p.limb((-9, 0), (9, 0), 1.6, 1.6, GOLD, edge=False)
        p.oval(-12, 0, 3.4, 3.4, OAK)
    elif name == "moon":
        p.oval(0, 0, 15, 15, BONE, n=22)
        for x, y, r in ((-5, -5, 3.4), (5, 2, 4), (-3, 7, 2.4), (6, -7, 2)):
            p.oval(x, y, r, r, STEEL, edge=False)
            p.oval(x + 0.7, y + 0.7, r * 0.62, r * 0.62, GUN, edge=False)
    elif name == "shell":
        p.oval(0, 0, 6, 6, HOT)
        p.oval(-1, -1, 3, 3, GOLD, edge=False)
        p.limb((-6, 0), (-9, 0), 2, 1.4, GUN)
    elif name in ("scythe", "reaper"):
        c = STEEL if name == "scythe" else GLOW
        p.limb((-14, 12), (6, -8), 1.6, 1.6, OAK)
        p.poly([(8, -12), (18, -2), (17, 14), (12, 1), (2, -6)], c)
        if name == "reaper":
            p.poly([(-16, 14), (-20, 0), (-10, -12), (-12, 0), (-10, 8)], c)
        p.oval(0, -2, 2.4, 2.4, GOLD)
    elif name.startswith("hornet"):
        spread = 7.5 if name == "hornet" else 4.5
        for k in (-1, 1):
            p.limb((0, 0), (-4, k * spread), 1.4, 2.8, ICE, edge=False)
        p.limb((-6, 0), (1, 0), 1.5, 2.6, GOLD)
        for x in (-4, -1.4):
            p.limb((x, -2), (x, 2), 0.6, 0.6, DEEP, edge=False)
        p.oval(4, 0, 2.2, 2.2, HOT)
        p.limb((-7, 0), (-10, 0), 0.7, 0.4, DEEP, edge=False)
    elif name in ("orb", "maelstrom"):
        c = CYAN if name == "orb" else VOID
        r = 13 if name == "orb" else 16
        p.oval(0, 0, r, r, c, n=22)
        p.oval(0, 0, r * 0.66, r * 0.66, DEEP if name == "maelstrom" else ICE, edge=False)
        for i in range(3):
            a = i * math.tau / 3
            h.arc(r * 0.82, 1.4, WHITE if name == "orb" else GLOW, a, a + 1.3, w2=0.3)
        p.oval(0, 0, r * 0.24, r * 0.24, WHITE, edge=False)
    elif name == "die":
        h.box(-9, -9, 9, 9, BONE)
    elif name in ("post", "cradle_post"):
        lit = AMBER if name == "post" else GLOW
        p.oval(0, 9, 6, 3, GUN)
        h.box(-2, -4, 2, 9, OAK if name == "post" else VOID)
        h.box(-4, -5, 4, -3, GOLD)
        p.oval(0, -9, 4.4, 4.8, lit)
        p.oval(-1, -10, 1.8, 2, WHITE, edge=False)
    elif name.startswith(("beast", "hound")):
        hound = name.startswith("hound")
        c = VOID if hound else CYAN
        out = name.endswith("_b")
        p.oval(-3, 0, 11, 5, c)
        p.oval(-9, 0, 5, 5.4, c, edge=False)
        p.poly([(6, -4), (14, -3), (18, 0), (14, 3), (6, 4)], c)
        for k in (-1, 1):
            h.line([(12, k * 3), (15, k * 8), (20, k * 9)], 1.2, BONE if not hound else GLOW, 0.4)
            p.limb((3, k * 4), (9 if out else 0, k * 9), 1.8, 1.0, c)
            p.limb((-9, k * 4), (-16 if out else -7, k * 9), 2.0, 1.0, c)
            p.oval(14, k * 1.6, 0.9, 0.9, HOT if hound else WHITE, edge=False)
        h.line([(-13, 0), (-20, 0)], 1.6, ICE if not hound else GLOW, 0.4)
    elif name == "blood":
        p.poly([(13, 0), (2, -5), (-8, -3), (-13, 0), (-8, 3), (2, 5)], BLOOD)
        p.oval(3, 0, 4.4, 2, HOT, edge=False)
        p.oval(5, -0.6, 2, 0.9, WHITE, edge=False)


def arms():
    out = Img(48 * len(NAMES), 48)
    for i, name in enumerate(NAMES):
        cell = Img(48, 48)
        draw(name, Pen(cell, 24, 24, 0.0))
        cell.outline()
        out.blit(cell, i * 48, 0)
    out.save("arms")
