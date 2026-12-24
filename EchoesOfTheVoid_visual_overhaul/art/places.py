"""One landmark and two props for every planet, set on the game's own ground and lit.
python places.py out_folder [planet...]   writes <planet>.png (640x360, one picture pixel to one art pixel)"""
import math
import os
import random
import sys
from multiprocessing import Pool

import foes
import heroes
import ink
from ink import Fig, Img, Lit, Mat, chain, curve, load, noise, on

T = math.tau
PLACES = {}
_ = None


def place(key, name, story, amb, lamps=(), wear=(), at=(320, 180), size=300, props=(), crowd=(), hero=(250, 250), who="wanderer"):
    def keep(fn):
        PLACES[key] = dict(key=key, name=name, story=story, amb=amb, lamps=lamps, wear=wear, at=at, size=size, props=props, crowd=crowd, hero=hero, who=who, draw=fn)
        return fn
    return keep


PROPS = {}


def prop(key, planet, name):
    def keep(fn):
        PROPS[key] = dict(planet=planet, name=name, draw=fn)
        return fn
    return keep


def ragged(r, n, s, wild=0.2, x=0.0, y=0.0, flat=1.0):
    rnd = random.Random(s)
    return [(x + math.cos(i * T / n) * r * (1 + rnd.uniform(-wild, wild)), y + math.sin(i * T / n) * r * flat * (1 + rnd.uniform(-wild, wild))) for i in range(n)]


def box(p, x, y, w, h, mat, z=_, bevel=2.0, a=0.0, grain=0.0):
    c = [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)]
    p.plate([(x + u * math.cos(a) - v * math.sin(a), y + u * math.sin(a) + v * math.cos(a)) for u, v in c], mat, z, bevel, grain=grain + a)


def beam(p, a, b, w, mat, z=_, bevel=1.4):
    t = math.atan2(b[1] - a[1], b[0] - a[0])
    box(p, (a[0] + b[0]) / 2, (a[1] + b[1]) / 2, math.hypot(b[0] - a[0], b[1] - a[1]), w, mat, z, bevel, t)


# ---- Ashen ruins: the bell
R_ST, R_WD, R_BR = Mat("stone", "7c7e72", "4a6c44", 0.4, 8), Mat("wood", "66503c", "4a6c44", 0.3, 6), Mat("iron", "a07c3c", "3f7f70", 0.46, 8)


@place("ruins", "The bell that came down", "It fell through three floors. The pilgrims' path now goes round it, worn as deep as the old one.", (0.74, 0.80, 0.86),
       lamps=[(196, 86, 92, "ffb060", 0.85), (508, 262, 80, "ffb060", 0.7)], wear=[([(0, 210), (120, 240), (210, 300), (380, 316), (500, 240), (640, 200)], 15, 1.18)], at=(330, 160),
       props=[("candles", 196, 86), ("candles", 508, 262), ("bench", 120, 150), ("bench", 560, 120), ("bench", 96, 300)], crowd=[("crowd", 450, 250), ("crowd", 480, 220), ("crowd", 430, 300), ("striker", 520, 180), ("heavy", 90, 210)], hero=(250, 292))
def f(p):
    for s in range(9):
        x, y = on(s * 0.7 + 0.3, 88 + s % 3 * 9)
        p.plate(ragged(11 + s % 4 * 3, 6, s, 0.3, x, y), R_ST, 1 + s % 3, 2.4)
    p.plate(ragged(84, 15, 3, 0.1), Mat("plain", "1c201c"), 0, 1)
    beam(p, (-104, -58), (62, 78), 17, R_WD, 3)
    p.oval(4, 2, 70, 68, R_BR, 6, high=0.55)
    p.oval(2, 0, 60, 58, Mat("iron", "8c6c34", "3f7f70", 0.5, 8), _, high=0.4)
    for r in (52, 40):
        p.oval(1, -1, r, r - 1, R_BR, _, high=0.28)
    p.oval(-1, -3, 15, 15, Mat("iron", "8c6c34", "3f7f70", 0.5, 8), _, high=0.7)
    p.tube([(-15, -14), (0, -22), (14, -14), (13, 8)], 4, R_BR, 66)
    p.pit([(16, 10), (30, 18), (38, 34), (56, 40), (66, 28), (72, 40), (50, 56), (32, 44), (22, 26)])
    p.tube([(-90, 40), (-52, 44), (-30, 26), (-6, 36), (8, 60)], [4, 6, 4, 3, 1], Mat("wood", "5c6c3c", "7c9c4c", 0.3), 50)
    beam(p, (-70, -96), (-26, -60), 12, R_WD, 40)


@prop("candles", "ruins", "Candle table")
def f(p):
    p.plate(ragged(15, 8, 2, 0.12), R_ST, 2, 3)
    for i, (x, y, r) in enumerate(((-6, -5, 3), (3, -7, 2.4), (7, 2, 3), (-3, 5, 3.4), (-9, 2, 2))):
        p.oval(x, y, r, r, Mat("wax", "d8c8a0"), 6 + i, high=1)
        if i in (0, 2, 3):
            p.lamp(x, y, 1.2, Lit("ffc070"))


@prop("bench", "ruins", "Mossed pew")
def f(p):
    beam(p, (-20, 5), (20, 1), 9, R_WD, 3)
    beam(p, (-20, -3), (20, -7), 3, R_WD, 8)
    p.plate(ragged(6, 7, 4, 0.3, 11, 0), Mat("moss", "5c8444"), _, 1)


# ---- ice: the hauler
I_HU, I_SN, I_IC = Mat("iron", "7c6c60", "a8c4d8", 0.4, 9), Mat("fur", "c0d4e4"), Mat("glass", "78b8d4")


@place("rime", "The last hauler", "Four wagons, frozen in since the winter it did not outrun. Somebody still keeps the cab warm.", (0.72, 0.84, 1.0),
       lamps=[(216, 214, 105, "ffa850", 1.0)], wear=[([(200, 230), (150, 300), (60, 340)], 9, 0.8)], at=(330, 176), size=330,
       props=[("sled", 130, 268), ("stake", 470, 262), ("stake", 520, 284), ("stake", 568, 300)], crowd=[("crowd", 420, 290), ("crowd", 452, 268), ("crowd", 400, 320), ("striker", 520, 210), ("heavy", 330, 306)], hero=(190, 290))
def f(p):
    for i, (x, y, a, w) in enumerate(((-108, 26, -0.1, 58), (-36, 14, -0.22, 66), (36, -10, -0.36, 66), (104, -46, -0.55, 60))):
        for s in (-1, 1):
            p.move(x, y, a)
            beam(p, (-w / 2 - 2, s * 25), (w / 2 + 2, s * 25), 11, Mat("iron", "4c4c58", "a8c4d8", 0.4, 6), 1)
            for k in range(8):
                p.line([(-w / 2 + k * w / 7, s * 20), (-w / 2 + k * w / 7, s * 30)], -0.35)
        box(p, 0, 0, w, 44, I_HU, 6, 4)
        if i < 3:
            box(p, w / 2 + 5, 0, 14, 8, Mat("iron", "4c4c58"), 4, 1.4)
        if i == 0:
            box(p, 4, 0, 34, 32, Mat("iron", "a8743c", "a8c4d8", 0.3, 7), 16, 3)
            p.plate([(-13, -13), (-24, -11), (-24, 11), (-13, 13)], Mat("glass", "f0b868"), 14, 1.6)
            p.lamp(-19, 0, 3, Lit("ffb860"), 8)
            p.oval(12, -8, 5, 5, Mat("iron", "4c4c58"), 24, high=1)
        else:
            for k in range(4):
                p.seam([(-w / 2 + 10 + k * 15, -20), (-w / 2 + 10 + k * 15, 20)])
        if i == 2:
            p.pit([(-20, -10), (2, -14), (12, 4), (-8, 14)], True)
        p.move(x, y, a)
        p.plate(ragged(19 + i * 6, 10, i + 3, 0.25, 6, -8 + i * 5, 0.7), I_SN, 24, 3, True, puff=0.35)
    p.move()
    p.plate(ragged(46, 12, 9, 0.2, 124, -28, 0.8), I_SN, 26, 4, True, puff=0.3)
    p.plate(ragged(24, 8, 5, 0.3, 20, 50, 0.5), I_IC, 8, 3)
    p.plate(ragged(18, 7, 6, 0.3, -66, 56, 0.5), I_IC, 6, 3)


@prop("sled", "rime", "Rope sled")
def f(p):
    for y in (-8, 8):
        p.tube([(-20, y), (14, y), (21, y * 0.6)], 1.6, Mat("wood", "8c6c50"), 2)
    for x in (-14, -5, 4):
        beam(p, (x, -9), (x, 9), 5, Mat("wood", "7c5c48", "c0d4e4", 0.3, 4), 5)
    p.plate(ragged(8, 8, 2, 0.2, -4, 0), Mat("cloth", "8c4c50", "c0d4e4", 0.3, 4), 9, 2, True, puff=0.8)


@prop("stake", "rime", "Way stake")
def f(p):
    p.oval(0, 3, 9, 7, I_SN, 1)
    p.tube([(0, 2), (3, -6)], 1.8, Mat("wood", "7c5c48"), 8, smooth=False)
    p.plate([(3, -6), (17, -9), (14, -4), (19, -1), (4, -2)], Mat("cloth", "b8584c"), 14, 0.8)


# ---- desert: the land ship
D_WD, D_SA = Mat("wood", "8c6040", "b88c5c", 0.3, 7), Mat("cloth", "d8c49c", "a8805c", 0.3, 8)


@place("dunes", "The ship that crossed no sea", "It was built here, for the rain that was promised. The sail is still up.", (1.0, 0.92, 0.80),
       lamps=[(420, 214, 70, "ffc070", 0.6)], wear=[([(60, 60), (200, 120), (420, 230), (560, 330)], 10, 0.88)], at=(318, 168), size=330,
       props=[("jars", 156, 236), ("anchor", 520, 118), ("jars", 484, 276)], crowd=[("crowd", 430, 290), ("crowd", 130, 120), ("crowd", 160, 100), ("ranged", 556, 214), ("heavy", 96, 292)], hero=(250, 290))
def f(p):
    p.plate([(-150, 6), (-110, -32), (-20, -46), (90, -36), (140, 0), (92, 34), (-20, 46), (-112, 36)], Mat("plain", "2c1c18"), 0, 1, True)
    p.tube([(-150, 6), (-60, 2), (60, 0), (142, 0)], [3, 6, 6, 3], D_WD, 2)
    for i in range(13):
        x = -118 + i * 19
        w = 44 * math.sqrt(max(0.05, 1 - (x / 158) ** 2))
        for s in (-1, 1):
            l = 1.0 if (i * 7 + s) % 5 else 0.6
            p.tube([(x, 0), (x + 3, s * w * 0.6), (x - 2, s * w * l)], [3.4, 3, 2], D_WD, 4)
    for s, a, b in ((-1, -40, 60), (1, -110, -20), (-1, -120, -60)):
        for k in range(3):
            y = s * (40 - k * 9) * (1 - abs(a + b) / 700)
            beam(p, (a + k * 5, y), (b - k * 9, y), 8, D_WD, 9 + k)
    p.tube([(18, 0), (70, -80), (96, -122)], [6, 4.4, 3], D_WD, 22)
    p.tube([(20, -92), (112, -52)], 3, D_WD, 40, smooth=False)
    p.plate([(24, -88), (108, -52), (124, -8), (80, 18), (60, -8), (30, 4), (10, -40)], D_SA, 34, 3, True, puff=0.25, grain=0.5)
    p.pit([(66, -30), (84, -26), (78, -10)], True)
    for q in ((24, -88), (108, -52)):
        p.line([q, (q[0] + 10, 60)], "5c4430")
    p.plate(ragged(52, 12, 4, 0.2, -118, 34, 0.5), Mat("hide", "7c5638"), 12, 4, True, puff=0.2)


@prop("jars", "dunes", "Rain jars, never filled")
def f(p):
    for x, y, r in ((-9, -4, 9), (8, -7, 7), (4, 8, 8.4)):
        p.oval(x, y, r, r, foes.CLA, 2, high=1)
        p.oval(x, y, r * 0.5, r * 0.5, foes.CLA, _, high=0.4)
        p.oval(x, y, r * 0.3, r * 0.3, Mat("plain", "2c1814"), _)


@prop("anchor", "dunes", "An anchor, for later")
def f(p):
    m = Mat("iron", "7c6c64", "a8623c", 0.4, 5)
    p.tube([(-22, 0), (16, 0)], 3, m, 4, smooth=False)
    p.tube([(4, -18), (15, -11), (18, 0), (15, 11), (4, 18)], [1, 3, 3.6, 3, 1], m, 5)
    p.tube([(-15, -9), (-15, 9)], 2.4, m, 7, smooth=False)


# ---- city: the tram
C_RO, C_PA = Mat("iron", "5c6c84", "7c5444", 0.3, 7), Mat("iron", "b08c3c", "6c4c3c", 0.34, 8)


@place("city", "Line 9, delayed", "Off its rail, across the road, one half still lit. The sign says it will leave shortly.", (0.56, 0.62, 0.84),
       lamps=[(250, 232, 78, "ffd890", 0.9), (320, 250, 70, "ffd890", 0.8), (500, 92, 70, "ff78cc", 0.65), (96, 90, 60, "58e0e8", 0.5)], at=(330, 176), size=340, wear=[([(420, 120), (520, 60), (640, 20)], 10, 0.6)],
       props=[("kiosk", 500, 92), ("bags", 236, 300), ("kiosk", 96, 90), ("bags", 420, 296)], crowd=[("crowd", 180, 110), ("crowd", 210, 90), ("crowd", 150, 86), ("striker", 128, 204), ("heavy", 520, 240)], hero=(292, 306))
def f(p):
    p.move(0, 0, -0.32)
    for x, w in ((-82, 118), (62, 140)):
        a = 0 if x < 0 else 0.24
        p.move(x, 10 if x < 0 else -20, -0.32 + a)
        box(p, 0, 0, w, 54, C_RO, 5, 5)
        box(p, 0, 0, w - 16, 36, C_PA, 12, 3)
        for k in range(int(w / 20)):
            q = -w / 2 + 16 + k * 20
            for s in (-1, 1):
                box(p, q, s * 23, 13, 5, Mat("glass", "f4d088" if x < 0 and k != 2 else "2c3448"), 9, 1)
                if x < 0 and k != 2:
                    p.line([(q - 5, s * 23), (q + 5, s * 23)], Lit("ffdc90"))
        for k in range(3):
            box(p, -w / 4 + k * w / 4, 0, 18, 13, Mat("iron", "3c4658"), 17, 2)
            for j in range(4):
                p.line([(-w / 4 + k * w / 4 - 6 + j * 4, -4), (-w / 4 + k * w / 4 - 6 + j * 4, 4)], -0.3)
    p.move(-11, 0, -0.2)
    box(p, 0, 0, 24, 42, Mat("hide", "343444"), 8, 1)
    for k in range(5):
        p.seam([(-9 + k * 5, -20), (-9 + k * 5, 20)])
    p.move()
    p.tube([(40, -44), (70, -84), (120, -96), (160, -130)], 1.6, Mat("plain", "1c1c28"), 30)
    p.tube([(50, -40), (62, -70), (90, -58), (100, -90)], 1.4, C_RO, 28, smooth=False)


@prop("kiosk", "city", "A kiosk that still sells one thing")
def f(p):
    box(p, 0, 0, 34, 26, C_RO, 3, 3)
    box(p, 0, -3, 28, 16, Mat("iron", "8c4c6c", "4c3c4c", 0.3, 5), 12, 2)
    box(p, 0, 12, 30, 7, Mat("cloth", "c85c94", "e4dce8", 0.4, 3), 14, 1)
    p.line([(-12, 15), (6, 15)], Lit("ff94d4"))


@prop("bags", "city", "Luggage, left in a queue")
def f(p):
    for x, y, a, h in ((-15, 0, 0.2, "7c5440"), (-2, 2, -0.1, "4c6470"), (11, 0, 0.3, "8c4448"), (22, 3, 0, "5c5470")):
        box(p, x, y, 10, 14, Mat("hide", h), 3, 2, a)
        box(p, x, y, 2, 14, Mat("hide", "3c3034"), _, 0.6, a)


# ---- jungle: the greenhouse
B_IR, B_GL = Mat("iron", "94a098", "8c5c3c", 0.34, 6), Mat("glass", "7cb4a4")


@place("bloom", "Greenhouse Four", "It kept the forest out for ninety years, then it kept it in for two.", (0.80, 0.90, 0.80),
       lamps=[(330, 170, 80, "ffe4a0", 0.55), (506, 280, 56, "e88cc0", 0.5)], wear=[([(0, 300), (150, 290), (250, 270)], 12, 0.82)], at=(334, 168), size=330,
       props=[("pots", 176, 256), ("lamp_flower", 506, 280), ("pots", 520, 100)], crowd=[("crowd", 470, 200), ("crowd", 500, 180), ("crowd", 450, 300), ("ranged", 120, 130), ("heavy", 574, 210)], hero=(232, 296))
def f(p):
    for x0, y0, w, h in ((-130, -70, 250, 140),):
        box(p, x0 + w / 2, y0 + h / 2, w, h, Mat("hide", "3c3424", "4c6434", 0.4, 8), 1, 3)
        for i in range(10):
            for j in range(5):
                if (i * 7 + j * 11) % 5 not in (1, 3) and not (3 < i < 8 and 0 < j < 4):
                    box(p, x0 + 13 + i * 25, y0 + 14 + j * 28, 22, 25, B_GL, 8 + (i + j) % 2, 1.2)
        for i in range(11):
            if i not in (5, 6):
                beam(p, (x0 + i * 25, y0 - 3), (x0 + i * 25, y0 + h + 3), 3.4, B_IR, 12, 1)
        for j in range(6):
            beam(p, (x0 - 2, y0 + j * 28), (x0 + w * (1 if j % 3 else 0.42), y0 + j * 28), 3, B_IR, 13, 1)
            if j % 3 == 0:
                beam(p, (x0 + w * 0.72, y0 + j * 28), (x0 + w + 2, y0 + j * 28), 3, B_IR, 13, 1)
    bark = Mat("wood", "6c4c38", "5e8c44", 0.3, 6)
    for i in range(8):
        t = i * 0.8 + 0.2
        p.tube([(12, 0), on(t + 0.2, 44, 12, 0), on(t - 0.1, 78 + i % 3 * 22, 12, 0)], [9, 5, 1.6], bark, 10)
    p.oval(12, 0, 17, 16, bark, 20)
    for i, (x, y, r) in enumerate(((-24, -30, 26), (18, -46, 31), (56, -18, 34), (44, 28, 30), (-2, 44, 25), (10, -4, 30), (88, 22, 20))):
        p.plate(ragged(r, 13, i, 0.16, x, y), Mat("moss", ("4c8440", "5c9848", "447c44")[i % 3], "8cb858", 0.3, 5), 26 + i * 3, 5, True, puff=0.5)


@prop("pots", "bloom", "Labelled pots")
def f(p):
    for i in range(3):
        for j in range(2):
            x, y = -13 + i * 13, -6 + j * 13
            p.oval(x, y, 5.6, 5.6, foes.CLA, 2, high=0.5)
            p.oval(x, y, 4, 4, Mat("hide", "3c2c20"), _, high=0.2)
            if (i + j) % 3:
                p.plate(ragged(5, 7, i + j, 0.4, x, y), foes.LEF, 8, 1.4, True, puff=0.6)
            p.line([(x + 3, y + 3), (x + 6, y + 5)], "f0e8d0")


@prop("lamp_flower", "bloom", "Night lamp flower")
def f(p):
    for i in range(6):
        t = i * T / 6 + 0.2
        p.plate([on(t - 0.3, 4), on(t - 0.2, 13), on(t, 17), on(t + 0.2, 13), on(t + 0.3, 4)], Mat("hide", "b85c84", "e8a0b8", 0.3, 3), 3 + i % 2, 1.4, True, puff=0.4)
    p.oval(0, 0, 4.4, 4.4, foes.LEF, 8)
    p.lamp(0, 0, 2.4, Lit("ffa8d8"))


# ---- foundry: the ladle
E_IR, E_SL = Mat("iron", "6c686c", "94502c", 0.4, 8), Mat("stone", "4c3c3c", "7c4430", 0.3, 7)


@place("ember", "The poured day", "The last shift tipped the ladle and went home. The floor has the shape of that afternoon.", (0.66, 0.62, 0.68),
       lamps=[(364, 206, 120, "ff7a2c", 0.9), (140, 120, 60, "ff9a4c", 0.5)], wear=[([(80, 300), (220, 290), (300, 250)], 10, 0.7)], at=(312, 174), size=330,
       props=[("moulds", 158, 262), ("moulds", 198, 82), ("cart", 480, 92)], crowd=[("crowd", 470, 270), ("crowd", 500, 240), ("crowd", 520, 280), ("striker", 440, 140), ("heavy", 506, 190)], hero=(236, 306))
def f(p):
    p.plate([(10, -34), (52, -46), (96, -30), (138, -36), (152, 0), (120, 26), (134, 58), (84, 52), (60, 84), (24, 54), (-6, 44)], E_SL, 1, 4, True, puff=0.12)
    p.plate([(16, -14), (60, -20), (94, -4), (104, 14), (70, 26), (44, 50), (20, 28)], Mat("stone", "7c3820", "c0582c", 0.4, 6), 6, 3, True, puff=0.1)
    p.line([(14, 6), (40, 2), (64, 12), (88, 6)], Lit("ff8a34"), 3, True)
    p.line([(40, 4), (46, 20), (40, 38)], Lit("ff8a34"), 2, True)
    p.tube([(-86, -8), (12, 6)], [58, 48], E_IR, 6, flat=0.7, smooth=False)
    for x in (-64, -28, 2):
        p.tube([(x, -58 + (x + 64) * 0.12), (x + 5, 60 - (x + 64) * 0.12)], 4, E_IR, 48, smooth=False)
        for k in range(7):
            p.rivets([(x + 2, -44 + k * 14)])
    p.oval(22, 5, 14, 44, Mat("plain", "2c1814"), 30, high=0.1)
    p.line([(24, -20), (30, 4), (26, 28)], Lit("ff6a24"), 3, True)
    p.tube([(-94, -88), (-22, -76), (-20, 88), (-92, 96)], [6, 7, 7, 6], Mat("iron", "b8862c", "7c4426", 0.36, 7), 58, smooth=False)
    for q in ([(-22, -78), (4, -112), (-10, -150)], [(-20, 88), (10, 112), (40, 104)]):
        chain(p, q, E_IR, 3.4)


@prop("moulds", "ember", "Sand moulds, one tool each")
def f(p):
    for i in range(3):
        box(p, -20 + i * 20, 0, 17, 22, Mat("wood", "5c4438"), 2, 2)
        box(p, -20 + i * 20, 0, 12, 17, Mat("stone", "7c6450"), 5, 1)
        p.pit([(-23 + i * 20, -6), (-17 + i * 20, -6), (-18 + i * 20, 6), (-22 + i * 20, 6)])


@prop("cart", "ember", "Coke cart")
def f(p):
    box(p, 0, 0, 40, 26, E_IR, 4, 4)
    box(p, 0, 0, 32, 18, Mat("plain", "241c1e"), 8, 1)
    for i in range(11):
        p.oval(-12 + i * 7 % 26, -6 + i * 5 % 13, 4.4, 4, E_SL, 9, high=0.9)
    p.tube([(20, 0), (32, 4)], 2, E_IR, 4, smooth=False)


# ---- ocean: the lighthouse
W_PL, W_RD = Mat("stone", "c4c4bc", "6c8c84", 0.26, 8), Mat("stone", "a4504c", "6c5c5c", 0.26, 8)


@place("tide", "The lamp lies down", "The tower fell along the pier it guarded. The lamp still turns, a hand above the planks.", (0.54, 0.66, 0.78),
       lamps=[(168, 224, 150, "ffe8a8", 1.0), (520, 90, 56, "7ce8d8", 0.5)], at=(322, 178), size=340, wear=[],
       props=[("nets", 476, 246), ("buoy", 520, 90), ("buoy", 250, 86)], crowd=[("crowd", 410, 260), ("crowd", 440, 290), ("crowd", 390, 100), ("ranged", 300, 300), ("heavy", 550, 196)], hero=(230, 278))
def f(p):
    for i, m in enumerate((W_PL, W_RD, W_PL, W_RD, W_PL)):
        x, y, a = 128 - i * 47, -34 + i * 14 + (6 if i == 1 else 0), -0.28 + (0.1 if i == 1 else 0)
        p.move(x, y, a)
        r = 36 - i * 3
        p.tube([(27, 0), (-20, 0)], [r + 2, r], m, 4, smooth=False, flat=0.8)
        for k in range(3):
            p.seam([(18 - k * 14, -r), (18 - k * 14, r)])
        if i in (1, 3):
            p.pit([(-3, -5), (8, -5), (8, 5), (-3, 5)])
    p.move(-122, 40, -0.28)
    box(p, 0, 0, 14, 62, Mat("iron", "5c6c74", "8c5c44", 0.3, 5), 26, 2)
    p.oval(-20, 0, 22, 23, Mat("glass", "a8c8c0"), 20, high=0.8)
    for k in range(8):
        p.line([on(k * T / 8, 9, -20, 0), on(k * T / 8, 22, -20, 0)], "4c5c60")
    p.oval(-20, 0, 9, 9, Mat("glass", "f4e4a4"), _, high=0.7)
    p.lamp(-20, 0, 5, Lit("ffecb0"))
    p.move()
    for s in range(12):
        x, y = 146 + s * 7 % 26 - 16, -84 + s * 11
        p.plate(ragged(5 + s % 3 * 2, 5, s, 0.3, x, y), W_PL if s % 3 else W_RD, 3, 2)


@prop("nets", "tide", "Net heap with floats")
def f(p):
    p.plate(ragged(21, 11, 5, 0.2, 0, 0, 0.7), Mat("scale", "5c7468", "8c8c6c", 0.3, 5), 2, 3, True, puff=0.5)
    for x, y in ((-12, -4), (-2, 6), (8, -5), (14, 5)):
        p.oval(x, y, 3.4, 3.4, Mat("wax", "c88448"), 14, high=0.9)


@prop("buoy", "tide", "Wreck buoy")
def f(p):
    p.oval(0, 0, 13, 13, W_RD, 2, high=0.7)
    p.oval(0, 0, 8, 8, Mat("iron", "8c8c88", "a05c44", 0.4, 4), _, high=0.6)
    p.oval(0, 0, 4, 4, Mat("glass", "5cb8a8"), _)
    p.lamp(0, 0, 2, Lit("8cffe4"))


# ---- rift: the two halves
V_HU, V_DK = Mat("iron", "a8a8c0", "6c5c80", 0.26, 8), Mat("iron", "4c4870", "34305c", 0.3, 7)


@place("rift", "Observatory, twice", "It was cut in two so cleanly that both halves still think they are whole.", (0.62, 0.60, 0.88),
       lamps=[(276, 160, 80, "c8a4ff", 0.75), (392, 206, 70, "c8a4ff", 0.6)], at=(330, 180), size=330,
       props=[("dish", 170, 268), ("crate", 500, 270), ("crate", 190, 90)], crowd=[("crowd", 470, 220), ("crowd", 500, 200), ("crowd", 176, 190), ("striker", 440, 300), ("heavy", 560, 130)], hero=(262, 294))
def f(p):
    for s, dx, dy, a in ((-1, -34, -10, -0.18), (1, 40, 18, 0.1)):
        p.move(dx, dy, a)
        arc = lambda r, n=13: [on(math.pi / 2 + s * -math.pi * k / (n - 1) if s > 0 else math.pi / 2 + math.pi * k / (n - 1), r) for k in range(n)]
        p.plate(arc(78), V_HU, 4, 4)
        p.plate(arc(64), Mat("plain", "1c1838"), 9, 1)
        for k in range(5):
            t = (math.pi / 2 + math.pi * (k + 0.5) / 5) if s < 0 else (math.pi / 2 - math.pi * (k + 0.5) / 5)
            p.plate([on(t - 0.25, 62), on(t + 0.25, 62), on(t + 0.22, 30), on(t - 0.22, 30)], V_HU if (k + s) % 3 else V_DK, 16 - k % 2 * 3, 2)
        p.plate(arc(20, 9), V_DK, 12, 2)
        p.line([(0, -76), (0, -44)], Lit("d8bcff"), 1)
        p.line([(0, 44), (0, 76)], Lit("d8bcff"), 1)
        if s < 0:
            p.tube([(-6, 0), (-62, -34), (-94, -52)], [11, 10, 9], V_HU, 24, smooth=False)
            p.oval(-95, -53, 4, 9, Mat("glass", "5c6cc0"), 34, a=0.5)
        else:
            p.tube([(4, 0), (34, 21)], [11, 11], V_HU, 24, smooth=False)
            p.oval(42, 26, 8, 8, V_DK, 26)
            p.lamp(48, 28, 2, Lit("c8a4ff"))
    p.move()
    for i in range(12):
        x, y = -6 + (i * 7 % 13), -92 + i * 17
        p.plate(ragged(4 + i % 3, 5, i, 0.3, x, y), V_HU if i % 2 else V_DK, 5 + i % 4, 1.6)


@prop("dish", "rift", "Dish, still listening")
def f(p):
    p.oval(0, 0, 18, 15, V_DK, 2, a=0.5, high=0.5)
    p.oval(2, -1, 14, 11, V_HU, _, a=0.5, high=0.15)
    p.tube([(0, 0), (14, -10)], 1.4, V_DK, 16, smooth=False)
    p.oval(14, -10, 2.4, 2.4, V_HU, 18)


@prop("crate", "rift", "Weightless crates")
def f(p):
    for x, y, a, z in ((-9, 4, 0.3, 6), (8, -5, -0.5, 12), (12, 11, 0.9, 3)):
        box(p, x, y, 14, 14, Mat("iron", "8c7c5c", "5c4c6c", 0.3, 4), z, 2, a)
        p.seam([on(a, -6, x, y), on(a, 6, x, y)])


# ---- steppe: the wagon house
S_FE, S_RD, S_WD = Mat("cloth", "d8c49c", "a88058", 0.3, 8), Mat("cloth", "ac4c3c"), Mat("wood", "7c5438")


@place("steppe", "The house that walked", "Eight oxen pulled it. The oxen are bones in their yokes, facing the right way.", (1.0, 0.86, 0.72),
       lamps=[(382, 200, 84, "ffb45c", 0.8)], wear=[([(640, 130), (520, 150), (420, 175)], 6, 0.76), ([(640, 176), (520, 196), (420, 218)], 6, 0.76)], at=(316, 176), size=340,
       props=[("skulls", 104, 236), ("rack", 500, 270), ("skulls", 190, 90)], crowd=[("crowd", 420, 288), ("crowd", 450, 300), ("crowd", 540, 90), ("striker", 540, 206), ("heavy", 100, 130)], hero=(296, 296))
def f(p):
    for x, y, r in ((22, -76, 22), (22, 76, 22), (106, -70, 22), (118, 82, 22)):
        p.oval(x, y, r, 7 if x != 118 else 20, S_WD, 2, high=0.5, a=0 if x != 118 else 0.3)
        p.oval(x, y, 6, 6 if x == 118 else 4, foes.IRO, _)
    box(p, 62, 0, 150, 130, S_WD, 7, 4)
    for k in range(9):
        p.seam([(-8 + k * 17, -62), (-8 + k * 17, 62)])
    p.oval(64, 0, 58, 57, S_FE, 14, high=0.6)
    for k in range(12):
        p.line([on(k * T / 12, 15, 64, 0), on(k * T / 12 + 0.05, 56, 64, 0)], -0.24)
    p.plate([on(k * T / 24, 45 + (k % 2) * 7, 64, 0) for k in range(24)], S_RD, 38, 1)
    p.oval(64, 0, 41, 40, S_FE, 42, high=0.4)
    p.oval(64, 0, 11, 11, Mat("plain", "2c1c18"), _, high=0.1)
    p.lamp(64, 0, 4, Lit("ffb860"))
    p.plate(ragged(13, 7, 2, 0.2, 92, 22), Mat("cloth", "6c7c8c"), _, 1)
    p.tube([(-14, 0), (-150, 6)], 4, S_WD, 6, smooth=False)
    bone = Mat("bone", "e0d0a8", "b08c5c", 0.3, 5)
    for i in range(3):
        x = -52 - i * 38
        beam(p, (x, -34 + i * 2), (x, 38 + i), 5, S_WD, 12)
        for s in (-1, 1):
            if (i, s) != (1, 1):
                p.tube([(x + 26, s * 23 + 3), (x - 4, s * 23 + 3)], [2, 2.4], bone, 4)
                for k in range(5):
                    p.tube([(x + 4 + k * 5, s * 23 + 3), (x + 3 + k * 5, s * 23 + 14)], [1.3, 0.8], bone, 3)
                    p.tube([(x + 4 + k * 5, s * 23 + 3), (x + 3 + k * 5, s * 23 - 8)], [1.3, 0.8], bone, 3)
                p.plate([(x - 5, s * 23 - 3), (x - 20, s * 23), (x - 20, s * 23 + 6), (x - 5, s * 23 + 9)], bone, 6, 2.4)


@prop("skulls", "steppe", "Trail marker")
def f(p):
    for x, y in ((-7, 5), (6, 6), (0, -4)):
        p.oval(x, y, 9, 8, Mat("stone", "8c7864", "b89458", 0.3, 4), 1)
    p.plate([(-3, -10), (5, -10), (4, 4), (1, 9), (-2, 4)], foes.BON, 10, 2, True, puff=0.6)
    p.tube([(-3, -8), (-11, -12), (-15, -5)], [1.8, 1.4, 0.7], foes.BON, 10)
    p.tube([(5, -8), (12, -11)], [1.8, 1.2], foes.BON, 10)


@prop("rack", "steppe", "Hide rack")
def f(p):
    beam(p, (-20, -8), (-20, 10), 3, S_WD, 3)
    beam(p, (20, -8), (20, 10), 3, S_WD, 3)
    p.plate([(-18, -8), (2, -6), (18, -9), (16, 8), (4, 5), (-8, 10), (-17, 6)], Mat("hide", "a87454", "7c4c3c", 0.3, 5), 6, 1.4)
    beam(p, (-24, -8), (24, -8), 2.4, S_WD, 12)


# ---- hive: the village in wax
H_WX, H_CO = Mat("wax", "e8c870", "c89440", 0.3, 8), Mat("wax", "b8803c", "7c4c24", 0.3, 5)


@place("hive", "The village they remember", "They were told to keep the village safe, so they made it again in wax. They are up to the third house.", (0.94, 0.84, 0.66),
       lamps=[(262, 168, 76, "ffc85c", 0.7), (420, 230, 60, "ffb040", 0.55)], at=(326, 176), size=330,
       props=[("honeypots", 156, 246), ("door", 508, 104), ("honeypots", 520, 276)], crowd=[("crowd", 440, 290), ("crowd", 470, 270), ("crowd", 120, 130), ("striker", 200, 70), ("striker", 226, 92), ("heavy", 556, 190)], hero=(256, 298))
def f(p):
    def house(x, y, w, h, a, done, z):
        p.move(x, y, a)
        box(p, 0, 0, w, h, H_WX, z, 4)
        if done:
            p.plate([(-w / 2 - 5, -h / 2 - 5), (w / 2 + 5, -h / 2 - 5), (w / 2 + 5, 0), (-w / 2 - 5, 0)], H_WX, z + 10, 3, tip=(0, -0.45))
            p.plate([(-w / 2 - 5, 0), (w / 2 + 5, 0), (w / 2 + 5, h / 2 + 5), (-w / 2 - 5, h / 2 + 5)], H_WX, z + 10, 3, tip=(0, 0.45))
            for k in range(int(w / 9)):
                for j in range(int(h / 8)):
                    p.line([(-w / 2 + k * 9 + (j % 2) * 4, -h / 2 + j * 8), (-w / 2 + k * 9 + 5 + (j % 2) * 4, -h / 2 + j * 8)], -0.24)
            box(p, w * 0.3, -h * 0.25, 11, 11, H_CO, z + 18, 2)
        else:
            box(p, 0, 0, w - 12, h - 12, Mat("plain", "4c2c14"), z + 5, 1)
            for i in range(int(w / 13)):
                for j in range(int(h / 12)):
                    if i + j < done * 2 + 3:
                        cx, cy = -w / 2 + 13 + i * 12 + (j % 2) * 6, -h / 2 + 12 + j * 11
                        if cx < w / 2 - 6:
                            p.plate([on(k * T / 6 + 0.5, 6.4, cx, cy) for k in range(6)], H_CO, z + 7 + (i * 5 + j) % 3, 1.4)
                            p.oval(cx, cy, 3, 3, Mat("glass", "f0a02c") if (i + j) % 3 == 0 else Mat("plain", "4c2c14"), _, high=0.1)
        p.move()
    house(-78, -18, 88, 72, -0.12, True, 3)
    house(26, -44, 76, 60, 0.1, False, 3)
    house(96, 46, 86, 62, 0.3, True, 3)
    p.plate(ragged(30, 11, 4, 0.2, 128, 60, 0.8), H_WX, 20, 4, True, puff=0.4)
    p.plate(ragged(24, 10, 7, 0.25, -8, 54, 0.7), Mat("glass", "e89820"), 1, 2, True)
    for k in range(5):
        p.tube([(-116 + k * 16, 26), (-118 + k * 17, 40 + k * 5 % 13)], [4, 2], H_WX, 6)


@prop("honeypots", "hive", "Sealed pots")
def f(p):
    for x, y, r in ((-8, -5, 9), (8, 0, 10), (-5, 10, 7)):
        p.oval(x, y, r, r, H_CO, 2, high=0.9)
        p.oval(x, y, r * 0.6, r * 0.6, H_WX, _, high=0.4)


@prop("door", "hive", "A door for later")
def f(p):
    box(p, 0, 0, 20, 34, H_WX, 2, 3, 0.2)
    for y in (-8, 7):
        box(p, y * -0.2, y, 13, 11, H_WX, _, 1.4, 0.2)
    p.oval(6, 2, 1.6, 1.6, H_CO, _)


# ---- thunder: the pylon
K_ST, K_CE = Mat("iron", "6c7898", "7c5444", 0.3, 7), Mat("wax", "dcd8cc")


@place("thunder", "Tower 311", "The storm took it down in one night. The storm has come back every night since, to check.", (0.58, 0.64, 0.86),
       lamps=[(196, 236, 110, "a8d8ff", 0.95)], at=(330, 176), size=340, wear=[([(120, 280), (190, 240), (230, 230)], 12, 0.5)],
       props=[("spools", 300, 290), ("hut", 262, 104), ("spools", 470, 268)], crowd=[("crowd", 400, 280), ("crowd", 430, 300), ("crowd", 560, 150), ("striker", 460, 110), ("heavy", 556, 206)], hero=(262, 296))
def f(p):
    top, bot = (-130, 44), (128, -52)
    a = math.atan2(bot[1] - top[1], bot[0] - top[0])
    p.move(0, -4, a)
    n = 9
    edge = lambda k, s: (-136 + k * 31, s * (7 + k * 4.4))
    for k in range(n - 1):
        beam(p, edge(k, -1), edge(k + 1, 1), 3, K_ST, 6)
        beam(p, edge(k, 1), edge(k + 1, -1), 3, K_ST, 9)
        beam(p, edge(k, -1), edge(k, 1), 3, K_ST, 12)
    for s in (-1, 1):
        beam(p, edge(0, s), edge(n - 1, s), 6, K_ST, 14, 2)
    for x, l in ((-100, 50), (-62, 66), (-24, 54)):
        beam(p, (x, -l), (x + 4, l if x != -62 else 30), 6, K_ST, 20, 2)
        for s in (-1, 1):
            if not (x == -62 and s == 1):
                for j in range(4):
                    p.oval(x - 7 - j * 6, s * l * 0.94, 3.4, 5.4, K_CE, 18, high=0.8)
    for x, y in ((112, 48), (112, -48)):
        box(p, x + 8, y, 26, 24, Mat("stone", "8c8c94", "5c6470", 0.3, 6), 4, 4, 0.4)
    p.move()
    p.tube([(-86, 86), (-110, 110), (-130, 88), (-126, 62)], [1.6, 1.6, 1.5, 1.5], Mat("chitin", "34384c"), 6)
    p.oval(-126, 60, 3.4, 3.4, foes.COP, 8)
    p.line([(-126, 60), (-134, 56), (-131, 50), (-142, 44)], Lit("e4f4ff"))
    p.lamp(-126, 60, 2.6, Lit("c8ecff"))
    p.tube([(-6, -70), (30, -104), (90, -96), (150, -124)], 1.6, Mat("chitin", "34384c"), 16)


@prop("spools", "thunder", "Cable drum")
def f(p):
    p.oval(0, 0, 18, 18, Mat("wood", "7c6050"), 2, high=0.3)
    p.oval(0, 0, 11, 11, foes.COP, _, high=0.7)
    p.oval(0, 0, 4, 4, Mat("plain", "1c1c28"), _)
    p.tube([(10, 6), (22, 14), (30, 8)], 1.4, foes.COP, 3)


@prop("hut", "thunder", "Lineman's hut")
def f(p):
    p.plate([(-24, -18), (24, -18), (24, 0), (-24, 0)], K_ST, 8, 2, tip=(0, -0.4))
    p.plate([(-24, 0), (24, 0), (24, 18), (-24, 18)], K_ST, 8, 2, tip=(0, 0.4))
    for x in range(-18, 24, 8):
        p.seam([(x, -17), (x, 17)])
    p.oval(13, -9, 4, 4, foes.COP, 14, high=1)


# ---- marrow: the workshop in the ribs
M_BO, M_OL = Mat("bone", "e4d4ac", "b08c68", 0.24, 8), Mat("bone", "b89c78", "7c5c4c", 0.3, 6)


@place("marrow", "The mending room", "Something very large lay down here and was taken in for repair. The bench is still set out.", (0.84, 0.78, 0.80),
       lamps=[(330, 176, 96, "7cf0d4", 0.75), (118, 262, 48, "7cf0d4", 0.4)], at=(326, 176), size=340, wear=[([(100, 300), (210, 270), (300, 200)], 9, 0.8)],
       props=[("jar", 118, 262), ("trolley", 500, 278), ("jar", 540, 96)], crowd=[("crowd", 440, 290), ("crowd", 470, 300), ("crowd", 150, 100), ("striker", 556, 200), ("heavy", 96, 172)], hero=(262, 300))
def f(p):
    p.tube([(-150, 8), (-60, -4), (40, -2), (150, -26)], [7, 11, 11, 7], M_OL, 4)
    for i in range(14):
        x = -140 + i * 21
        y = 6 - i * 0.7 - max(0, i - 9) * 4
        p.oval(x, y, 10, 13, M_BO, 14, high=0.7)
        p.tube([(x, y), (x + 5, y - 20)], [4, 1.4], M_BO, 16)
    for i in range(11):
        x = -112 + i * 22
        l = 88 * math.sin(0.55 + i * 0.22)
        for s in (-1, 1):
            if (i, s) in ((3, 1), (4, 1), (8, -1)):
                p.tube([(x, 4), (x - 4, s * 24)], [5, 5], M_OL, 9)
                continue
            p.tube([(x, 2), (x - 9, s * l * 0.62), (x + 5, s * l)], [5, 5.6, 2.4], M_BO, 10)
            if i % 4 == 1:
                q = (x - 9, s * l * 0.6)
                box(p, q[0], q[1], 13, 15, Mat("iron", "b8c0c0", "8c5044", 0.3, 4), 20, 2)
                p.rivets([(q[0] - 3, q[1] - 4), (q[0] + 3, q[1] + 4)])
    box(p, -34, 48, 56, 22, Mat("iron", "98a4a8", "7c5048", 0.3, 6), 18, 2, 0.08)
    for x in (-54, -46, -38, -30):
        p.tube([(x, 44), (x + 2, 54)], 1.2, foes.BRA, 24, smooth=False)
    p.oval(-16, 49, 6, 5, foes.GRI, 24)
    p.oval(4, -2, 9, 9, Mat("glass", "4cb8a0"), 30, high=0.9)
    p.lamp(4, -2, 4, Lit("8cffe4"))


@prop("jar", "marrow", "Specimen jar")
def f(p):
    p.oval(0, 0, 11, 11, Mat("glass", "5cb0a0"), 2, high=0.9)
    p.oval(0, 0, 7, 7, M_OL, _, high=0.4)
    p.oval(0, 0, 3, 3, Mat("iron", "98a4a8"), _)
    p.lamp(5, 5, 1.4, Lit("8cffe4"))


@prop("trolley", "marrow", "Parts trolley")
def f(p):
    box(p, 0, 0, 42, 24, Mat("iron", "98a4a8", "7c5048", 0.3, 5), 3, 3)
    p.tube([(-15, -5), (4, -4)], 2.4, M_BO, _, smooth=False)
    p.tube([(-12, 5), (0, 6)], 2, M_BO, _, smooth=False)
    p.oval(12, 1, 6, 5.4, M_BO, _, high=0.9)
    p.pit([(14, -2), (16, 0), (13, 1)])


# ---- orrery: the dropped world
O_BR, O_ST = Mat("iron", "c4963c", "5c7c6c", 0.3, 8), Mat("iron", "8c989c", "7c5c48", 0.26, 7)


@place("orrery", "One world short", "The arm let go of it on a Tuesday. Everything else is still kept in time with where it should be.", (0.74, 0.84, 0.88),
       lamps=[(396, 190, 90, "ffd08c", 0.65), (146, 254, 50, "ffd08c", 0.5)], at=(326, 178), size=340, wear=[([(560, 60), (470, 120), (410, 170)], 9, 0.7)],
       props=[("cogs", 146, 254), ("weights", 570, 300), ("cogs", 196, 82)], crowd=[("crowd", 260, 100), ("crowd", 290, 86), ("crowd", 520, 160), ("striker", 480, 230), ("heavy", 100, 156)], hero=(268, 300))
def f(p):
    p.oval(-104, -50, 44, 44, O_BR, 3, high=0.25)
    foes.cog(p, -104, -50, 36, 16, O_ST, 14, 0.1)
    p.oval(-104, -50, 14, 14, O_BR, 20)
    p.tube([(-104, -50), (-18, -14)], 9, O_BR, 26, smooth=False)
    p.tube([(-26, -18), (4, -20)], [6, 3], O_BR, 24, smooth=False)
    p.tube([(-22, -14), (0, 0)], [6, 3], O_BR, 24, smooth=False)
    p.plate(ragged(82, 16, 6, 0.07, 76, 18), Mat("plain", "141c24"), 0, 1)
    sea, land = Mat("chitin", "3c7c94", "6c9cac", 0.2, 8), Mat("stone", "a8a068", "6c8c54", 0.4, 6)
    p.oval(72, 14, 68, 66, sea, 4, high=0.8)
    for x, y, r, s in ((40, -10, 22, 1), (82, 32, 26, 2), (98, -22, 14, 3), (52, 44, 11, 4)):
        p.plate(ragged(r, 14, s + 3, 0.34, x, y), land, _, 1.6, True)
    for k in range(-2, 3):
        p.line([(72 + math.cos(t * 0.2) * 66 * math.cos(k * 0.5), 14 + 60 * math.sin(k * 0.5) + math.sin(t * 0.2) * 7) for t in range(0, 16)], -0.16)
    p.pit([(66, -54), (74, -30), (62, -14), (80, 4), (72, 24), (88, 42), (82, 22), (94, 2), (76, -14), (88, -34), (78, -54)])
    for x, y, r in ((78, -28, 4), (74, 8, 5), (82, 26, 3)):
        foes.cog(p, x, y, r + 2, 7, O_BR, 60)
    for i, (x, y, r) in enumerate(((150, 60, 12), (140, 90, 9), (-20, 70, 10), (-6, 92, 6))):
        foes.cog(p, x, y, r, 9, O_BR if i % 2 else O_ST, 3, i)


@prop("cogs", "orrery", "Spare teeth")
def f(p):
    foes.cog(p, -6, 0, 17, 12, O_BR, 2)
    p.oval(-6, 0, 5, 5, Mat("plain", "141c24"), _)
    foes.cog(p, 11, 9, 9, 8, O_ST, 6, 0.3)
    foes.cog(p, 10, -9, 7, 7, O_BR, 6)


@prop("weights", "orrery", "Clock weights")
def f(p):
    for x, y in ((-12, 0), (0, 4), (12, -2)):
        p.tube([(x, y - 9), (x, y + 9)], 5, O_BR, 3, smooth=False)
        p.oval(x, y - 9, 3, 3, O_ST, 9)


# ---- archive: the index
A_WD, A_PA = Mat("wood", "8c5c3c", "5c3c30", 0.3, 8), Mat("paper", "e4d8bc")


@place("archive", "The fallen index", "Every book in the world could be found from here. Then it fell over, and now nothing can.", (0.80, 0.76, 0.78),
       lamps=[(188, 236, 84, "ffc478", 0.85), (520, 100, 56, "ffc478", 0.6)], at=(326, 176), size=340, wear=[([(60, 60), (180, 150), (200, 240)], 9, 0.86)],
       props=[("desk", 172, 250), ("stack", 500, 262), ("stack", 150, 100), ("desk", 536, 96)], crowd=[("crowd", 430, 290), ("crowd", 400, 300), ("crowd", 560, 180), ("striker", 470, 200), ("heavy", 92, 176)], hero=(268, 300))
def f(p):
    rnd = random.Random(5)
    for i in range(85):
        t = rnd.uniform(-0.4, 1.7)
        d = rnd.uniform(40, 160) * (0.6 + 0.4 * rnd.random())
        x, y = on(t, d, -10, -28)
        box(p, x, y, 11, 8, A_PA if rnd.random() < 0.85 else Mat("paper", "c89c84"), 1 + i * 0.05, 0.7, rnd.uniform(0, 3))
    p.move(-34, -40, -0.2)
    box(p, 0, 0, 200, 62, A_WD, 7, 4)
    box(p, 104, 0, 16, 72, A_WD, 12, 4)
    box(p, -104, 0, 14, 72, A_WD, 12, 4)
    for i in range(12):
        for j in range(4):
            x, y = -88 + i * 16, -22 + j * 15
            if (i * 5 + j * 3) % 11 == 0:
                p.pit([(x - 6, y - 5), (x + 6, y - 5), (x + 6, y + 5), (x - 6, y + 5)])
            else:
                box(p, x, y, 13, 12, A_WD, 14 + (i * 7 + j) % 3, 1.4)
                p.line([(x - 2, y - 2), (x + 3, y - 2)], "e4d8bc")
                p.rivets([(x, y + 2)], "d8a850")
    for i, (x, l) in enumerate(((-40, 34), (8, 48), (56, 26))):
        box(p, x, 31 + l / 2, 13, l, A_WD, 8, 1.6)
        box(p, x, 31 + l / 2, 9, l - 4, A_PA, 11, 0.8, grain=0)
    p.move()
    p.tube([(80, 40), (150, 84)], 2.4, A_WD, 9, smooth=False)
    p.tube([(88, 28), (158, 72)], 2.4, A_WD, 9, smooth=False)
    for k in range(6):
        x, y = 88 + k * 12, 38 + k * 7.6
        p.tube([(x - 3, y + 6), (x + 5, y - 6)], 1.7, A_WD, 8, smooth=False)


@prop("desk", "archive", "Reading desk")
def f(p):
    box(p, 0, 0, 40, 24, A_WD, 5, 3)
    box(p, -7, 1, 11, 14, A_PA, _, 1, 0.1)
    box(p, 4, 1, 11, 14, A_PA, _, 1, 0.1)
    p.oval(15, -5, 4.4, 4.4, Mat("iron", "c89c4c"), _, high=0.9)
    p.lamp(15, -5, 2.4, Lit("ffc878"))


@prop("stack", "archive", "Returned, not yet shelved")
def f(p):
    for i, (x, y, a, h) in enumerate(((-9, 3, 0.2, "8c4c40"), (8, 5, -0.4, "4c6470"), (-2, -5, 0.7, "6c5c3c"), (5, -3, 0.1, "7c4c64"))):
        box(p, x, y, 22, 16, Mat("hide", h), 2 + i * 5, 2, a)
        p.line([on(a + 1.57, 8, *on(a, -9, x, y)), on(a + 1.57, 8, *on(a, 9, x, y))], "e4d8bc")


# ---- glass: the unfinished window
G_LE = Mat("iron", "5c6480", "3c4460", 0.24, 5)


@place("glass", "The window nobody saw", "Laid out on trestles, two thirds done. The missing pieces are all the same blue.", (0.80, 0.80, 0.92),
       lamps=[(500, 150, 90, "ff9c58", 0.6), (310, 170, 90, "ffffff", 0.4)], at=(306, 178), size=340,
       props=[("racks", 130, 254), ("stool", 224, 288), ("racks", 496, 286)], crowd=[("crowd", 430, 300), ("crowd", 150, 110), ("crowd", 120, 130), ("ranged", 100, 190), ("heavy", 560, 220)], hero=(286, 304))
def f(p):
    wood = Mat("wood", "8c7468", "5c5464", 0.3, 6)
    for x in (-92, 0, 92):
        beam(p, (x, -92), (x, 92), 11, wood, 2)
    p.plate([(-138, -72), (138, -72), (138, 72), (-138, 72)], G_LE, 8, 2.4)
    hues = ["c8687c", "d8a850", "5cac84", "7c68b8", "d88458", "d0dce4"]
    m = [Mat("glass", h) for h in hues]
    rnd = random.Random(8)
    gx, gy = 13, 7
    pts = [[(-134 + i * 268 / gx + (rnd.uniform(-7, 7) if 0 < i < gx else 0), -68 + j * 136 / gy + (rnd.uniform(-6, 6) if 0 < j < gy else 0)) for i in range(gx + 1)] for j in range(gy + 1)]
    for j in range(gy):
        for i in range(gx):
            a, b, c, d = pts[j][i], pts[j][i + 1], pts[j + 1][i + 1], pts[j + 1][i]
            for tri, k in (((a, b, c), 0), ((a, c, d), 1)):
                cx, cy = sum(q[0] for q in tri) / 3, sum(q[1] for q in tri) / 3
                tri = [(q[0] + (cx - q[0]) * 0.13, q[1] + (cy - q[1]) * 0.13) for q in tri]
                hill = cy > 22 + 16 * math.sin(cx * 0.03)
                sun = math.hypot(cx + 52, cy + 22) < 27
                gone = cx > 40 and not hill and (i + j + k) % 5 != 0
                if gone:
                    p.pit(tri, ink=-0.5)
                else:
                    p.plate(list(tri), m[1] if sun else m[2] if hill and (i + k) % 3 else m[3] if hill else m[5] if (i + j) % 2 else m[4 if cy < -30 else 0], 11, 1)
    for x, y, a in ((112, -106, 0.3), (74, 98, -0.6), (122, 104, 1.2)):
        p.move(x, y, a)
        p.plate([(12, -4), (-4, -9), (-11, 5), (4, 9)], m[2] if x < 100 else m[5], 3, 1.4)
    p.move()
    p.tube([(56, -26), (92, -8)], 2.4, Mat("wood", "a87c54"), 20, smooth=False)
    p.tube([(90, -9), (98, -5)], 3.4, G_LE, 20, smooth=False)


@prop("racks", "glass", "Colour rack")
def f(p):
    box(p, 0, 0, 44, 20, Mat("wood", "7c6864"), 2, 2)
    for i in range(7):
        box(p, -18 + i * 6, 0, 3, 16 - i % 3 * 3, foes.PANE[i % 5], 7, 0.8, 0.08)


@prop("stool", "glass", "The maker's stool")
def f(p):
    p.oval(0, 0, 9, 9, Mat("wood", "9c7c64"), 5, high=0.3)
    p.plate([(-5, -4), (6, -5), (8, 4), (-3, 6)], Mat("cloth", "5c7cac"), _, 1)


# ---- nadir: the waiting chairs
N_WD, N_ST = Mat("wood", "544c5c", "34304c", 0.3, 5), Mat("stone", "5c5c74", "3c3c58", 0.3, 8)


@place("nadir", "Those who stayed to watch", "Chairs, all facing where it set. One lamp, because somebody has to be able to find them.", (0.52, 0.52, 0.74),
       lamps=[(330, 196, 120, "ffd488", 2.4)], at=(326, 172), size=340, wear=[([(0, 250), (160, 240), (300, 200)], 9, 1.3)],
       props=[("coats", 150, 236), ("candle_end", 500, 262), ("candle_end", 520, 276), ("candle_end", 484, 280)], crowd=[("crowd", 420, 256), ("crowd", 400, 280), ("crowd", 210, 150), ("striker", 480, 110), ("heavy", 556, 200)], hero=(272, 292))
def f(p):
    rnd = random.Random(3)
    for row in range(4):
        n = 7 + row * 2
        for i in range(n):
            if rnd.random() < 0.16:
                continue
            t = -2.75 + 2.36 * i / (n - 1) + rnd.uniform(-0.03, 0.03)
            r = 62 + row * 30
            x, y = on(t, r * 0.98, 0, 96)
            y = 96 + (y - 96)
            p.move(x, y - 10, t + math.pi + rnd.uniform(-0.16, 0.16) + (1.4 if (row, i) == (2, 5) else 0))
            box(p, 0, 0, 13, 13, N_WD, 4, 1.6)
            box(p, -7, 0, 3.4, 15, N_WD, 12, 1)
            if (row * 3 + i) % 7 == 2:
                p.plate(ragged(6, 8, i, 0.3), Mat("cloth", ("6c4454", "44546c", "6c6444")[i % 3]), 14, 1.6, True, puff=0.5)
            p.move()
    p.plate(ragged(21, 9, 5, 0.12, 4, 22), N_ST, 2, 4)
    p.tube([(4, 22), (4, 21)], 6, Mat("iron", "a88c54", "5c4c44", 0.3, 4), 12)
    p.oval(4, 21, 9, 9, Mat("iron", "a88c54", "5c4c44", 0.3, 4), 18, high=0.5)
    p.oval(4, 21, 6, 6, Mat("glass", "f0c470"), _, high=0.6)
    p.lamp(4, 21, 4, Lit("ffdc9c"))


@prop("coats", "nadir", "Coats, folded")
def f(p):
    for i, (x, y, h) in enumerate(((-13, 2, "5c4454"), (0, -2, "44506c"), (13, 3, "5c5844"))):
        box(p, x, y, 13, 16, Mat("cloth", h), 3 + i, 2.4, 0.1 * i)
        p.seam([(x - 5, y), (x + 5, y)])


@prop("candle_end", "nadir", "Candle end")
def f(p):
    p.oval(0, 1, 6, 5, Mat("wax", "8c8490"), 1, high=0.3)
    p.oval(0, 0, 3, 3, Mat("wax", "b4a8ac"), 3, high=1)
    p.rivets([(0, 0)], "1c1824")


# ---- putting it together
BAYER = (0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5)


def raw(fn, size, shade, sun, pose=None, turn=0.0):
    p = Fig(size, turn, shade, sun)
    fn(p, pose) if pose else fn(p)
    return p, p.render()


def scene(key, ground=None, w=640, h=360, light=True, things=True):
    import look
    import importlib
    import roster
    for f_ in look.FILES:
        importlib.import_module(f_)
    b = PLACES[key]
    i = foes.PLANETS.index(key)
    of = next(v for v in roster.ALL.values() if v["key"].startswith(key + "/"))
    im = load(f"../originals/ground/{i}.png")
    for pts, wide, k in b["wear"]:  # where feet, wheels and spills have been
        line = curve(pts, step=14)
        for y in range(h):
            for x in range(w):
                d = min((x - q[0]) ** 2 + (y - q[1]) ** 2 for q in line[::2])
                if d < (wide * (0.5 + noise(x / 9, y / 9, 4))) ** 2 and noise(x / 3, y / 3, 9) > 0.3:
                    c = im.get(x, y)
                    im.put(x, y, tuple(min(255, int(v * k)) for v in c[:3]))
    todo = []
    if things:
        todo = [(raw(PROPS[n]["draw"], 72, of["shade"], of["sun"]), x, y, 0.8) for n, x, y in b["props"]]
        todo.append((raw(b["draw"], b["size"], of["shade"], of["sun"]), *b["at"], 0.85))
        for n, (role, x, y) in enumerate(b["crowd"]):
            t = math.atan2(b["hero"][1] - y, b["hero"][0] - x)
            v = foes.FOES[key, role]
            todo.append((raw(v["draw"], v["size"], of["shade"], of["sun"], ink.Pose(t=n * 0.23 % 1), round(t / (math.pi / 4)) * math.pi / 4), x, y, 0.45))
        todo.append((raw(heroes.HEROES[b["who"]]["draw"], 104, heroes.DARK, heroes.SUN, ink.Pose(t=0.1), -math.pi / 4), *b["hero"], 0.45))
    return compose(im, todo, b["amb"] if light else (1, 1, 1), b["lamps"] if light and things else [])


def compose(im, todo, amb, lamps, under=(), over=()):
    """Things on a ground: shadows, then the things, then light. under: marks on the ground; over: whatever gives its own light."""
    w, h = im.w, im.h
    high = [0.0] * (w * h)
    dark = bytearray(w * h)
    for fn in under:
        fn(im)
    lit = set()
    for (p, pic), x, y, tall in todo:
        ox, oy = round(x) - p.n // 2, round(y) - p.n // 2
        for q in range(p.n * p.n):  # shadows first, along the light
            if p.own[q]:
                l = int(max(2, min(44, p.high[q] * tall)))
                for s in range(1, l + 1, 1):
                    xx, yy = ox + q % p.n + round(s * 0.62), oy + q // p.n + round(s * 0.78)
                    if 0 <= xx < w and 0 <= yy < h and high[yy * w + xx] < 3:
                        dark[yy * w + xx] = 1
        for q in range(p.n * p.n):
            c = pic.p[q * 4:q * 4 + 4]
            if c[3]:
                xx, yy = ox + q % p.n, oy + q // p.n
                if 0 <= xx < w and 0 <= yy < h:
                    o = yy * w + xx
                    im.p[o * 4:o * 4 + 4] = c
                    dark[o] = 0
                    high[o] = max(1.0, p.high[q] * tall)
                    d = p.over.get(q)
                    lit.discard(o)
                    if isinstance(d, Lit) or isinstance(d, tuple):
                        lit.add(o)
    out = Img(w, h)
    lamps = [(x, y, r, ink.rgb(c), k) for x, y, r, c, k in lamps]
    for y in range(h):
        for x in range(w):
            o = y * w + x
            c = im.p[o * 4:o * 4 + 3]
            if o in lit:
                out.put(x, y, tuple(c))
                continue
            k = [a * (0.5 if dark[o] else 1.0) for a in amb]
            grain = (BAYER[(y % 4) * 4 + x % 4] / 16 - 0.47) * 0.12
            for lx, ly, r, col, much in lamps:
                d = math.hypot(x - lx, y - ly) / r
                if d < 1:
                    stop = False
                    if high[o] < 6 and d > 0.12:
                        for s in range(1, 13):
                            sx, sy = x + (lx - x) * s / 13, y + (ly - y) * s / 13
                            if math.hypot(sx - lx, sy - ly) > 13 and high[int(sy) * w + int(sx)] > 11:
                                stop = True
                                break
                    if not stop:
                        v = max(0, math.ceil(((1 - d) ** 1.35 + grain) * 6) / 6) * much * 1.7
                        for j in range(3):
                            k[j] += col[j] / 255 * v
            out.put(x, y, tuple(min(255, int(c[j] * min(2.1, k[j]))) for j in range(3)))
    for fn in over:
        fn(out)
    return out


def job(q):
    key, out = q
    scene(key).save(f"{out}/{key}.png")


if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    with Pool(10) as pool:
        pool.map(job, [(k, sys.argv[1]) for k in (sys.argv[2:] or PLACES)], 1)
