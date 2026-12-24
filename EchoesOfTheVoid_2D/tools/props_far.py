"""What stands about on the far worlds, from straight above. draw(kind, p, hw, hh): p is a pen at its middle, hw and hh half its size."""
import math
import random

from foes import AMBER, BLACK, BONE, BRASS, CYAN, HOTTEST, IRON, STONE, WHITE, on, spikes
from lords import S2, T
from make_art import STEEL, ramp

WOOD = ramp("7c5c3c", "ac8858", "4c3624")
CLOTH = ramp("b8503c", "e88860", "702c28")
SAIL = ramp("d8b884", "fff0c8", "94704c")
WAX = ramp("c48c30", "f4c868", "7c5018")
HONEY = ramp("f0a828", "ffe48c", "a85c10")
BASALT = ramp("303a4a", "546480", "181e28")
COPPER = ramp("b87048", "f0b080", "6c3c2c")
SPARK = ramp("88b8ff", "f0f8ff", "4878d0")
LYMPH = ramp("38a890", "a0f0d0", "1c5c50")
ENAMEL = ramp("24686c", "5cb4ac", "143c44")
BLUE = ramp("34508c", "7c9cd8", "1c2c54")
LEAF = ramp("2c7c84", "80e0d8", "184850")
PINK = ramp("d068a8", "ffb8e0", "7c3468")
VIOLET = ramp("6c78d8", "c0ccff", "3c4490")
GOLD = ramp("e0a840", "fff0a0", "946420")
LEAD = ramp("3c4050", "74809c", "1c1e28")
NIGHT = ramp("22222a", "4c4c5c", "101014")
PALE = ramp("b8b4c8", "ffffff", "6c6880")
PAPER = ramp("d8c8a0", "fff8e0", "94845c")
BOOKS = (ramp("8c3c40", "c87070", "50242c"), ramp("34508c", "7c9cd8", "1c2c54"), ramp("4c6c48", "88ac78", "2c4030"), ramp("a07c40", "d8b470", "5c4424"))


def ngon(n, r, turn=0.0, x=0.0, y=0.0, sq=1.0):
    return [(x + math.cos(turn + i * T / n) * r, y + math.sin(turn + i * T / n) * r * sq) for i in range(n)]


def lump(seed, rx, ry, n=9, rough=0.24):
    rnd = random.Random(seed)
    return [(math.cos(i * T / n) * rx * (1 - rnd.random() * rough), math.sin(i * T / n) * ry * (1 - rnd.random() * rough)) for i in range(n)]


def box(p, x0, y0, x1, y1, r):
    p.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], r, flat=True)


def kitemast(p, w, h):
    p.oval(0, 0, 9, 9, STONE, n=8)
    for a in (0.5, 2.6, 4.7):
        p.limb((0, 0), on(a, w), 1.0, 0.8, WOOD)
    k = (w * 0.3, -h * 0.2)
    p.poly([(k[0] + 9, k[1] - 7), (k[0] - 1, k[1] - 11), (k[0] - 11, k[1] + 5), (k[0] + 3, k[1] + 5)], CLOTH, flat=True)
    p.limb((k[0] + 9, k[1] - 7), (k[0] - 11, k[1] + 5), 0.8, 0.8, SAIL)
    p.limb((k[0] - 11, k[1] + 5), (k[0] - 16, k[1] + 11), 1.0, 0.5, SAIL)
    p.oval(0, 0, 4, 4, WOOD)


def cairn(p, w, h):
    p.poly(lump(3, w, h), STONE)
    p.poly([(x - 1, y - 1) for x, y in lump(4, w * 0.72, h * 0.72)], ramp("a09078", "d8c8a8", "5c5044"))
    p.poly([(x - 2, y - 2) for x, y in lump(5, w * 0.46, h * 0.46, 7)], STONE)
    p.oval(-2, -3, w * 0.2, h * 0.2, SAIL)
    p.limb((5, 4), (14, 9), 1.0, 0.6, CLOTH)


def drumstone(p, w, h):
    p.oval(0, 0, w, h, STONE, n=14)
    p.oval(-1, -1, w * 0.84, h * 0.84, CLOTH, n=20)
    p.oval(-1, -1, w * 0.74, h * 0.74, SAIL, n=20)
    for r in (0.5, 0.3):
        for i in range(24):
            a = i * T / 24
            p.limb((math.cos(a) * w * r - 1, math.sin(a) * h * r - 1), (math.cos(a + T / 24) * w * r - 1, math.sin(a + T / 24) * h * r - 1), 0.7, 0.7, CLOTH, edge=False)
    for i in range(10):
        a = i * T / 10
        p.oval(math.cos(a) * w * 0.9, math.sin(a) * h * 0.9, 1.6, 1.6, WOOD)


def comb(p, w, h):
    i = 0
    for q in range(-2, 3):
        for r in range(-2, 3):
            x, y = 14 * (q + r / 2), 12 * r
            if abs(x) < w - 6 and abs(y) < h - 5:
                p.poly(ngon(6, 8.4, T / 12, x, y), WAX, flat=True)
                p.poly(ngon(6, 5, T / 12, x, y), HONEY if (q * 3 + r * 5) % 4 == 0 else BLACK if (q + r) % 3 == 0 else WAX, flat=True, edge=False)
                i += 1


def cocoon(p, w, h):
    p.oval(0, 0, w * 0.92, h * 0.95, SAIL)
    for i in range(6):
        y = -h * 0.72 + i * h * 0.29
        k = math.sqrt(max(0.05, 1 - (y / h) ** 2)) * w * 0.86
        p.limb((-k, y + 3), (k, y - 3), 1.2, 1.2, WAX, edge=False)
    p.oval(-1, 2, w * 0.36, h * 0.34, HONEY, edge=False)
    p.oval(-2, 0, w * 0.15, h * 0.16, HOTTEST, edge=False)
    for s in S2:
        p.limb((s * w * 0.5, -h * 0.7), (s * w * 0.95, -h * 0.97), 1.4, 0.6, SAIL)
        p.limb((s * w * 0.5, h * 0.7), (s * w * 0.95, h * 0.97), 1.4, 0.6, SAIL)


def waxspire(p, w, h):
    p.poly(lump(9, w, h, 8, 0.14), WAX)
    for k in (0.72, 0.48):
        p.poly([(x - (1 - k) * 4, y - (1 - k) * 5) for x, y in lump(int(k * 100), w * k, h * k, 8, 0.14)], WAX)
    p.oval(-3, -4, 4, 4, HONEY)
    p.oval(-3.4, -4.6, 1.8, 1.8, HOTTEST, edge=False)


def rodmast(p, w, h):
    for i in range(3):
        p.limb((0, 0), on(i * T / 3 + 0.5, w * 0.94), 2.2, 1.8, IRON)
        p.oval(*on(i * T / 3 + 0.5, w * 0.86), 3, 3, STEEL)
    for r, m in ((10, COPPER), (7.6, BLACK), (6, COPPER)):
        p.oval(0, 0, r, r, m, n=16)
    p.oval(0, 0, 3.6, 3.6, SPARK)
    p.oval(-0.6, -0.6, 1.4, 1.4, WHITE, edge=False)


def capacitor(p, w, h):
    box(p, -w, -h, w, h, IRON)
    box(p, -w + 3, -h + 3, w - 3, h - 3, BASALT)
    for x in (-w * 0.55, 0, w * 0.55):
        for y in (-h * 0.42, h * 0.42):
            p.oval(x, y, 6.6, 6.6, COPPER, n=16)
            p.oval(x, y, 4.4, 4.4, BLACK, n=16)
            p.oval(x, y, 2.4, 2.4, SPARK, edge=False)
    for y in (-h * 0.42, h * 0.42):
        p.limb((-w * 0.55, y), (w * 0.55, y), 0.7, 0.7, SPARK, edge=False)


def hexstone(p, w, h):
    for x, y, r, m in ((-w * 0.42, h * 0.28, 0.44, BASALT), (w * 0.44, h * 0.3, 0.42, BASALT), (w * 0.36, -h * 0.42, 0.44, BASALT), (-w * 0.34, -h * 0.36, 0.5, BASALT), (0, 0, 0.42, ramp("44526a", "7888a8", "242c3a"))):
        p.poly(ngon(6, w * r, T / 12, x, y), m)
        p.poly(ngon(6, w * r * 0.72, T / 12, x - 1, y - 1), ramp("3c485c", "64748c", "242c38"), edge=False)


def vertebra(p, w, h):
    for s in S2:
        p.poly([(-4, s * 4), (w * 0.3, s * h * 0.95), (w * 0.52, s * h * 0.84), (9, s * 4)], BONE)
        p.poly([(-7, s * 5), (-w * 0.86, s * h * 0.62), (-w * 0.6, s * h * 0.3)], BONE)
    p.limb((0, 0), (w * 0.94, 0), 5, 2.0, BONE)
    p.oval(-6, 0, 14, 13, BONE)
    p.oval(-6, 0, 7, 6.4, BLACK)
    p.oval(-6, 0, 3, 2.6, LYMPH, edge=False)


def tooth(p, w, h):
    p.poly(lump(12, w, h, 8, 0.1), ramp("7c5460", "b08088", "482c38"))
    p.poly([(-w * 0.62, -h * 0.6), (w * 0.5, -h * 0.66), (w * 0.66, h * 0.4), (0, h * 0.7), (-w * 0.7, h * 0.34)], BONE)
    p.poly([(-w * 0.3, -h * 0.3), (w * 0.24, -h * 0.34), (0, h * 0.18)], WHITE, edge=False)


def ribarch(p, w, h):
    for i, x in enumerate((-0.86, -0.43, 0.0, 0.43, 0.86)):
        k = 0.94 - abs(x) * 0.18
        p.limb((x * w, -h * k), (x * w + 3, 0), 2.8, 3.4, BONE)
        p.limb((x * w + 3, 0), (x * w, h * k), 3.4, 1.0, BONE)
    p.limb((-w * 0.94, 0), (w * 0.94, 0), 4.0, 3.2, BONE)
    for x in (-0.6, -0.2, 0.2, 0.6):
        p.oval(x * w, 0, 1.6, 1.6, LYMPH, edge=False)


def gear(p, w, h):
    for i in range(12):
        a = i * T / 12
        p.poly([on(a - 0.17, w * 0.8), on(a - 0.1, w * 0.98), on(a + 0.1, w * 0.98), on(a + 0.17, w * 0.8)], BRASS)
    p.oval(0, 0, w * 0.82, w * 0.82, BRASS, n=24)
    p.oval(0, 0, w * 0.6, w * 0.6, BLACK, n=24)
    for i in range(3):
        a = i * T / 3 + 0.4
        p.limb(on(a, w * 0.68), on(a + math.pi, w * 0.68), 2.6, 2.6, BRASS)
    p.oval(0, 0, w * 0.26, w * 0.26, BRASS)
    p.oval(0, 0, w * 0.12, w * 0.12, CYAN)


def pendulumcase(p, w, h):
    box(p, -w, -h, w, h, WOOD)
    box(p, -w + 3, -h + 3, w - 3, h - 3, ramp("503828", "7c5c40", "2c2018"))
    p.oval(0, -h * 0.5, w * 0.72, w * 0.72, BRASS, n=20)
    p.oval(0, -h * 0.5, w * 0.56, w * 0.56, PAPER, n=20)
    p.limb((0, -h * 0.5), (5, -h * 0.5 - 5), 0.9, 0.9, BLACK, edge=False)
    p.limb((0, -h * 0.5), (-3, -h * 0.5 + 3), 1.1, 1.1, BLACK, edge=False)
    p.limb((0, -h * 0.1), (4, h * 0.5), 0.9, 0.9, BRASS)
    p.oval(4, h * 0.58, 6, 6, BRASS)
    p.oval(3, h * 0.55, 2, 2, HOTTEST, edge=False)


def astrolabe(p, w, h):
    p.poly(ngon(8, w * 0.98, T / 16), ENAMEL)
    for r, m in ((0.8, BRASS), (0.7, ENAMEL), (0.52, BRASS), (0.43, ENAMEL)):
        p.oval(0, 0, w * r, h * r, m, n=28)
    for i in range(8):
        p.oval(*on(i * T / 8, w * 0.75), 1.5, 1.5, CYAN if i % 2 else HOTTEST, edge=False)
    p.limb(on(0.7, w * 0.8), on(0.7 + math.pi, w * 0.8), 1.8, 1.8, BRASS)
    p.oval(*on(0.7, w * 0.47), 4.4, 4.4, AMBER)
    p.oval(*on(3.4, w * 0.26), 2.8, 2.8, BLUE)
    p.oval(0, 0, 4, 4, HOTTEST)


def bookstack(p, w, h):
    rnd = random.Random(7)
    for i, (x, y, a) in enumerate(((-w * 0.34, h * 0.26, 0.3), (w * 0.36, h * 0.3, -0.5), (w * 0.2, -h * 0.4, 1.3), (-w * 0.36, -h * 0.36, -0.2), (0, 0, 0.5))):
        for k in range(2):
            c = BOOKS[(i + k) % 4]
            t = a + k * 0.3 + rnd.random() * 0.2
            cx, cy = x - k * 1.4, y - k * 1.8
            f, s = on(t, w * 0.5), on(t + T / 4, h * 0.36)
            p.poly([(cx + f[0] + s[0], cy + f[1] + s[1]), (cx + f[0] - s[0], cy + f[1] - s[1]), (cx - f[0] - s[0], cy - f[1] - s[1]), (cx - f[0] + s[0], cy - f[1] + s[1])], c, flat=True)
        p.limb((cx - f[0] * 0.6 - s[0] * 0.5, cy - f[1] * 0.6 - s[1] * 0.5), (cx + f[0] * 0.6 - s[0] * 0.5, cy + f[1] * 0.6 - s[1] * 0.5), 0.8, 0.8, GOLD, edge=False)


def lectern(p, w, h):
    p.oval(0, 0, w * 0.7, h * 0.7, WOOD, n=8)
    p.poly([(-w * 0.92, -h * 0.56), (w * 0.92, -h * 0.56), (w * 0.8, h * 0.56), (-w * 0.8, h * 0.56)], WOOD, flat=True)
    for s in S2:
        p.poly([(s * 1, -h * 0.4), (s * w * 0.78, -h * 0.46), (s * w * 0.7, h * 0.4), (s * 1, h * 0.44)], PAPER, flat=True)
        for i in range(4):
            p.limb((s * 4, -h * 0.24 + i * 4), (s * w * 0.6, -h * 0.28 + i * 4), 0.5, 0.5, BLUE, edge=False)
    p.oval(w * 0.66, -h * 0.78, 2.6, 2.6, HOTTEST)


def globe(p, w, h):
    p.oval(0, 0, w * 0.98, h * 0.98, BRASS, n=28)
    p.oval(0, 0, w * 0.86, h * 0.86, WOOD, n=28)
    p.oval(-0.5, -0.5, w * 0.72, h * 0.72, BLUE, n=28)
    for x, y, s in ((-7, -5, 7), (6, -8, 5), (4, 7, 8), (-9, 8, 4)):
        p.poly(ngon(7, s, x, x, y, 0.8), ramp("7c8c58", "b8c888", "485838"), edge=False)
    p.limb(on(2.2, w * 0.88), on(2.2 + math.pi, w * 0.88), 1.1, 1.1, BRASS)
    p.oval(-8, -9, 3, 2, WHITE, edge=False)


def prism(p, w, h):
    p.poly([(0, -h * 0.98), (w * 0.92, h * 0.5), (0, h * 0.96), (-w * 0.92, h * 0.5)], LEAF, flat=True)
    p.poly([(0, -h * 0.9), (w * 0.8, h * 0.44), (0, h * 0.16)], VIOLET, flat=True, edge=False)
    p.poly([(0, -h * 0.9), (-w * 0.8, h * 0.44), (0, h * 0.16)], ramp("70d8d8", "e0fffc", "34888c"), flat=True, edge=False)
    p.poly([(-w * 0.8, h * 0.48), (0, h * 0.2), (w * 0.8, h * 0.48), (0, h * 0.88)], PINK, flat=True, edge=False)
    p.limb((0, -h * 0.9), (0, h * 0.18), 0.7, 0.7, WHITE, edge=False)


def pane(p, w, h):
    box(p, -w, -h * 0.72, w, h * 0.72, LEAD)
    cs = (PINK, LEAF, GOLD, VIOLET, PINK)
    for i in range(5):
        x0 = -w + 3 + i * (w * 2 - 6) / 5
        x1 = x0 + (w * 2 - 6) / 5 - 2
        p.poly([(x0, -h * 0.52), (x1, -h * 0.52), (x1, h * (0.1 + 0.2 * (i % 2))), (x0, h * (0.3 - 0.2 * (i % 2)))], cs[i], flat=True, edge=False)
        p.poly([(x0, h * (0.42 - 0.2 * (i % 2))), (x1, h * (0.22 + 0.2 * (i % 2))), (x1, h * 0.52), (x0, h * 0.52)], cs[(i + 2) % 5], flat=True, edge=False)
        p.limb((x0 + 2, -h * 0.4), (x0 + 5, -h * 0.4), 0.7, 0.7, WHITE, edge=False)


def glassflower(p, w, h):
    for i in range(6):
        a = i * T / 6 + 0.26
        p.poly([on(a, w * 0.96), on(a + 0.36, w * 0.6), on(a, w * 0.2), on(a - 0.36, w * 0.6)], LEAF if i % 2 else VIOLET, flat=True)
    for i in range(6):
        a = i * T / 6 - 0.26
        p.poly([on(a, w * 0.7), on(a + 0.36, w * 0.4), on(a, w * 0.1), on(a - 0.36, w * 0.4)], PINK, flat=True)
        p.limb(on(a, w * 0.2), on(a, w * 0.6), 0.5, 0.5, WHITE, edge=False)
    p.oval(0, 0, w * 0.2, w * 0.2, HOTTEST)


def mourner(p, w, h):
    p.poly(ngon(8, w * 0.98, T / 16), NIGHT)
    p.poly([(w * 0.1, -h * 0.72), (w * 0.72, -h * 0.26), (w * 0.72, h * 0.26), (w * 0.1, h * 0.72), (-w * 0.6, h * 0.6), (-w * 0.82, 0), (-w * 0.6, -h * 0.6)], PALE)
    for s in S2:
        p.limb((-w * 0.1, s * h * 0.5), (w * 0.62, s * h * 0.12), 3.6, 2.6, PALE)
        p.limb((-w * 0.6, s * h * 0.3), (0, s * h * 0.2), 0.8, 0.8, NIGHT, edge=False)
    p.oval(w * 0.24, 0, 7, 7, PALE)
    p.oval(w * 0.34, 0, 4.4, 4.8, BLACK, edge=False)


def blackstele(p, w, h):
    box(p, -w, -h, w, h, NIGHT)
    box(p, -w + 3, -h + 3, w - 3, h - 3, BLACK)
    for i in range(7):
        y = -h * 0.62 + i * h * 0.17
        k = w * (0.3 + (i * 5 % 4) * 0.1)
        p.limb((-k, y), (k, y), 0.6, 0.6, PALE, edge=False)
    p.oval(0, h * 0.72, 4, 4, PALE)
    p.oval(1, h * 0.72, 3.4, 3.4, BLACK, edge=False)


def lamppost(p, w, h):
    p.poly(ngon(8, w * 0.94, T / 16), NIGHT)
    p.poly(ngon(8, w * 0.7, T / 16), LEAD)
    p.oval(0, 0, w * 0.5, h * 0.5, GOLD)
    p.oval(-0.5, -0.5, w * 0.36, h * 0.36, HOTTEST, edge=False)
    p.oval(-1, -1, w * 0.17, h * 0.17, WHITE, edge=False)
    for i in range(4):
        p.limb(on(i * T / 4 + T / 8, 3), on(i * T / 4 + T / 8, w * 0.72), 0.9, 0.9, LEAD, edge=False)


KINDS = {n: f for n, f in list(globals().items()) if callable(f) and getattr(f, "__module__", "") == __name__ and n not in ("ngon", "lump", "box")}
