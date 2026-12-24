"""Everything that hunts on Ossuran, by the kind it is in the game: the four of the showcase with their attacks, and the six others.
python foes_marrow.py out.png zoom"""
import math
import sys
from multiprocessing import Pool

from foes import BOA, GRI, OLD, SIN, feet
from ink import Fig, Lit, Mat, Pose, claws, hand, leg, on, show

KINDS = {}
DARK, SUN = "1e1420", "fff2e0"
TEAL = Lit("6cf4d8")
HOLE = Mat("plain", "2c1420")
WRAP = Mat("cloth", "8c7c68", "6c4448", 0.3, 5)
PALE = Mat("bone", "f4ecd4", "c4a868", 0.24, 4)


def kind(family, size):
    def keep(fn):
        KINDS[family] = (size, fn)
        return fn
    return keep


@kind("crawler", 48)
def milk_tooth(p, a):
    x = -a.w * 3 + a.s * 5
    for i, s in enumerate((-1, 1)):
        p.tube([(-4 + x, s * 3), (-12 + a.sway(i * 0.5, 4), s * 7)], [3.4, 1.2], OLD, 1, smooth=False)
        p.tube([(3 + x, s * 4), (7 + a.s * 5 - a.sway(i * 0.5, 4), s * (10 - a.s * 3))], [2.4, 1], OLD, 1, smooth=False)
    p.plate([(9 + x, -5), (1 + x, -8), (-7 + x, -5), (-7 + x, 5), (x, 8), (9 + x, 6), (6 + x, 0)], BOA, 3, smooth=True, puff=0.9)
    p.pit([(1 + x, 1), (4 + x, 2), (3 + x, 5), (x, 4)], True, -0.7)


@kind("enforcer", 54)
def kneecap(p, a):
    """A knee that walks on its own shin and thigh."""
    x = -a.w * 3 + a.s * 5
    for i, s in enumerate((-1, 1)):
        q = a.sway(i * 0.5, 4)
        p.tube([(-2 + x, s * 4), (q - 1, s * 10), (q + 5, s * 12)], [2.6, 2, 1.4], OLD, 1)
    p.tube([(-3 + x, 0), (-13, 3 + a.sway(0.2, 2))], [3.6, 2.4], SIN, 1, smooth=False)
    p.oval(-14, 3 + a.sway(0.2, 2), 3.4, 4, BOA, 2)
    p.oval(1 + x, 0, 8, 7.4, BOA, 4, high=0.9)
    p.oval(2 + x, -1, 4, 3.4, OLD, None, high=0.6)
    p.tube([(4 + x, 6), (12 + x + a.s * 4 - a.w * 5, 8 - a.s * 5)], [2.4, 3.4], BOA, 7, smooth=False)


@kind("caster", 68)
def knuckler(p, a):
    p.tube([(-4, 0), (-14, 2), (-22, -2 + a.sway(0, 3))], [6, 4, 1.4], SIN, 1)
    for i in range(4):
        q = a.sway(i * 0.2, 1.5)
        p.tube([(-1 - i * 3.4, 0), (-3 - i * 3.4, -9 + i + q), (2 - i * 3.4, -11 + i + q)], [1.6, 1.4, 0.8], BOA, 4)
        p.tube([(-1 - i * 3.4, 0), (-3 - i * 3.4, 8 - i + q)], [1.6, 1], BOA, 4)
    e = (11 - a.w * 10 + a.s * 3, 10 + a.w * 3 - a.s * 4)
    p.tube([(3, 6), e], [3, 3], GRI, 5, smooth=False)
    if a.s:  # the fingers have left
        p.tube([e, (e[0] + 7, e[1])], [4, 4.4], BOA, 6, smooth=False)
        for i in range(3):
            p.tube([(e[0] + 10 + i % 2 * 2, e[1] - 4 + i * 4), (e[0] + 14 + i % 2 * 2, e[1] - 4 + i * 4)], [1.5, 1], OLD, 6, smooth=False)
    else:
        hand(p, e, -0.15 - a.w * 0.5, 12, BOA, 3, 0.32 + a.w * 0.3)
    p.tube([(3, -6), (9 + a.w * 4, -9)], [2.6, 2], GRI, 5, smooth=False)
    p.oval(5, 0, 6, 5.4, BOA, 10, high=0.9)
    p.pit([(8, -4), (10, -1), (7, -1)])
    p.pit([(8, 1), (10, 2), (7, 4)])


@kind("spitter", 64)
def gallstone(p, a):
    """A bladder on small feet, tied at the neck. It holds more than it should."""
    b = 1 + a.w * 0.22 - a.s * 0.2 + a.sway(0, 0.03)
    feet(p, a, (3, -9), 9, 6, 2, SIN, 3)
    p.oval(-7, 1, 14 * b, 12.4 * b, Mat("wax", "a4b46c", "6c7c4c", 0.3, 5), 3, high=0.9)
    for q in ([(-18, -4), (-8, -8), (3, -5)], [(-17, 6), (-8, 9), (2, 5)], [(-8, -8), (-5, 1), (-8, 9)]):
        p.tube([(x * b, y * b) for x, y in q], [0.8, 1.3, 0.8], SIN, None)
    p.tube([(3, 0), (12 + a.s * 5, 0)], [6, 4.4], GRI, 8, smooth=False)
    p.tube([(5, -5), (6, 5)], 1.4, BOA, 16, smooth=False)
    p.oval(14 + a.s * 5, 0, 3.6 + a.s * 1.6, 4.6 + a.s * 2, GRI, 9, high=0.5)
    p.oval(15.5 + a.s * 5, 0, 1.8 + a.s * 1.4, 2.6 + a.s * 1.8, HOLE, None, high=0.1)
    if a.w:
        p.oval(-9, -5, 4, 3, Mat("wax", "dcec94"), None, high=0.3)


@kind("leech", 60)
def lamprey(p, a):
    k = 1 - a.w * 0.35 + a.s * 0.15
    y = 5 + a.w * 4 - a.s * 4
    way = [(9 * k + a.s * 5, 0), (0, a.sway(0, y)), (-10 * k, a.sway(0.25, y)), (-22 * k, a.sway(0.5, y))]
    p.tube(way, [5.4, 5.6 + a.w, 4, 1], SIN, 2)
    p.tube([(-2, a.sway(0, y)), (-10 * k, a.sway(0.25, y)), (-17 * k, a.sway(0.4, y))], [1.2, 1.2, 0.8], GRI, 9)
    x = way[0][0] + 1
    r = 1 + a.s * 0.3
    p.oval(x, 0, 5.6 * r, 6.4 * r, GRI, 6, high=0.5)
    p.oval(x + 1.5, 0, 3.4 * r, 4.2 * r, HOLE, None, high=0.1)
    for i in range(6):
        p.rivets([on(i * math.tau / 6, 3.6 * r, x + 1.5, 0)], "f4e8c8")


@kind("gnasher", 68)
def dentist(p, a):
    """A lower jaw that walks. There is no upper half."""
    g = a.w * 5 - a.s * 5
    for i, (x, s) in enumerate(((-6, -1), (-6, 1), (-15, -1), (-15, 1))):
        leg(p, (x, s * 6), s * (1.2 if x > -10 else 2.0) + a.sway(i * 0.5 % 1, 0.25), 7, 7, -s * 0.8, 2.2, SIN)
    p.oval(-9, 0, 10, 9, SIN, 3, high=0.8)
    p.tube([(-14, 0), (-22, 4 + a.sway(0, 3)), (-27, 2)], [4, 2.4, 0.8], SIN, 2)
    for s in (-1, 1):
        arc = [(-9, s * 9), (3, s * (14 + g)), (15, s * (12 + g)), (23, s * (4 + g * 0.6))]
        p.tube(arc, [4, 4.8, 4.4, 3.4], BOA, 6)
        for i, (x, y) in enumerate(((1, 12), (7, 12.4), (13, 11), (18, 7.6))):
            if (i, s) == (1, 1):
                continue  # one is missing
            q = (x, s * (y + g))
            t = math.atan2(-q[1], 14 - x)
            p.tube([q, on(t, 6.4 if i else 5, *q)], [2.6, 1.5], PALE, 12, smooth=False)
    for s in (-1, 1):
        p.lamp(-4, s * 3.4, 1.1, TEAL)


@kind("hound", 80)
def rib_runner(p, a):
    """A cage of ribs at full stretch, with something still burning in it."""
    st = a.s * 4 - a.w * 4
    for x, s, i in ((13, -1, 0), (13, 1, 0.5), (-13, -1, 0.5), (-13, 1, 0)):
        leg(p, (x + st * 0.4, s * 4), s * 0.65 + (0 if x > 0 else s * 0.9), 8, 9 + a.sway(i, 4), -s * 0.9, 1.9, OLD)
    p.oval(1, 0, 9, 4.6, SIN, 2, high=0.5)
    p.lamp(1, 0, 2.6 + a.w * 1.2, TEAL)
    p.tube([(-19, 0), (16 + st, 0)], [1.8, 2.4], BOA, 9, smooth=False)
    for i in range(5):
        x = -8 + i * 5
        for s in (-1, 1):
            if (i, s) == (3, -1):
                continue
            p.tube([(x, 0), (x - 2, s * 6), (x + 2, s * 8.4)], [1.4, 1.4, 0.8], BOA, 8)
    p.tube([(-19, 0), (-27, 3 + a.sway(0, 4)), (-32, 0)], [1.7, 1.3, 0.7], BOA, 4)
    p.plate([(15 + st, -4.6), (22 + st, -4), (31 + st, -1.6), (31 + st, 1.6), (22 + st, 4), (15 + st, 4.6)], BOA, 11, smooth=True, puff=0.8)
    p.pit([(21 + st, -3), (24 + st, -2.4), (22 + st, -0.8)])
    p.pit([(21 + st, 3), (24 + st, 2.4), (22 + st, 0.8)])


@kind("raiser", 92)
def grave_porter(p, a):
    feet(p, a, (2,), 9, 8, 4, OLD, 5)
    p.plate([(9, -13), (-8, -14), (-14, 0), (-7, 13), (9, 11)], WRAP, 3, smooth=True, puff=0.8)
    for i, (y, t) in enumerate(((-9, 0.15), (-1, -0.1), (7, 0.08))):
        p.move(-13 - a.w * 2, y * (1 + a.w * 0.35), t + (i - 1) * a.w * 0.2)
        p.tube([(-13, 0), (11, 0)], 2, BOA, 11 + i, smooth=False)
        for x, r in ((-14, 2), (-12, -2), (12, 2), (11, -2)):
            p.oval(x, r, 2.8, 2.6, BOA, 12 + i)
        if a.w:
            p.line([(-9, 0), (8, 0)], TEAL, 1)
        p.move()
    if a.w or a.s:  # both hands up
        for s in (-1, 1):
            e = (24 + a.s * 6, s * (17 - a.s * 5))
            p.tube([(7, s * 11), (15, s * 17), e], [4.6, 4, 3], GRI, 8)
            hand(p, e, -s * 0.2, 9, BOA, 3, 0.5)
    else:
        p.tube([(7, 11), (19, 15), (27, 9)], [4.6, 4, 3], GRI, 8)
        p.tube([(7, -11), (16, -14)], [4, 3], GRI, 8, smooth=False)
    p.oval(7, 0, 7.4, 6.6, BOA, 17)
    p.pit([(11, -4), (14, -1), (10, -1)])
    p.pit([(11, 1), (14, 2), (10, 4)])


@kind("sentinel", 92)
def pelvis_mason(p, a):
    """A pelvis worn as shoulders, over two thighbones it uses for mallets."""
    feet(p, a, (-4,), 9, 7, 4.4, OLD, 5)
    p.oval(-4, 0, 13, 12, SIN, 2, high=0.7)
    for s in (-1, 1):
        p.plate([(5, s * 2), (12, s * 10), (8, s * 22), (-5, s * 25), (-15, s * 17), (-12, s * 6), (-5, s * 2)], BOA, 7, 3, smooth=True, puff=0.5)
        p.oval(-2, s * 14, 4, 4.4, HOLE, None, high=0.1)
        r = a.w * 13 - a.s * 9
        q = a.sway(0.25 + s * 0.25, 2)
        e = (22 - a.w * 13 + a.s * 7 + q, s * (17 + r * 0.7))
        p.tube([(5, s * 19), e], [3.4, 3.4], BOA if s < 0 else OLD, 12, smooth=False)
        for d in (-1, 1):
            p.oval(e[0] + 2, e[1] + d * 3.4, 5.4, 4.8, BOA if s < 0 else OLD, 14, high=0.8)
    for i in range(4):
        p.oval(-17 + i * 5, 0, 3, 4.6, BOA, 14, high=0.7)
    p.oval(9, 1, 6, 5.6, BOA, 16, high=0.9)
    p.pit([(12, -3), (15, 0), (11, 0)])
    p.pit([(12, 2), (14, 3), (11, 5)])


@kind("mauler", 92)
def shoulderblade(p, a):
    """Hides behind a shoulder blade larger than itself."""
    st = a.s * 7 - a.w * 5
    for x, s, i in ((4, -1, 0), (4, 1, 0.5), (-12, -1, 0.5), (-12, 1, 0)):
        leg(p, (x, s * 8), s * (1.0 if x > 0 else 1.9), 8, 8 + a.sway(i, 3), -s * 0.7, 3.4, SIN)
    p.plate([(10, -9), (-4, -12), (-18, -7), (-21, 1), (-16, 9), (0, 12), (10, 8)], Mat("hide", "8c6468", "c4ac84", 0.26, 5), 3, smooth=True, puff=0.85)
    for i in range(5):
        p.oval(-17 + i * 5.4, 0, 2.8, 3.8, BOA, None, high=0.8)
    p.tube([(6, 8), (15 + st, 12)], [4, 3], GRI, 8, smooth=False)
    p.tube([(6, -8), (15 + st, -9)], [4, 3], GRI, 8, smooth=False)
    p.oval(8, 0, 6, 5.4, BOA, 9, high=0.8)
    p.plate([(17 + st, -23), (25 + st, -19), (29 + st, -4), (27 + st, 14), (20 + st, 24), (15 + st, 21), (18 + st, 4), (13 + st, -12)], BOA, 14, 2.4, smooth=True, puff=0.3)
    p.tube([(18 + st, -17), (24 + st, -2), (19 + st, 17)], [1.4, 2.4, 1.2], OLD, None)
    p.crack([(24 + st, 5), (20 + st, 10), (22 + st, 16)], None, 1)


def draw(job):
    family, d, pose = job
    size, fn = KINDS[family]
    p = Fig(size, d * math.pi / 4, DARK, SUN)
    fn(p, pose)
    return p.render()


if __name__ == "__main__":
    poses = (Pose(0.12), Pose(0.62), Pose(w=1), Pose(s=1))
    jobs = [(k, 2, q) for k in KINDS for q in poses] + [(k, 0, poses[0]) for k in KINDS]
    jobs = [j for k in KINDS for j in jobs if j[0] == k]
    with Pool(12) as pool:
        show(pool.map(draw, jobs, 1), sys.argv[1], 10, int(sys.argv[2]), cell_=(92, 92), back=(96, 78, 86))
