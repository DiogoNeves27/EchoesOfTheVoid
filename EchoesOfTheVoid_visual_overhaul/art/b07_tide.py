from ink import *
from roster import boss

DARK, SUN = "0a2430", "f4ffe8"
BRASS = Mat("iron", "c89c50", "3f8c78", 0.34, 5)
SKIN = Mat("hide", "6f9c98", "4c7480", 0.3)
TAR = Mat("wood", "6a5644", "4c7a60", 0.32)
SHELLS = Mat("bone", "d8d4bc")
GLOW = Lit("8cffe4")


def barnacles(p, at):
    for i, (x, y) in enumerate(at):
        r = 2.4 + (i * 7 % 3) * 0.7
        p.oval(x, y, r, r, SHELLS, None, high=0.7)
        p.pit([(x - 1, y - 1), (x + 1, y - 1), (x + 1, y + 1), (x - 1, y + 1)])


@boss("tide/harbour", "Harbourmaster Croll", 200, DARK, SUN, plan="Diver with an anchor", outline="A wide oilskin coat, a round brass helmet and an anchor dragged on a short chain", uneven="The right arm has grown to suit the anchor; the left holds a small rolled chart",
      stuff="Tarred oilskin, green brass, barnacles, iron flukes", who="He fined the tide for coming in", shows="The chain pays out along the arms of water before they turn", idle="Bubbles leave the helmet, though he stands in air", walk="Lead boots: he leans, then steps", wind="The anchor leaves the ground", strike="It swings round him with a wall of water behind it",
      hurt="The faceplate crazes", broken="He looses the chain to its full length", death="The helmet rolls away. It is full of clear water")
def croll(p, a):
    oil, iron = Mat("hide", "c8a044", "7c6434", 0.3), Mat("iron", "6c7478", "9c5838", 0.4)
    for i, s in ((0, -1), (0.5, 1)):
        p.plate([(-6 + a.sway(i, 6), s * 6), (16 + a.sway(i, 6), s * 6), (18 + a.sway(i, 6), s * 17), (-6 + a.sway(i, 6), s * 18)], iron, 1, 3)
    p.plate([(-34, -20), (-16, -28), (8, -26), (20, -8), (20, 12), (8, 30), (-18, 30), (-36, 18), (-30, 0)], oil, 3, smooth=True, puff=0.55)
    p.seam([(-32, 0), (8, 0)])
    for s in (-1, 1):
        p.plate([(-12, s * 2), (6, s * 3), (4, s * 22), (-12, s * 20)], oil, 7, 2, smooth=True, puff=0.4)
    barnacles(p, [(-24, 14), (-19, 19), (-26, 20), (-14, 24), (-2, -22)])
    b = 0.5 - a.w * 0.5 + a.s * 1.0
    k = (12, 36)
    p.tube([(0, 22), k, (28, 32)], [11, 10, 7], oil, 10)
    q = on(b + a.x * 0.9, 34 + a.x * 3, 28, 32)
    chain(p, [(28, 32), on(b + 0.4 - a.x * 1.4, 17 + a.x * 18, 28, 32), q], iron, 2.4)
    if a.x:  # the rest of it trails behind him, and the coat has split down the back
        chain(p, [(10, 34), (-20, 48), (-48, 36), (-66, 46), (-84, 30)], iron, 2.4)
        p.gone([(-38, -4), (-14, -5), (-8, 1), (-14, 7), (-38, 5)], Mat("iron", "4c5c60"))
    p.move(q[0], q[1], b)
    p.tube([(-4, 0), (24, 0)], 3.4, iron, 20, smooth=False)
    p.tube([(2, -9), (2, 9)], 2.2, iron, 20, smooth=False)
    p.tube([(8, -21), (20, -16), (27, 0), (20, 16), (8, 21)], [2.4, 4, 4.8, 4, 2.4], iron, 22)
    for s in (-1, 1):
        p.plate([(4, s * 24), (15, s * 24), (12, s * 14)], iron, 25, 1.6)
    p.move()
    p.tube([(0, -22), (16, -28), (26, -18)], [9, 7, 5], oil, 10)
    p.tube([(28, -28), (28, -10)], 3.4, Mat("paper", "e0d4ac"), 14, smooth=False)
    p.oval(9, 0, 13, 13, BRASS, 20, high=0.9)
    p.tube([on(k2 * T / 14, 13, 6, 0) for k2 in range(15)], 1.8, BRASS, 18)
    p.oval(18, 0, 5, 7, BRASS, 30, high=0.4)
    p.oval(19, 0, 3.4, 5, Mat("glass", "2c5c6c"), 34, high=0.3)
    p.line([(18, -4), (22, -1)], 0.5)
    p.oval(7, 11, 3.4, 3.4, BRASS, 32, high=0.4)
    p.lamp(20, 2, 1.4, GLOW)


@boss("tide/spiral", "The Winding Eel", 188, DARK, SUN, plan="Eel", outline="A long body thrown in loops, wide jaws, a torn fin along one side only", uneven="The fin runs down the left side alone; two old pier posts are still lashed to it", stuff="Bottle-green scales, a cream belly, wine-red fin, harbour rope",
      who="The piers were built round it, so it wears them", shows="It draws its loops tight before it spins, and each loop is one ring of shots", idle="The loops slide past each other", walk="It pours itself round you", wind="The head draws back into the coil", strike="It unwinds all at once", hurt="A rope parts", broken="Both posts come loose and are swung by the rope", death="It goes slack from the tail forward")
def eel(p, a):
    back, belly, fin = Mat("scale", "3f9880", "24606a", 0.3, 9), Mat("plain", "c8c89c"), Mat("cloth", "9a4a5a")
    wood, rope = Mat("wood", "6a5240", "3c6450", 0.35), Mat("bone", "b09a70")
    w = lambda i: a.sway(i, 3)
    spine = [(-66, 22 + w(0)), (-52, 38 + w(0.1)), (-28, 34 + w(0.2)), (-20, 10), (-34, -14 + w(0.3)), (-22, -36), (6, -36 + w(0.5)), (18, -14), (6, 6), (18, 22 - a.w * 4), (40 - a.w * 12 + a.s * 8, 16)]
    wide = [1, 5, 9, 11.5, 13, 14, 14, 13.5, 12.5, 11.5, 10]
    line = curve([s + (q,) for s, q in zip(spine, wide)], step=6)
    ribs = []
    for i in range(4, len(line) - 6):  # a torn fin along its left side only
        (x, y, q), (x2, y2, _) = line[i], line[i + 1]
        d = math.hypot(x2 - x, y2 - y) or 1
        nx, ny = (y2 - y) / d, -(x2 - x) / d
        out = q + (8 if i % 3 else 11) * min(1, i / 14)
        ribs.append((x + nx * out, y + ny * out))
    p.plate([q[:2] for q in line[4:-6]] + ribs[::-1], fin, 1, 1)
    for i in range(0, len(ribs), 3):
        p.line([line[4 + i][:2], ribs[i]], 0.3)
    p.tube(spine, wide, back, 4)
    side = [(x, y) for x, y, _ in line]
    p.tube([(x + (y2 - y) * -0.55, y + (x2 - x) * 0.55) for (x, y), (x2, y2) in zip(side[8:], side[9:])][::3], [2.2] * len(side[8:-1][::3]), belly, 14, flat=0.2)
    # it still wears two posts of the pier
    for (x, y, t) in ((-50, -44, 1.9), (44, -42, 0.5)) if a.x else ((-27, 14, 0.5), (12, -27, -0.8)):
        if a.x:
            p.tube([(-34, -14) if x < 0 else (18, -14), ((x - 8) * 0.75, y * 0.5), (x, y)], 1.5, rope, 23)
        p.move(x, y, t)
        p.tube([(-20, 0), (21, 0)], 3.6, wood, 24, smooth=False)
        p.tube([(-4, -5), (-3, 5)], 2, rope, 27, smooth=False)
        p.tube([(1, -5), (2, 5)], 2, rope, 27, smooth=False)
        p.move()
    x, y = spine[-1]
    g = 0.12 + a.w * 0.35 - a.s * 0.1
    p.tube([(x - 2, y + 3), on(g, 16, x, y + 4), on(g * 0.6, 34, x, y + 5)], [7, 4.6, 1.6], back, 13)
    p.tube([(x - 2, y - 3), on(-g, 16, x, y - 4), on(-g * 0.5, 38, x, y - 5)], [8.5, 6, 2], back, 16)
    for i in range(6):
        for s, z in ((-1, 0), (1, 1)):
            q = on(s * g * 0.85, 13 + i * 4, x, y + s * 2.4)
            p.tube([q, (q[0] + 1.5, q[1] - s * 4)], [1.2, 0.5], belly, 12)
    p.lamp(x + 7, y - 6, 2.4, Lit("c8ffff"))
    p.tube([(x - 6, y - 9), (x - 18, y - 17 + w(0.2)), (x - 27, y - 16 + w(0.4))], [3, 1.6, 0.8], fin, 18)


@boss("tide/coral", "Bride of the Reef", 184, DARK, SUN, plan="Veiled figure in a reef", outline="A slight figure with a train of fan coral spreading far to one side", uneven="All of the train lies to the left; the right hand holds out a ring", stuff="Bleached and living coral, wet lace, mother-of-pearl",
      who="She has set the table forty thousand times", shows="The train opens before each burst; the snare is drawn with its edge", idle="She straightens the veil", walk="She drifts, and the train catches on things", wind="The coral closes like a hand", strike="It opens and the spines fly", hurt="A branch snaps, white inside",
      broken="The veil comes off. There is only coral under it", death="Fish come out of the train and swim away through the air")
def bride(p, a):
    fan, pale, lace = Mat("stone", "e07c84", "f4c0a8", 0.3, 5), Mat("bone", "f0dcd0"), Mat("cloth", "dcecec") if not a.x else Mat("stone", "b85c6c", "f0b0a0", 0.4, 4)
    o = 1 + a.w * -0.14 + a.s * 0.12
    for i in range(7):  # branching fans
        t = -2.75 + i * 0.22 + a.sway(i * 0.12, 0.03)
        l = (74 - abs(i - 2) * 6) * o
        m = fan if i % 3 else pale
        p.tube([(-10, -4), on(t, l * 0.5, -10, -4), on(t + 0.06, l, -10, -4)], [4.4, 3, 1.4], m, 2 + i % 3)
        for d, side in ((0.42, 1), (0.55, -1), (0.7, 1), (0.82, -1)):
            q = on(t, l * d, -10, -4)
            p.tube([q, on(t + side * 0.5, 9, *q), on(t + side * 0.25, 17 - d * 5, *q)], [2.4, 1.9, 1], m, 3 + i % 3)
    p.plate([(4, -10), (-16, -18), (-44, -24), (-52, -12), (-40, 0), (-50, 10), (-28, 14), (-4, 12)], lace, 10, smooth=True, puff=0.5)
    for q in ([(-6, -8), (-40, -16)], [(-6, 0), (-36, 2)], [(-6, 8), (-34, 10)]):
        p.line(q, -0.22)
    p.oval(0, 0, 12, 10, lace, 13, high=0.7)
    p.tube([(4, 8), (18, 16), (32 + a.s * 8, 12)], [4, 3, 2], SKIN, 14)
    hand(p, (32 + a.s * 8, 12), -0.1, 8, SKIN, 4, 0.2, 1)
    p.lamp(40 + a.s * 8, 12, 1.8, Lit("fff0b0"))
    p.tube([(4, -8), (16, -14), (18, -4)], [4, 3, 2], SKIN, 14)
    p.oval(12, 0, 8, 7.5, SKIN, 18, high=0.8)
    p.plate([(17, -7), (8, -10), (-6, -9), (-14, 0), (-6, 9), (8, 10), (17, 6), (13, 0)], lace, 22, smooth=True, puff=0.6)
    for i, t in enumerate((-1.9, -1.2, -0.6, 0.9)):
        p.tube([on(t, 7, 6, 0), on(t, 15 - i, 6, 0)], [2.4, 1], fan, 26)
    if a.x:
        p.move(-46, 44, 0.5)
        p.plate([(-26, -8), (-10, -14), (8, -8), (24, -12), (20, 6), (4, 10), (-8, 14), (-24, 8)], Mat("cloth", "dcecec"), 1, smooth=True, puff=0.4)
        p.line([(-18, -2), (0, 0), (16, -3)], -0.25, smooth=True)
        p.move()
        for i in range(9):
            q = on(i * 2.4, 5 + i * 3 % 11, -18, -2)
            p.tube([q, on(i * 1.9, 9, *q)], [2.6, 1], fan if i % 2 else pale, 26)


@boss("tide/squall", "The Weathercock", 176, DARK, SUN, plan="Sheet-metal rooster", outline="A flat rooster cut from plate, its tail a spray of blades, standing on a long arrow", uneven="One wing is a patched sail; the other is only the rivets where it was", stuff="Copper gone green, sailcloth, lightning scorch",
      who="It is never wrong about the weather, because it does it", shows="The arrow swings to its target and stops; the bolt falls along it", idle="It turns with a wind you cannot feel", walk="Hop, and the arrow scrapes", wind="Comb up, arrow locked", strike="Lightning runs down the tail and out of the point", hurt="It rings like a pan",
      broken="The arrow spins freely and points at everyone", death="It points straight up")
def cock(p, a):
    green, bare, sail = Mat("iron", "62ac98", "b07040", 0.3, 7), Mat("iron", "cc8850", "4c9080", 0.3), Mat("cloth", "e4dcc0")
    p.move(0, 0, a.sway(0, 0.06))
    p.move(0, 0, a.sway(0, 0.06) + a.x * 1.15)
    p.tube([(-62, 6), (56 + a.s * 8, 6)], 2.4, bare, 1, smooth=False)
    p.plate([(50 + a.s * 8, -6), (74 + a.s * 8, 6), (50 + a.s * 8, 18), (55 + a.s * 8, 6)], bare, 2, 2)
    p.plate([(-66, -4), (-52, -2), (-46, 6), (-52, 14), (-66, 16), (-60, 6)], bare, 2, 1.6)
    p.move(0, 0, a.sway(0, 0.06))
    for i in range(6):
        t = -2.45 - i * 0.2 + 0.35
        l = 62 - abs(i - 2) * 7 + a.w * 6
        p.plate([on(t + 0.25, 12, -8, 0), on(t + 0.1, l * 0.8, -8, 0), on(t - 0.12, l, -8, 0), on(t - 0.1, l * 0.7, -8, 0), on(t - 0.25, 12, -8, 0)], green if i % 2 else bare, 5 + i, 1.6, smooth=True)
    p.plate([(18, -12), (0, -18), (-18, -10), (-20, 8), (-4, 16), (14, 12), (26, 4)], green, 14, 4, smooth=True, puff=0.35)
    p.rivets([(-10, 10), (-4, 12), (2, 13), (8, 11)])
    p.tube([(-2, 12), (-14, 42)], 1.8, TAR, 16, smooth=False)
    p.plate([(2, 12), (-2, 30), (-14, 46), (-30, 38), (-26, 18), (-14, 8)], sail, 15, 1.4, smooth=False, puff=0.4)
    for q in ([(-4, 16), (-18, 40)], [(-14, 12), (-26, 30)]):
        p.seam(q)
    p.plate([(-22, 22), (-14, 20), (-13, 29), (-21, 31)], Mat("cloth", "a85c4c"), None, 1)
    p.tube([(12, 0), (24, -4), (34, -2)], [9, 7, 7], green, 18)
    p.plate([(38, -5), (52, -1), (38, 4)], bare, 21, 1.6)
    for i in range(4):
        p.plate([(20 + i * 5, -8), (22 + i * 5, -20 + i * 2 - a.w * 5), (27 + i * 5, -8)], Mat("iron", "b84c40"), 17, 1.4)
    p.lamp(36, -4, 1.8, Lit("ffe88c"))
    p.move()
    if a.x:
        p.tear([(-30, 4), (-4, 10), (0, 30), (-14, 52), (-40, 44)], -14, 12, 0.6, bare)
        p.crack([(-12, -10), (0, -2), (10, 8)], Lit("ffe88c"), 4)


@boss("tide/pump", "The Drowned Captain", 176, DARK, SUN, plan="Man grown into a boat", outline="A rowing boat walking on oars, its captain rising from the bench as part of it", uneven="Three oars on the left, one on the right; that arm holds a cutlass made of keel iron", stuff="Weed-hung planks, sodden navy wool, tarnished braid",
      who="He gives the order to abandon ship and then does not", shows="Oars lift on the side the wall will come from", idle="He bails with his hat", walk="The oars row on dry floor, in time", wind="All oars up", strike="They come down together and the water stands up", hurt="A plank springs",
      broken="The bow breaks away and he goes on with what is left", death="He salutes, and sinks through the floor boat and all")
def captain(p, a):
    navy, braid = Mat("cloth", "4c6c9c"), Mat("iron", "d8b050")
    for i, (x, s) in enumerate(((20, -1), (-6, -1), (-32, -1), (-22, 1))):
        t = s * (1.5 + a.sway(i * 0.25, 0.3)) - a.w * s * 0.5
        e = on(t, 50, x, s * 12)
        p.tube([(x, s * 10), e], [2, 1.8], Mat("wood", "a88458"), 2, smooth=False)
        p.move(e[0], e[1], t)
        p.plate([(-2, -3), (6, -6), (20, -5), (20, 5), (6, 6), (-2, 3)], Mat("wood", "b89468", "4c8c70", 0.3), 3, 1.4)
        p.move()
    p.plate([(66, 0), (46, -16), (14, -24), (-30, -23), (-56, -17), (-56, 17), (-30, 23), (14, 24), (46, 16)], TAR, 5, 4)
    p.pit([(54, 0), (40, -11), (12, -18), (-28, -17), (-50, -12), (-50, 12), (-28, 17), (12, 18), (40, 11)], ink=-0.45)
    for x in (-40, -24, 34):
        p.tube([(x, -18 + abs(x) * 0.08), (x, 18 - abs(x) * 0.08)], 3, Mat("wood", "8c6c4c"), 9, smooth=False)
    p.plate([(56, -8), (74, 0), (56, 8), (50, 0)], braid, 12, 3)
    barnacles(p, [(30, 21), (22, 24), (14, 23), (-44, -20), (-38, -22)])
    if a.x:
        p.tear([(24, -30), (84, -30), (84, 30), (20, 30), (28, 6)], 4, -20, -0.5)
        for y in (-12, -2, 9):
            p.plate([(20, y - 3), (30 + abs(y), y - 1), (21, y + 3)], TAR, 6, 1)
    p.plate([(-22, -14), (2, -18), (14, -8), (14, 9), (2, 19), (-22, 14)], navy, 14, smooth=True, puff=0.8)
    for s in (-1, 1):
        p.oval(0, s * 17, 6, 5, braid, 20, high=0.6)
    p.tube([(0, -16), (12, -24), (14, -30)], [6, 5, 4], navy, 16)
    b = 0.35 - a.w * 1.1 + a.s * 0.8
    p.tube([(2, 16), (16, 24), (26, 20)], [6, 5, 4], navy, 18)
    p.move(26, 20, b)
    p.plate([(-6, -3), (8, -4), (30, -7), (46, -14), (40, 0), (24, 5), (-6, 3)], Mat("iron", "a8b4b0", "9c5838", 0.24), 22, 1.6, smooth=True)
    p.move()
    p.oval(8, 0, 8, 7.5, SKIN, 24, high=0.8)
    p.plate([(14, -4), (4, -15), (-8, -7), (-10, 1), (-7, 8), (4, 14), (14, 5), (10, 0)], navy, 28, 2.5, smooth=True, puff=0.5)
    p.line([(13, -5), (5, -13)], "e0b858")
    p.line([(13, 5), (5, 12)], "e0b858")
    p.lamp(15, 1, 1.3, GLOW)


@boss("tide/below", "The Anglerlight", 184, DARK, SUN, plan="Angler fish", outline="A lump of a fish, two thirds mouth, with one long rod bent round to the side", uneven="The rod and its light hang out to the right, away from the teeth; the left eye is blind white", stuff="Black-brown skin like wet leather, needle teeth, one soft light",
      who="Everything down here has followed it once", shows="The light moves first and stands where the pull will be strongest", idle="The light breathes", walk="It hangs, then is nearer", wind="The light dims", strike="The mouth is where the light was", hurt="The light flickers and you glimpse its size",
      broken="It swallows the light, and glows from inside", death="The light goes on alone, a little way")
def angler(p, a):
    skin, fin = Mat("hide", "6c5c60", "42404c", 0.34, 5), Mat("cloth", "9c6c6c")
    w = a.sway(0, 5)
    p.plate([(-52, w), (-76, -20 + w), (-82, -10 + w), (-76, 0 + w), (-84, 12 + w), (-74, 22 + w)], fin, 1, 1.4, puff=0.3)
    for s, l in ((-1, 26), (1, 20)):
        p.plate([(-10, s * 26), (-22, s * (30 + l)), (-34, s * (26 + l)), (-34, s * 24)], fin, 2, 1.4, puff=0.3)
    p.plate([(28, -36), (0, -40), (-26, -28), (-50, -9 + w * 0.5), (-54, 6 + w * 0.5), (-28, 26), (0, 36), (28, 34), (40, 0)], skin, 4, smooth=True, puff=0.85)
    g = a.s * 20 - a.w * 5
    p.plate([(18, -36), (36, -36), (52 + g, -20), (58 + g, 0), (52 + g, 20), (36, 34), (18, 34), (32, 18), (36, 0), (32, -18)], skin, 14, smooth=True, puff=0.7)
    p.pit([(24, -29), (40, -25), (48 + g, -10), (49 + g, 8), (40, 24), (24, 28), (16, 0)], True)
    if a.x:
        p.lamp(28, 0, 10, Lit("b0ffd8"))
    for i in range(9):
        y = -26 + i * 6.5
        x = 50 + g - (y / 26) ** 2 * 16
        p.tube([(x, y), (x - 15 + (i * 5 % 4) * 2, y * 0.85)], [2, 0.5], SHELLS, 22)
        if i % 2:
            p.tube([(18 + (y / 26) ** 2 * 5, y), (30 + (i % 4), y * 0.9)], [2, 0.5], SHELLS, 20)
    p.oval(12, -28, 6, 6, skin, 24, high=1)
    p.oval(14, -29, 3.4, 3.4, Mat("plain", "e4ece4"), None, high=0.6)
    p.oval(12, 27, 6, 6, skin, 24, high=1)
    p.lamp(14, 28, 1.8, Lit("ffe49c"))
    for x, y in ((-20, -8), (-10, 10), (-32, 6), (-4, -14)):
        p.tube([(x, y), (x - 6, y + 2)], [3, 1], skin, None)
    p.tube([(0, 4), (-2, 26 + w), (14, 52 + w), (40, 58 + w * 0.5), (52, 50 + w * 0.5)], [4, 3, 2, 1.6, 1.2], skin, 26)
    if a.x:  # lit from inside
        for i, x in enumerate((8, -4, -16, -28)):
            p.line([(x, -24 + i * 4), (x - 5, -6), (x - 5, 8), (x, 22 - i * 4)], Lit("b0ffd8"), 3, True)
        for x, y in ((40, 58), (50, 50)):
            p.oval(x, y, 3, 3, skin, 27)
        return
    p.oval(56, 46 + w * 0.5, 9, 8.5, Mat("glass", "a8e8d0"), 30, high=0.8)
    p.lamp(56, 46 + w * 0.5, 6 - a.w * 4.5, Lit("b0ffd8"))


@boss("kraken", "The Storm Beneath", 256, DARK, SUN, plan="Kraken wearing a wreck", outline="A leaning mantle with a ship's mast driven through it, arms swept to one side like a wave", uneven="Six arms stream left, two short thick ones grip on the right; the mantle leans back over the left",
      stuff="Storm-blue hide paling to rose underneath, sucker rings, a whole broken mast with its yard and a rag of sail", who="It is not in the sea. The sea is the part of it that shows", shows="Arms leave the crowd one at a time and point; that is where the petals will break",
      idle="Colour runs across it like weather", walk="The two thick arms haul, the others follow like a wake", wind="The arms lift off the ground and curl", strike="They fall in order, from one side to the other", hurt="It pales where it is hit",
      broken="Phase two: it pulls the mast out and uses it. Phase three: the mantle inverts, pale side out, and it stops pretending to have a front", death="It lets go of the ship first")
def kraken(p, a):
    hide, under = Mat("hide", "4c80a0", "2c5478", 0.36, 9), Mat("flesh", "d89c9c")
    if a.x:
        hide, under = Mat("hide", "c08c98", "8c6484", 0.36, 9), Mat("flesh", "f0ccc0")
    c = a.w * 0.5
    arms = [((-6, -20), -2.2, 96, 1.0, 12), ((4, -24), -1.75, 104, 1.1, 13), ((14, -24), -1.3, 108, 1.2, 13), ((22, -18), -0.85, 100, 1.2, 12), ((28, -8), -0.4, 88, 1.1, 11), ((28, 4), 0.0, 74, 1.0, 11),
            ((20, 20), 0.75, 66, -0.9, 15), ((4, 26), 1.5, 62, -1.0, 15)]
    for i, (r, b, l, bend, w) in enumerate(arms):
        pts, t = [r], b
        n = 7
        for k in range(n):
            t += (-bend if k > 1 else bend * 0.4) * 0.34 * (1 + c) + a.sway(i * 0.12 + k * 0.1, 0.12)
            pts.append(on(t, l / n * (1 - 0.12 * c), *pts[-1]))
        wide = [w * (1 - k / (n + 0.6)) + 1 for k in range(n + 1)]
        p.tube(pts, wide, hide, 2 + (i % 3) * 3)
        line = curve([q + (v,) for q, v in zip(pts, wide)], step=6)
        s = -1 if bend > 0 else 1
        for (x, y, v), (x2, y2, _) in list(zip(line, line[1:]))[2:-2]:
            t2 = math.atan2(y2 - y, x2 - x) + s * math.pi / 2
            p.oval(*on(t2, v * 0.72, x, y), max(1, v * 0.34), max(1, v * 0.34), under, None, high=0.3)
    p.plate([(34, -12), (24, -30), (0, -40), (-30, -48), (-62, -52), (-88, -40), (-90, -18), (-66, 2), (-36, 20), (-4, 32), (24, 28), (36, 10)], hide, 16, smooth=True, puff=0.85)
    for q in ([(-80, -34), (-50, -28), (-20, -14)], [(-60, -44), (-34, -36), (-6, -28)], [(-60, -10), (-32, 4), (-6, 12)]):
        p.line(q, -0.3, 2, True)
    for x, y, r in ((-66, -34, 5), (-50, -20, 4), (-38, -34, 3), (-30, -4, 4), (-74, -24, 3)):
        p.oval(x, y, r, r * 0.8, Mat("hide", "88b8c8" if not a.x else "f0c8c0"), None, high=0.2)
    # the mast
    mast = Mat("wood", "8c6c4c", "4c7a60", 0.24)
    if a.x:
        p.move(18, 26, 0.5 + a.s * 0.4)
    else:
        p.move(-34, -12, 2.25)
        for t in range(7):
            p.oval(*on(t * 0.9, 9, 0, 0), 4, 3, under, None, a=t * 0.9)
    p.tube([(-24, 0), (62, 0)], [6, 3.4], mast, 40, smooth=False)
    p.tube([(34, -28), (36, 24)], 2.6, mast, 44, smooth=False)
    p.plate([(33, -24), (34, 10), (20, 14 + a.sway(0, 3)), (14, 4), (8, -2 + a.sway(0.3, 3)), (14, -16)], Mat("cloth", "d8ceb0"), 42, 1.4, puff=0.35)
    for x in (4, 10):
        p.tube([(x, -7), (x + 1, 7)], 1.6, Mat("bone", "b89c70"), 47, smooth=False)
    p.move()
    for s, y, r in ((-1, -21, 8), (1, 17, 7)):
        p.oval(20, y, r + 3, r + 1, hide, 34, high=0.9)
        p.oval(23, y + s, r - 1, r - 2, Mat("plain", "f0e8c0"), 44, high=0.7)
        p.line([(20, y + s), (27, y + s)], "101828", 2)
        p.lamp(23, y + s, 1.2, GLOW)
