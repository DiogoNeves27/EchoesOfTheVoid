from ink import *
from roster import boss

DARK, SUN = "160f2c", "fff0c8"
LIME = Mat("stone", "8a8c80", "4f7a4c", 0.34, 9)
WET = Mat("stone", "5c6a70", "3c6a54", 0.32, 8)
BRONZE = Mat("iron", "a8823c", "3f7f70", 0.40, 6)
VOICE = Lit("e07cf0")


@boss("ruins/steps", "The Stair Warden", 152, DARK, SUN, plan="Stone quadruped",
      outline="A flight of stairs on four pillars, with a small lowered head",
      uneven="The left edge of the stairs has broken away; a rope of counting tablets hangs from the right hip",
      stuff="Limestone with moss in the joints, wet dark stone underneath, bronze number plates",
      who="Patient and exact. It was the lowest landing of the temple and it got up to follow those who left without being counted",
      shows="Each slab that slides down its back is one wall of its attack; the tablets are the trail it drops",
      idle="A step sinks and rises along its back, as if someone unseen were walking down", walk="One leg at a time, always three on the ground; dust falls from the broken edge",
      wind="The slabs lift from tail to neck, one for each wall to come", strike="The slabs drop together and the front legs stamp",
      hurt="A chip leaves the nearest step and stays missing", broken="Two steps slide off and it limps, faster, counting aloud in lights", death="The steps settle flat, in order, and it is a staircase again")
def warden(p, a):
    for x, y, turn, long_, i in ((-34, -20, -2.2, 24, 0), (-34, 18, 2.3, 20, 0.5), (24, -20, -0.75, 34, 0.5), (26, 18, 0.9, 27, 0)):  # pillars laid outward, a square foot on each
        fx, fy = on(turn, long_ + a.s * 6 * (x > 0), x + a.sway(i, 5), y)
        p.tube([(x, y), (fx, fy)], [8.5, 7.5], WET, 1, smooth=False)
        for k in (0.35, 0.7):
            p.seam([(x + (fx - x) * k + 7 * math.sin(turn), y + (fy - y) * k - 7 * math.cos(turn)), (x + (fx - x) * k - 7 * math.sin(turn), y + (fy - y) * k + 7 * math.cos(turn))])
        p.plate([(fx - 9, fy - 9), (fx + 10, fy - 9), (fx + 11, fy + 8), (fx - 8, fy + 9)], LIME, 3, 3)
    p.tube([(-30, 24), (-20, 35), (-4, 37 + a.sway(0, 1.5)), (12, 33)], 1.2, Mat("cloth", "6a5a44"), 2)
    for i, (x, y) in enumerate(((-22, 36), (-12, 40), (-1, 41), (9, 38))):
        p.plate([(x - 4, y - 5), (x + 4, y - 5), (x + 4, y + 6), (x - 4, y + 5)], BRONZE, 4, 1.2)
        rows(p, x - 2, y, x + 2, y, 1 + i % 3, -0.4)
    left = (-31, -28, -33, -24, -30, -19, -25)
    for i in range(7):  # from tail to neck, each a little higher
        x = -46 + i * 11.5
        up = a.w * 3 * (i % 2 + 1)
        o = a.w * (9 if i % 2 else -9)  # each slab slides out of the stack to be thrown
        if a.w:
            p.plate([(x - 1, -21), (x + 14, -21), (x + 14, 18), (x - 1, 18)], Mat("stone", "343c44"), 5 + i, 1)
            p.lamp(x + 6, -15 if i % 2 else 13, 1.6, VOICE)
        p.plate([(x, left[i] + o), (x + 12.5, left[i] + o + (3 if i % 2 else -2)), (x + 12.5, 24 - i * 0.9 + o), (x, 25 - i * 0.9 + o)], LIME if i % 2 else WET, 6 + i * 2.6 + up, 2.2)
        p.seam([(x + 6, left[i] + 5), (x + 7, -4 + i * 2)])
    p.plate([(-20, 8), (-9, 8), (-9, 16), (-20, 16)], BRONZE, None, 1.4)
    p.plate([(30, -9), (46, -10), (56, -6), (56, 7), (46, 11), (30, 10)], LIME, 14, 4)
    p.plate([(44, -9), (56, -6), (58, 1), (56, 8), (44, 10)], WET, 18, 3)
    p.pit([(49, -5), (55, -3), (55, 5), (49, 7)])
    p.lamp(52, 1, 1.7, VOICE, 3)
    if a.x:
        p.tear([(-35, -31), (-23, -31), (-23, 28), (-35, 28)], -9, 25, 0.3, Mat("stone", "343c44"))
        p.tear([(11, -31), (23, -31), (23, 23), (11, 23)], 5, -24, -0.35, Mat("stone", "343c44"))
        for i in range(4):
            p.lamp(-15 + i * 6, -8 + i % 2 * 3, 1.3, VOICE)


@boss("ruins/gates", "Gatewright Ommar", 152, DARK, SUN, plan="Armoured giant on two legs",
      outline="A square man carrying a whole gate leaf on one arm like a shield",
      uneven="Left arm: the gate leaf, taller than he is. Right arm: bare, with a hinge-hammer",
      stuff="Oxidised bronze plate, bog oak, bare grey-green skin",
      who="Proud, stubborn craftsman. He built the eight gates and will not see them opened by strangers",
      shows="The gate leaf sweeps shut from the side, which is his scissor attack; the shoulder behind it is the rush",
      idle="He leans on the leaf and tests its hinge", walk="Heavy steps, the leaf scraping a groove behind him", wind="The leaf swings out to its full width",
      strike="The leaf slams across the front and the hammer follows", hurt="The leaf rings and shivers", broken="The oak burns out of the frame, leaving bars he throws his weight through", death="He sets the leaf upright, leans on it, and both fall")
def gatewright(p, a):
    skin, oak = Mat("hide", "7c8a74"), Mat("wood", "6e4f34", "3f6a50", 0.25)
    for s, i in ((-1, 0), (1, 0.5)):
        p.oval(-4 + a.sway(i, 6), s * 13, 12, 7, WET, 1)
    p.plate([(-24, -20), (-6, -26), (14, -20), (18, 0), (14, 22), (-8, 27), (-24, 18), (-28, 0)], Mat("cloth", "4c4a5a"), 3, smooth=True, puff=0.6)
    p.tube([(-2, 22), (14, 36), (28, 32 - a.w * 8)], [9, 8, 6], skin, 8)
    h = (30, 31 - a.w * 8)
    b = -0.5 - a.w * 0.6 + a.s * 0.9
    p.tube([on(b, -8, *h), on(b, 28, *h)], 2.2, oak, None, smooth=False)
    p.move(*on(b, 28, *h), b)
    p.plate([(-6, -10), (6, -9), (6, 9), (-6, 10)], BRONZE, 14, 2)
    p.move()
    hand(p, h, b + 1.5, 9, skin, 3, 0.2)
    p.plate([(-22, -14), (-4, -22), (10, -15), (12, 14), (-4, 23), (-20, 15)], BRONZE, 14, 3.5)
    p.seam([(-4, -20), (-1, 0), (-4, 21)])
    p.rivets([(-14, -11), (-15, 0), (-14, 11)])
    p.oval(9, 1, 10, 9, BRONZE, None, high=0.7)
    p.pit([(14, -5), (18, -4), (18, 6), (14, 7)])
    p.lamp(16, 1, 1.5, VOICE, 1.5)
    # the leaf
    p.move(14 + a.s * 12, -26 + a.s * 10, -0.18 + a.s * 0.6 - a.w * 0.5)
    if a.x:
        for y in (-12, 9):
            p.tube([(-30, y), (43, y * 0.8)], 1.7, BRONZE, 20, smooth=False)
        for x, l in ((-31, 5), (-15, 11), (1, 6), (28, 13)):  # what the fire left of the planks
            p.plate([(x, -14), (x + 7, -14), (x + 5, -14 + l), (x + 2, -10 + l)], Mat("wood", "3c2c2c"), 20, 1)
            p.line([(x + 2, -11 + l), (x + 5, -14 + l)], Lit("ff8a30"), 2)
    else:
        p.plate([(-34, -15), (40, -15), (46, -8), (46, 6), (40, 12), (-34, 12)], oak, 20, 2)
    for x in (-24, -8, 8, 24, 38):
        p.plate([(x - 2.5, -16), (x + 2.5, -16), (x + 2.5, 13), (x - 2.5, 13)], BRONZE, 23, 1.2)
        p.rivets([(x, -11), (x, -1), (x, 8)])
    p.oval(16, -2, 6, 6, BRONZE, 26, high=0.4)
    p.pit([(14, -4), (18, -4), (18, 0), (14, 0)])
    p.move()


@boss("ruins/vault", "The Archivist", 200, DARK, SUN, plan="Robed figure, bent",
      outline="A stooped reader with a card cabinet on one shoulder, ribbons of parchment dragging behind",
      uneven="Left: the cabinet and a short arm with the ledger. Right: one arm grown twice as long from stamping",
      stuff="Violet-black wool, yellowed parchment, walnut drawers, one brass seal",
      who="Dry, possessive clerk. It signs for everything, and you are not in the book",
      shows="The curling bursts are loose pages; the long arm is where every blow starts", idle="A drawer opens, a finger checks a card, the drawer shuts",
      walk="It glides; the parchment follows half a second late", wind="The long arm rises and the seal lights", strike="The seal comes down and a page flies from each drawer",
      hurt="Cards spill", broken="The cabinet bursts open and the drawers orbit nothing: they crawl along its arm", death="It signs the last line of the ledger with its own name and folds up like a letter")
def archivist(p, a):
    robe, dim, paper = Mat("cloth", "5a4a86"), Mat("cloth", "40366a"), Mat("paper", "dccb9c", "a88f60", 0.22, 5)
    skin, wood = Mat("bone", "c0b094"), Mat("wood", "74503a")
    w = a.sway(0, 4)  # one endless sheet, still being unrolled
    way = [(-18, 8), (-34, 10 + w), (-48, -2 - w), (-62, 4 + w), (-74, 0 - w)]
    p.tube(way, [12, 13, 12, 13, 12], paper, 1, round_=0.35, flat=0.15)
    for (x, y), (x2, y2) in list(zip(curve(way), curve(way)[1:]))[3:-1:2]:
        p.line([(x, y - 8), (x, y + 2)], -0.32)
        p.line([(x, y + 4), (x, y + 8)], -0.32)
    p.plate([(-30, -20), (-18, -27), (4, -21), (17, -12), (19, 6), (8, 20), (-14, 26), (-34, 18), (-38, 0)], dim, 4, smooth=True, puff=0.55)
    p.plate([(-24, -14), (-6, -19), (12, -12), (14, 8), (2, 17), (-20, 15)], robe, 8, smooth=True, puff=0.6)
    p.move(-8, -23, 0.2)
    p.plate([(-19, -14), (19, -14), (19, 12), (-19, 12)], wood, 16, 2)
    for i in range(3):
        for j in range(2):
            x, y = -12 + i * 12, -7 + j * 12
            out = 4 if (i, j) == (1, 0) else 0
            p.plate([(x - 5, y - 5 - out), (x + 5, y - 5 - out), (x + 5, y + 4), (x - 5, y + 4)], Mat("wood", "a8784a"), 19, 1.2)
            p.rivets([(x, y - out)], 0.5)
    p.move()
    p.tube([(6, -13), (18, -20), (27, -17)], [5, 4, 2.6], robe, 10)
    p.plate([(19, -28), (37, -25), (35, -9), (17, -12)], Mat("cloth", "a04a54"), 14, 1.2)
    p.plate([(21, -26), (35, -23.5), (33.5, -11), (19, -13.5)], paper, 16, 1)
    p.seam([(28, -25), (26, -12)])
    d = a.w * -14 + a.s * 12
    e, h = (28 + d * 0.3, 40), (54 + d, 26 - d * 0.2)
    p.tube([(2, 14), (16, 32), e], [7, 5.5, 4], robe, 11)
    p.tube([e, h], [3, 2.4], skin, 14)
    hand(p, h, 0.0, 9, skin, 4, 0.3)
    p.oval(h[0] + 9, h[1], 8, 8, BRONZE, 18, high=0.5)
    p.lamp(h[0] + 9, h[1], 3.4, VOICE)
    # hood seen from above, its open side to the book
    p.plate([(-6, -9), (8, -12), (20, -9), (25, -3), (18, 3), (12, 10), (-4, 10), (-10, 0)], robe, 20, smooth=True, puff=0.7)
    p.pit([(13, -8), (22, -5), (20, 1), (12, 5)], True)
    p.oval(16, -2, 4.4, 5, skin, 16)
    p.line([(18, -4), (20, -1)], "2a2038")
    p.seam([(-7, 0), (10, -2)])
    if a.x:
        p.move(-8, -23, 0.2)
        p.pit([(-16, -11), (16, -11), (16, 9), (-16, 9)])
        p.tear([(3, -18), (23, -18), (23, 16), (7, 16), (10, 0)], 8, -14, 0.5)
        p.move()
        for i, (x, y, t) in enumerate(((8, 24, 0.9), (18, 35, 0.4), (30, 42, -0.3), (42, 36, -0.8), (-6, 34, 2.1), (-26, -52, 0.6))):
            p.move(x, y, t)
            p.plate([(-6, -5), (6, -5), (6, 5), (-6, 5)], Mat("wood", "a8784a"), 26, 1.6)
            p.pit([(-4, -3), (4, -3), (4, 3), (-4, 3)], ink=-0.5)
            p.tube([(7, -1.5), (7, 1.5)], 1.2, BRONZE, 28)
            p.move()


@boss("ruins/cloister", "Bellkeeper of the Cloister", 164, DARK, SUN, plan="Hunched bearer",
      outline="A bell lying on its side, larger than the monk bent under it", uneven="The bell hangs off the left of a crooked yoke; a lead counterweight and the striker are on the right",
      stuff="Cracked bell bronze gone green, black oak yoke, coarse blue-grey habit", who="Deaf and devout. It keeps an hour that nobody else hears",
      shows="Sound leaves the mouth of the bell: the open side is where the gap in each ring will be", idle="It listens with a hand on the bell", walk="Two steps and a rest, the bell swinging against its back",
      wind="The striker is drawn back; the crack in the bell lights", strike="One blow, and the whole figure recoils", hurt="A short dull note", broken="The crack runs through and the bell opens like a jaw, and rings by itself", death="It lays the bell down over its own head, and the last ring fades")
def bellkeeper(p, a):
    habit, oak = Mat("cloth", "56708a"), Mat("wood", "54402e")
    for i, s in ((0, -1), (0.5, 1)):
        p.oval(2 + a.sway(i, 6), s * 9 + 6, 10, 5.5, Mat("hide", "8a8470"), 1)
    p.plate([(-34, -4), (-18, -14), (6, -12), (17, 2), (14, 18), (-6, 26), (-28, 22), (-38, 10)], habit, 3, smooth=True, puff=0.7)
    p.tube([(8, 16), (22, 26), (32, 22)], [6, 5, 3.4], habit, 6)
    b = 0.2 + a.w * 1.1 - a.s * 0.9
    h = (33, 21)
    p.tube([on(b, -6, *h), on(b, 26, *h)], 1.8, oak, 9, smooth=False)
    p.oval(*on(b, 29, *h), 6.5, 6.5, LIME, 9, high=0.7)
    p.tube([(-22, 40), (-6, 14), (14, -34)], [3.4, 4, 3.4], oak, 16)  # the yoke
    chain(p, [(-21, 39), (-24, 46)], BRONZE)
    p.plate([(-32, 42), (-18, 43), (-16, 56), (-34, 55)], Mat("iron", "6c7078"), 8, 3)
    p.move(-10, -26, 2.75 + a.sway(0, 0.05))  # the bell on its side, mouth to the back
    prof = [(-20, -8), (-12, -13), (6, -15), (18, -21), (24, -27), (27, -26), (27, 26), (24, 27), (18, 21), (6, 15), (-12, 13), (-20, 8)]
    p.plate(prof, BRONZE, 14, smooth=False, puff=0.7, grain=T / 4)
    p.pit([(26, -23), (28, -22), (28, 22), (26, 23)])
    for x, w in ((-9, 13), (15, 18)):
        p.seam([(x, -w), (x + 2, 0), (x, w)], True)
    p.line([(26, 4), (18, 1), (13, 6), (5, 2), (1, 5)], VOICE if a.w + a.x + a.s else -0.6)
    p.line([(26, 5), (18, 2)], -0.5)
    p.tube([(-20, 0), (-29, 0)], [5, 4], BRONZE, 20, smooth=False)
    p.move()
    p.plate([(2, -4), (14, -6), (24, 1), (24, 9), (14, 15), (2, 12)], habit, 17, smooth=True, puff=0.7)
    p.pit([(17, -1), (24, 2), (24, 8), (17, 11)], True)
    p.oval(18, 5, 4.5, 4, Mat("bone", "c8b898"), 18)
    if a.x:
        p.move(-10, -26, 2.75)
        p.tear([(-4, 1), (12, -2), (32, 2), (32, 32), (-8, 32)], 5, 11, 0.42)
        p.crack([(-20, 0), (-10, 3), (-3, -1)], VOICE)
        p.crack([(28, -6), (16, -4), (4, -2)], VOICE)
        p.move()


@boss("ruins/crypt", "The Gatekeeper", 180, DARK, SUN, plan="Hermit crab in a tomb",
      outline="A tomb door on uneven legs, with one key as long as a lance", uneven="Right claw is the great key; left claw is a small, quick hand that tries locks",
      stuff="Slate sarcophagus, pale shell limbs, iron keys worn bright at the teeth", who="Locked in with itself. It holds every key but the one to its own lid",
      shows="Every line attack points where the great key points; the lid opens a crack before it collapses the floor", idle="The small claw tries another key in the lid, and fails",
      walk="Sideways, the tomb dragging one corner", wind="The key turns a quarter in the air", strike="The key drives forward and turns", hurt="Something inside knocks back",
      broken="The lid is forced from inside and a second pair of arms joins in", death="The right key at last: the lid opens, and there is nothing in it")
def gatekeeper(p, a):
    slate, limb, iron = Mat("stone", "707a98", "4c6a60", 0.24), Mat("chitin", "c8b494"), Mat("iron", "a8a49c", "7a5238", 0.3, 5)
    for x, b, l, i in ((-26, -2.3, 17, 0), (-10, -1.8, 19, 0.3), (6, -1.4, 16, 0.6), (-24, 2.2, 18, 0.5), (-4, 1.75, 20, 0.1)):
        s = -1 if b < 0 else 1
        leg(p, (x, s * 18), b + a.sway(i, 0.12), l, l * 0.9, -s * 0.9, 4.4, limb, taper=0.3)
    p.tube([(16, -14), (30, -24), (38, -16)], [5, 4, 3], limb, 4)
    claws(p, (38, -16), 0.4, 2, 12, 2.4, limb, 0.9)
    p.tube([(14, 14), (30, 26), (30, 12)], [8, 7.5, 6], limb, 6)
    k, d = 10 * a.s - 16 * a.w, 1 - 2 * a.w
    p.tube([(24 + k, 11), (74 + k, 9)], 3, iron, 12, smooth=False)  # the great key
    p.tube([on(i * T / 8, 7, 24 + k, 11) for i in range(9)], 2.4, iron, 13)
    for x, l in ((60, 9), (67, 12), (73, 7)):
        p.plate([(x - 2.4 + k, 10), (x + 2 + k, 10), (x + 2 + k, 10 + l * d), (x - 2.4 + k, 10 + l * d)], iron, 12, 1)
    o = a.x * 0.35 + a.s * 0.08
    p.plate([(-46, -21), (12, -26), (24, -14), (24, 14), (12, 25), (-46, 22), (-51, 0)], slate, 12, 5)
    if a.x:
        p.pit([(-40, -10), (12, -16), (16, 14), (-38, 16)])
        p.line([(-20, -2), (-14, -2)], VOICE, 2)
    p.move(-42 * (a.x > 0), 0, -o)
    p.plate([(-42 + 42 * (a.x > 0), -16), (8 + 42 * (a.x > 0), -20), (18 + 42 * (a.x > 0), -10), (18 + 42 * (a.x > 0), 10), (8 + 42 * (a.x > 0), 19), (-42 + 42 * (a.x > 0), 17)], LIME, 20, 3)
    q = 42 * (a.x > 0)
    p.tube([(-32 + q, 0), (-16 + q, 0), (0 + q, 0)], [3, 8, 6], WET, 22, flat=0.4)  # the carved sleeper
    p.oval(8 + q, 0, 6, 5.5, WET, 23, high=0.4)
    p.pit([(-7 + q, 9), (-3 + q, 9), (-3 + q, 14), (-7 + q, 14)])
    p.move()
    for y in (-6, 5):
        p.tube([(20, y), (29, y * 1.3)], [1.8, 1.4], limb, 10)
        p.oval(30, y * 1.35, 2.6, 2.6, Mat("plain", "1c1830"), 10)
        p.lamp(30.5, y * 1.35, 1.2, VOICE)


@boss("ruins/throne", "The Cupbearer", 164, DARK, SUN, plan="Tall attendant with a long train",
      outline="A thin bowing servant holding out a basin wider than its shoulders", uneven="Both arms reach to one side; the train sweeps to the other like a wake",
      stuff="Sea-green silk soaked dark at the hem, gilt basin, still black water with one light in it", who="Polite to the point of threat. The guest must drink first",
      shows="What falls from the basin is the pool or bomb it leaves; the basin tips the way it will throw", idle="It keeps the water level while everything else sways", walk="It circles without lifting a foot, the train describing the arc",
      wind="The basin is drawn in to the chest and fills", strike="It is flung in an arc and the sleeves follow", hurt="A little is spilled, and it looks at the spill, not at you", broken="The basin cracks: water runs from it the whole time", death="It drinks what is left")
def cupbearer(p, a):
    silk, hem, gilt = Mat("cloth", "4f9c94"), Mat("cloth", "2f6470"), Mat("iron", "d0a448", "5a8a70", 0.24, 6)
    skin = Mat("plain", "cfd6c0")
    w = a.sway(0, 3)
    p.plate([(4, -10), (-12, -18), (-28, -34 + w), (-50, -44 + w), (-68, -36 + w), (-58, -28), (-70, -20 + w), (-52, -14), (-56, -4), (-34, 2), (-12, 14), (4, 12)], hem, 1, smooth=True, puff=0.4, grain=0.45)
    p.plate([(10, -9), (-6, -14), (-24, -22), (-42, -30 + w), (-34, -12), (-14, 8), (6, 12), (14, 4)], silk, 5, smooth=True, puff=0.6, grain=0.45)
    b = (32 + a.s * 16 - a.w * 12, 20 + a.s * 4 - a.w * 6)
    for y, k in ((-10, 0.1), (11, -0.2)):
        p.tube([(2, y), (18, y + 8 + 6 * k), (b[0] - 8, b[1] + (8 if y > 0 else -8))], [6, 5.5, 3], silk, 9)
        p.tube([(b[0] - 9, b[1] + (8 if y > 0 else -8)), (b[0], b[1] + (13 if y > 0 else -14))], [2.2, 1.6], skin, 10)
    p.move(b[0], b[1], 0.35 + a.s * 0.4)
    p.plate([(-15, -14), (-4, -21), (12, -20), (22, -9), (28, 0), (21, 11), (10, 20), (-6, 19), (-16, 10)], gilt, 13, 3.5, smooth=True)
    p.pit([(-10, -10), (-2, -15), (10, -14), (17, -6), (21, 0), (16, 8), (8, 14), (-4, 13), (-11, 7)], True, -0.9)
    p.line([(-4, -4), (2, -7), (8, -5)], "2f7f86", smooth=True)
    p.line([(0, 6), (7, 8), (12, 4)], "2f7f86", smooth=True)
    p.lamp(5, 1, 2.6, Lit("88ffe4"))
    p.move()
    p.oval(-2, 0, 11, 12, silk, None, high=0.6)
    p.tube([(4, 0), (15, 3), (22, 8)], [6, 5.4, 3.5], skin, None)  # a long bald head, bowed
    p.tube([(-1, -6), (6, -9), (13, -5)], 1.6, gilt, None)
    p.line([(16, 1), (18, 6)], -0.4)
    for i in range(3):
        q = on(0.9 + i * 0.5, 27 + i * 4, b[0] - 6, b[1] - 2)
        p.oval(q[0], q[1], 2.6 - i * 0.5, 2.2 - i * 0.4, Mat("glass", "4fb0b0"), 1)
    if a.x:
        p.move(b[0], b[1], 0.35)
        p.tear([(3, -26), (30, -26), (30, 2), (8, 1)], 9, -10, 0.5)
        p.crack([(8, 1), (1, 6), (-3, 18)], "88ffe4")
        p.move()
        p.under = True
        p.plate([(b[0] + 6, b[1] - 2), (b[0] + 22, b[1] + 8), (b[0] + 14, b[1] + 26), (b[0] - 6, b[1] + 38), (b[0] - 34, b[1] + 34), (b[0] - 28, b[1] + 22), (b[0] - 8, b[1] + 16)], Mat("glass", "4fb0b0"), 0.5, smooth=True, puff=0.15)
        p.under = False


@boss("sovereign", "The Hollow Sovereign", 208, DARK, SUN, plan="Empty regalia",
      outline="A lopsided mantle of broken slabs, one arm of masonry as big as the rest of it, a crown that has slipped",
      uneven="Right arm: a gauntlet the size of a doorway. Left arm: withered, still holding the orb of office",
      stuff="Wet limestone, tarnished gold, a torn train of violet cloth", who="There is nobody inside. The rite needs a king, so the regalia goes on without one",
      shows="You look straight down into the collar: what lights up in that dark is the next attack. The crown points at the gap in each ring",
      idle="The slabs breathe apart and close; something small moves in the collar", walk="It drags itself by the great hand and the train follows", wind="The slabs lift and the dark inside grows",
      strike="The gauntlet comes down flat; the crown jolts", hurt="A slab turns over and shows its unworked side", broken="Phase two: the crown breaks open and the slabs drift out. Phase three: the mantle is a ring of pieces round an open hole, and the hand moves by itself",
      death="Each piece is set down in its proper place, crown last, as if for the next one")
def sovereign(p, a):
    stone, wet = Mat("stone", "7d7f7c", "4f7a5c", 0.36, 9), Mat("stone", "56606a", "3e6858", 0.3, 8)
    gold, cloth = Mat("iron", "b08a3c", "3f7a6c", 0.36, 6), Mat("cloth", "4a3466", "33244c", 0.3)
    glow = Lit("ee60f4")
    o = a.x * 7
    # a train of drowned cloth, torn on the left
    p.plate([(-6, -36), (-34, -46), (-52, -40), (-60, -28), (-70, -30), (-66, -12), (-84, -8 + a.sway(0, 2)), (-70, 6), (-82, 20 + a.sway(0.3, 2)), (-62, 27), (-52, 38), (-28, 34), (0, 30)], cloth, 0, smooth=True, puff=0.35)
    # small arm, withered, still holding the orb of office
    p.tube([(4, -30), (22, -42), (38, -34 + a.sway(0.1, 2))], [6, 4, 3], wet, 5)
    p.oval(42, -31 + a.sway(0.1, 2), 6.5, 6.5, gold, 9)
    p.seam([(37, -31), (48, -31)])
    # great arm: masonry in the shape of a gauntlet
    d = -18 * a.w + 16 * a.s
    k, h = (24 + d * 0.4, 52), (58 + d, 40 - a.s * 6)
    p.tube([(-2, 34), k], [15, 13], stone, 8, smooth=False)
    p.tube([k, h], [12, 15], wet, 11, smooth=False)
    p.oval(k[0], k[1], 13, 12, gold, 17, high=0.5)
    p.plate([(h[0] - 12, h[1] - 16), (h[0] + 8, h[1] - 17), (h[0] + 14, h[1] - 6), (h[0] + 14, h[1] + 12), (h[0] - 8, h[1] + 17)], stone, 22, 3.5)
    for i in range(4):
        p.tube([(h[0] + 11, h[1] - 11 + i * 8), (h[0] + 23 - a.s * 4, h[1] - 12 + i * 7.4), (h[0] + 28 - a.s * 8, h[1] - 9 + i * 6)], [4.6, 4, 2.4], stone if i % 2 else wet, 20)
    p.seam([(h[0] - 8, h[1] - 6), (h[0] + 10, h[1] - 4)])
    # mantle: broken slabs round nobody
    slabs = [[(-44, -8), (-38, -33), (-16, -44), (-12, -24), (-22, -8)], [(-14, -45), (12, -42), (18, -25), (-9, -23)],
             [(-46, -5), (-23, -5), (-18, 14), (-36, 30), (-48, 16)], [(-33, 32), (-15, 16), (4, 22), (6, 44), (-16, 46)],
             [(20, -26), (31, -12), (22, -5), (8, -18)]]
    for i, q in enumerate(slabs):
        mx, my = sum(v[0] for v in q) / len(q), sum(v[1] for v in q) / len(q)
        f = o / (math.hypot(mx, my) or 1)
        p.plate([(x + mx * f, y + my * f) for x, y in q], stone if i % 2 == 0 else wet, 24 + i % 3, 4, tip=(mx / 260, my / 260))
        p.seam([(q[0][0] * 0.94 + mx * f, q[0][1] * 0.94 + my * f), (mx * (1 + f), my * (1 + f)), (q[2][0] * 0.94 + mx * f, q[2][1] * 0.94 + my * f)])
    # the collar, and the dark inside it
    p.plate([(-22, -20), (4, -24), (20, -8), (18, 12), (0, 21), (-20, 14), (-26, -2)], gold, 30, 4, smooth=True)
    p.pit([(-16, -14), (3, -17), (13, -6), (11, 8), (-1, 14), (-15, 9), (-19, -2)], True)
    for i in range(3 + int(a.x * 4)):
        q = on(i * 2.4 + a.t * T * 0.3, 5 + i, -3, -1)
        p.line([q, (q[0] + 2, q[1])], glow, 2)
    # the crown has slipped to one side
    c = [on(-0.35 + i * T / 9, 17, 9 + o, -9 - o) for i in range(9)]
    if a.x > 0.5:
        c = c[:7]
    p.tube(c + ([c[0]] if a.x <= 0.5 else []), 3.2, gold, 36)
    for i, q in enumerate(c):
        if i not in (2, 5):
            t = math.atan2(q[1] + 9 + o, q[0] - 9 - o)
            p.tube([q, on(t, 9 if i % 2 else 13, *q)], [3, 0.7], gold, 38)
    p.rivets(c, 0.4)
