from ink import *
from roster import boss

DARK, SUN = "10122c", "f4f6ff"
COPPER = Mat("iron", "cc7c50", "4c9484", 0.3, 6)
STEEL = Mat("iron", "7c88a8", "54486c", 0.26, 7)
CERAM = Mat("wax", "e0dcd0")
BLACK = Mat("chitin", "3c4060")
CLOUD = Mat("fur", "8490b8", "586088", 0.3)
SPARK = Lit("fff48c")


def insulator(p, x, y, t, n=3, r=6, z=None):
    for i in range(n):
        q = on(t, i * 4.4, x, y)
        p.move(q[0], q[1], t)
        p.plate([(-1.8, -r + i * 0.7), (1.8, -r + i * 0.7 + 1), (1.8, r - i * 0.7 - 1), (-1.8, r - i * 0.7)], CERAM, None if z is None else z + i, 1.4)
        p.move()


@boss("thunder/shelf", "The Rodsetter", 192, DARK, SUN, plan="Scorpion that plants rods", outline="A low copper scorpion with a sheaf of rods on one flank and a tail bent over to the other", uneven="Rods on the right flank; the tail comes over the left; one claw is a mallet, the other a clamp", stuff="Copper with green edges, white ceramic rings, scorched feet",
      who="It plants them, and then it steps back", shows="Each rod it sets hums before the bolt comes to it", idle="It taps a rod and listens", walk="Backwards, always with something between you and it", wind="The tail draws a rod from the sheaf", strike="Set, struck, away", hurt="Its feet spark",
      broken="It plants all it has left and stands in the middle", death="It is the tallest thing left, and the storm finds it")
def rodsetter(p, a):
    for i, (x, b) in enumerate(((10, 1.1), (-2, 1.5), (-14, 1.9), (-26, 2.4))):
        for s in (-1, 1):
            leg(p, (x, s * 11), s * b + a.sway(i * 0.25 + (s > 0) * 0.5, 0.15), 18, 20, -s * 0.8, 3.4, STEEL, BLACK, taper=0.2)
    for i, (x, r) in enumerate(((-40, 10), (-28, 14), (-15, 17), (0, 18), (14, 16))):
        p.plate([(x - 9, -r + 3), (x + 5, -r), (x + 9, 0), (x + 5, r), (x - 9, r - 3), (x - 6, 0)], COPPER, 5 + i * 0.7, 3, smooth=True, puff=0.5)
    u = a.w * 10
    tail = [(-44, 0), (-62, -10), (-68, -34), (-50, -52), (-22, -50), (2 + u, -36 + u * 0.5), (18 + u, -24 + u)]
    for i, q in enumerate(curve(tail, step=3)):
        p.oval(q[0], q[1], 7.5 - i * 0.22, 7.5 - i * 0.22, COPPER, 8 + i * 2.4, high=0.8)
    p.tube([(18 + u, -24 + u), (32 + u, -14 + u)], [3, 2], STEEL, 38, smooth=False)
    p.tube([(4 + u, -36 + u), (62 + u + a.s * 8, 0 + u)], 1.8, STEEL, 36, smooth=False)
    insulator(p, 40 + u, -14 + u, 0.52, 3, 6, 40)
    for i in range(5):
        y = 14 + i * 3.6
        if a.x:  # planted, all of them
            q = on(i * T / 5 + 0.5, 72, 0, 0)
            p.plate([on(k * T / 6, 6, *q) for k in range(6)], CERAM, 1, 2)
            p.tube([q, on(i * T / 5 + 0.5, 82, 0, 0)], 2.4, STEEL, 8, smooth=False)
            p.lamp(q[0], q[1], 3, SPARK)
            continue
        p.tube([(-46 - i * 3, y + 4), (18 - i * 5, y)], 1.8, STEEL, 14 + i, smooth=False)
        p.oval(18 - i * 5, y, 2.6, 2.6, CERAM, 20, high=0.8)
    if a.x:
        for i in range(5):
            u0, u1 = on(i * T / 5 + 0.5, 70, 0, 0), on(i * T / 5 + T / 5 + 0.5, 70, 0, 0)
            m = ((u0[0] + u1[0]) * 0.52 + 4, (u0[1] + u1[1]) * 0.52 - 4)
            p.under = True
            p.tube([u0, m, u1], 0.8, SPARK, 1, smooth=False)
            p.under = False
    p.tube([(-20, 10), (-22, 34)], 2.2, Mat("hide", "7c5444"), 24)
    p.tube([(16, 12), (30, 26), (46, 22)], [5, 4.4, 4], COPPER, 9)
    p.plate([(42, 12), (60, 11), (62, 32), (44, 33)], STEEL, 14, 3)
    p.tube([(16, -12), (30, -26), (44, -22)], [5, 4.4, 4], COPPER, 9)
    for v in (-0.5, 0.35):
        p.tube([(44, -22), on(v, 11, 44, -22), on(v * 0.2, 20, 44, -22)], [3.6, 3, 1.2], STEEL, 12)
    p.oval(24, 0, 9, 11, BLACK, 12, high=0.8)
    for y in (-5, 0, 5):
        p.lamp(29, y, 1.3, SPARK)


@boss("thunder/pylons", "Lineman Orrick", 200, DARK, SUN, plan="Walking pylon", outline="Two lattice cross-arms on a lattice spine, cables sagging from the ends, a hook arm in front", uneven="The left cross-arm is torn half away and its cables drag; the right carries all the load", stuff="Galvanised lattice, brown ceramic, black cable, a leather belt",
      who="Do not touch the wires. It is the wires", shows="The cable that hums is the one the beam will run along", idle="A small steady hum", walk="Planted. It will only turn", wind="Insulators light from the spine outwards", strike="The line goes live from end to end", hurt="A cable drops and dances",
      broken="The spine leans and every cable is loose", death="The hum stops across the whole valley")
def orrick(p, a):
    zinc, cable = Mat("iron", "9ca8c0", "7c6c78", 0.2), Mat("chitin", "2c3048")

    def lattice(x0, y0, x1, y1, w0, w1, z, n):
        t = math.atan2(y1 - y0, x1 - x0) + math.pi / 2
        l = [(on(t, w0 + (w1 - w0) * k / n, x0 + (x1 - x0) * k / n, y0 + (y1 - y0) * k / n), on(t, -(w0 + (w1 - w0) * k / n), x0 + (x1 - x0) * k / n, y0 + (y1 - y0) * k / n)) for k in range(n + 1)]
        for k in range(n):
            p.tube([l[k][0], l[k + 1][1]], 1.3, zinc, z, smooth=False)
            p.tube([l[k][1], l[k + 1][0]], 1.3, zinc, z, smooth=False)
        for s in (0, 1):
            p.tube([l[0][s], l[-1][s]], 1.9, zinc, z + 1, smooth=False)

    for x, y in ((30, -24), (30, 24), (-46, -20), (-46, 20)):
        p.tube([(x * 0.5, y * 0.4), (x, y)], [3, 2.4], zinc, 1, smooth=False)
        p.plate([(x - 6, y - 6), (x + 6, y - 6), (x + 6, y + 6), (x - 6, y + 6)], Mat("stone", "8c8c98"), 1, 2.4)
    lattice(-52, 0, 34, 0, 13, 9, 6, 6)
    w = a.sway(0, 3)
    for x, l in ((-34, 80), (0, 70)):
        d0 = a.s * 20 - a.w * 20 + a.x * (26 if x else -34)
        l -= a.x * 14
        lattice(x, 6, x + 2 + d0, l, 8, 3, 16, 5)
        for d in (0.95, 0.6):
            q = (x + 1 + d0 * d, l * d)
            insulator(p, q[0] + 4, q[1], 0.0, 3, 5.5, 20)
            if a.x:  # loose
                p.tube([(q[0] + 15, q[1]), (q[0] + 20, q[1] + 12), (q[0] + 10, q[1] + 20 + w), (q[0] + 24, q[1] + 24 * d)], 1.6, cable, 12)
                p.lamp(q[0] + 24, q[1] + 24 * d, 1.6, SPARK)
                continue
            p.tube([(q[0] + 15, q[1]), (q[0] + 34, q[1] - 5 + w), (q[0] + 60 - abs(d0), q[1] + 2)], 1.6, cable, 12)
            if a.w or a.s:
                p.line([(q[0] + 15, q[1]), (q[0] + 34, q[1] - 5 + w), (q[0] + 60 - abs(d0), q[1] + 2)], SPARK, 1 + int(a.s * 2), True)
    lattice(-34, -6, -40, -44, 8, 6, 16, 3)
    p.tube([(-42, -40), (-52, -58), (-34, -68), (-46, -80 + w)], 1.6, cable, 3)
    p.tube([(-36, -44), (-20, -60), (-4, -50 + w), (6, -66)], 1.6, cable, 3)
    lattice(0, -6, 2, -28, 8, 6, 16, 2)
    k = (40, -22)
    p.tube([(18, -8), k], [4, 3.6], BLACK, 18, smooth=False)
    p.tube([k, (62 + a.s * 10, -14)], [3.6, 3], BLACK, 19, smooth=False)
    p.tube([(62 + a.s * 10, -14), (74 + a.s * 10, -10), (74 + a.s * 10, 2), (64 + a.s * 10, 4)], [2.6, 2.6, 2.2, 1], COPPER, 22)
    p.plate([(16, -10), (34, -9), (40, 0), (34, 9), (16, 10), (10, 0)], BLACK, 22, 3)
    p.oval(28, 0, 9, 8.5, Mat("iron", "e0b040"), 26, high=0.9)
    p.tube([(18, 0), (36, 0)], 1.5, Mat("iron", "e0b040"), 34)
    for y in (-4, 4):
        p.lamp(37, y, 1.4, SPARK)
    if a.x:
        p.tear([(-70, -16), (-24, -16), (-20, 0), (-24, 16), (-70, 16)], -4, -14, 0.4)


@boss("thunder/spur", "Cloudcutter", 236, DARK, SUN, plan="Heron with shears", outline="Long blade wings, one spread and one folded, and a beak that is a pair of tailor's scissors", uneven="Left wing full out; right wing hinged shut like a pocket knife", stuff="Blue-black feathers with steel edges, scissor steel, yellow legs",
      who="A heron, more or less; more or less alive", shows="The shears open to the angle at which the walls will cross", idle="It stands on one leg and hones the beak", walk="It passes once, high, and its shadow comes first", wind="The beak opens", strike="Snip", hurt="It drops three feathers and they stand in the ground",
      broken="The hinge breaks: two blades, two passes at once", death="It folds, wing, wing, neck, beak")
def heron(p, a):
    quill, edge = Mat("feather", "56689c", "38426c", 0.3, 6), Mat("iron", "d8e0ec")
    f = a.sway(0, 0.12)
    for s, t in ((-1, 2.9), (1, 3.3)):
        p.tube([(-24, s * 4), on(t, 38, -24, s * 4), on(t + 0.1, 62, -24, s * 4)], [2, 1.6, 1.2], Mat("chitin", "d8a840"), 1, smooth=False)
        claws(p, on(t + 0.1, 62, -24, s * 4), t, 3, 9, 1, Mat("chitin", "d8a840"), 0.5)
    p.move(0, 0, -f)
    p.tube([(8, -6), (14, -34), (-4, -66)], [8, 6, 4], quill, 8)
    for i in range(9):
        t = -1.62 - i * 0.13
        q = (13 - i * 2.2 if i < 5 else 6 - (i - 4) * 4, -18 - i * 6)
        l = 50 - abs(i - 6) * 3
        p.plate([on(t + 0.16, 4, *q), on(t + 0.06, l * 0.8, *q), on(t - 0.06, l, *q), on(t - 0.12, l * 0.75, *q), on(t - 0.16, 4, *q)], quill if i % 3 else edge, 3 + i * 0.4, 1.3)
    p.move()
    p.plate([(10, 8), (0, 20), (-34, 26), (-74, 20), (-60, 14), (-30, 8)], quill, 9, smooth=True, puff=0.4, grain=math.pi)
    p.line([(-2, 19), (-34, 25), (-72, 20)], 0.45)
    p.tube([(-46, 0), (-24, 0), (2, 0), (16, 0)], [4, 12, 14, 8], quill, 12)
    for v in (-0.16, 0, 0.16):
        p.plate([on(math.pi + v - 0.08, 10, -30, 0), on(math.pi + v, 42, -30, 0), on(math.pi + v + 0.08, 10, -30, 0)], quill, 6, 1.4)
    p.tube([(12, 0), (26, -10), (36, 6), (46, 2)], [7, 5, 4.4, 5], Mat("feather", "8c9cc4"), 18)
    p.oval(50, 2, 9, 7.5, Mat("feather", "8c9cc4"), 22, high=0.8)
    p.plate([(46, -3), (34, -9), (20, -8), (32, -4)], quill, 28, 1.4)
    g = 0.06 + a.w * 0.5
    for s in (-1, 1):
        p.move(56 - a.x * 6, 2 + s * a.x * 20, s * (g + a.x * 0.3))
        p.plate([(-3, -s * 1), (4, s * 4), (40, s * 1), (44, -s * 0.5), (8, -s * 1.5)], edge, 24 + s, 1.3)
        p.move()
    p.oval(57, 2, 2.6, 2.6, COPPER, 30, high=0.5)
    for y in (-3, 6):
        p.lamp(52, y, 1.3, SPARK)
    if a.x:
        p.move(0, 0, -f)
        p.tear([(-40, -110), (30, -110), (30, -50), (4, -46), (-14, -56), (-40, -52)], -22, 8, -0.5)
        p.move()
        for s in (-1, 1):
            p.tube([(50, 2 + s * 6), (52, 2 + s * 20)], [3, 2], COPPER, 24)


@boss("thunder/squall", "The Eye of It", 232, DARK, SUN, plan="Small thing in a big cloud", outline="A curl of cloud like a comma, with a dark hole in it and something small crouched inside", uneven="The cloud streams off to the left in one long tail; the hole is off centre", stuff="Wet wool-grey cloud, rain, a dry thin animal with big ears",
      who="The squall is only what it wears. Under it, it is afraid of thunder", shows="The cloud winds tighter before the spin; rods fall under its darkest part", idle="Two eyes look out, and withdraw", walk="It is blown about and pretends it meant to", wind="The cloud darkens from the rim", strike="It wrings the cloud out", hurt="A tuft is torn away and it pulls the rest closer",
      broken="Half the cloud is gone; it runs, and it is quick", death="Clear sky, for a moment")
def squall(p, a):
    dark, pelt = Mat("fur", "545c8c", "3c4068", 0.3), Mat("fur", "d8b888")
    t0 = a.t * 0.5 + a.w * 0.5
    puffs = []
    for i in range(17):
        k = i / 16
        t = 0.9 + k * 5.6 + t0
        r = 32 - 6 * math.sin(k * 3) + max(0, k - 0.5) ** 1.3 * 150
        puffs.append((math.cos(t) * r - 2, math.sin(t) * r * 0.92, 19 - k * 12 if k > 0.6 else 17 + (i * 7 % 4)))
    if a.x:  # half the cloud is gone, and what was inside is out and running
        puffs = [(x * 0.8 - 26, y * 0.8, r * 0.85) for x, y, r in puffs[4:9]]
        for s, i in ((-1, 0), (1, 0.5)):
            for x in (16, -24):
                d = a.sway(i + (x < 0) * 0.5, 8)
                p.tube([(x, s * 7), (x + 8 + d, s * 20), (x + 20 + d, s * 24)], [6, 4, 2.4], pelt, 1)
        p.tube([(-30, 0), (-10, 0), (14, 0)], [10, 13, 10], pelt, 3)
    for i, (x, y, r) in enumerate(puffs):
        p.oval(x + 3, y + 3, r + 2, r + 1, dark, 2 + i * 0.1, high=0.3)
    for i, (x, y, r) in enumerate(puffs):
        p.oval(x, y, r, r * 0.92, CLOUD, 8 + i * 0.6, a=i, high=0.7)
        p.line([on(i, r * 0.5, x, y), on(i + 0.8, r * 0.55, x, y), on(i + 1.5, r * 0.4, x, y)], 0.25, smooth=True)
    if not a.x:
        p.oval(-2, 0, 20, 18, BLACK, 5, high=0.1)
    p.shift(a.x * 22)
    p.oval(-6, 2, 10, 8, pelt, 9, high=0.8)  # the one inside
    p.oval(4, 1, 7, 6.5, pelt, 13, high=0.8)
    for s in (-1, 1):
        p.plate([(3, s * 5 + 1), (-3, s * 17 + 1), (8, s * 9 + 1)], pelt, 16, 1.4, smooth=True, puff=0.3)
        p.oval(7.5, 1 + s * 3, 2.4, 2.4, BLACK, None, high=0.8)
        p.lamp(8, 1 + s * 3, 1.2, SPARK)
    p.tube([(-12, 6), (-16, 12), (-8, 14)], [2.4, 2, 1], pelt, 12)
    p.shift()
    if a.w or a.s:
        for t in (0.6, 2.7, 4.5):
            q = on(t, 40, 0, 0)
            p.line([q, (q[0] + 6, q[1] + 5), (q[0] + 3, q[1] + 8), (q[0] + 12, q[1] + 14)], SPARK, 2)


@boss("thunder/dynamo", "Old Commutator", 192, DARK, SUN, plan="Rotor carried by a frame", outline="A long copper-wound drum lying across a pair of walking frames, one brush arm raised", uneven="The left bearing is worn, so the drum sits low on that side; the brushes are all on the right", stuff="Lacquered copper windings, mica slots, cast iron, carbon dust",
      who="Still turning. Nothing is plugged in", shows="The slots flash past faster and faster, then stop at the sector that will close", idle="Turning, turning", walk="The frames step while the drum stays level", wind="The brushes come down", strike="Blue fire all the way round", hurt="A bar lifts and knocks at every turn",
      broken="It jumps its bearings and rolls", death="It runs down. It takes a long time")
def commutator(p, a):
    iron, wound = Mat("iron", "5c6484", "7c5450", 0.26), Mat("iron", "d88448")
    for s, y in ((-1, -56), (1, 54)):
        for i, x in enumerate((26, -26)):
            q = (x * 1.5 + a.sway(i * 0.5 + (s > 0) * 0.25, 6), y + s * 8)
            p.tube([(x * 0.3, y), q], [6, 5], iron, 2, smooth=False)
            p.plate([(q[0] - 8, q[1] - 6), (q[0] + 8, q[1] - 6), (q[0] + 9, q[1] + 6), (q[0] - 9, q[1] + 6)], iron, 2, 2.4)
        p.plate([(-15, y - 8), (15, y - 8), (18, y), (15, y + 8), (-15, y + 8), (-18, y)], iron, 6, 4)
    p.move(a.x * 10, a.x * -4, 0.07 + a.x * 0.85)  # off its bearings
    p.tube([(0, -62), (0, 60)], 6, STEEL, 10, smooth=False)
    o = (a.t * 24) % 9

    def drum(y0, y1, r, mat, z):  # seen from the side it is a barrel: round across, straight along
        p.plate([(-r, y0), (-r, y1), (r, y1), (r, y0)], mat, z, r * 0.62, puff=0.35)

    drum(-40, 20, 27, wound, 8)
    for i in range(6):
        x = -24 + ((i * 9 + o) % 50)
        p.line([(x, -39), (x + 5, 19)], -0.5, 2)
        p.line([(x + 3, -39), (x + 8, 19)], 0.25)
    for y in (-46, -12, 16):
        drum(y, y + 7, 30, iron, 14)
    drum(24, 44, 20, Mat("iron", "ecb470"), 9)
    if a.w or a.s:
        for i in range(4):
            y = -36 + i * 14
            p.line([(-24, y), (-12, y + 5), (-2, y - 2), (12, y + 6), (24, y + 1)], SPARK, 2 + int(a.s))
        if a.s:  # fire all the way round
            for i in range(9):
                y = -44 + i * 11
                for s in (-1, 1):
                    p.tube([(s * 28, y), (s * (38 + i * 7 % 3 * 4), y + 5), (s * 34, y + 9)], [2.6, 1.8, 0.6], SPARK, 8, smooth=False)
    for i in range(7):
        p.line([(-18 + i * 6, 25), (-18 + i * 6, 43)], -0.6)
    p.move()
    for i, y in enumerate((27, 36)):
        p.tube([(-14, 60), (-30, 48), (-24 + a.w * 6, y)], [3.4, 3, 2.4], COPPER, 30 + i)
        p.plate([(-28 + a.w * 6, y - 3), (-16 + a.w * 6, y - 3), (-16 + a.w * 6, y + 3), (-28 + a.w * 6, y + 3)], BLACK, 33, 1)
        if a.w or a.s:
            p.lamp(-15, y, 2.4, SPARK)
    p.plate([(16, 46), (34, 46), (42, 54), (34, 64), (16, 62)], iron, 14, 3)
    p.lamp(37, 54, 2.4, SPARK)
    p.tube([(-8, -56), (22, -62), (38 + a.s * 8, -46)], [6, 5, 4], iron, 14)
    claws(p, (38 + a.s * 8, -46), 0.4, 3, 14, 2.6, COPPER, 0.45)


@boss("thunder/podium", "First Violin", 184, DARK, SUN, plan="Cricket that is its own violin", outline="A violin's body for an abdomen, long folded hind legs, one of them holding the bow", uneven="The neck of the instrument passes the head on the left; the bow is on the right", stuff="Old varnish, spruce, gut strings, horsehair",
      who="It has never once followed the baton", shows="The bow is drawn back as far as the wall of notes will be long", idle="It tunes. It is never satisfied", walk="Sideways, in short leaps, without looking", wind="The bow comes up", strike="Down-bow: a wall. Up-bow: a fan", hurt="A string goes",
      broken="All the strings are gone and it plays the wood", death="One held note, very well played")
def violin(p, a):
    varn, spruce, limb = Mat("wood", "b05c34", "6c3428", 0.2), Mat("wood", "e09c54"), Mat("chitin", "6c4c44")
    for s in (-1, 1):
        k = (-54, s * 46)
        p.tube([(-8, s * 14), k], [7, 3.4], limb, 3, smooth=False)
        p.tube([k, (-6 + a.s * 10, s * 58)] if s < 0 else [k, (0, 44)], [2.8, 1.8], limb, 4, smooth=False)
        for i in range(4):
            q = (-46 + i * 10, s * (47 + i * 2.6)) if s < 0 else (-44 + i * 10, 46)
            p.tube([q, (q[0] - 3, q[1] + s * 5)], [1.4, 0.6], limb, 4)
        leg(p, (22, s * 8), s * 0.9, 16, 16, -s * 0.6, 2.6, limb, taper=0.3)
    p.plate([(12, -15), (2, -20), (-10, -17), (-16, -12), (-24, -14), (-36, -25), (-54, -26), (-66, -12), (-68, 0), (-66, 12), (-54, 26), (-36, 25), (-24, 14), (-16, 12), (-10, 17), (2, 20), (12, 15), (16, 0)], varn, 8, 3, smooth=True, puff=0.25, grain=0.0)
    p.plate([(9, -12), (0, -16), (-10, -13), (-16, -8), (-24, -10), (-36, -20), (-53, -21), (-62, -10), (-63, 0), (-62, 10), (-53, 21), (-36, 20), (-24, 10), (-16, 8), (-10, 13), (0, 16), (9, 12), (12, 0)], spruce, 14, 1.4, smooth=True, puff=0.3)
    for s in (-1, 1):
        p.line([(-12, s * 8), (-15, s * 10), (-26, s * 9), (-30, s * 12)], "3c1c1c", 1, True)
    p.plate([(-32, -9), (-29, -9), (-29, 9), (-32, 9)], Mat("wood", "f0d09c"), 22, 1)
    p.plate([(-28, -3.4), (62, -11), (62, -6), (-28, 3.4)], BLACK, 24, 1)
    for i in range(3):
        p.line([(-58, -2 + i * 2), (60, -10 + i * 1.4)], "f8ecd0")
    p.plate([(60, -14), (74, -15), (80, -10), (74, -4), (60, -4)], varn, 24, 2, smooth=True)
    for x, y in ((64, -18), (71, -19), (66, 0), (73, -1)):
        p.oval(x, y, 2.6, 2, BLACK, 22)
    p.plate([(12, -10), (26, -11), (30, 8), (18, 14), (10, 10)], limb, 20, smooth=True, puff=0.8)
    p.oval(33, 7, 10, 9, limb, 27, high=0.85)
    for s, y in ((-1, 1), (1, 13)):
        p.oval(37, y, 3.4, 3.4, BLACK, 32, high=0.9)
        p.lamp(38.5, y, 1.1, SPARK)
        p.tube([(40, 7 + s * 3), (62, 16 + s * 10), (58, 36 + s * 16)], [1.2, 0.9, 0.6], limb, 30)
    b = -1.35 + a.w * 0.5 - a.s * 0.5
    p.move(-20 + a.w * 8 - a.s * 10, 8, b + 2.9)
    p.tube([(-52, 0), (0, -4), (50, 0)], 1.5, Mat("wood", "7c4030"), 32)
    p.line([(-50, 3), (48, 3)], "fff8e8", 1)
    p.move()
    if a.x:
        p.move(30, -9, -0.12)
        p.gone([(-70, -2.4), (32, -2.6), (32, -1), (-70, 0)], BLACK)
        p.move()
        p.tear([(42, -26), (92, -26), (92, 6), (42, 2), (47, -8)], -6, -22, -0.7)
        p.crack([(-60, 10), (-46, 6), (-36, 14), (-20, 8)], "3c1c1c", 4)
        p.pit([(-56, -12), (-44, -16), (-40, -6), (-52, -4)])
        for i, (x, y) in enumerate(((40, -10), (36, -16), (44, -4))):
            p.tube([(x, y), (x + 10, y - 10 + i * 4), (x + 4, y - 20 + i * 6)], 0.75, Mat("bone", "f8ecd0"), 30)


@boss("conductor", "The Conductor", 332, DARK, SUN, plan="Thin man taller than the weather", outline="A long narrow figure with one arm as long as its body, coat-tails split into insulators, white hair blown to one side", uneven="Baton arm on the right, enormous; the left hand is small and pressed to an ear", stuff="Black tailcoat worn blue at the seams, white ceramic, copper baton, hair like a struck match",
      who="The storm was an orchestra once. It will be again when they get it right", shows="The baton draws the beat in the air; every strike falls exactly on it", idle="It listens, and is disappointed", walk="One stride for every bar", wind="The baton goes up and everything goes quiet", strike="Down-beat", hurt="It loses its place and the storm goes on without it for a bar",
      broken="Phase two: the tails lift and become four more arms, each with a rod. Phase three: it throws away the baton and conducts with the lightning itself", death="It lowers its hand. Rain, for the first time")
def conductor(p, a):
    coat, shirt, hair = Mat("cloth", "4c5488"), Mat("cloth", "f0f0f4"), Mat("fur", "f4f4ec")
    skin = Mat("plain", "d8c8c4")
    w = a.sway(0, 3)
    # tails
    tails = [(-0.5, 78, -11), (-0.16, 104, -4), (0.2, 96, 4), (0.5, 66, 10)]
    for i, (v, l, y) in enumerate(tails):
        v = v * (0.62 + a.x * 2.2) + a.sway(i * 0.2, 0.04)
        q = on(math.pi - v, l, -14, y)
        t = math.atan2(q[1] - y, q[0] + 14)
        m = on(t + 0.1, l * 0.55, -14, y)
        p.plate([on(t + 1.57, 11, -8, y), on(t + 1.57, 10, *m), on(t + 1.57, 4, *q), on(t - 1.57, 4, *q), on(t - 1.57, 10, *m), on(t - 1.57, 11, -8, y)], coat, 3 + i % 2 * 2, 2, smooth=True, puff=0.55, grain=t)
        insulator(p, *on(t, -6, *q), t, 4, 8, 10)
        p.tube([on(t, 8, *q), on(t, 20, *q)], [1.8, 1], COPPER, 10, smooth=False)
    for i, s in ((0, -1), (0.5, 1)):
        p.oval(8 + a.sway(i, 10), s * 7, 11, 4.6, BLACK, 1)
    p.plate([(-30, -10), (-10, -17), (12, -22), (24, -12), (24, 13), (12, 24), (-10, 18), (-30, 11)], coat, 8, smooth=True, puff=0.7)
    p.seam([(-28, 0), (0, 0)])
    for s in (-1, 1):
        p.oval(8, s * 20, 9, 8, coat, 14, high=0.7)
        for i in range(4):
            p.tube([on(s * (1.0 + i * 0.35), 5, 8, s * 21), on(s * (1.0 + i * 0.35), 12, 8, s * 21)], [1.6, 1], COPPER, 13)
    # the small hand, to the ear
    p.tube([(8, -20), (28, -38), (38, -18)], [6.5, 5, 4], coat, 18)
    hand(p, (38, -18), 1.7, 9, skin, 4, 0.18, 1.2)
    # the baton arm
    b = 0.42 - a.w * 1.15 + a.s * 0.75
    k = on(b + 0.35, 46, 10, 22)
    h = on(b - 0.15, 48, *k)
    p.tube([(8, 21), k], [8, 6.4], coat, 20, smooth=False)
    p.tube([k, h], [6, 4.6], coat, 22, smooth=False)
    t = b - 0.15
    p.tube([on(t, -7, *h), on(t, 1, *h)], 5.6, shirt, 27, smooth=False)
    hand(p, on(t, 3, *h), t, 11, skin, 4, 0.2, 1.5)
    if a.x < 1:
        p.tube([on(t, 6, *h), on(t - 0.1, 62, *h)], [2.4, 1.2], COPPER, 32, smooth=False)
        q = on(t - 0.1, 60, *h)
        p.oval(q[0], q[1], 3.6, 3.6, COPPER, 32)
        p.lamp(q[0], q[1], 2.8 + a.w * 1.5, SPARK)
    if a.w or a.s or a.x:
        q = on(t - 0.1, 30 if a.x else 60, *h)
        for v in (-0.7, 0.4):
            p.line([q, on(t + v, 10, *q), on(t + v - 0.8, 13, *on(t + v, 10, *q)), on(t + v, 14, *on(t + v, 20, *q))], SPARK, 2)
    # shirt, tie, head
    p.plate([(18, -7), (30, -4), (30, 5), (18, 8), (12, 0)], shirt, 24, 2)
    p.plate([(27, -6), (31, 0), (27, 7), (33, 6), (34, 0), (33, -5)], shirt, 28, 1)
    p.oval(28, 0, 10, 9, skin, 30, high=0.85)
    p.plate([(32, -7), (42, -2), (45, 1), (40, 5), (32, 7)], skin, 34, smooth=True, puff=0.7)
    for i, (x, y, x2, y2) in enumerate(((30, 6, 8, 20), (27, 3, -4, 10), (26, 0, -10, -2), (26, -4, -8, -16), (30, -6, 4, -26), (32, -5, 16, -32))):
        p.tube([(x, y), ((x + x2) / 2 + 2, (y + y2) / 2 - 3), (x2, y2 - 4 + a.sway(i * 0.2, 3))], [4.6, 4.4, 0.8], hair, 40 + i)
    p.line([(37, -4), (40, -1)], -0.8)
    p.line([(37, 5), (40, 2)], -0.8)
