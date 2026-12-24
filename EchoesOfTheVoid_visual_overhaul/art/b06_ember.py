from ink import *
from roster import boss

DARK, SUN = "1e1420", "ffe4ac"
IRON = Mat("iron", "706c70", "94502c", 0.34, 6)
DIM = Mat("iron", "4c4850", "74402c", 0.28, 6)
PAINT = Mat("iron", "cc9632", "7c4426", 0.34, 8)
SLAG = Mat("stone", "5c4a48", "8a4c34", 0.26, 5)
HEAT = Lit("ff8a30")


@boss("ember/river", "The Slagmouth", 176, DARK, SUN, plan="Toad with a crucible for a jaw", outline="A squat toad, half of it mouth, slag heaped on its back", uneven="The spout is on the right corner of the mouth; slag has built up only on the left", stuff="Cracked fireclay, cold black slag, glowing metal behind the lip",
      who="It drinks from the river and gives it back", shows="The lip tips toward the side it will pour", idle="It swallows, and its throat lights from inside", walk="Short hops that leave wet fire", wind="The jaw drops and it leans back", strike="A pour in one arc", hurt="Crust breaks, light shows, crust closes",
      broken="The jaw cracks and it leaks in every direction it faces", death="It cools with its mouth open, full to the brim")
def slag(p, a):
    clay, rim = Mat("stone", "a87860", "5c4440", 0.3, 7), Mat("iron", "8c8480", "94502c", 0.3)
    for x, s, i in ((22, -1, 0), (22, 1, 0.5), (-22, -1, 0.5), (-22, 1, 0)):
        q = (x + 12 + a.sway(i, 4), s * 42) if x > 0 else (x - 4 + a.sway(i, 4), s * 44)
        p.tube([(x, s * 22), ((x + q[0]) / 2 - 8, s * 38), q], [11, 9, 5], clay, 1)
        claws(p, q, 0.2 * s, 3, 12, 3, SLAG, 0.5)
    p.plate([(-46, -6), (-34, -26), (-6, -34), (24, -34), (36, -20), (36, 22), (24, 34), (-8, 34), (-36, 26), (-46, 8)], clay, 5, smooth=True, puff=0.6)
    for i, (x, y, r) in enumerate(((-30, -14, 13), (-16, -26, 12), (-2, -14, 14), (-20, 0, 11), (6, -28, 9), (-38, 2, 8))):
        p.plate([on(k * T / 6 + i, r * (0.8 + (k * 3 % 5) * 0.09), x, y) for k in range(6)], SLAG, 16 + i * 2, 4)
        p.line([on(i, 3, x, y), on(i + 2, r * 0.6, x, y)], HEAT)
    d = a.w * 8
    p.plate([(16, -32), (34 + d, -36), (52 + d, -24), (58 + d, 0), (62 + d, 20), (72 + d, 32), (62 + d, 40), (46 + d, 36), (30, 34), (16, 28), (12, 0)], rim, 14, 5, smooth=True)
    p.plate([(20, -24), (34 + d, -27), (46 + d, -18), (51 + d, 0), (54 + d, 20), (64 + d, 32), (58 + d, 35), (44 + d, 28), (30, 26), (20, 20), (17, 0)], Lit("ff9838"), 15, smooth=True, puff=0.25)
    for x, y, r in ((30 + d, -16, 8), (42 + d, -6, 7), (27, 2, 6), (39 + d, 12, 8), (29, 18, 6), (50 + d, 26, 6)):  # crust that has already set
        p.plate([on(k * T / 6 + x, r * (0.8 + (k * 3 % 5) * 0.1), x, y) for k in range(6)], SLAG, None, 1.6)
    for q in ([(24, -14), (32, -8), (30, 2)], [(38, 6), (44, 14), (40, 22)], [(36, -18), (44, -8)]):
        p.line(q, "7c3018", 2, True)
    for s, x in ((-1, 10), (1, 12)):
        p.oval(x, s * 24, 7, 6.5, clay, 24, high=1)
        p.lamp(x + 2, s * 24.5, 2.2, Lit("ffe080"), 1.2)
    if a.x:
        p.tear([(37, 3), (84, -2), (84, 46), (26, 46)], 1, 13, 0.32)
        p.crack([(18, -30), (6, -20), (10, -6), (0, 8), (8, 22)], HEAT, 4)
        p.under = True
        for q in ([(44, -30), (54, -44), (50, -58)], [(8, -32), (0, -48), (8, -60)], [(-42, 6), (-58, 12), (-66, 6)], [(48, 14), (60, 10), (74, 16)], [(-20, 30), (-28, 48), (-20, 60)]):
            p.tube(q, [6, 5, 3], Lit("ff9838"), 0.5)
        p.under = False


@boss("ember/stores", "The Stocktaker", 172, DARK, SUN, plan="Walking forklift", outline="A mast and two long forks in front, a rack of drums on one flank with a gap in it", uneven="Right flank: five drums and an empty place. Left flank: a thin clerk's arm with a stylus", stuff="Yellow warning paint, dented drums, oil",
      who="One of the barrels is missing. It suspects you", shows="Drums leave the rack one at a time; the chain of blasts follows the same order", idle="It counts the drums, stops at the gap, starts again", walk="Reverse, beep, turn, forward", wind="The forks drop to knee height", strike="A straight run with the forks, or a drum tipped off the rack",
      hurt="A drum rolls loose and it chases it", broken="It throws the rack itself", death="It finds the missing barrel, empty, and stops looking")
def stock(p, a):
    drum = [Mat("iron", "c85c34", "6c3c2c", 0.3), Mat("iron", "8c98a0", "6c3c2c", 0.4)]
    for x, y in ((-28, -22), (-28, 18), (18, -23), (18, 19)):
        p.plate([(x - 9, y - 5), (x + 9, y - 5), (x + 9, y + 8), (x - 9, y + 8)], Mat("chitin", "302e38"), 1, 2.5)
    f = a.s * 14 - a.w * 18
    for y in (-9, 9):
        p.plate([(26 + f, y - 3), (66 + f, y - 2), (70 + f, y), (66 + f, y + 2), (26 + f, y + 3)], Mat("iron", "b8b8bc", "94502c", 0.2), 2, 1.4)
    p.plate([(-42, -18), (18, -18), (24, -10), (24, 12), (18, 17), (-42, 17), (-46, 0)], PAINT, 5, 4)
    for i in range(4):
        p.line([(-44 + i * 2, -14 + i * 8), (-40 + i * 2, -8 + i * 8)], -0.6, 3)
    if a.w or a.s:  # the mast drops with the forks, headlamps up
        p.plate([(22, -25), (38 + a.s * 4, -25), (38 + a.s * 4, 25), (22, 25)], DIM, 13, 3)
        for y in (-20, 20):
            p.lamp(33 + a.s * 4, y, 3, Lit("ffd868"))
    p.plate([(24, -20), (32, -20), (32, 20), (24, 20)], DIM, 14, 2)
    for y in (-15, 15):
        p.tube([(28, y), (28, y)], 4, IRON, 18) if False else p.oval(28, y, 4, 4, IRON, 18)
    p.plate([(-22, -14), (8, -14), (12, -6), (12, 9), (6, 14), (-22, 14)], DIM, 12, 2.5)
    for i in range(4):
        p.seam([(-18 + i * 8, -12), (-18 + i * 8, 12)])
    p.lamp(8, -8, 2.2, Lit("ffd868"))
    p.shift(a.x * 58, a.x * -36)  # broken, it has the whole rack over its forks
    for i, (x, y) in enumerate(((-34, 26), (-16, 27), (2, 26), (-26, 41), (10, 41))):  # one place is empty
        p.oval(x, y, 9, 9, drum[i % 2], 8 + i % 3, high=0.4)
        p.tube([on(k * T / 10, 7, x, y) for k in range(11)], 0.8, drum[i % 2], None)
        p.rivets([(x + 3, y - 2)], -0.6)
    p.tube([(-46, 18), (-46, 50), (20, 50), (20, 18)], 1.5, IRON, 14, smooth=False)
    p.shift()
    k = (4 - a.w * 10, -34 - a.w * 8)
    p.tube([(-6, -16), k], [3, 2.4], IRON, 10, smooth=False)
    p.tube([k, (24, -36)], [2.4, 1.8], IRON, 11, smooth=False)
    claws(p, (24, -36), 0.4, 3, 11, 1.4, IRON, 0.4)
    p.plate([(16, -46), (34, -44), (32, -30), (14, -32)], Mat("paper", "dccca0"), 9, 1)
    if a.x:
        for y in (24, 30):
            p.tube([(-44, y), (-20, y + 2)], 1.5, IRON, 4, smooth=False)
        p.crack([(-40, 8), (-28, 12), (-14, 10)], HEAT, 4)


@boss("ember/reactor", "Rod Eleven", 196, DARK, SUN, plan="Carrier of fuel rods", outline="A long cradle of eleven sleeves crawling on short feet, ten empty, one rod drawn out and burning", uneven="The live rod sticks out to the right at an angle and everything leans away from it", stuff="Lead grey, white tile, one line of green light",
      who="Ten of them are where they should be. It is the eleventh", shows="The rod is the first beam; the empty sleeves glow for each beam that will join it", idle="A tick, a tick, two ticks", walk="Small careful steps, rod held level", wind="The rod slides out by a third", strike="It turns, and the light turns with it",
      hurt="Warning tone", broken="The sleeves shed their tiles and it can no longer put the rod back", death="The rod goes in, and all eleven lamps go green")
def rod(p, a):
    lead, tile = Mat("iron", "6c8078"), Mat("stone", "ccd8cc", "8a9a90", 0.2, 5)
    for i in range(4):
        for s in (-1, 1):
            x = -34 + i * 22 + a.sway(i * 0.25 + (s > 0) * 0.5, 3)
            p.tube([(x, s * 16), (x + 2, s * 28), (x + 8, s * 32)], [5, 4.4, 3.4], lead, 1)
    p.plate([(-50, -17), (38, -19), (48, -8), (48, 8), (38, 18), (-50, 17), (-56, 0)], lead, 4, 4)
    for i in range(10):
        x, y = -46 + (i % 5) * 17, -10 + (i // 5) * 12
        if a.x and i % 5 != 2:
            q = (x + (i // 5) * 8, y)
            p.pit([on(k * T / 6 + 0.5, 6.5, *q) for k in range(6)])
            p.lamp(q[0], q[1], 3, Lit("98ff9c"))
            p.plate([on(k * T / 6 + i, 7, x + i % 3 * 5, (44 + i % 2 * 9) * (1 if i > 4 else -1)) for k in range(6)], tile, 1, 2)
            continue
        p.plate([on(k * T / 6 + 0.5, 7.6, x + (i // 5) * 8, y) for k in range(6)], tile, 10, 2)
        p.pit([on(k * T / 6 + 0.5, 4, x + (i // 5) * 8, y) for k in range(6)])
        if a.w or a.x:
            p.lamp(x + (i // 5) * 8, y, 2, Lit("98ff9c"))
    t = 0.42 + a.s * 0.5 - a.w * 0.2
    l = 40 + a.w * 18 + a.x * 14
    b = (28, 12)
    p.tube([on(t + math.pi, 42, *b), on(t, 14, *b)], [7, 7], tile, 18, smooth=False)
    p.tube([on(t, 12, *b), on(t, l, *b)], 4.6, Lit("7cf48c"), 20, smooth=False)
    p.tube([on(t, l, *b), on(t, l + 7, *b)], [5.4, 5], lead, 21, smooth=False)
    for d in (-34, -18, -2, 10):
        q = on(t, d, *b)
        p.line([on(t + 1.57, -7, *q), on(t + 1.57, 7, *q)], -0.4)
    p.plate([(34, -24), (52, -22), (58, -12), (54, -4), (38, -4)], tile, 14, 3)
    p.lamp(52, -13, 2.4, Lit("98ff9c"))
    p.tube([(40, -22), (30, -36), (36, -46)], 1.3, lead, 16)


@boss("ember/purge", "The Purge Valve", 176, DARK, SUN, plan="Knot of pipes", outline="Pipes of every width tied in a knot, three open ends pointing different ways, one red handwheel", uneven="Three nozzles of three sizes; the biggest points forward and to the left", stuff="Lagged pipe, brass flanges, scale, steam",
      who="Pressure has to go somewhere. It is always looking for somewhere", shows="The nozzle that shakes is the one that will blow", idle="Something knocks inside, travelling from pipe to pipe", walk="It drags itself round by whichever pipe is empty", wind="The wheel spins shut", strike="One nozzle, then the next, then the last", hurt="A jet from a seam",
      broken="The wheel comes off and all three blow at once, turning it", death="A long sigh")
def purge(p, a):
    pipe, lag, brass = Mat("iron", "847c7c", "94502c", 0.3), Mat("cloth", "c8b494"), Mat("iron", "d8a048")
    r = a.sway(0, 2) + a.w * 3 - a.s * 3
    runs = [([(-40, 30), (-44, 4), (-22, -16), (8, -10), (22, 10)], 8, pipe, 2), ([(-50, -26 + r), (-24, -30), (0, -26), (12, -4), (2, 20), (-20, 28)], 6, lag, 6),
            ([(34, -46), (24, -26), (2, -6), (-18, 6), (-34, 14)], 10, pipe, 10), ([(-8, 44 - r), (4, 28), (24, 20), (30, 0), (14, -16), (-10, -18)], 6.5, brass, 14), ([(60, 26), (40, 18), (18, 14), (-4, 2), (-26, -8)], 8, pipe, 18)]
    for pts, w, m, z in runs:
        w += a.w * 2  # pressure
        p.tube(pts, w, m, z)
        line = curve(pts, step=6)
        for k in (5, len(line) // 2, len(line) - 6):
            (x, y), (x2, y2) = line[k], line[k + 1]
            t = math.atan2(y2 - y, x2 - x)
            p.tube([on(t + 1.57, w + 1.4, x, y), on(t - 1.57, w + 1.4, x, y)], 2.4, brass if m is not brass else pipe, None, smooth=False)
    for (x, y), t, w in (((34, -46), -1.05, 14), ((60, 26), 0.4, 11), ((-50, -26 + r), 2.95, 9)):
        p.move(x, y, t)
        p.plate([(-6, -w * 0.7), (8, -w), (14, -w), (14, w), (8, w), (-6, w * 0.7)], pipe, 24, 3)
        p.pit([(11, -w + 3), (16, -w + 3), (16, w - 3), (11, w - 3)])
        p.line([(10, -w + 4), (10, w - 4)], HEAT if a.w or a.s else 0.3, 1 + int(a.w * 3))
        if a.s or a.x:
            p.plate([(13, -w + 3), (18, -w), (25, -w * 0.5), (22, 0), (26, w * 0.3), (18, w), (13, w - 3)], Lit("ffb468"), 23, smooth=True, puff=0.2)
        p.move()
    for i, (x, y) in enumerate(((-40, 32), (-8, 46 - r))):
        p.plate([(x - 9, y - 4), (x + 9, y - 4), (x + 9, y + 6), (x - 9, y + 6)], DIM, 6, 2)
    t = a.w * 2.4 + a.s * 3
    red = Mat("iron", "a8482c")
    if a.x:
        p.oval(-2, 0, 6, 6, DIM, 32, high=0.3)
        p.pit([on(k * T / 6, 4, -2, 0) for k in range(6)])
    p.shift(a.x * -34, a.x * 42)
    p.tube([on(k * T / 12, 12, -2, 0) for k in range(13)], 2.2, red, 34)
    for k in range(4):
        p.tube([(-2, 0), on(k * T / 4 + t + 0.3, 11, -2, 0)], 1.6, red, 33, smooth=False)
    p.oval(-2, 0, 3.4, 3.4, brass, 37, high=0.8)


@boss("ember/foreman", "The Foreman", 176, DARK, SUN, plan="Heavy man with a piston arm", outline="Enormous shoulders under a hard hat, one arm a drop hammer that reaches the ground", uneven="Right arm: the hammer. Left arm: ordinary, with a rolled drawing in the fist", stuff="Scorched leather, orange paint, blackened steel",
      who="The shift ends when it says so", shows="The hammer rises as high as the shock ring will be wide", idle="It checks its watch. The watch has stopped", walk="It walks and the hammer walks beside it like a dog", wind="The piston hisses up, notch by notch", strike="Down", hurt="It writes you up", broken="The hat comes off; the head under it is a steam gauge in the last quarter", death="It punches out")
def foreman(p, a):
    skin, hide, orange = Mat("hide", "b07850"), Mat("hide", "7c5038", "4c3430", 0.3), Mat("iron", "d87c34", "6c3c2c", 0.26, 6)
    for i, s in ((0, -1), (0.5, 1)):
        p.oval(4 + a.sway(i, 8), s * 13, 13, 8, Mat("hide", "4c3c38"), 1)
    p.plate([(-24, -26), (4, -34), (22, -22), (24, 0), (20, 24), (2, 36), (-24, 28), (-32, 0)], hide, 3, smooth=True, puff=0.7)
    for y in (-13, 13):
        p.tube([(-26, y * 0.7), (0, y), (20, y * 0.9)], 2.6, orange, None, round_=0.5)
    p.tube([(4, -28), (24, -38), (38, -24)], [12, 10, 8], skin, 8)
    p.tube([(38, -34), (44, -10)], 4.4, Mat("paper", "7c9cb8"), 12, smooth=False)
    hand(p, (34, -28), 0.6, 10, skin, 4, 0.2, 2.2)
    z = a.w * 14 - a.s * 4
    p.tube([(2, 28), (16, 44)], [13, 11], DIM, 10, smooth=False)
    p.move(26 - a.w * 10 + a.s * 6, 46, -0.12)
    p.plate([(-14, -12), (8, -12), (8, 12), (-14, 12)], DIM, 16 + z, 3)
    for y in (-7, 7):
        p.tube([(-6, y), (30, y)], 3, Mat("iron", "c8c8cc"), 14 + z, smooth=False)
    p.plate([(22, -18), (44, -18), (50, -12), (50, 12), (44, 18), (22, 18)], orange, 18 + z, 4)
    p.plate([(42, -14), (52, -12), (52, 12), (42, 14)], DIM, 24 + z, 2)
    p.rivets([(28, -13), (28, 13), (38, -13), (38, 13)])
    p.move()
    if a.x:  # the hat, on the ground
        p.move(-34, -40, 0.8)
        p.plate([(-6, -13), (8, -14), (22, -8), (25, 0), (22, 8), (8, 14), (-6, 13), (-11, 0)], orange, 1, 2, smooth=True)
        p.oval(4, 0, 12, 11, DIM, 2, high=0.1)
        p.move()
        p.crack([(-20, -14), (-6, -22), (8, -18)], HEAT, 4)
        p.crack([(-22, 14), (-10, 22), (6, 20)], HEAT, 4)
    if a.x:
        p.oval(8, 0, 10, 10, DIM, 24, high=0.5)
        p.lamp(9, 0, 6, Lit("ffb040"))
        p.line([(9, 0), (13, 4)], "301414", 2)
    else:
        p.plate([(-6, -13), (8, -14), (22, -8), (25, 0), (22, 8), (8, 14), (-6, 13), (-11, 0)], orange, 22, 2, smooth=True)
        p.oval(4, 0, 12, 11, orange, 25, high=0.7)
        p.tube([(-8, 0), (15, 0)], 2, orange, 32)
        p.lamp(17, 0, 2, HEAT)


@boss("ember/crucible", "The Bellows", 192, DARK, SUN, plan="Accordion on legs", outline="A pleated lung that stretches to twice its length and ends in an iron nozzle", uneven="A patch on the right side leaks and makes it list; the feet on that side are braced wider", stuff="Oiled ox-hide pleats, oak boards, a scorched iron snout", who="It breathes for the Furnace. It has never taken a breath for itself",
      shows="You see it fill: full stretch is the end of the pull and the start of the blast", idle="In, out", walk="It inches along by breathing", wind="It fills, and dust runs towards it", strike="It folds flat and the nozzle roars", hurt="It coughs", broken="The patch goes, and every breath now pushes and pulls at once", death="Out")
def bellows(p, a):
    hide, oak, iron = Mat("hide", "a85c40"), Mat("wood", "94683c"), Mat("iron", "5c5860", "94502c", 0.3)
    f = 1 + a.w * 0.35 - a.s * 0.35 + a.sway(0, 0.05)
    x0, x1 = -50 * f, 18 * f
    for x, s, w in ((-40, -1, 30), (-40, 1, 36), (10, -1, 28), (10, 1, 38)):
        e = leg(p, (x * f, s * 16), s * 1.5, w * 0.6, 14, -s * 0.6 if x > 0 else s * 0.4, 5, iron, taper=0.8)
        p.oval(e[0], e[1], 6, 5, iron, 2)
    n = 9
    for i in range(n):
        k = i / (n - 1)
        x, w = x0 + (x1 - x0) * k, 29 - 13 * k + (2 if i % 2 else 0)
        h = (x1 - x0) / n * 0.62
        p.plate([(x - h, -w + 3), (x, -w - 2), (x + h, -w + 3), (x + h, w - 3), (x, w + 2), (x - h, w - 3)], hide, 5 + (n - i) * 0.4, h * 0.9)
    p.plate([(x0 - 10, -26), (x0 + 4, -31), (x0 + 6, 31), (x0 - 10, 26), (x0 - 14, 0)], oak, 14, 3, grain=T / 4)
    for y in (-14, 14):
        p.tube([(x0 - 8, y), (x0 - 20, y * 0.8)], 2.4, oak, 14, smooth=False)
    p.tube([(x0 - 20, -13), (x0 - 20, 13)], 2.6, oak, 15)
    p.plate([(x0 + 12, 12), (x0 + 34, 10), (x0 + 32, 26), (x0 + 14, 26)], Mat("cloth", "c4a884"), 18, 1.4)
    rows(p, x0 + 13, 13, x0 + 33, 12, 5, -0.5, 3)
    p.plate([(x1 - 4, -17), (x1 + 8, -14), (x1 + 8, 14), (x1 - 4, 17)], oak, 16, 3, grain=T / 4)
    p.tube([(x1 + 4, 0), (x1 + 20, 0), (x1 + 36, 1)], [12, 8, 6], iron, 14)
    p.tube([(x1 + 34, 1), (x1 + 40, 1)], [8, 8], iron, 16, smooth=False)
    p.pit([(x1 + 40, -4), (x1 + 48, -4), (x1 + 48, 6), (x1 + 40, 6)])
    p.line([(x1 + 38, -4), (x1 + 38, 5)], HEAT)
    for s in (-1, 1):
        p.lamp(x1 + 13, s * 6, 1.6, Lit("ffd070"))
    if a.x:
        p.tear([(x0 + 6, 9), (x0 + 40, 7), (x0 + 38, 44), (x0 + 6, 44)], -10, 15, 0.7, DIM)
        for i in range(4):
            p.tube([(x0 + 14 + i * 6, 20), (x0 + 10 + i * 9, 38), (x0 + 6 + i * 11, 48 + i % 2 * 8)], [4, 3, 0.8], Lit("ffa850"), 20)
        p.crack([(x0 + 4, -22), (x0 + 20, -16), (x0 + 38, -20)], HEAT, 4)


@boss("tyrant", "The Furnace Tyrant", 240, DARK, SUN, plan="Walking blast furnace", outline="A leaning tower of brick and iron on knuckles, three chimneys at one shoulder, one arm twice the other", uneven="Left shoulder: chimneys. Left arm: a crane with a ladle. Right arm: a forging hammer cast in one piece with the fist",
      stuff="Firebrick, riveted iron, slag run down the front, a white-hot tap hole", who="The refinery's owner, foreman and only customer. It makes the parts it is made of", shows="The slot in its chest is a gauge: when the light reaches the top the burning arm comes round",
      idle="A shovel of coal goes in by itself", walk="Knuckle, knuckle, and the towers sway", wind="The ladle dips into its own chest", strike="The ladle swings a ring of fire; the hammer answers", hurt="Bricks fall out and the light behind them is brighter",
      broken="Phase two: the chest doors open. Phase three: the iron shell sags and runs, and it fights as a shape of bright metal in a ruined frame", death="The fire goes out from the feet up. The last chimney smokes for a while")
def tyrant(p, a):
    brick, iron, bright = Mat("scale", "a85c40", "5c3c38", 0.3, 9), Mat("iron", "66626c", "94502c", 0.34, 9), Mat("iron", "b8b4b4", "a86034", 0.3, 7)
    for i, (x, s) in enumerate(((-34, -1), (-34, 1))):
        p.plate([(x - 16 + a.sway(i * 0.5, 5), s * 14), (x + 14 + a.sway(i * 0.5, 5), s * 16), (x + 16 + a.sway(i * 0.5, 5), s * 38), (x - 14 + a.sway(i * 0.5, 5), s * 38)], iron, 1, 4)
    # hammer arm
    d = -16 * a.w + 14 * a.s
    k, h = (14 + d * 0.5, 62), (56 + d, 52)
    p.tube([(-8, 36), k], [17, 14], iron, 8, smooth=False)
    p.tube([k, h], [14, 12], bright, 10, smooth=False)
    p.oval(k[0], k[1], 14, 14, iron, 18, high=0.5)
    p.rivets([on(i * T / 8, 10, *k) for i in range(8)])
    p.plate([(h[0] - 10, h[1] - 20), (h[0] + 16, h[1] - 24), (h[0] + 28, h[1] - 16), (h[0] + 28, h[1] + 14), (h[0] + 14, h[1] + 22), (h[0] - 12, h[1] + 18)], iron, 22, 6)
    p.plate([(h[0] + 18, h[1] - 18), (h[0] + 30, h[1] - 14), (h[0] + 30, h[1] + 12), (h[0] + 18, h[1] + 16)], bright, 30, 3)
    for i in range(3):
        p.seam([(h[0] - 6, h[1] - 10 + i * 10), (h[0] + 14, h[1] - 12 + i * 10)])
    # the tower
    p.plate([(-52, -26), (-30, -44), (6, -46), (34, -34), (42, -8), (40, 20), (26, 40), (-8, 46), (-38, 36), (-54, 8)], brick, 6, 9, puff=0.0)
    p.plate([(-40, -20), (-22, -34), (4, -34), (26, -24), (32, -4), (30, 16), (18, 30), (-6, 34), (-30, 26), (-42, 4)], iron, 18, 5)
    p.rivets([on(i * T / 12, 29, -5, 0) for i in range(12)])
    for i, q in enumerate(([(-44, -38), (-20, -46)], [(-52, 14), (-40, 34)])):
        p.line(q, 0.2, 2)
    # open throat of the furnace, and the slot down the front
    o = 1 + a.x * 0.35 + a.w * 0.1
    p.plate([on(i * T / 10, (17 + (i * 3 % 4)) * o, -8, 1) for i in range(10)], DIM, 26, 3)
    p.plate([on(i * T / 10, (12 + (i * 3 % 4)) * o, -8, 1) for i in range(10)], Lit("ffa040"), 24, smooth=True, puff=0.3)
    for i in range(5):
        q = on(i * 1.9, 6 * o, -8, 1)
        p.plate([on(j * T / 5 + i, 4, *q) for j in range(5)], Mat("stone", "3c2c30"), 25, 1.5)
    for y in (-9, 0, 9):
        p.plate([(12, y - 3), (30 - abs(y) * 0.3, y - 3), (30 - abs(y) * 0.3, y + 3), (12, y + 3)], Lit("ffb850") if a.w or a.x or y == 0 else Mat("iron", "3c343c"), 25, 1)
    for i, (x, y) in enumerate(((36, 12), (40, 2), (30, 26))):  # slag has run down
        p.tube([(x - 8, y), (x + 2, y + 2), (x + 10, y + 1 + i)], [6, 5, 3.4], SLAG, 22)
        p.line([(x - 4, y), (x + 6, y + 1)], HEAT)
    # chimneys
    for i, (x, y, r) in enumerate(((-36, -44, 12), (-14, -54, 10), (-52, -28, 9))):
        t = on(-2.0 - i * 0.1, 12, x, y)
        p.tube([(x, y), t], [r, r * 0.9], brick, 24, smooth=False)
        p.oval(t[0], t[1], r + 1, r + 1, iron, 36, high=0.2)
        p.pit([on(j * T / 9, r - 3, *t) for j in range(9)], True)
        p.line([on(1, 3, *t), on(2.4, 4, *t)], HEAT)
    # crane arm with the ladle
    b = -0.75 - a.w * 0.5 + a.s * 1.1
    e = on(b, 40, 14, -40)
    p.tube([(4, -34), (14, -44)], [12, 9], iron, 20, smooth=False)
    p.tube([(12, -42), e], [6, 5], PAINT, 24, smooth=False)
    q = on(b + 0.75, 26, *e)
    p.tube([e, q], [4.6, 3.6], PAINT, 23, smooth=False)
    p.oval(e[0], e[1], 6, 6, DIM, 30, high=0.5)
    p.plate([(q[0] - 12, q[1] - 10), (q[0] + 6, q[1] - 14), (q[0] + 17, q[1] - 2), (q[0] + 14, q[1] + 10), (q[0] - 6, q[1] + 13), (q[0] - 15, q[1] + 3)], DIM, 26, 4, smooth=True)
    p.plate([(q[0] - 8, q[1] - 6), (q[0] + 5, q[1] - 9), (q[0] + 13, q[1] - 1), (q[0] + 9, q[1] + 7), (q[0] - 5, q[1] + 8), (q[0] - 10, q[1] + 2)], Lit("ffb040"), 27, smooth=True, puff=0.3)
    # a small head, low, under the iron brow
    p.plate([(30, -14), (48, -12), (56, -3), (54, 8), (44, 12), (30, 10)], iron, 28, 4)
    p.plate([(40, -13), (56, -10), (58, -4), (42, -3)], bright, 33, 2)
    p.lamp(50, 1, 2.2, Lit("fff0a0"))
    p.lamp(47, 7, 1.6, Lit("fff0a0"))
    if a.x:
        p.tear([(-62, 6), (-34, 10), (-16, 30), (-20, 56), (-62, 56)], -9, 9, 0.2, Lit("ff9838"))
        p.crack([(8, -44), (14, -34), (30, -30), (40, -14)], HEAT, 4)


@boss("ember/decks", "Crane Nine", 168, DARK, SUN, plan="Half-tracked crane", outline="A boom as long as the machine is wide, on one track and two stilts", uneven="The right track is long gone; two jacks do its walking. The cab hangs off the left shoulder", stuff="Worn yellow paint, rust, concrete counterweights", who="It is still unloading. The ship left in another century",
      shows="The hook hangs over the next place something will drop", idle="The boom drifts, corrects itself", walk="The track rolls, the stilts step, the whole deck twists", wind="The boom swings out and the claw opens", strike="The claw lets go", hurt="A cable sings", broken="The boom folds and it uses it as a flail", death="It sets the load down gently, then itself")
def crane(p, a):
    paint = Mat("iron", "d09a34", "7c4426", 0.34, 8)
    iron, dark = Mat("iron", "5c5a60", "7a4428", 0.34, 6), Mat("iron", "47454f")
    # left side still has its track, the right walks on two stilts
    p.plate([(-34, -36), (30, -36), (36, -31), (36, -21), (30, -17), (-34, -17), (-39, -22), (-39, -31)], dark, 2)
    for i in range(13):
        x = -35 + (i * 5.6 + a.t * 5.6) % 72
        p.line([(x, -35), (x, -18)], 0.28)
        p.line([(x + 1.4, -35), (x + 1.4, -18)], -0.3)
    for i, x in enumerate((-22, 16)):
        lift = a.sway(i * 0.5, 4)
        f = leg(p, (x, 14), 1.15 + i * 0.25, 17, 17, -0.5 + 0.2 * i, 4.6, iron, dark)
        p.plate([(f[0] - 7 + lift, f[1] - 4), (f[0] + 7 + lift, f[1] - 5), (f[0] + 9 + lift, f[1] + 3), (f[0] - 6 + lift, f[1] + 5)], iron, None, 2)
    p.plate([(-32, -20), (20, -20), (27, -12), (27, 12), (16, 19), (-26, 19), (-34, 10)], iron, 6, 2.5)
    p.seam([(-30, -4), (24, -4)])
    p.rivets([(x, -16) for x in range(-26, 20, 8)] + [(x, 15) for x in range(-22, 16, 8)])
    # counterweights, stacked crooked
    for i, (x, y) in enumerate(((-40, 3), (-36, 1), (-31, 4))):
        p.plate([(x - 5, y - 17), (x + 5, y - 16), (x + 5, y + 16), (x - 5, y + 17)], Mat("stone", "6e6a66", "3c3430", 0.3, seed=i), 8 + i * 2, 1.6)
    # cab on the left shoulder
    p.plate([(6, -27), (25, -27), (30, -21), (30, -9), (6, -8)], paint, 12, 2.5)
    p.plate([(20, -24), (27, -23), (27, -13), (20, -12)], Mat("glass", "2c3440"), 14, 1)
    p.lamp(23.5, -18, 3.2, Lit("ffb030"))
    p.seam([(12, -26), (12, -9)])
    # turntable and boom
    p.oval(-4, 3, 13, 13, dark, 12, high=0.3)
    p.oval(-4, 3, 9, 9, iron, 14, high=0.3)
    b = 0.32 - a.w * 0.5 + a.s * 0.5
    p.move(-4, 3, b)
    for s in (-1, 1):
        p.tube([(-16, s * 6), (62, s * 3.4)], [2.4, 1.8], paint, 19, smooth=False)
    for i in range(9):
        x = -10 + i * 8
        w = 5.6 - i * 0.26
        p.tube([(x, -w), (x + 8, w)], 1.1, paint, 18, smooth=False)
        p.tube([(x, w), (x + 8, -w)], 1.1, paint, 18, smooth=False)
    p.plate([(-24, -8), (-12, -8), (-12, 8), (-24, 8)], paint, 21, 2)
    p.plate([(56, -6), (66, -4), (66, 4), (56, 6)], iron, 21, 1.5)
    r = 62
    g = 7 + a.w * 4 - a.s * 4
    for t in (0.5, 2.6, 4.7):  # three jaws hang from the end
        p.tube([(r, 0), on(t, g, r, 0), on(t + 0.5, g * 1.75, r, 0)], [3.4, 3, 1], dark, 15)
    p.oval(r, 0, 4, 4, iron, 24)
    p.move()
    if a.x:
        p.move(-4, 3, b)
        p.tear([(30, -12), (84, -18), (84, 18), (30, 12)], -20, 24, 1.9)
        chain(p, [(30, 0), (36, 12), (28, 20)], dark, 2.4)
        p.move()
        p.crack([(-28, -14), (-12, -8), (-20, 10)], "ff8a30", 4)
