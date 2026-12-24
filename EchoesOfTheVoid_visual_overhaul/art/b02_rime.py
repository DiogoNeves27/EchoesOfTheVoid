from ink import *
from roster import boss

DARK, SUN = "0e1c38", "f4fcff"
ICE = Mat("glass", "94d4e8")
SNOW = Mat("fur", "c4d6e4")
FROST = Lit("7ff4ff")
EMBER = Lit("ff9040")


@boss("rime/outpost", "Old Lamplighter", 164, DARK, SUN, plan="Traveller with a sled",
      outline="A bundled walker harnessed to a sled, a lamp on a crook reaching far over one side", uneven="The crook and lamp lean out to the right; the sled drags behind on the left rope only",
      stuff="Patched reindeer hide, ship timber, a cage of clear ice round a warm flame", who="It was sent to light the way home. The people died; the instruction did not",
      shows="The lamp is the beam: where the crook swings, the light sweeps", idle="It shields the flame from the wind", walk="Three pulls and the sled follows with a jerk", wind="The crook is planted and the shutters turn towards you",
      strike="The shutter opens and the beam comes round", hurt="The flame ducks", broken="The ice cage cracks and a second beam escapes from the back", death="It sits down on the sled, trims the wick, and blows it out")
def lamplighter(p, a):
    hide, wood, rope = Mat("fur", "8a7462", "b8c4cc", 0.3), Mat("wood", "6a5444"), Mat("bone", "a89470")
    w = a.sway(0, 2)
    for y in (-15, 5):
        p.tube([(-26, y + w), (-68, y - w), (-74, y - 4 - w)], 2, wood, 1, smooth=False)
    for i in range(5):
        p.plate([(-66 + i * 9, -14), (-60 + i * 9, -14), (-60 + i * 9, 4), (-66 + i * 9, 4)], wood, 3, 1)
    p.plate([(-62, -13), (-44, -14), (-42, 0), (-62, 2)], Mat("cloth", "7a3f3a"), 6, 3, puff=0.4)
    p.plate([(-40, -11), (-30, -11), (-30, 0), (-40, 0)], Mat("iron", "50586a"), 6, 2)
    p.line([(-37, -6), (-33, -5)], EMBER)
    p.tube([(-26, -14), (-14, -13), (-6, -10)], 1.1, rope, 4)
    for s, i in ((-1, 0), (1, 0.5)):
        p.oval(-2 + a.sway(i, 7), s * 9, 10, 5.5, wood, 1)
    p.plate([(-18, -10), (-6, -19), (10, -16), (18, -4), (17, 9), (6, 18), (-10, 17), (-20, 6)], hide, 4, smooth=True, puff=0.8)
    b = 0.2 - a.w * 0.8 + a.s * 0.9
    p.tube([(4, 13), (15, 22), (24, 21)], [6, 5, 3.6], hide, 8)
    p.move(24, 21, b)
    p.tube([(-22, 2), (8, 0), (32, 2), (44, 10), (42, 20), (34, 22)], [1.8, 2, 2, 1.9, 1.7, 1.4], wood, 14)
    p.plate([(24, 14), (36, 12), (43, 20), (41, 31), (30, 34), (22, 26)], ICE, 12, 3)
    p.lamp(32, 23, 5.5, Lit("ffc060"))
    for t in (0.3, 2.4, 4.4):
        p.tube([on(t, 5, 32, 23), on(t, 11, 32, 23)], 1, Mat("iron", "3c4458"), None, smooth=False)
    p.move()
    p.tube([(5, -13), (16, -17), (24, -8)], [6, 5, 3], hide, 8)
    p.plate([(-4, -11), (8, -13), (19, -6), (20, 4), (10, 11), (-4, 10)], hide, 12, smooth=True, puff=0.9)
    p.plate([(10, -8), (20, -4), (20, 4), (11, 7)], SNOW, None, smooth=True, puff=0.5)
    p.pit([(14, -4), (20, -2), (20, 2), (14, 3)], True)
    p.lamp(17, 0, 1, Lit("ffc060"))
    if a.x:
        p.move(24, 21, b)
        p.tear([(20, 9), (32, 9), (30, 21), (20, 30)], -14, -5, -0.7)
        p.move()
        q = on(b, 40, 24, 21)
        p.under = True
        for i in range(5):
            r = on(2.55 + i * 0.16, 12, *q), on(2.55 + i * 0.16, 44 + i * 7 % 4 * 5, *q)
            p.tube(r, [1.3, 0.7], Lit("ffc060"), 0.5, smooth=False)
        p.under = False


@boss("rime/pass", "Sledgebreaker", 168, DARK, SUN, plan="Walrus-shouldered beast",
      outline="A wedge: all shoulder and blade in front, tapering to nothing behind", uneven="One tusk grew into a plough the width of the pass; the other is a stump",
      stuff="Blubbery blue hide, scars, tusk ivory polished by snow", who="Territorial. The pass is as wide as its shoulders, and it means to keep it so", shows="The plough points down the line it will charge; the furrow it leaves is frozen ground",
      idle="It scrapes the plough clean, slowly", walk="It hauls itself on two flippers, the back half sliding", wind="It rears back and the hide bunches", strike="A straight, unstoppable slide", hurt="Ripples run through the fat",
      broken="The plough splits; it charges with both halves, three times", death="It slides on for a while after it is dead, and blocks the pass")
def sledge(p, a):
    skin, pale, ivory = Mat("hide", "5f7f9e", "8aa6bc", 0.28), Mat("hide", "93a8b4"), Mat("bone", "e8dcbc")
    w = a.sway(0, 3)
    p.tube([(8, 0), (-22, 2), (-46, 0 + w), (-64, -3 - w)], [27, 21, 11, 5], skin, 2)
    p.plate([(-60, -4 - w), (-74, -16 - w), (-80, -8 - w), (-72, -2 - w), (-79, 9 - w), (-68, 8 - w)], skin, 2, smooth=True, puff=0.5)
    for s, i in ((-1, 0), (1, 0.5)):
        d = a.sway(i, 6)
        p.plate([(4, s * 20), (14, s * 24), (16 + d, s * 44), (6 + d, s * 52), (-4 + d, s * 45), (-8, s * 26)], skin, 1, smooth=True, puff=0.5)
        for j in range(3):
            p.seam([(2 + d + j * 4, s * 47), (3 + j * 4, s * 36)])
    p.plate([(-20, -20), (0, -30), (22, -28), (34, -12), (34, 12), (22, 27), (0, 30), (-20, 21)], skin, 6, smooth=True, puff=0.75)
    for q in ([(-14, -14), (2, -20), (12, -16)], [(-10, 12), (4, 20)], [(-26, 2), (-16, 6)]):
        p.line(q, 0.3)
    x = a.s * 12 - a.w * 12
    p.plate([(20 + x, -13), (38 + x, -14), (48 + x, -7), (48 + x, 7), (38 + x, 13), (20 + x, 12)], pale, 14, smooth=True, puff=0.8)
    p.tube([(34 + x, 9), (44 + x, 15), (49 + x, 15)], [4.4, 4, 3.4], ivory, 13)
    p.plate([(36 + x, -8), (50 + x, -4), (60 + x, 10), (66 + x, 26), (70 + x, 16), (68 + x, -8), (58 + x, -30), (44 + x, -44), (28 + x, -50), (40 + x, -32), (44 + x, -18)], ivory, 18, 4, smooth=True)
    for q in ([(46 + x, -30), (56 + x, -10), (64 + x, 14)], [(40 + x, -40), (52 + x, -28)]):
        p.seam(q, True)
    for y in (-6, 5):
        p.lamp(33 + x, y, 1.4, FROST)
    if a.x:
        p.tear([(24, -56), (74, -56), (74, 0), (56, 2), (46, -8), (36, -14), (30, -30)], 5, -12, -0.42)
        p.crack([(46, 8), (56, 5), (66, 8)])
        p.crack([(-14, -18), (-4, -8), (-10, 4)], "a8443c")


@boss("rime/furnace", "The Ember Under Ice", 164, DARK, SUN, plan="Crawler inside a boulder of ice",
      outline="A split ice block on five uneven legs, the split full of fire", uneven="The block is cracked open on the right; that side melts and has the short legs",
      stuff="Deep blue ice, charcoal limbs, orange heat with no flame", who="It is ashamed of its heat and keeps freezing itself over", shows="Heat shows through the crack before each burst, brightest where the ring will have no gap",
      idle="Drops fall and freeze on the way down", walk="It scuttles between cold spots", wind="The halves of the block pull apart", strike="They clap shut and sparks fly out", hurt="A plate of ice skids off",
      broken="Half the ice is gone and the thing inside is out from the waist up", death="It goes out, and the ice closes over it, clear as glass")
def ember_ice(p, a):
    coal, o = Mat("stone", "4a4450", "8a4a34", 0.3, 5), 4 + a.w * 8 + a.x * 8
    for b, l, i in ((-2.4, 20, 0), (-1.5, 24, 0.4), (-0.6, 19, 0.7), (0.9, 14, 0.2), (2.2, 15, 0.5)):
        leg(p, on(b, 16), b + a.sway(i, 0.15), l, l, 0.8 if b < 0 else -0.8, 5, coal, taper=0.3)
    p.oval(4, 4, 24, 20, coal, 3, high=0.4)
    p.plate([(-20, 2), (0, -2), (20, 0), (30, 8), (18, 14), (-4, 10), (-18, 12)], Lit("ff8030"), 8, puff=0.4)
    for i in range(6):
        p.oval(-14 + i * 7, 5 + (i % 2) * 4, 3.4, 2.6, coal, 9, high=0.3)
    p.plate([(-32, -8 - o), (-22, -30 - o), (2, -36 - o), (26, -28 - o), (38, -10 - o * 0.5), (24, -2 - o * 0.6), (8, 0 - o), (-8, -4 - o), (-22, 2 - o)], ICE, 12, 9)
    p.seam([(-22, -28 - o), (-8, -18 - o), (2, -34 - o)])
    p.seam([(-8, -18 - o), (12, -14 - o), (24, -26 - o)])
    p.plate([(-28, 12 + o), (-14, 14 + o), (4, 12 + o), (16, 17 + o), (10, 29 + o), (-14, 32 + o), (-28, 24 + o)], ICE, 11, 6)
    p.tube([(26, 6), (36, 4), (42, 6)], [7, 6, 4], coal, 9)
    p.line([(38, 3), (43, 3)], EMBER)
    p.line([(38, 8), (42, 9)], EMBER)


@boss("rime/whiteout", "The White Blind", 176, DARK, SUN, plan="Long-limbed ambusher",
      outline="Four limbs far too long for the body, folded like a crouched man's, and a head like a plough share", uneven="One forelimb is planted ahead, the other tucked under; the mane blows to the left",
      stuff="Hoar-white hair over grey hide, black nails, no eyes at all", who="It was standing there all along. It hunts by the sound you make when you see it",
      shows="It vanishes hair first, nails last; the nails stay visible where it will reappear", idle="Perfectly still, while its hair moves", walk="Circles low, never crossing your line of sight", wind="It flattens and pales until only the shadow is left",
      strike="Out of nothing, forelimbs first", hurt="The hide shows dark where it is struck, and it hates that", broken="Too much of it is dark now: it blinks four times running, never staying", death="Snow covers it before it stops moving")
def blind(p, a):
    hair, skin, nail = Mat("fur", "46587c", "c4d4e4", 0.16, 5) if a.x else Mat("fur", "d8e4ec"), Mat("hide", "7088a0"), Mat("chitin", "28304a")
    r = a.s * 14 - a.w * 6
    for root, knee, foot in (((14, -9), (4, -40), (42 + r, -46)), ((13, 9), (36, 27), (25 + r, 41)), ((-26, -8), (-14, -36), (-40, -48)), ((-26, 8), (-52, 26), (-28, 44))):
        d = a.sway(root[1] * 0.05, 2)
        p.tube([root, (knee[0], knee[1] + d)], [7, 4.4], skin, 3, smooth=False)
        p.tube([(knee[0], knee[1] + d), foot], [4.6, 2.8], skin, 5, smooth=False)
        p.tube([root, ((root[0] + knee[0] * 2) / 3, (root[1] + knee[1] * 2) / 3 + d)], [7.5, 4.8], hair, 7)
        claws(p, foot, math.atan2(foot[1] - knee[1], foot[0] - knee[0]), 3, 13, 1.7, nail, 0.4)
    p.tube([(-38, 2), (-18, 0), (4, -2), (20, 0)], [8, 14, 15, 9], skin, 6)
    for i, (x, y, l) in enumerate(((-34, -4, 30), (-20, -9, 28), (-6, -10, 32), (8, -7, 24), (-26, 6, 18), (-8, 8, 16), (10, 6, 13))):
        w = a.sway(i * 0.13, 3)
        p.tube([(x + 8, y * 0.4), (x - 2, y - 3), (x - l * 0.7, y - l * 0.55 + w if y < 0 else y + 6 + w)], [8, 7, 0.9], hair, 14 + i % 3)
    p.plate([(12, -8), (26, -8), (44 + r * 0.5, -3), (56 + r * 0.5, 1), (42 + r * 0.5, 6), (24, 9), (11, 8)], Mat("bone", "e4e8e4"), 20, smooth=True, puff=0.7)
    p.seam([(20, 0), (38 + r * 0.5, 1)])
    for y in (-4, 6):
        p.line([(38 + r * 0.5, y * 0.6 + 0.5), (50 + r * 0.5, 1 + y * 0.25)], -0.5)


@boss("rime/rampart", "Hoarfrost Bull", 164, DARK, SUN, plan="Bull", outline="A hump of muscle with one long horn and one slab of ice where the other was",
      uneven="Right horn whole; left horn broken, with an ice ram grown on the stump and frost down that shoulder", stuff="Slate-blue winter coat, milk-white horn, blocks of old ice",
      who="Simple and furious. The rampart is what it has not knocked down yet", shows="It lowers the ice side for a charge that leaves a shock ring, the horn side for a short hook", idle="It paws a trench, breath freezing on its muzzle",
      walk="A rolling trot, the hump swinging", wind="Head down, hind legs gathered, ice creaking", strike="The charge; at the end it tears its head up", hurt="It shakes a block loose", broken="The ram shatters into icicles that hang in the air, and it charges three times", death="It kneels, front legs first, and freezes in that position")
def bull(p, a):
    fur, mane = Mat("fur", "6a80a2", "b4c8da", 0.22, 9), Mat("fur", "485a80", "8aa4c4", 0.2)
    ice, bone, hoof = Mat("glass", "9cdcec"), Mat("bone", "cfc4a8"), Mat("chitin", "26283a")
    for x, s, i in ((-26, -1, 0), (-28, 1, 0.5), (15, 1, 0), (17, -1, 0.5)):
        d = a.sway(i, 5)
        p.tube([(x, s * 13), (x + 3 + d * 0.5, s * 25), (x + 9 + d, s * 29)], [9, 6.5, 4.5], fur)
        p.oval(x + 12 + d, s * 30, 5, 4, hoof)
    p.tube([(-40, 1), (-52, 3 + a.sway(0, 3)), (-62, -2 + a.sway(0.2, 5))], [4, 2.5, 3.5], mane)
    p.plate([(-42, -10), (-22, -19), (6, -25), (24, -17), (27, 0), (24, 19), (4, 29), (-24, 19), (-42, 9)], fur, 6, smooth=True, puff=0.8)
    p.plate([(-12, -24), (8, -30), (25, -20), (28, 2), (20, 22), (4, 27), (-10, 16), (-16, -4)], mane, 13, smooth=True, puff=0.75)
    # frost has grown over the left shoulder only
    for i, q in enumerate(([(-20, -22), (-4, -34), (6, -24), (-4, -13)], [(0, -34), (18, -35), (18, -20), (6, -19)], [(-34, -15), (-19, -25), (-14, -12), (-26, -6)],
                           [(-6, -15), (9, -20), (12, -9), (0, -5)])):
        p.plate(q, ice, 22 + i, 3, tip=(-0.1, -0.1 * i))
    x = 30 - a.w * 6 + a.s * 8
    p.plate([(x - 10, -10), (x + 5, -10), (x + 17, -6), (x + 21, 0), (x + 17, 7), (x + 4, 11), (x - 10, 10)], mane, 14, smooth=True, puff=0.7)
    p.plate([(x + 10, -5), (x + 19, -5), (x + 23, 0), (x + 19, 5), (x + 10, 5)], hoof, 18, smooth=True, puff=0.5)
    p.tube([(x, 7), (x + 1, 21), (x + 10, 30), (x + 22, 30)], [5.5, 5, 3.6, 0.8], bone, 20)  # the whole horn
    p.tube([(x, -8), (x - 1, -17), (x + 3, -23)], [5.5, 5, 4], bone, 20)  # the other broke, and ice grew a ram on the stump
    if not a.x:
        p.plate([(x - 8, -20), (x + 8, -40), (x + 26, -33), (x + 30, -16), (x + 14, -17), (x + 6, -12)], ice, 24, 4)
        p.seam([(x + 2, -24), (x + 17, -30)])
    p.lamp(x + 7, 7, 1.6, Lit("7ff4ff"))
    p.lamp(x + 8, -6, 1.6, Lit("7ff4ff"))
    if a.x:
        for i, (dx, dy, t, l) in enumerate(((2, -27, -1.9, 9), (14, -40, -1.2, 13), (28, -34, -0.6, 11), (33, -18, -0.1, 14), (20, -22, -0.9, 8), (-10, -38, -2.2, 10), (24, -50, -1.0, 9), (6, -52, -1.6, 7))):
            p.plate([on(t + 1.9, 4.5, x + dx, dy), on(t, l, x + dx, dy), on(t - 1.9, 4.5, x + dx, dy), on(t + 3.1, 4, x + dx, dy)], ice, 24 + i, 2)


@boss("rime/lake", "The Drowned Skater", 168, DARK, SUN, plan="Dancer on one blade",
      outline="A held arabesque: one leg on the ice, one arm ahead, the gown streaming into a curve", uneven="Everything is on one side of the blade she stands on", stuff="Ice-stiff blue gown, drowned grey skin, skate blades as long as swords",
      who="She has circled this lake since it froze, still waiting for the music to stop", shows="Her gown draws the curve that the next attack will cut", idle="She turns slowly on the spot", walk="Never a step: long arcs, leaning in", wind="Arms drawn in, the spin tightens",
      strike="Arms out, and the blades leave a cut that breaks open", hurt="She falters half a beat", broken="Her gown tears off in shards and she skates twice as fast on both blades", death="The ice under her clears, and she goes down through it without a splash")
def skater(p, a):
    gown, veil, skin, steel = Mat("cloth", "5f94cc"), Mat("cloth", "a8cbe4"), Mat("plain", "b4c4cc"), Mat("iron", "dce8f0")
    w = a.sway(0, 4)
    if a.x:  # the gown is in pieces round her and both blades are down
        for i in range(11):
            t, r = i * 0.571 + 0.35, 34 + (i * 7 % 5) * 6
            q = on(t, r, -8, 2)
            p.plate([on(t + k * 2.1 + i, 11 - (i + k) % 3 * 3, *q) for k in range(3)], (gown, veil)[i % 2], 1 + i % 3, 1.6)
    else:
        p.plate([(4, 4), (-10, 14), (-32, 26 + w), (-54, 26 + w), (-72, 12 - w), (-78, -8 - w), (-66, -2), (-56, 8), (-60, -6), (-42, 6), (-44, -6), (-26, 0), (-8, -10), (6, -8)], veil, 1, smooth=True, puff=0.35)
        p.plate([(8, 6), (-6, 14), (-26, 20 + w), (-44, 18 + w), (-34, 8), (-40, 2), (-20, 0), (-6, -9), (8, -8)], gown, 4, smooth=True, puff=0.5)
    if a.x:
        w -= 6
        p.tube([(-2, 4), (-20, 10), (-30, 22)], [5, 3.6, 2.4], skin, 6)
        p.plate([(-52, 20), (-8, 24), (6, 28), (-10, 29), (-50, 25)], steel, 3, 1.6)
    p.tube([(-8, -4), (-26, -16), (-44, -26 + w)], [5, 3.6, 2.4], skin, 6)  # the lifted leg
    p.plate([(-58, -40 + w), (-30, -22 + w), (-26, -15 + w), (-38, -20 + w), (-56, -34 + w)], steel, 8, 1.6)
    p.plate([(-22, 2), (30, 0), (42, 3), (30, 5), (-20, 6)], steel, 1, 1.4)
    p.oval(2, 1, 13, 9, gown, 9, high=0.7)
    d = a.s * 8 - a.w * 14
    p.tube([(8, 6), (24, 16), (44 + d, 14)], [4, 3, 1.8], skin, 11)
    hand(p, (44 + d, 14), -0.1, 8, skin, 4, 0.18, 1)
    p.tube([(6, -6), (12, -24), (4, -40 - d * 0.5)], [4, 3, 1.8], skin, 11)
    hand(p, (4, -40 - d * 0.5), -1.8, 8, skin, 4, 0.18, 1)
    p.oval(16, 1, 7, 6.5, skin, 15, high=0.8)
    p.plate([(18, -5), (10, -8), (-4, -8), (-20, -12 + w), (-12, -4), (-24, 0 + w), (-8, 4), (8, 8), (18, 6), (12, 1)], Mat("fur", "31456a"), 18, smooth=True, puff=0.5)
    p.lamp(20.5, 2.5, 1, FROST)


@boss("matriarch", "The Rime Matriarch", 216, DARK, SUN, plan="Queen wearing a glacier",
      outline="A long-necked rider half grown out of a cliff of ice that spreads behind her like a gown", uneven="The glacier reaches far out on the left; on the right it has calved away and shows what is frozen inside",
      stuff="Layered blue ice with dirt bands, bone comb, frost-silver hair", who="Mother of the shelf. Her children are in the ice; she carries all of them", shows="Cracks run through the gown in the pattern the next icicles will fall",
      idle="She strokes the ice; something in it turns over", walk="She glides, the whole glacier grinding after her", wind="Her neck draws back and the comb spreads", strike="One arm sweeps and the front edge of the ice breaks off along the same line",
      hurt="A crack, and her head snaps round to it", broken="Phase two: the gown splits along the cracks and becomes a closing ring. Phase three: the frozen brood wakes and pushes out, and she is small and quick without the ice", death="She folds herself round the last block and it freezes over")
def matriarch(p, a):
    deep, mid = Mat("glass", "5fa4cc"), Mat("glass", "86c8e0")
    dirt, skin, hair = Mat("stone", "8aa4b4", "4c5c74", 0.3), Mat("plain", "cfe0e8"), Mat("fur", "e8f2f8")
    o = a.x * 8
    slabs = [([(-10, -12), (-20, -44), (-44, -72), (-74, -76), (-70, -52), (-48, -30)], deep, 1), ([(-12, -8), (-46, -28), (-80, -46), (-88, -22), (-60, -6), (-24, 2)], mid, 5),
             ([(-14, 2), (-52, -4), (-86, -12), (-84, 14), (-56, 22), (-22, 14)], deep, 3), ([(-8, 10), (-36, 20), (-58, 26), (-52, 46), (-30, 44), (-6, 26)], mid, 6),
             ([(4, -16), (-8, -40), (-22, -62), (-4, -64), (12, -42), (14, -22)], mid, 7)]
    for i, (q, m, z) in enumerate(slabs):
        mx, my = sum(v[0] for v in q) / len(q), sum(v[1] for v in q) / len(q)
        f = o / math.hypot(mx, my)
        q = [(x + mx * f, y + my * f) for x, y in q]
        p.plate(q, m, z, 7, tip=(mx / 500, my / 500))
        for k in (0.35, 0.62):  # bands of old summers
            p.line([(q[1][0] * k + q[0][0] * (1 - k), q[1][1] * k + q[0][1] * (1 - k)), (q[-2][0] * k + q[-1][0] * (1 - k), q[-2][1] * k + q[-1][1] * (1 - k))], -0.16)
    for x, y, r in ((-44, 34, 7), (-26, 28, 6), (-34, 41, 5)):  # her young, curled in the clear ice
        p.tube([on(r + t * 1.1, 7 - t, x, y) for t in range(5)], [3.4, 3.6, 3, 2.2, 1.4], Mat("hide", "31507c"), 14)
        p.lamp(*on(r, 7, x, y), 1, FROST)
    for i, (x, y) in enumerate(((-30, -58), (-66, -62), (-70, -34), (-72, 2))):
        p.tube([(x, y), (x - 10, y - 10 + i * 5)], [4, 0.8], ICE, None)
    # herself
    p.tube([(-16, 0), (0, 0), (14, 2)], [13, 12, 8], skin, 16)
    for i in range(4):
        p.seam([(-10 + i * 6, -9), (-7 + i * 6, 0), (-10 + i * 6, 9)], True)
    d = a.s * 16 - a.w * 16
    for s, k, h in ((1, (22, 32), (50 + d, 24)), (-1, (24, -28), (12, -50))):
        p.tube([(6, s * 8), k, h], [6, 4.4, 2.6], skin, 18)
        claws(p, h, 0.1 if s > 0 else -1.4, 4, 20, 2.2, ICE, 0.26)
    n = a.w * -10
    p.tube([(12, 2), (28, -8 + n * 0.3), (42 + n, -4), (52 + n, 6)], [6.5, 4.6, 4.4, 5], skin, 20)
    p.plate([(46 + n, -1), (58 + n, 2), (72 + n, 14), (60 + n, 15), (48 + n, 12)], skin, 26, smooth=True, puff=0.8)
    p.tube([(48 + n, 1), (30 + n, -16), (10, -26 + a.sway(0.1, 3)), (-14, -24 + a.sway(0.3, 4))], [4, 6, 5, 1], hair, 24)
    p.tube([(48 + n, 4), (28 + n, 0), (6, -10 + a.sway(0.2, 2)), (-20, -6 + a.sway(0.4, 4))], [4, 5, 4, 1], hair, 25)
    for i in range(5):  # the comb, on the left only
        q = (56 + n - i * 4.6, 1 - i * 2.6)
        p.tube([q, on(-1.0 - i * 0.24, 15 + i * 3 + a.w * 4, *q)], [2.6, 0.8], ICE if i % 2 else Mat("bone", "e8e4d0"), 30)
    p.lamp(58 + n, 8.5, 1.8, FROST)
