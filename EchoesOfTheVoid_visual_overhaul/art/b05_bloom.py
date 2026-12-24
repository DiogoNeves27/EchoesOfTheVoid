from ink import *
from roster import boss

DARK, SUN = "10201c", "fff8c4"
LEAF = Mat("moss", "6c9c48", "a4c45c", 0.3, 5)
BARK = Mat("wood", "7c5c40", "5e8c44", 0.32, 5)
THORN = Mat("bone", "e4d8a8")
VINE = Mat("chitin", "5c8c44")


@boss("bloom/fords", "Old Fordback", 184, DARK, SUN, plan="Tortoise with a ford on its back", outline="A broad shell carrying stepping stones, a rotted jetty and half a hut, a beak far out in front", uneven="The hut and jetty hang off the left; the right side of the shell is worn into a path", stuff="Horn plates under moss, river stones, wet timber",
      who="People used to cross on it. It still waits at the bank every evening", shows="The stones on its back sink in the order the rings will come", idle="It holds very still when birds land", walk="So slow that you notice only when you are cornered", wind="It draws in its legs and lifts", strike="It drops, and the ground carries the blow in rings",
      hurt="Water runs from the moss", broken="The hut goes, the shell cracks along the path, and it is angry for the first time", death="It walks into the river and stops halfway, where it always did")
def fordback(p, a):
    skin, shell = Mat("hide", "7c8858"), Mat("chitin", "8a7a4c", "5e8c40", 0.44, 9)
    for x, s, i in ((26, -1, 0), (24, 1, 0.5), (-34, -1, 0.5), (-32, 1, 0)):
        d = a.sway(i, 5) * (1 - a.w)
        p.tube([(x * 0.8, s * 26), (x + d, s * (44 - a.w * 10)), (x + 9 + d, s * (50 - a.w * 12))], [11, 9, 8], skin, 1)
        claws(p, (x + 10 + d, s * (50 - a.w * 12)), 0.3 * s, 3, 9, 2, THORN, 0.4)
    p.tube([(-48, 2), (-64, 6 + a.sway(0, 3))], [6, 1.5], skin, 1)
    n = -a.w * 14 + a.s * 6
    p.tube([(34, 0), (52 + n, 3), (64 + n, 2)], [13, 10, 9], skin, 3)
    p.plate([(56 + n, -9), (68 + n, -9), (80 + n, 0), (84 + n, 6), (72 + n, 9), (58 + n, 11)], skin, 10, smooth=True, puff=0.8)
    p.plate([(70 + n, -5), (80 + n, 0), (84 + n, 6), (72 + n, 6)], THORN, 16, smooth=True, puff=0.6)
    p.lamp(66 + n, -5, 1.4, Lit("c8f070"))
    p.lamp(66 + n, 8, 1.4, Lit("c8f070"))
    p.plate([(-52, 0), (-44, -26), (-16, -40), (16, -38), (38, -22), (44, 2), (36, 26), (12, 38), (-20, 38), (-46, 24)], shell, 8, smooth=True, puff=0.55)
    for q in ([(-18, -36), (-10, -12), (-20, 14), (-12, 36)], [(14, -36), (20, -10), (12, 14), (18, 34)], [(-50, -6), (-10, -12), (20, -10), (42, -6)], [(-48, 12), (-20, 14), (12, 14), (38, 16)]):
        p.seam(q)
    for i, (x, y) in enumerate(((30, 18), (17, 27), (2, 22), (-12, 28), (-27, 20))):
        p.oval(x, y, 7, 6, Mat("stone", "9a9c94", "5e8c40", 0.2), 28 - a.w * i, a=i, high=0.4)
    if not a.x:
        for i in range(5):  # jetty and hut
            p.plate([(-30 + i * 7, -58), (-25 + i * 7, -58 + i % 2 * 2), (-25 + i * 7, -30), (-30 + i * 7, -30)], BARK, 26, 1)
        p.plate([(-24, -32), (2, -34), (3, -10), (-23, -8)], BARK, 32, 7, grain=T / 4)
        p.seam([(-23, -20), (2, -22)])
        p.pit([(-4, -28), (2, -29), (2, -24), (-4, -23)])
    if a.x:
        p.tear([(-60, 11), (-20, 15), (12, 12), (50, 14), (50, 46), (-60, 46)], -2, 9, 0.05, Mat("flesh", "a8483c"))
        p.crack([(-12, -38), (-8, -20), (4, -6), (0, 10)], "c8583c", 4)
        for i, (x, y) in enumerate(((-34, -52), (-18, -60), (2, -54), (18, -58), (-8, -48), (30, -48))):
            p.move(x, y, i * 1.3)
            p.plate([(-9, -2.5), (9, -2.5), (8, 2.5), (-9, 2.5)], BARK, 26, 1)
            p.move()


@boss("bloom/canopy", "The Hanging Queen", 192, DARK, SUN, plan="Long-jawed spider", outline="Four long legs stretched ahead, four folded behind, a slim body like a dagger and a bundle of silk on one side", uneven="She carries her silk and her brood under the left legs only; one right leg is missing", stuff="Plum velvet, cream bands, wet silk",
      who="Every thread here leads to her, and she has a reason for each", shows="The threads she plucks are the lines of the net, drawn before they cut", idle="She plucks a thread and waits for the answer", walk="Sideways along lines you cannot see", wind="All front legs are laid on one thread", strike="The thread snaps tight",
      hurt="She drops a hand's width and catches herself", broken="The bundle opens and the young run down the threads", death="Her own web takes her weight, then does not")
def queen(p, a):
    velvet, band, silk = Mat("fur", "8c4a7c"), Mat("fur", "e0ccb0"), Mat("cloth", "e8e8dc")
    legs = [((12, -6), (44, -26), (84, -14 - a.w * 8)), ((10, -7), (30, -38), (70, -42)), ((-8, -6), (-30, -34), (-66, -30)), ((-10, -5), (-34, -18), (-78, -12)),
            ((12, 6), (46, 20), (84, 6 + a.w * 8)), ((10, 7), (34, 36), (72, 36)), ((-9, 6), (-32, 26), (-74, 22))]
    for i, (r, k, f) in enumerate(legs):
        d = a.sway(i * 0.3, 3)
        p.tube([r, (k[0], k[1] + d)], [4, 3], velvet, 6, smooth=False)
        p.tube([(k[0], k[1] + d), (f[0] + a.s * 6 * (f[0] > 0), f[1])], [3, 1], velvet, 7, smooth=False)
        for t in (0.0, 0.45):
            q = (k[0] + (f[0] - k[0]) * t, k[1] + d + (f[1] - k[1] - d) * t)
            p.tube([q, (q[0] + (f[0] - k[0]) * 0.09, q[1] + (f[1] - k[1]) * 0.09)], 3.2 - t * 2, band, None)
    for i in range(3):
        p.plate([on(k * T / 8, 14 - i * 2 + k % 2 * 2, -24 + i * 14, -22 - i * 5) for k in range(8)], silk, 10 + i, smooth=True, puff=0.7)
        p.line([(-34 + i * 14, -26 - i * 5), (-14 + i * 14, -18 - i * 5)], -0.2)
    p.plate([(-4, -7), (-20, -12), (-40, -10), (-62, 0), (-40, 10), (-20, 12), (-4, 7)], velvet, 14, smooth=True, puff=0.9)
    for x in (-18, -28, -38):
        p.line([(x, -9), (x - 5, 0), (x, 9)], "f0dcb8", smooth=True)
    p.oval(6, 0, 12, 9, velvet, 16, high=0.8)
    for s in (-1, 1):
        p.tube([(15, s * 3), (28, s * (7 + a.w * 4)), (40, s * 2)], [4, 3, 0.8], THORN, 14)
    for x, y in ((13, -4), (13, 4), (15, -1.5), (15, 2)):
        p.lamp(x, y, 1, Lit("d0f070"))
    if a.x:
        p.pit([on(k * T / 8, 10 + k % 2 * 3, -14, -27) for k in range(8)], True)
        p.under = True
        for i in range(7):
            t = -2.9 + i * 0.42
            p.tube([on(t, 10, -12, -28), on(t, 44 + i * 5 % 3 * 7, -12, -28)], 0.8, silk, 0.5, smooth=False)
        p.under = False
        for i in range(16):  # the young
            q = on(-2.9 + i % 7 * 0.42, 20 + (i * 11 % 34), -12, -28)
            for s in (-1, 1):
                p.tube([on(i + s * 1.2, 5, *q), q, on(i + s * 1.9, 5, *q)], 0.8, velvet, 24, smooth=False)
            p.oval(q[0], q[1], 3.2, 2.4, band if i % 4 == 0 else velvet, 26, a=i)


@boss("bloom/crystal", "The Choirstone", 180, DARK, SUN, plan="Slug with an organ", outline="A slow soft body under a rank of crystal pipes, tall at the back and small toward the head", uneven="The pipes lean left like a broken comb; some are missing and those notes with them", stuff="Milk-blue flesh, clear blue crystal, damp stone",
      who="The cavern sings when it moves. It moves so that the cavern sings", shows="Pipes light in the order the rays will leave it", idle="One low note, felt more than heard", walk="A hand's width at a time, on its own wet track", wind="Pipes light from small to large", strike="A chord, one ray to a pipe",
      hurt="A sour note", broken="The tall pipes fall and lie round it, still sounding", death="The note stops, and you notice how long it had been going")
def choir(p, a):
    flesh, foot = Mat("flesh", "9cacd8"), Mat("hide", "6c78a8")
    w = a.sway(0, 2)
    p.plate([(-66, 2 + w), (-50, -18), (-20, -24), (14, -20), (36, -14), (48, 0), (38, 16), (12, 24), (-20, 28), (-50, 20 + w)], foot, 1, smooth=True, puff=0.3)
    p.plate([(-54, 2 + w), (-40, -12), (-14, -17), (16, -14), (40, -8), (46, 2), (34, 12), (8, 17), (-20, 18), (-44, 12)], flesh, 5, smooth=True, puff=0.7)
    for s, l in ((-1, 16), (1, 12)):
        p.tube([(38, s * 5), (52, s * 10 + w), (52 + l * 0.7, s * 14 + w)], [2.6, 1.8, 1.6], flesh, 9)
        p.lamp(52 + l * 0.7, s * 14 + w, 1.6, Lit("c0ffff"))
    pipes = [(-44, 44, 8), (-31, 52, 8), (-18, 40, 7), (-6, 34, 6.4), (15, 24, 5), (25, 17, 4)]
    for i, (x, l, r) in enumerate(pipes):
        lean = -1.9 + i * 0.09
        lean += (a.w * 0.16 - a.s * 0.1) * (i - 2.5)
        l *= 1 + a.w * 0.14
        if a.x and i < 3:  # the tall ones have fallen
            x, lean = ((-46, 1.9), (-8, 2.5), (-30, 0.75))[i]
        tip = on(lean, l, x, 6)
        b = lean + math.pi / 2
        base = (x, 8 + a.x * (i < 3) * 10)
        q = [on(b, r, *base), on(b, r, *on(lean, l - r, *base)), on(lean, l + 3, *base), on(b, -r, *on(lean, l - r, *base)), on(b, -r, *base), on(lean, -5, *base)]
        p.plate(q, Mat("glass", "8cb4f0" if i % 2 else "a4d0f4"), 16 + (6 - i), 4)
        p.seam([base, on(lean, l - r, *base)])
        if a.w or a.s or i == 1:
            p.line([on(lean, 6, *base), on(lean, l - r - 2, *base)], Lit("d8ffff"), 1 if a.x or not (a.w or a.s) else 3)
        if a.s:
            p.tube([on(lean, l + 4, *base), on(lean, l + 20, *base)], [2.2, 0.8], Lit("d8ffff"), 30, smooth=False)
    for x, y in ((4, 9), (-38, 14)):
        p.plate([on(k * T / 5, 6, x, y) for k in range(5)], Mat("glass", "6c84c8"), None, 3)


@boss("bloom/rot", "Father Spore", 208, DARK, SUN, plan="Fungus abbot", outline="A huddle of overlapping caps, one enormous and tipped like a hat, with a beard of roots", uneven="The great cap leans over the right side; on the left the small caps grow up the arm", stuff="Suede-brown caps, pale gills, white mould thread",
      who="Kind, and quite sure that you will be happier as soil", shows="Caps swell before they shed; the spots that will rain are under the widest", idle="A slow breath, and dust in the light", walk="It shuffles and leaves a ring of small caps", wind="The great cap draws down over its face", strike="The cap lifts and the spores roll out",
      hurt="A cap tears and shows white", broken="Every cap opens at once and it can be heard counting its congregation", death="It sinks into itself; by morning there would be a circle of new ones")
def spore(p, a):
    cap, gill, stalk = Mat("hide", "b08050", "e0c89c", 0.24, 5), Mat("paper", "e8dcc0"), Mat("wax", "dcd0b0")
    pu = 1 + a.w * 0.12 + a.sway(0, 0.02)
    for i in range(7):
        t = -0.7 + i * 0.25
        p.tube([(12, i * 3 - 9), on(t, 24, 10, 0), on(t + a.sway(i * 0.2, 0.1), 36 + i % 3 * 5, 10, 0)], [3, 2, 0.8], stalk, 2)
    for i, (x, y, r) in enumerate(((-52, -30, 10), (-62, -44, 8), (-70, -58, 6), (-80, -66, 4))):  # what grows where it has walked
        p.oval(x, y + a.sway(i * 0.2, 1), r, r * 0.9, gill, 2, high=0.1)
        p.oval(x - 1, y - 1, r * 0.9, r * 0.8, cap, 3, a=i, high=0.7)
    p.tube([(-30, -10), (-50, -28), (-66, -50), (-80, -66)], [6, 4, 2.4, 1], stalk, 1)
    p.tube([(10, 26), (30, 38), (46, 34)], [6, 4.4, 3], stalk, 18)
    p.tube([(20, 44), (76, 22)], [2.6, 2.2], Mat("wood", "6c5040", "5e8c44", 0.3), 19, smooth=False)
    p.oval(77, 21, 8, 7, cap, 21, high=0.8)
    p.tube([(-26, 4), (-8, 0), (12, 0)], [17, 19, 14], stalk, 3)
    p.tube([(0, -14), (12, -28), (28, -30)], [7, 6, 4], stalk, 5)
    claws(p, (28, -30), 0.2, 3, 10, 2, stalk, 0.5)
    for i, (x, y, r) in enumerate(((-34, -10, 14), (-22, -24, 13), (-6, -26, 11), (6, -32, 8), (17, -36, 6), (-40, 8, 11), (-30, 24, 12))):
        r *= pu
        p.oval(x, y, r, r * 0.9, gill, 8 + i, high=0.1)
        p.oval(x - 1, y - 1, r * 0.92, r * 0.82, cap, 9 + i, a=i, high=0.7)
    p.plate([on(k * T / 14, (31 + (k * 7 % 5)) * pu, -4, 12) for k in range(14)], gill, 20, 2, smooth=True)
    p.plate([on(k * T / 14, (28 + (k * 7 % 5)) * pu, -6, 11) for k in range(14)], cap, 22, smooth=True, puff=0.55)
    for x, y, r in ((-16, 4, 4), (2, 18, 5), (-6, -8, 3), (8, 4, 3), (-18, 20, 3)):
        p.oval(x, y, r, r, stalk, None, high=0.2)
    p.pit([(24, 4), (32, 0), (33, 10), (26, 14)], True)
    p.lamp(28, 4, 1.2, Lit("ffb8e0"))
    p.lamp(28, 10, 1.2, Lit("ffb8e0"))
    if a.x:
        for i, (x, y, r) in enumerate(((-34, -10, 14), (-22, -24, 13), (-6, -26, 11), (6, -32, 8), (17, -36, 6), (-40, 8, 11), (-30, 24, 12), (-6, 11, 26))):
            p.plate([on(k * T / 12 + i, r * (0.86 if k % 2 else 0.66), x, y) for k in range(12)], gill, None, 1.4)
            for k in range(6 if r < 20 else 14):
                t = k * T / (6 if r < 20 else 14) + i
                p.line([on(t, r * 0.25, x, y), on(t, r * 0.66, x, y)], -0.4)
            p.lamp(x, y, max(1.6, r * 0.14), Lit("ffb8e0"))
        p.pit([(24, 4), (32, 0), (33, 10), (26, 14)], True)
        p.lamp(28, 4, 1.2, Lit("ffb8e0"))
        p.lamp(28, 10, 1.2, Lit("ffb8e0"))


@boss("bloom/delta", "Old Thornback", 208, DARK, SUN, plan="River crocodile with a dam", outline="A long low reptile with a logjam piled between its shoulders", uneven="The dam has slid to the right side; thorn bushes have rooted down the left of the tail", stuff="Grey-green armoured skin, driftwood, thorn canes",
      who="The river bends where it lay down. It considers this settled", shows="Logs roll off the pile one behind another and become its walls", idle="One eye opens", walk="It lies still until it does not", wind="It arches and the pile shifts", strike="A lunge, and the logs roll the other way", hurt="Splinters", broken="The dam bursts: water and logs both ways, and the animal under it is quick",
      death="It lies down across the ford, and the river goes round")
def thornback(p, a):
    skin, log = Mat("scale", "7a9058", "5c7044", 0.3), Mat("wood", "8c6444", "6a9a4c", 0.2, 4)
    w = a.sway(0, 5)
    for x, s, i in ((22, -1, 0), (20, 1, 0.5), (-26, -1, 0.5), (-28, 1, 0)):
        e = leg(p, (x, s * 12), s * (1.2 if x > 0 else 1.9) + a.sway(i, 0.2), 15, 14, -s * 0.9, 6, skin, taper=0.7)
        claws(p, e, s * 0.4, 4, 8, 1.6, THORN, 0.4)
    p.tube([(-88, 24 + w), (-72, 10 + w), (-50, 0), (-24, 0), (6, 0), (30, 0), (40, 0)], [1.5, 6, 11, 18, 19, 14, 11], skin, 3)
    g = 0.05 + a.w * 0.24 - a.s * 0.05
    for s in (-1, 1):
        p.move(38, 0, s * g)
        p.plate([(-6, s * 12), (6, s * 13), (26, s * 7), (46, s * 6), (52, s * 2), (50, -s * 1), (0, -s * 2)], skin, 8 + s, smooth=True, puff=0.55)
        for i in range(5):
            p.tube([(12 + i * 8, s * (11 - i)), (14 + i * 8, s * (14 - i))], [1.7, 0.6], THORN, 8)
    p.move()
    for s in (-1, 1):
        p.oval(44, s * 7, 4.4, 4, skin, 20, high=0.8)
        p.lamp(45, s * 7.5, 1.6, Lit("ffd860"), 1)
    for i in range(9):
        for s in (-1, 1):
            x = -72 + i * 9
            p.tube([(x, s * (3 + i * 0.5) + (10 + w) * max(0, (4 - i) / 5)), (x - 6, s * (5 + i * 0.5) + (10 + w) * max(0, (4 - i) / 5))], [2.4, 0.8], THORN, 20)
    for i, (x, y, l, t) in enumerate(((-8, 22, 27, 0.1), (-4, 13, 30, -0.12), (2, 30, 22, 0.25), (-12, 4, 26, 0.2), (0, 18, 27, -0.35), (-6, -6, 20, 0.5))):
        if a.x:
            x, y, l, t = -40 + i * 16, (1 if i % 2 else -1) * (38 + i % 3 * 8), l * 0.6, t * 2 + 0.3
        a0, b0 = on(t + math.pi, l, x, y), on(t, l, x, y)
        p.tube([a0, b0], [5.4, 4.8], log, 24 + i * 3, smooth=False)
        p.oval(b0[0], b0[1], 3, 4.4, Mat("paper", "d8b47c"), None, a=t, high=0.1)
    for x, y, r in ((-44, -14, 9), (-58, -4, 8), (-34, -20, 7)):
        for k in range(6):
            p.tube([(x, y), on(k * 1.1 + 0.4, r + 5, x, y)], [1.6, 0.6], BARK, 22)
        p.plate([on(k * T / 7, r * (0.6 + k % 2 * 0.3), x, y) for k in range(7)], LEAF, 24, smooth=True, puff=0.5)
    p.lamp(-44, -14, 1.8, Lit("ffb8e0"))
    if a.x:
        p.under = True
        p.plate([(-52, -30), (-30, -56), (0, -44), (30, -60), (36, -30), (30, 30), (44, 52), (6, 48), (-20, 62), (-54, 44), (-40, 14)], Mat("glass", "4c8c94"), 0.5, smooth=True, puff=0.08)
        p.under = False
        for i in range(4):
            p.crack([(-24 + i * 9, -8), (-20 + i * 9, 6)], "c0584c", 3)


@boss("bloom/heart", "The First Thorn", 176, DARK, SUN, plan="Panther woven of briar", outline="A stalking cat whose muscles are twisted canes, one rose open on the shoulder", uneven="One rose, left shoulder; the right hind leg is still a root and pulls free at each step", stuff="Wine-red cane, bone thorns, one flower the colour of a wound's edge",
      who="The forest began here, out of spite", shows="Canes run ahead of it along the ground in the six directions they will strike", idle="The canes tighten", walk="It circles, and the root behind it ploughs a line", wind="It crouches and thorns stand up along the spine", strike="Canes out of the ground, then the animal over them",
      hurt="Sap, and a new thorn where it hurt", broken="It comes unwound: six whips and a rose", death="It takes root on the spot")
def thorn(p, a):
    cane, cane2 = Mat("chitin", "9c4868"), Mat("chitin", "6c3454")
    r = a.s * 12 - a.w * 6
    legs = [((22, -9), (34 + r, -24), (54 + r, -18)), ((20, 9), (28, 26), (44 + r, 24)), ((-28, -8), (-40, -26), (-24, -34)), ((-30, 8), (-46, 24), (-68, 38))]
    for i, q in enumerate(legs):
        for k in (-1.6, 1.6):
            p.tube([(q[0][0], q[0][1] + k), (q[1][0] + a.sway(i * 0.25, 3), q[1][1] - k), (q[2][0], q[2][1] + k * 0.6)], [5, 3.8, 2.6], cane if k > 0 else cane2, 2)
        if i < 3:
            claws(p, q[2], 0.1, 3, 9, 1.8, THORN, 0.45)
        else:
            for t in (2.0, 2.8, 3.6):
                p.tube([q[2], on(t, 14, *q[2])], [2.4, 0.7], BARK, 1)
    p.tube([(-36, 2), (-58, -8 + a.sway(0, 4)), (-76, -4 + a.sway(0.2, 6)), (-84, -16 + a.sway(0.3, 6))], [4, 3, 2.4, 0.8], cane, 3)
    for k in range(6):  # canes laid along the body, twisting over one another
        pts = [(-40 + i * 13.5, math.sin(i * 1.1 + k * T / 6) * (10 + 3 * math.sin(i * 0.9)) + a.x * (k - 2.5) * max(0, 3 - i) * 8) for i in range(6)]
        p.tube(pts, [2.6, 4.4, 5, 5, 4.8, 3.4], cane if k % 2 else cane2, 6 + k * 1.5)
    for i in range(10):
        q = (-36 + i * 7, math.sin(i * 2.2) * 7)
        p.tube([q, on(-1.2 - (i % 3) * 0.6 + (math.pi if i % 2 else 0), 8 + a.w * 5, *q)], [2, 0.6], THORN, 20)
    p.plate([(28 + r * 0.4, -9), (42 + r * 0.4, -10), (56 + r * 0.4, -4), (58 + r * 0.4, 3), (44 + r * 0.4, 10), (28 + r * 0.4, 9)], cane, 16, smooth=True, puff=0.8)
    for s in (-1, 1):
        p.tube([(34 + r * 0.4, s * 7), (26 + r * 0.4, s * 16)], [3.4, 0.8], cane2, 22)
        p.lamp(47 + r * 0.4, s * 4.5, 1.5, Lit("ffe080"))
        p.tube([(54 + r * 0.4, s * 2.5), (61 + r * 0.4, s * 3)], [1.8, 0.6], THORN, 18)
    for k, (n, d) in enumerate(((6, 13), (5, 9), (4, 5))):  # the rose
        for i in range(n):
            q = on(i * T / n + k * 0.5, d * 0.6, 12, -14)
            p.oval(q[0], q[1], d * 0.55, d * 0.45, Mat("cloth", ("d86c94", "ec94b0", "f8c4d0")[k]), 24 + k * 3 + (i % 2), a=i * T / n + k * 0.5 + 1.57, high=0.5)
    if a.x:
        for i, (t, l) in enumerate(((-1.9, 46), (-1.2, 40), (1.0, 38), (1.7, 46))):
            p.tube([(6, 0), on(t, l * 0.5, 6, 0), on(t + 0.5, l, 6, 0)], [4, 3, 0.8], cane if i % 2 else cane2, 22)
            for k in (0.5, 0.75):
                q = on(t + k * 0.4, l * k, 6, 0)
                p.tube([q, on(t + 1.6, 6, *q)], [1.8, 0.6], THORN, 24)
        for k, n in ((13, 7), (7, 5)):
            for i in range(n):
                q = on(i * T / n, k * 0.7, 6, 0)
                p.oval(q[0], q[1], k * 0.6, k * 0.5, Mat("cloth", "ec94b0" if k > 9 else "f8c4d0"), 40 - k, a=i * T / n + 1.57, high=0.5)


@boss("mother", "The Bloom Mother", 240, DARK, SUN, plan="Pitcher orchid lying on its side", outline="A deep pouch of a mouth under one great hooded petal, trailing seed pods and roots to one side", uneven="One petal is three times the size of the others and closes like a lid; all her pods hang on the left; the roots walk on the right",
      stuff="Waxy green-white petals veined with maroon, wet throat, brown seed pods", who="Patient, generous, hungry. Everything that grows here grew from something she ate", shows="Veins in the lip darken along the line of the pull; pods rattle before the seeds fly",
      idle="The hood breathes up and down", walk="Roots take hold ahead and haul the rest after them", wind="The hood lifts all the way and the throat opens", strike="The lip rolls in; the hood slams", hurt="A petal browns at the edge", broken="Phase two: she unfurls three more petals, uneven, and pulls harder. Phase three: the pouch splits and a tongue of roots comes out",
      death="She closes, petal by petal, into a seed the size of a man")
def mother(p, a):
    petal, vein, throat = Mat("wax", "b8c884"), Mat("wax", "d8dca8"), Mat("flesh", "a03c5c")
    pod, root, lip = Mat("wood", "a87848"), Mat("wood", "6a5040"), Mat("wax", "c86888")
    w = a.sway(0, 3)
    for i, (x, y, b, l) in enumerate(((-6, 34, 1.3, 40), (-30, 32, 1.9, 44), (12, 30, 0.9, 40), (-48, 20, 2.5, 38))):
        q = on(b + a.sway(i * 0.25, 0.15), l * 0.55, x, y)
        e = on(b - 0.5, l * 0.6, *q)
        p.tube([(x, y), q, e], [9, 6, 3], root, 1)
        for t in (-0.6, 0.1, 0.7):
            p.tube([e, on(b - 0.4 + t, 14, *e)], [2.4, 0.7], root, 1)
    back = [([(-20, -8), (-46, -30 + w), (-84, -34 + w), (-98, -14 + w), (-76, 0), (-40, 10)], petal, 2), ([(-24, 8), (-56, 14), (-88, 34 - w), (-72, 46 - w), (-40, 38), (-10, 24)], petal, 3)]
    if a.x:
        back += [([(0, 20), (4, 50), (26, 74), (44, 62), (36, 36), (22, 18)], petal, 2), ([(-10, -20), (-34, -52), (-62, -70), (-66, -48), (-44, -24)], petal, 2)]
    for q, m, z in back:
        p.plate(q, m, z, smooth=True, puff=0.25, grain=math.atan2(q[2][1] - q[0][1], q[2][0] - q[0][0]))
        for k in (0.3, 0.5, 0.7):
            p.line([q[0], (q[1][0] * (1 - k) + q[-2][0] * k, q[1][1] * (1 - k) + q[-2][1] * k), (q[2][0] * (1 - k) + q[3][0] * k, q[2][1] * (1 - k) + q[3][1] * k)], "8c4058", smooth=True)
    # pods on their stalks
    for i, (x, y) in enumerate(((-54, -44), (-34, -60), (-10, -66), (12, -58))):
        d = a.sway(i * 0.2, 2)
        p.tube([(-16, -14), ((x - 16) * 0.55, (y - 14) * 0.62), (x, y + d)], [4, 3, 2.4], VINE, 8)
        p.plate([(x - 8, y - 4 + d), (x, y - 14 + d), (x + 9, y - 3 + d), (x + 6, y + 9 + d), (x - 6, y + 8 + d)], pod, 10 + i, smooth=True, puff=0.8)
        for k in (-3, 1, 5):
            p.line([(x + k, y - 9 + d + abs(k)), (x + k, y + 6 + d)], -0.25)
    p.plate([(-44, -10), (-22, -26), (10, -30), (44, -28), (66, -14), (72, 6), (62, 24), (34, 34), (0, 32), (-34, 20)], petal, 10, smooth=True, puff=0.55)  # the pouch
    p.plate([(4, -20), (34, -24), (60, -14), (68, 5), (58, 20), (32, 26), (6, 20), (-4, 0)], lip, 24, smooth=True, puff=0.2)
    o = a.w * 5
    p.pit([(8, -10 - o), (32, -14 - o), (54, -8), (59, 4), (52, 13), (32, 17 + o), (10, 12 + o), (3, 1)], True)
    for i in range(9):
        q = on(-1.9 + i * 0.62, 20, 33, 3)
        q = (33 + (q[0] - 33) * 1.35, q[1] * 0.9)
        p.line([q, ((q[0] * 2 + 33) / 3, (q[1] * 2 + 3) / 3)], "a03c5c")
        p.tube([on(-1.9 + i * 0.62, 25, 33, 3), on(-1.9 + i * 0.62, 17, 33, 3)], [1.8, 0.6], THORN, 28)
    if a.x:
        for b in (-0.25, 0.1, 0.4):
            p.tube([(24, 2), on(b, 34, 24, 2), on(b * 1.6, 62, 24, 2)], [6, 4.6, 1.4], throat, 27)
    lift = a.w * 16 - a.s * 12  # the hood
    hood = [(-40, -20), (-18, -34 - lift * 0.4), (14, -38 - lift), (40 - lift, -26 - lift), (44 - lift, -10 - lift * 0.8), (24 - lift, 0 - lift * 0.5), (-6, 4), (-34, 12), (-48, -4)]
    p.plate(hood, petal, 30, smooth=True, puff=0.45, grain=-0.2)
    for k in range(5):
        p.line([(-40, -6 + k * 2), (-8, -26 + k * 7 - lift * 0.3), (32 - lift, -22 + k * 4 - lift * 0.8)], "8c4058", smooth=True)
    p.line([(10, -36 - lift), (39 - lift, -25 - lift), (43 - lift, -11 - lift * 0.8)], 0.3)
    p.lamp(-34, -4, 2.4, Lit("f0ff90"))
