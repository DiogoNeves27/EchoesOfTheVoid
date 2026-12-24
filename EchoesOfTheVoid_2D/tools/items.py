"""Things lying on the ground, 48x48 each, lit from the upper left like everything else."""
import math

import finds_far
import icons as later
from make_art import AMBER, CYAN, DEEP, GUN, STEEL, STONE, Img, Pen, ramp, rgb

ORDER = ["gem", "gem_big", "heal", "chest", "mine", "mine_lit", "shrine", "shrine_used", "star", "power"] + later.THINGS + finds_far.NAMES
WHITE = (rgb("bff6ff"), rgb("ffffff"), rgb("ffffff"))
OAK = ramp("8a5630", "c48a50", "542e28")
GOLD = ramp("f0b040", "ffeaa0", "a8642a")


def gem(p, s):
    p.poly([(0, -6 * s), (3.6 * s, -1 * s), (0, 6 * s), (-3.6 * s, -1 * s)], GOLD)
    p.poly([(0, -6 * s), (0, 6 * s), (-3.6 * s, -1 * s)], (GOLD[1], GOLD[1], GOLD[0]), edge=False, shade=False)
    p.dot(-0.5 * s, -2 * s, (255, 255, 255, 255))


def star(p, r, c, core):
    for i in range(4):
        a = i * math.pi / 2
        p.poly([(math.cos(a) * r, math.sin(a) * r), (math.cos(a + 0.78) * r * 0.34, math.sin(a + 0.78) * r * 0.34), (0, 0),
                (math.cos(a - 0.78) * r * 0.34, math.sin(a - 0.78) * r * 0.34)], c)
    p.oval(0, 0, r * 0.3, r * 0.3, core, edge=False)


def draw(name, p):
    if name in later.THINGS:
        later.thing(name, p)
    elif name in finds_far.NAMES:
        finds_far.draw(name, p)
    elif name.startswith("gem"):
        gem(p, 1.35 if name == "gem_big" else 0.7)
    elif name == "heal":  # a stoppered flask of light
        p.oval(0, 2, 6.4, 6.0, CYAN)
        p.poly([(-2.4, -3), (-2.4, -8), (2.4, -8), (2.4, -3)], CYAN)
        p.poly([(-3.2, -8), (-3.2, -10.5), (3.2, -10.5), (3.2, -8)], OAK)
        p.limb((0, -1), (0, 5), 1.1, 1.1, WHITE, edge=False)
        p.limb((-3, 2), (3, 2), 1.1, 1.1, WHITE, edge=False)
    elif name == "chest":
        p.poly([(-14, -9), (14, -9), (14, 10), (-14, 10)], OAK, flat=True)
        p.poly([(-14, -9), (14, -9), (14, 0), (-14, 0)], ramp("a86a38", "e0a866", "6a3a2a"), flat=True)
        for x in (-10, 8):
            p.poly([(x, -10), (x + 3, -10), (x + 3, 11), (x, 11)], GOLD, flat=True)
        p.poly([(-15, -1), (15, -1), (15, 1.5), (-15, 1.5)], GOLD, flat=True)
        p.oval(0, 1, 4.2, 4.6, GOLD)
        p.oval(0, 1, 2.0, 2.4, CYAN, edge=False)
    elif name.startswith("mine"):
        lit = name.endswith("lit")
        for i in range(6):
            a = i * math.tau / 6 + 0.3
            p.limb((0, 0), (math.cos(a) * 11, math.sin(a) * 11), 2.2, 1.4, STEEL)
        p.oval(0, 0, 7.6, 7.6, GUN)
        p.oval(0, 0, 5.0, 5.0, STEEL)
        p.oval(0, 0, 3.0, 3.0, AMBER if lit else DEEP, edge=False)
        if lit:
            p.dot(-1, -1, (255, 255, 255, 255))
    elif name.startswith("shrine"):
        used = name.endswith("used")
        p.oval(0, 0, 21, 21, STONE, n=8)
        p.oval(0, 0, 16.5, 16.5, GUN, n=8)
        for i in range(8):
            a = i * math.tau / 8 + math.tau / 16
            p.oval(math.cos(a) * 18.6, math.sin(a) * 18.6, 1.7, 1.7, GUN if used else GOLD, edge=False)
        star(p, 14, STONE if used else GOLD, DEEP if used else WHITE)
    elif name == "star":
        star(p, 8, GOLD, WHITE)
    else:  # the setting a power-up sits in
        p.poly([(0, -18), (18, 0), (0, 18), (-18, 0)], CYAN)
        p.poly([(0, -14.5), (14.5, 0), (0, 14.5), (-14.5, 0)], DEEP)


def items():
    out = Img(48 * len(ORDER), 48)
    for i, name in enumerate(ORDER):
        cell = Img(48, 48)
        draw(name, Pen(cell, 24, 24, 0.0))
        cell.outline()
        out.blit(cell, i * 48, 0)
    out.save("items")
