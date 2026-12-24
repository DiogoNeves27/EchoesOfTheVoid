"""The later icons and props, and the list of every picture there is to draw. Run through make_art.py."""
import math
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import foes
import foes_far
import lords
import lords_far
import heroes
import heroes2
import heroes3
import icons as later
import icons_far
import arms_far
import items
import skies
import lands
import lands_far
import props_far
import tyrants_far
import letters
import make_art as A
from lands import SIZES
from make_art import Img, Pen, rgb, ramp, sheet

MOLTEN = ramp("e8862c", "ffd27a", "9c4416")
BARK = ramp("5c4a38", "85705a", "35291f")
PETAL = ramp("b56a9a", "e8a6cc", "6e3860")
NIGHT = ramp("5c569a", "9088d0", "322e60")
STAR = ramp("b9a6ff", "efe8ff", "6f5ac0")
TEAL = ramp("3c7c84", "78bcc0", "1f4850")
ROSE = ramp("d8609c", "ffc2dc", "7e2a58")
WHITE = (rgb("d8fbff"), rgb("ffffff"), rgb("ffffff"))


def bar(p, x0, y0, x1, y1, r, **k):
    p.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], r, flat=True, **k)


ACTORS = A.ACTORS + foes.ACTORS + tyrants_far.ACTORS + (
    ("wanderer", 80, 17, heroes.wanderer), ("aster", 80, 17, heroes.aster), ("brann", 80, 17, heroes.brann), ("nyx", 80, 17, heroes.nyx),
    ("cassia", 80, 17, heroes2.cassia), ("sable", 80, 17, heroes2.sable), ("orin", 80, 17, heroes2.orin), ("maren", 80, 17, heroes2.maren)) + tuple((h.__name__, 80, 17, h) for h in heroes3.ALL)


# ---- icons, appended to the first sheet -----------------------------------------------------------------------------
MORE_ICONS = ["chain", "tempest", "mines", "minefield", "chakram", "eclipse", "meteor", "cataclysm", "beam", "lattice",
              "prism", "ember", "echo", "might", "haste", "life", "fleet", "fate"]


def more_icon(name, p):
    def arc_(r, a0, a1, w, c, x=0, y=0):
        for i in range(14):
            a, b = a0 + (a1 - a0) * i / 14, a0 + (a1 - a0) * (i + 1) / 14
            p.limb((x + math.cos(a) * r, y + math.sin(a) * r), (x + math.cos(b) * r, y + math.sin(b) * r), w, w, c, edge=False, shade=False)

    def gem(x, y, sx, sy, c):
        p.poly([(x, y - sy), (x + sx, y), (x, y + sy), (x - sx, y)], c)

    def bolt(x, s):
        for a, b in (((x + 3 * s, -10 * s), (x - 3 * s, -1 * s)), ((x - 3 * s, -1 * s), (x + 3 * s, 0)), ((x + 3 * s, 0), (x - 3 * s, 10 * s))):
            p.limb(a, b, 1.6 * s, 1.2 * s, A.CYAN, edge=False)

    def blade(x, y, r, c):
        arc_(r, -0.4, 2.0, 1.8, c, x, y)
        arc_(r, 2.7, 5.1, 1.8, c, x, y)
        gem(x, y, 2, 2, A.BRONZE)

    def star(x, y, r, c):
        gem(x, y, r * 0.35, r, c)
        gem(x, y, r, r * 0.35, c)

    if name == "chain":
        bolt(0, 1.0)
    elif name == "tempest":
        bolt(-5, 0.85)
        bolt(5, 0.85)
        star(0, -6, 4, A.AMBER)
    elif name in ("mines", "minefield"):
        for x, y, r in ([(0, 0, 6)] if name == "mines" else [(-5, 3, 4.5), (5, 3, 4.5), (0, -5, 4.5)]):
            for k in range(6):
                a = k * math.tau / 6
                p.limb((x, y), (x + math.cos(a) * (r + 2.5), y + math.sin(a) * (r + 2.5)), 1.0, 0.4, A.BRONZE, edge=False)
            p.oval(x, y, r, r, A.GUN)
            p.oval(x, y, r * 0.45, r * 0.45, A.AMBER, edge=False)
    elif name == "chakram":
        blade(0, 0, 8, A.AMBER)
    elif name == "eclipse":
        blade(-4, -4, 5, A.AMBER)
        blade(4, 4, 5, A.CYAN)
    elif name in ("meteor", "cataclysm"):
        for x, y in ([(2, 2)] if name == "meteor" else [(4, 4), (-5, 0)]):
            p.limb((x - 11, y - 11), (x, y), 0.4, 4.6, MOLTEN)
            p.oval(x + 1, y + 1, 5, 5, A.BRONZE)
            p.dot(x, y, rgb("ffd089"))
    elif name == "beam":
        p.limb((-8, 8), (10, -10), 3.6, 2.6, A.AMBER)
        p.limb((-8, 8), (10, -10), 1.2, 0.8, A.BONE, edge=False)
        star(-7, 7, 6, A.CYAN)
    elif name == "lattice":
        for k in range(4):
            a = k * math.pi / 2 + 0.4
            p.limb((0, 0), (math.cos(a) * 11, math.sin(a) * 11), 1.8, 0.8, A.AMBER, edge=False)
        p.oval(0, 0, 3, 3, A.CYAN)
    elif name == "prism":
        p.poly([(0, -9), (9, 6), (-9, 6)], A.CYAN)
        p.limb((-10, -2), (0, 0), 0.8, 0.8, A.BONE, edge=False)
        p.limb((2, 1), (10, -1), 0.8, 0.8, A.AMBER, edge=False)
    elif name == "ember":
        p.poly([(0, -10), (6, -1), (5, 7), (0, 10), (-5, 7), (-6, 0), (-2, -3)], MOLTEN)
        p.oval(0, 4, 2.4, 3, A.AMBER, edge=False)
    elif name == "echo":
        for r in (3, 6.5, 10):
            arc_(r, -1.0, 1.0, 1.0, A.CYAN, -4, 0)
    elif name == "might":
        p.poly([(0, -10), (3, -2), (2, 3), (-2, 3), (-3, -2)], A.STEEL)
        bar(p, -5, 3, 5, 5, A.BRONZE)
        bar(p, -1, 5, 1, 10, A.BRONZE)
    elif name in ("haste", "fleet"):
        for i, x in enumerate((-7, -1, 5)):
            p.poly([(x, -6), (x + 5, 0), (x, 6), (x + 1, 0)], A.CYAN if name == "haste" else A.AMBER)
    elif name == "life":
        bar(p, -2.5, -9, 2.5, 9, A.AMBER)
        bar(p, -9, -2.5, 9, 2.5, A.AMBER)
    else:  # fate: two dice faces
        bar(p, -9, -8, 2, 3, A.BONE)
        bar(p, -1, -2, 9, 8, A.AMBER)
        for x, y in ((-6, -5), (-2, -1), (2, 1), (6, 5)):
            p.dot(x, y, rgb("08090c"))


def icons():
    names = A.ICON_ORDER + MORE_ICONS + later.NAMES + icons_far.NAMES
    first = len(A.ICON_ORDER)
    out = Img(24 * len(names), 24)
    for i, name in enumerate(names):
        cell = Img(24, 24)
        pen = Pen(cell, 12, 12, 0.0)
        (A.icon if i < first else (more_icon if i < first + len(MORE_ICONS) else later.draw if name in later.NAMES else icons_far.draw))(name, pen)
        cell.outline()
        out.blit(cell, i * 24, 0)
    out.save("icons")


# ---- things that stand on the ground ----------------------------------------------------------------------------------
def prop(kind):
    if kind in ("pillar", "crystal", "machine", "shelf", "obelisk", "rubble"):
        return A.prop(kind, SIZES[kind][0] // 2, SIZES[kind][1] // 2)
    w, h = SIZES[kind][0] // 2, SIZES[kind][1] // 2
    pad = 8
    img = Img(w + pad * 2, h + pad * 2)
    body = Img(w + pad * 2, h + pad * 2)
    cx, cy = pad + w / 2, pad + h / 2
    p = Pen(body, cx, cy, 0.0)
    hw, hh = w / 2, h / 2
    if kind in props_far.KINDS:
        props_far.KINDS[kind](p, hw, hh)
    elif kind == "icerock":  # split boulders under a cap of snow
        p.oval(0, 0, hw, hh, foes.COLD, n=10)
        for x, y, r in ((-hw * 0.4, hh * 0.2, 14), (hw * 0.42, hh * 0.15, 13), (0, -hh * 0.35, 15)):
            p.oval(x, y, r, r * 0.85, foes.ICE, n=7)
        for x, y, r in ((-hw * 0.42, 0, 10), (hw * 0.4, -hh * 0.05, 8.5), (0, -hh * 0.45, 11)):
            p.oval(x, y, r, r * 0.66, foes.FUR)
    elif kind == "icespire":  # a crown of blades round a core of light
        for ring_, (n, d, w_) in enumerate(((7, hw, 5), (6, hw * 0.68, 4.4))):
            for i in range(n):
                q = Pen(body, cx, cy, i * math.tau / n + ring_ * 0.4)
                q.poly([(d, 0), (d * 0.4, w_), (0, 0), (d * 0.4, -w_)], foes.FROST if ring_ else foes.ICE)
        p.oval(0, 0, 4, 4, A.CYAN)
        p.oval(0, 0, 1.8, 1.8, WHITE, edge=False)
    elif kind == "furnace":  # a riveted hearth with a barred mouth and two crucibles
        bar(p, -hw, -hh, hw, hh, foes.IRON)
        for x in (-hw + 4, 0, hw - 4):
            for y in (-hh + 4, hh - 4):
                p.oval(x, y, 1.8, 1.8, foes.BRASS, edge=False)
        p.oval(-hw * 0.36, 0, 17, 17, foes.BRASS)
        p.oval(-hw * 0.36, 0, 14, 14, foes.MOLTEN)
        p.oval(-hw * 0.36, 0, 7, 7, foes.HOTTEST, edge=False)
        for i in (-1, 0, 1):
            p.limb((-hw * 0.36 + i * 7, -14), (-hw * 0.36 + i * 7, 14), 1.3, 1.3, foes.IRON)
        for y in (-hh * 0.42, hh * 0.42):
            p.oval(hw * 0.55, y, 8, 7.4, foes.SLAG)
            p.oval(hw * 0.55, y, 5, 4.6, MOLTEN)
        p.limb((-3, 0), (hw * 0.42, 0), 2.6, 2.6, foes.SLAG)
    elif kind == "anvil":  # anvil on its block, a hammer left lying and a bar still hot
        bar(p, -hw, -hh, hw * 0.55, hh, BARK)
        p.poly([(-hw + 3, -8), (hw * 0.3, -9), (hw * 0.55, -5), (hw, 0), (hw * 0.55, 5), (hw * 0.3, 9), (-hw + 3, 8)], A.STEEL)
        p.limb((-hw + 5, 0), (hw * 0.35, 0), 3.0, 3.0, A.GUN)
        p.limb((-6, -3), (9, 4), 1.7, 1.7, foes.HOTTEST)
        p.limb((-hw + 6, hh - 4), (-2, hh - 6), 1.4, 1.4, A.BRONZE)
        bar(p, -4, hh - 10, 3, hh - 1, foes.IRON)
    elif kind == "tree":
        for ring_, (n, d, r) in enumerate(((11, hw - 7, 8), (8, hw - 14, 9), (5, hw - 22, 9))):
            for i in range(n):  # the crown, in three storeys of leaves
                a = i * math.tau / n + ring_ * 0.5
                p.oval(math.cos(a) * d, math.sin(a) * d, r, r, (ramp("3c6e34", "5c9a44", "22442a"), foes.LEAF, foes.TOAD)[ring_])
        p.oval(0, 0, 8, 8, foes.LEAF)
        for a, d in ((0.5, 20), (1.9, 16), (3.1, 21), (4.2, 15), (5.4, 20), (2.5, 7)):
            x, y = math.cos(a) * d, math.sin(a) * d
            for i in range(5):
                p.oval(x + math.cos(i * 1.257) * 2.2, y + math.sin(i * 1.257) * 2.2, 1.7, 1.7, foes.CAP, edge=False)
            p.oval(x, y, 1.2, 1.2, A.AMBER, edge=False)
    elif kind == "bulb":  # a swollen pod among curling roots, lit from inside
        for i in range(7):
            a = i * math.tau / 7
            mid = (math.cos(a) * hw * 0.7, math.sin(a) * hh * 0.7)
            p.limb((0, 0), mid, 4, 3.2, BARK)
            p.limb(mid, (math.cos(a + 0.4) * (hw - 1), math.sin(a + 0.4) * (hh - 1)), 3.2, 1.2, BARK)
        p.oval(0, 0, 12, 11.5, PETAL)
        for i in range(6):
            q = Pen(body, cx, cy, i * math.tau / 6)
            q.poly([(12, 0), (7, 4), (2, 0), (7, -4)], foes.PETAL)
        p.oval(0, 0, 4.6, 4.6, foes.SPORE)
        p.oval(-0.5, -0.5, 1.8, 1.8, WHITE, edge=False)
    elif kind == "monolith":  # a black slab with a closed eye and a column of signs
        bar(p, -hw, -hh, hw, hh, NIGHT)
        bar(p, -hw + 3, -hh + 3, hw - 3, hh - 3, foes.BLACK)
        for y in (-hh + 3, hh - 3):
            for x in (-hw + 3, hw - 3):
                p.poly([(x - 3, y), (x, y - 3), (x + 3, y), (x, y + 3)], STAR)
        p.poly([(-9, 0), (0, -6), (9, 0), (0, 6)], STAR)
        p.oval(0, 0, 3.4, 3.4, ROSE)
        p.oval(0, 0, 1.0, 2.6, foes.BLACK, edge=False)
        for side in (-1, 1):
            p.limb((-4, side * 11), (4, side * 11), 1.0, 1.0, STAR, edge=False)
            p.limb((0, side * 9), (0, side * 17), 1.0, 1.0, STAR, edge=False)
            p.limb((-3, side * 16), (3, side * 16), 0.9, 0.9, ROSE, edge=False)
    elif kind == "statue":  # a seated guardian, seen from above: brow, shoulders, knees, a sword across them
        bar(p, -hw, -hh, hw, hh, A.STONE)
        bar(p, -hw + 3, -hh + 3, hw - 3, hh - 3, A.GUN)
        for side in (-1, 1):
            p.limb((side * 11, -4), (side * 13, 15), 6, 5, A.STONE)
            p.limb((side * 17, -6), (side * 15, 9), 4.4, 3.4, A.STONE)
        p.poly([(-21, -8), (-14, -15), (14, -15), (21, -8), (14, -1), (-14, -1)], A.STONE)
        p.oval(0, -7, 7.6, 7, A.BONE)
        p.poly([(-8, -12), (0, -17), (8, -12), (5, -6), (-5, -6)], A.BRONZE)
        for side in (-1, 1):
            p.oval(side * 3, -3.4, 1.1, 0.9, A.CYAN, edge=False)
        p.limb((-24, 12), (22, 12), 1.6, 1.0, A.BRONZE)
        p.limb((-17, 8), (-17, 16), 1.3, 1.3, A.BRONZE)
        for x, y in ((-20, 17), (14, -18), (20, 3)):
            p.oval(x, y, 4, 2.6, A.MOSS)
    elif kind == "speeder":  # a parked street skiff
        for side in (-1, 1):
            p.limb((-hw + 4, side * (hh - 4)), (hw - 10, side * (hh - 4)), 3.6, 2.6, A.GUN)
            p.oval(-hw + 4, side * (hh - 4), 3.4, 3.4, A.AMBER)
            p.limb((-6, side * 5), (-6, side * (hh - 4)), 2.4, 2.4, A.STEEL)
        p.poly([(hw - 1, 0), (hw - 10, 6.4), (-hw + 8, 8), (-hw + 3, 4), (-hw + 3, -4), (-hw + 8, -8), (hw - 10, -6.4)], TEAL)
        p.poly([(hw - 9, 0), (4, 4.6), (-3, 4), (-3, -4), (4, -4.6)], foes.BLACK)
        p.limb((4, -2), (hw - 13, -0.8), 0.7, 0.5, A.CYAN, edge=False)
        bar(p, -16, -4, -8, 4, A.BRONZE)
    elif kind == "kiosk":  # a public terminal under a round awning, its picture turning in the light
        for i in range(8):
            q = Pen(body, cx, cy, i * math.tau / 8)
            q.poly([(hw - 1, 0), (hw - 3, 6), (4, 2.4), (4, -2.4), (hw - 3, -6)], A.GUN if i % 2 else TEAL, flat=True)
        p.oval(0, 0, 8.4, 8.4, A.STEEL)
        p.oval(0, 0, 6.2, 6.2, A.CYAN)
        p.poly([(0, -4), (3.6, 2.4), (-3.6, 2.4)], WHITE, edge=False)
    elif kind == "planter":  # a tree kept in a lit tub
        p.oval(0, 0, hw, hh, A.STEEL, n=8)
        p.oval(0, 0, hw - 3, hh - 3, A.CYAN, n=8)
        p.oval(0, 0, hw - 5, hh - 5, foes.BLACK, n=8)
        for ring_, (n, d, r) in enumerate(((8, 9.5, 5.4), (5, 4.4, 5))):
            for i in range(n):
                a = i * math.tau / n + ring_ * 0.4
                p.oval(math.cos(a) * d, math.sin(a) * d, r, r, (foes.LEAF, foes.TOAD)[ring_])
        for a, d in ((0.6, 9), (2.6, 8), (4.4, 10), (5.6, 4)):
            p.oval(math.cos(a) * d, math.sin(a) * d, 1.4, 1.4, foes.CAP, edge=False)
    elif kind == "mast":  # a wind mast: four vanes on a drum, tied down with stays
        for i in range(4):
            q = Pen(body, cx, cy, i * math.tau / 4 + 0.785)
            q.limb((4, 0), (hw + 2, 0), 0.9, 0.9, BARK)
            q.oval(hw, 0, 2.4, 2.4, A.BRONZE)
        for i in range(4):
            q = Pen(body, cx, cy, i * math.tau / 4 + 0.25)
            q.poly([(16, -1), (14, 5.4), (4, 3), (4, -1)], A.BONE)
        p.oval(0, 0, 7.6, 7.6, A.BRONZE)
        p.oval(0, 0, 5, 5, A.GUN)
        p.oval(0, 0, 2.6, 2.6, A.AMBER, edge=False)
    elif kind == "crate":  # freight: one long case, two short, one lid ajar
        bar(p, -hw, -hh, hw, 1, foes.SLAG)
        bar(p, -hw, 2, -1, hh, A.GUN)
        bar(p, 1, 1, hw - 1, hh, BARK)
        for x in (-10, 0, 10):
            p.limb((x, -hh + 1), (x, 0), 1.2, 1.2, A.BRONZE)
        for x in (-hw + 3, -4):
            p.limb((x, 3), (x, hh - 1), 1.0, 1.0, A.STEEL)
        bar(p, -11, 6, -7, 10, A.AMBER, edge=False)
        p.poly([(2, 3), (hw - 3, 1), (hw - 1, hh - 3), (4, hh - 1)], A.BRONZE, flat=True)
    elif kind == "ribs":  # the cage of some animal, bleached
        p.limb((-hw + 2, 0), (hw - 6, 0), 3.6, 2.4, A.BONE)
        for i, x in enumerate((-22, -14, -6, 2, 10, 18)):
            r = (12, 16, 18, 17, 14, 10)[i]
            for side in (-1, 1):
                p.limb((x, 0), (x + 5, side * r * 0.75), 2.4, 2.0, A.BONE)
                p.limb((x + 5, side * r * 0.75), (x + 1, side * (r + 1)), 2.0, 0.6, A.BONE)
        p.poly([(hw, 0), (hw - 5, 7), (hw - 14, 5), (hw - 14, -5), (hw - 5, -7)], A.BONE)
        for side in (-1, 1):
            p.oval(hw - 7, side * 3.4, 1.8, 1.4, foes.BLACK, edge=False)
    elif kind == "dish":  # a listening dish on a turntable
        p.oval(0, 0, hw, hh, A.GUN, n=12)
        p.oval(0, 0, hw - 4, hh - 4, A.STEEL, n=30)
        p.oval(1.5, 1.5, hw - 8, hh - 8, ramp("5c7088", "8ca4b8", "3a4a60"), n=30)
        for i in range(8):
            a = i * math.tau / 8
            p.limb((math.cos(a) * 6, math.sin(a) * 6), (math.cos(a) * (hw - 6), math.sin(a) * (hh - 6)), 0.5, 0.5, A.GUN, edge=False)
        for a in (0.5, 2.6, 4.7):
            p.limb((math.cos(a) * (hw - 5), math.sin(a) * (hh - 5)), (0, 0), 1.2, 1.2, A.STEEL)
        p.oval(0, 0, 4.4, 4.4, A.BRONZE)
        p.oval(0, 0, 2, 2, A.AMBER, edge=False)
    elif kind == "fighter":  # a grounded interceptor: a needle body and two swept blades
        for side in (-1, 1):
            p.poly([(10, side * 6), (-6, side * 26), (-24, side * (hh - 1)), (-32, side * (hh - 1)), (-22, side * 8)], TEAL)
            p.poly([(4, side * 11), (-8, side * 26), (-15, side * 27), (-10, side * 11)], A.STEEL, flat=True)
            p.limb((-20, side * (hh - 3)), (6, side * (hh - 3)), 1.8, 1.0, A.GUN)
            p.oval(-26, side * 9, 7, 5.6, A.GUN)
            p.oval(-32, side * 9, 3.6, 4, A.AMBER)
        p.poly([(hw - 1, 0), (22, 5), (-20, 8.6), (-36, 5), (-36, -5), (-20, -8.6), (22, -5)], A.STEEL)
        p.poly([(20, 0), (10, 4.4), (-3, 4.6), (-7, 0), (-3, -4.6), (10, -4.4)], foes.BLACK)
        p.limb((2, -2.2), (14, -1.6), 0.8, 0.6, A.CYAN, edge=False)
        p.limb((-32, 0), (-12, 0), 1.6, 1.6, A.BRONZE, edge=False)
    elif kind == "coil":  # a storm coil: copper rings round a live core
        p.oval(0, 0, hw, hh, A.GUN, n=8)
        for r, c in ((14, A.BRONZE), (11.4, foes.BLACK), (10, A.BRONZE), (7.6, foes.BLACK)):
            p.oval(0, 0, r, r, c, n=24)
        p.oval(0, 0, 5, 5, A.CYAN)
        p.oval(-0.4, -0.4, 2.4, 2.4, WHITE, edge=False)
        for i in range(4):
            a = i * math.tau / 4 + 0.785
            p.oval(math.cos(a) * 14.6, math.sin(a) * 14.6, 2.2, 2.2, A.STEEL)
    else:  # shard_stone
        p.oval(0, 0, hw, hh, NIGHT, n=8)
        for a, d, w in ((0.2, 19, 6), (1.7, 15, 6), (2.9, 19, 6), (4.0, 16, 6), (5.2, 15, 6)):
            q = Pen(body, cx, cy, a)
            q.poly([(d, 0), (d * 0.4, w), (0, 0), (d * 0.4, -w)], STAR)
        p.oval(0, 0, 4, 4, ROSE, edge=False)
    body.outline()
    for y in range(img.h):
        for x in range(img.w):
            if body.get(x, y)[3] == 255:
                img.put(x + 5, y + 5, (0, 0, 0, 130))
    img.blit(body, 0, 0)
    img.save("prop_" + kind)


# every picture on its own, so make_art.py can draw them side by side
JOBS = {"sets": lands.sets_common, "font": letters.fonts, "logo": letters.logo, "glows": A.glows, "icons": icons, "items": items.items, "arms": arms_far.arms}
JOBS["planets"], JOBS["galaxy"] = skies.planets, skies.galaxy
for _name in skies.DEEPS:
    JOBS["deep " + _name] = skies.DEEPS[_name]
for _name in lands.LANDS:
    JOBS[_name] = lambda n=_name: lands.build(n)
for _name in lands_far.NAMES:  # the ground and what is set into it are long jobs: one each
    JOBS["land " + _name], JOBS["pieces " + _name] = lands_far.LANDS[_name]
for _name in lands_far.DEEPS:
    JOBS["deep " + _name] = lands_far.DEEPS[_name]
for _kind in SIZES:
    JOBS["prop " + _kind] = lambda k=_kind: prop(k)
for _actor in ACTORS:
    JOBS["sheet " + _actor[0]] = lambda a=_actor: sheet(*a)
for _part in foes.PARTS + lords.SIGNS:
    for _size in (["g"] if _part in lords.SIGNS else [z for z in foes.SIZES if z != "g" or _part in foes.LORD_PARTS]):
        JOBS["part %s %s" % (_part, _size)] = lambda n=_part, z=_size: foes.part(z, n)

for _part in lords_far.SIGNS:
    JOBS["part %s g" % _part] = lambda n=_part: foes.part("g", n)
for _row in re.findall(r'"size": "(\w)", "(arms|fixed)": \["(\w+)"', open(os.path.join(A.ROOT, "scripts", "far.gd"), encoding="utf-8").read()):  # only at the size its creature has
    _part = _row[2] if _row[1] == "fixed" else "arms_" + _row[2]
    JOBS["part %s %s" % (_part, _row[0])] = lambda n=_part, z=_row[0]: foes.part(z, n)


def run(job):
    JOBS[job]()
