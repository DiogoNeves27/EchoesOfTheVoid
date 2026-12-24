from ink import *
from roster import boss

DARK, SUN = "161a30", "ffffff"
LEAD = Mat("iron", "5c6480", "3c4460", 0.24, 5)
SAND = Mat("cloth", "c8b8a8")
WHITE = Mat("glass", "d8ecf4")
HUES = ("e8889c", "7cb8e8", "f0c86c", "84d0a8", "b08ce0", "f4a878")
G = [Mat("glass", h) for h in HUES]
RAY = Lit("ffffff")


def shard(p, pts, i, z, tip=(0, 0), edge=True):
    p.plate(pts, G[i % 6] if i >= 0 else WHITE, z, 1.6, tip=tip)
    if edge:
        for q, r in zip(pts, pts[1:] + pts[:1]):
            p.line([q, r], -0.45)


@boss("glass/ridges", "The Glazier", 192, DARK, SUN, plan="Carrier of panes", outline="A lean figure under an A-frame of glass sheets far wider than he is", uneven="The big clear pane is on the left; the right side of the frame has broken pieces of three colours", stuff="Clear and tinted glass, felt pads, an ash frame, putty", who="It is putting the sky back in, and it has the measurements", shows="A pane is turned until it catches the light it will throw",
      idle="It holds up a thumb to the horizon", walk="Slow, sideways through doors that are not there", wind="A pane slides out", strike="It is let go", hurt="A crack runs. It winces for the glass", broken="The frame goes. He holds one last piece and it is very sharp", death="He looks up")
def glazier(p, a):
    skin, ash = Mat("hide", "a88474"), Mat("wood", "b88c5c")
    for i, s in ((0, -1), (0.5, 1)):
        p.oval(4 + a.sway(i, 8), s * 7, 10, 4.6, LEAD, 1)
    p.plate([(-18, -12), (4, -15), (14, -6), (14, 7), (4, 15), (-18, 12), (-26, 0)], SAND, 3, smooth=True, puff=0.8)
    d = a.w * 12
    if not a.x:
        p.plate([(-34, -12), (-26, -66 - d), (20, -60 - d), (14, -8)], WHITE, 12, 2, tip=(-0.05, 0.12))
        p.line([(-18, -56 - d), (-26, -24)], 0.6, 2)
        p.line([(-10, -56 - d), (-20, -20)], 0.45)
        for i, q in enumerate(([(-30, 10), (-34, 34), (-14, 42), (-8, 12)], [(-8, 12), (-12, 40), (8, 50), (14, 26), (8, 8)], [(12, 10), (18, 28), (30, 22), (24, 6)])):
            shard(p, q, i * 2, 12 + i, (0, -0.12 + i * 0.05))
        p.tube([(-32, -58), (-24, 0), (-34, 44)], 2.2, ash, 18, smooth=False)
        p.tube([(10, -10), (6, 0), (10, 12)], 2.2, ash, 18, smooth=False)
        p.tube([(-26, 0), (8, 0)], 2.6, ash, 20, smooth=False)
        for y in (-38, 24):
            p.oval(-29, y, 3.4, 5, Mat("cloth", "a84c5c"), 23, high=0.5)
    p.tube([(4, 12), (20, 20), (34 + a.s * 12, 12)], [5, 4, 3], SAND, 16)
    hand(p, (34 + a.s * 12, 12), -0.1, 8, skin, 4, 0.2, 1.2)
    p.tube([(4, -12), (20, -16), (30, -8)], [5, 4, 3], SAND, 22)
    p.oval(16, 0, 8, 7.5, skin, 24, high=0.85)
    p.plate([(18, -8), (8, -9), (0, 0), (8, 9), (18, 8), (13, 0)], Mat("cloth", "5c7c9c"), 30, 1.5, smooth=True, puff=0.6)
    p.oval(23, 0, 2.6, 5.5, Mat("glass", "f0c86c"), 32, high=0.3)
    if a.x:
        p.move(40, 12, -0.25)
        p.plate([(-6, -4), (10, -8), (52, -2), (12, 7), (-4, 5)], WHITE, 26, 2)
        p.line([(0, -2), (40, -2)], 0.7, 2)
        p.move()
        p.under = True
        for i in range(14):
            q = on(i * 2.4 + 2.0, 34 + i * 11 % 30, -14, 0)
            shard(p, [on(i + k * 2.1, 11 - (i + k) % 3 * 3, *q) for k in range(3)], i if i % 3 else -1, 1, edge=False)
        for q in ([(-60, -30), (-20, -52)], [(-54, 30), (-22, 48)]):
            p.tube(q, 2, ash, 2, smooth=False)
        p.under = False


@boss("glass/nave", "Lead Saint", 208, DARK, SUN, plan="Figure from a window", outline="A flat stiff saint that climbed out of its window, robe cut into panes, half a halo", uneven="The halo is broken off on the left and the robe hangs open there, empty lead with no glass", stuff="Coloured glass with paint lines, lead cames, solder", who="Held together by the lines. It will not say what the window was of", shows="The panes of its robe light in the pattern the floor will", idle="Light moves through it from no sun",
      walk="It cannot bend. It stands where it was put", wind="Every pane brightens towards white", strike="The floor becomes its window", hurt="A pane drops and there is only lead there", broken="Only lead is left standing, and it still moves", death="It leans, and is against the wall again")
def saint(p, a):
    br = a.w * 0.12
    robe = [([(14, -12), (-10, -20), (-14, -4), (12, -2)], 1), ([(12, -2), (-14, -4), (-12, 12), (14, 11)], 4), ([(-10, -20), (-40, -30), (-42, -8), (-14, -4)], 0), ([(-14, -4), (-42, -8), (-44, 14), (-12, 12)], 2),
            ([(-12, 12), (-44, 14), (-40, 36), (-8, 22)], 1), ([(-42, -8), (-74, -14), (-78, 10), (-44, 14)], 4), ([(-44, 14), (-78, 10), (-72, 36), (-40, 36)], 3), ([(-40, -30), (-70, -40), (-74, -14), (-42, -8)], 5)]
    for i, (q, c) in enumerate(robe):
        if i not in (7, 2) and not (a.x and i % 2):
            shard(p, q, c, 6, (math.sin(i * 1.7) * 0.08 - br, math.cos(i * 2.3) * 0.08), False)
    if a.w or a.s:  # filled with light: all of it gathering, one window of it let go
        for i, (q, c) in enumerate(robe):
            if i not in (7, 2) and (a.w or i % 2):
                m = (sum(v[0] for v in q) / 4, sum(v[1] for v in q) / 4)
                k = 0.55 + a.w * 0.25
                p.plate([(m[0] + (v[0] - m[0]) * k, m[1] + (v[1] - m[1]) * k) for v in q], Lit("fff4dc"), 7, 1)
    for q, _ in robe:
        for u, v in zip(q, q[1:] + q[:1]):
            p.tube([u, v], 1.5, LEAD, 10, smooth=False)
    for q in ([(-50, 18), (-66, 20)], [(-50, 24), (-64, 27)], [(-20, 16), (-34, 20)], [(-48, 0), (-68, -2)]):
        p.line(q, -0.5)
    for i in range(8):  # halo, half of it
        t = -0.9 + i * 0.42
        if i > 1:
            q = [on(t, 15, 20, 0), on(t, 29, 20, 0), on(t + 0.38, 29, 20, 0), on(t + 0.38, 15, 20, 0)]
            shard(p, q, 2 if i % 2 else 5, 12, (0, 0), False)
            p.tube(q[:2], 1.4, LEAD, 15, smooth=False)
            p.tube(q[1:3], 1.4, LEAD, 15, smooth=False)
    p.tube([on(-0.5, 29, 20, 0), on(-0.8, 29, 20, 0), on(-1.0, 33, 20, 0)], 1.3, LEAD, 14)
    for s, h in ((-1, (44 - a.w * 14 + a.s * 6, -14 - a.w * 18)), (1, (46 + a.s * 12 - a.w * 14, 14 + a.w * 18))):
        p.tube([(6, s * 14), (24, s * 28), h], [5, 4, 2.6], WHITE, 18, smooth=False)
        p.tube([(6, s * 14), (24, s * 28)], 1.2, LEAD, 24, smooth=False)
        p.plate([(h[0] - 3, h[1] - 4), (h[0] + 12, h[1] - 3), (h[0] + 14, h[1] + 2), (h[0] - 3, h[1] + 5)], Mat("glass", "f0d8c4"), 20, 1.6)
    p.plate([(12, -9), (26, -10), (34, -4), (34, 5), (26, 11), (12, 10), (7, 0)], Mat("glass", "f0d8c4"), 24, 3)
    for q in ([(7, 0), (34, 0)], [(20, -10), (22, 0), (20, 10)]):
        p.line(q, -0.7)
    p.line([(27, -6), (29, -2)], "2c3450", 2)
    p.line([(27, 7), (29, 3)], "2c3450", 2)


@boss("glass/pools", "The Still Heron", 200, DARK, SUN, plan="Wader and its reflection", outline="One tall bird of milk glass, and beside it the same bird in darker glass a step out of time", uneven="The reflection lies to the right, joined at the foot, turned away by a hand's breadth", stuff="Milk glass and smoke glass, water-thin edges", who="Its reflection moved first", shows="The reflection makes the hop before the bird does", idle="It stands. The other one looks at you",
      walk="They step, one after the other, and share a foot", wind="The reflection crouches", strike="The bird lands where the reflection stood", hurt="Ripples in the wrong one", broken="They change places", death="The reflection stays a while")
def still(p, a):
    dark = Mat("glass", "5c7ca4")

    def bird(m, m2, x, y, t, z, k):
        p.move(x, y, t)
        for s in (-1, 1):
            p.tube([(-14, s * 3), (-40, s * 7), (-58 if s > 0 else -30, s * (6 if s > 0 else 14))], [1.8, 1.5, 1.2], m2, z, smooth=False)
        f = a.w * 0.2 + a.s * 0.6 + k
        for s in (-1, 1):
            p.plate([(12, s * 5), (2, s * (16 + f * 16)), (-20, s * (20 + f * 30)), (-48, s * (13 + f * 30)), (-26, s * 4)], m, z + 2, 2.6, smooth=False, puff=0.2, tip=(0, s * 0.1))
            for v in (0.4, 0.7):
                p.line([(4, s * 7), (-46 + v * 20, s * (14 + v * 6 + f * 26))], -0.35)
        p.plate([(16, -6), (0, -11), (-24, -8), (-50, 0), (-24, 8), (0, 11), (16, 6)], m, z + 5, 5, puff=0.3)
        p.tube([(12, 0), (26, -10), (40, -8), (42, 2)], [6, 4.2, 3.6, 4], m, z + 8, flat=0.8)
        p.plate([(38, -4), (47, -3), (50, 2), (47, 8), (39, 7)], m, z + 11, 2.4)
        p.plate([(48, -1), (80, 4), (48, 6)], m2, z + 10, 1.4)
        p.plate([(42, -4), (28, -7), (20, -3), (38, 0)], m2, z + 14, 1)
        p.lamp(46, 0, 1.4, RAY)
        p.move()

    if a.x:  # the bird is under the water now, and the reflection stands on it
        bird(Mat("glass", "a8b8c4"), Mat("glass", "b08c70"), -4, 24, 0.3 + a.sway(0.25, 0.05), 1, 0.15)
        bird(dark, LEAD, -2, -14, -0.12 + a.sway(0, 0.04), 22, 0.5)
        return
    bird(dark, LEAD, -4 + a.w * 10, 24, 0.3 + a.sway(0.25, 0.05), 1, 0.15)
    bird(Mat("glass", "e8f0f4"), Mat("glass", "f0c08c"), -2, -14, -0.12 + a.sway(0, 0.04), 22, 0)


@boss("glass/glare", "Lens Grinder Vo", 192, DARK, SUN, plan="Snail with a lens", outline="A snail whose shell is a stack of ground lenses, one huge lens held out in front on a jointed arm", uneven="The arm comes from the left and holds the lens off to that side; the shell leans right", stuff="Optical glass, brass rings, wet grey foot, jeweller's rouge", who="Hold still. A little more light", shows="A bright spot crosses the floor to where the beam will be hottest", idle="It breathes on the lens and polishes",
      walk="It slides, leaving a track that shows rainbows", wind="The lens tilts and the spot shrinks", strike="The spot", hurt="A scratch! It stops everything", broken="The big lens cracks and there are five spots", death="It finds the right focus")
def vo(p, a):
    foot, brass = Mat("flesh", "a8a0b8"), Mat("iron", "d8a85c")
    w = a.sway(0, 2)
    p.plate([(44, -9), (20, -17), (-20, -18), (-56, -8), (-74, 0 + w), (-56, 10), (-20, 20), (20, 18), (44, 10), (50, 0)], foot, 1, smooth=True, puff=0.6)
    for i, (x, y, r) in enumerate(((-24, 4, 30), (-22, 7, 24), (-19, 10, 18), (-16, 13, 12))):
        p.oval(x, y, r, r, brass, 8 + i * 6, high=0.3)
        p.oval(x, y, r - 3, r - 3, Mat("glass", ("8cb8d8", "a8d0e4", "c8e4ec", "ecf8fc")[i]), 11 + i * 6, high=0.5)
        p.line([on(-2.4, r * 0.72, x, y), on(-1.9, r * 0.74, x, y), on(-1.4, r * 0.7, x, y)], 0.7, 2 if i < 2 else 1, True)
    for s, l in ((-1, 14), (1, 20)):
        p.tube([(42, s * 5), (54, s * 9), (56 + l * 0.4, s * 12 + w)], [2.8, 2.2, 2], foot, 10)
        p.oval(57 + l * 0.4, s * 12 + w, 3.6, 3.6, foot, 12, high=0.9)
        p.lamp(58.5 + l * 0.4, s * 12 + w, 1.5, Lit("f0c86c"))
    c = (52 + a.s * 6, -42 + a.w * 12)
    p.tube([(16, -12), (22, -40)], [4, 3], brass, 14, smooth=False)
    p.tube([(22, -40), (36 + a.s * 6, -42 + a.w * 12)], [3, 2.6], brass, 15, smooth=False)
    p.oval(22, -40, 4.4, 4.4, LEAD, 19, high=0.6)
    p.oval(c[0], c[1], 21, 21, brass, 18, high=0.2)
    p.oval(c[0], c[1], 17.5, 17.5, Mat("glass", "c8e8f4"), 22, high=0.55)
    p.line([(c[0] - 11, c[1] - 6), (c[0] - 5, c[1] - 11), (c[0] + 3, c[1] - 12)], 0.8, 2, True)
    p.lamp(c[0] + 5, c[1] + 5, 2 + a.w * 4, Lit("fff4c0"))
    if a.x:
        p.tear([(c[0] + 1, c[1] + 2), (c[0] + 26, c[1] - 14), (c[0] + 26, c[1] + 26), (c[0] - 6, c[1] + 26)], 8, 9, 0.5)
        for t in (2.6, 3.6, 4.6):
            p.crack([c, on(t, 9, *c), on(t + 0.25, 18, *c)], -0.8, 2)
        for i, (dx, dy) in enumerate(((-10, -4), (-3, -12), (-8, 7), (12, 15), (18, 5))):
            p.lamp(c[0] + dx, c[1] + dy, 2.8, Lit("fff4c0"))
        p.crack([(-44, -8), (-30, 2), (-34, 18), (-20, 32)], Lit("fff4c0"), 4)
        p.tear([(-60, 14), (-28, 12), (-20, 44), (-60, 44)], -9, 9, -0.35, foot)


@boss("glass/kiln", "The Blowpipe", 248, DARK, SUN, plan="Salamander with a pipe", outline="A thick-tailed salamander with a blowpipe longer than itself and a bubble of soft glass at the end", uneven="Pipe and bubble hang to the right; the left cheek is swollen with breath", stuff="Soot-black skin with orange belly slits, iron pipe, glass still soft", who="It breathes out and something is made. It never keeps any", shows="The bubble swells to the size of the blast, then goes",
      idle="It turns the pipe so nothing sags", walk="It follows the pipe", wind="The cheek fills, the bubble grows", strike="The bubble bursts", hurt="It coughs a bead of glass", broken="It drops the pipe and breathes straight at you", death="It cools into a very fine ornament")
def blowpipe(p, a):
    skin, belly = Mat("hide", "5c5468", "3c3850", 0.3), Lit("ff9c50")
    w = a.sway(0, 5)
    for x, s, i in ((18, -1, 0), (18, 1, 0.5), (-22, -1, 0.5), (-22, 1, 0)):
        e = leg(p, (x, s * 10), s * (1.0 if x > 0 else 2.0) + a.sway(i, 0.2), 15, 13, -s * 0.7, 4.6, skin, taper=0.6)
        claws(p, e, s * 0.3, 4, 7, 1.6, skin, 0.4)
    p.tube([(-78, -30 + w), (-66, -10 + w), (-46, 0), (-22, 0), (4, 0), (24, 0)], [2, 8, 12, 14, 15, 11], skin, 3)
    for i in range(5):
        x = -36 + i * 13
        p.line([(x, -11), (x + 3, -6)], belly, 2)
        p.line([(x, 11), (x + 3, 6)], belly, 2)
    for i in range(7):
        p.oval(-56 + i * 12, (-5 + w) * max(0, 1 - i * 0.4), 3, 2, Mat("hide", "e8a45c"), None, high=0.4)
    p.plate([(18, -10), (34, -14), (46, -8), (50, 1), (46, 9), (34, 12), (18, 10)], skin, 12, smooth=True, puff=0.8)
    p.oval(34, -12, 8 + a.w * 4, 7 + a.w * 4, Mat("hide", "e8a45c"), 14, high=0.9)
    for y in (-6, 8):
        p.oval(38, y, 4, 4, skin, 24, high=1)
        p.lamp(39.5, y, 1.6, Lit("fff0b0"))
    if a.x:  # nothing between you and it
        p.pit([(44, -5), (54, -4), (54, 6), (44, 7)])
        p.plate([(48, -4), (66, -12), (88, -22), (82, -8), (96, 0), (84, 10), (92, 22), (66, 14), (48, 6)], belly, 20, smooth=True, puff=0.3)
        p.plate([(52, -2), (70, -6), (80, 1), (70, 8), (52, 4)], Lit("fff0b0"), 24, smooth=True, puff=0.3)
        p.move(20, 52, 0.5)
        p.tube([(-26, 0), (24, 0)], 2, Mat("iron", "a0a4b4"), 1, smooth=False)
        for k in range(5):
            shard(p, [on(k * 1.2, 5, 36, 0), on(k * 1.2 + 0.3, 14, 36, 0), on(k * 1.2 + 0.7, 6, 36, 0)], 5, 1, edge=False)
        p.move()
        return
    t = 0.42
    p.move(46, 3, t)
    p.tube([(-6, 0), (38, 0)], 2, Mat("iron", "a0a4b4"), 20, smooth=False)
    r = 14 + a.w * 7 + a.sway(0.2, 1)
    if a.s:
        for k in range(8):
            shard(p, [on(k * T / 8, 14, 52, 0), on(k * T / 8 + 0.2, 28, 52, 0), on(k * T / 8 + 0.4, 15, 52, 0)], (5, 2)[k % 2], 18, edge=False)
    else:
        p.plate([(34, -3), (44, -r * 0.8), (52 + r * 0.4, -r), (50 + r * 1.3, -r * 0.3), (52 + r * 1.2, r * 0.6), (50, r * 1.05), (40, r * 0.6), (34, 3)], G[5], 18, smooth=True, puff=1.0)
        p.lamp(42, 1, 4, belly)
        p.line([(48, -r * 0.62), (56, -r * 0.7)], 0.8, 2)
    p.move()


@boss("glass/rose", "The Pale Verger", 192, DARK, SUN, plan="Sweeper", outline="A bowed figure in white with a broom that is wider than a door, a trail of coloured shards behind it", uneven="Broom on the right; a dustpan tied to the left hip, full of colours", stuff="Bleached linen, birch twigs, floor dust that sparkles", who="It sweeps up what the Window drops, and puts it back in the wrong place", shows="The broom is drawn back along the wall it will push", idle="Swish", walk="Swish, step", wind="The broom goes back",
      strike="A wall of glass, waist high", hurt="It has to start this part again", broken="The broom loses its head and it uses the handle", death="It has finished the floor")
def verger(p, a):
    linen, twig = Mat("cloth", "e8e4ec", "b8b4cc", 0.2), Mat("fur", "b88458")
    for i in range(12):
        x, y = -40 - (i * 29 % 48), -20 + (i * 17 % 44)
        r = 3 + i % 3 * 1.6
        shard(p, [on(i + k * 2.1, r * (1 if k else 1.6), x, y) for k in range(3)], i, 1, edge=False)
    p.plate([(16, -10), (0, -18), (-24, -20), (-46, -14 + a.sway(0, 2)), (-40, 0), (-48, 14 + a.sway(0.3, 2)), (-22, 20), (0, 18), (16, 10)], linen, 3, smooth=True, puff=0.7)
    p.tube([(-14, -18), (-14, 18)], 2, Mat("hide", "8c6c5c"), None, round_=0.4)
    p.plate([(-24, -30), (0, -32), (2, -18), (-24, -16)], LEAD, 8, 2)
    for i, (x, y) in enumerate(((-18, -25), (-10, -27), (-4, -23), (-14, -21))):
        shard(p, [on(i + k * 2.1, 4.4, x, y) for k in range(3)], i + 1, 12, edge=False)
    d = a.s * 16 - a.w * 18
    p.tube([(-26 + d, 34), (38 + d, 22)], 2, Mat("wood", "a87c50"), 18, smooth=False)
    p.tube([(2, 14), (18, 28), (22 + d, 24)], [6, 5, 3], linen, 16)
    p.tube([(2, -14), (24, -12), (30 + d, 20)], [6, 5, 3], linen, 14)
    for k in ((22 + d, 25), (32 + d, 23)):
        p.oval(k[0], k[1], 4, 4, Mat("plain", "d8c4bc"), 24, high=0.8)
    if not a.x:
        p.move(38 + d, 22, -0.18)
        p.plate([(-3, -26), (6, -28), (6, 28), (-3, 26)], Mat("wood", "8c5c3c"), 18, 2)
        for i in range(15):
            y = -27 + i * 3.8
            p.tube([(4, y), (22 + (i * 5 % 4) * 1.4, y * 1.14)], [2.6, 1.4], twig, 15, smooth=False)
    p.move()
    if a.x:  # the head lies behind, the handle has a splintered end
        p.plate([(36, 19), (60, 14), (50, 19), (64, 20), (38, 25)], Mat("wood", "a87c50"), 18, 1.4)
        p.move(-56, 44, 1.2)
        p.plate([(-3, -26), (6, -28), (6, 28), (-3, 26)], Mat("wood", "8c5c3c"), 18, 2)
        for i in range(15):
            y = -27 + i * 3.8
            p.tube([(4, y), (20 + (i * 5 % 4) * 1.4, y * 1.1)], [2.6, 1.4], twig, 15, smooth=False)
        p.move()
    p.oval(12, 0, 10, 10, linen, 22, high=0.85)
    p.plate([(14, -8), (22, -5), (23, 0), (22, 5), (14, 8), (17, 0)], linen, 28, 1.5, smooth=True, puff=0.4)
    p.pit([(18, -4), (23, -2), (23, 3), (18, 5)], True)
    p.lamp(21, 0.5, 1.3, Lit("f8b0c8"))


@boss("window", "The Rose Window", 288, DARK, SUN, plan="Window worn as a tail", outline="A thin lead bird with a broken rose window fanned behind it, half the petals gone", uneven="The fan is whole on the left, down to bare lead on the right; it carries one missing piece in its beak", stuff="Every colour of old glass, lead worn bright, stone tracery still clinging to the rim", who="It fell four hundred metres and is still falling, in its opinion", shows="Panes light one after another; that is where the petals of light will open",
      idle="It turns the fan and the colours cross the floor", walk="It walks as if on tiles it might crack", wind="The fan closes to a blade", strike="It opens, and every pane is a beam", hurt="A pane goes dark for good", broken="Phase two: the fan breaks loose and stands up on its own, whole again, turning. Phase three: there is nothing but the lead bird, and the light comes from inside it", death="It fits the last piece")
def window(p, a):
    stone = Mat("stone", "a8a4b4")
    c = (-14, 0)
    fold = 1 - a.w * 0.6
    n = 11
    rings = [(18, 44), (47, 78), (81, 112)]
    for i in range(n):
        t0 = math.pi + (-1.55 + i * 3.1 / n) * fold
        t1 = math.pi + (-1.55 + (i + 1) * 3.1 / n - 0.025) * fold
        for j, (r0, r1) in enumerate(rings):
            gone = (i > 0 and False) or (i <= 4 and (i * 3 + j * 2) % 5 < (3 if i < 3 else 1)) or (a.x and (i + j) % 2)
            tm, bulge = (t0 + t1) / 2, 7 if j == 2 else 4
            q = [on(t0, r0, *c), on(t0, r1, *c), on(tm, r1 + bulge, *c), on(t1, r1, *c), on(t1, r0, *c)]
            if not gone:
                p.plate(q, G[(i * 2 + j * 3 + (i * j) % 2) % 6], 5, 1.8, tip=(math.sin(i * 2 + j) * 0.09, math.cos(i * 3 + j) * 0.09))
                if j:
                    m = on(tm, (r0 + r1) / 2, *c)
                    p.oval(m[0], m[1], 6 if j == 2 else 5, 5, G[(i + j * 2 + 3) % 6], None, a=tm, high=0.3)
            for u, v in zip(q, q[1:]):
                p.tube([u, v], 1.5, LEAD, 9, smooth=False)
        if i >= 5:
            p.plate([on(t0, 117, *c), on(t0, 124, *c), on(t1, 124, *c), on(t1, 117, *c)], stone, 7, 2)
    for j in (0, 1):
        r = rings[j][1] + 1.5
        p.tube([on(math.pi + (-1.55 + k * 3.1 / 22) * fold, r, *c) for k in range(23)], 1.7, LEAD, 10)
    # the bird: lead rods and little glass
    d = a.s * 10 - a.w * 8
    for s, i in ((-1, 0), (1, 0.5)):
        k = (-6 + a.sway(i, 7), s * 30)
        p.tube([(-8, s * 8), k, (16 + a.sway(i, 7), s * 36)], [3.4, 2.4, 2], LEAD, 12, smooth=False)
        claws(p, (16 + a.sway(i, 7), s * 36), 0.0, 3, 14, 1.5, LEAD, 0.45)
    p.plate([(22, -7), (6, -15), (-16, -13), (-30, 0), (-16, 13), (6, 15), (22, 7)], LEAD, 16, 6, puff=0.4)
    for i, q in enumerate(([(16, -5), (4, -11), (2, -1), (14, -1)], [(2, -11), (-14, -9), (-12, -1), (0, -1)], [(14, 1), (2, 1), (4, 11), (16, 5)], [(0, 1), (-12, 1), (-14, 9), (2, 11)])):
        p.plate(q, G[(4, 1, 0, 2)[i]], None, 1.6)
    p.tube([(18, 0), (36 + d * 0.5, -14), (54 + d, -10), (60 + d, 4)], [6.5, 4.6, 4, 4.6], LEAD, 24)
    for i, q in enumerate(((28 + d * 0.3, -8), (40 + d * 0.6, -13), (51 + d, -11))):
        p.oval(q[0], q[1], 3.4, 2.4, G[i * 2], None, high=0.4)
    p.plate([(54 + d, -3), (66 + d, -2), (72 + d, 6), (66 + d, 14), (55 + d, 13), (51 + d, 5)], LEAD, 30, 3, smooth=True, puff=0.6)
    p.plate([(68 + d, 1), (88 + d, 9), (68 + d, 11)], Mat("glass", "f0c86c"), 30, 1.6)
    p.plate([(84 + d, 3), (98 + d, 4), (100 + d, 16), (86 + d, 17), (80 + d, 10)], G[0], 34, 2)
    for i in range(4):  # crest
        t = math.pi + 0.5 - i * 0.42
        q = on(t, 20 + i % 2 * 5, 56 + d, 2)
        p.tube([(56 + d, 2), q], [1.8, 1], LEAD, 34, smooth=False)
        p.oval(q[0], q[1], 3.4, 3.4, G[(i * 2 + 1) % 6], 35, high=0.6)
    p.lamp(64 + d, 2, 1.8, RAY)
    p.lamp(63 + d, 9, 1.4, RAY)
