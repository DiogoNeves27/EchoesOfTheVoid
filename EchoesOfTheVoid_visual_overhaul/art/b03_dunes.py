from ink import *
from roster import boss

DARK, SUN = "2c1624", "fff2c4"
SAND = Mat("hide", "c89058", "8c5a38", 0.26)
BONE = Mat("bone", "e4d4ac", "b08c5c", 0.2)
WRAP = Mat("cloth", "a8906c")
TEAL = Lit("6ff0dc")


@boss("dunes/slots", "Echo of the Slots", 172, DARK, SUN, plan="Listener with sail ears",
      outline="Two enormous ears of different size and next to nothing between them", uneven="The left ear is a torn sail twice the body's length; the right is folded small",
      stuff="Thin orange skin over long finger bones, canyon dust, a pleated throat", who="Shy and exact. It gives back every sound it was given, a little sharper", shows="The ear opens toward you; each fold of the throat that swells is one more cone of sound",
      idle="The ears turn separately, following your steps", walk="It hops back to keep its distance, ears trailing", wind="The throat swells in steps", strike="A cry that lifts the sand in a fan", hurt="Both ears clamp shut",
      broken="The big ear tears into strips that sing by themselves", death="Its last cry comes back from the walls long after it lies still")
def echo(p, a):
    skin, membrane, throat = Mat("hide", "d08a50"), Mat("hide", "e8a868"), Mat("chitin", "f0cfa0")
    o = a.w * 0.2 + a.sway(0, 0.05)
    p.move(0, 0, -o)
    tips = [(24, -66), (4, -76), (-22, -78), (-48, -68), (-66, -48), (-70, -26)]
    edge = []
    for i, q in enumerate(tips):
        edge += [q, ((q[0] + tips[min(5, i + 1)][0]) * 0.44, (q[1] + tips[min(5, i + 1)][1]) * 0.44)] if i < 5 else [q]
    p.plate([(10, -6)] + edge + [(-12, -4)], membrane, 2, 2, puff=0.12)
    for q in tips:
        p.tube([(0, -7), (q[0] * 0.5 + 3, q[1] * 0.5 - 2), q], [3, 2, 1], skin, 5)
    p.pit([(-40, -50), (-34, -54), (-32, -46), (-38, -44)])
    p.move(0, 0, o * 0.5)
    small = [(16, 40), (-4, 46), (-24, 40), (-36, 26)]
    p.plate([(8, 6), (20, 24)] + small + [(-10, 5)], membrane, 2, 2, puff=0.12)
    for q in small:
        p.tube([(0, 7), (q[0] * 0.55, q[1] * 0.55), q], [2.6, 1.8, 1], skin, 5)
    p.move()
    for s in (-1, 1):
        leg(p, (-14, s * 6), s * 2.2, 12, 14, -s * 1.2, 4, skin, taper=0.4)
    p.tube([(-24, 0), (-8, 0), (8, 0)], [6, 10, 9], skin, 8)
    n = a.w * 3
    p.tube([(10, 0), (22, 1), (34 + a.s * 6, 0), (46 + a.s * 8, 1)], [7 + n, 9 + n, 7 + n, 5], throat, 9)
    p.plate([(38 + a.s * 8, -6), (50 + a.s * 8, -7 - a.s * 3), (58 + a.s * 8, -2), (58 + a.s * 8, 4), (50 + a.s * 8, 8 + a.s * 3), (38 + a.s * 8, 7)], skin, 18, smooth=True, puff=0.8)
    p.pit([(50 + a.s * 8, -3), (60 + a.s * 8, -2), (60 + a.s * 8, 4), (50 + a.s * 8, 4)])
    for y in (-5, 6):
        p.lamp(44 + a.s * 8, y, 1.4, TEAL)
    if a.x:
        p.move(0, 0, -o)
        for q, r in zip(tips, tips[1:]):
            t, l = math.atan2(q[1] + r[1], q[0] + r[0]), math.hypot(q[0] + r[0], q[1] + r[1]) / 2
            p.gone([on(t, l * 0.22), on(t + 0.10, l * 0.7), on(t + 0.15, l * 1.2), on(t - 0.15, l * 1.2), on(t - 0.10, l * 0.7)])
        p.move()


@boss("dunes/wreck", "The Hullback", 184, DARK, SUN, plan="Crab wearing a ship",
      outline="The bow of a crashed lifter, nose up to the left, with claws coming out from under it", uneven="Left claw is a cargo shears, huge; the right one is natural and small. The hull sits crooked",
      stuff="Sand-blasted hull plate with old orange paint, cable, ochre shell", who="The ship had a crew. This is what learned to use it", shows="Panels blow off the hull one by one; each leaves a hole and lands as a bomb",
      idle="A running light blinks, out of habit", walk="Sideways, hull groaning", wind="It ducks under the hull and the hatches open", strike="Hatches slam and scrap flies up", hurt="Sparks from the torn side", broken="The hull splits at the seam and it drags both halves", death="It backs out of the ship and dies beside it, very small")
def hullback(p, a):
    hull, dark, shell = Mat("iron", "a09884", "a8582c", 0.40, 9), Mat("iron", "565054"), Mat("chitin", "c08048")
    for x, b, i in ((-20, -2.2, 0), (-4, -1.8, 0.3), (-22, 2.3, 0.5), (-6, 1.9, 0.8), (8, 1.6, 0.2)):
        s = -1 if b < 0 else 1
        leg(p, (x, s * 18), b + a.sway(i, 0.14), 22, 20, -s * 0.9, 5, shell, taper=0.25)
    g = 0.2 + a.w * 0.65 - a.s * 0.2
    p.tube([(16, -12), (34, -32), (50, -30)], [8, 8, 7], shell, 4)
    p.tube([(48, -30), on(-g, 18, 50, -34), on(-g + 0.5, 34, 50, -34)], [8, 7, 2], dark, 8)
    p.tube([(48, -28), on(g + 0.1, 16, 50, -26), on(g - 0.4, 32, 50, -26)], [7, 6, 2], dark, 6)
    p.tube([(16, 12), (32, 22), (40, 12)], [6, 5, 4], shell, 4)
    claws(p, (40, 12), -0.1, 2, 13, 3, shell, 0.7)
    p.tube([(14, 0), (28, 2), (34, 3)], [12, 9, 5], shell, 5)
    for y in (-3, 8):
        p.tube([(28, y), (38, y * 1.4)], [1.6, 1.4], shell, 8)
        p.oval(39, y * 1.4, 2.4, 2.4, dark, 9)
    p.move(-8, -2, -0.42)
    q = [(48, 2), (30, -22), (-4, -30), (-42, -27), (-50, -18), (-46, -8), (-54, 2), (-46, 12), (-52, 22), (-30, 26), (2, 28), (32, 22)]
    p.plate(q, hull, 12, 8)
    p.plate([(40, 1), (22, -10), (-30, -11), (-34, 8), (20, 12)], Mat("iron", "bcb49c", "9c5c34", 0.24), 19, 3)
    for x in (-32, -14, 6, 24):
        p.seam([(x, -26 + abs(x - 4) * 0.12), (x + 2, 0), (x, 25 - abs(x) * 0.1)])
    p.plate([(4, -7), (18, -6), (22, 1), (18, 7), (4, 8)], Mat("glass", "3c5a64"), 23, 2)
    p.pit([(-20, 14), (-10, 13), (-8, 21), (-18, 23)])
    p.tube([(-24, -16), (-34, -34), (-30, -44)], [1.6, 1.2, 0.8], dark, 22)
    p.rivets([(x, -20) for x in range(-36, 24, 7)] + [(x, 18) for x in range(-4, 24, 7)])
    p.lamp(33, 1, 2, Lit("ffb84c"))
    p.move()
    if a.x:
        p.move(-8, -2, -0.42)
        p.tear([(-60, -48), (-10, -48), (-5, -26), (-10, 0), (-3, 32), (-60, 32)], -13, 6, 0.2, Mat("flesh", "9c4c3c"))
        p.move()


@boss("dunes/temple", "The Interred", 168, DARK, SUN, plan="Half a body dragging a coffin",
      outline="A long torso crawling on its elbows, a painted coffin still attached at the waist", uneven="One arm is wrapped to the fingertips, the other is bare bone; the coffin has slewed to the left",
      stuff="Resin-brown linen, painted cedar, gold leaf mostly gone", who="Buried twice. It would like to know by whom", shows="Its bandages run out along the ground first: the snare is drawn before it closes", idle="It pulls a loose bandage tight again",
      walk="Elbow, elbow, scrape", wind="Both hands go into the sand up to the wrist", strike="The bandages come up in a ring and draw in", hurt="Dust comes out, not blood", broken="It tears free of the coffin and leaves it behind, lid open, still pulling you in", death="It crawls back in and closes the lid")
def interred(p, a):
    linen, cedar, gold = Mat("chitin", "c8a870"), Mat("wood", "a05a38", "3f7f78", 0.24, 5), Mat("iron", "dca844")
    w = a.sway(0, 2)
    p.move(-34 - a.x * 2, -10 + w - a.x * 30, 0.32 + a.x * 0.2)
    p.plate([(-42, -8), (-36, -15), (12, -20), (26, -14), (28, 12), (14, 19), (-36, 14), (-42, 8)], cedar, 2, 3)
    p.pit([(-34, -9), (10, -13), (20, -9), (20, 8), (10, 12), (-34, 8)])
    for x in (-26, -12, 4):
        p.line([(x, -19 + abs(x + 10) * 0.1), (x, -12)], "e0b050", 2)
        p.line([(x, 11), (x, 17)], "e0b050", 2)
    p.move()
    p.tube([(-32, -7), (-18, -3), (0, 0), (18, 0)], [10, 11, 15, 13], linen, 8)
    d = a.sway(0, 5)
    for s, m in ((1, linen), (-1, BONE)):
        k, h = (24 + d * s * 0.5, s * 34), (50 + d * s + a.s * 6, s * (24 + a.w * 8))
        p.tube([(12, s * 11), k], [7 if s > 0 else 4, 6 if s > 0 else 3], m, 9, smooth=False)
        p.tube([k, h], [6 if s > 0 else 3.4, 4 if s > 0 else 2], m, 10, smooth=False)
        hand(p, h, -s * 0.2, 14, m, 5 if s > 0 else 4, 0.3)
    for i, (x, y, l) in enumerate(((22, 36, 30), (4, 14, 34), (-10, -12, 24))):
        b = 1.7 if y > 0 else -1.9
        p.tube([(x, y), on(b, l * 0.5, x, y + a.sway(i * 0.3, 2)), on(b + 0.5, l, x, y)], [2, 1.8, 1.2], linen, 1, round_=0.4)
    p.plate([(16, -10), (30, -10), (42, -4), (42, 5), (30, 11), (16, 10)], linen, 18, smooth=True, puff=0.9)
    p.plate([(24, -10), (36, -7), (40, -1), (30, 1), (22, -2)], gold, None, 2)  # half of the mask remains
    p.pit([(33, 2), (38, 2), (37, 6), (32, 7)])
    p.lamp(35, 4, 1.4, TEAL)
    p.line([(31, -5), (36, -4)], -0.7)
    if a.x:
        p.under = True
        p.move(-40, 40, -0.25)
        p.plate([(-34, -8), (-28, -14), (12, -17), (24, -11), (25, 10), (12, 16), (-28, 13), (-34, 7)], cedar, 1, 4)
        p.under = False
        for x in (-20, -6, 6):
            p.line([(x, -8), (x, 8)], "e0b050", 2)
        p.move()


@boss("dunes/cache", "Smuggler Dunn", 160, DARK, SUN, plan="Trader under a load",
      outline="A small man under a mountain of goods, a very long rifle resting across it", uneven="The load leans hard to the right; the rifle sticks out to the left as a counterweight",
      stuff="Sun-faded crates, rugs, canvas, a dust coat, oiled steel", who="Cheerful liar. Everything here is already sold, including the ground you stand on", shows="Goods drop where the grid of charges will go off; the rifle gives its line away",
      idle="He counts something on his fingers", walk="Quick little steps under a load that sways after him", wind="He drops to one knee and the load becomes cover", strike="Six quick shots, or a tarpaulin pulled off a row of charges", hurt="Something expensive breaks, and he winces",
      broken="He cuts the straps, the load falls and turns out to be mostly explosives", death="An empty coat. He is not under it")
def smuggler(p, a):
    coat, crate, rug = Mat("cloth", "b88c54"), Mat("wood", "9c7044"), Mat("cloth", "a83f3a", "d8b060", 0.34, 3)
    steel, hat = Mat("iron", "7c8490"), Mat("hide", "8a5c34")
    for i, s in ((0, -1), (0.5, 1)):
        p.oval(8 + a.sway(i, 7), s * 8 - 2, 9, 5, Mat("hide", "5a4030"), 1)
    p.plate([(-12, -14), (8, -16), (18, -6), (18, 6), (8, 13), (-12, 14)], coat, 3, smooth=True, puff=0.8)
    p.move(-10 - a.x * 22, 7 + a.x * 14, 0.16 + a.sway(0, 0.04) + a.x * 0.7)
    p.plate([(-28, -20), (14, -22), (17, 24), (-26, 28)], Mat("wood", "6c4c34"), 8, 2)
    for q, m, z in (([(-26, -18), (-6, -19), (-6, 2), (-27, 3)], crate, 12), ([(-3, -18), (13, -18), (13, -4), (-3, -4)], Mat("iron", "6c8878"), 11),
                    ([(-24, 6), (-4, 5), (-3, 25), (-25, 26)], Mat("wood", "b88a50"), 13), ([(0, -1), (14, 0), (12, 34), (-1, 33)], crate, 10)):
        p.plate(q, m, z, 2.5)
        p.seam([q[0], q[2]])
        p.seam([q[1], q[3]])
    for x in (-20, -13):
        p.tube([(x, -28), (x + 1, 14)], 4, rug, 22, smooth=False)
    p.tube([(-24, 17), (13, 15)], 1.3, Mat("bone", "c8b078"), 26, smooth=False)
    p.tube([(5, -21), (6, 34)], 1.3, Mat("bone", "c8b078"), 26, smooth=False)
    p.oval(6, 12, 6, 6, Mat("iron", "d09040"), None, high=0.6)
    p.move()
    r = -0.62 + a.w * 0.6
    p.tube([(8, -10), (18, -16), (26, -12)], [5, 4, 3], coat, 8)
    p.move(24, -12, r - a.s * 0.05)
    p.tube([(-20, 0), (48, 0)], [3, 1.5], steel, 26, smooth=False)
    p.plate([(-28, -3), (-10, -4), (-8, 3), (-28, 5)], Mat("wood", "7a4a30"), 28, 1.4)
    p.tube([(-4, -4), (12, -4)], 1.8, Mat("iron", "3c3c48"), 30, smooth=False)
    p.move()
    p.plate([(8, -13), (20, -12), (28, -2), (22, 9), (8, 11), (2, 0)], hat, 18, 3, smooth=True)
    p.oval(13, -1, 6.5, 6, hat, 22, high=0.9)
    p.tube([on(t * 0.9, 6.5, 13, -1) for t in range(8)], 1, rug, None)
    if a.x:
        p.move(-32, 21, 0.86)
        p.tear([(-32, 2), (0, 1), (2, 40), (-32, 40)], 4, 14, 0.5)
        for i in range(6):
            x = -24 + i * 4.4
            p.tube([(x, 4), (x + 1, 19)], 2.2, Mat("paper", "c8483c"), 30, smooth=False)
            p.tube([(x, 4), (x - 1, 0)], 0.8, Mat("bone", "f0dca0"), 31, smooth=False)
        p.line([(-25, 12), (2, 12)], "e8c878", 2)
        p.move()


@boss("dunes/shores", "The Bone Rider", 180, DARK, SUN, plan="Rider on a skeleton",
      outline="A long skeleton at full stretch with a small rider far forward, scythe held wide", uneven="The scythe sweeps out on the right; the mount lacks its left foreleg and does not know it",
      stuff="Bleached ribs, dry sinew, rags the colour of rust", who="The bones are not its own. It has tried several sets", shows="It leaps along the line of the scythe; ribs rattle once for each hop to come", idle="The mount turns its head to look at you; the rider does not",
      walk="A bounding run round you with too few legs", wind="The spine arches like a bow", strike="A leap, and the scythe comes down first", hurt="A rib falls and is picked up later", broken="Mount and rider separate and attack from two sides", death="It comes apart in the order it was assembled")
def rider(p, a):
    rag, iron = Mat("cloth", "a84a34"), Mat("iron", "b0b0b0", "8c5030", 0.3, 5)
    ar = a.w * -8 + a.s * 6
    for root, b, l1, l2, bend in (((22, 9), 0.6, 20, 24, 0.7), ((-34, -9), -2.3, 20, 24, 0.9), ((-34, 9), 2.4, 20, 24, -0.9)):
        e = leg(p, root, b + a.sway(root[1] * 0.04, 0.25), l1, l2, bend, 3.6, BONE, taper=0.5)
        claws(p, e, b + bend, 3, 9, 1.5, BONE, 0.45)
    spine = [(-74, 10 + a.sway(0.2, 4)), (-56, 4), (-36, 0), (-10, ar), (16, ar), (32, 2), (46, 6)]
    for i in range(9):
        x = -30 + i * 6.6
        l = 15 + 7 * math.sin(i / 8 * math.pi)
        for s in (-1, 1):
            y = ar * (1 - abs(x + 2) / 40)
            p.tube([(x, y), (x + 4, y + s * l * 0.7), (x - 1, y + s * l)], [2.2, 2, 1.2], BONE, 3)
    p.tube(spine, [1, 2.4, 3.6, 4, 4, 3.4, 3], BONE, 9)
    line = curve(spine, step=5)
    for x, y in line[::2]:
        p.oval(x, y, 2.4, 3.6 if x > -50 else 2, BONE, None, high=0.6)
    p.plate([(42, -1), (56, -2), (74, 6), (76, 10), (58, 14), (44, 12)], BONE, 14, smooth=True, puff=0.7)
    p.pit([(52, 0), (57, 1), (55, 4), (51, 3)])
    p.pit([(52, 9), (57, 10), (55, 13), (51, 12)])
    p.seam([(60, 6), (75, 8)])
    p.shift(-12 * a.x, -46 * a.x)  # the rider has jumped off
    p.plate([(6, -9), (18, -8), (22, 2), (16, 10), (2, 9), (-14, 14 + a.sway(0, 3)), (-8, 4), (-18, 0 + a.sway(0.2, 3)), (-6, -6)], rag, 18, smooth=True, puff=0.8)
    b = 1.1 - a.w * 1.0 + a.s * 1.1
    p.tube([(12, 6), (20, 14), (18, 22)], [3, 2.4, 2], BONE, 22)
    p.move(18, 20, b)
    p.tube([(-22, 0), (32, 0)], 1.8, Mat("wood", "6c4a34"), 26, smooth=False)
    p.plate([(28, -4), (34, 2), (30, 18), (18, 32), (2, 38), (16, 24), (24, 10)], iron, 28, 2, smooth=True)
    p.move()
    p.oval(17, 0, 6, 5.5, BONE, 24, high=0.9)
    p.plate([(10, -5), (18, -7), (21, -2), (14, 0), (18, 6), (9, 6), (4, 0)], rag, None, smooth=True, puff=0.5)
    p.lamp(21, 1, 1.1, TEAL)
    if a.x:
        for y in (2, 9):
            p.tube([(-6, y), (-18, y * 1.5), (-22, y * 1.5 + 8)], [3, 2.2, 1.6], BONE, 12)
        p.shift()


@boss("dunes/maw", "Gulletfin", 176, DARK, SUN, plan="Sand shark",
      outline="A flat hammer of a head set crooked on a swerving body, one tall fin", uneven="The head hangs wide on the left, with the mouth under that side; the tail kicks to the right", stuff="Sandpaper skin, dark above and cream below, notched fin",
      who="A scavenger with bad manners. The Devourer eats what this one leaves", shows="Only the fin shows while it is under; it leans toward the side it will come up on", idle="It rolls a little sand over its back", walk="It swims through dunes, the fin cutting a line", wind="The fin sinks",
      strike="Up from below, mouth first, teeth sideways", hurt="It thrashes and buries itself", broken="The fin is torn off and one side of the hammer hangs. It comes up three times running, each closer", death="The sand takes it tail first")
def gulletfin(p, a):
    skin, pale = Mat("hide", "b47c48", "7c4c34", 0.4, 8), Mat("hide", "ecd4a4")
    w = a.sway(0, 5)
    p.plate([(-52, 14 + w), (-74, 30 + w), (-82, 26 + w), (-70, 10 + w), (-80, -6 + w), (-70, -8 + w), (-54, 4 + w)], skin, 2, smooth=True, puff=0.4)
    for s, l in ((-1, 34), (1, 28)):
        p.plate([(10, s * 12), (-2, s * l), (-18, s * (l + 8)), (-16, s * (l - 6)), (-14, s * 12)], skin, 2, smooth=True, puff=0.3)
    p.tube([(-58, 9 + w), (-36, 6 + w * 0.5), (-8, 0), (18, 0), (34, -2)], [4, 12, 18, 17, 12], skin, 4)
    p.plate([(20, -14), (34, -36), (50, -46), (58, -38), (54, -16), (56, 2), (52, 20), (42, 28), (34, 20), (22, 12)], skin, 10, smooth=True, puff=0.55)
    g = a.w * 4 + a.s * 22
    if a.s:  # the jaws come right out of the head
        p.plate([(40, -48), (62, -50), (82, -34), (86, -10), (80, 14), (64, 32), (42, 30), (52, -8)], Mat("flesh", "a8443c"), 12, smooth=True, puff=0.4)
    p.pit([(48, -34), (57 + g, -30), (59 + g, -12), (55, 0), (47, -8)], True)
    for i in range(5):
        y = -31 + i * 6
        p.tube([(47, y), (52, y + 1)], [1.6, 0.6], BONE, 14)
        p.tube([(58 + g * 0.8, y + 2), (54 + g * 0.6, y + 1)], [1.6, 0.6], BONE, 14)
    p.oval(51, -42, 3.2, 3, pale, None)
    p.lamp(52, -42, 1.4, Lit("ffd060"))
    p.oval(43, 25, 3.2, 3, pale, None)
    p.lamp(44, 25, 1.4, Lit("ffd060"))
    for i in range(4):
        p.seam([(16 - i * 5, 9), (13 - i * 5, 15)])
        p.seam([(16 - i * 5, -9), (13 - i * 5, -15)])
    if a.w:  # only the fin and the eyes are still above the sand
        p.gone([(-90, -60), (-44, -60), (-40, 60), (-90, 60)])
        p.plate([on(i * T / 11, 34 + i * 5 % 4 * 3, -12, 1) for i in range(11)], Mat("hide", "c89860", "a87840", 0.3), 22, smooth=True, puff=0.12)
    if a.x:
        p.crack([(20, -10), (4, -12), (-16, -10), (-32, -4)], "c8483c", 5)
    p.plate([(14, -2), (-4, -7), (-28, -4), (-34, 3), (-18, 4), (2, 3)], Mat("hide", "6c4030"), 26, 2, tip=(0.1, 0.35))
    p.line([(-24, 1), (-18, 2)], -0.6)
    if a.x:
        p.tear([(-12, -10), (-40, -10), (-40, 9), (-16, 9)], -4, -22, -0.7, Mat("flesh", "a8443c"))
        p.tear([(46, 10), (62, 10), (62, 34), (36, 34)], 6, 7, 0.4, Mat("flesh", "a8443c"))


@boss("devourer", "The Dune Devourer", 232, DARK, SUN, plan="Armoured worm surfacing",
      outline="A curve of plated back rising from the sand and ending in four jaws that do not match", uneven="The jaws open like cargo doors: one long upper, one short, two side hooks of different length. Harpoons and a mast stand in the left flank",
      stuff="Sandstone-coloured shell with polished ridges, raw red gum, wreckage", who="Older than the desert. The desert is what it has chewed", shows="Sand slides toward the place it will surface; the jaws open in the direction of the pull",
      idle="Plates settle one after another, from head to tail", walk="The body flows through its own curve; the head stays level", wind="The jaws unlock one at a time", strike="All four close at different moments", hurt="A plate lifts and sand pours from under it",
      broken="Phase two: the outer shell cracks off the head. Phase three: a second, smaller mouth comes out of the first and does the biting", death="It comes all the way out for the first time, and it is far longer than anyone thought")
def devourer(p, a):
    shell, ridge, gum = Mat("stone", "c49458", "94603c", 0.3, 10), Mat("bone", "ecd09c"), Mat("flesh", "a8443c")
    iron, wood = Mat("iron", "78787c", "9c5430", 0.4), Mat("wood", "6c4c38")
    w = a.sway(0, 4)
    way = [(-92, 58), (-88, 26 + w), (-70, -10 + w), (-40, -34 + w), (-8, -30), (14, -8), (30, 4)]
    wide = [6, 15, 23, 28, 30, 27, 22]
    p.tube(way, [q + 2 for q in wide], Mat("hide", "7c4c34"), 0)
    line = curve([q + (r,) for q, r in zip(way, wide)], step=4)
    for i in range(2, len(line) - 2, 2):  # plates lap over each other toward the head
        (x, y, r), (x2, y2, _) = line[i], line[i + 1]
        t = math.atan2(y2 - y, x2 - x)
        arc = [on(t + math.pi / 2 * k, r * (1 if abs(k) < 1 else 1.12), x, y) for k in (-1.15, -0.8, -0.4, 0, 0.4, 0.8, 1.15)]
        back = [on(t + math.pi, 9, *on(t + math.pi / 2 * k, r * 0.94, x, y)) for k in (1, 0.4, -0.4, -1)]
        p.plate(arc + back, shell, 4 + i * 0.7, 3.5, smooth=True, puff=0.25)
        q = on(t, r * 0.55, x, y)
        p.tube([on(t + math.pi, 7, *q), on(t, 5, *q)], [3.4, 1.6], ridge, None)
    for (x, y), t, l in (((-58, -38), -1.9, 34), ((-32, -56), -1.3, 26), ((-80, 0), 2.9, 24)):  # what was thrown at it
        p.tube([(x, y), on(t, l, x, y)], [1.8, 1.4], wood, 30, smooth=False)
        p.tube([on(t, l - 9, x, y), on(t + 1.2, 8, *on(t, l - 4, x, y))], 1.1, Mat("bone", "b89c70"), 31, smooth=False)
    p.plate([(-46, -14), (-30, -20), (-26, -8), (-44, -2)], iron, 33, 2)
    p.rivets([(-42, -11), (-30, -16), (-30, -9)])
    g = 0.25 + a.w * 0.45 - a.s * 0.3
    p.oval(36, 8, 24, 25, gum, 24, high=0.5)
    p.pit([(26, -6), (42, -10), (54, 2), (54, 16), (42, 26), (28, 22)], True)
    for i in range(7):
        q = on(-1.7 + i * 0.6, 17, 38, 8)
        p.tube([q, on(-1.7 + i * 0.6 + math.pi, 7, *q)], [2.2, 0.6], BONE, 26)
    if a.x:
        p.tube([(32, 8), (46, 8), (62, 10)], [9, 8, 7], gum, 28)
        claws(p, (62, 10), 0, 4, 12, 2.6, BONE, 0.5)
    jaws = [((30, -14), -0.95 * g, 60, 15, 36), ((26, 30), 1.15 * g, 38, 14, 34), ((22, -20), -1.0 - g * 0.7, 40, 9, 30), ((14, 34), 1.35 + g * 0.6, 30, 8, 30)]
    for (x, y), t, l, r, z in jaws:
        s = 1 if y > 0 else -1
        p.move(x, y, t)
        p.plate([(-10, -r), (l * 0.5, -r * 0.9), (l, s * -r * 0.5), (l + 5, s * -r * 0.9), (l * 0.75, s * r * 0.4), (l * 0.3, r), (-10, r)], shell, z, 5, smooth=True, puff=0.3)
        p.tube([(-6, 0), (l * 0.45, 0), (l * 0.86, s * -r * 0.4)], [4, 3.4, 1.4], ridge, None)
        for i in range(int(l / 11)):
            q = (6 + i * 10, -s * r * (0.7 - i * 0.07))
            p.tube([q, (q[0] + 3, q[1] - s * 6)], [2, 0.6], BONE, z - 4)
        p.move()
    p.lamp(14, -30, 2.2, Lit("ffb040"))
    p.lamp(6, -36, 1.4, Lit("ffb040"))
    if a.x:
        p.tear([(-6, -66), (26, -66), (22, -24), (-2, -30)], -6, -18, -0.5, gum)
        p.crack([(-60, -20), (-44, -34), (-34, -50)], "a8443c", 4)
