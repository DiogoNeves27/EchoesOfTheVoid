from ink import *
from roster import boss

DARK, SUN = "100e26", "eaf2ff"
COAT = Mat("cloth", "4a4668")
LACQ = Mat("chitin", "34304c")
STEEL = Mat("iron", "7e8aa8", "8a5a44", 0.22, 6)
PINK, CYAN_, WARM = Lit("ff6cc4"), Lit("58e8f0"), Lit("ffc860")


@boss("city/boulevard", "Lanternjack", 200, DARK, SUN, plan="Tall man with a bundle", outline="A long coat bent under a sheaf of street lamps that stick out behind like straws",
      uneven="The sheaf lies across the left shoulder; one lamp is still lit and hangs over the right", stuff="Rain-black coat, cast-iron posts, broken glass", who="It has been switching them off one by one, and it is not finished",
      shows="Its zigzag follows the row of posts it means to plant; each lands where a lamp will burst", idle="It cups the lit lamp and looks at it", walk="Long quiet steps round the edge of the light", wind="It pulls a post from the sheaf", strike="The post is driven in and the glass goes",
      hurt="The lamp swings and its shadow swings with it", broken="It smashes the last lamp: only the row of fuses shows where it is", death="Every lamp in the bundle comes on")
def lanternjack(p, a):
    post = Mat("iron", "5e6c78", "3c4a50", 0.3)
    for i, s in ((0, -1), (0.5, 1)):
        p.oval(2 + a.sway(i, 9), s * 7, 9, 4.6, LACQ, 1)
    p.plate([(-30, -8), (-12, -13), (8, -15), (16, -4), (14, 9), (2, 15), (-18, 12), (-34, 14 + a.sway(0, 2)), (-26, 4), (-38, 0)], COAT, 3, smooth=True, puff=0.7)
    p.move(-4, -10, 0.34 + a.sway(0, 0.03))
    for i, (y, x0, x1) in enumerate(((-10, -66, 30), (-4, -78, 24), (2, -60, 36), (7, -72, 20), (-1, -50, 32))):
        p.tube([(x0, y + (i - 2) * 2), (x1, y * 0.5)], [2.2, 1.8], post, 14 + i, smooth=False)
        p.plate([(x0 - 9, y + (i - 2) * 2 - 5), (x0 + 1, y + (i - 2) * 2 - 6), (x0 + 1, y + (i - 2) * 2 + 6), (x0 - 9, y + (i - 2) * 2 + 5)], Mat("glass", "6a7484"), 18 + i, 1.6)
        p.seam([(x0 - 8, y + (i - 2) * 2), (x0, y + (i - 2) * 2)])
    p.tube([(-22, -11), (-20, 11)], 3, Mat("hide", "7a5438"), 24)
    p.move()
    p.tube([(4, -12), (18, -18), (16, -6)], [6, 5, 3], COAT, 22)
    h = (30 + a.s * 16, 20)
    p.tube([(4, 12), (18, 24), h], [6, 5, 3], COAT, 8)
    p.tube([h, on(-0.3 - a.w * 0.8, 24, *h)], 1.6, post, 12, smooth=False)
    q = on(-0.3 - a.w * 0.8, 26, *h)
    p.plate([(q[0] - 6, q[1] - 6), (q[0] + 7, q[1] - 5), (q[0] + 8, q[1] + 5), (q[0] - 6, q[1] + 6)], post, 13, 1.6)
    if a.x:
        p.pit([(q[0] - 3, q[1] - 4), (q[0] + 5, q[1] - 3), (q[0] + 4, q[1] + 4), (q[0] - 4, q[1] + 3)])
    else:
        p.lamp(q[0] + 1, q[1], 3.6, WARM)
    p.plate([(0, -8), (14, -8), (22, 0), (15, 8), (1, 8)], LACQ, 24, 2, smooth=True)
    p.plate([(2, -5), (11, -5), (13, 0), (10, 5), (2, 5)], LACQ, 30, 1.6)
    p.line([(1, -4), (1, 4)], "ff6cc4")
    if a.x:
        p.move(-4, -10, 0.34)
        p.tear([(-90, -30), (-44, -30), (-40, 30), (-90, 30)], -1, 22, 0.55)
        p.tear([(20, -14), (44, -14), (44, 14), (20, 14)], 8, -14, -0.8)
        p.move()
        for i in range(6):  # the fuses down its back are all that is lit
            p.lamp(-24 + i * 5, 7, 1.2, Lit("ff6cc4"))
        for i, (dx, dy) in enumerate(((10, 3), (14, -5), (6, 11), (15, 8), (2, -11))):
            p.plate([on(i + k * 2.1, 3.4, q[0] + dx, q[1] + dy) for k in range(3)], Mat("glass", "8494a4"), 1, 0.8)


@boss("city/curfew", "Sergeant Klaxon", 160, DARK, SUN, plan="Enforcer with a horn for a shoulder", outline="A riot suit with one shoulder replaced by a loudspeaker as wide as a door", uneven="Left shoulder: the horn. Right arm: a long shock baton",
      stuff="Navy armour plate, grey horn enamel, rubber, one red-white band", who="You are out after hours. It has been after hours for eighty years", shows="The horn turns first and the cone of noise follows it", idle="Static, then half a sentence", walk="A patrol step, always the same length",
      wind="The horn winds up; the diaphragm bulges", strike="A blast you can see bend the rain", hurt="The horn squeals", broken="The recording jams and every order comes at once", death="It says good night")
def klaxon(p, a):
    armour, horn, rubber = Mat("iron", "566c98"), Mat("iron", "c4ccd8", "8a5a44", 0.2, 5), Mat("plain", "2c2c3c")
    for i, s in ((0, -1), (0.5, 1)):
        p.plate([(-6 + a.sway(i, 7), s * 6), (14 + a.sway(i, 7), s * 5), (16 + a.sway(i, 7), s * 15), (-6 + a.sway(i, 7), s * 16)], rubber, 1, 2)
    p.plate([(-20, -16), (4, -20), (16, -12), (16, 14), (4, 22), (-20, 17), (-25, 0)], armour, 4, 4, puff=0.3)
    p.seam([(-20, 0), (2, 0)])
    p.plate([(-24, -8), (-14, -9), (-14, 9), (-24, 8)], rubber, None, 2)
    for y in (-4, 0, 4):
        p.line([(-22, y), (-16, y)], 0.4)
    p.move(0, -20, -0.35 + a.w * 0.25)
    p.tube([(-22, 0), (-4, 0)], [6, 7], armour, 14, smooth=False)
    p.plate([(-8, -8), (6, -11), (22, -23), (32, -28), (36, -24), (36, 24), (32, 27), (22, 21), (6, 11), (-8, 8)], horn, 14, puff=0.6)
    for x, w in ((4, 10), (18, 19)):
        p.seam([(x, -w), (x + 3, 0), (x, w)], True)
    p.plate([(33, -24), (37 + a.w * 4, -14), (38 + a.w * 6, 0), (37 + a.w * 4, 14), (33, 24)], rubber, 24, 2)
    p.line([(35, -9), (36, 9)], CYAN_ if a.w or a.s else 0.3)
    p.move()
    b = 0.35 + a.w * 0.9 - a.s * 0.9
    p.tube([(4, 17), (14, 28), (28, 25)], [8, 7, 5], armour, 8)
    p.oval(3, 19, 9, 8, armour, 12, high=0.6)
    p.tube([on(b, -6, 30, 25), on(b, 12, 30, 25)], 2.6, rubber, 14, smooth=False)
    p.tube([on(b, 12, 30, 25), on(b, 38, 30, 25)], 2.8, STEEL, 14, smooth=False)
    p.line([on(b, 16, 30, 25), on(b, 36, 30, 25)], CYAN_)
    p.oval(8, 4, 9, 8.5, armour, 20, high=0.9)
    p.tube([(1, 4), (15, 4)], 2, Mat("iron", "d8dce8"), None)
    p.line([(14, 0), (15, 8)], PINK)
    if a.x:
        p.move(0, -20, -0.35)
        p.tear([(12, -34), (44, -34), (44, 0), (28, -3), (14, 1)], 5, -13, -0.4)
        p.crack([(37, 6), (22, 3), (8, 6), (-6, 1)], CYAN_)
        p.crack([(20, 20), (16, 10), (20, 2)], CYAN_)
        p.move()
        p.line([(-20, 4), (-8, 8), (0, 5), (12, 11)], PINK, 2)


@boss("city/market", "Madam Tally", 172, DARK, SUN, plan="Stallkeeper with a balance", outline="A wide seated shape in rugs, a balance beam across the shoulders with two pans that never hang level",
      uneven="The left pan is small, high and full of light coin; the right pan is a crate of iron weights", stuff="Brocade, brass, lacquered baskets, fingerless gloves", who="She has weighed you already and knows what you would fetch", shows="The beam tips toward the side the next fan of coins will come from", idle="She adds one coin and takes one away",
      walk="The whole stall shuffles; nobody has seen feet", wind="She lifts one pan", strike="The pan drops and the other flings its coins", hurt="She writes it on your bill", broken="The beam snaps and she throws the weights by hand", death="The scales balance")
def tally(p, a):
    broc, brass, red = Mat("cloth", "a86a48", "d8b060", 0.24, 3), Mat("iron", "d8a848"), Mat("cloth", "7c3450")
    t = 0.24 + a.sway(0, 0.04) - a.w * 0.45 + a.s * 0.4
    p.plate([(-28, -18), (-12, -28), (12, -26), (26, -10), (26, 14), (10, 27), (-14, 28), (-30, 14)], red, 1, smooth=True, puff=0.4)
    for i in range(9):
        q = on(1.0 + i * 0.6, 27, -2, 0)
        p.oval(q[0], q[1], 3.4, 2.6, broc, 2, a=1.0 + i * 0.6)
    p.plate([(-20, -13), (-4, -20), (12, -17), (18, 0), (11, 18), (-6, 20), (-22, 11)], broc, 6, smooth=True, puff=0.7)
    p.move(0, 0, t)
    p.tube([(-2, -52), (4, 0), (-2, 46)], [1.8, 3.4, 2], brass, 18)
    p.move()
    l, r = on(t, 0, *(lambda c, s: (-2 * c + 52 * s, -2 * s - 52 * c))(math.cos(t), math.sin(t))), on(t, 0, *(lambda c, s: (-2 * c - 46 * s, -2 * s + 46 * c))(math.cos(t), math.sin(t)))
    for (x, y), n, big in ((l, 5, 0), (r, 3, 1)):
        x += 6
        for b in (-0.6, 1.3, 3.2):
            p.line([(x, y), on(b, 12, x, y)], 0.3)
        if big:
            p.plate([(x - 15, y - 13), (x + 15, y - 13), (x + 14, y + 14), (x - 14, y + 14)], Mat("wood", "7a5438"), 10, 2.4)
            for i, (dx, dy) in enumerate(((-6, -5), (6, -4), (-4, 6), (7, 7))):
                p.oval(x + dx, y + dy, 5, 5, Mat("iron", "5c6478"), 14 + i, high=0.8)
        else:
            p.oval(x, y, 13, 12, brass, 10, high=0.2)
            p.oval(x, y, 9.5, 9, Mat("iron", "8a6428"), 11, high=0.1)
            for i in range(6):
                p.oval(x + math.cos(i * 1.7) * 5, y + math.sin(i * 1.7) * 5, 2.4, 2.4, Mat("iron", "ffd868"), 14, high=0.3)
    for s in (-1, 1):
        p.tube([(4, s * 14), (18, s * 20), (24, s * 12)], [7, 6, 3.4], broc, 12)
        hand(p, (24, s * 12), -s * 0.5, 7, Mat("hide", "c89878"), 4, 0.25, 1)
    p.oval(6, 0, 10, 10, red, 24, high=0.7)
    p.oval(0, -4, 6, 6, Mat("fur", "2c2438"), None, high=0.9)
    p.tube([(-4, -12), (3, 5)], 1.1, brass, 36, smooth=False)
    p.pit([(12, -4), (16, -3), (16, 3), (12, 4)], True)
    p.lamp(14, -1.6, 1.1, CYAN_)
    p.lamp(14, 2.4, 1.1, CYAN_)
    if a.x:
        p.move(0, 0, t)
        p.tear([(-30, -72), (34, -72), (34, -29), (-30, -29)], -26, 6, 0.8)
        p.tear([(-24, 28), (34, 28), (34, 72), (-24, 72)], -20, 0, -0.6)
        p.move()
        for y, r in ((-14, 6.5), (13, 7.5)):
            p.oval(33, y, r, r, Mat("iron", "5c6478"), 26, high=0.8)
            p.tube([(33, y - 2), (33, y + 2)], 1.3, brass, 34)


@boss("city/overgrown", "Gardener Unit 9", 204, DARK, SUN, plan="Wheeled machine with a garden on it", outline="A tidy square chassis with a wild hedge bursting out of one side and a pruning arm on the other", uneven="Left: overgrown, a small tree through the frame. Right: bare metal and the shear arm",
      stuff="White municipal enamel, wet leaves, rubber tyres, a fig tree", who="Its last order was to keep things tidy. The garden on its back is the one thing it cannot reach", shows="The shears open toward the lane it will cut; roots come up where it has watered", idle="It tries to reach the leaf on its own back", walk="It rolls sideways in straight mown lines", wind="The shears open and the blade spins up",
      strike="One clean cut from side to side", hurt="Leaves fly and it stops to sweep them", broken="The tree breaks the chassis in two and both halves garden", death="It parks itself, and the plant puts out a flower")
def gardener(p, a):
    white, tyre = Mat("iron", "cfd8d0", "6a8a5c", 0.28, 6), Mat("chitin", "2c2e38")
    leaf, bark = Mat("moss", "5e9a4c", "8cc060", 0.36, 4), Mat("wood", "6c4c38")
    for x in (-24, 0, 22):
        for s in (-1, 1):
            p.plate([(x - 8, s * 17), (x + 8, s * 17), (x + 8, s * 27), (x - 8, s * 27)], tyre, 1, 2.5)
    p.plate([(-34, -20), (26, -20), (34, -12), (34, 14), (26, 20), (-34, 20)], white, 4, 3)
    p.seam([(-34, 6), (32, 6)])
    p.rivets([(x, 16) for x in (-28, -14, 0, 14, 26)])
    p.plate([(-28, 9), (-10, 9), (-10, 15), (-28, 15)], tyre, None, 1)
    for x in (-25, -20, -15):
        p.line([(x, 10), (x, 14)], 0.4)
    p.plate([(-30, -18), (4, -19), (6, -2), (-30, 0)], Mat("moss", "5a4434"), 9, 2)
    for i, (x, y, r) in enumerate(((-34, -26, 12), (-20, -34, 14), (-4, -30, 12), (-26, -12, 13), (8, -22, 9), (-12, -16, 14), (-40, -12, 8), (-14, -46, 9), (2, -42, 7))):
        d = a.sway(i * 0.17, 1.2)
        p.plate([on(k * T / 9 + i, r * (1 if k % 2 else 0.74), x + d, y) for k in range(9)], leaf, 12 + (i * 5) % 9, smooth=True, puff=0.6)
    p.tube([(-10, -10), (-22, -28), (-30, -48)], [3, 2.4, 1.4], bark, 24)
    for x, y in ((-20, -40), (-2, -34), (-32, -20)):
        p.lamp(x, y, 1.6, Lit("ffb0d8"))
    k = (30, 30)
    p.tube([(16, 14), k], [5, 4], STEEL, 10, smooth=False)
    g = 0.14 + a.w * 0.5 - a.s * 0.12
    e = (48, 18)
    p.tube([k, e], [4, 3.4], STEEL, 12, smooth=False)
    for s in (-1, 1):
        p.move(e[0], e[1], s * g)
        p.plate([(-4, -s * 2), (10, s * 5), (30, s * 4), (40, 0), (12, -s * 1)], Mat("iron", "e0e8f0"), 16 + s, 1.5)
    p.move()
    p.oval(e[0], e[1], 4, 4, STEEL, 20)
    p.plate([(18, -9), (36, -8), (42, -2), (42, 5), (34, 10), (18, 9)], white, 12, 3)
    p.pit([(36, -5), (41, -2), (41, 4), (36, 6)])
    p.lamp(38, 0, 2, Lit("c8f070"))
    if a.x:
        p.tear([(-60, -70), (-4, -70), (0, -30), (-6, 0), (0, 34), (-60, 34)], -22, 8, -0.34)
        p.under = True
        for y, y2 in ((-14, -6), (-4, 4), (8, 14)):  # only roots still hold it together
            p.tube([(4, y), (-14, y2 + 3), (-34, y2)], [3, 2.2, 2.4], bark, 3)
        p.under = False


@boss("city/interchange", "Express 404", 224, DARK, SUN, plan="Articulated tram", outline="Three carriages bending round a corner that is not there, the last one derailed", uneven="Doors on the right hang open; the rear car has slewed out to the left; one pantograph is up",
      stuff="Teal and cream livery under graffiti, glass, brake dust", who="It does not stop here. It does not stop anywhere", shows="Lights run down the lane it will come through, then the bell, then the tram", idle="Doors open, doors close", walk="It passes through; it never turns round, it comes from the other side",
      wind="The headlamp fills the lane", strike="The whole length goes by", hurt="A window crazes", broken="The cars uncouple and pass separately, at three speeds", death="It pulls in, at last, exactly on time")
def express(p, a):
    teal, cream, dark = Mat("iron", "3a9aa8", "b04c80", 0.2, 5), Mat("iron", "d8d8cc", "7c8490", 0.2), Mat("iron", "3c4054")
    w = a.sway(0, 2)
    k = 1 - a.s  # gathering, it folds up; striking, it is one straight line
    cars = [(48 - a.w * 14 + a.s * 12, 2 + a.w * 12, a.w * -0.25), (-4 + a.s * 4 - a.w * 2, (-3 - w) * k - a.w * 14, 0.18 * k + a.w * 0.5), (-54 - a.s * 4 + a.w * 8, (-24 - w * 2) * k - a.w * 28, 0.62 * k + a.w * 0.5)]
    if a.x:
        cars = [(58, 12, 0.12), (-6, -34, -0.3), (-56, 30, 0.5)]
    for i, (x, y, t) in enumerate(cars[::-1]):
        i = 2 - i
        p.move(x, y, t)
        if i:
            p.tube([(22, 0), (32 - a.x * 4, a.x * 5)], 6 - a.x * 3, dark, 1, smooth=False)
        for k in (-14, 14):
            p.plate([(k - 7, -16), (k + 7, -16), (k + 7, 16), (k - 7, 16)], dark, 1, 2)
        front = [(-24, -13), (20, -13), (32, -9), (36, 0), (32, 9), (20, 13), (-24, 13)] if i == 0 else [(-24, -13), (24, -13), (24, 13), (-24, 13)]
        p.plate(front, teal, 6, 3.4)
        p.plate([(-20, -6), (18, -6), (18, 6), (-20, 6)], cream, 10, 2)
        for x2 in (-12, 0, 12):
            p.seam([(x2, -12), (x2, -7)])
            p.seam([(x2, 7), (x2, 12)])
        for x2 in (-17, -6, 5, 15):
            p.line([(x2, -10), (x2 + 5, -10)], WARM if (x2 + i * 3) % 4 else -0.5, 2)
            p.line([(x2, 10), (x2 + 5, 10)], WARM if (x2 + i) % 3 else -0.5, 2)
        p.plate([(-3, 13), (6, 13), (8, 20), (-1, 20)], teal, 5, 1.4)  # an open door
        if i == 1:
            p.tube([(-14, -4), (0, -16), (14, -4)], 1.3, dark, 18, smooth=False)
            p.tube([(-8, -17), (8, -17)], 1.6, Mat("iron", "d0a050"), 20, smooth=False)
        if i == 0:
            p.plate([(22, -9), (29, -7), (32, 0), (29, 7), (22, 9)], Mat("glass", "2c3c54"), 12, 1.5)
            for y in (-5, 5):
                p.lamp(33 - a.w * 2, y, 2 + a.w * 2, WARM)
            p.plate([(33, -13), (44 + a.s * 3, 0), (33, 13), (37, 0)], dark, 4, 1.6)
        p.move()


@boss("city/precinct", "Warden Thirteen", 164, DARK, SUN, plan="Patchwork officer", outline="A broad figure built of twelve breastplates, a tower shield before it and three barrels over one shoulder", uneven="Left: shield. Right: the triple launcher, longer than the arm that carries it",
      stuff="Twelve shades of the same blue plate, each with its badge filed off", who="Twelve others wore that badge. It wears what is left of them", shows="Each barrel that turns marks one bar of the cage it will close", idle="It straightens a badge that is not its own", walk="Behind the shield, one pace at a time", wind="The barrels turn and lock",
      strike="Three shots laid as a net", hurt="A plate falls; the one under it is already dented", broken="It drops the shield and fires from every plate", death="Thirteen badges on the floor")
def thirteen(p, a):
    blues = [Mat("iron", h, "7c5444", 0.16, 5, i) for i, h in enumerate(("5a6ca0", "6c84b0", "485888", "7890b4", "52709c"))]
    for i, s in ((0, -1), (0.5, 1)):
        p.plate([(-8 + a.sway(i, 6), s * 5), (14 + a.sway(i, 6), s * 6), (15 + a.sway(i, 6), s * 17), (-8 + a.sway(i, 6), s * 17)], blues[2], 1, 2.5)
    p.plate([(-26, -20), (10, -24), (20, -10), (20, 14), (10, 26), (-24, 22)], LACQ, 3, 3)
    for i, (x, y) in enumerate(((-22, -14), (-20, 0), (-21, 13), (-8, -20), (-9, -6), (-7, 8), (-8, 20), (5, -17), (6, -4), (4, 16))):
        p.move(x, y, math.sin(i * 2.4) * 0.3)
        p.plate([(-8, -8), (7, -7), (9, 0), (7, 7), (-8, 8)], blues[i % 5], 6 + i * 0.8, 2.4)
        p.lamp(1, 0, 1.2, PINK) if i == 4 else p.rivets([(1, 0)], 0.5)
    p.move(0, 0, 0)
    p.tube([(6, 18), (12, 30), (22, 28)], [7, 6, 4], blues[0], 12)
    for i, y in enumerate((20, 28, 36)):
        l = 40 + (4 if i == 1 else 0) - a.s * 8
        p.tube([(-14, y - 1), (l, y)], [4.6, 3.8], STEEL, 17 + i, smooth=False)
        p.pit([(l - 2, y - 2), (l + 5, y - 2), (l + 5, y + 2), (l - 2, y + 2)])
        p.line([(l - 9, y - 3), (l - 9, y + 3)], PINK if a.w else -0.3)
    p.plate([(-8, 15), (4, 15), (4, 41), (-8, 41)], blues[3], 26, 2)
    x = 30 + a.w * -4
    p.tube([(6, -18), (20, -26), (x, -20)], [7, 6, 4], blues[1], 12)
    p.plate([(x, -44), (x + 9, -40), (x + 12, -20), (x + 9, 2), (x, 8), (x - 3, -18)], Mat("glass", "8ab0c4"), 16, 3)
    p.line([(x + 2, -36), (x + 5, -18), (x + 2, 0)], 0.3)
    p.plate([(x - 1, -24), (x + 11, -24), (x + 11, -14), (x - 1, -14)], blues[2], 20, 1.5)
    p.oval(8, 1, 9, 9, blues[1], 24, high=0.9)
    p.plate([(10, -6), (18, -5), (18, 6), (10, 8)], LACQ, 30, 1.5)
    p.line([(16, -4), (16, 5)], PINK)
    if a.x:
        p.shift(12, -14)
        p.tear([(28, -48), (44, -48), (44, -27), (26, -28)], 2, -3, 0.9)
        p.shift()
        p.tear([(26, -48), (46, -48), (46, 11), (31, 11), (33, -14)], 14, -10, 0.9)
        for i, (x, y) in enumerate(((-22, -14), (-20, 0), (-21, 13), (-8, -20), (-9, -6), (-7, 8), (5, -17))):
            p.move(x, y, 0)
            p.pit([(-5, -5), (5, -5), (5, 5), (-5, 5)])
            p.lamp(0, 0, 2.6, PINK)
            p.move()


@boss("city/court", "The Bailiff", 168, DARK, SUN, plan="Robed man on a chain", outline="A tall narrow gown leaning against the weight of a block it drags by a chain", uneven="Everything pulls to the right, where the chain goes; the left hand holds up a writ", stuff="Aubergine gown, cold chain, a block of black stone with a ring in it",
      who="All rise. It has never once sat down", shows="The chain goes taut in the direction it will pull you", idle="It clears its throat", walk="Step, drag, step, drag", wind="The chain is gathered in loops", strike="The block swings the whole way round", hurt="Order is called", broken="The chain breaks into four lengths and each finds its own weight", death="It sits")
def bailiff(p, a):
    gown, trim, stone, link = Mat("cloth", "6c4a80"), Mat("cloth", "c8bcd8"), Mat("stone", "4c4a5c"), Mat("iron", "b4b8c4")
    b = 1.9 - a.w * 0.5 - a.s * 1.4
    q = on(b, 54, 4, 6)
    if not a.x:
        p.plate([(q[0] - 14, q[1] - 11), (q[0] + 10, q[1] - 14), (q[0] + 15, q[1] + 9), (q[0] - 10, q[1] + 14)], stone, 1, 5)
        p.oval(q[0], q[1], 5, 5, link, None, high=0.4)
        p.pit([(q[0] - 2, q[1] - 2), (q[0] + 2, q[1] - 2), (q[0] + 2, q[1] + 2), (q[0] - 2, q[1] + 2)])
    if a.x:
        for i, (t, l) in enumerate(((0.75, 58), (1.9, 52), (3.6, 62), (-1.25, 54))):
            e = on(t, l, 0, 4)
            chain(p, [on(t, 14, 0, 4), on(t + 0.35, l * 0.6, 0, 4), e], link, 2.4)
            p.move(e[0], e[1], t + i)
            p.plate([(-10, -8), (7, -10), (11, 6), (-7, 10)], stone, 1, 4)
            p.oval(0, 0, 3.4, 3.4, link, None, high=0.4)
            p.move()
    p.plate([(-44, -10), (-28, -14), (-6, -16), (12, -12), (18, 0), (12, 14), (-8, 17), (-26, 10), (-46, 12 + a.sway(0, 2)), (-36, 2)], gown, 3, smooth=True, puff=0.7)
    for y in (-3, 4):
        p.tube([(8, y), (-12, y * 1.6), (-34, y * 2.2)], [2.4, 2.4, 1.8], trim, None, round_=0.4)
    p.tube([(4, 12), (14, 22), (10, 30)], [7, 6, 4], gown, 10)
    if not a.x:
        chain(p, [(10, 30), on(b + 0.3, 40, 4, 6), q], link, 2.4)
        chain(p, [(12, 28), (0, 20), (-14, 8), (-4, -10), (10, -14)], link, 1.9)
    p.tube([(4, -12), (22, -20), (36, -18)], [7, 5, 3], gown, 12)
    p.plate([(32, -28), (48, -26), (46, -8), (30, -10)], Mat("paper", "e4d8b8"), 14, 1)
    p.lamp(42, -12, 1.8, WARM)
    p.oval(9, 0, 8.5, 8, gown, 22, high=0.9)
    for s, l in ((-1, 1), (1, 0.6)):
        p.tube([(8, s * 6), (6, s * 16 * l), (16, s * 23 * l)], [3.4, 2.8, 0.8], LACQ, 26)
    p.plate([(10, -5), (18, -3), (20, 1), (17, 4), (10, 5)], trim, 30, smooth=True, puff=0.8)
    p.line([(16, -2), (16, 0)], -0.8)
    p.line([(16, 2), (16, 3)], -0.8)


@boss("magistrate", "The Black Magistrate", 224, DARK, SUN, plan="Judge folded into its own bench", outline="A closed fan of black blades on one side, a gavel the size of a car on the other, a small white face high in the middle", uneven="Left arm: a fan of nine long blades. Right arm: the gavel. The bench trails behind like a cart",
      stuff="Black piano lacquer, white neckbands, one line of pink neon", who="Judge, bench and sentence in one machine. The city it judged is empty; the docket is not", shows="Each open blade of the fan is one line of the cross; the gavel falls where the charge ends",
      idle="It leafs through a file and its fan opens and closes by one blade", walk="The bench glides; the figure above it does not move at all", wind="The fan opens blade by blade, and stops at the number to come", strike="Gavel down, blades out",
      hurt="A crack in the lacquer, bright at the bottom", broken="Phase two: the bench opens into six legs and it stands up. Phase three: the fan comes off the arm and turns round it", death="It strikes the gavel once, softly, and the neon goes off across the whole city")
def magistrate(p, a):
    lac, edge, white = Mat("chitin", "3a3458"), Mat("iron", "8c90b4"), Mat("cloth", "e8e4ec")
    wood = Mat("wood", "583444")
    w = a.sway(0, 2)
    if a.x:
        for x, b in ((-40, -2.2), (-52, -2.7), (-30, 2.2), (-50, 2.6), (-18, 1.7), (-14, -1.8)):
            s = -1 if b < 0 else 1
            leg(p, (x, s * 14), b, 30, 34, -s * 1.1, 4, lac, edge, taper=0.2)
    p.plate([(-76, -24), (-34, -34), (-22, -30), (-22, 32), (-34, 36), (-76, 26), (-82, 0)], lac, 3, 6)
    p.plate([(-68, -17), (-38, -24), (-36, 24), (-68, 18)], wood, 9, 3)
    for y in (-10, 0, 11):
        p.seam([(-66, y * 0.8), (-37, y)])
    for i, (x, y) in enumerate(((-60, -8), (-50, 6), (-58, 10))):
        p.plate([(x - 6, y - 4), (x + 6, y - 5), (x + 6, y + 4), (x - 6, y + 5)], Mat("paper", "c8c0b0"), None, 1)
    p.line([(-80, -14), (-81, 14)], PINK)
    p.plate([(-30, -20), (-8, -32), (14, -26), (22, -8), (22, 12), (12, 28), (-10, 32), (-30, 20), (-36, 0)], lac, 12, 5, smooth=True, puff=0.45)
    p.seam([(-28, -14), (-4, -10), (16, -20)], True)
    p.seam([(-28, 14), (-4, 10), (14, 22)], True)
    # gavel
    b = 0.1 - a.w * 0.9 + a.s * 0.55
    k = (22, 48)
    h = on(b, 24, *k)
    p.tube([(-4, 26), k], [11, 8], lac, 16, smooth=False)
    p.tube([k, h], [8, 6], lac, 18, smooth=False)
    p.oval(k[0], k[1], 8.5, 8.5, edge, 22, high=0.5)
    p.move(h[0], h[1], b - 0.1)
    p.tube([(-10, 0), (34, 0)], [2.8, 3.4], wood, 20, smooth=False)
    p.plate([(26, -26), (48, -26), (52, -20), (52, 20), (48, 26), (26, 26), (22, 20), (22, -20)], wood, 24, 6)
    for y in (-15, 15):
        p.plate([(22, y - 3), (52, y - 3), (52, y + 3), (22, y + 3)], edge, 31, 1.4)
    p.seam([(37, -10), (37, 10)])
    p.move()
    # fan of blades
    f = (24 + a.s * 8, -42)
    p.tube([(-4, -26), (8, -44), f], [11, 8, 5], lac, 16)
    n = 9
    spread = 0.13 + a.w * 0.2 + a.x * 0.08
    for i in range(n):
        t = -0.55 + (i - (n - 1) / 2) * spread
        l = 62 - abs(i - 5) * 3
        p.plate([on(t + 0.5, 4, *f), on(t + 0.055, l * 0.7, *f), on(t, l, *f), on(t - 0.06, l * 0.72, *f), on(t - 0.5, 4, *f)], lac if i % 2 else edge, 20 + i * 0.7, 1.4, tip=(0, 0.14 if i % 2 else -0.1))
    p.oval(f[0], f[1], 6, 6, edge, 32, high=0.5)
    p.line([on(-0.55, 20, *f), on(-0.55, 58, *f)], PINK)
    # collar, bands and the small face
    p.plate([(-12, -14), (4, -17), (16, -10), (18, 0), (16, 11), (4, 17), (-12, 13)], white, 28, 3, smooth=True)
    for y in (-4, 5):
        p.plate([(14, y - 3), (30, y - 4), (31, y + 3), (14, y + 4)], white, 32, 1)
    p.oval(1, 0, 11, 9, lac, 34, high=0.9)
    p.plate([(4, -5), (12, -4), (15, 0), (12, 5), (4, 5)], white, 42, smooth=True, puff=0.7)
    p.line([(10, -3), (12, -1)], -0.8)
    p.line([(10, 3), (12, 2)], -0.8)

