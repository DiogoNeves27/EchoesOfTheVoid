from ink import *
from roster import boss

DARK, SUN = "14181e", "fff4cc"
BRASS = Mat("iron", "d0a04c", "6c7c5c", 0.26, 6)
STEEL = Mat("iron", "a8b4b8", "7c5c48", 0.24, 6)
DARKI = Mat("iron", "50585c", "6c4c3c", 0.26, 6)
ENAM = Mat("wax", "f4eedc")
OAK = Mat("wood", "7c5038")
BLUE = Mat("cloth", "4c6c88")
SOFT = Lit("a8f0ff")


def gear(p, x, y, r, n, mat, z, turn=0.0, hole=0.0, bite=4):
    q = []
    for i in range(n):
        for d, k in ((-0.3, 0), (-0.16, 1), (0.16, 1), (0.3, 0)):
            q.append(on((i + d) * T / n + turn, r + bite * k, x, y))
    p.plate(q, mat, z, 1.8)
    if hole:
        p.oval(x, y, r * hole, r * hole, DARKI, None, high=0.1)


@boss("orrery/rim", "The Winder", 184, DARK, SUN, plan="Man with a key", outline="A squat keeper bent under a clock key as tall as himself", uneven="The key lies across the right shoulder; there is a keyhole in the left side of the back", stuff="Brass, a leather harness, oily sleeves", who="It winds what it finds. It has found you", shows="It turns the key once for each gear that will roll", idle="It winds itself, a quarter turn",
      walk="Heavy and even, a tick to each foot", wind="The key goes into the floor", strike="It throws its whole weight on it", hurt="It loses a tooth, somewhere inside, and limps to that rhythm", broken="It overwinds itself", death="It holds out the key")
def winder(p, a):
    lea, skin = Mat("hide", "8c5c3c"), Mat("hide", "c09474")
    for i, s in ((0, -1), (0.5, 1)):
        p.oval(4 + a.sway(i, 7), s * 10, 12, 6.5, DARKI, 1)
    p.plate([(-24, -20), (0, -28), (18, -16), (20, 8), (8, 26), (-18, 24), (-30, 4)], BLUE, 3, smooth=True, puff=0.8)
    p.oval(-14, -9, 11, 11, BRASS, None, high=0.2)
    p.pit([(-17, -14), (-11, -14), (-12, -8), (-10, -3), (-18, -3), (-16, -8)])
    p.tube([(-22, 20), (0, 4), (14, -14)], 2.6, lea, 14)
    t = 0.1 - a.w * 0.5 + a.s * 0.5
    p.move(8, 25, t)
    p.tube([(-44, 0), (56, 0)], 4.4, BRASS, 18, smooth=False)
    for s in (-1, 1):  # the bow of the key
        p.tube([on(k * T / 10, 13, -58, s * 14) for k in range(11)], 4, BRASS, 19)
    p.oval(-48, 0, 7, 7, BRASS, 21, high=0.7)
    p.plate([(38, 0), (56, 0), (56, -20), (49, -20), (49, -10), (45, -10), (45, -20), (38, -20)], BRASS, 20, 2)
    p.move()
    p.tube([(4, 22), (22, 34), (30, 28)], [9, 7, 5], BLUE, 22)
    hand(p, (30, 28), -0.2, 8, skin, 4, 0.15, 2)
    p.tube([(4, -22), (22, -26), (30, -10)], [9, 7, 5], BLUE, 12)
    hand(p, (30, -10), 0.9, 8, skin, 4, 0.2, 2)
    p.oval(16, -1, 9.5, 9, skin, 24, high=0.85)
    p.plate([(18, -10), (8, -11), (2, -1), (8, 10), (18, 9), (13, -1)], lea, 30, 2, smooth=True, puff=0.5)
    p.oval(24, -5, 4, 4, BRASS, 32, high=0.4)
    p.lamp(24.5, -5, 1.8, SOFT)
    if a.x:
        p.tear([(-32, -30), (-10, -34), (2, -22), (-4, 2), (-22, 8), (-36, -4)], -14, -18, -0.5, DARKI)
        p.tube([on(i * 0.55, 3 + i * 1.7, -14, -12) for i in range(26)], 1.7, STEEL, 40, flat=0.6)
        p.tube([(-40, -44), (-30, -60), (-10, -62), (-2, -50)], [1.8, 1.6, 1.4, 0.8], STEEL, 40, flat=0.6)
        p.lamp(-14, -12, 3, SOFT)


@boss("orrery/plates", "Second Hand", 196, DARK, SUN, plan="Needle-thin fencer", outline="A lunge drawn as one straight line, with a counterweight disc behind", uneven="Everything is on the line of the sword; one arm trails out at a right angle for balance", stuff="Blued steel, white enamel, red sealing wax", who="It arrives sixty times a minute. It is always the same visit", shows="Its shadow moves to the next mark on the floor a beat before it does",
      idle="It stands at the last mark it touched", walk="It is at one mark, then at the next", wind="A pause of exactly one second", strike="The line", hurt="It loses a second and hurries", broken="It moves at both ends of the line", death="It stops between two marks")
def second(p, a):
    blue, red = Mat("iron", "5474b4", "3c4c88", 0.2), Mat("chitin", "b84438")
    x = a.s * 14 - a.w * 14
    p.tube([(-18, 4), (-48, 16), (-70 - x * 0.4, 18)], [4, 2.8, 2], blue, 3, smooth=False)
    p.tube([(-4, 3), (22 + x, 14), (38 + x, 10)], [4, 3, 2.2], blue, 3, smooth=False)
    p.tube([(-52, -2), (-20, 0)], 1.8, STEEL, 6, smooth=False)
    p.oval(-58, -2, 11, 11, blue, 8, high=0.3)
    p.pit([on(k * T / 9, 6, -58, -2) for k in range(9)])
    p.plate([(-24, -4), (-6, -9), (10 + x * 0.5, -7), (18 + x * 0.5, 0), (10 + x * 0.5, 7), (-6, 9), (-24, 4)], ENAM, 9, 3, smooth=True, puff=0.6)
    for i in range(5):
        p.line([(-16 + i * 6, -7 + abs(i - 2)), (-16 + i * 6, -3)], "303848")
    p.line([(-22, 0), (14, 0)], "b84438")
    p.tube([(0, -7), (-8, -26), (-14, -44 + a.sway(0, 3))], [3.6, 2.6, 1.8], blue, 11)
    hand(p, (-14, -44 + a.sway(0, 3)), -2.0, 8, STEEL, 3, 0.3, 0.9)
    p.tube([(10 + x * 0.5, 4), (24 + x, 3), (36 + x, 0)], [3.4, 2.6, 2], blue, 13, smooth=False)
    p.oval(39 + x, 0, 4, 7, BRASS, 15, high=0.4)
    p.plate([(38 + x, -1.6), (78 + x, -0.6), (86 + x, 0), (78 + x, 0.8), (38 + x, 1.6)], STEEL, 16, 0.9)
    p.oval(20 + x * 0.6, -2, 6, 5.4, ENAM, 20, high=0.8)
    p.plate([(23 + x * 0.6, -7), (14 + x * 0.6, -8), (4 + x * 0.6, -4), (12 + x * 0.6, 2), (21 + x * 0.6, 3), (17 + x * 0.6, -2)], blue, 24, 1.5)
    p.tube([(12 + x * 0.6, -5), (-4 + x * 0.4, -12 + a.sway(0, 2)), (-16 + x * 0.3, -10 + a.sway(0.2, 3))], [2, 1.6, 0.6], red, 26)
    p.lamp(24 + x * 0.6, 0, 1.2, SOFT)
    if a.x:
        p.tube([(-14, -4), (-28, -10), (-38, -6)], [3.4, 2.6, 2], blue, 13, smooth=False)
        p.oval(-41, -5, 4, 7, BRASS, 15, high=0.4)
        p.plate([(-40, -6.6), (-78, -5.6), (-86, -5), (-78, -4.2), (-40, -3.4)], STEEL, 16, 0.9)
        p.oval(-24, 1, 6, 5.4, ENAM, 20, high=0.8)
        p.plate([(-27, 6), (-18, 7), (-8, 3), (-16, -3), (-25, -4), (-21, 1)], blue, 24, 1.5)
        p.tube([(-14, 5), (-2, 14), (-10, 24)], [2, 1.6, 0.6], red, 26)
        p.lamp(-28, -1, 1.2, SOFT)
        p.crack([(-6, -8), (0, 0), (-3, 8)], SOFT, 4)


@boss("orrery/spring", "Mainspring Mave", 192, DARK, SUN, plan="Cat made of an uncoiled spring", outline="One ribbon of steel that starts as a tight coil and ends as a stretched, springing cat", uneven="The coil is at the hip on the left side; the tail end of the ribbon whips out to the right", stuff="Blue spring steel, sharp on the edge, a little rust at the root", who="Overwound since spring, and nobody can find where to let her down", shows="The coil tightens by a turn for each hop she has saved up",
      idle="She vibrates", walk="She lands before you see her leave", wind="The coil shrinks and she crouches", strike="All of it at once", hurt="A shrill note", broken="The ribbon snaps and both ends are loose", death="She unwinds across the whole floor, a perfectly straight line")
def mave(p, a):
    rib, inn = Mat("iron", "7c98c4", "8c5c4c", 0.2), Mat("iron", "4c5c84")
    c = a.w * -5 + a.s * 7
    for root, k, f in (((26, -8), (46 + c, -24), (64 + c, -14)), ((26, 8), (42 + c, 22), (58 + c, 22)), ((-26, 14), (-44, 34), (-22, 44))):
        p.tube([root, k], [4.6, 3], rib, 2, smooth=False, flat=0.5)
        p.tube([k, f], [3, 1.8], rib, 3, smooth=False, flat=0.5)
        claws(p, f, 0.2, 3, 8, 1.2, STEEL, 0.4)
    sp = [on(i * 0.42 + a.t * 0.4, 4 + i * (0.98 - a.w * 0.2), -30, -6) for i in range(34)]
    if a.x:  # the coil has run out
        p.tube([on(i * 0.42, 5 + i * 1.5, -30, -6) for i in range(15)], 2.8, rib, 8, flat=0.6)
        p.tube([on(6.0, 27, -30, -6), (-14, -40), (-44, -60), (-70, -44), (-62, -26), (-78, -14)], [2.8, 2.8, 2.6, 2.4, 2, 0.8], rib, 8, flat=0.6)
        p.tube([(-26, 18), (-50, 30), (-60, 8), (-84, 18)], [2.8, 2.6, 2.2, 0.8], rib, 7, flat=0.6)
    else:
        p.oval(-30, -6, 34 - a.w * 6, 33 - a.w * 6, inn, 3, high=0.05)
        p.tube(sp, 2.8, rib, 8, flat=0.6)
    p.oval(-30, -6, 5, 5, BRASS, 14, high=0.7)
    for y, r in ((-7, 4), (0, 5), (7, 4)):  # ribbons that make the back
        p.tube([(-6, y * 2.2), (10, y * 1.6), (30 + c * 0.5, y), (42 + c * 0.5, y * 0.4)], [r, r, r, 3], rib, 10, flat=0.6)
    for i in range(5):
        p.tube([(-2 + i * 8, -14 + i * 1.6), (2 + i * 8, 0), (-2 + i * 8, 14 - i * 1.6)], 1.8, inn, 14)
    p.tube([(-52, 20), (-70, 32), (-74, 50 + a.sway(0, 4)), (-54, 58 + a.sway(0.2, 5)), (-40, 50 + a.sway(0.3, 5))], [3, 2.6, 2.2, 1.6, 0.8], rib, 5, flat=0.6)
    p.plate([(38 + c, -10), (50 + c, -9), (62 + c, -2), (62 + c, 3), (50 + c, 9), (38 + c, 10), (34 + c, 0)], rib, 18, 3, smooth=True, puff=0.6)
    for s in (-1, 1):
        p.plate([(40 + c, s * 6), (28 + c, s * 17), (47 + c, s * 9)], rib, 22, 1.4)
        p.lamp(54 + c, s * 4, 1.6, SOFT)


@boss("orrery/late", "The Late Conductor of Hours", 184, DARK, SUN, plan="Railway guard hung with watches", outline="A long coat with a sundial for a hat, tipped, and a dozen watches swinging on one side", uneven="Watches all down the left side; the right hand holds a lantern-paddle up", stuff="Navy serge, silver cases, a stone dial with a bent pointer", who="Its apologies are sincere", shows="The watches stop one after another, and time runs back when the last does",
      idle="It checks one watch against another, then a third", walk="A hurry that gets nowhere", wind="It blows a whistle you cannot hear", strike="The paddle drops", hurt="A watch breaks and it is suddenly somewhere it already was", broken="All the watches show different times and it is at each", death="On time")
def late(p, a):
    serge, silver = Mat("cloth", "40587c"), Mat("iron", "dce0e4")
    w = a.sway(0, 3)
    for i, s in ((0, -1), (0.5, 1)):
        p.oval(8 + a.sway(i, 8), s * 7, 10, 5, DARKI, 1)
    p.plate([(16, -12), (2, -18), (-22, -20), (-52, -22 + w), (-46, -8), (-56, 2), (-46, 12), (-52, 22 + w), (-20, 20), (2, 18), (16, 11)], serge, 3, smooth=True, puff=0.6)
    p.seam([(8, 0), (-44, 2)])
    for i in range(4):
        p.rivets([(4 - i * 10, -4), (4 - i * 10, 5)], 0.6)
    for i, (x, y) in enumerate(((8, -30), (-4, -38), (-16, -30), (-24, -42), (-34, -32), (-44, -42), (-8, -50))):
        x += a.sway(i * 0.15, 4)
        if a.x:  # every one of them has its own place and its own hour
            x, y = on(i * 0.9 + 0.5, 62 + i % 2 * 12, 0, 0)
            p.plate([on(k * T / 9, 13 if k % 2 else 10, x, y) for k in range(9)], serge, 2, smooth=True, puff=0.4)
        p.line([(4 - i * 6, -16), (x, y)], "e8d49c")
        p.oval(x, y, 6.5 - i % 2, 6.5 - i % 2, silver if i % 3 else BRASS, 10 + i, high=0.3)
        p.oval(x, y, 4.4 - i % 2, 4.4 - i % 2, ENAM, None, high=0.1)
        p.line([(x, y), on(i * 1.3, 3, x, y)], "303040")
    b = 0.2 - a.w * 1.0 + a.s * 0.9
    p.tube([(4, 14), (20, 26), (30, 20)], [6, 5, 4], serge, 12)
    p.tube([on(b, -4, 30, 20), on(b, 18, 30, 20)], 1.8, OAK, 18, smooth=False)
    q = on(b, 27, 30, 20)
    p.oval(q[0], q[1], 11, 11, Mat("wax", "4c9c84"), 20, high=0.15)
    p.tube([on(k * T / 14, 10.5, *q) for k in range(15)], 1.3, ENAM, 22)
    p.lamp(q[0], q[1], 3, SOFT)
    p.oval(8, 0, 8, 8, serge, 22, high=0.8)
    p.move(6, -2, 0.3)
    dial = Mat("stone", "ccc4b0")
    p.oval(0, 0, 17, 15, dial, 26, high=0.15)
    p.tube([on(k * T / 16, 16, 0, 0) for k in range(17)], 1.6, dial, None)
    for k in range(9):
        t = -1.3 + k * 0.33
        p.line([on(t, 9, 0, 0), on(t, 13, 0, 0)], -0.6)
    p.plate([(-3, 0), (12, -2), (13, 2)], BRASS, 34, 1)
    p.tube([(-3, 0), (9, -7)], [2, 1], BRASS, 36, smooth=False)
    p.move()
    if a.x:
        for i in range(7):
            x, y = on(i * 0.9 + 0.5, 62 + i % 2 * 12, 0, 0)
            p.line([(x, y), on(i * 2.1, 4, x, y)], SOFT, 2)
        p.move(6, -2, 0.3)
        p.tear([(0, 0), (20, -12), (20, 18), (-4, 18)], 6, 7, 0.6)
        p.crack([(0, 0), (-8, -6), (-14, -2)], SOFT)
        p.move()


@boss("orrery/escape", "Escapement Kell", 192, DARK, SUN, plan="Gatekeeper with an anchor for arms", outline="Shoulders and arms cast as one great curved fork, its two ends never level, a wheel turning between them", uneven="One end is hooked and long, the other a blunt block; one is always up when the other is down", stuff="Hammered iron, brass teeth, a ruby set where a face would be", who="Nothing gets past it, not even a second", shows="The end that is up is the side the wall will come down on",
      idle="Tick. Tock", walk="It rocks from one end to the other", wind="It holds the tick back", strike="The tock", hurt="It jams, and shakes itself free", broken="The wheel runs free and it is very fast", death="Tick")
def kell(p, a):
    r = a.sway(0, 0.12) - a.w * 0.24 + a.s * 0.26
    t = int(a.t * 4) * 0.12
    for i, s in ((0, -1), (0.5, 1)):
        p.plate([(-26 + a.sway(i, 6), s * 8), (-2 + a.sway(i, 6), s * 8), (0 + a.sway(i, 6), s * 24), (-26 + a.sway(i, 6), s * 24)], DARKI, 1, 3)
    p.plate([(-36, -16), (-10, -22), (6, -16), (6, 16), (-10, 22), (-36, 16), (-42, 0)], OAK, 3, 4)
    p.rivets([(-34, -12), (-34, 12), (-38, 0)])
    gear(p, 34, 0, 19, 11, BRASS, 4, t, 0.36, 7)
    for i in range(5):
        p.tube([on(i * T / 5 + t, 6, 34, 0), on(i * T / 5 + t, 18, 34, 0)], 2, BRASS, None, smooth=False)
    p.move(-4, 0, r)
    p.plate([(-12, -10), (2, -14), (8, -36), (24, -56), (50, -64), (60, -52), (46, -46), (34, -36), (28, -18), (22, 0), (28, 18), (36, 34), (56, 38), (58, 56), (34, 60), (10, 38), (2, 14), (-12, 10), (-18, 0)], DARKI, 12, 6, smooth=True)
    p.plate([(50, -64), (74, -48), (62, -44), (54, -50)], STEEL, 17, 2)
    p.plate([(46, 36), (66, 34), (68, 58), (46, 60)], STEEL, 17, 3)
    for q in ([(6, -20), (22, -44), (46, -56)], [(6, 20), (20, 42), (42, 50)]):
        p.line(q, 0.3, 1, True)
    p.oval(0, 0, 13, 13, BRASS, 24, high=0.4)
    p.plate([on(k * T / 6, 7, 1, 0) for k in range(6)], Mat("glass", "c83c5c"), 30, 2.4)
    p.move()
    if a.x:
        p.move(-4, 0, r)
        p.tear([(2, 17), (20, 14), (34, 20), (76, 28), (76, 70), (0, 70)], -16, 10, 0.75)
        p.move()
        for i in range(3):  # the wheel, too fast to see its teeth
            p.tube([on(i * T / 3 + k * 0.2, 33, 34, 0) for k in range(7)], [2.4, 2, 1.8, 1.4, 1.1, 0.9, 0.7], Lit("f0c868"), 5)
        p.tear([(44, -70), (84, -70), (84, -38), (44, -40)], 0, -8, -0.5)


@boss("orrery/face", "The Quarter Boys", 232, DARK, SUN, plan="Four strikers on one cart", outline="Four small men with hammers standing on a wheeled board round one bell, none of them in time", uneven="Each is a different size and stands at a different height of swing; one faces the wrong way", stuff="Chipped paint on carved oak, iron hammers, a cracked bell", who="Four of them. They take turns. They do not agree whose it is", shows="The one whose hammer is up strikes next, on its own side",
      idle="Three wait and one scratches", walk="The cart rolls; they pretend to push", wind="Four hammers up, in order", strike="Ding, ding, ding, thud", hurt="They blame the smallest", broken="They jump off and there are four of them", death="The last one strikes the hour, alone")
def boys(p, a):
    p.tube([(46, 0), (78, -14)], [4, 3], OAK, 2, smooth=False)
    p.tube([(78, -26), (78, -2)], 2.6, OAK, 3, smooth=False)
    for x, y, r in ((-30, -38, 15), (34, -34, 9), (-30, 42, 15), (30, 38, 7)):
        gear(p, x, y, r, 8, DARKI, 1, a.t * 0.7, 0.4, 2)
    p.plate([(-50, -30), (40, -32), (48, -6), (30, 32), (-44, 36), (-56, 6)], OAK, 3, 3)
    for y in (-16, 0, 16):
        p.seam([(-46, y), (46, y)])
    p.oval(2, 0, 17, 17, BRASS, 8, high=0.6)
    if a.s:  # the bell takes all four
        p.oval(2, 0, 21, 21, BRASS, 8, high=0.5)
        p.line([on(k * T / 16, 17, 2, 0) for k in range(17)], Lit("fff0c0"), 2)
    p.oval(2, 0, 9, 9, BRASS, 18, high=0.5)
    p.line([(8, 4), (14, 10), (12, 15)], -0.85)
    for i, (x, y, r, t, c) in enumerate(((-28, -22, 9, 0.65, "b84c40"), (30, -24, 8, 2.5, "4c7ca0"), (28, 24, 7, -2.3, "d8a848"), (-56, 34, 17, 3.9, "5c8c58"))):
        paint = Mat("wood", c, "8c6448", 0.3, 4)
        up = 1 if a.w or (not a.s and i == int(a.t * 4) % 4) else 0
        if a.x:  # off the clock, each on his own feet
            x, y = x * 1.4 + 6, y * (1.4 if i < 3 else 1.6)
            for s in (-1, 1):
                p.oval(*on(t + s * 1.2, r * 0.9, x, y), r * 0.6, r * 0.35, DARKI, 1, a=t)
        k = a.w * 1.2 - a.s * 0.5
        x, y = x * (1 + a.w * 0.16 - a.s * 0.22), y * (1 + a.w * 0.16 - a.s * 0.22)
        p.move(x, y, t - k)
        p.oval(0, 0, r * 0.8, r, paint, 10, high=0.9)
        p.tube([(0, r * 0.8), (r * 0.7, r * 1.2), (r * 1.2, r * 0.5)], [3, 2.6, 2], paint, 14)
        l = 6 if up else 16 + a.s * 5
        p.tube([(r * 1.1, r * 0.5), (r + l, r * 0.2)], 1.5, OAK, 20 + up * 8, smooth=False)
        p.plate([(r + l - 3, -5), (r + l + 4, -5), (r + l + 4, 6), (r + l - 3, 6)], DARKI, 21 + up * 8, 1.6)
        p.oval(1, 0, r * 0.56, r * 0.56, Mat("wood", "e8c098"), 22, high=0.8)
        p.oval(-1.5, 0, r * 0.56, r * 0.6, paint, 26, high=0.7)
        p.move()


@boss("horologe", "The Horologe", 292, DARK, SUN, plan="Clock out of its case", outline="A tall clock that has burst its case and crawls on its two hands, dial hanging off one shoulder", uneven="The hour arm is short and broad, the minute arm twice as long; the dial has slipped to the right and the weights drag behind on the left",
      stuff="Walnut splinters, brass plates, cracked white enamel, chain, two lead weights", who="It was built to say when it would end. It is still about to", shows="The arms swing to the hour at which the next blow falls; you can read it", idle="It chimes the wrong quarter", walk="The long hand reaches, the short hand pulls",
      wind="The movement stops. You hear that it stops", strike="Both hands at once, on the number", hurt="A wheel falls out and rolls until it finds a wall", broken="Phase two: the case drops off and the wheels run bare. Phase three: it takes off its own hands and turns them round itself", death="It strikes thirteen")
def horologe(p, a):
    wal = Mat("wood", "8c5434", "5c3428", 0.24, 9)
    w = a.sway(0, 3)
    # weights
    for i, (x, y) in enumerate(((-86, -56 + w), (-62, -74 - w))):
        chain(p, [(-34, -14), ((x - 34) / 2, (y - 14) / 2 - 8), (x + 10, y + 4)], BRASS, 1.7)
        p.move(x, y, 2.6 + i * 0.2)
        p.tube([(-12, 0), (14, 0)], 9, Mat("iron", "78808c"), 4, smooth=False)
        p.tube([(-9, 0), (-6, 0)], 9.6, BRASS, 6, smooth=False)
        p.move()
    if not a.x:  # what is left of the case
        p.plate([(-112, -24), (-60, -30), (-30, -34), (-22, -10), (-30, 0), (-20, 14), (-30, 32), (-62, 28), (-112, 22), (-118, 0)], wal, 2, 5)
        p.pit([(-104, -14), (-52, -18), (-40, -4), (-50, 16), (-104, 13)], ink=-0.5)
        p.tube([(-52, 0), (-92, 4 + a.sway(0, 8))], 1.8, BRASS, 6, smooth=False)
        p.oval(-94, 4 + a.sway(0, 8), 10, 10, BRASS, 8, high=0.4)
        for q in ([(-28, -30), (-6, -46), (-22, -26)], [(-26, 26), (-2, 44), (-20, 22)], [(-24, -14), (-6, -22), (-22, -6)]):
            p.plate(q, wal, 5, 1.6)
    # movement
    p.plate([(-34, -30), (24, -34), (36, -20), (36, 18), (22, 32), (-34, 28), (-42, 0)], BRASS, 8, 4)
    gear(p, -14, -12, 17, 14, STEEL, 14, a.t * 0.8, 0.3, 3)
    gear(p, 12, 10, 12, 10, BRASS, 18, -a.t * 1.1, 0.34, 3)
    gear(p, -20, 14, 9, 9, DARKI, 20, a.t * 1.6, 0.4, 2.6)
    p.rivets([(-30, -26), (22, -29), (31, -17), (30, 15), (19, 27), (-30, 24)])
    # hour arm: short and broad, right
    b1 = 0.62 - a.w * 0.5 + a.s * 0.5
    p.oval(22, 34, 15, 14, DARKI, 20, high=0.6)
    k = on(b1 + 0.5, 32, 22, 34)
    p.tube([(22, 34), k], [12, 10], STEEL, 18, smooth=False)
    p.move(k[0], k[1], b1 - 0.7)
    p.plate([(-6, -8), (18, -8), (28, -22), (52, 0), (28, 22), (18, 8), (-6, 8)], DARKI, 24, 4)
    p.pit([(26, -8), (38, 0), (26, 8), (22, 0)], ink=-0.5)
    p.move()
    # minute arm: long and thin, left
    b2 = -0.75 - a.w * 0.6 + a.s * 0.7
    p.oval(22, -36, 11, 11, DARKI, 20, high=0.6)
    k2 = on(b2, 52, 22, -36)
    p.tube([(22, -36), k2], [7, 6], STEEL, 18, smooth=False)
    p.oval(k2[0], k2[1], 7.5, 7.5, BRASS, 26, high=0.6)
    p.move(k2[0], k2[1], b2 + 1.1)
    p.plate([(-4, -5), (30, -5), (40, -11), (72, 0), (40, 11), (30, 5), (-4, 5)], DARKI, 24, 2.4)
    p.move()
    # the dial, slipped off the shoulder
    p.move(34, 8, 0.36 + a.sway(0, 0.03))
    p.oval(0, 0, 33, 32, BRASS, 28, high=0.12)
    p.oval(0, 0, 28, 27, ENAM, 33, high=0.12)
    for i in range(12):
        t = i * T / 12
        p.line([on(t, 21, 0, 0), on(t, 25.5, 0, 0)], "2c3440", 2 if i % 3 == 0 else 1)
    p.plate([(6, 14), (28, 6), (30, 20), (18, 30), (8, 26)], DARKI, None, 1.4)  # a piece of it is gone
    gear(p, 17, 18, 6, 8, BRASS, 38, a.t, 0.4, 2)
    for q in ([(6, 14), (-6, 4), (-20, 8)], [(8, 26), (-2, 24)], [(-6, 4), (-10, -14)]):
        p.line(q, -0.6)
    p.oval(8, -9, 5, 4, DARKI, 38, high=0.2)
    p.oval(6, 7, 4, 3.4, DARKI, 38, high=0.2)
    p.lamp(9, -9, 2.6, SOFT)
    p.lamp(6.5, 7, 1.8, SOFT)
    p.line([(17, -8), (20, 0), (17, 6)], "2c3440", 2, True)
    p.move()
