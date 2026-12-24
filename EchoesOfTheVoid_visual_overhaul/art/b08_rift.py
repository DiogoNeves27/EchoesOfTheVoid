from ink import *
from roster import boss

DARK, SUN = "140e2c", "f4f0ff"
HULL = Mat("iron", "b4b4c8", "6c5c80", 0.24, 7)
DULL = Mat("iron", "5c587c", "403c5c", 0.3, 7)
FOIL = Mat("iron", "d0a45c", "7c5c50", 0.3, 4)
VOID = Mat("plain", "2c2450")
SOFT = Lit("c8a4ff")


@boss("rift/ring", "The Outer Eye", 244, DARK, SUN, plan="Watching satellite", outline="A long telescope barrel with one wing of panels whole and the other a splintered stump", uneven="Left: five solar panels in a row. Right: one and a half, bent back, and a dish instead", stuff="White hull paint, gold foil, blue cells, micrometeor holes",
      who="It logged every ship that left and is still holding the last page open", shows="The barrel turns until the beam and its target are in line; panels flash the order of the orbiters", idle="Small corrections, one jet at a time", walk="It coasts and never brakes", wind="The iris opens leaf by leaf", strike="A cold beam, held", hurt="Panels shed cells like scales",
      broken="The panels tear off and orbit it as weapons", death="It turns away from you and looks outward")
def eye(p, a):
    cell_ = Mat("glass", "4c68b8")
    g = a.sway(0, 2)
    for i in range(5):
        y = -26 - i * (13 - a.w * 3.5) - a.s * 3
        if a.x:
            p.move(*on(i * 1.18 + 0.75, 70 + i % 2 * 14, 0, 0), i * 1.3)
            y = 0
        p.plate([(-14, y - 11), (10, y - 11), (10, y), (-14, y)], cell_, 3, 1.4, tip=(0, 0.05 * (i % 2)))
        p.line([(-2, y - 10), (-2, y - 1)], 0.35)
        p.line([(-13, y - 5), (9, y - 5)], 0.35)
    p.move()
    p.tube([(-2, -18), (-2, -92 + a.w * 14 + a.x * 50)], 1.6, HULL, 1, smooth=False)
    p.move(-2, 20, -0.5)
    p.plate([(-12, 4), (12, 4), (12, 16), (-12, 16)], cell_, 3, 1.4)
    p.plate([(-12, 18), (12, 18), (6, 24), (3, 21), (-3, 28), (-12, 25)], cell_, 3, 1.2)
    p.move()
    p.tube([(-26, 14), (-34, 34)], 1.8, HULL, 5, smooth=False)
    p.oval(-37, 42, 13, 12, HULL, 8, a=0.3, high=-0.2 + 0.4)
    p.oval(-36, 41, 8, 7, DULL, None, high=0.1)
    p.tube([(-37, 42), (-30, 50)], 1.2, FOIL, 14, smooth=False)
    p.plate([(-46, -15), (-22, -18), (-22, 18), (-46, 15), (-52, 0)], FOIL, 8, 4)
    p.tube([(-24, 0), (30, 0)], [18, 16], HULL, 12, smooth=False)
    for x in (-14, 4, 22):
        p.tube([(x, -17), (x, 17)], 1.6, DULL, None, smooth=False, round_=0.4)
    p.plate([(28, -20), (52, -22), (54, 6), (48, 20), (28, 19)], HULL, 14, 3)
    p.plate([(30, -14), (49, -15), (50, 4), (45, 14), (30, 13)], DULL, 20, 2)
    p.oval(42, 0, 8 - a.w * 1, 11, Mat("glass", "241c48"), 24, high=0.6)
    p.lamp(43, 0, 3 + a.w * 3, SOFT, 5 + a.w * 3)
    if a.s:  # the beam
        p.tube([(48, 0), (108, 0)], [5, 7], SOFT, 30, smooth=False)
    if a.w:
        for i in range(6):
            p.tube([on(i * T / 6, 10, 42, 0), on(i * T / 6 + 0.3, 17, 42, 0)], [4, 1.5], DULL, 30)
    p.rivets([(-42, -10), (-42, 10), (-30, -13), (-30, 13)])


@boss("rift/split", "The Halved One", 168, DARK, SUN, plan="Two halves of one body", outline="A man cut down the middle, the halves a step out of line and leaning apart", uneven="The left half is a tailored coat, the right half is armour; neither matches the other's height", stuff="Clean cut edge like polished stone, coat cloth, plate, taut lit threads",
      who="Each side thinks the other is the mistake", shows="The gap widens where the two cuts will meet", idle="The halves argue with one hand each", walk="Left, then right, never together", wind="They draw apart until the threads sing", strike="They come together like shears", hurt="Only one half feels it, and the other laughs",
      broken="The threads break and there are two of them", death="They fall toward each other and fit")
def halved(p, a):
    coat, arm_ = Mat("cloth", "6c5c98"), HULL
    d = 8 + a.w * 9 - a.s * 6 + a.sway(0, 1)
    edge = Mat("glass", "a888e0")
    for s, m, x in ((-1, coat, 9), (1, arm_, -8)):
        y = s * d * (1 + a.x)
        x += s * a.x * 16
        p.oval(x + 4 + a.sway(0.25 if s > 0 else 0.75, 6), y + s * 9, 11, 5.5, DULL, 1)
        if s < 0:
            p.plate([(x + 14, y), (x + 8, y - 16), (x - 8, y - 22), (x - 30, y - 18), (x - 46, y - 10), (x - 30, y)], m, 4, smooth=True, puff=0.6)
            p.tube([(x, y - 16), (x + 18, y - 28), (x + 32, y - 20)], [7, 5.5, 3.6], m, 7)
            hand(p, (x + 32, y - 20), 0.4, 10, Mat("plain", "d8ccd8"), 4, 0.3)
        else:
            p.plate([(x + 14, y), (x + 10, y + 16), (x - 6, y + 26), (x - 22, y + 22), (x - 28, y)], m, 5, 5)
            p.plate([(x - 10, y + 14), (x + 8, y + 16), (x + 4, y + 32), (x - 12, y + 32)], m, 10, 4)
            p.tube([(x, y + 26), (x + 22, y + 32), (x + 36, y + 20)], [6, 5.5, 5], m, 9)
            p.plate([(x + 32, y + 16), (x + 62, y + 4), (x + 70, y - 2), (x + 60, y + 14), (x + 36, y + 26)], Mat("iron", "e0e0f0"), 13, 2)
        p.plate([(x + 14, y), (x - 28, y), (x - 28, y - s * 3), (x + 14, y - s * 3)], edge, 14, 1)
        p.plate([(x + 18, y), (x + 14, y + s * 8), (x + 4, y + s * 10), (x - 5, y + s * 7), (x - 7, y)], Mat("plain", "d8ccd8") if s < 0 else arm_, 18, smooth=True, puff=0.9)
        p.plate([(x + 18, y), (x - 7, y), (x - 7, y - s * 2), (x + 18, y - s * 2)], edge, 20, 1)
        p.lamp(x + 14, y + s * 4, 1.4, SOFT)
    if not a.x:
        for i in range(4):
            p.line([(14 - i * 11, -d + 3), (-2 - i * 9, d - 3)], SOFT)
    if a.x:
        for i in range(6):  # ends of the threads
            s = 1 if i % 2 else -1
            q = (-24 + i * 9, s * 14)
            p.tube([q, (q[0] - 3, q[1] - s * 6), (q[0] + 3, q[1] - s * 10)], 0.8, SOFT, 22)


@boss("rift/garden", "The Glass Gardener", 176, DARK, SUN, plan="Walking greenhouse", outline="A gabled glass house on stilts, plants pressing out through one broken end", uneven="The right gable is broken and everything grows out that way; a watering arm hangs on the left", stuff="Fogged panes, white glazing bars, violet leaves, copper pipe",
      who="It was told the crew liked tomatoes", shows="Pots drop where the glass will burst; the panes fog in the pattern of the grid", idle="It waters itself", walk="Six thin legs, one at a time, spilling nothing", wind="Every pane fogs over", strike="The panes blow outward", hurt="A pane cracks, and it is patched with tape",
      broken="The house falls apart and the plant walks out of it", death="Everything in it flowers at once")
def glasshouse(p, a):
    pane, bar, leaf = Mat("glass", "e8eef4" if a.w else "94bccc"), Mat("iron", "e0e0ec"), Mat("moss", "9c5cb0", "5ca08c", 0.4, 4)
    for i, (x, s) in enumerate(((-28, -1), (0, -1), (26, -1), (-28, 1), (0, 1), (26, 1))):
        k = (x + (x * 0.25) + a.sway(i * 0.3, 4), s * 38)
        p.tube([(x, s * 18), k], 1.8, bar, 1, smooth=False)
        p.tube([k, (k[0] + 3, s * 52)], [1.7, 1.2], bar, 2, smooth=False)
        p.oval(k[0] + 3, s * 53, 3, 3, DULL, 1)
    p.plate([(-42, -22), (36, -22), (38, 0), (32, 22), (-42, 22)], DULL, 4, 2)
    for i, (x, y, r) in enumerate(((-26, -8, 9), (-6, 10, 10), (12, -8, 9), (28, 10, 13), (42, 14, 11), (38, 28, 10), (54, 22, 8))):
        d = a.sway(i * 0.2, 1.5)
        r *= 1 + a.x * 0.45
        p.plate([on(k * T / 9 + i, r * (1 if k % 2 else 0.5), x + d, y) for k in range(9)], leaf, 6 + i * 2, smooth=True, puff=0.5)
    for x, y in ((40, 18), (52, 26), (32, 26)):
        p.lamp(x, y, 2, Lit("ffb0c8"))
    if not a.x:
        for i in range(4):  # the roof, one end gone
            x = -42 + i * 17
            p.shift(0, -a.s * 17)
            p.plate([(x, -21), (x + 16, -21), (x + 16, -1), (x, -1)], pane, 14 + (i == 1) * 0.5, 1.2, tip=(0, -0.22))
            p.shift(0, a.s * 17)
            if i < 3:
                p.plate([(x, 1), (x + 16, 1), (x + 16, 21), (x, 21)], pane, 14, 1.2, tip=(0, 0.22))
        p.plate([(9, 1), (18, 1), (13, 9), (9, 6)], pane, 14, 1)
        p.shift()
        for i in range(5):
            x = -42.5 + i * 17
            p.tube([(x, -22), (x, 22 if i < 4 else 4)], 1.3, bar, 18, smooth=False)
        p.tube([(-44, 0), (28, 0)], 2, bar, 20, smooth=False)
    p.tube([(-10, -21), (-2, -42), (22, -48 + a.w * 8)], [2.4, 2.2, 1.8], FOIL, 22)
    p.plate([(18, -54 + a.w * 8), (32, -58 + a.w * 8), (36, -46 + a.w * 8), (22, -42 + a.w * 8)], FOIL, 24, 2)
    p.plate([(30, -14), (46, -12), (48, -4), (34, -2)], bar, 24, 2.5)
    p.lamp(44, -8, 2.4, SOFT)
    if a.x:
        for i, (x, y, t) in enumerate(((-52, -40, 0.5), (-26, -56, 1.2), (12, -50, 0.2), (-60, 4, 1.5), (-44, 46, 0.8), (-12, 60, 0.3), (14, 56, 1.1))):
            p.move(x, y, t)
            p.under = True
            p.plate([(-8, -10), (9, -9), (7, 10), (-9, 8)] if i % 3 else [(-8, -9), (9, -4), (-4, 10)], pane, 1, 1.4)
            p.tube([(-10, -11), (10, -10)], 1.3, bar, 1, smooth=False)
            p.under = False
            p.move()
        for i in range(5):
            q = on(0.2 + i * 0.35, 40, 14, 4)
            p.tube([(14, 4), on(0.4 + i * 0.35, 24, 14, 4), q], [3, 2.4, 1], leaf, 20)


@boss("rift/hold", "The Quiet One", 220, DARK, SUN, plan="Empty cloak", outline="A standing cloak with nothing inside, a blank mask at the hem of the hood, one very long hand", uneven="One arm only, on the right, longer than the rest of it. The left sleeve is sewn shut", stuff="Cloth with the depth of a doorway, porcelain, hair-thin red stitches",
      who="It has no line in the crew list. The space where a line would be has been left", shows="It is gone, and the thread of the net stays where it was looking", idle="Nothing at all", walk="You do not see it walk", wind="The hood tilts", strike="The hand is already on you", hurt="The stitches pull",
      broken="It opens the cloak", death="The cloak hangs on nothing for a moment")
def quiet(p, a):
    cloth, bone = Mat("cloth", "544a80"), Mat("bone", "e8e0ec")
    o = a.x * 10 - a.w * 5 + a.s * 2
    p.plate([(20, -6), (10, -20 - o), (-14, -26 - o), (-42, -22 - o), (-64, -28), (-56, -12), (-70, -2), (-58, 8), (-66, 22), (-40, 24 + o), (-12, 24 + o), (12, 18 + o), (20, 6)], cloth, 3, smooth=True, puff=0.55)
    p.pit([(16, -5 - o * 0.4), (-4, -9 - o), (-34, -6 - o), (-46, 0), (-34, 7 + o), (-4, 10 + o), (16, 6 + o * 0.4)], True, -0.85)
    if a.x:
        for i, (x, y) in enumerate(((-6, -8), (-20, 6), (-32, -5), (2, 6), (-14, -2))):
            p.lamp(x, y, 1.2 + i % 2 * 0.5, SOFT)
    p.plate([(4, -20 - o), (12, -26 - o), (4, -36 - o), (-6, -32 - o), (-8, -22 - o)], cloth, 6, smooth=True, puff=0.8)
    for i in range(4):
        p.line([(10 - i * 4, -29 - o + i), (6 - i * 4, -35 - o + i * 1.5)], "d05c78")
    e = (40 + a.s * 22 - a.w * 16, 34 - a.s * 16 + a.w * 16)
    p.tube([(0, 17 + o), (18, 32 + o * 0.5), e], [8, 6, 3], cloth, 8)
    p.tube([e, on(-0.35, 16, *e)], [2.6, 2.2], bone, 7, smooth=False)
    q = on(-0.35, 16, *e)
    for i, l in enumerate((22, 28, 27, 21)):
        t = -0.8 + i * 0.26
        p.tube([q, on(t, l * 0.5, *q), on(t + 0.25, l, *q)], [1.9, 1.5, 0.6], bone, 9)
    p.move(a.w * 2, a.w * 3, a.w * 0.75)
    p.plate([(18, -13), (4, -15), (-8, -9), (-12, 0), (-8, 9), (4, 14), (18, 12), (12, 0)], cloth, 20, smooth=True, puff=0.7)
    p.plate([(14, -8), (24, -5), (27, 1), (23, 7), (14, 9), (12, 0)], bone, 26, smooth=True, puff=0.6)
    p.line([(20, -5), (24, 0), (20, 6)], -0.2)


@boss("rift/drift", "Untethered", 192, DARK, SUN, plan="Swollen spacesuit", outline="An over-inflated suit floating on its side, one arm flung out, a cut tether curling behind", uneven="Everything hangs off one line: the tether on the left, the reaching arm on the right", stuff="Dirty white pressure cloth, orange straps, a gold visor, frost",
      who="The line was cut from this end", shows="It spins up slowly; you can count the turns before the shots start", idle="It turns, a degree at a time", walk="Drift, bump, drift", wind="A jet of air from a torn seam sets it turning", strike="The tether whips round", hurt="Air escapes and pushes it away from you",
      broken="The visor comes off and the suit opens. It is full of stars", death="It keeps going, getting smaller")
def untethered(p, a):
    suit, strap = Mat("cloth", "d4d4dc", "9c98b4", 0.24, 6), Mat("iron", "d8803c")
    w = a.sway(0, 3)
    p.face_to(a.w * 0.55 - a.s * 0.5)
    t = [(-22, -8), (-40, -22 + w), (-28, -44), (-4, -46 - w), (4, -62), (-14, -74 + w), (-36, -70)]
    p.tube(t, [2.4, 2.2, 2.2, 2, 2, 1.8, 1.4], strap, 1)
    for s, x, y, x2, y2 in ((-1, -18, -12, -46, -14 + w), (1, -18, 12, -42, 30 - w)):
        p.tube([(x, y), ((x + x2) / 2, (y + y2) / 2 + s * 3), (x2, y2)], [14, 13, 11], suit, 2)
        p.oval(x2 - 5, y2, 9, 11, DULL, 4, high=0.7)
        p.tube([((x + x2) / 2, (y + y2) / 2 - 12), ((x + x2) / 2 - 2, (y + y2) / 2 + 14)], 1.5, strap, None, round_=0.4)
    p.plate([(-28, -20), (-4, -26), (18, -20), (24, 0), (18, 22), (-4, 27), (-28, 20), (-34, 0)], suit, 6, smooth=True, puff=0.95)
    p.plate([(-30, -14), (-8, -15), (-8, 13), (-30, 13)], DULL, 24, 4)
    p.tube([(-24, -8), (-24, 8)], 4, HULL, 34, smooth=False)
    p.line([(-14, -8), (-14, 8)], "d8803c", 2)
    p.tube([(8, 20), (24, 36), (48 + a.s * 6, 42)], [12, 10, 8], suit, 10)
    hand(p, (48 + a.s * 6, 42), 0.1, 14, DULL, 4, 0.4, 2.6)
    p.tube([(8, -20), (26, -28), (30, -16)], [11, 10, 8], suit, 10)
    p.oval(33, -13, 7, 6, DULL, 13, high=0.8)
    p.oval(24, 0, 17, 16, HULL, 16, high=0.8)
    p.oval(30, 1, 11, 12, Mat("glass", "d8a040") if not a.x else VOID, 28, high=0.7)
    if a.x:
        for i, (x, y) in enumerate(((27, -4), (32, 3), (28, 7), (34, -3), (37, 4))):
            p.lamp(x, y, 1 + i % 2 * 0.6, SOFT)
    p.line([(34, -7), (39, -1)], 0.6)
    for q in ([(-10, 24), (2, 26)], [(4, -24), (12, -22)]):
        p.line(q, "f0f8ff")
    if a.x:
        p.plate([(-6, -18), (10, -17), (15, -8), (6, 0), (14, 10), (10, 19), (-8, 18), (-12, 2)], VOID, None, 1.4, smooth=True)
        for i in range(12):
            q = on(i * 2.4, 3 + i * 5 % 13, 0, 0)
            p.lamp(q[0], q[1], 0.9 + i % 3 * 0.4, SOFT)
        p.move(52, -26, 0.7)
        p.plate([(-9, -8), (2, -12), (9, -4), (7, 8), (-4, 11), (-10, 3)], Mat("glass", "d8a040"), 30, 3, smooth=True, puff=0.5)
        p.move()


@boss("rift/wells", "The Bent Light", 176, DARK, SUN, plan="Lensed figure", outline="A crouching figure cut into slices, each slid sideways from the last", uneven="The slices slide right at the head and left at the tail, never the same twice", stuff="Polished dark glass with a pale rim, and thin gaps where the ground shows",
      who="You are looking at where it was. So is it", shows="The slices line up for an instant exactly before it fires", idle="It ripples from one end to the other", walk="Slices arrive one by one", wind="The slices line up", strike="They scatter and each leaves its shot", hurt="A slice goes missing, returns",
      broken="It is in two places, half of the slices in each", death="It straightens out, and is an ordinary small animal")
def bent(p, a):
    dark, rim = Mat("glass", "5c4c90"), Mat("glass", "bca4f0")
    prof = [(-58, 5), (-48, 10), (-38, 17), (-28, 23), (-18, 27), (-8, 25), (2, 20), (12, 15), (22, 14), (32, 15), (42, 12), (52, 6)]
    for i, (x, r) in enumerate(prof):
        k = (1 - a.w * 0.85) * (1 + a.x * 0.8)
        o = (math.sin(i * 1.15 + a.t * T) * 13 + (i - 5) * 1.8 + (8 if i % 4 == 1 else 0)) * k
        q = [(x - 4, o - r), (x + 3.6, o - r - 1), (x + 3.6, o + r + 1), (x - 4, o + r)]
        p.plate(q, dark if i % 3 else rim, 4 + i % 2 * 3, 2.4, tip=(0, 0.2 * math.sin(i)))
        if i in (3, 5, 9):
            for s in (-1, 1):
                l = 24 if i < 9 else 14
                p.plate([(x - 3, o + s * r), (x + 3, o + s * r), (x + 9, o + s * (r + l * 0.7)), (x + 14 + a.s * 6, o + s * (r + l)), (x + 4, o + s * (r + l * 0.8))], dark, 3, 1.4)
        if i == 10:
            p.lamp(x, o - 5, 2, SOFT)
            p.lamp(x, o + 5, 2, SOFT)


@boss("rift/sentry", "Sentry Null", 184, DARK, SUN, plan="Four-legged gun, three legs left", outline="A heavy turret on splayed legs with one missing, a long barrel and a short one", uneven="The right rear leg is gone and an ammunition crate has been pushed under the corner", stuff="Station-grey armour, violet hazard marks, cable, brass cases",
      who="Its orders have not changed. Nobody is left to change them", shows="A thin line runs out from each barrel before it speaks; the closed sectors light on the turret ring", idle="Scan left, scan right, scan left", walk="Step, step, step, scrape", wind="The legs dig in and the barrels run back", strike="Recoil moves the whole machine", hurt="It reports the damage aloud",
      broken="It sits down on the missing corner and fires faster", death="It requests relief. It waits")
def sentry(p, a):
    for x, s in ((24, -1), (24, 1), (-26, -1)):
        k = (x * 1.6, s * 38)
        p.tube([(x * 0.6, s * 14), k], [7, 6], DULL, 2, smooth=False)
        p.tube([k, (k[0] * 1.15, s * 54)], [6, 4], HULL, 4, smooth=False)
        p.plate([(k[0] * 1.15 - 8, s * 50), (k[0] * 1.15 + 8, s * 50), (k[0] * 1.15 + 9, s * 60), (k[0] * 1.15 - 9, s * 60)], DULL, 1, 2)
        p.oval(k[0], k[1], 6.5, 6.5, DULL, 8, high=0.6)
    p.plate([(-46, 14), (-20, 12), (-18, 34), (-44, 36)], Mat("wood", "9c7c54"), 1, 3)
    p.seam([(-45, 24), (-19, 23)])
    p.shift(a.s * -8 - a.x * 10, a.x * 12)
    p.plate([(-30, -22), (18, -24), (28, -12), (28, 12), (18, 24), (-30, 22), (-36, 0)], DULL, 6, 4)
    p.oval(-2, 0, 24, 24, HULL, 14, high=0.15)
    p.move(0, 0, a.sway(0, 0.08) - a.x * 0.45)
    r = -a.w * 8 - a.s * 24
    p.tube([(14 + r, -8), (72 + r, -8)], [6, 4.6], HULL, 18, smooth=False)
    p.tube([(66 + r, -8), (78 + r, -8)], 6.6, DULL, 20, smooth=False)
    p.pit([(76 + r, -11), (84 + r, -11), (84 + r, -5), (76 + r, -5)])
    p.tube([(14 + r * 0.5, 11), (44 + r * 0.5, 11)], [7.5, 6.5], DULL, 18, smooth=False)
    p.pit([(44 + r * 0.5, 7), (52, 7), (52, 15), (44 + r * 0.5, 15)])
    p.plate([(-26, -18), (6, -20), (22, -14), (24, 0), (22, 18), (4, 22), (-26, 18), (-32, 0)], HULL, 22, 5)
    p.plate([(-20, -11), (0, -12), (0, 2), (-20, 2)], DULL, 32, 2)
    for i in range(3):
        p.line([(-18 + i * 7, 6), (-12 + i * 7, 15)], "8c5cc8", 3)
    p.plate([(8, -3), (20, -4), (22, 4), (10, 5)], VOID, 33, 1.4)
    p.lamp(18, 0, 2, SOFT)
    p.tube([(-26, 14), (-38, 20), (-34, 6)], 2, FOIL, 26)
    p.move()
    if a.x:
        p.crack([(-16, -20), (-6, -8), (-14, 6), (-4, 18)], SOFT, 4)
        p.lamp(82 + r, -8, 4, SOFT)


@boss("rift/edge", "Herald of Nothing", 184, DARK, SUN, plan="Moth with a trumpet", outline="Wide soft wings, one of them eaten to the ribs, and a long straight trumpet", uneven="Left wing whole and patterned like an empty night sky; right wing a frame with rags on it", stuff="Moth down, dusted wing scales, dull silver",
      who="It has come ahead to say there is no more", shows="The trumpet draws the loop in the air first", idle="Dust falls from the wings and does not land", walk="It drifts the way ash does", wind="Breath in; the wings fold back", strike="No sound comes out. The light bends anyway", hurt="Scales come off in a cloud",
      broken="The second wing tears and it falls upward", death="It turns to dust from the wing tips in")
def herald(p, a):
    down, wing, silver = Mat("fur", "d0c4dc"), Mat("feather", "6c5a94", "3c3060", 0.34, 6), Mat("iron", "c4c8d8", "6c5c80", 0.2)
    f = a.sway(0, 0.12) - a.w * 0.35
    p.move(0, 0, -f)
    p.plate([(10, -6), (34, -40), (40, -70), (20, -82), (-8, -76), (-20, -56), (-14, -34), (-10, -8)], wing, 3, 2, smooth=True, puff=0.2, grain=-1.4)
    p.plate([(-6, -8), (-20, -34), (-46, -52), (-62, -40), (-56, -18), (-30, -4)], wing, 2, 2, smooth=True, puff=0.2, grain=-2.4)
    p.oval(14, -56, 9, 10, Mat("plain", "181030"), None, high=0.1)
    p.tube([on(k * T / 12, 10, 14, -56) for k in range(13)], 1.2, down, None)
    for x, y in ((26, -44), (4, -70), (-4, -52), (-44, -34), (-34, -26)):
        p.lamp(x, y, 1, SOFT)
    p.move(0, 0, f)
    for i, (x, y) in enumerate(((38, 56), (24, 74), (0, 68), (-30, 44))):
        p.tube([(2, 6), (x * 0.6, y * 0.55), (x, y)], [2.6, 1.8, 0.8], down, 4)
    p.plate([(4, 6), (22, 34), (18, 44), (12, 36), (8, 50), (2, 34), (-4, 40), (-8, 22), (-22, 28), (-8, 8)], wing, 3, 1.4, grain=1.2)
    p.move()
    p.tube([(-52, 4 + a.sway(0, 2)), (-34, 2), (-12, 0), (6, 0)], [4, 9, 11, 10], down, 10)
    for x in (-20, -30, -40):
        p.line([(x, -8), (x, 9)], -0.35)
    p.tube([(2, 8), (18, 14), (30, 6)], [4, 3, 2.4], down, 14)
    b = -a.w * 0.4
    p.move(20, 0, b)
    p.tube([(-2, 3), (44, 3)], [1.8, 2.4], silver, 22, smooth=False)
    p.plate([(42, 0), (56, -4), (66, -13), (69, 3), (66, 19), (56, 10), (42, 6)], silver, 24, smooth=True, puff=0.5)
    p.pit([(66, -9), (71, 3), (66, 15)], True)
    p.move()
    p.oval(14, 0, 9, 9, down, 20, high=0.9)
    for s, l in ((-1, 26), (1, 15)):
        p.tube([(18, s * 4), (26, s * 14), (24, s * (8 + l))], [1.8, 1.6, 0.7], down, 24)
        for k in range(3 if s < 0 else 1):
            p.line([(24, s * (14 + k * 6)), (32, s * (18 + k * 6))], 0.1)
    for s in (-1, 1):
        p.oval(18, s * 5, 3, 3.4, VOID, None, high=0.9)
    if a.x:
        p.move(0, 0, -f)
        p.tear([(-24, -90), (48, -90), (48, -50), (22, -46), (-4, -54), (-24, -48)], -30, 6, -0.7)
        p.move()
        for i, (x, y) in enumerate(((34, -58), (46, -40), (20, -74), (52, -62))):
            p.plate([on(i, 7, x, y), on(i + 1.4, 2.4, x, y), on(i + 3.14, 6, x, y), on(i - 1.4, 2.4, x, y)], wing, 1, 1)
        p.tear([(14, 24), (30, 30), (20, 52), (4, 54), (6, 30)], 8, 12, 0.8)


@boss("unmade", "The Unmade", 240, DARK, SUN, plan="Unfinished giant", outline="A colossus finished down one side and left as loose plates and scaffolding on the other", uneven="The right arm, shoulder and half the face are complete and polished; the left is a cloud of parts that have not been joined yet", stuff="White stone skin with violet veins, raw blocks, thin lit seams, empty space",
      who="It was meant to be the last thing made. Work stopped", shows="Parts leave the open side one at a time and hang where they will strike", idle="A piece floats up, tries to fit, floats away", walk="The finished arm drags the rest", wind="Loose parts gather into the shape of an arm", strike="The arm they form hits once and falls apart",
      hurt="The finished side chips and it looks at the chip for too long", broken="Phase two: it begins to take plates off the good side. Phase three: only the seams of light are left, still moving as if it had a body", death="The parts settle on the ground in order, numbered")
def unmade(p, a):
    white, raw = Mat("stone", "d8d4e4", "9484bc", 0.26, 11), Mat("stone", "80749c", "544878", 0.34, 8)
    vein = SOFT
    k, h = (12 - a.w * 14, 62), (54 - a.w * 22 + a.s * 22, 60)
    if a.x < 1:
        p.plate([(-60, 6), (-34, 0), (-18, 6), (-20, 40), (-40, 50), (-62, 36)], white, 3, 6)
        p.tube([(-6, 34), k], [19, 15], white, 8, smooth=False)
        p.tube([k, h], [14, 12], white, 10, smooth=False)
        p.plate([(-24, 0), (14, 0), (28, 8), (28, 24), (10, 42), (-16, 46), (-30, 30)], white, 12, 8, puff=0.2)
        p.oval(-4, 40, 20, 17, white, 22, high=0.7)
        p.plate([(h[0] - 8, h[1] - 14), (h[0] + 12, h[1] - 16), (h[0] + 20, h[1] - 6), (h[0] + 20, h[1] + 8), (h[0] + 8, h[1] + 14), (h[0] - 10, h[1] + 12)], white, 16, 4)
        for i, y in enumerate((-10, -3, 4, 10)):
            p.tube([(h[0] + 16, h[1] + y), (h[0] + 28, h[1] + y * 1.05), (h[0] + 34 - abs(i - 1.4) * 3, h[1] + y * 0.8)], [4.4, 4, 3], white, 14)
        for q in ([(-22, 26), (-8, 18), (6, 24), (20, 12)], [(-10, 50), (4, 58), k], [k, ((k[0] + h[0]) / 2, k[1] - 5), h]):
            p.line(q, vein, 1, True)
    # the open side: blocks cut to size, not yet set
    parts = [(-46, -14, 13, 0.2), (-26, -20, 14, 0.1), (-4, -14, 13, -0.1), (14, -12, 10, 0.3), (-34, -44, 12, 0.6), (-8, -40, 13, -0.4), (14, -42, 10, 0.9), (30, -58, 9, 0.3), (48, -48, 8, -0.5), (62, -38, 6, 0.8), (-56, -56, 8, 1.1), (4, -68, 7, 0.2), (70, -56, 5, 0.4), (-72, -28, 7, 0.7), (-28, -72, 5, 0.3), (76, -30, 4, 1.2)]
    for i, (x, y, r, t) in enumerate(parts):
        if a.w or a.s:
            n = i / len(parts)
            tx, ty = 8 + n * 74, -34 - math.sin(n * 3) * 14
            x, y = x + (tx - x) * 0.7 * (i > 3), y + (ty - y) * 0.7 * (i > 3)
        x, y = x + a.sway(i * 0.21, 1.5), y + a.sway(i * 0.21 + 0.25, 2)
        p.move(x, y, t + a.sway(i * 0.3, 0.05))
        m = white if i % 3 == 0 else raw
        p.plate([(-r, -r * 0.7), (r * 0.8, -r * 0.8), (r, r * 0.5), (r * 0.2, r * 0.8), (-r * 0.9, r * 0.7)], m, 4 + i % 4 * 2, 3)
        p.pit([(-1.6, -1.6), (1.6, -1.6), (1.6, 1.6), (-1.6, 1.6)]) if r > 9 else None
        p.move()
    for i in range(3):
        (x, y, _, _), (x2, y2, _, _) = parts[i], parts[i + 1]
        p.line([(x, y), (x2, y2)], vein)
    p.line([(-16, -20), (-8, -40), (14, -42), (30, -58)], vein) if a.x else None
    # scaffolding still up
    for q in ([(-70, -10), (-20, -8)], [(-66, -34), (-16, -32)], [(-58, -4), (-54, -44)], [(-28, -2), (-24, -44)]):
        p.tube(q, 1.4, FOIL, 18, smooth=False)
    # half a face
    p.plate([(18, 2), (44, 2), (50, 8), (46, 18), (32, 23), (18, 20)], white, 30, 5, smooth=False, puff=0.5)
    p.plate([(28, 6), (44, 6), (44, 12), (28, 13)], white, 36, 2)
    p.lamp(41, 13, 2.4, vein)
    p.line([(47, 3), (48, 12)], -0.7)
    for q in ([(20, -1), (44, -1)], [(44, -1), (44, -12), (30, -17), (20, -14)]):
        p.line(q, vein)
