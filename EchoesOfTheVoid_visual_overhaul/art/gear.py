"""The heroes' sheets and the small things: pickups, machines and what the weapons throw. python gear.py [heroes|things]
Hero sheets, across: 0-1 standing, 2-7 walking, 8-10 attack, 11 hurt, 12-15 falling, 16 dash. Eight directions down."""
import math
import sys
from multiprocessing import Pool

import arms
import finds
import foes
import foes_marrow
import heroes
import ink
import kin
from ink import Fig, Img, Lit, Mat, Pose, chain, on
from places import box

OUT = "../../EchoesOfTheVoid_2D/assets/art/"
T = math.tau
FRAMES = [Pose(0.0), Pose(0.5)] + [Pose(i / 6 + 0.04) for i in range(6)] + [Pose(0, 0, 0.55), Pose(0, 0, 1), Pose(0, 0, 0.4), Pose(0.1, 0.25)] + [Pose(0.1, 0.1 * i) for i in range(4)] + [Pose(0.25, 0, 0.3)]


def frame(key, d, i, size):
    p = Fig(size, d * math.pi / 4, heroes.DARK, heroes.SUN)
    if i == 11:  # knocked back
        p.bx = -3
    elif 12 <= i < 16:  # turns, gives way and lies there
        k = i - 11
        p.face_to(k * 0.42)
        p.bx, p.k = -k * 1.5, 1 - k * 0.03
    elif i == 16:
        p.bx = 3
    elif 2 <= i < 8:  # the hips turn with the step, and the feet show past the clothes
        q = math.sin(T * FRAMES[i].t)
        p.face_to(q * 0.09)
        for s in (-1, 1):
            p.tube([(-s * q * 3, s * 4.4), (1 - s * q * 11, s * 4.8)], [2.6, 2.8], heroes.LEATHER, 0, smooth=False)
    heroes.HEROES[key]["draw"](p, FRAMES[i])
    im = p.render()
    if i == 11 or 12 <= i < 16:
        dim = 1 - max(0, i - 12) * 0.12
        for q in range(0, len(im.p), 4):
            for c in range(3):
                im.p[q + c] = int(im.p[q + c] * dim)
    return im


def reach(key):
    far = 0
    for d in (0, 1):
        for i in range(17):
            im = frame(key, d, i, 200)
            far = max([far] + [max(abs(q % 200 - 99.5), abs(q // 200 - 99.5)) for q in range(40000) if im.p[q * 4 + 3]])
    return key, 2 * math.ceil(far + 2)


def hero_row(job):
    key, d, size = job
    strip = Img(size * 17, size)
    for i in range(17):
        strip.blit(frame(key, d, i, size), i * size, 0)
    return key, d, size, bytes(strip.p)


# ---- what the weapons throw and leave standing. All face right
SH, SU = arms.RUINS_SHADE, arms.RUINS_SUN
IRON = Mat("iron", "8c94a8", "a05c38", 0.2, 4)


def gun_base(p):
    for i in range(3):
        t = i * T / 3 + 0.5
        p.tube([(0, 0), on(t, 15)], [2.4, 1.6], foes.WOO, 1, smooth=False)
        p.oval(*on(t, 15), 2.4, 2.4, foes.CHR, 2)
    for i in range(4):
        p.oval(*on(-0.6 + i * 0.4, 11), 4.2, 3, foes.WRP, 5, a=-0.6 + i * 0.4 + 1.57, high=0.9)
    p.oval(0, 0, 4, 4, IRON, 6)


def gun_head(p):
    box(p, -2, 0, 11, 8, foes.PLA, 9, 1.4)
    p.tube([(3, 0), (15, 0)], 2, IRON, 10, smooth=False)
    p.tube([(-3, 4), (-3, 8), (-6, 8)], 1, foes.WOO, 9, smooth=False)
    p.lamp(-3, 0, 1.2, Lit("7ff0e0"))


def fort_base(p):
    p.plate([on(i * T / 8 + 0.39, 18) for i in range(8)], Mat("stone", "9c9a8c", "4a6c44", 0.3, 5), 3, 2.6)
    p.plate([on(i * T / 8 + 0.39, 12) for i in range(8)], Mat("wood", "7c5c44"), 9, 1.2)
    p.rivets([on(i * T / 8 + 0.39, 15) for i in range(8)])


def fort_head(p):
    p.oval(-2, 0, 8, 8, foes.PLA, 12, high=0.6)
    for y in (-3.4, 3.4):
        p.tube([(2, y), (17, y)], 2, IRON, 14, smooth=False)
    p.lamp(-3, 0, 1.6, Lit("7ff0e0"))


def anvil(p):
    p.plate([(14, -9), (5, -6), (-5, -6), (-12, -10), (-12, 10), (-5, 6), (5, 6), (14, 9)], Mat("iron", "6c7084", "a05c38", 0.24, 4), 9, 2.4)
    chain(p, [(-22, 1), (-16, -1), (-11, 0)], foes.IRO, 1.5)


def moon(p):
    p.oval(0, 0, 16, 16, Mat("stone", "d4ccb8", "8c8494", 0.3, 7), 8, high=0.9)
    for k in range(6):
        p.oval(*on(k * 2.4 + 1, 4 + k * 1.8), 4 - k * 0.4, 3.6 - k * 0.4, Mat("stone", "a49c98"), None, high=0.1)


def shell(p):
    p.tube([(-6, 0), (3, 0)], 4, IRON, 6, smooth=False)
    p.plate([(3, -4), (10, 0), (3, 4)], foes.PNT, 7, 1.4)
    for s in (-1, 1):
        p.plate([(-5, s * 3), (-11, s * 7), (-10, s * 2)], foes.PNT, 5, 1)


def scythe(mat, wood, k=1.0):
    def f(p):
        p.shift(-1, -7)
        p.tube([(-17, 5), (0, 0), (13, -2)], 1.5, wood, 9)
        p.plate([(12 * k, -4), (17 * k, 3), (13 * k, 14), (2, 21), (9 * k, 11), (11 * k, 3)], mat, 13, 1.6, True)
    return f


def hornet(up):
    def f(p):
        p.oval(-4, 0, 6, 3.4, foes.GOL, 10)
        for x in (-7, -4, -1):
            p.line([(x, -3), (x, 3)], "4c2c1c")
        for s in (-1, 1):
            p.plate([(3, s * 2), (-1 - up * 3, s * 9), (-6 - up * 3, s * (8 - up * 2))], foes.WIN, 13, 1)
        p.oval(3.5, 0, 3, 2.8, foes.DRK, 14)
        p.tube([(-9, 0), (-13, 0)], [1.2, 0.6], foes.DRK, 10, smooth=False)
    return f


def orb(p):
    p.oval(0, 0, 13, 13, Mat("glass", "5c84b4"), 6, high=1)
    p.oval(-1, 0, 8, 7, foes.CLD, None, high=0.5)
    p.line([(-4, -2), (0, 1), (-2, 3), (4, 5)], Lit("e4f4ff"))


def maelstrom(p):
    for i in range(5):
        p.tube([on(i * T / 5 + k * 0.28, 15 - k * 1.6) for k in range(5)], [0.8, 1.8, 2.2, 1.8, 0.8], Mat("glass", "7c50c0"), 4)
    p.oval(0, 0, 8, 8, Mat("plain", "0c0a18"), 6, high=0.1)
    p.lamp(0, 0, 1.4, Lit("c49cf8"))


def die(p):
    box(p, 0, 0, 19, 19, foes.BOA, 6, 2)


def post(glow, head):
    def f(p):  # a stake with a lamp on it, seen from above and a little from the side
        p.oval(0, 11, 6, 3, Mat("stone", "8c8a80"), 3)
        p.tube([(0, 11), (0, -5)], [2.4, 1.8], foes.WOO, 8, smooth=False)
        p.plate([(-6, -4), (6, -4), (4, -13), (-4, -13)], head, 10, 1.6)
        p.lamp(0, -8, 2.2, Lit(glow))
    return f


def beast(body, eye, out):
    def f(p):  # a running stag of glass, from above
        for s in (-1, 1):
            p.tube([(5, s * 3), (11 if out else 3, s * 8)], [2, 1], body, 4, smooth=False)
            p.tube([(-9, s * 3), (-16 if out else -8, s * 8)], [2.2, 1], body, 4, smooth=False)
        p.oval(-9, 0, 6, 5, body, 8, high=0.9)
        p.oval(1, 0, 8, 5, body, 9, high=0.9)
        p.plate([(7, -3), (14, -3), (20, 0), (14, 3), (7, 3)], body, 11, 1.4)
        for s in (-1, 1):
            p.tube([(13, s * 2), (11, s * 8), (16, s * 11)], [1.3, 0.8, 0.5], foes.BOA, 13, smooth=False)
            p.tube([(11, s * 7), (7, s * 11)], [0.8, 0.5], foes.BOA, 13, smooth=False)
            p.lamp(15, s * 1.7, 0.7, Lit(eye))
        p.tube([(-14, 0), (-20, 1)], [1.6, 0.6], body, 8, smooth=False)
    return f


def blood(p):
    p.plate([(14, 0), (3, -5), (-9, -3), (-14, 0), (-9, 3), (3, 5)], Mat("glass", "b02c3c"), 8, 2)
    p.lamp(4, 0, 1.7, Lit("ffb46c"))


def lit_mine(p):
    arms.mine(p)
    p.lamp(0, 0, 3, Lit("ff8a4c"))


def small(fn, k):
    def f(p):
        p.k = k
        fn(p)
    return f


def star_(p):
    p.plate([on(i * T / 8, 7 if i % 2 == 0 else 2.6) for i in range(8)], foes.BRA, 6, 1.4)
    p.lamp(0, 0, 1.6, Lit("ffe49c"))


FIND = finds.FINDS
THINGS = [("gem", FIND["frag1"]["draw"]), ("gem_big", FIND["frag2"]["draw"]), ("heal", small(FIND["heal"]["draw"], 0.75)), ("chest", small(FIND["chest"]["draw"], 0.72)),
    ("mine", arms.mine), ("mine_lit", lit_mine), ("star", star_), ("coin", FIND["frag3"]["draw"]), ("relic", FIND["artifact"]["draw"]),
    ("magnet", FIND["magnet"]["draw"]), ("bomb", FIND["bomb"]["draw"]), ("freeze", FIND["freeze"]["draw"]), ("overdrive", FIND["overdrive"]["draw"])]
ARMS = [("gun_base", gun_base), ("gun_head", gun_head), ("fort_base", fort_base), ("fort_head", fort_head), ("anvil", anvil), ("moon", moon), ("shell", shell),
    ("scythe", scythe(foes.CHR, foes.WOO)), ("reaper", scythe(foes.BOA, foes.BOA, 1.1)), ("hornet", hornet(0)), ("hornet_b", hornet(1)), ("orb", orb), ("maelstrom", maelstrom), ("die", die),
    ("post", post("ffd27a", foes.BRA)), ("cradle_post", post("c49cf8", foes.PLA)), ("beast", beast(Mat("glass", "4c98b0"), "e4ffff", 0)), ("beast_b", beast(Mat("glass", "4c98b0"), "e4ffff", 1)),
    ("hound", beast(Mat("glass", "6c4ca8"), "ff9c5c", 0)), ("hound_b", beast(Mat("glass", "6c4ca8"), "ff9c5c", 1)), ("blood", blood)]


def pic(fn, size, d=0):
    p = Fig(size, d * math.pi / 4, SH, SU)
    fn(p)
    return p.render()


def strip(table, name):
    out = Img(48 * len(table), 48)
    for i, (key, fn) in enumerate(table):
        im = pic(fn, 48)
        if any(im.get(a, b)[3] for k in range(48) for a, b in ((k, 0), (k, 47), (0, k), (47, k))):
            print("CUT OFF", key)
        out.blit(im, i * 48, 0)
    out.save(OUT + name)


def turning(fns, size, name):
    out = Img(size * len(fns), size * 8)
    for i, fn in enumerate(fns):
        for d in range(8):
            out.blit(pic(fn, size, d), i * size, d * size)
    out.save(OUT + name)


def bits(planet):
    """What circles a wounded tyrant: chips of whatever its planet's creatures are armoured with."""
    import game
    k = kin.KITS[planet]
    shade, sun = game.tone(planet)
    out = Img(24, 192)
    for d in range(8):
        p = Fig(24, d * math.pi / 4, shade, sun)
        p.plate([(8, 0), (2, -5), (-7, -4), (-5, 3), (1, 5)], k.hard, 4, 1.6)
        p.oval(-1, 0, 2, 1.8, k.trim, None, high=0.6)
        out.blit(p.render(), 0, d * 24)
    out.save(OUT + planet + "_bits.png")


BLASTS = (14, 20, 28, 40, 56, 80)  # how wide each row is, in art pixels


def blast_row(r):
    n = r * 3
    out = Img(n * 5, n)
    for i, age in enumerate((0.05, 0.3, 0.55, 0.8, 1.0)):
        im = Img(n, n)
        arms.blast(n // 2, n // 2, r / 1.12, r + 3, age)(im)
        out.blit(im, i * n, 0)
    return out


def blasts():
    """blasts.png: one row for each size, five moments across. Nothing is ever stretched."""
    with Pool(6) as pool:
        got = pool.map(blast_row, BLASTS, 1)
    out, y = Img(BLASTS[-1] * 15, sum(BLASTS) * 3), 0
    for im in got:
        out.blit(im, 0, y)
        y += im.h
    out.save(OUT + "blasts.png")


def things():
    blasts()
    strip(THINGS, "finds.png")
    strip(ARMS, "arms_new.png")
    turning([arms.dronefig(False), arms.dronefig(False)], 36, "new_drone.png")
    turning([small(arms.dronefig(True), 0.8)] * 2, 48, "new_warden.png")
    turning([arms.shard(9), arms.shard(11, "44609c")], 28, "new_shard.png")
    for q in kin.KITS:
        bits(q)


if __name__ == "__main__":
    what = sys.argv[1:] or ["heroes", "things"]
    if "things" in what:
        things()
    if "heroes" in what:
        got = {}
        with Pool(14) as pool:
            sizes = dict(pool.imap_unordered(reach, heroes.HEROES, 1))
            for key, d, size, p in pool.imap_unordered(hero_row, [(k, d, n) for k, n in sizes.items() for d in range(8)], 1):
                got.setdefault(key, {})[d] = p
                if len(got[key]) == 8:
                    im = Img(size * 17, size * 8)
                    im.p = bytearray(b"".join(got[key][i] for i in range(8)))
                    im.save(OUT + "new_" + key + ".png")
                    print(key, size)
