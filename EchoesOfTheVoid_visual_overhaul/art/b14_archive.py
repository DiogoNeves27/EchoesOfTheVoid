from ink import *
from roster import boss

DARK, SUN = "1e1626", "fff8e0"
PAGE = Mat("paper", "f0e6cc")
LEATH = Mat("hide", "8c4c40", "5c3438", 0.24, 6)
OAK = Mat("wood", "8c6040")
INK = Mat("chitin", "2c2c44")
CLOTH = Mat("cloth", "64587c")
BRASS = Mat("iron", "d0a458", "6c6450", 0.2, 5)
READ = Lit("ffb86c")


def book(p, x, y, w, h, t, hexa, z):
    p.move(x, y, t)
    p.plate([(-w, -h), (w, -h), (w, h), (-w, h)], Mat("hide", hexa), z, 1.4)
    p.plate([(-w + 1.5, h - 2.6), (w - 1, h - 2.6), (w - 1, h), (-w + 1.5, h)], PAGE, None, 0.6)
    p.line([(-w + 3, -h + 2), (w - 3, -h + 2)], "e8c878")
    p.move()


@boss("archive/stacks", "The Shelver", 192, DARK, SUN, plan="Porter with shelves", outline="A knuckle-walking ape under two bookcases roped to its back, one of them about to slide off", uneven="The left case is full and tall; the right is empty to the third shelf and has swung out", stuff="Oak shelves, calfskin spines, rope, grey-violet fur",
      who="A place for everything. You are not in your place", shows="A shelf tips on the side the wall will come from", idle="It moves one book one place along", walk="Knuckles and feet, and a creak", wind="It rears until the cases touch the ground", strike="Shelves slam down in rows", hurt="Books fall and it cannot leave them",
      broken="The empty case breaks and it uses the boards", death="It is found under T")
def shelver(p, a):
    fur, skin = Mat("fur", "7c6c90"), Mat("hide", "54485c")
    for s, i in ((-1, 0), (1, 0.5)):
        p.tube([(-26, s * 16), (-34 + a.sway(i, 5), s * 32), (-22 + a.sway(i, 5), s * 36)], [10, 8, 6], fur, 1)
        d = a.sway(i + 0.5, 7) - a.w * 10 + a.s * 10
        p.tube([(14, s * 20), (26, s * 42), (50 + d, s * 34)], [13, 10, 8], fur, 4)
        hand(p, (50 + d, s * 34), -s * 0.2, 12, skin, 4, 0.22, 2.8)
    p.plate([(28, -14), (14, -26), (-14, -24), (-34, -14), (-34, 14), (-14, 24), (14, 26), (28, 14)], fur, 5, smooth=True, puff=0.9)
    cols = ("a84c44", "4c7c84", "c89c50", "5c8454", "8c5490", "d8c8a0")
    for (x, y, t, n, full) in ((-14, -20, 0.05, 4, 4), (-20, 21, 0.42 + a.sway(0, 0.05), 4, 1)):
        p.move(x, y, t)
        p.plate([(-38, -14), (34, -14), (34, 14), (-38, 14)], OAK, 20, 3)
        for i in range(n):
            x0 = -35 + i * 17.4
            p.pit([(x0, -10), (x0 + 14, -10), (x0 + 14, 10), (x0, 10)], ink=-0.55)
            if i < full:
                for k in range(5):
                    p.plate([(x0 + 1, -9.4 + k * 3.9), (x0 + 11 + (k * 5 % 4), -9.4 + k * 3.9), (x0 + 11 + (k * 5 % 4), -6 + k * 3.9), (x0 + 1, -6 + k * 3.9)], Mat("hide", cols[(i * 3 + k) % 6]), 24, 0.9)
        p.move()
    p.tube([(-2, -38), (0, 0), (-8, 38)], 2, Mat("bone", "c8a878"), 34)
    p.oval(32, 0, 12, 11, fur, 22, high=0.85)
    p.plate([(34, -8), (44, -6), (47, 0), (44, 6), (34, 8), (32, 0)], skin, 28, smooth=True, puff=0.6)
    for y in (-3.5, 3.5):
        p.oval(42, y, 3, 3, BRASS, 33, high=0.3)
        p.lamp(42.5, y, 1.2, READ)
    book(p, 24, -22, 6, 4, 0.9, "4c7c84", 26)
    if a.x:
        p.move(-20, 21, 0.42)
        p.tear([(-4, -20), (44, -20), (44, 20), (-8, 20)], 26, 4, 0.9)
        p.tear([(-44, 2), (-6, 0), (-10, 20), (-44, 20)], -8, 12, -0.5)
        p.move()
        for s in (-1, 1):  # a board in each hand
            p.move(54, s * 34, s * -0.5 + 0.2)
            p.plate([(-6, -5), (32, -6), (35, 1), (30, 5), (-6, 5)], OAK, 30, 1.6)
            p.move()


@boss("archive/rooms", "The Silent Reader", 192, DARK, SUN, plan="Open book that walks", outline="A great open book lying on its face, its uneven pages lifting like wings, a thin neck out of the spine", uneven="The left cover carries nearly all the pages; only a few are left on the right", stuff="Foxed paper, red cloth boards, a ribbon", who="It turns one page a year. This year's was very good", shows="A page lifts for every sheet that will come loose",
      idle="A page trembles", walk="On its corners, hush", wind="It rises on its spine", strike="Pages riffle and fly", hurt="It loses its place", broken="The spine cracks and it reads aloud", death="It closes")
def reader(p, a):
    board = Mat("cloth", "a04848", "6c343c", 0.2)
    for s, i in ((-1, 0), (1, 0.5)):
        for x in (-34, 30):
            q = (x * 1.2 + a.sway(i + (x > 0) * 0.5, 5), -72 if s < 0 else 46)
            p.tube([(x, -40 if s < 0 else 26), q], [3, 1.6], INK, 1, smooth=False)
            p.oval(q[0], q[1], 4, 3, INK, 1)
    p.plate([(-46, -66), (42, -58), (44, 0), (30, 30), (-40, 40), (-50, 0)], board, 3, 2.4)
    for s, n, w in ((-1, 7, 55), (1, 3, 27)):
        for i in range(n):
            lift = (a.w * 8 + a.s * 14) * (i > n - 4) + a.sway(i * 0.15, 1.5) * (i == n - 1)
            y1 = s * (w - i * 1.7 - lift * 0.9)
            p.plate([(-42 + i * 0.5, s * 2), (38 - i * 0.5, s * 2), (39 - i * 0.8 + lift * 0.3, y1), (-41 + i * 0.8 + lift * 0.5, y1 + s * (i % 2) * 2)], PAGE, 7 + i * 1.3 + lift * 0.4, 1.2, tip=(0, -s * (0.05 + 0.02 * lift)))
        y0 = s * 10
        for k in range(8):
            for r in range(4 if s < 0 else 1):
                x = -34 + k * 8.4
                p.line([(x, s * (8 + r * 10.5)), (x, s * (15 + r * 10.5 + (k * 5 + r) % 3))], -0.4)
    p.plate([(-20, -38), (6, -37), (6, -22), (-20, -23)], Mat("paper", "b8a48c"), None, 1)
    p.line([(-16, -34), (-8, -27), (0, -33)], "8c4848", 1, True)
    p.tube([(-52, 0), (44, 0)], 3.6, board, 14, smooth=False)
    p.tube([(-50, 0), (-66, 8 + a.sway(0, 3)), (-82, 2 + a.sway(0.2, 4))], [2.4, 2.2, 1.6], Mat("cloth", "d8a850"), 12)
    p.tube([(40, 0), (54, -5), (64, 2)], [5, 4, 4], CLOTH, 20)
    p.oval(70, 4, 9, 8, Mat("plain", "ecdccc"), 24, high=0.8)
    p.plate([(72, -4), (62, -5), (56, 4), (62, 12), (72, 12), (67, 4)], CLOTH, 30, 1.4, smooth=True, puff=0.6)
    p.tube([(76, 0), (76, 8)], 1.2, BRASS, 34)
    p.lamp(76, 1, 1.4, READ)
    p.lamp(76, 7, 1.4, READ)
    if a.x:
        p.tear([(-60, 2), (-20, 5), (10, 1), (56, 4), (56, 54), (-60, 54)], -2, 12, 0.2)
        p.crack([(-50, 1), (-24, 3), (4, 0), (40, 3)], READ, 5)
        for i, (x, y, t) in enumerate(((-64, -30, 0.4), (62, -34, 1.1), (66, 32, 0.6), (-70, 34, 1.9), (30, -76, 0.2))):
            p.move(x, y, t)
            p.under = True
            p.plate([(-9, -7), (9, -6), (8, 7), (-9, 6)], PAGE, 1, 0.8)
            p.under = False
            p.move()


@boss("archive/rotunda", "Globe-bearer Atl", 192, DARK, SUN, plan="Beetle with a world", outline="A small strong beetle pushing a globe three times its size with its back legs", uneven="The globe is flat on one side where it was put down once; the stand's broken meridian ring hangs off it", stuff="Varnished paper seas, cracked plaster, brass ring, plum shell", who="It has been put down here before. It remembers each time",
      shows="It turns the globe until your side is underneath", idle="It rolls the world a hand's breadth and back", walk="The globe leads, or follows; you cannot tell who is driving", wind="It braces against the floor", strike="The world comes at you", hurt="A continent flakes off", broken="The globe cracks open: there is another in it", death="It lies on its back and holds it up")
def atl(p, a):
    shell, sea, land = Mat("chitin", "7c4c6c"), Mat("paper", "6ca4b4"), Mat("paper", "d8c088")
    for x, s, t in ((40, -1, 0.7), (40, 1, 0.7), (32, -1, 1.5), (32, 1, 1.5)):
        leg(p, (x, s * 9), s * t + a.sway((s > 0) * 0.5 + t, 0.15), 16, 14, -s * 0.8, 3.4, INK, taper=0.4)
    p.shift(a.s * 16 - a.w * 10, a.w * -2)
    cx, cy, r = -26, 2, 42
    pts = [on(k * T / 26, r if not 0.9 < (k * T / 26) < 1.9 else r * 0.9, cx, cy) for k in range(26)]
    p.plate(pts, sea, 3, smooth=True, puff=1.0)
    o = a.t * 14 + a.s * 40 - a.w * 26
    for q in ([(-54, -14), (-40, -28), (-26, -22), (-24, -8), (-36, -2), (-46, 4)], [(-14, 2), (0, -6), (10, 4), (2, 20), (-10, 16)], [(-40, 18), (-26, 14), (-24, 28), (-36, 32)], [(-14, -30), (-4, -26), (-8, -18)]):
        p.plate([(x + o * 0.3, y) for x, y in q], land, None, 0.8, smooth=True)
    for k in (-0.55, 0, 0.55):
        p.line([(cx + math.sin(k) * 40, cy - 38 * math.cos(k)), (cx + math.sin(k) * 40 + k * 10, cy), (cx + math.sin(k) * 40, cy + 38 * math.cos(k))], -0.25, 1, True)
        p.line([(cx - 38 * math.cos(k), cy + math.sin(k) * 40), (cx + 38 * math.cos(k), cy + math.sin(k) * 40)], -0.25)
    p.tube([on(2.0 + i * 0.33, 47, cx, cy) for i in range(11)], 2.6, BRASS, 40)
    p.tube([on(2.0, 47, cx, cy), on(1.8, 58, cx, cy)], [2.6, 1.8], BRASS, 40, smooth=False)
    if a.x:
        p.tear([(-76, -52), (24, -52), (22, -20), (2, -26), (-10, -12), (-26, -18), (-40, -6), (-54, -12), (-76, -2)], -10, -12, -0.22, Mat("paper", "2c3040"))
        p.tear([(-6, 14), (22, 4), (26, 40), (-8, 52), (-14, 34)], 10, 14, 0.4, Mat("paper", "2c3040"))
        p.oval(cx + 3, cy, 24, 24, Mat("paper", "c87c4c"), 30, high=0.8)  # the one inside
        for q in ([(-38, -8), (-26, -16), (-20, -4), (-32, 2)], [(-18, 4), (-8, 2), (-10, 14), (-20, 12)]):
            p.plate(q, Mat("paper", "7c4c6c"), None, 0.8, smooth=True)
        p.lamp(cx + 6, cy - 6, 2.4, READ)
    p.shift(a.s * 8 - a.w * 5, 0)
    for s in (-1, 1):  # hind legs on the globe
        p.tube([(28, s * 10), (12, s * 30), (-6, s * 26)], [5, 4, 2.6], INK, 40, smooth=False)
    p.plate([(18, 0), (24, -14), (40, -16), (50, -8), (50, 9), (40, 17), (24, 15)], shell, 44, smooth=True, puff=0.9)
    p.seam([(20, 0), (44, 0)])
    p.plate([(48, -9), (60, -10), (72, -6), (66, 0), (72, 7), (60, 11), (48, 10)], INK, 42, 2.4, smooth=False, puff=0.4)
    for y in (-6, 7):
        p.lamp(56, y, 1.6, READ)


@boss("archive/forbidden", "[name removed]", 176, DARK, SUN, plan="Figure under redaction", outline="A man's shape covered by black bars of different lengths, some sticking out where there should be nothing", uneven="Bars run out further on the left; the right hand is the only part nobody covered", stuff="Dead flat black, a paper-white hand, one stamped seal", who="[removed]", shows="Bars slide over the part of the floor that will stop existing", idle="A bar shifts, showing nothing",
      walk="It is described as being somewhere else", wind="Every bar lines up", strike="The floor under you is struck out", hurt="A word shows, and is covered", broken="The bars fall and there is still nothing you can read", death="No record")
def removed(p, a):
    bar, man = Mat("plain", "2a2838"), Mat("paper", "c4b8b4")
    p.plate([(18, -8), (6, -24), (-18, -26), (-40, -16), (-44, 14), (-18, 26), (6, 24), (18, 8)], man, 2, smooth=True, puff=0.7)
    p.oval(18, 0, 11, 10, man, 8, high=0.8)
    p.tube([(4, 20), (20, 34), (36, 26)], [7, 5, 3.6], man, 6)
    hand(p, (36, 26), -0.2, 11, man, 4, 0.28, 1.6)
    p.tube([(4, -20), (24, -32), (36, -22)], [7, 5, 4], man, 6)
    rows_ = [(26, -14, 12), (18, -26, 14), (9, -52, 20), (0, -30, 30), (-9, -44, 24), (-18, -34, 32), (-27, -58, 14), (-36, -22, 26), (-45, -30, 12), (36, -34, -14)]
    for i, (x, y0, y1) in enumerate(rows_):
        d = (math.sin(i * 2.1 + a.t * T) * 3) * (1 - a.w) + (12 if a.x and i % 2 else 0) + a.s * (i % 3 - 1) * 18
        if a.w:
            y0, y1 = y0 + (-40 - y0) * a.w, y1 + (40 - y1) * a.w
        p.plate([(x - 3.4, y0 + d), (x + 3.4, y0 + d), (x + 3.4, y1 + d), (x - 3.4, y1 + d)], bar, 26 + i % 2, 0.7)
        p.line([(x + 3, y0 + d + 1), (x + 3, y1 + d - 1)], 0.35)
    p.plate([(-22, 12), (-6, 10), (-4, 24), (-20, 26)], Mat("wax", "b83c3c"), 32, 2, smooth=True)
    p.line([(-18, 15), (-8, 21)], 0.4, 2)


@boss("archive/index", "The Cataloguer", 208, DARK, SUN, plan="Centipede of card drawers", outline="A chain of little oak cabinets on many feet, one drawer always sticking out, scissors in front", uneven="Drawers open to the right only; the third one is missing and its cards trail behind", stuff="Oak, brass handles, cream index cards, nickel scissors", who="It has a card for you. It is asking how you spell it", shows="Drawers slide open in the order the lines will be drawn",
      idle="It flicks through cards with a sound like rain", walk="Sideways, every foot in turn", wind="It finds the card", strike="It cuts it", hurt="Cards out of order. Unforgivable", broken="It empties every drawer", death="It is filed")
def catalog(p, a):
    w = lambda i: a.sway(i * 0.15, 4)
    units = [(-70, 26, 0.5), (-50, 8, 0.75), (-28, -10, 0.45), (-4, -14, -0.05), (20, -4, -0.4)]
    p.tube([(x, y + w(i)) for i, (x, y, t) in enumerate(units)] + [(40, 6)], 6, INK, 2)
    for i, (x, y, t) in enumerate(units):
        p.move(x, y + w(i), t)
        for s in (-1, 1):
            for d in (-6, 5):
                k = a.sway(i * 0.2 + (d > 0) * 0.5 + (s > 0) * 0.25, 4)
                p.tube([(d, s * 13), (d + k, s * 25), (d + k + 3, s * 31)], [2.2, 1.8, 1], INK, 1, smooth=False)
        p.plate([(-11, -16), (11, -16), (11, 16), (-11, 16)], OAK, 8, 2.4)
        o = (12 if i == 3 else 3 + (i * 5 % 4)) + a.w * 6 + a.x * 11
        if i != 1:
            p.plate([(-8, 10), (8, 10), (8, 16 + o), (-8, 16 + o)], OAK, 7, 1.4)
            p.plate([(-6, 12), (6, 12), (6, 13 + o), (-6, 13 + o)], PAGE, 9, 0.8)
            for k in range(int(o / 3)):
                p.line([(-5, 14 + k * 3), (5, 14 + k * 3)], -0.35)
            p.tube([(-2.4, 17 + o), (2.4, 17 + o)], 1.5, BRASS, 12)
        else:
            p.pit([(-7, 9), (7, 9), (7, 16), (-7, 16)])
        p.plate([(-6, -11), (6, -11), (6, -4), (-6, -4)], PAGE, None, 0.7)
        p.line([(-4, -8), (4, -8)], -0.5)
        p.move()
    for i, (x, y, t) in enumerate(((-60, 44, 0.4), (-76, 54, 1.0), (-48, 56, -0.3), (-88, 42, 0.1))):
        p.move(x, y, t + a.sway(i * 0.2, 0.2))
        p.plate([(-6, -4), (6, -4), (6, 4), (-6, 4)], PAGE, 1, 0.6)
        p.line([(-4, 0), (3, 0)], -0.5)
        p.move()
    p.tube([(28, 0), (42, 8), (50, 10)], [6, 5, 5], INK, 12)
    p.oval(52, 10, 9, 9, INK, 16, high=0.85)
    for y in (6, 14):
        p.oval(57, y, 3.4, 3.4, BRASS, 24, high=0.3)
        p.lamp(57.5, y, 1.5, READ)
    g = 0.16 + a.w * 0.4 - a.s * 0.12
    p.tube([(48, 16), (58, 28), (66, 26)], [3.4, 3, 2.4], INK, 18)
    for s in (-1, 1):
        p.move(72, 26, s * g - 0.1)
        p.tube([on(k * T / 8, 4.5, -10, s * 4) for k in range(9)], 1.3, BRASS, 20)
        p.plate([(-4, -s * 2), (4, s * 3), (30, s * 0.4), (4, -s * 1)], Mat("iron", "dce4e8"), 21 + s, 1.2)
        p.move()
    if a.x:
        p.under = True
        for i in range(16):
            q = (-88 + i * 37 % 150, (-1 if i % 2 else 1) * (40 + i * 13 % 38) + (6 if i % 2 else 8))
            p.move(q[0], q[1], i * 1.1)
            p.plate([(-6, -4), (6, -4), (6, 4), (-6, 4)], PAGE, 1, 0.6)
            p.move()
        p.under = False
        for i, (x, y, t) in enumerate(units):
            p.move(x, y + w(i), t)
            p.pit([(-7, 17), (7, 17), (7, 27), (-7, 27)])
            p.move()


@boss("archive/desk", "The Copyist", 192, DARK, SUN, plan="Hunched scribe", outline="A round back like an inkwell, four long thin arms with pens all on one side", uneven="Four writing arms on the right; one short arm on the left holding the page still", stuff="Blue-black glaze, ink, goose quills, sleeve guards", who="Everything it writes is yours, slightly wrong", shows="The nibs drop a blot where each blot will burst", idle="All four pens write, and one of them stops to listen",
      walk="It circles so as not to smudge", wind="Four pens dip", strike="Four strokes", hurt="It crosses that out", broken="It writes on itself", death="It signs your name")
def copyist(p, a):
    glaze, skin, quill = Mat("chitin", "44588c"), Mat("plain", "dcccb8"), Mat("feather", "f4ecd8")
    for i, s in ((0, -1), (0.5, 1)):
        p.oval(-4 + a.sway(i, 6), s * 14, 12, 7, INK, 1)
    p.plate([on(k * T / 14, 30 if k % 7 else 27, -16, 0) for k in range(14)], glaze, 3, smooth=True, puff=0.9)
    if a.x:  # its own back is the page
        p.plate([on(k * T / 14, 27, -16, 0) for k in range(14)], PAGE, 6, smooth=True, puff=0.5)
        for r in range(9):
            y = -21 + r * 5.2
            for k in range(6):
                x = -37 + k * 8 + r % 3
                if math.hypot(x + 14, y) < 24:
                    p.line([(x, y), (x + 3 + (k * 3 + r) % 4, y + (k + r) % 2)], "2c2c44")
    p.oval(-20, 0, 13, 13, BRASS, 30, high=0.25)
    p.oval(-20, 0, 9.5, 9.5, Mat("glass", "242440"), 34, high=0.1)
    p.line([(-25, -4), (-20, -6)], 0.7)
    for i, (t, l) in enumerate(((0.55, 48), (0.95, 50), (1.35, 46), (1.8, 42))):
        t += a.sway(i * 0.25, 0.08) - a.w * 0.12 * i + a.s * 0.12 * i
        k = on(t, l * 0.55, -4 - i * 5, 18)
        h = on(t - 0.8 + a.x * 3.3, l * 0.5, *k)
        p.tube([(-4 - i * 5, 16), k], [4.4, 3], CLOTH, 6 + i, smooth=False)
        p.tube([k, h], [2.8, 2], skin, 7 + i, smooth=False)
        p.oval(k[0], k[1], 3.6, 3.6, CLOTH, 12 + i, high=0.7)
        t += a.x * 3.4
        q, e = on(t - 0.4, 12, *h), on(t - 0.4 + math.pi, 24, *h)
        n = on(t - 0.4 + 1.57, 3.4, *e)
        p.plate([q, on(t - 0.4 + 1.57, 3, *h), n, e, on(t - 0.4 - 1.57, 3, *on(t - 0.4 + math.pi, 14, *h)), h], quill, 16 + i, 1, smooth=False, grain=t)
        p.line([q, e], -0.3)
        p.oval(q[0], q[1], 1.8, 1.8, INK, 17 + i)
    p.tube([(-2, -20), (16, -30), (32, -20)], [6, 5, 3.4], CLOTH, 8)
    hand(p, (32, -20), 0.6, 8, skin, 4, 0.2, 1.2)
    p.plate([(26, -22), (58, -24), (60, 0), (28, 2)], PAGE, 5, 1)
    for k in range(4):
        p.line([(32, -18 + k * 5), (54 - k * 5, -18 + k * 5)], -0.5)
    p.oval(16, -1, 11, 10, skin, 22, high=0.8)
    p.plate([(18, -11), (8, -11), (2, -1), (8, 9), (18, 9), (13, -1)], INK, 30, 2, smooth=True, puff=0.5)
    p.plate([(22, -9), (30, -7), (30, 5), (22, 7)], Mat("glass", "6ca47c"), 32, 1)
    for y in (-4, 3):
        p.lamp(26, y, 1.3, READ)


@boss("redactor", "The Redactor", 280, DARK, SUN, plan="Printing press turned censor", outline="A press on iron feet with a wide ink roller for one arm and a long scraper for the other, dragging a cloak of struck pages", uneven="Right arm: a roller as wide as its shoulders. Left arm: a thin scraper that unfolds twice. The cloak of paper runs off to the left", stuff="Cast iron, black ink still wet, paper by the hundredweight, one red pencil behind where an ear would be",
      who="It was asked to check for errors, and found that everything was", shows="The roller leaves a wet stripe; what is on it stops existing when it dries", idle="It reads a line and strikes it out", walk="The roller goes ahead, and the floor behind it has no detail", wind="The platen lifts", strike="It comes down on the paragraph you are standing in", hurt="Type falls out of it, letters everywhere, none of them yours",
      broken="Phase two: the cloak rises, and each page strikes out one of your lines of retreat. Phase three: it has inked itself over, and only the red pencil is still visible", death="It strikes itself out, slowly, left to right")
def redactor(p, a):
    iron, wet, red = Mat("iron", "6c6480", "443c54", 0.3, 9), Mat("glass", "2c2a44"), Mat("wax", "d84840")
    if a.x:
        iron = Mat("glass", "34304c")
    # cloak of pages
    n = 34
    for i in range(n):
        k = i / n
        x = -34 - (i * 37 % 72) - k * 6
        y = -18 - (i * 23 % 58) + (x + 40) * -0.32 + a.x * -8
        y = y + 34 if i % 4 == 0 else y
        p.move(x + a.sway(k * 2, 2), y + a.sway(k * 2 + 0.3, 2), math.sin(i * 2.7) * 0.7)
        w = 13 + i % 3 * 2
        p.plate([(-w, -9), (w, -9), (w, 9), (-w, 8)], PAGE, 1 + k * 9, 0.9, tip=(math.sin(i) * 0.12, math.cos(i) * 0.12))
        for r in range(4):
            if (i * 5 + r * 3) % 4 == 0:
                p.line([(-w + 3, -6 + r * 4), (w - 4 - (i * r) % 6, -6 + r * 4)], "2a283c", 3)
            else:
                p.line([(-w + 3, -6 + r * 4), (w - 4 - (i * r) % 7, -6 + r * 4)], -0.4)
        p.move()
    for s, i in ((-1, 0), (1, 0.5)):
        for x in (-32, 12):
            q = x + a.sway(i + (x > 0) * 0.5, 5)
            p.plate([(q - 8, s * 26), (q + 14, s * 26), (q + 18, s * 44), (q - 10, s * 44)], iron, 6, 4)
    # frame of the press
    p.plate([(-46, -30), (24, -34), (34, -22), (34, 24), (24, 36), (-46, 32)], iron, 12, 5)
    p.pit([(-36, -20), (12, -22), (12, 22), (-36, 20)], ink=-0.5)
    u = a.w * 10
    p.plate([(-32 + a.sway(0, 1), -17), (8, -18), (8, 18), (-32, 17)], OAK if not a.x else iron, 14 + u, 3)
    p.tube([(-12, -34), (-12, 34)], 6, iron, 26, smooth=False)
    p.tube([(-12, 0), (-12, 1)], 11, BRASS, 30, smooth=False)
    p.tube([(-12, 0), (-34, -30)], [3.4, 2.6], BRASS, 34, smooth=False)
    p.oval(-36, -33, 6, 6, OAK, 36, high=0.9)
    p.rivets([(-42, -26), (-42, 28), (20, -30), (20, 32)])
    # roller arm
    b = 0.12 - a.w * 0.4 + a.s * 0.35
    k = on(b + 0.75, 40, 22, 34)
    c = on(b + 0.05, 36, *k)
    p.oval(18, 36, 15, 14, iron, 24, high=0.6)
    p.tube([(20, 36), k], [11, 9], iron, 22, smooth=False)
    p.tube([k, c], [8, 7], iron, 23, smooth=False)
    p.move(c[0], c[1], b)
    p.tube([(0, -32), (0, 32)], 3, BRASS, 24, smooth=False)
    for s in (-1, 1):
        p.tube([(0, s * 32), (16, s * 32)], 3, BRASS, 25, smooth=False)
    p.plate([(4, -29), (4, 29), (28, 29), (28, -29)], wet, 22, 11)
    p.line([(12, -26), (12, 22)], 0.7)
    p.line([(9, -22), (9, -6)], 0.5)
    for i, (y, l) in enumerate(((-20, 7), (-4, 12), (6, 5), (19, 9))):
        p.tube([(27, y), (28 + l, y)], [2.6, 1.6], wet, 21)
    p.move()
    # scraper arm
    b2 = -0.55 - a.w * 0.6 + a.s * 0.9
    k2 = on(b2, 40, 20, -34)
    k3 = on(b2 + 1.2, 34, *k2)
    p.oval(18, -34, 11, 10, iron, 24, high=0.6)
    p.tube([(20, -34), k2], [6, 5], iron, 22, smooth=False)
    p.tube([k2, k3], [4.6, 4], iron, 23, smooth=False)
    p.oval(k2[0], k2[1], 6, 6, BRASS, 28, high=0.5)
    p.move(k3[0], k3[1], b2 + 0.7)
    p.plate([(-6, -5), (8, -7), (34, -20), (38, -16), (36, 16), (32, 18), (8, 7), (-6, 5)], Mat("iron", "dce0ec"), 26, 1.8)
    p.line([(35, -15), (34, 14)], 0.6)
    p.move()
    # hood and reading light
    p.plate([(16, -13), (34, -16), (52, -8), (56, 0), (52, 9), (34, 17), (16, 14), (10, 0)], INK, 32, smooth=True, puff=0.85)
    p.pit([(42, -7), (53, -4), (54, 4), (42, 8)], True)
    p.plate([(44, -6), (52, -4), (52, 4), (44, 6)], PAGE, 40, 1.4) if not a.x else None
    p.line([(48, -4), (48, 5)], "2a283c", 3) if not a.x else None
    p.tube([(28, 14), (48, 22)], [2.6, 2.6], red, 44, smooth=False)
    p.tube([(48, 22), (53, 24)], [2.4, 0.6], Mat("wood", "f0c898"), 44, smooth=False)
    if a.x:
        p.lamp(47, 0, 2.4, Lit("ff6c5c"))
