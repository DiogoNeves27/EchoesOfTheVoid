from ink import *
from roster import boss

DARK, SUN = "0c0c20", "fff8e8"
BLACK = Mat("cloth", "3c3c5c", "2c2c48", 0.3, 8)
COAT = Mat("cloth", "545478")
BASALT = Mat("stone", "64647c", "3c3c58", 0.3, 8)
ASH = Mat("plain", "c8c0c8")
GOLD = Mat("iron", "e8b850", "8c6440", 0.2, 5)
SUNLIT = Lit("ffd070")


@boss("nadir/crossing", "The Lamplighter", 204, DARK, SUN, plan="Tall man with a snuffer", outline="A very tall coat, a long snuffer pole in one hand and a ladder over the other shoulder", uneven="Ladder on the left, pole on the right, and the body leans under the ladder", stuff="Charcoal wool, iron, soot, wax drips", who="It was told to keep them lit. It misheard", shows="The cone of the snuffer comes down where the dark will", idle="It counts lamps. There are fewer", walk="Lamp to lamp, though there are none", wind="The pole lifts", strike="A circle of dark drops", hurt="It cups its hand round nothing",
      broken="It snuffs its own eyes", death="Somewhere a lamp comes on")
def lamp_(p, a):
    iron, wood = Mat("iron", "8c8ca4", "6c5454", 0.2), Mat("wood", "7c6454")
    for i, s in ((0, -1), (0.5, 1)):
        p.oval(6 + a.sway(i, 9), s * 6, 10, 4.4, BASALT, 1)
    p.plate([(16, -9), (4, -15), (-22, -15), (-54, -20), (-48, -8), (-60, 0 + a.sway(0, 3)), (-48, 8), (-52, 18), (-20, 15), (4, 15), (16, 9)], COAT, 3, smooth=True, puff=0.65)
    p.move(-6 - a.x * 6, -20 - a.x * 28, 0.12 + a.x * 0.5)
    for y in (-6, 6):
        p.tube([(-62, y), (52, y)], 1.8, wood, 20, smooth=False)
    for i in range(8):
        p.tube([(-54 + i * 14, -6), (-54 + i * 14, 6)], 1.4, wood, 19, smooth=False)
    p.move()
    p.tube([(4, -13), (16, -24), (26, -22)], [6, 5, 3.4], COAT, 24)
    b = 0.1 - a.w * 0.7 + a.s * 0.3
    p.tube([(4, 13), (20, 22), (28, 16)], [6, 5, 3.4], COAT, 12)
    p.move(28 - a.x * 62, 16 + a.x * 4, b - a.x * 0.6)
    p.tube([(-34, 0), (44, 0)], 1.5, wood, 18, smooth=False)
    p.tube([(44, 0), (52, 3), (54, 10)], 1.4, iron, 18)
    p.plate([(50, 8), (59, 8), (66, 24), (44, 24)], iron, 20, 3, puff=0.4)
    p.pit([(46, 22), (64, 22), (62, 26), (48, 26)])
    p.move()
    p.oval(12, 0, 8, 7.5, ASH, 26, high=0.8)
    p.plate([on(k * T / 12, 13, 8, 0) for k in range(12)], BLACK, 30, 2, smooth=True)
    p.oval(6, 0, 8, 8, BLACK, 34, high=1)
    p.tube([on(k * T / 12, 8.4, 6, 0) for k in range(13)], 1.2, GOLD, 34)
    if a.x:
        p.move(-34, 20, b - 0.6)
        p.plate([(50, 6), (59, 6), (68, 26), (42, 26)], iron, 46, 3, puff=0.4)  # over its own head
        p.move()
        for i, (x, y) in enumerate(((30, -6), (38, -12), (44, -8), (52, -16), (58, -11))):
            p.oval(x, y, 5 - i * 0.7, 4 - i * 0.6, Mat("cloth", "848498"), 40, high=0.5)


@boss("nadir/steles", "Namecarver", 208, DARK, SUN, plan="Walking gravestone", outline="A standing stone with arms, a chisel longer than a man in one hand and its own fist for a mallet", uneven="The right side is dressed and covered in lines of names; the left is rough and has none", stuff="Basalt with polished faces, gold leaf in the lettering", who="There is a blank one. It has been saving it", shows="Letters fill with light in the rows the grid will follow", idle="It blows dust from a line",
      walk="The ground complains", wind="Chisel set", strike="One blow, and the name goes all the way across", hurt="A chip flies. It reads what was there", broken="It splits along the names", death="It lies flat, face up")
def carver(p, a):
    face = Mat("stone", "8c8ca8", "5c5c78", 0.2, 9)
    for i, s in ((0, -1), (0.5, 1)):
        p.plate([(-20 + a.sway(i, 5), s * 8), (6 + a.sway(i, 5), s * 8), (6 + a.sway(i, 5), s * 24), (-20 + a.sway(i, 5), s * 26)], BASALT, 1, 4)
    p.plate([(-40, -20), (-24, -34), (4, -32), (20, -18), (20, 0), (-42, 0)], BASALT, 4, 9)
    p.plate([(-42, 0), (20, 0), (20, 20), (12, 32), (-34, 32), (-42, 24)], face, 5, 4)
    for i in range(6):
        x = -34 + i * 9
        for k in range(4):
            if (i * 3 + k) % 5:
                p.line([(x, 5 + k * 6), (x, 8 + k * 6 + (i + k) % 2)], SUNLIT if a.w or a.s else "e0b050")
    if a.x:
        p.tear([(-54, 7), (-30, 3), (-6, 9), (30, 4), (30, 44), (-54, 44)], -5, 13, 0.14, BLACK)
        p.tear([(-54, -40), (-18, -40), (-24, -20), (-16, 3), (-54, 6)], -14, -8, -0.2, BLACK)
        p.crack([(-44, 2), (-20, 6), (4, 2), (18, 5)], SUNLIT, 5)
    p.tube([(4, 28), (24, 38), (40, 28)], [10, 8, 7], face, 8, smooth=False)
    x = a.s * 14
    p.tube([(34 + x, 22), (74 + x, 10)], [4, 3], Mat("iron", "9ca0b8"), 14, smooth=False)
    p.plate([(70 + x, 5), (86 + x, 2), (88 + x, 10), (73 + x, 16)], Mat("iron", "dce0ec"), 15, 1.6)
    p.oval(40, 28, 9, 8, face, 18, high=0.6)
    d = a.w * -18 + a.s * 6
    p.tube([(4, -28), (20 + d * 0.4, -44), (36 + d, -28)], [11, 10, 9], BASALT, 10, smooth=False)
    p.plate([(28 + d, -40), (50 + d, -40), (56 + d, -30), (52 + d, -16), (32 + d, -14), (24 + d, -26)], BASALT, 16, 5)
    p.plate([(12, -11), (30, -12), (36, 0), (30, 12), (12, 12), (8, 0)], BASALT, 20, 5)
    p.line([(33, -5), (34, -1)], "e0b050", 2)
    p.line([(34, 3), (33, 7)], "e0b050", 2)


@boss("nadir/dawn", "Keeper of the Last Morning", 200, DARK, SUN, plan="Winged keeper", outline="A kneeling figure with one great wing folded over something that glows, the other wing a stump", uneven="One wing, left, curved round to the front; everything it does is to hide what is under it", stuff="Soot-dark feathers with gilt edges, a slice of sun like the rind of a fruit", who="It will not let you see how little is left", shows="The wing lifts by a finger's width on the side the light will come from",
      idle="It looks, and covers it again", walk="It circles with its back to you", wind="The wing lifts", strike="Morning, all at once", hurt="It holds tighter", broken="The wing is burned through and it uses the light openly", death="It gives it to you. It is warm for a second")
def keeper(p, a):
    fe, gilt = Mat("feather", "64607c", "44405c", 0.3, 6), Mat("feather", "e0b468")
    o = a.w * 0.3 + a.s * 0.9 + a.sway(0, 0.04)
    p.plate([(10, -10), (-8, -17), (-32, -15), (-50, -6), (-50, 8), (-32, 16), (-8, 17), (10, 10)], COAT, 3, smooth=True, puff=0.7)
    p.tube([(-2, 14), (-14, 28), (-24, 26)], [6, 5, 3], fe, 5)
    for i in range(3):
        p.tube([(-14, 27), (-24 - i * 4, 34 - i * 5)], [3, 1], fe, 6)
    p.plate([on(-1.0, 22, 26, 0), on(-0.5, 25, 26, 0), on(0, 26, 26, 0), on(0.5, 25, 26, 0), on(1.0, 22, 26, 0), on(0.5, 15, 26, 0), on(0, 13, 26, 0), on(-0.5, 15, 26, 0)], SUNLIT, 7, smooth=True, puff=0.3)
    if a.x:
        for i in range(9):
            t = -1.5 + i * 0.38
            p.plate([on(t - 0.12, 20, 26, 0), on(t, 38 + i % 2 * 12, 26, 0), on(t + 0.12, 20, 26, 0)], SUNLIT, 7, 1)
        p.oval(28, 0, 21, 21, SUNLIT, 7, high=0.5)
    p.tube([(4, 12), (22, 24), (38, 18)], [5, 4, 3], ASH, 10)
    hand(p, (38, 18), -0.7, 9, ASH, 4, 0.22, 1.3)
    p.move(-2, -12, -o)
    p.tube([(0, 0), (6, -26), (34, -36), (58, -22)], [9, 8, 6, 3.4], fe, 24)
    for i in range(10):
        if a.x and i % 4 != 1:  # burned off
            continue
        k = i / 9
        x, y = 4 + k * 54, -20 - math.sin(k * 2.6) * 16
        t = 1.75 - k * 0.75
        l = 34 - abs(k - 0.4) * 14
        p.plate([on(t + 1.57, 5, x, y), on(t + 0.12, l * 0.8, x, y), on(t, l, x, y), on(t - 0.12, l * 0.8, x, y), on(t - 1.57, 5, x, y)], fe if i % 3 else gilt, 14 + i, 1.3, smooth=True, puff=0.2, grain=t)
    p.move()
    p.oval(6, 0, 10, 9.5, ASH, 28, high=0.8)
    p.plate([(10, -10), (-2, -11), (-14, 0), (-2, 11), (10, 10), (4, 0)], Mat("cloth", "a88454"), 34, 2, smooth=True, puff=0.6)
    p.line([(13, -4), (14, -1)], -0.8)
    p.line([(14, 3), (13, 6)], -0.8)


@boss("nadir/horns", "The Waning", 192, DARK, SUN, plan="Crescent cat", outline="A gaunt cat bent into a crescent, thickest in the middle and thinning to a point at nose and tail", uneven="It is lit along the outer curve only; the inner side is missing, not dark", stuff="Moon-pale hide with a hard edge, long shadow, two horns that are the tips of the crescent", who="Less of it each time you look", shows="The crescent it throws is the shape it has just stopped being", idle="It gets thinner", walk="It is nearer, and thinner",
      wind="It curls until nose and tail nearly touch", strike="It straightens like a thrown knife", hurt="A slice goes", broken="Only the edge is left, and the edge is the sharp part", death="New moon")
def waning(p, a):
    pale, edge = Mat("hide", "a8a4bc", "7c7898", 0.24), Mat("bone", "fff4dc")
    c = 0.95 + a.w * 0.35 - a.s * 0.5
    n = 9
    way, wide = [], []
    for i in range(n):
        t = (i / (n - 1) - 0.5) * 2
        r = 52 / max(0.3, c) * 0.9
        way.append((math.sin(t * c * 1.35) * r, r - math.cos(t * c * 1.35) * r - 14))
        wide.append((1 + 17 * (1 - abs(t) ** 1.7)) * (0.55 if a.x else 1))
    for i, s, l in ((2, -1, 26), (3, 1, 30), (5, -1, 28), (6, 1, 30)):
        x, y = way[i]
        t = (-1.57 if s < 0 else 1.2) + (i - 4) * 0.12 + a.sway(i * 0.25, 0.2)
        e = leg(p, (x, y), t, l * 0.62, l * 0.6, 0.6 if i > 4 else -0.6, 4, pale, taper=0.35)
        claws(p, e, t, 3, 9, 1.4, edge, 0.4)
    p.tube(way, wide, pale, 5)
    out = []
    for i in range(n):
        x, y = way[i]
        t = (i / (n - 1) - 0.5) * 2 * c * 1.35
        out.append((x + math.sin(t) * wide[i] * 0.72, y - math.cos(t) * wide[i] * 0.72))
    p.tube(out, [max(0.8, w * 0.22) for w in wide], edge, 22)
    for i in range(2, 7):
        x, y = way[i]
        t = (i / (n - 1) - 0.5) * 2 * c * 1.35
        p.line([(x + math.sin(t) * wide[i] * 0.4, y - math.cos(t) * wide[i] * 0.4), (x - math.sin(t) * wide[i] * 0.8, y + math.cos(t) * wide[i] * 0.8)], -0.35)
    x, y = way[-1]
    t = c * 1.35
    p.move(x, y, t)
    p.plate([(-12, -9), (4, -8), (18, -1), (18, 4), (4, 8), (-12, 8)], pale, 18, smooth=True, puff=0.7)
    p.tube([(-6, -7), (-10, -20), (4, -32), (18, -34)], [3.6, 3.2, 2.4, 0.8], edge, 24)
    p.tube([(-6, 7), (-8, 14), (0, 19)], [3, 2.4, 0.8], edge, 24)
    for s in (-3, 4):
        p.lamp(8, s, 1.5, SUNLIT)
    p.move()


@boss("nadir/procession", "The Coffin Four", 232, DARK, SUN, plan="Four bearers, one bier", outline="Four hooded bearers under a long bier, all out of step", uneven="One bearer has stumbled and the bier tips to that corner; the lid has slid", stuff="Black pall, gold fringe, plain boards, four different pairs of shoes", who="They carry it. They will not say who", shows="The pall lifts at the corner the dead will come out of", idle="They shift the weight", walk="They cross once and come back from the other side, still in step with nobody", wind="All four turn their heads",
      strike="They run", hurt="One falls and is replaced from inside the coffin", broken="They put it down and open it", death="Three carry the fourth")
def four(p, a):
    pall, box = Mat("cloth", "6c3c4c", "4c2c3c", 0.24), Mat("wood", "94745c")
    spots = ((52, -25, 0), (18, 33, 0.4), (-30, -31, 0.6), (-62, 37, 0.2))
    for i, (x, y, f) in enumerate(spots):
        s = -1 if y < 0 else 1
        x += a.sway(f, 3)
        y += a.x * (16 if y < 0 else 0) * -1
        for k in (0, 0.5):
            p.oval(x + a.sway(f + k, 8), y + (3 if k else -3), 7, 3.4, BASALT, 1)
        p.plate([(x + 10, y - 7), (x - 4, y - 10), (x - 20 - i * 2, y - 8), (x - 24, y + 2), (x - 18, y + 9), (x - 4, y + 10), (x + 10, y + 7)], (COAT, BLACK)[i % 2], 3, smooth=True, puff=0.8)
    p.tube([(56, -34), (70, -46), (84, -42)], [3.4, 2.6, 2], COAT, 5)
    p.oval(86, -41, 6, 6, GOLD, 8, high=0.5)
    p.lamp(86, -41, 3, SUNLIT)
    p.move(0, 0, 0.16)
    for y in (-20, 21):
        p.tube([(-62, y), (62, y)], 2.4, Mat("wood", "7c5c4c"), 16, smooth=False)
    p.plate([(-52, -13), (-44, -17), (30, -19), (54, -11), (54, 12), (30, 20), (-44, 18), (-52, 14)], box, 17, 3)
    p.pit([(-46, -10), (28, -14), (50, -8), (50, 9), (28, 15), (-46, 11)])
    p.oval(36, 1, 8, 7, ASH, 19, high=0.6)
    p.line([(40, -3), (42, -2)], -0.8)
    p.line([(42, 4), (40, 5)], -0.8)
    if a.x:  # down, open, and lit from inside
        p.plate([(-42, -7), (18, -9), (24, 0), (18, 10), (-42, 8)], SUNLIT, 20, 2, smooth=True)
    p.move(-6 - a.w * 6 - a.x * 8, 5 + a.x * 54, 0.12 + a.x * 0.35)
    p.plate([(-52, -13), (-44, -17), (24, -19), (44, -11), (44, 12), (24, 20), (-44, 18), (-52, 14)], box, 26, 4)
    p.plate([(-40, -21), (4, -22), (6, 23), (-42, 22), (-38, 0)], pall, 30, 1.6, puff=0.3)
    for i in range(9):
        p.line([(-40 + i * 5.4, 19), (-40 + i * 5.4, 23)], "e0b050")
        p.line([(-38 + i * 5.2, -22), (-38 + i * 5.2, -18)], "e0b050")
    p.oval(-14, 1, 11, 11, GOLD, None, high=0.2)
    p.oval(-11, -1, 9.5, 9.5, Mat("plain", "241c30"), None, high=0.1)
    p.move()
    for i, (x, y, f) in enumerate(spots):
        s = -1 if y < 0 else 1
        x += a.sway(f, 3)
        y += a.x * (16 if y < 0 else 0) * -1
        p.tube([(x, y), (x + 8, s * 21)], [4, 3], (COAT, BLACK)[i % 2], 22, smooth=False)
        p.oval(x + 4, y + s * 2, 8, 7.5, (COAT, BLACK)[i % 2], 24, high=0.9)
        p.pit([(x + 7, y + s * 2 - 3), (x + 12, y + s * 2 - 2), (x + 12, y + s * 2 + 2), (x + 7, y + s * 2 + 3)], True)


@boss("nadir/vigil", "Sister Umbrel", 184, DARK, SUN, plan="Mourner under an umbrella", outline="A tilted half-open umbrella with two broken ribs, and just the hem of a veil below it", uneven="The umbrella leans hard to the left, two ribs hang loose, and the only hand shows on the right", stuff="Waxed black silk with a dull shine, steel ribs, a veil with gold dust in it", who="She has stood here since before there was dark. She brought the umbrella for the light", shows="Its shadow grows on the floor before the dark closes", idle="She turns the handle; the ribs tick",
      walk="She has never moved", wind="The umbrella shuts", strike="It opens, and there is only its inside", hurt="A tear lets in one ray, and she steps out of it", broken="She closes it and looks at you", death="She holds it over you")
def umbrel(p, a):
    silk, rib, veil = Mat("cloth", "4c4870", "34304c", 0.2, 9), Mat("iron", "a8a8bc"), Mat("cloth", "8c84a0")
    p.plate([(26, 14), (14, -2), (-8, -4), (-34, 6), (-50, 20 + a.sway(0, 3)), (-36, 24), (-44, 40 + a.sway(0.3, 3)), (-18, 36), (4, 40), (22, 30)], veil, 1, smooth=True, puff=0.6)
    for i, (x, y) in enumerate(((-30, 20), (-22, 32), (-8, 34), (8, 32), (-34, 12))):
        p.rivets([(x, y)], 0.7)
    p.tube([(16, 20), (32, 28), (40, 14)], [4, 3, 2.4], ASH, 6)
    hand(p, (40, 14), -1.2, 8, ASH, 4, 0.2, 1.1)
    c = (-2 - a.x * 22, -8 - a.x * 26)
    if a.x:  # the only time anyone sees her face
        p.plate([(14, -14), (-2, -18), (-16, -8), (-18, 8), (-4, 18), (14, 12)], veil, 10, smooth=True, puff=0.7)
        p.oval(10, -1, 13, 12, ASH, 20, high=0.8)
        p.plate([(8, -14), (-6, -13), (-14, 0), (-6, 12), (8, 12), (0, 0)], Mat("fur", "34304c"), 32, 2, smooth=True, puff=0.6)
        for y in (-6, 5):
            p.oval(17, y, 3.4, 3.6, BLACK, 34, high=0.3)
            p.lamp(18, y, 2, SUNLIT)
    o = 1 - a.w * 0.55 + a.s * 0.15 - a.x * 0.62
    tips = []
    for i in range(9):
        t = i * T / 9 + 0.2 + a.t * 0.35
        r = 46 * o * (1 + 0.16 * math.cos(t + 2.2)) * (0.62 if i in (1, 2) else 1)
        tips.append(on(t, r, *c))
    pts = []
    for i, q in enumerate(tips):
        n = tips[(i + 1) % 9]
        m = ((q[0] + n[0]) / 2, (q[1] + n[1]) / 2)
        pts += [q, (m[0] + (c[0] - m[0]) * 0.2, m[1] + (c[1] - m[1]) * 0.2)]
    p.plate(pts, silk, 12, puff=0.7, bevel=2)
    for i, q in enumerate(tips):
        p.tube([c, ((q[0] + c[0]) / 2, (q[1] + c[1]) / 2), q], [1.4, 1.2, 0.9], silk, None)
        p.line([((q[0] + c[0]) / 2, (q[1] + c[1]) / 2), q], 0.3)
        p.oval(q[0], q[1], 2, 2, rib, 16)
    for i in (1, 2):
        q = tips[i]
        p.tube([q, on(i * T / 9 + 1.1, 16, *q)], 1.1, rib, 14, smooth=False)
    p.tube([c, (c[0] + 9, c[1] - 13)], [2.6, 1.2], rib, 40, smooth=False)


@boss("nadir/disc", "The First Witness", 192, DARK, SUN, plan="Seated watcher", outline="A seated figure wrapped in one long cloth that trails far behind, painted with eyes", uneven="The cloth runs off to the left; the face is bound and the right hand points", stuff="Bandage white gone grey, painted gold irises, bare feet", who="It saw the light go. It did not look away", shows="Eyes on the cloth open one after another toward the line of the beam", idle="Some of the eyes sleep", walk="It is carried by the cloth, like something in a river", wind="All the eyes open", strike="It looks at you",
      hurt="An eye closes and will not open", broken="It takes off the blindfold, and there is the last of the sun", death="All the eyes close")
def witness(p, a):
    band = Mat("cloth", "b8b0bc", "847c94", 0.2)
    w = lambda i: a.sway(i, 4)
    way = [(4, -8), (-20, -22), (-44, -18 + w(0.1)), (-58, -36 + w(0.2)), (-46, -56 + w(0.3)), (-20, -58 + w(0.4)), (0, -72 + w(0.5))]
    if a.s:  # the whole band swings round to see
        way = [(4, -8), (-14, -28), (-34, -40), (-24, -62), (0, -66), (24, -56), (48, -60)]
    if a.x:  # unwound
        way = [(-6, -10), (-28, -24), (-54, -12), (-72, -34), (-56, -60), (-28, -52), (-8, -80)]
    p.tube(way, [15, 15, 14, 13, 12, 10, 5], band, 1, round_=0.5, flat=0.5)
    for i, (x, y) in enumerate(curve(way, step=2)[1:-1]):
        shut = not (a.w or a.s) and i % 3 == 1
        if shut:
            p.line([(x - 5, y), (x, y + 2), (x + 5, y)], -0.6, 1, True)
        else:
            p.oval(x, y, 5.6, 3.6, Mat("plain", "f4ecd8"), None, a=0.3 * math.sin(i), high=0.3)
            p.oval(x + 1, y, 2.4, 2.6, GOLD, None, high=0.5)
            p.rivets([(x + 1, y)], -0.8)
    for s in (-1, 1):
        p.tube([(-4, s * 14), (22, s * 22), (26, s * 4)], [9, 8, 5], band, 6)
        p.oval(27, s * 3, 6, 4, ASH, 12)
    p.plate([(14, -10), (0, -18), (-18, -14), (-22, 2), (-16, 16), (0, 19), (14, 11)], band, 12, smooth=True, puff=0.8)
    p.tube([(2, 16), (18, 32), (40 + a.s * 8, 30)], [6, 5, 3], band, 14)
    q = (40 + a.s * 8, 30)
    p.oval(q[0] + 3, q[1], 5, 4, ASH, 18)
    p.tube([(q[0] + 5, q[1] - 1), (q[0] + 20, q[1] - 2)], [1.8, 1.2], ASH, 19, smooth=False)
    p.oval(8, 0, 10.5, 10, ASH, 22, high=0.85)
    if a.x:
        for i in range(11):
            t = -1.4 + i * 0.28
            p.plate([on(t - 0.13, 9, 10, 0), on(t, 24 + i % 2 * 12, 10, 0), on(t + 0.13, 9, 10, 0)], SUNLIT, 30, 1)
        p.lamp(13, 0, 8, SUNLIT, 9)
    else:
        p.plate([(10, -11), (18, -8), (20, 0), (18, 8), (10, 11), (13, 0)], band, 30, 1.5, puff=0.4)
        p.tube([(8, -9), (-4, -14), (-16, -10 + w(0))], [2.6, 2.4, 1.4], band, 30)
        p.line([(18, -5), (19, 4)], SUNLIT)


@boss("eclipse", "The Last Eclipse", 340, DARK, SUN, plan="Hooded giant under a cloak of night", outline="A vast ragged cloak like a ray in deep water, a rim of torn gold along one edge only, two pale hands in front", uneven="The left edge burns; the right edge dissolves into rags. One hand is open, one closed on something", stuff="Black that has depth, gold leaf hammered thin and torn, ash-white hands", who="It put out the sun to see who would notice, and has been waiting since", shows="The burning edge moves round the cloak to the side the dark will not cover",
      idle="Light crawls along its hem", walk="The floor darkens, then it is there", wind="The cloak draws in until it is a disc", strike="It opens over everything", hurt="The gold tears a little further", broken="Phase two: the cloak lifts off the ground and there is nothing standing under it. Phase three: the closed hand opens. It was holding the sun", death="It gives it back")
def eclipse(p, a):
    night, fold, leaf = Mat("hide", "3a3862", "28264a", 0.4, 16), Mat("cloth", "4c4874"), Mat("iron", "f0bc50", "a86838", 0.24, 5)
    c = 1 - a.w * 0.2 + a.s * 0.12
    w = a.sway(0, 3)
    left = [(30, -30), (22, -60), (4, -92), (-22, -112), (-52, -112 + w), (-80, -96 + w), (-100, -70 + w), (-110, -40 + w)]
    right = [(-118, -8 - w), (-96, 4), (-122, 22 - w), (-96, 26), (-124, 46 - w), (-84, 42), (-96, 66 - w), (-60, 52), (-58, 76 - w), (-34, 56), (-20, 72 - w), (-4, 50), (14, 56), (20, 44), (30, 30)]
    left, right = [(x * c, y * c) for x, y in left], [(x * c, y * c) for x, y in right]
    # corona, torn sheet of gold, on the left edge only
    rim = curve(left, step=5)
    n = len(rim)
    for i in range(n - 1):
        x, y = rim[i]
        t = math.atan2(y - 0, x + 36 * c)
        l = (7 + (i * 7 % 11) * 0.7 + 26 * max(0, math.sin(i * 0.93) * math.sin(i * 0.31 + 0.6)) ** 1.4) * math.sin((i + 2) / (n + 2) * math.pi) ** 0.5
        l *= 1 + a.s * 0.5 + a.x * 0.35 + a.sway(i * 0.09, 0.12)
        s = 0.1 if i % 2 else -0.05
        p.plate([on(t + 1.57, 8, x, y), on(t + s * 2.4, l, x, y), on(t - 0.5, l * 0.45, x, y), on(t - 1.57, 7, x, y), on(t + math.pi, 7, x, y)], leaf, 2 + i % 3, 1.4, tip=(math.cos(t) * 0.12, math.sin(t) * 0.12))
    p.plate([(q[0] * 1.03 + 1, q[1] * 1.03) for q in left] + [(-40 * c, -30 * c)], SUNLIT, 6, smooth=True)
    p.plate(left + right, night, 7, 3, smooth=True, puff=0.42, grain=0.2)
    for i, (x, y) in enumerate(((-86, -52), (-92, -10), (-84, 28), (-58, 48), (-30, 54), (2, 46), (-54, -88), (-14, -84))):
        p.line([(2, y * 0.08), (x * 0.5 * c, y * 0.55 * c), (x * c, y * c)], -0.45, 2, True)
        p.line([(4, y * 0.08 + 3), (x * 0.5 * c, y * 0.55 * c + 4), (x * c * 0.96, y * c + 5)], 0.22, 1, True)
    p.plate([(26, -22), (4, -34), (-28, -30), (-48, -6), (-40, 20), (-12, 34), (16, 28), (28, 14)], fold, 20, 3, smooth=True, puff=0.7)
    if a.x:
        p.pit([(-34, -14), (-14, -18), (-6, 0), (-16, 18), (-34, 12), (-42, 0)], True, -0.9)
    # hands
    k = (46 + a.s * 16, -52 + a.w * 12)
    p.tube([(14, -26), (32, -50), k], [11, 8, 5], fold, 18)
    hand(p, k, 0.45, 25, ASH, 4, 0.34, 3)
    h = (54 - a.w * 8, 42)
    p.tube([(14, 26), (34, 46), h], [11, 8, 6], fold, 18)
    p.plate([(h[0] - 5, h[1] - 9), (h[0] + 12, h[1] - 11), (h[0] + 20, h[1] - 2), (h[0] + 16, h[1] + 9), (h[0], h[1] + 11), (h[0] - 8, h[1] + 3)], ASH, 22, 4, smooth=True, puff=0.6)
    for i in range(4):
        p.tube([(h[0] + 10, h[1] - 9 + i * 5), (h[0] + 22 - i, h[1] - 7 + i * 4.6), (h[0] + 14, h[1] - 3 + i * 3.4)], [3, 2.8, 2], ASH, 28)
        p.line([(h[0] + 4, h[1] - 7 + i * 5), (h[0] + 12, h[1] - 7 + i * 5)], SUNLIT)
    if a.x:
        p.lamp(h[0] + 10, h[1], 9, SUNLIT)
    # hood, and nothing in it but the last thin edge of the light
    p.plate([(16, -18), (38, -20), (54, -9), (60, 2), (52, 13), (36, 21), (14, 18), (4, 0)], night, 34, smooth=True, puff=0.8)
    p.pit([(36, -13), (52, -8), (57, 2), (50, 11), (36, 15), (40, 0)], True, -0.95)
    p.line([(37, -13), (49, -9), (54, 0)], SUNLIT, 2, True)
    if a.x:
        p.tear([(-128, 14), (-70, 10), (-40, 30), (-50, 84), (-128, 84)], -12, 12, 0.2)
        p.crack([(-90, -50), (-64, -30), (-70, -8), (-48, 6)], SUNLIT, 4)
