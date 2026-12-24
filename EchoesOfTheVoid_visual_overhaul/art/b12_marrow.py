from ink import *
from roster import boss

DARK, SUN = "1e1420", "fff2e0"
BONE = Mat("bone", "ecdcb8", "b08c68", 0.24, 6)
OLD = Mat("bone", "c4ac84", "8c6850", 0.3, 6)
GRISTLE = Mat("flesh", "c46c6c")
SINEW = Mat("flesh", "8c4450")
STEEL = Mat("iron", "ccd4d8", "8c5044", 0.24, 5)
APRON = Mat("cloth", "d8ccb4", "8c4048", 0.26, 5)
TEAL = Lit("6cf4d8")


@boss("marrow/ribs", "The Sawbones", 224, DARK, SUN, plan="Butcher surgeon", outline="A thick stooped back in an apron, one arm ending in a bow saw longer than a man", uneven="Right arm: the saw, bolted to the bone. Left arm: a normal hand with a roll of catgut", stuff="Starched apron gone brown, bone plate, bright steel", who="It means to help", shows="The saw is laid along the line of the ribs before they close",
      idle="It wipes the blade, finds a spot, wipes again", walk="Straight to the patient", wind="The saw is drawn back its full length", strike="One stroke", hurt="It ties itself off and carries on", broken="It takes off the damaged arm and uses it", death="It lies down on its own table")
def sawbones(p, a):
    skin = Mat("hide", "b08880")
    for i, s in ((0, -1), (0.5, 1)):
        p.oval(4 + a.sway(i, 8), s * 10, 11, 6, Mat("hide", "5c4040"), 1)
    p.plate([(-22, -20), (2, -28), (18, -18), (20, 12), (6, 28), (-20, 24), (-32, 4)], skin, 3, smooth=True, puff=0.85)
    for i in range(6):  # spine pushing through
        p.oval(-26 + i * 7, -2 + (i % 2), 4, 5, BONE, None, high=0.8)
    p.plate([(-6, -26), (18, -18), (22, 0), (20, 14), (-2, 26), (6, 0)], APRON, 9, 2, smooth=True, puff=0.4)
    for s in (-1, 1):
        p.tube([(0, s * 24), (-14, s * 12), (-20, s * 2)], 2, APRON, 16)
    if a.x:
        p.oval(6, -24, 8, 7, Mat("flesh", "a83c44"), 14, high=0.4)
        p.oval(7, -26, 3.4, 3, BONE, 20, high=0.8)
    else:
        p.tube([(4, -22), (24, -30), (32, -18)], [9, 7, 5], skin, 10)
        hand(p, (32, -18), 0.3, 9, skin, 4, 0.25, 1.6)
        p.oval(41, -14, 6, 5, Mat("cloth", "f0e8d8"), 16, high=0.6)
    p.tube([(4, 24), (20, 38)], [11, 8], skin, 12)
    x = -a.w * 16 + a.s * 16
    if a.x:  # the old arm, held by the shoulder end
        p.tube([(34, 38), (48, 26), (58, 12)], [6, 7.5, 6], skin, 24)
        p.tube([(58, 12), (62, -8)], [6, 5], skin, 24, smooth=False)
        hand(p, (62, -8), -1.4, 12, skin, 4, 0.35, 2)
        p.oval(33, 38, 4, 5, BONE, 30, high=0.8)
        x -= 44
    p.tube([(20, 38), (36 + x, 36)], [7, 5], BONE, 14, smooth=False)
    p.move(36 + x, 36, -0.22)
    p.tube([(-10, 0), (2, 14), (46, 15), (52, 0)], 2.6, STEEL, 18, smooth=False)
    p.plate([(-12, -3), (54, -3), (54, 2), (-12, 2)], STEEL, 20, 1)
    for i in range(11):
        p.plate([(-10 + i * 5.8, -3), (-7 + i * 5.8, -7), (-5 + i * 5.8, -3)], STEEL, 20, 0.8)
    p.rivets([(-9, 0), (50, 0)])
    p.move()
    p.oval(16, 0, 9, 8.5, skin, 22, high=0.85)
    p.plate([(18, -8), (26, -6), (28, 0), (26, 7), (18, 8), (20, 0)], Mat("cloth", "f0e8d8"), 28, 1.5, puff=0.5)
    p.tube([(10, -8), (10, 8)], 2, Mat("hide", "5c4040"), 30)
    p.oval(20, 6, 3.4, 3.4, STEEL, 33, high=0.4)
    p.lamp(20.5, 6, 1.6, TEAL)


@boss("marrow/chambers", "The Fourth Valve", 176, DARK, SUN, plan="Heart that walks", outline="A lopsided muscle with cut pipes on top, walking on its own vessels", uneven="One chamber is three times the others; the great vessel bends right and ends in a clamp", stuff="Wet muscle, yellow fat, a bone clasp holding a torn seam",
      who="The other three have stopped. It does their beats as well", shows="It swells twice, small then large: the ring goes out on the large", idle="Lub", walk="Dub", wind="It fills until the seam strains", strike="It empties", hurt="It misses one", broken="The clasp breaks and it beats twice as fast", death="It waits for the next one")
def valve(p, a):
    meat, fat, vein = Mat("flesh", "c4545c", "8c3448", 0.24, 7), Mat("wax", "e8c884"), Mat("flesh", "6c70a4")
    b = 1 + a.w * 0.16 - a.s * 0.1 + a.sway(0, 0.03)
    for i, (x, y, x2, y2, x3, y3) in enumerate(((16, -22, 26, -44, 44, -50), (24, 18, 44, 34, 56, 28), (-20, -26, -36, -46, -26, -60), (-30, 14, -56, 24, -66, 14), (-8, 30, -14, 50, 4, 58))):
        d = a.sway(i * 0.2, 4)
        p.tube([(x, y), (x2, y2 + d), (x3 + d, y3)], [7, 5, 2.4], vein if i % 2 else meat, 1)
        for v in (-0.5, 0.5):
            t = math.atan2(y3 - y2, x3 - x2) + v
            p.tube([(x3 + d, y3), on(t, 9, x3 + d, y3)], [2, 0.8], vein if i % 2 else meat, 1)
    p.plate([(34 * b, -4), (22 * b, -26 * b), (-4, -34 * b), (-28 * b, -26 * b), (-36 * b, -4), (-28 * b, 16), (-6, 26 * b), (20 * b, 22 * b)], meat, 4, smooth=True, puff=0.95)
    p.oval(-14, 20, 16 * b, 13 * b, meat, 9, a=0.4, high=0.8)
    p.oval(-28, -12, 13, 12, meat, 10, high=0.8)
    p.tube([(20 * b, -24 * b), (2, -4), (-16, 6), (-32, 12)], [2, 4, 4, 3], fat, None)
    for q in ([(4, -6), (16, 6), (26, 4)], [(-6, 0), (-4, 14), (8, 20)], [(6, -10), (8, -22)]):
        p.tube(q, [2, 1.6, 1][: len(q)], vein, None)
    p.tube([(-22, -8), (-34, 6), (-22, 24), (2, 30)], [10, 10, 9, 8], vein, 22)
    p.tube([(-22, -8), (-10, -20), (0, -36)], [9, 8, 7], meat, 24)
    p.pit([(-4, -40), (6, -38), (4, -32), (-5, -33)])
    p.tube([(0, 24), (4, 36)], 3, BONE, 30, smooth=False)
    p.tube([(-6, 27), (-2, 38)], 3, BONE, 30, smooth=False)
    if not a.x:
        for i in range(4):
            p.tube([(14 + i * 5, -12 + i * 3), (10 + i * 5, 0 + i * 3)], 1.8, BONE, None, smooth=False)
    p.line([(12, -4), (32, 5)], TEAL if a.w or a.x else -0.6, 2)
    if a.x:
        p.tear([(2, -40), (12, -18), (8, -6), (18, 2), (14, 30), (50, 40), (50, -40)], 11, -3, 0.12, Mat("flesh", "5c2438"))
        p.crack([(8, -24), (6, -8), (14, 4), (12, 20)], TEAL, 5)
        for x, y, t in ((52, -26, 0.4), (58, 4, 1.8), (46, 38, 0.9)):
            p.tube([on(t, 7, x, y), on(t, -7, x, y)], 1.8, BONE, 2, smooth=False)


@boss("marrow/spine", "Vertebrat", 200, DARK, SUN, plan="Backbone on its own", outline="Thirty bones in a hooked line, spines all combed one way, a tail end that never grew a hip", uneven="The long processes stand only on the left; the right side is worn smooth from crawling", stuff="Dry ivory with brown marrow, discs like slices of rubber",
      who="It is the last thirty bones of something. It would like the rest back", shows="Each spear rises where one of its own bones has just gone flat", idle="It clicks through its joints in order", walk="It flows round to your side", wind="It arches", strike="The spines go down and come up under you", hurt="A disc slips out", broken="It splits into three short ones",
      death="A row of bones")
def vertebrat(p, a):
    disc = Mat("flesh", "a07c90")
    way = [(-70, 34 + a.sway(0, 4)), (-76, 4), (-56, -26 + a.sway(0.2, 4)), (-22, -30), (0, -8 + a.w * -6), (4, 20), (28, 34), (52, 18 + a.w * -10)]
    line = curve([q + (r,) for q, r in zip(way, (3, 5, 7, 9, 10, 10, 10, 9))], step=2)
    n = len(line)
    for i in range(n - 1):
        (x, y, r), (x2, y2, _) = line[i], line[i + 1]
        t = math.atan2(y2 - y, x2 - x)
        if a.x:  # three of them now
            k = i * 3 // (n - 1)
            if k < 2 and (i + 1) * 3 // (n - 1) > k:
                continue
            p.shift(*((-6, 32), (12, 23), (22, 44))[k])
        p.oval((x + x2) / 2, (y + y2) / 2, 3.4, r * 0.8, disc, 4, a=t, high=0.6)
        for s, l in ((-1, 2.6 + a.w * 0.5), (1, 1.15)):
            e = on(t + s * 1.75, r * l + (3 if i % 2 and s < 0 else 0), x, y)
            p.tube([(x, y), e], [3.4, 1.4 if s < 0 else 2.6], BONE, 6, smooth=False)
        p.plate([on(t + 0.7, r * 1.05, x, y), on(t - 0.7, r * 1.05, x, y), on(t - 2.4, r, x, y), on(t + 2.4, r, x, y)], BONE, 8, 3, smooth=True, puff=0.6)
        p.tube([on(t, 3, x, y), on(t + math.pi, 6, x, y)], [2.4, 1.2], OLD, None)
    x, y, _ = line[-1]
    p.move(x, y, -0.55)
    p.plate([(-8, -11), (6, -13), (16, -8), (17, 8), (6, 13), (-8, 11), (-12, 0)], BONE, 14, 4, smooth=True, puff=0.6)
    p.pit([(-1, -4), (5, -4), (6, 4), (-1, 4)], True)
    for s, l in ((-1, 26), (1, 18)):
        p.tube([(12, s * 8), (24, s * 13), (l + 8, s * 3)], [3.6, 3, 0.9], BONE, 15)
    p.lamp(12, -4, 1.8, TEAL)
    p.move()
    if a.x:
        p.shift()
        for x, y, t in ((-74, 18, -2.0), (28, 15, 0.6)):  # each has grown a head
            p.move(x, y, t)
            p.plate([(-6, -7), (6, -7), (14, -3), (14, 3), (6, 7), (-6, 7)], BONE, 16, 3, smooth=True, puff=0.6)
            for s in (-1, 1):
                p.tube([(8, s * 5), (18, s * 8), (24, s * 2)], [2.4, 2, 0.7], BONE, 16)
            p.lamp(6, -2, 1.5, TEAL)
            p.move()


@boss("marrow/well", "The Lymph Mother", 216, DARK, SUN, plan="Jelly full of ampoules", outline="A sagging clear bag, heavier on one side, with glass shapes drifting inside and a fringe of drips", uneven="All of its weight has run to the right; the left edge is thin as a curtain", stuff="Pale jelly you can see through, small bones, glass, milk",
      who="She fills whatever is empty", shows="What floats inside lines up along the spiral before it leaves her", idle="Something inside turns over", walk="She does not. The room fills", wind="She draws up from the edges", strike="She lets go", hurt="A hole, closing", broken="The bag bursts and she is a floor", death="She drains")
def lymph(p, a):
    gel, deep = Mat("glass", "a8d8c8"), Mat("wax", "e4ecd0")
    b = a.sway(0, 2) + a.w * -4 + a.s * 6 + a.x * 11
    edge = []
    for i in range(26):
        t = i * T / 26
        r = 30 + 34 * max(0, math.cos(t - 0.9)) ** 2 + 26 * max(0, math.cos(t + 2.7)) ** 5 + 16 * max(0, math.cos(t - 2.6)) ** 6 + (5 if i % 2 else 0) + b
        edge.append((math.cos(t) * r - 8, math.sin(t) * r - 6))
    p.plate(edge, gel, 1, smooth=True, puff=0.35)
    for i in (1, 3, 5, 6, 15):
        x, y = edge[i]
        p.oval(*on(i * T / 26, 7 + (i * 5 % 7), x, y), 4.4, 3, gel, 1, a=i * T / 26)
    if a.x:  # the bag is open and lies in it in rags
        p.crack([(-40, -30), (-20, -16), (-6, -20), (16, -30)], -0.5, 4)
        for i in range(6):
            q = on(i * 1.05 + 0.3, 26 + i % 2 * 12, -4, -4)
            p.plate([on(k * T / 5 + i, 13 - (i + k) % 3 * 4, *q) for k in range(5)], deep, 3, smooth=True, puff=0.25)
    else:
        p.plate([(x * 0.76 + 2, y * 0.76 + 2) for x, y in edge], deep, 6, smooth=True, puff=0.85)
    for i, (x, y, t) in enumerate(((14, 18, 0.3), (-6, 26, 1.4), (4, -8, 2.2), (-20, 4, 0.8), (22, -4, 1.1), (-12, -18, 2.8))):
        x, y = x + a.sway(i * 0.17, 3), y + a.sway(i * 0.17 + 0.25, 3)
        if a.w:
            k = i * 0.9
            x, y = math.cos(k) * (8 + i * 5), math.sin(k) * (8 + i * 5) + 4
        p.move(x, y, t)
        p.plate([(-9, -4), (5, -4), (10, -1.4), (14, -1.4), (14, 1.4), (10, 1.4), (5, 4), (-9, 4)], Mat("glass", "f0fcf4"), 22, 1.6)
        p.line([(-6, 0), (3, 0)], TEAL if i % 3 == 0 else "c4606c", 3)
        p.move()
    for i, (x, y) in enumerate(((-28, 22), (28, 24), (-4, 6))):
        p.tube([(x, y), (x + 9, y - 4)], [2.4, 2], BONE, 20, smooth=False)
        p.oval(x, y, 3, 3.4, BONE, 21)
        p.oval(x + 9, y - 4, 2.8, 3.2, BONE, 21)
    p.oval(16, 6, 11, 9, deep, 18, high=0.9)
    p.line([(20, 0), (24, 3)], -0.8, 2)
    p.line([(20, 12), (24, 9)], -0.8, 2)
    p.line([(26, 4), (26, 8)], -0.5)


@boss("marrow/jaw", "Gnathos", 184, DARK, SUN, plan="A jaw with legs", outline="An enormous horseshoe of teeth walking about on something much too small for it", uneven="Three teeth gone on the right, one gold one put in on the left; it chews on the good side", stuff="Yellowed enamel, bare hinge, gum, a gold crown", who="A mouth, and what carries it about", shows="The jaw opens as wide as the bite it is about to take from the floor",
      idle="It grinds", walk="Short steps, long lunge", wind="It unhinges", strike="Snap", hurt="It spits a tooth at you", broken="It loses its lower half and goes on with the upper", death="It yawns")
def gnathos(p, a):
    gum, gold = Mat("flesh", "b8545c"), Mat("iron", "ecb84c")
    p.shift(24)  # the body, not the mouth, is what can be hit
    g = a.w * 9 - a.s * 7 + a.sway(0, 1)
    for i, (x, s) in enumerate(((-18, -1), (-18, 1), (-36, -1), (-36, 1))):
        e = leg(p, (x, s * 14), s * (1.4 if x > -30 else 2.1) + a.sway(i * 0.5 % 1, 0.2), 14, 13, -s * 0.8, 4, SINEW, taper=0.5)
        p.oval(e[0], e[1], 5, 4, OLD, 1)
    p.tube([(-54, 2), (-34, 0), (-16, 0)], [3, 13, 16], SINEW, 3)
    for i in range(4):
        p.oval(-46 + i * 9, 1, 4, 5, OLD, None, high=0.7)
    for s in (-1,) if a.x else (-1, 1):
        o = s * g
        arc = [(-18, s * 24 + o), (4, s * 36 + o), (30, s * 36 + o * 0.9), (52, s * 25 + o * 0.7), (64, s * 4 + o * 0.35)]
        p.tube([(-26, s * 20 + o), (-34, s * 32 + o), (-24, s * 42 + o)], [8, 7, 3], BONE, 7)
        p.tube([(-20, s * 14), (-6, s * 26 + o)], [6, 5], SINEW, 6)
        p.tube(arc, [10, 11, 11, 10, 8], BONE, 6)
        p.tube([(x - 1, y - s * 5) for x, y in arc], [6, 7, 7, 6, 5], gum, 11)
        line = curve(arc, step=2)
        for i, (x, y) in enumerate(line[1:]):
            if s > 0 and i in (3, 4, 7):
                continue
            t = math.atan2(y * -0.9, 14 - x) if i < 5 else math.atan2(-y * 0.7, 8 - x)
            l = 15 if i < 5 else 12
            m = gold if s < 0 and i == 4 else Mat("bone", "f4ecd4", "c4a868", 0.24, 4)
            q = on(t, 3, x, y)
            w = 5 if i < 5 else 3.6
            p.plate([on(t + 1.57, w, *q), on(t + 1.57, w * 0.7, *on(t, l, *q)), on(t - 1.57, w * 0.7, *on(t, l, *q)), on(t - 1.57, w, *q)], m, 16, 2.4, smooth=True, puff=0.5)
    for s in (-1, 1):
        p.lamp(-14, s * 7, 2, TEAL)
    if a.x:
        p.oval(-22, 22, 9, 8, Mat("flesh", "a83c44"), 14, high=0.4)
        p.oval(-20, 24, 4, 4, BONE, 20, high=0.8)
        for i, (x, y) in enumerate(((2, 30), (20, 40), (36, 28), (-6, 48), (46, 44))):
            p.move(x, y, i * 1.4)
            p.plate([(-7, -4), (5, -3), (7, 0), (5, 3), (-7, 4)], Mat("bone", "f4ecd4", "c4a868", 0.24, 4), 1, 2.4, smooth=True, puff=0.5)
            p.move()


@boss("marrow/heart", "The Physician", 192, DARK, SUN, plan="Doctor with a case of needles", outline="A tall coat with a long pale beak, and four syringes fanned from one shoulder like a wing", uneven="Needles on the right shoulder; the left arm carries a bag that is dripping", stuff="Waxed black linen, ivory beak, glass and brass",
      who="It has come about the heart. It is sorry to be so late", shows="Each needle that fills is one arm of the turning cross", idle="It takes its own pulse", walk="It keeps the width of a bed between you", wind="The plungers draw back", strike="The needles turn, one after another", hurt="It nods, as if that confirmed something",
      broken="It opens the bag", death="It writes down the time")
def physician(p, a):
    coat, ivory, glass = Mat("cloth", "5c4c64"), Mat("bone", "f4ead0"), Mat("glass", "bce4dc")
    w = a.sway(0, 2)
    p.plate([(18, -10), (4, -18), (-20, -20), (-48, -16 + w), (-60, -4), (-50, 4), (-58, 16 + w), (-24, 20), (4, 19), (18, 10)], coat, 3, smooth=True, puff=0.65)
    p.plate([(14, -14), (0, -21), (-18, -14), (-22, 2), (-16, 16), (0, 21), (14, 14)], coat, 9, smooth=True, puff=0.6)
    for i in range(4):  # the case, open on the shoulder
        t = 0.75 + i * (0.38 + a.w * 0.08) + a.sway(0, 0.03) - a.s * 0.4 + a.w * 0.22
        q = (-4, 18)
        d = a.w * 13
        p.move(q[0], q[1], t)
        p.tube([(-2, 0), (10, 0)], 2, Mat("iron", "d8a850"), 14, smooth=False)
        p.plate([(10, -5), (34, -5), (36, -2), (36, 2), (34, 5), (10, 5)], glass, 15 + i, 2)
        p.plate([(14 + d * 0.5, -3), (32, -3), (32, 3), (14 + d * 0.5, 3)], Mat("wax", ("c44c54", "ecc858", "5cc0a4", "c44c54")[i]), None, 1)
        p.tube([(6 - d, -5), (6 - d, 5)], 1.6, Mat("iron", "d8a850"), 16, smooth=False)
        p.tube([(36, 0), (58, 0)], [1.3, 0.6], STEEL, 15, smooth=False)
        p.move()
    p.tube([(4, -18), (20, -28), (28, -22)], [7, 6, 4], coat, 12)
    if a.x:  # the bag, open, and what was in it
        for i in range(9):
            t = -2.5 + i * 0.34
            e = on(t, 34 + i * 7 % 4 * 5, 32, -26)
            p.tube([on(t, 8, 32, -26), e], [1.6, 1.2], STEEL, 13, smooth=False)
            if i % 3 == 0:
                p.tube([on(t + 1.57, 5, *e), e, on(t + 0.6, 9, *e)], [1.4, 1.6, 0.7], STEEL, 13)
            elif i % 3 == 1:
                p.plate([on(t + 1.57, 3, *e), on(t, 11, *e), on(t - 1.57, 3, *e)], STEEL, 13, 1)
            else:
                p.oval(e[0], e[1], 4, 4, STEEL, 13, high=0.3)
    p.plate([(22, -36), (42, -36), (46, -24), (42, -12), (22, -12), (18, -24)], Mat("hide", "8c5444"), 14, 4, smooth=True, puff=0.5)
    p.tube([(20, -30), (14, -24), (20, -18)], 1.8, Mat("iron", "d8a850"), 20)
    p.line([(32, -34), (32, -14)], -0.6)
    p.lamp(45, -20, 1.8, TEAL)
    p.oval(12, 0, 14, 14, coat, 22, high=0.3)
    p.oval(12, 0, 9, 9, coat, 27, high=0.8)
    n = a.s * 6
    p.plate([(18, -6), (30 + n, -4), (52 + n, 3), (54 + n, 6), (34 + n, 7), (18, 6)], ivory, 32, smooth=True, puff=0.8)
    p.seam([(24, 1), (50 + n, 5)])
    for y in (-5, 5):
        p.oval(20, y, 3.6, 3.6, Mat("iron", "d8a850"), 38, high=0.4)
        p.lamp(20.5, y, 1.6, TEAL)
    if a.x:
        p.plate([(16, -42), (48, -42), (52, -24), (46, -8), (18, -8), (12, -24)], Mat("hide", "8c5444"), None, 3, smooth=True)
        p.pit([(20, -37), (44, -37), (47, -24), (42, -13), (22, -13), (17, -24)], True)
        for x, y in ((26, -30), (38, -28), (32, -18)):
            p.lamp(x, y, 1.6, TEAL)


@boss("king", "The Marrow King", 296, DARK, SUN, plan="Skeletal giant", outline="A king's ribcage leaning on one fist, the other arm replaced by a sheaf of spears, a spine for a train", uneven="Right arm: nine long bones bound into a lance. Left arm: whole, with a hand like a gate. The crown sits crooked", stuff="Polished bone, dark sinew, marrow like garnet, the heart in its cage the only thing that shines",
      who="They were buried in it so that it would not be lonely", shows="The heart beats once in its cage for each spear that will come up", idle="It counts its fingers. They are not all its own", walk="The fist goes ahead, the train rattles after", wind="The ribs open", strike="The sheaf comes down and the floor grows bones", hurt="Bones fall, and the train hands up new ones",
      broken="Phase two: the ribs open for good and the heart beats in the open. Phase three: the king comes apart and every bone of it fights", death="The heart stops first. The rest holds its pose, then remembers")
def king(p, a):
    iron = Mat("iron", "8c7c74", "8c4c3c", 0.3)
    # the train: a spine
    way = [(-24, 0), (-48, 8), (-70, 26 + a.sway(0, 3)), (-96, 30 + a.sway(0.2, 5)), (-114, 12 + a.sway(0.4, 6))]
    line = curve([q + (r,) for q, r in zip(way, (13, 11, 9, 6, 3))], step=2)
    for i, (x, y, r) in list(enumerate(line))[::-1]:
        x2, y2 = line[max(0, i - 1)][:2]
        t = math.atan2(y2 - y, x2 - x)
        for s in (-1, 1):
            p.tube([(x, y), on(t + s * 1.9, r * 2, x, y)], [r * 0.34, 1], BONE, 3, smooth=False)
        p.oval(x, y, 5, r, BONE, 4, a=t, high=0.7)
    # pelvis under the cage
    o = a.w * 0.1 + a.x * 0.28
    p.oval(-20, 0, 17, 21, OLD, 5, high=0.6)
    p.tube([(-26, 0), (30, 0)], [9, 8], SINEW, 6)
    # heart
    p.plate([(16, -9), (4, -15), (-8, -9), (-10, 3), (0, 14), (16, 11), (22, 2)], Mat("flesh", "2c9c8c"), 9, smooth=True, puff=0.95)
    b = 1 + a.sway(0, 0.12) + a.w * 0.3
    p.lamp(6, 0, 6.5 * b, TEAL)
    for i in range(6):  # ribs, opening
        x = -18 + i * 9
        l = 34 - abs(i - 3) * 2.6
        for s in (-1, 1):
            t = s * (1.45 + o)
            k = on(t, l, x, 0)
            e = (x + 11 - a.x * 6, s * (9 + a.x * 26 + a.w * 6))
            p.tube([(x - 5, s * (3 + a.x * 15)), (x - 7, k[1] * 0.7), (x + 1, k[1] * 0.97), e], [4, 4.2, 3.6, 1.8], BONE if (i + (s > 0)) % 4 else OLD, 14 + i * 0.3)
    p.tube([(-24, 0), (30, 0)], 4.4, BONE, 20, smooth=False) if not a.x else None
    for i in range(6 if not a.x else 0):
        p.oval(-21 + i * 9, 0, 4.4, 7, BONE, 24, high=0.8)
    # shoulders
    for s, r in ((-1, 15), (1, 18)):
        p.oval(28, s * 38, r, r - 2, OLD, 20, high=0.7)
        for i in range(3):
            p.tube([on(s * 1.4 - 0.7 + i * 0.6, r - 4, 28, s * 38), on(s * 1.4 - 0.7 + i * 0.6, r + 9, 28, s * 38)], [3.4, 0.8], BONE, 19)
    # left arm: the fist
    k, h = (34 + a.s * 4, -72), (72 + a.s * 8, -60)
    p.tube([(28, -44), k], [8, 5], BONE, 18, smooth=False)
    for d in (-4, 4):
        p.tube([(k[0], k[1] + d * 0.4), (h[0] - 4, h[1] + d)], [4, 3.6], BONE, 19, smooth=False)
    p.oval(k[0], k[1], 8, 8, OLD, 23, high=0.7)
    hand(p, h, 0.15, 24, BONE, 4, 0.3, 4)
    # right arm: the sheaf
    t = 0.42 - a.w * 0.9 + a.s * 0.35
    p.move(34, 48, t)
    p.tube([(-10, 0), (12, 0)], [11, 11], SINEW, 20, smooth=False)
    for i in range(9):
        y = -9 + (i * 5 % 9) * 2.3
        l = 74 + (i * 7 % 5) * 5
        p.tube([(-16 - i % 3 * 4, y), (l - 18, y * 0.72)], [3.4, 2.6], BONE if i % 3 else OLD, 24 + i % 4, smooth=False)
        p.tube([(l - 18, y * 0.72), (l + 4, y * 0.6)], [2.8, 0.5], BONE, 24 + i % 4, smooth=False)
        p.oval(-17 - i % 3 * 4, y, 3.6, 4.4, BONE, 25 + i % 4)
    for x in (4, 30):
        p.tube([(x, -13), (x + 1, 13)], 3, iron, 32, smooth=False)
        p.rivets([(x, -7), (x, 0), (x, 7)])
    p.move()
    # head and crown
    p.tube([(28, 0), (42, 2)], [6, 6], BONE, 22)
    p.plate([(38, -11), (54, -11), (62, -4), (64, 6), (56, 13), (40, 14), (33, 2)], BONE, 30, smooth=True, puff=0.85)
    p.plate([(56, -6), (74, -2), (76, 5), (58, 10)], BONE, 28, 2, smooth=True, puff=0.5)
    p.pit([(55, -7), (62, -5), (61, 0), (55, -1)])
    p.pit([(55, 5), (61, 4), (61, 9), (55, 10)])
    p.lamp(58, -3.4, 1.4, TEAL)
    p.lamp(58, 7, 1.4, TEAL)
    for i in range(5):
        p.line([(66 + i * 2, -3 + i * 0.3), (66 + i * 2, 1)], -0.5)
    for i in range(8):  # crown of finger bones, slipped to one side
        v = 1.3 + i * 0.52
        q = on(v, 11, 45, -1)
        l = 9 + (i * 5 % 3) * 5
        e = on(v - 0.1, l, *q)
        p.tube([q, e], [3, 2.4], OLD, 38, smooth=False)
        p.tube([e, on(v, 9, *e)], [2.8, 1], OLD, 40, smooth=False)
    p.tube([on(k2 * T / 14, 11.5, 45, -1) for k2 in range(15)], 2, Mat("iron", "d8a040"), 42)
