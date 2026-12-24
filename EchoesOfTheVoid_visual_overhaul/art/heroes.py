"""The sixteen heroes at their true size. Colour, trade and weapon are the ones the game has; the build, the load and the outline are new.
python heroes.py out.png zoom"""
import math
import sys
from multiprocessing import Pool

from ink import Fig, Lit, Mat, Pose, chain, on, show

HEROES = {}
DARK, SUN = "1a1830", "fff0d0"
SKIN = ("e0a884", "c08058", "8c5a40", "6c4434")
STEEL, IRON, LEATHER, WOOD = Mat("iron", "c4ccd8", "8c6450", 0.16, 4), Mat("iron", "6c7084", "8a5a44", 0.24, 4), Mat("hide", "7c5440", "5c3c34", 0.3, 4), Mat("wood", "8c6440")


def hero(key, name, keeps, new, outline):
    def keep(fn):
        HEROES[key] = dict(key=key, name=name, keeps=keeps, new=new, outline=outline, draw=fn)
        return fn
    return keep


def boots(p, a, mat, wide=4, w=2.6, x=0):
    for i, s in ((0, -1), (0.5, 1)):
        q = a.sway(i, 6)
        p.tube([(x, s * wide), (x + q + 1, s * (wide + 1))], [w, w], mat, 0, smooth=False)


def arm(p, root, elbow, end, w, sleeve, skin, z=7):
    p.tube([root, elbow], [w, w * 0.9], sleeve, z, smooth=False)
    p.tube([elbow, end], [w * 0.9, w * 0.66], sleeve, z, smooth=False)
    p.oval(*end, w * 0.8, w * 0.8, skin, z + 1)


@hero("wanderer", "The Wanderer", "Teal cloak, brown hair, long blade", "The cloak is one ragged half, thrown over the left shoulder. The blade is a broken lamp-post sword: iron, with light only along the edge", "A long blade on one side, a torn cloak on the other")
def f(p, a):
    skin, coat = Mat("hide", SKIN[1]), Mat("cloth", "38424e")
    boots(p, a, LEATHER)
    p.plate([(5, -8), (-6, -8), (-8, 7), (4, 8)], coat, 3, smooth=True, puff=0.7)
    p.plate([(6, -4), (3, -12), (-8, -13), (-20, -9 + a.sway(0, 2)), (-15, -5), (-19, 0 + a.sway(0.2, 2)), (-9, 4), (1, 3)], Mat("cloth", "2f9ca4", "24606c", 0.3, 5), 8, smooth=True, puff=0.5)
    t = 0.12 - a.w * 1.2 + a.s * 1.5
    e = on(0.5 + a.s * 0.9, 12, 0, 8)
    arm(p, (0, 7), (5, 11), e, 2.6, coat, skin)
    p.move(*e, t)
    p.tube([(-4, 0), (3, 0)], 1.4, LEATHER, 11, smooth=False)
    p.plate([(4, -2.4), (22, -2), (27, 0.6), (22, 1.6), (4, 1.6)], IRON, 11, 1)
    p.line([(5, 1), (22, 1), (25, 0)], Lit("7feef4"))
    p.move()
    p.oval(3, 0, 5.6, 5.4, Mat("fur", "6c4430"), 13, high=0.9)
    p.tube([(-1, 2), (-7, 4)], [2, 0.8], Mat("fur", "6c4430"), 13)


@hero("aster", "Aster", "Cream and blue robe, white beard, star staff", "Bent under an armillary worn as a pack; the staff is a surveyor's rod with one star at the tip", "Hunched, rings on the back, a thin rod reaching ahead")
def f(p, a):
    skin, robe = Mat("hide", SKIN[0]), Mat("cloth", "e4d8b8", "5c78b8", 0.16, 5)
    p.plate([(7, -8), (-6, -10), (-16, -5 + a.sway(0, 2)), (-17, 5), (-6, 10), (6, 8)], robe, 2, smooth=True, puff=0.8)
    for r, t in ((9, 0.3), (7, 1.5), (8, 2.6)):
        pts = [(-7 + math.cos(k * 0.45) * r * math.cos(t) - math.sin(k * 0.45) * r * 0.45 * math.sin(t), math.cos(k * 0.45) * r * math.sin(t) + math.sin(k * 0.45) * r * 0.45 * math.cos(t)) for k in range(15)]
        p.tube(pts, 0.8, Mat("iron", "d4a850"), 11)
    p.oval(-7, 0, 2.6, 2.6, Mat("iron", "d4a850"), 14)
    e = (11 + a.s * 6, 9)
    arm(p, (2, 8), (7, 11), e, 2.4, robe, skin)
    p.tube([(e[0] - 14, e[1] + 3), (e[0] + 16, e[1] - 3)], 1.1, WOOD, 10, smooth=False)
    p.oval(e[0] + 17, e[1] - 3.2, 2.6, 2.6, Mat("iron", "d4a850"), 11)
    p.lamp(e[0] + 17, e[1] - 3.2, 1.3, Lit("ffe49c"))
    arm(p, (2, -8), (6, -10), (10, -7), 2.4, robe, skin)
    p.plate([(9, -3), (16, 0), (9, 3)], Mat("fur", "ece8e4"), 12, smooth=True, puff=0.6)
    p.oval(6, 0, 5, 5, Mat("cloth", "5c78b8"), 14, high=0.9)


@hero("brann", "Brann", "Red hair, bare left arm, hammer, orange", "One arm carries all the armour: a boiler plate from shoulder to wrist. The mines hang from his belt in plain sight", "Broad on one side, bare on the other")
def f(p, a):
    skin, apron = Mat("hide", SKIN[1]), Mat("hide", "5c4a48", "8c5438", 0.3, 4)
    boots(p, a, IRON, 6, 3.6)
    p.plate([(7, -11), (-8, -12), (-10, 11), (6, 12)], apron, 3, smooth=True, puff=0.8)
    for y in (-8, -1, 6):
        p.oval(-11, y, 3.6, 3.6, Mat("iron", "d08038", "6c4438", 0.3, 3), 5, high=0.8)
        p.rivets([(-11, y)], 0.9)
    t = 0.05 - a.w * 1.4 + a.s * 0.9
    e = on(t + 0.2, 13, 3, 13)
    p.tube([(-1, 10), (5, 17)], [5.6, 5], Mat("iron", "8c8c98", "a05c38", 0.3, 4), 8, smooth=False)
    p.tube([(5, 17), e], [4.6, 4], Mat("iron", "8c8c98", "a05c38", 0.3, 4), 9, smooth=False)
    p.move(*e, t - 0.5)
    p.tube([(-6, 0), (13, 0)], 1.6, WOOD, 13, smooth=False)
    p.plate([(10, -8), (18, -8), (18, 7), (10, 7)], Mat("iron", "7c7c88", "a05c38", 0.3, 4), 14, 2)
    p.move()
    arm(p, (0, -10), (7, -15), (13, -11), 3.6, skin, skin)
    p.oval(4, 0, 6, 6, Mat("fur", "b8522c"), 15, high=0.9)
    p.tube([(8, 0), (13, 1)], [3.4, 1.4], Mat("fur", "b8522c"), 13)


@hero("nyx", "Nyx", "Black, green scarf, bare hands, visor", "Runs low, hands behind her, with an earthing wire that drags on the ground and sparks", "A dart: long, thin, always leaning")
def f(p, a):
    skin, suit, green = Mat("hide", SKIN[1]), Mat("cloth", "3c4458"), Mat("cloth", "4cc89c")
    for i, s in ((0, -1), (0.5, 1)):
        q = a.sway(i, 10)
        p.tube([(-6, s * 2.4), (-9 + q * 0.6, s * 4), (-14 + q, s * 4)], [3, 2.4, 2], suit, 0)
    p.line([(-14, 2), (-22, 5)], Lit("8cffc8"))
    p.plate([(9, -5), (0, -7), (-9, -4), (-9, 4), (0, 7), (9, 5)], suit, 4, smooth=True, puff=0.8)
    p.tube([(4, -6), (-5, -13 + a.s * 6), (-13 + a.s * 22, -12)], [2.4, 2, 1.5], suit, 5)
    p.tube([(4, 6), (-4, 12), (-14, 12)], [2.4, 2, 1.5], suit, 5)
    p.oval(-14 + a.s * 22, -12, 1.8, 1.8, skin, 8)
    p.oval(-14, 12, 1.8, 1.8, skin, 8)
    p.tube([(6, 1), (-6, 4), (-16, 0 + a.sway(0, 3)), (-29, 5 + a.sway(0.3, 5))], [3.4, 2.8, 2, 0.8], green, 9)
    p.oval(9, 0, 5, 4.6, Mat("fur", "24283c"), 12, high=0.9)
    p.line([(12, -3), (13, 0), (12, 3)], "6ef0b4")


@hero("cassia", "Cassia", "White and gold, fair hair, curved shield", "The shield is a door from a gate that fell, held in front with the shoulder behind it", "Mostly shield")
def f(p, a):
    skin, coat = Mat("hide", SKIN[0]), Mat("cloth", "e0e0e8", "6c84c0", 0.2, 5)
    boots(p, a, IRON, 5, 3)
    p.plate([(5, -9), (-7, -9), (-17, -4 + a.sway(0, 2)), (-15, 5), (-6, 9), (5, 9)], Mat("cloth", "5c78c0"), 2, smooth=True, puff=0.6)
    p.plate([(6, -9), (-5, -9), (-6, 9), (5, 9)], STEEL, 6, 2.4)
    arm(p, (1, -9), (8, -11), (12, -5), 3, coat, skin)
    p.move(13 + a.s * 6, -4, 0.12)
    p.plate([(0, -15), (5, -12), (7, 0), (5, 12), (0, 15), (-1, 11), (1, 0), (-1, -11)], Mat("iron", "b8c0d4", "8c6450", 0.16, 4), 12, 1.6)
    for y in (-9, 0, 9):
        p.line([(0, y), (6, y)], "d4a850", 1)
    p.move()
    e = on(0.7 + a.s * 0.2, 11 + a.s * 3, 0, 8)
    arm(p, (0, 9), (5, 13), e, 2.7, coat, skin)
    p.tube([e, on(0.1, 14, *e)], [1.5, 0.8], STEEL, 9, smooth=False)
    p.oval(2, 1, 5.6, 5.6, Mat("fur", "e0b860"), 13, high=0.9)
    p.tube([(-2, 2), (-10, 5)], [2, 1], Mat("fur", "e0b860"), 12)


@hero("sable", "Sable", "Black feathers, pale hair, two pink-edged knives", "The coat hangs open like a folded wing on one side; one knife forward, one hidden", "A crow with a dropped wing")
def f(p, a):
    skin, coat = Mat("hide", "d8c8cc"), Mat("feather", "443c54", "2c2840", 0.3, 5)
    boots(p, a, Mat("plain", "2c2838"), 3, 2.2)
    p.plate([(6, -5), (-3, -8), (-14, -15), (-26, -14), (-19, -8), (-27, -5 + a.sway(0, 2)), (-16, -1), (-20, 4), (-8, 6), (5, 5)], coat, 4, smooth=True, puff=0.5)
    e = on(0.35 + a.s * 0.1, 11 + a.s * 8, 2, 5)
    arm(p, (1, 6), (7, 9), e, 2.1, Mat("cloth", "3c3448"), skin)
    p.tube([e, on(-0.15, 13, *e)], [1.6, 0.6], Mat("iron", "5c5468"), 10, smooth=False)
    p.line([on(0.1, 3, *e), on(-0.1, 12, *e)], Lit("ff94c4"))
    p.tube([(2, -6), (8, -8), (7, -3)], [2.2, 1.8, 1.4], coat, 9)
    p.oval(5, 0, 4.8, 4.4, Mat("fur", "dcd4e4"), 12, high=0.9)
    p.tube([(1, 1), (-9, -1), (-14, 3)], [2.6, 1.8, 0.8], Mat("fur", "dcd4e4"), 11)


@hero("orin", "Orin", "Purple mantle, dark skin, open book, violet hand", "The mantle is stitched from pages; the book is chained to the wrist and as large as he is", "A big open book with a man behind it")
def f(p, a):
    skin, robe = Mat("hide", SKIN[3]), Mat("cloth", "7c54a4", "4c3878", 0.3, 5)
    p.plate([(4, -9), (-8, -11), (-18, -3 + a.sway(0, 2)), (-16, 7), (-6, 11), (4, 9)], robe, 2, smooth=True, puff=0.8)
    for x, y, t in ((-7, -6, 0.2), (-11, 1, -0.3), (-6, 6, 0.5)):
        p.move(x, y, t)
        p.plate([(4, -4), (-4, -4), (-5, 3), (3, 4)], Mat("paper", "c8b49c"), 9, 0.7)
        p.move()
    arm(p, (2, -8), (8, -12), (13, -9), 2.4, robe, skin)
    p.move(15, -5, -0.15)
    p.plate([(8, -11), (-7, -10), (-7, 0), (8, 0)], Mat("paper", "ecdfc4"), 9, 1)
    p.plate([(8, 0), (-7, 0), (-7, 10), (8, 11)], Mat("paper", "ecdfc4"), 9, 1)
    p.seam([(8, 0), (-7, 0)])
    p.line([(5, 3), (-1, 4), (1, 8)], "7c54a4")
    p.move()
    e = (12 + a.s * 7, 13)
    arm(p, (1, 8), (6, 13), e, 2.4, robe, skin)
    p.lamp(e[0], e[1], 1.4, Lit("c8a0ff"))
    p.oval(2, 0, 5.4, 5.2, skin, 13, high=0.9)
    p.plate([(1, -5), (-5, -4), (-6, 4), (1, 5)], Mat("fur", "8c84a0"), 16, smooth=True, puff=0.4)


@hero("maren", "Maren", "Rust hair, goggles, claw hand, aerial", "A sledge harness with a heap of salvage; the claw is a real grab on a long hose arm", "A walking scrap heap with one long claw")
def f(p, a):
    skin, coat = Mat("hide", SKIN[0]), Mat("cloth", "5c7c4c", "6c5840", 0.26, 4)
    boots(p, a, LEATHER, 5, 2.8)
    p.plate([(5, -8), (-6, -9), (-7, 8), (4, 9)], coat, 3, smooth=True, puff=0.8)
    p.plate([(-4, -11), (-17, -12), (-19, 7), (-6, 9)], WOOD, 5, 1.6)
    p.plate([(-6, -9), (-13, -10), (-14, -1), (-6, -2)], Mat("iron", "4c9c90", "8c5438", 0.4, 4), 9, 1.8)
    p.oval(-13, 4, 5, 5, Mat("iron", "b8683c", "6c4438", 0.3, 3), 9)
    p.oval(-8, 5, 3, 3, Mat("iron", "c8c4b8"), 11)
    p.tube([(-15, -9), (-25, -14)], [0.9, 0.7], STEEL, 12, smooth=False)
    e = (15 + a.s * 9, -13)
    p.tube([(1, -8), (6, -17), (12, -17), e], [2.6, 2, 2, 2], Mat("chitin", "5c5c60"), 7)
    for t in (-0.7, 0.1, 0.9):
        p.tube([e, on(t, 5, *e), on(t * 0.4, 9, *e)], [1.6, 1.4, 0.7], STEEL, 9)
    arm(p, (1, 8), (6, 11), (12, 8), 2.4, coat, skin)
    p.tube([(12, 8), (19, 7)], [1.3, 1.3], Mat("iron", "d0a04c"), 9, smooth=False)
    p.oval(3, 0, 5.4, 5.2, Mat("fur", "c06434"), 13, high=0.9)
    p.line([(7, -3), (7, 3)], "8ce0c8", 2)


@hero("ilka", "Ilka", "Black hair with a gold pin, red sash, teal whip", "Caught in the middle of a turn: one arm high, the skirt swung out to one side, the whip a long open curve", "A spiral")
def f(p, a):
    skin, red = Mat("hide", SKIN[1]), Mat("cloth", "b83c5c", "e0a848", 0.12, 4)
    for i in range(7):
        t = 1.5 + i * 0.46 + a.t
        l = 9 + i * 1.7
        p.plate([on(t - 0.28, 4), on(t - 0.2, l), on(t + 0.24, l + 1.6), on(t + 0.3, 4)], red if i % 2 else Mat("cloth", "8c2c4c"), 3 + i * 0.4, 1.4)
    p.plate([(4, -6), (-4, -6), (-5, 5), (3, 6)], Mat("cloth", "2c2c44"), 8, smooth=True, puff=0.7)
    arm(p, (0, -6), (-3, -13), (4, -17), 2, skin, skin)
    arm(p, (1, 6), (7, 11), (14, 9), 2, skin, skin)
    r = 1 + a.s * 0.4
    p.tube([(14, 9), (24 * r, 8), (30 * r, -2), (24 * r, -13), (12 * r, -18), (8 * r, -24)], [1.4, 1.2, 1, 0.9, 0.8, 0.8], Mat("chitin", "3cb4b4"), 10)
    p.oval(2, 0, 4.6, 4.6, Mat("fur", "2c2438"), 13, high=0.9)
    p.oval(-3, 1, 2.8, 2.8, Mat("fur", "2c2438"), 14, high=0.9)
    p.tube([(-4, -3), (-3, 5)], 0.8, Mat("iron", "ecc050"), 17, smooth=False)


@hero("dorn", "Dorn", "Stone shoulders, bald, anvil on a chain", "One stone shoulder grown to twice the other. The anvil is on the ground, on a chain, and it is his size", "A boulder dragging an anvil")
def f(p, a):
    skin, rock = Mat("hide", SKIN[2]), Mat("stone", "a09080", "6c7858", 0.3, 5)
    boots(p, a, rock, 6, 4)
    p.plate([(7, -12), (-7, -13), (-10, 10), (5, 12)], Mat("hide", "a46848", "6c4438", 0.3, 5), 3, smooth=True, puff=0.8)
    p.plate([(6, -22), (-6, -20), (-10, -9), (0, -5), (9, -11)], rock, 8, 3.4)
    p.oval(-2, 11, 6, 5.4, rock, 7)
    arm(p, (2, -16), (12, -19), (17, -11), 3.8, skin, rock)
    e = (12, 14)
    arm(p, (2, 12), (8, 17), e, 3.4, skin, skin)
    t = 0.1 - a.w * 1.6 + a.s * 0.3
    q = on(t, 13 + a.s * 6, *e)
    chain(p, [e, on(t + 0.3, 7, *e), q], IRON, 1.5)
    p.move(*on(t, 7, *q), t + 0.4)
    p.plate([(9, -6), (4, -4), (-3, -4), (-8, -7), (-8, 7), (-3, 4), (4, 4), (9, 6)], Mat("iron", "6c7084", "a05c38", 0.24, 4), 9, 2)
    p.move()
    p.oval(4, 0, 5.8, 5.6, skin, 14, high=0.9)
    p.line([(0, -3), (3, -1), (8, -3)], -0.3)


@hero("vesna", "Vesna", "Wide straw hat, yellow, bees, smoker", "The hat brim is a slab of comb; a skep hive on her back, and the smoker does the talking", "A big uneven brim with a hive behind")
def f(p, a):
    skin, coat = Mat("hide", SKIN[0]), Mat("cloth", "e8d090", "c89438", 0.2, 4)
    boots(p, a, LEATHER, 4, 2.4)
    p.plate([(4, -9), (-8, -9), (-10, 8), (3, 9)], coat, 2, smooth=True, puff=0.8)
    for i, r in enumerate((8, 6.4, 4.4)):
        p.oval(-12, 1, r, r, Mat("cloth", "b88440", "8c6030", 0.3, 3), 5 + i * 2, high=0.5)
    p.rivets([(-17, 4)], -0.8)
    e = (13 + a.s * 4, 9)
    arm(p, (1, 8), (6, 12), e, 2.3, coat, skin)
    p.tube([e, (e[0] + 6, e[1])], 3, IRON, 9, smooth=False)
    p.tube([(e[0] + 6, e[1]), (e[0] + 12, e[1] - 2)], [2, 1], Mat("iron", "c88c4c"), 9, smooth=False)
    arm(p, (1, -8), (7, -11), (11, -8), 2.3, coat, skin)
    p.plate([(13, 1), (9, -8), (0, -12), (-7, -8), (-6, 2), (-4, 8), (4, 9), (11, 7)], Mat("wax", "ecc050", "c08430", 0.3, 4), 13, 1.4, True)
    p.oval(3, -1, 4.8, 4.6, Mat("cloth", "d8a83c"), 15, high=0.9)
    for x, y in ((18, -13), (-20, -12), (-6, 18), (21, -4)):
        p.oval(x, y + a.sway(x * 0.1, 2), 1.7, 1.2, Mat("chitin", "f0b830"), 20)


@hero("ruun", "Ruun", "Blue plate, spine crest, great bow", "The bow is a rail as long as two people, resting on one shoulder and braced on a folding leg", "One very long straight line")
def f(p, a):
    skin, coat, blue = Mat("hide", SKIN[2]), Mat("cloth", "3c5c84"), Mat("iron", "7ca8d4", "4c5c84", 0.2, 4)
    boots(p, a, IRON, 5, 2.8, -2)
    p.plate([(4, -9), (-9, -9), (-16, -3 + a.sway(0, 2)), (-14, 7), (3, 8)], coat, 2, smooth=True, puff=0.7)
    p.plate([(4, -11), (-6, -12), (-7, -4), (3, -3)], blue, 8, 2)
    d = -a.s * 5
    p.tube([(-22 + d, 7), (34 + d, 7)], 2.4, IRON, 9, smooth=False)
    p.line([(-14 + d, 6), (32 + d, 6)], Lit("9cd8ff"))
    p.tube([(14 + d, -6), (19 + d, 0), (20 + d, 7), (19 + d, 14), (14 + d, 20)], [1, 1.8, 2.2, 1.8, 1], blue, 12)
    p.line([(14 + d, -6), (-6 + d + a.w * -6, 7), (14 + d, 20)], "dcecf8")
    p.tube([(26 + d, 7), (30 + d, 13)], 1.1, STEEL, 7, smooth=False)
    arm(p, (2, -7), (9, -7), (13 + d, 3), 2.5, coat, skin, 13)
    p.oval(0, 0, 5.4, 5.2, Mat("fur", "4c3428"), 14, high=0.9)
    for x in (-4, -1, 2):
        p.plate([(x + 2, -1), (x - 2, 0), (x + 2, 1.4)], STEEL, 18, 0.5)


@hero("thessaly", "Thessaly", "Green, lilac hair, sickle, flowers and bone", "Carries a ribcage as a garden basket, already planted; the sickle is a jaw", "A basket of ribs in flower")
def f(p, a):
    skin, coat, bone = Mat("hide", SKIN[1]), Mat("cloth", "6c9450", "4c6c44", 0.3, 4), Mat("bone", "e4dcc0")
    boots(p, a, LEATHER, 4, 2.4)
    p.plate([(5, -8), (-7, -10), (-13, 0 + a.sway(0, 1)), (-7, 9), (4, 8)], coat, 2, smooth=True, puff=0.8)
    p.oval(-10, 0, 9, 8, Mat("hide", "54402c"), 7, high=0.4)
    for i in range(4):
        x = -4 - i * 4
        p.tube([(x, 0), (x - 2, -8), (x + 2, -11)], [1.2, 1.1, 0.7], bone, 11)
        p.tube([(x, 0), (x - 2, 8), (x + 2, 10)], [1.2, 1.1, 0.7], bone, 11)
    for x, y, h in ((-7, -4, "e07c9c"), (-13, 3, "f0d880"), (-15, -4, "e07c9c")):
        p.oval(x, y, 2.6, 2.4, Mat("plain", h), 13, high=0.5)
        p.rivets([(x, y)], "fff4d0")
    p.tube([(-8, 4), (-12, 11), (-9, 16), (-13, 20)], [1, 1, 0.9, 0.7], Mat("chitin", "6cac4c"), 14)
    e = on(0.5 - a.w * 0.8 + a.s * 0.3, 13 + a.s * 4, 1, 7)
    arm(p, (1, 7), (7, 11), e, 2.2, coat, skin)
    p.move(*e, -0.2 + a.s)
    p.tube([(0, 0), (6, 6), (13, 6), (17, 0), (16, -6)], [1.4, 1.6, 1.8, 1.4, 0.7], bone, 10)
    p.move()
    arm(p, (1, -7), (7, -10), (12, -6), 2.2, coat, skin)
    p.oval(3, 0, 5.2, 5, Mat("fur", "b4a4d4"), 15, high=0.9)
    p.tube([(0, -2), (-8, -7), (-13, -14)], [2, 1.6, 0.8], Mat("fur", "b4a4d4"), 15)


@hero("corvin", "Corvin", "Bowler, burgundy coat, clock hands, brass", "A grandfather clock strapped to his back, case and all, still running; a folded gun under one arm", "A man in front of a tall clock")
def f(p, a):
    skin, coat, brass = Mat("hide", SKIN[0]), Mat("cloth", "8c3448", "5c2c40", 0.3, 4), Mat("iron", "d4a850", "6c7c5c", 0.2, 4)
    boots(p, a, Mat("plain", "2c2838"), 4, 2.4)
    p.plate([(5, -8), (-7, -9), (-8, 8), (4, 8)], coat, 3, smooth=True, puff=0.8)
    p.plate([(-3, -8), (-24, -7), (-24, 5), (-3, 6)], Mat("wood", "7c4c34"), 7, 2)
    p.oval(-9, -1, 5, 5, Mat("wax", "f0e8d4"), 11, high=0.1)
    p.line([(-9, -1), (-6, -3)], "2c2430")
    p.line([(-9, -1), (-10, 2)], "2c2430")
    p.plate([(-15, -4), (-22, -4), (-22, 2), (-15, 2)], Mat("plain", "2c2430"), 10, 0.6)
    p.oval(-19, -1 + a.sway(0, 2), 1.7, 1.7, brass, 12)
    e = (12, 9)
    arm(p, (1, 8), (6, 11), e, 2.4, coat, skin)
    p.tube([(4, 13), (21 + a.s * 4, 9)], [2.4, 2], brass, 10, smooth=False)
    p.tube([(18 + a.s * 4, 9.6), (25 + a.s * 4, 8)], [1.2, 1.2], IRON, 10, smooth=False)
    arm(p, (1, -8), (7, -10), (12, -6), 2.4, coat, skin)
    p.oval(14, -5, 2.6, 2.6, brass, 11, high=0.3)
    p.oval(3, 0, 6.4, 6.2, Mat("hide", "343044"), 13, high=0.3)
    p.oval(3, 0, 4.2, 4, Mat("hide", "3c384c"), 15, high=0.9)


@hero("lior", "Lior", "Grey hood, blue sleeves, two glass blades", "The coat is hung with stolen mirror shards, all on the side facing you; one blade is a reflection of the other", "Broken edges down one side, smooth on the other")
def f(p, a):
    skin, coat = Mat("hide", SKIN[1]), Mat("cloth", "5c6c88", "3c4864", 0.3, 4)
    boots(p, a, Mat("plain", "2c3448"), 3, 2.2)
    p.plate([(5, -7), (-6, -9), (-17, -3 + a.sway(0, 2)), (-14, 5), (-5, 8), (4, 7)], coat, 3, smooth=True, puff=0.8)
    for i, (x, y, t, l) in enumerate(((0, -9, 0.3, 6), (-5, -10, -0.2, 7), (-10, -9, 0.5, 6), (-14, -5, 0.1, 7), (-9, -4, -0.6, 5))):
        p.move(x, y, t)
        p.plate([(l * 0.5, -l * 0.6), (-l * 0.6, -l * 0.3), (-l * 0.2, l * 0.6), (l * 0.4, l * 0.4)], Mat("glass", "b8dcec" if i % 2 else "88b4d0"), 9 + i % 3, 1)
        p.move()
    for s, m in ((1, Mat("glass", "c8ecf8")), (-1, Mat("glass", "6c8ca8"))):
        e = (11 + a.s * 5, s * 8)
        arm(p, (2, s * 7), (7, s * 11), e, 2.1, Mat("cloth", "3c5c94"), skin if s > 0 else Mat("glass", "8cb0c8"))
        p.plate([(e[0], e[1] - s * 1.5), (e[0] + 15, e[1] + s * 1), (e[0], e[1] + s * 2)], m, 10, 0.8)
    p.plate([(9, 0), (4, -5), (-4, -5), (-7, 0), (-4, 5), (4, 5)], Mat("cloth", "8894a8"), 13, smooth=True, puff=0.9)


@hero("solenne", "Solenne", "Half cream and half night, gold collar, bell", "The robe is really two robes, day and night, sewn down the middle; the gong hangs behind like a low sun", "Two colours split down the middle, a gong behind")
def f(p, a):
    skin, gold = Mat("hide", SKIN[3]), Mat("iron", "e0b04c", "8c6440", 0.16, 4)
    p.plate([(5, 0), (4, -9), (-7, -11), (-20, -5 + a.sway(0, 2)), (-17, 0)], Mat("cloth", "ecdcb8"), 3, 2.6)
    p.plate([(5, 0), (-17, 0), (-21, 7 + a.sway(0.3, 2)), (-7, 10), (4, 9)], Mat("cloth", "3c3460"), 3, 2.6)
    p.line([(4, 0), (-17, 0)], "e0b04c", 1)
    p.oval(-10, -1, 9, 9, gold, 9, high=0.2)
    p.oval(-10, -1, 6, 6, Mat("iron", "c89440", "8c6440", 0.2, 4), None, high=0.2)
    p.oval(-10, -1, 2.4, 2.4, gold, None, high=0.6)
    arm(p, (1, -8), (7, -11), (12, -8), 2.4, Mat("cloth", "ecdcb8"), skin)
    e = (12 + a.s * 3, 9)
    arm(p, (1, 8), (7, 12), e, 2.4, Mat("cloth", "3c3460"), skin)
    p.tube([(e[0] - 3, e[1] + 1), (e[0] + 12, e[1] - 4)], 1.1, WOOD, 11, smooth=False)
    p.oval(e[0] + 13, e[1] - 4.4, 3.2, 3.2, Mat("cloth", "c86c54"), 12, high=0.9)
    p.oval(4, 0, 5.2, 5, Mat("fur", "2c2438"), 13, high=0.9)
    p.tube([(3, -5), (7, -4), (9, 0), (7, 4), (3, 5)], 0.9, gold, 16)


def draw(job):
    key, how = job
    p = Fig(104, (int(how[1:]) if how.startswith("d") else 2) * math.pi / 4, DARK, SUN)
    HEROES[key]["draw"](p, Pose(t=0.12, w=float("w" in how), s=float("s" in how)))
    return p.render()


if __name__ == "__main__":
    with Pool(12) as pool:
        ims = pool.map(draw, [(k, h) for k in HEROES for h in ("", "s")])
    show(ims, sys.argv[1], 8, int(sys.argv[2]), cell_=(84, 84), back=(96, 92, 86))
