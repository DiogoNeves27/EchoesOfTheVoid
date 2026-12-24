from ink import *
from roster import boss

DARK, SUN = "2c1610", "fff8cc"
GOLD = Mat("chitin", "e0a040", "8c5428", 0.3, 6)
DARKC = Mat("chitin", "6c4028")
WAX = Mat("wax", "f0d078")
HONEY = Mat("glass", "f0981c")
FUZZ = Mat("fur", "e8c070")
WING = Mat("glass", "f0e8c8")
EYES = Lit("fff4a0")


def bug_legs(p, a, roots, l1, l2, w, mat):
    for i, (x, s, b) in enumerate(roots):
        leg(p, (x, s * 9), s * b + a.sway(i * 0.5 % 1, 0.15), l1, l2, -s * 0.9 if b > 1.5 else s * 0.7, w, mat, taper=0.25)


@boss("hive/comb", "The Uncapper", 220, DARK, SUN, plan="Mantis with a knife", outline="A narrow upright body, one forearm a long flat uncapping knife, the other a small comb fork", uneven="Right: the knife, as long as the body. Left: the fork, held close", stuff="Amber shell, steel heated blue at the edge, flakes of wax",
      who="It opens what the others seal, and does not ask what is in it", shows="The cells it scores on the floor open in the order it scored them", idle="It cleans the knife on its leg", walk="Rocking, forward, back, forward", wind="The knife folds under the chin", strike="One flat slice", hurt="It checks the edge",
      broken="It breaks the knife in two and uses both", death="It folds up like a tool")
def uncapper(p, a):
    bug_legs(p, a, ((-6, -1, 1.2), (-6, 1, 1.2), (-22, -1, 2.0), (-22, 1, 2.0)), 26, 28, 3, DARKC)
    for s in (-1, 1):
        p.plate([(-6, s * 3), (-30, s * 14), (-66, s * 13), (-72, s * 4), (-30, s * 1)], WING, 8, 1.4, smooth=True, tip=(0, s * 0.15))
    p.plate([(0, -7), (-20, -12), (-46, -12), (-68, 0), (-46, 11), (-20, 12), (0, 7)], GOLD, 5, smooth=True, puff=0.8)
    for x in (-18, -30, -42, -54):
        p.seam([(x, -11), (x - 3, 0), (x, 11)], True)
    p.tube([(-4, 0), (14, 0), (32, 0)], [7, 5, 6], GOLD, 10)
    b = 0.35 - a.w * 1.6 + a.s * 0.5
    k = (20 - a.w * 8, 28)
    p.tube([(26, 5), k], [4.4, 4.4], GOLD, 14, smooth=False)
    p.move(k[0], k[1], b - 0.35)
    p.plate([(-8, -4), (10, -6), (58, -5), (74, 2), (58, 5), (-6, 5)], Mat("iron", "d8dce0", "7c9cc4", 0.3), 18, 1.6)
    p.line([(8, 3), (66, 3)], 0.5)
    for x in (4, 12):
        p.oval(x, -1, 2.6, 2, WAX, None)
    p.move()
    p.tube([(26, -5), (22, -22), (42, -20)], [4, 3.4, 2.4], GOLD, 14)
    for i in range(5):
        p.tube([(42, -28 + i * 4), (56, -28 + i * 4)], [1.2, 0.7], Mat("iron", "d8dce0"), 16, smooth=False)
    p.tube([(42, -29), (42, -11)], 2, DARKC, 17, smooth=False)
    p.plate([(32, -13), (38, -14), (48, 0), (38, 14), (32, 13), (30, 0)], GOLD, 22, smooth=True, puff=0.7)
    for s in (-1, 1):
        p.oval(35, s * 11, 4.6, 5.4, DARKC, 26, high=0.9)
        p.lamp(37, s * 11.5, 1.3, EYES)
        p.tube([(42, s * 3), (56, s * 14), (62, s * 28)], [1.2, 1, 0.6], DARKC, 20)
    if a.x:
        p.move(k[0], k[1], b - 0.35)
        p.tear([(32, -12), (84, -12), (84, 12), (28, 12), (34, 0)], 0, -40, -0.5)
        p.move()


@boss("hive/stores", "Quartermaster Bezz", 184, DARK, SUN, plan="Honeypot ant", outline="A tiny clerk in front of an abdomen like a lantern, jars strapped down one side", uneven="Jars on the left only; the great amber belly sags to the right", stuff="Stretched skin clear as glass, honey, glazed jars, twine",
      who="Winter is always coming, it says. It has said so for nine hundred summers", shows="A jar is loosened for each bomb; the honey inside slops towards the throw", idle="It counts the jars, sealing and resealing", walk="The belly arrives later", wind="It turns its back", strike="Jars lobbed over the shoulder", hurt="Honey drips and it saves every drop",
      broken="It drinks the reserve and swells until the seams show", death="It bursts, and every worker nearby stops to eat")
def bezz(p, a):
    w = a.sway(0, 2)
    p.face_to(a.w * 2.2 + a.s * 1.4)
    r = 1 + a.x * 0.15
    bug_legs(p, a, ((20, -1, 0.9), (20, 1, 0.9), (12, -1, 1.6), (12, 1, 1.6), (4, -1, 2.0), (4, 1, 2.0)), 18, 18, 2.8, DARKC)
    p.plate([(-6, -14 + w), (-26, -28 * r + w), (-56, -26 * r + w), (-74 * r, -2 + w), (-60, 28 * r + w), (-28, 32 * r + w), (-6, 18 + w)], HONEY, 4, smooth=True, puff=0.95)
    for x, y in ((-16, 4), (-34, 6), (-52, 4)):
        p.plate([(x - 5, y - 20 + w), (x + 4, y - 21 + w), (x + 5, y + 18 + w), (x - 4, y + 19 + w)], DARKC, None, 1.4, puff=0.3)
    p.line([(-62, -14 + w), (-52, -20 + w), (-40, -21 + w)], 0.6, 2, True)
    for i, (x, y) in enumerate(((-46, -34), (-30, -38), (-14, -34), (-38, -48), (-21, -51))):
        x, y = x - a.s * (10 - i * 3), y + w - a.s * (14 + i % 2 * 5)
        p.plate([(x - 7, y - 6), (x + 5, y - 6), (x + 7, y), (x + 5, y + 6), (x - 7, y + 6)], Mat("chitin", ("4c8074", "a85c3c", "d8c8a0")[i % 3]), 10 + i, 3, smooth=True)
        p.oval(x + 6, y, 2.6, 4.4, Mat("cloth", "f0e0b0"), None, high=0.4)
    p.tube([(-54, -28 + w), (-26, -44 + w), (-4, -22 + w)], 1.4, Mat("bone", "b89458"), 18)
    p.tube([(-10, 2), (2, 0), (16, 0)], [5, 8, 9], GOLD, 12)
    p.oval(31, 0, 11, 12, GOLD, 16, high=0.8)
    for s in (-1, 1):
        p.tube([(39, s * 4), (47, s * 7), (50, s * 2)], [2.6, 2.2, 0.8], DARKC, 15)
        p.tube([(36, s * 7), (46, s * 18), (60, s * 16)], [1.6, 1.4, 1], DARKC, 20)
    p.oval(35, -6, 5.5, 5.5, Mat("iron", "d8a040"), 24, high=0.2)
    p.lamp(36, -6, 2.6, EYES)
    p.oval(36, 6, 2.4, 2.4, DARKC, 24, high=0.9)
    p.tube([(18, 8), (32, 22), (44, 18)], [3, 2.6, 2], GOLD, 20)
    p.plate([(38, 12), (54, 14), (52, 28), (36, 26)], Mat("paper", "ecdca8"), 22, 1)
    rows(p, 41, 17, 40, 24, 3, -0.4, 6)
    if a.x:
        for x in (-25, -43):
            p.line([(x, -24), (x - 2, 0), (x, 26)], Lit("ffd060"), 3, True)
        p.crack([(-58, -14), (-66, 0), (-56, 14)], Lit("ffd060"), 4)


@boss("hive/lakes", "The Drowned Drone", 200, DARK, SUN, plan="Drone caught in honey", outline="A heavy bee leaning over, one wing spread and one glued down in a sheet of honey", uneven="The whole right side is under honey, with strands still tied to the ground", stuff="Sodden fur, clear amber, one good wing",
      who="It went back for the honey, and the honey kept it", shows="Honey runs ahead of it and lies where the drops will land", idle="It buzzes with one wing and turns in a circle", walk="Sideways, tearing free at each step", wind="The strands stretch", strike="They snap and it is thrown", hurt="A bubble comes up through the honey",
      broken="The honey sets; it breaks off the wing and comes on foot", death="It is preserved perfectly")
def drone(p, a):
    p.plate([(18, 46), (4, 58), (-20, 62), (-44, 54), (-58, 34), (-30, 40), (-6, 38)] if a.x else [(40, 14), (20, 38), (4, 42), (-8, 58), (-20, 46), (-40, 52), (-56, 32), (-60, 14), (-20, 6)], Mat("stone", "b87c34") if a.x else HONEY, 1, smooth=True, puff=0.25)
    for i, (x, y) in enumerate(((24, 36), (-8, 52), (-42, 46)) if not a.x else ()):
        p.tube([(x * 0.5, 14), (x, y), (x * 1.25, y + 16)], [4, 2.6, 5], HONEY, 2)
    p.shift(a.s * 22 - a.w * 8, a.s * -10 - a.w * 8)
    if a.s:  # torn strands behind it
        for x, y in ((-34, 20), (-52, 14), (-14, 26)):
            p.tube([(x, y), (x - 8, y + 9), (x - 9, y + 16)], [4, 2, 0.8], HONEY, 3)
    bug_legs(p, a, ((14, -1, 0.9), (4, -1, 1.7), (-6, -1, 2.2)), 18, 17, 3.4, DARKC)
    f = a.sway(0, 0.25) + a.w * 0.5 - a.s * 0.7
    p.move(0, 0, -f)
    p.plate([(4, -8), (-2, -46), (-18, -76), (-38, -74), (-40, -46), (-18, -10)], WING, 22, 1.4, smooth=True, tip=(0, -0.2))
    for q in ([(0, -12), (-24, -70)], [(-6, -12), (-34, -60)], [(-10, -34), (-30, -40)]):
        p.line(q, -0.4)
    p.move()
    if a.x:  # snapped off, left standing in the lake
        p.plate([(2, 48), (-20, 40), (-46, 44), (-52, 54), (-20, 56)], WING, 3, 1.4, smooth=True)
        leg(p, (10, 12), 1.1, 18, 17, -0.7, 3.4, DARKC, taper=0.25)
        leg(p, (-8, 12), 1.9, 18, 17, -0.7, 3.4, DARKC, taper=0.25)
    else:
        p.plate([(-6, 6), (-30, 24), (-56, 26), (-62, 14), (-30, 4)], WING, 12, 1.4, smooth=True)
    for i, (x, r) in enumerate(((-52, 11), (-42, 16), (-30, 19), (-18, 20))):
        p.oval(x, 1, 11, r, FUZZ if i % 2 else DARKC, 5 + i, high=0.8)
    p.oval(0, 0, 17, 18, FUZZ, 14, high=0.8)
    p.plate([(14, 6), (4, 22), (-16, 24), (-40, 18), (-46, 6), (-24, 9), (-6, 3)], HONEY, None, 2, smooth=True, puff=0.4)
    p.oval(22, 0, 11, 12, DARKC, 18, high=0.8)
    p.oval(24, -8, 7, 6, Mat("chitin", "a83c2c"), 26, a=0.5, high=0.8)
    p.oval(24, 8, 7, 6, HONEY, 26, a=-0.5, high=0.8)
    p.lamp(27, -8, 1.4, EYES)
    p.tube([(30, -4), (42, -10), (50, -8)], [1.8, 1.4, 1], DARKC, 22)
    p.tube([(30, 4), (38, 14)], [1.8, 1.4], DARKC, 22)


@boss("hive/nursery", "The Pale Matron", 184, DARK, SUN, plan="Nurse larva", outline="A long pale grub curled round a rack of cradles, a nurse's cap on the small head", uneven="She curls to the right; all the cradles are held inside that curve", stuff="Milk-white skin with folds, wax cells, muslin lids",
      who="Hush. They are nearly ready", shows="The lids of the cradles lift where the young will come from", idle="She rocks", walk="She does not leave them", wind="She draws the curve tight", strike="The cradles open; she uncurls round them like a whip", hurt="They cry, and she does",
      broken="She eats the empty cradles and grows a shell", death="She curls round the last one")
def matron(p, a):
    pale, cap = Mat("flesh", "f0dcc4"), Mat("cloth", "f8f4e8")
    c = 1 - a.w * 0.12 + a.s * 0.15
    way = [(-20 * c, 56 * c), (-46 * c, 44 * c), (-58 * c, 14), (-46 * c, -18 * c), (-16, -34 * c), (16, -30), (36, -14)]
    line = curve([q + (r,) for q, r in zip(way, (8, 14, 18, 20, 19, 16, 12))], step=9)
    for i, (x, y, r) in enumerate(line):
        p.oval(x + a.sway(i * 0.08, 1), y, r * 0.75, r, pale, 3 + i * 0.6, a=math.atan2(line[min(i + 1, len(line) - 1)][1] - line[max(i - 1, 0)][1], line[min(i + 1, len(line) - 1)][0] - line[max(i - 1, 0)][0]), high=0.7)
    for i, (x, y) in enumerate(((-28, 24), (-12, 10), (-10, 32), (6, 22), (-26, 4), (4, 0)) if not a.x else ()):  # cradles
        p.plate([on(k * T / 6 + 0.5, 10.5, x, y) for k in range(6)], WAX, 12, 2.5)
        if i % 3 == 1 or a.w or a.s:
            p.pit([on(k * T / 6 + 0.5, 7, x, y) for k in range(6)], ink=-0.55)
            p.oval(x, y, 4.4, 3.6, pale, 13, high=0.8)
        else:
            p.plate([on(k * T / 6 + 0.5, 7.4, x, y) for k in range(6)], cap, 15, 1.4, puff=0.5)
    for i, (x, y) in enumerate(((10, -16), (24, -8), (34, -2))):
        p.tube([(x, y), (x - 2 + i * 3, y + 13 + a.sway(i * 0.3, 2))], [3.4, 1.4], pale, 20)
    if a.x:
        for i, (x, y, r) in enumerate(line[:-1]):
            t = math.atan2(line[i + 1][1] - y, line[i + 1][0] - x)
            if i % 3 == 0:
                p.plate([on(t + v, r * u, x, y) for v, u in ((0.5, 0.9), (1.5, 1.2), (2.5, 1.0), (3.14, 0.6), (-2.5, 1.0), (-1.5, 1.2), (-0.5, 0.9))], WAX, 24 + i, 4)
                p.tube([on(t - 1.5, r * 1.1, x, y), on(t - 1.7, r * 1.1 + 9, x, y)], [3, 0.8], WAX, 24)
    p.oval(44, -8, 11, 11, pale, 24, high=0.8)
    p.plate([(44, -20), (34, -20), (26, -8), (34, 4), (44, 3), (40, -8)], cap, 32, 2, smooth=True, puff=0.6)
    p.line([(42, -19), (38, -8), (42, 2)], "a85c3c")
    for y in (-13, -4):
        p.oval(50, y, 2, 2.4, DARKC, 34, high=0.9)


@boss("hive/guard", "Captain of the Seal", 212, DARK, SUN, plan="Beetle knight", outline="A domed shell, a six-sided shield in front and a halberd taller than the wall it guards", uneven="Shield on the left arm, halberd on the right; one wing-case is cracked and laced shut", stuff="Bronze-brown shell polished by use, wax seals, ribbon",
      who="Sworn to a door with nothing behind it", shows="The halberd is grounded once for each hop to come", idle="It stands. It has stood for so long there are marks", walk="A shield's width at a time", wind="Shield down, halberd back", strike="A hop, and the blade arrives first", hurt="It steps back exactly one pace",
      broken="The shield breaks, the shell opens and it flies for the first time in its life", death="It hands you the key. It fits nothing")
def seal(p, a):
    shell, steel = Mat("chitin", "a86c34", "5c3820", 0.28, 7), Mat("iron", "e0d8c0", "a8702c", 0.2)
    bug_legs(p, a, ((6, -1, 1.0), (6, 1, 1.0), (-10, -1, 1.7), (-10, 1, 1.7), (-24, -1, 2.2), (-24, 1, 2.2)), 20, 16, 4, DARKC)
    for s in (-1, 1):
        o = a.x * 0.6
        p.move(4, s * 2, s * -o)
        p.plate([(0, 0), (0, s * 22), (-20, s * 27), (-46, s * 20), (-58, s * 4), (-56, 0)], shell, 8, smooth=True, puff=0.75)
        for y in (8, 15):
            p.line([(-4, s * y), (-46, s * (y - 3))], -0.25, smooth=True)
        p.move()
    if a.x:
        for s in (-1, 1):
            p.plate([(-8, s * 4), (-30, s * 40), (-56, s * 52), (-60, s * 36), (-34, s * 6)], WING, 6, 1.4, smooth=True)
    else:
        p.line([(-10, 16), (-24, 10), (-30, 20), (-44, 14)], -0.8)
        for x, y in ((-16, 13), (-26, 14), (-36, 16)):
            p.line([(x, y - 4), (x + 3, y + 4)], "f0dca8")
    p.plate([(2, -20), (16, -17), (22, 0), (16, 18), (2, 21), (-4, 0)], shell, 16, 3, smooth=True, puff=0.6)
    b = 0.15 - a.w * 0.7 + a.s * 0.5
    p.tube([(12, 14), (22, 26), (30, 24)], [5, 4.6, 3.6], DARKC, 18)
    p.move(28, 25, b)
    p.tube([(-44, 0), (46, 0)], 1.9, Mat("wood", "7c4c34"), 24, smooth=False)
    p.plate([(34, -2), (38, -16), (54, -14), (48, 0), (70, 1), (48, 4), (44, 12), (34, 4)], steel, 26, 2)
    p.tube([(-34, 0), (-44, 8 + a.sway(0, 3)), (-52, 4)], [2, 3, 1], Mat("cloth", "a83c34"), 25)
    p.move()
    x = 34 - a.w * 6
    p.tube([(12, -14), (24, -20), (x, -14)], [5, 4.6, 3.6], DARKC, 18)
    if not a.x:
        p.plate([(x - 4, -36), (x + 7, -38), (x + 12, -14), (x + 7, 8), (x - 4, 6), (x - 1, -14)], WAX, 26, 3)
        p.oval(x + 6, -14, 5, 7, Mat("wax", "b8402c"), None, high=0.5)
    p.oval(24, 1, 9, 9, shell, 22, high=0.9)
    p.tube([(28, 0), (42, 2), (52, -4), (56, 2)], [4, 3.4, 2.6, 1], shell, 28)
    for y in (-5, 7):
        p.lamp(29, y, 1.3, EYES)


@boss("hive/court", "The Taster", 176, DARK, SUN, plan="Weevil with spoons", outline="A fat little courtier with a proboscis twice its own length", uneven="The proboscis bends left; four different spoons are held on the right", stuff="Velvet back, silver spoons, a napkin",
      who="Everything the Regent eats goes through it. It has been poisoned eleven times and has opinions", shows="The proboscis marks the ground it will close on", idle="It tastes the air, then the floor, then its own foot", walk="Small quick circles with one spoon raised", wind="It breathes in through the nose", strike="It sprays what it did not like", hurt="It makes a note of the flavour",
      broken="It drops its manners and three of the spoons", death="A verdict: too sweet")
def taster(p, a):
    velvet, silver = Mat("fur", "a04c5c"), Mat("iron", "e8ecf0")
    bug_legs(p, a, ((8, -1, 1.0), (8, 1, 1.0), (-8, -1, 1.7), (-8, 1, 1.7), (-22, -1, 2.2), (-22, 1, 2.2)), 16, 14, 3, DARKC)
    p.plate([(10, -14), (-10, -24), (-34, -22), (-50, 0), (-34, 22), (-10, 25), (10, 14)], velvet, 6, smooth=True, puff=0.95)
    p.seam([(8, 0), (-49, 0)])
    for x, y in ((-12, -12), (-28, -11), (-20, 12), (-36, 8), (-4, 10)):
        p.oval(x, y, 3.4, 3.4, Mat("fur", "f0c868"), None, high=0.2)
    if not a.x:
        p.plate([(6, -13), (18, -11), (20, 11), (6, 13), (-2, 0)], Mat("cloth", "f8f0e0"), 14, 2, puff=0.5)
    p.oval(22, 0, 11, 11, GOLD, 18, high=0.85)
    d = a.w * -8 + a.s * 8
    p.tube([(28, 0), (44, 2), (60 + d, -6), (70 + d, -20), (72 + d, -32)], [5, 3.6, 3, 2.6, 2], DARKC, 22)
    if a.x:
        claws(p, (72 + d, -34), -1.4, 4, 13, 2.4, DARKC, 0.6)
        p.crack([(2, -8), (-14, -4), (-30, -10), (-42, -4)], "f0c868", 4)
    p.oval(72 + d, -34, 4, 4, DARKC, 24, high=0.7)
    for i, (t, l) in enumerate(((0.55, 30), (0.95, 26), (1.4, 28), (1.85, 24))):
        q = on(t + a.sway(i * 0.25, 0.1), l, 8, 14)
        if a.x and i:  # dropped
            e = (24 - i * 26, 54 - i % 2 * 8)
            p.tube([e, on(i * 1.1, 13, *e)], 1.1, silver, 1, smooth=False)
            p.oval(e[0], e[1], 5, 3.6, silver, 2, a=i * 1.1, high=0.3)
            q = on(t, 18, 8, 14)
            p.tube([(6 - i * 4, 14), q], [2.4, 1.6], GOLD, 12)
            claws(p, q, t, 3, 7, 1.4, DARKC)
            continue
        p.tube([(6 - i * 4, 14), q], [2.4, 1.6], GOLD, 12)
        e = on(t - 0.2, 13, *q)
        p.tube([q, e], 1.1, silver, 20, smooth=False)
        p.oval(e[0], e[1], 5 - i * 0.6, 3.6, silver, 22, a=t - 0.2, high=0.3)
    for y in (-7, 7):
        p.oval(26, y, 3.4, 3.4, DARKC, 28, high=0.9)
        p.lamp(27.5, y, 1, EYES)


@boss("regent", "The Wax Regent", 248, DARK, SUN, plan="Queen sunk in her throne", outline="A wasp-waisted queen rising out of a throne of wax that has run and set in one long pour to the side", uneven="The wax pours far out on the left and carries lit candles; the right side is bare shell with a sceptre arm", stuff="Old yellow wax with drips and wicks, black-gold shell, thin crown of candles",
      who="She sealed the court to keep it. She is part of the seal now", shows="Candles gutter one by one in the cells that will close", idle="A drip falls, sets, and is added to her", walk="The throne creeps like a glacier; she never looks down", wind="The wax softens and rises", strike="It pours, sets, and shuts", hurt="A plate of wax falls and shows gold beneath",
      broken="Phase two: the throne melts and she stands up out of it on six legs. Phase three: the candles have burned down and she is fast, dark and winged", death="All the wicks go out. The wax keeps her shape")
def regent(p, a):
    shell, old = Mat("chitin", "b87c2c", "4c2c20", 0.3, 9), Mat("wax", "e8c468", "c08c40", 0.2, 9)
    flame = Lit("ffd870")
    if a.x:
        bug_legs(p, a, ((0, -1, 1.1), (0, 1, 1.1), (-20, -1, 1.7), (-20, 1, 1.7), (-36, -1, 2.3), (-36, 1, 2.3)), 36, 38, 5, shell)
        for s in (-1, 1):
            p.plate([(-6, s * 6), (-30, s * 50), (-66, s * 76), (-78, s * 56), (-48, s * 10)] if s < 0 else [(-6, 6), (-24, 40), (-40, 52), (-44, 40), (-58, 46), (-60, 30), (-48, 10)], WING, 7, 1.4, smooth=True, tip=(0, s * 0.1))
            for q in ([(-10, s * 8), (-34, s * 38)], [(-20, s * 10), (-54, s * 34)]):
                p.line(q, -0.4)
    else:
        o = a.w * 4 + a.s * 8
        p.plate([(8, -18), (6, -44 - o), (-2, -66 - o), (-10, -92 - o), (-24, -98 - o), (-32, -78 - o), (-46, -84 - o), (-60, -66 - o), (-78, -60 - o), (-88, -40), (-84, -14), (-88, 12), (-70, 30), (-44, 36), (-14, 26)], old, 1, smooth=True, puff=0.45)
        p.plate([(0, -20), (-8, -46 - o), (-24, -66 - o), (-44, -58 - o), (-66, -44), (-70, -16), (-68, 10), (-44, 24), (-16, 18)], WAX, 8, smooth=True, puff=0.5)
        for i, (x, y) in enumerate(((-4, -58), (-20, -84), (-52, -70), (-76, -46), (-76, 6), (-30, -44))):  # drips and candles
            y -= o * (y < -40)
            p.tube([(x, y), (x + 9, y - 7)], [4.6, 3], WAX, 16)
            if i % 2 == 0 or i == 5:
                p.oval(x - 6, y + 2, 5.4, 5.4, Mat("wax", "f8ecc0"), 20, high=0.3)
                p.lamp(x - 6 + a.sway(i * 0.3, 0.8), y + 2, 2.4, flame)
        for i in range(5):
            p.plate([on(k * T / 6 + 0.5, 8, -58 + i % 3 * 14, -26 + i // 3 * 14 + (i % 3 == 1) * 8) for k in range(6)], old, 18, 2)
            p.pit([on(k * T / 6 + 0.5, 5, -58 + i % 3 * 14, -26 + i // 3 * 14 + (i % 3 == 1) * 8) for k in range(6)], ink=-0.4)
    p.plate([(-12, -10), (-28, -20), (-52, -19), (-74, 2), (-52, 21), (-28, 21), (-12, 10)], shell, 24, smooth=True, puff=0.85)
    for x in (-28, -40, -52):
        p.plate([(x - 3, -18), (x + 2, -19), (x + 5, 0), (x + 2, 20), (x - 3, 19), (x, 0)], GOLD, None, 1.4, smooth=True, puff=0.3)
    p.tube([(-16, 0), (-6, 0), (6, 0)], [5, 3, 5], DARKC, 26)
    p.plate([(-2, -14), (14, -19), (26, -10), (28, 0), (26, 11), (14, 20), (-2, 14)], shell, 28, smooth=True, puff=0.8)
    p.plate([(2, -20), (12, -30), (24, -27), (24, -12), (12, -12)], WAX, 32, 3, smooth=True, puff=0.5)
    # four arms: two hold the sceptre, two are folded
    b = 0.28 - a.w * 0.6 + a.s * 0.6
    e = on(b + 0.4, 34, 20, 18)
    p.tube([(16, 14), (30, 34), e], [6, 5, 3.4], shell, 30)
    p.move(e[0], e[1], b - 0.1)
    p.tube([(-34, 0), (40, 0)], [2, 2.4], Mat("iron", "e0b050"), 36, smooth=False)
    p.plate([on(k * T / 6, 11, 48, 0) for k in range(6)], HONEY, 38, 3)
    p.tube([on(k * T / 6, 12, 48, 0) for k in range(7)], 1.6, Mat("iron", "e0b050"), 40, smooth=False)
    p.move()
    p.tube([(16, -14), (34, -26), (48 + a.s * 6, -14)], [6, 4.4, 2.6], shell, 30)
    claws(p, (48 + a.s * 6, -14), 0.2, 3, 14, 1.8, DARKC, 0.3)
    for s in (-1, 1):
        p.tube([(22, s * 8), (34, s * 14), (36, s * 2)], [4, 3, 1.6], DARKC, 33)
    p.tube([(24, 0), (34, 1)], [5, 4.6], DARKC, 32)
    p.plate([(32, -9), (42, -11), (54, -5), (58, 1), (54, 7), (42, 12), (32, 10)], shell, 36, smooth=True, puff=0.85)
    for s in (-1, 1):
        p.oval(45, s * 8, 6, 3.6, DARKC, 44, a=s * -0.4, high=0.8)
        p.lamp(48, s * 7.6, 1.5, EYES)
        p.tube([(54, s * 3), (62, s * 5), (64, s * 1)], [2.6, 2, 0.7], DARKC, 38)
        p.tube([(50, s * 5), (66, s * 18), (76, s * 34)], [1.8, 1.4, 0.7], DARKC, 40)
    for i in range(6):  # crown of candles, burning down unevenly
        t = 1.7 + i * 0.56
        q = on(t, 9, 38, 0)
        l = 7 + (i * 5 % 4) * 3
        p.tube([q, on(t, l, *q)], [3, 2.6], Mat("wax", "f8ecc0"), 46, smooth=False)
        if not a.x or i % 3 == 0:
            p.oval(*on(t, l + 1, *q), 2.6, 2.6, Mat("wax", "f8ecc0"), 48, high=0.4)
            p.lamp(*on(t, l + 1, *q), 1.8, flame)
