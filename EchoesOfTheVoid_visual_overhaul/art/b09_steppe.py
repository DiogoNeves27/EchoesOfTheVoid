from ink import *
from roster import boss

DARK, SUN = "2c121c", "ffecbc"
GRASS = Mat("fur", "d8a850", "a87038", 0.3)
WOOD = Mat("wood", "94683c")
LINEN = Mat("cloth", "ecdcb4")
RED = Mat("cloth", "b84c3c")
WIND = Lit("b0ffe0")
ROPE = Mat("bone", "c8ac78")


@boss("steppe/landing", "The Kite Reeve", 228, DARK, SUN, plan="Keeper of kites", outline="A stooping figure in a feathered cape, five kites straining away on lines to one side", uneven="Every kite pulls to the left; the figure leans hard right to hold them", stuff="Paper and split bamboo, waxed line, goose feathers",
      who="It keeps every line that was ever cut, and the kites that were on them", shows="The kites swing round to where the wind will come from", idle="It winds in a hand's breadth, lets out a hand's breadth", walk="Dragged, one step in three", wind="It plants its feet and hauls", strike="The kites dive in order", hurt="A line parts; it catches the end",
      broken="It lets go of all but one and goes up with it", death="It opens its hand")
def reeve(p, a):
    cape, bam = Mat("feather", "a88460", "6c4c38", 0.3, 5), Mat("bone", "d8b468")
    kites = [(-54, -52, 0.4, RED), (-26, -70, 0.1, LINEN), (4, -58, -0.2, Mat("cloth", "4c8c94")), (-66, -20, 0.8, LINEN), (30, -76, -0.5, RED)]
    for i, (x, y, t, m) in enumerate(kites):
        x, y = x + a.sway(i * 0.2, 4) + a.s * 16, y + a.sway(i * 0.3, 3) + a.w * 10
        if a.x:  # one is left, and it is taking the weight
            if i != 1:
                continue
            x, y = x + 12, y - 4
        p.tube([(18, -12), (x, y)], 0.75, ROPE, 2, smooth=False)
        p.move(x, y, t - 1.4)
        p.tube([(-14, 0), (-22, 4), (-28, -2), (-34, 3)], [1.2, 1.2, 1, 0.8], RED, 12)
        p.plate([(16, 0), (0, 13), (-16, 0), (0, -13)], m, 13 + i, 1.2, tip=(0.05, 0.1))
        p.tube([(-15, 0), (15, 0)], 1, bam, 18 + i, smooth=False)
        p.tube([(0, -12), (0, 12)], 1, bam, 18 + i, smooth=False)
        p.move()
    for i, s in ((0, -1), (0.5, 1)):
        p.oval(4 + a.sway(i, 7), s * 9 + 6, 10, 5, Mat("hide", "6c4838"), 1)
    p.plate([(14, 2), (4, -12), (-14, -14), (-34, -8), (-44, 8), (-38, 22), (-20, 32), (2, 30), (16, 18)], cape, 4, smooth=True, puff=0.7, grain=0.2)
    p.tube([(4, -8), (14, -18), (20, -13)], [6, 5, 3], LINEN, 8)
    p.tube([(8, 22), (22, 16), (20, -6)], [6, 5, 3], LINEN, 8)
    p.tube([(14, -16), (26, -6)], 4, WOOD, 14, smooth=False)
    p.tube([(16, -14), (24, -8)], 5, ROPE, 15, smooth=False)
    p.oval(12, 9, 9, 8, LINEN, 16, high=0.8)
    p.plate([(16, 3), (32, 7), (38, 12), (28, 13), (16, 14)], Mat("bone", "dca850"), 20, smooth=True, puff=0.8)
    p.plate([(14, 1), (4, -2), (-6, 4), (-7, 14), (4, 19), (14, 16)], cape, 22, smooth=True, puff=0.6, grain=0.3)
    p.lamp(19, 6, 1.4, WIND)


@boss("steppe/breaks", "Hedgewalker", 176, DARK, SUN, plan="Goat with a fence in it", outline="A big ram with a run of wattle fence driven through its flank, posts and all", uneven="The fence sticks out only on the right; the left horn curls twice, the right one is sawn off", stuff="Matted cream wool, split hazel, briar, horn",
      who="It walked through one fence and has been walking through that fence ever since", shows="The posts lean in the direction the walls will come", idle="It eats its own hedge", walk="Straight on. It has never gone round anything", wind="It lowers the whole horn and stamps", strike="Rows of fence come up behind the charge", hurt="Wool and splinters",
      broken="The fence tears out and it finds that it is fast", death="It lies down across the gap")
def hedge(p, a):
    wool, face, horn = Mat("fur", "d8ccac", "a89468", 0.3), Mat("hide", "5c4c44"), Mat("bone", "c89c60", "7c5438", 0.4, 4)
    for i, (x, s) in enumerate(((18, -1), (18, 1), (-28, -1), (-28, 1))):
        q = (x + 8 + a.sway((i * 0.5 + (i > 1) * 0.5) % 1, 7), s * 26)
        p.tube([(x, s * 14), q], [6, 4], face, 1)
        p.oval(q[0] + 3, q[1], 5, 4, Mat("chitin", "3c3030"), 2)
    for i in range(6 - int(a.x * 4)):  # the fence
        x = -38 + i * 13
        p.tube([(x, 8), (x - 6 + (i % 2) * 3, 54 - (i % 3) * 5)], [2.6, 1.8], WOOD, 16, smooth=False)
    for i in range(0 if a.x else 4):
        y = 22 + i * 8
        p.tube([(-46 + j * 13, y + (3 if (i + j) % 2 else -1)) for j in range(6)], 2, Mat("wood", "a8804c", "6c9048", 0.24), 17 + i % 2 * 2)
    for x, y in ((-30, 44), (6, 40), (18, 28)) if not a.x else ():
        p.plate([on(k * T / 7, 7 * (0.6 + k % 2 * 0.4), x, y) for k in range(7)], Mat("moss", "7c9c48"), 24, smooth=True, puff=0.5)
    n = 13
    p.plate([(math.cos(k * T / n) * (44 + (k % 2) * 4) - 8, math.sin(k * T / n) * (22 + (k % 2) * 4)) for k in range(n)], wool, 8, smooth=True, puff=0.8)
    for i in range(8):
        p.line([(-38 + i * 8, -10 + (i * 7 % 13)), (-34 + i * 8, -6 + (i * 7 % 13)), (-37 + i * 8, -3 + (i * 7 % 13))], -0.28, smooth=True)
    d = a.s * 10 - a.w * 8
    p.plate([(30 + d, -9), (46 + d, -8), (60 + d, -4), (62 + d, 3), (46 + d, 8), (30 + d, 9)], face, 22, smooth=True, puff=0.8)
    p.tube([(38 + d, -6), (34 + d, -20), (18 + d, -27), (6 + d, -18), (14 + d, -10), (26 + d, -14), (30 + d, -26), (44 + d, -34)], [6.5, 6, 5.6, 5, 4.4, 3.6, 2.6, 1], horn, 26)
    p.tube([(38 + d, 6), (36 + d, 15)], [6.4, 5.6], horn, 26, smooth=False)
    p.oval(36 + d, 17, 5, 2, Mat("bone", "f0dcac"), 28, high=0.1)
    for s in (-1, 1):
        p.lamp(50 + d, s * 5, 1.4, Lit("ffc870"))
    if a.x:
        p.plate([(-34, 6), (-14, 2), (8, 5), (24, 9), (14, 20), (-10, 25), (-30, 19)], Mat("hide", "a86c5c"), None, 1.4, smooth=True)
        p.crack([(-26, 12), (-8, 10), (10, 14)], "8c3430", 4)
        p.move(-34, -44, 0.35)
        p.under = True
        for y in (-7, 4):
            p.tube([(-26, y), (0, y + 2), (28, y - 1)], 2, Mat("wood", "a8804c"), 1)
        for x in (-16, 12):
            p.tube([(x, -13), (x + 2, 12)], 2.2, WOOD, 1, smooth=False)
        p.under = False
        p.move()


@boss("steppe/strings", "The Unstrung", 184, DARK, SUN, plan="Marionette", outline="A long-limbed puppet spread like a dropped toy, its control cross dragged behind", uneven="Three strings hold on the left side, none on the right, so that side is thrown rather than moved", stuff="Turned limewood, brass pins, cracked face paint, waxed string",
      who="Somebody made it dance once. It is trying to remember how it went", shows="The strings go tight in a lattice before the net appears", idle="One hand rises, falls", walk="It throws itself and catches itself", wind="The cross jerks up and every string tightens", strike="It lands where the strings let go", hurt="A joint turns the wrong way",
      broken="It chews through the last strings and moves much better", death="It takes a bow and stays down")
def unstrung(p, a):
    lime, pin = Mat("wood", "dcb480"), Mat("iron", "c89040")
    j = a.s * 10
    limbs = [((8, -12), (26, -36), (58 + j, -30)), ((8, 12), (10, 42), (46 + j, 50)), ((-26, -8), (-40, -34), (-14, -54)), ((-26, 8), (-58, 24), (-62, 52))]
    if a.x:  # on its own feet
        limbs = [((8, -12), (34, -30), (66, -16)), ((8, 12), (34, 32), (64, 22)), ((-26, -8), (-46, -20), (-66, -34)), ((-26, 8), (-44, 24), (-68, 30))]
    cross = (-58, -18 - a.w * 10)
    for i, (r, k, f) in enumerate(limbs):
        k = (k[0] + a.sway(i * 0.3, 4), k[1])
        p.tube([r, k], [5, 3.6], lime, 4, smooth=False)
        p.tube([k, f], [4.4, 3], lime, 5, smooth=False)
        p.oval(k[0], k[1], 4.4, 4.4, pin, 12, high=0.6)
        if i < 2:
            claws(p, f, math.atan2(f[1] - k[1], f[0] - k[0]), 4, 15, 1.7, lime, 0.3)
        else:
            p.oval(f[0], f[1], 9, 5, Mat("cloth", "a83c4c"), 8, a=math.atan2(f[1] - k[1], f[0] - k[0]))
        if not a.x and i in (0, 2):
            p.line([cross, k], "fff0d8")
            p.line([cross, f], "fff0d8")
    p.move(cross[0] + a.x * 40, cross[1] - a.x * 40, 0.5 + a.sway(0, 0.1) + a.x * 1.3)
    p.tube([(-22, 0), (22, 0)], 2.6, WOOD, 26, smooth=False)
    p.tube([(4, -15), (4, 6)], 2.4, WOOD, 27, smooth=False)
    p.move()
    if not a.x:
        p.line([cross, (12, 0)], "fff0d8")
    p.plate([(14, -14), (18, 0), (14, 14), (-6, 12), (-18, 7), (-18, -7), (-6, -12)], Mat("cloth", "a83c4c", "e0b050", 0.24, 4), 10, 3, smooth=True, puff=0.6)
    p.oval(-26, 0, 11, 11, lime, 9, high=0.7)
    p.line([(-14, 0), (14, 0)], "e8c060")
    p.oval(23, 2, 11, 10, lime, 20, high=0.85)
    p.plate([(21, -7), (12, -9), (6, 0), (12, 12), (21, 11), (16, 2)], Mat("fur", "5c3434"), 26, smooth=True, puff=0.5)
    p.pit([(27, -4), (31, -2), (28, 1)])
    p.lamp(28, 6, 1.5, Lit("ff9c80"))
    p.line([(33, -4), (34, 6)], "a83c4c")
    p.line([(20, 0), (28, 4)], -0.6)
    if a.x:
        for q in ([(-18, -60), (-34, -50), (-30, -38)], [(-14, -54), (2, -46), (8, -56)], [(36, -30), (42, -40), (36, -50)]):
            p.tube(q, 0.75, Mat("bone", "fff0d8"), 2)


@boss("steppe/barrow", "Grandmother Gale", 212, DARK, SUN, plan="Bundled elder with a horn", outline="A round heap of shawls with a horn longer than she is", uneven="The horn runs out to the front left and rests on a small bent figure of straw; her other hand is tucked away", stuff="Felt, fringe, bog oak, a carved horn bound in silver",
      who="The barrow is only where she sleeps. Do not call her old", shows="The horn swings to each side the breath will take, and the fringe lies flat a moment before", idle="She hums and the grass bends", walk="The heap moves; it does not appear to have feet", wind="The shawls fill like a sail", strike="A gust in three parts", hurt="A shawl blows off, there is another beneath",
      broken="She takes off all but the last shawl and is quite small, and the wind is much worse", death="The shawls blow away one by one until there is nobody")
def gale(p, a):
    felt = [Mat("cloth", c, "f0dcb0", 0.18, 4) for c in ("7c4c50", "4c6470", "a8744c", "68584c")]
    f = 1 + a.w * 0.14
    for i, (r, x) in enumerate(((36, -10), (30, -7), (24, -3))):
        n = 15
        if a.x and i < 2:  # thrown off, still in the wind
            p.move((-52, -30)[i], (-34, 48)[i], i * 1.4)
            p.plate([(-24, -8), (-8, -16), (10, -9), (26, -14), (20, 8), (4, 14), (-12, 8), (-26, 12)], felt[i], 1, smooth=True, puff=0.5)
            p.move()
            continue
        pts = [(x + math.cos(k * T / n + i) * r * f * (1.1 if k % 2 else 0.95), math.sin(k * T / n + i) * (r - 2) * f * (1.1 if k % 2 else 0.95)) for k in range(n)]
        p.plate(pts, felt[i], 2 + i * 7, 3, smooth=False, puff=0.5)
        for k in range(0, n):
            q = pts[k]
            p.line([q, (q[0] + math.cos(k * T / n + i) * 5 + a.sway(k * 0.1, 1), q[1] + math.sin(k * T / n + i) * 5)], "e8d0a0") if k % 2 else None
    b = -0.35 + a.sway(0, 0.05)
    p.move(14, -6, b)
    p.tube([(0, 0), (26, 3), (52, 0), (70, -12)], [2.4, 4, 6.4, 10], Mat("bone", "e0c490", "8c5c38", 0.3, 5), 28)
    p.oval(73, -14, 5, 11, Mat("bone", "f0dcac"), 34, a=-0.55, high=0.2)
    p.pit([on(k * T / 8, 1, 74 + math.cos(k * T / 8) * 2, -15 + math.sin(k * T / 8) * 7) for k in range(8)], True)
    for x in (14, 34, 50):
        p.tube([(x, -6), (x + 1, 9)], 1.8, Mat("iron", "d0d4d8"), None, smooth=False, round_=0.4)
    p.move()
    p.tube([(4, -14), (18, -18), (26, -10)], [6, 5, 3], felt[3], 26)
    hand(p, (26, -10), -0.2, 8, Mat("hide", "b88c70"), 4, 0.2, 1.2)
    p.oval(5, 1, 11, 10, felt[1], 30, high=0.8)
    p.oval(12, 1, 6, 6, Mat("hide", "b88c70"), 34, high=0.6)
    for y, l in ((-4, -14), (5, 16)):
        p.tube([(10, y), (2, y * 2.4), (-8, l)], [3, 2.4, 1], Mat("fur", "e8e4e0"), 40)
    p.line([(15, -2), (15, 0)], -0.8)
    p.line([(15, 3), (15, 5)], -0.8)


@boss("steppe/drums", "The Drumbearer", 176, DARK, SUN, plan="Man behind a drum", outline="A drum wider than its bearer, slung on one hip, beaters like clubs", uneven="The great drum is on the left; a stack of small ones balances it badly on the right", stuff="Painted hide, red lacquer, rope, bull horn",
      who="You heard it from the ridge. That was yesterday", shows="The skin jumps once per ring before the rings leave it", idle="He taps the rim with one finger", walk="In step with the beat, always", wind="Both beaters behind his head", strike="Both down", hurt="The beat stumbles", broken="The big drum splits; he plays on the ground", death="The rhythm carries on for eight bars")
def drums(p, a):
    skin, hide, lac = Mat("hide", "b47850"), Mat("hide", "f0dcb0", "c89c64", 0.2, 8), Mat("chitin", "b04434")
    for i, s in ((0, -1), (0.5, 1)):
        p.oval(4 + a.sway(i, 7), s * 9 + 6, 12, 6.5, Mat("hide", "5c3c30"), 1)
    p.plate([(-20, -8), (4, -14), (16, 0), (16, 16), (4, 28), (-18, 24), (-26, 8)], skin, 4, smooth=True, puff=0.8)
    p.oval(6, -34, 30, 29, lac, 3, high=0.2)
    for k in range(12):
        t = k * T / 12
        p.tube([on(t, 29, 6, -34), on(t + 0.12, 21, 6, -34)], 1.2, ROPE, 9, smooth=False)
    p.oval(6, -34, 23, 22, hide, 10, high=0.15)
    p.tube([on(k * T / 20, 13, 6, -34) for k in range(21)], 1.2, lac, None, round_=0.2)
    p.plate([(2, -40), (12, -38), (10, -28), (0, -30)], lac, None, 1, smooth=True)
    for i, (x, y, r) in enumerate(((-6, 36, 11), (12, 40, 9), (-22, 32, 8))):
        p.oval(x, y, r, r, Mat("chitin", "3c6c74"), 6 + i, high=0.3)
        p.oval(x, y, r - 3, r - 3, hide, 10 + i, high=0.1)
    p.tube([(-16, -20), (-8, 4), (4, 26)], 3, ROPE, 14)
    u = a.w * 18
    for s, e, c in ((-1, (22 - u, -18), (12, -34)), (1, (30 - u, 20), (34, -4))):
        if a.s:
            c = (6 if s < 0 else 14, -36 if s < 0 else -28)
        else:
            c = (c[0] - u * 1.3, c[1])
        p.tube([(4, 6 + s * 12), (14 - u * 0.4, 6 + s * 20 * (0.8 if s < 0 else 1)), e], [7, 6, 4.6], skin, 16)
        p.tube([e, c], [2, 2], WOOD, 24, smooth=False)
        p.oval(c[0], c[1], 6.5, 6, Mat("cloth", "e8d4a8"), 26, high=0.9)
    p.oval(10, 6, 9.5, 9, skin, 22, high=0.8)
    p.plate([(14, -2), (4, -5), (-4, 6), (4, 17), (14, 14), (8, 6)], lac, 28, 2.5, smooth=True, puff=0.4)
    p.tube([(4, -3), (-6, -12), (4, -20)], [4, 3, 1], Mat("bone", "e8d4a8"), 30)
    p.tube([(4, 15), (-4, 22)], [4, 3], Mat("bone", "e8d4a8"), 30)
    p.lamp(17, 3, 1.3, Lit("ffd870"))
    p.lamp(17, 9, 1.3, Lit("ffd870"))
    if a.x:
        p.tear([(3, -72), (44, -72), (44, -8), (10, -8), (6, -26), (10, -44)], 10, -8, 0.4)
        p.crack([(2, -58), (-6, -44), (0, -30), (-8, -18)])


@boss("steppe/crown", "Outrider Senn", 248, DARK, SUN, plan="Lancer grown into the horse", outline="A stretched gallop, the rider leaning far out over one side behind a very long lance", uneven="Lance and rider hang over the right; a tall pennant pulls to the left", stuff="Bay hide, oiled leather, horsehair plume, ash wood",
      who="It rides ahead so the herd need not look", shows="The pennant streams along the line of the next pass", idle="It paces in place", walk="It never stops, it only passes further away", wind="The lance comes level", strike="The whole length of the field in one breath", hurt="A stumble, taken up in stride",
      broken="It throws the lance and draws two sabres", death="It gallops out of sight and only the pennant comes back")
def senn(p, a):
    bay, mane, lea = Mat("hide", "b4703c", "7c4430", 0.3), Mat("fur", "3c2c30"), Mat("hide", "4c7c70", "e0b860", 0.2, 3)
    r = a.sway(0, 8)
    for root, k, f in (((26, -10), (46 + r, -20), (66 + r, -14)), ((26, 10), (40 - r, 22), (54 - r, 30)), ((-40, -10), (-58 - r, -22), (-78 - r, -18)), ((-40, 10), (-56 + r, 20), (-70 + r, 30))):
        p.tube([root, k], [7, 3.6], bay, 1, smooth=False)
        p.tube([k, f], [3, 2], mane, 1, smooth=False)
        p.oval(f[0], f[1], 4, 3, mane, 3)
    p.tube([(-54, 0), (-70, 2 + a.sway(0.1, 4)), (-90, -2 + a.sway(0.3, 6))], [4, 6, 1], mane, 2)
    p.tube([(-52, 0), (-34, 0), (-8, 0), (16, 0), (32, 0)], [10, 15, 13, 15, 11], bay, 5)
    p.plate([(-22, -14), (8, -15), (10, 14), (-20, 16), (-28, 0)], lea, 16, 2, smooth=True, puff=0.3)
    p.tube([(-14, -8), (-20, -30), (-28, -34)], 1.6, WOOD, 20, smooth=False)
    p.plate([(-22, -32), (-44, -40 + a.sway(0, 4)), (-70, -34 + a.sway(0.2, 6)), (-52, -30 + a.sway(0.1, 4)), (-68, -22 + a.sway(0.3, 6)), (-40, -24 + a.sway(0.1, 3))], RED, 21, 1.2, puff=0.35)
    p.plate([(0, -8), (22, -10), (32, 4), (30, 18), (12, 20), (-4, 10)], lea, 24, smooth=True, puff=0.8)
    b = -0.05 - a.w * 0.1
    p.move(22, 18, b)
    if not a.x:
        p.tube([(-52, 0), (66 + a.s * 10, 0)], [2.6, 1.6], WOOD, 30, smooth=False)
        p.plate([(64 + a.s * 10, -4), (88 + a.s * 10, 0), (64 + a.s * 10, 4)], Mat("iron", "e4e8e8"), 31, 1.5)
        p.plate([(0, -5), (12, -10), (14, 0), (12, 10), (0, 5)], Mat("iron", "d0a850"), 32, 2)
        p.tube([(56 + a.s * 10, -5), (58 + a.s * 10, 5)], 3, RED, 32)
    p.move()
    p.tube([(14, -6), (30, -6), (36, 10)], [6, 5, 3.6], lea, 28)
    p.oval(24, 6, 8.5, 8, Mat("iron", "c8a050"), 34, high=0.9)
    p.plate([(28, 2), (40, 6), (28, 11)], Mat("iron", "c8a050"), 38, 1.5)
    p.tube([(20, 5), (6, 0 + a.sway(0, 2)), (-12, 2 + a.sway(0.2, 4))], [3, 5, 1], mane, 40)
    p.lamp(32, 4, 1.4, WIND)
    if a.x:
        for s, h, t in ((-1, (38, -8), -0.7), (1, (34, 24), 0.75)):
            p.tube([(20, 6 + s * 8), h], [5, 4], lea, 30)
            p.move(h[0], h[1], t)
            p.tube([(0, -5), (0, 5)], 1.6, Mat("iron", "d0a850"), 42)
            p.plate([(0, -2.5), (18, -5 * s - 2), (38, -9 * s), (52, -16 * s), (40, -3 * s), (20, 2), (0, 2.5)], Mat("iron", "e4e8e8"), 41, 1.4, smooth=True)
            p.move()


@boss("stag", "The Zephyr Stag", 296, DARK, SUN, plan="Running stag with a rigged antler", outline="A long leap: the left antler a mast full of kites and cloth, the right one broken at the brow", uneven="All of its sail is on the left, so it runs in a permanent lean", stuff="Grass that grows from its hide, weathered antler, pennants from every wind-fair there ever was, rope", who="The steppe ran after it until the steppe was all there was", shows="The cloth in the antler fills from the side the gale will come from",
      idle="Grass bends along its back though the air is still", walk="It crosses the arena in five strides and turns like a ship", wind="Head down, sails full", strike="It runs the wind through you", hurt="Pennants tear loose and stay in the air",
      broken="Phase two: the grass mane catches and burns to stubble, and it is faster. Phase three: the antler comes off and becomes the storm; it runs inside it", death="It stops. The grass goes on moving for a while, then doesn't")
def stag(p, a):
    hide, horn, hoof = Mat("hide", "c08450", "8c5438", 0.28), Mat("bone", "ecd8a8", "a07848", 0.26, 6), Mat("chitin", "3c2c30")
    if a.x:
        hide = Mat("hide", "a06c4c", "6c4038", 0.34)
    r, sock = a.sway(0, 9), Mat("hide", "5c3c34")
    for root, k, f, c in (((26, -11), (58 + r, -25), (88 + r, -17), (106 + r, -23)), ((22, 11), (44 - r, 27), (30 - r, 45), (44 - r, 58)), ((-54, -11), (-78 - r, -24), (-102 - r, -16), (-122 - r, -21)), ((-54, 11), (-70 + r, 28), (-98 + r, 34), (-112 + r, 47))):
        p.tube([root, k], [9, 4.4], hide, 1, smooth=False)
        p.tube([k, f, c], [3.6, 2.4, 2], sock, 1, smooth=False)
        t = math.atan2(c[1] - f[1], c[0] - f[0])
        for v in (-0.3, 0.3):  # a split hoof
            p.tube([c, on(t + v, 7, *c)], [2.6, 1.2], hoof, 3, smooth=False)
    p.tube([(-76, 0), (-58, 0), (-38, 0), (-14, 0), (10, 0), (34, 4)], [7, 16, 14, 12, 21, 13], hide, 5)
    p.oval(-71, 0, 7, 9, Mat("fur", "f4e8cc"), 12, high=0.6)
    p.tube([(-72, 0), (-84, 3 + a.sway(0, 3))], [4, 1.4], Mat("fur", "f4e8cc"), 14)
    for i, (x, y) in enumerate(((-50, -10), (-42, 9), (-28, -9), (-18, 9), (8, -14), (4, 14), (18, 13), (-58, 8))):
        p.oval(x, y, 2.4, 2, Mat("hide", "f0d8a8"), None, high=0.1)
    for i in range(14 if not a.x else 6):  # it grows grass
        x = -52 + i * 6.6
        for s in (-1, 0, 1):
            w = a.sway(i * 0.12 + s * 0.2, 5)
            wide = 1 if i < 7 else 1.7
            p.tube([(x + 6, s * 3 * wide), (x - 6, s * 6 * wide + w * 0.4), (x - 24, s * 9 * wide + w)], [3, 2.4, 0.7], GRASS, 16 + (13 - i) * 0.2)
    d = a.s * 8 - a.w * 10
    p.tube([(28, 2), (46 + d, 8), (58 + d, 12)], [13, 10, 9], hide, 20)
    p.plate([(52 + d, 3), (66 + d, 5), (86 + d, 14), (86 + d, 21), (70 + d, 22), (54 + d, 20)], hide, 26, smooth=True, puff=0.85)
    p.oval(85 + d, 17, 3.6, 3.4, hoof, 32, high=0.7)
    for s, y in ((-1, 4), (1, 20)):
        p.tube([(55 + d, y), (44 + d, y + s * 14)], [4, 1], hide, 27)
        p.lamp(70 + d, 13 + s * 5.5, 1.8, WIND)
    p.tube([(58 + d, 19), (56 + d, 32), (64 + d, 40)], [5, 4.4, 3.6], horn, 30)  # the broken one
    p.tube([(56 + d, 28), (68 + d, 30)], [3, 1], horn, 30)
    if not a.x:
        main = [(58 + d, 6), (54 + d, -18), (32 + d, -46), (2 + d, -68), (-36 + d, -80)]
        p.tube(main, [6, 5.6, 5, 4, 1.4], horn, 32)
        for i, (x, y, t, l) in enumerate(((54, -16, -0.3, 38), (45, -31, -0.6, 48), (28, -49, -0.9, 46), (8, -64, -1.25, 38), (-14, -74, -1.7, 28))):
            q = (x + d, y)
            e = on(t + 0.15, l, *q)
            p.tube([q, on(t - 0.1, l * 0.55, *q), e], [4, 3, 1], horn, 31)
            m = (RED, LINEN, Mat("cloth", "4c8c94"), LINEN, RED)[i]
            w = a.sway(i * 0.2, 5) - a.w * 6
            p.plate([on(t - 0.1, l * 0.45, *q), e, (e[0] - 30, e[1] - 6 + w), (e[0] - 22, e[1] + 5 + w * 0.5), (e[0] - 38, e[1] + 12 + w)], m, 28 + i, 1.2, puff=0.45)
        for q in (((52, -16), (14, -62)), ((40, -30), (-22, -70))):
            p.line([(q[0][0] + d, q[0][1]), (q[1][0] + d, q[1][1])], "f0dcac")
    else:
        p.tube([(58 + d, 6), (54 + d, -6)], [6, 5], horn, 30, smooth=False)
