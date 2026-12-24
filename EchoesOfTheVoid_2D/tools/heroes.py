"""The four heroes, people seen from straight above. Frames: 0-1 idle, 2-7 walk, 8-10 strike, 11 hurt, 12-15 fall, 16 dash."""
import math

from make_art import CYAN, DEEP, GUN, STEEL, ramp, rgb

WHITE = (rgb("bff6ff"), rgb("ffffff"), rgb("ffffff"))
TEAL = ramp("1c8c9c", "4cc8cc", "10485e")
SAND = ramp("d0b88c", "f4e4bc", "8a6c50")
NAVY = ramp("34507e", "6488b8", "1e2c50")
CREAM = ramp("e8dcc0", "fffaea", "a48e7c")
GOLD = ramp("eeb040", "ffe894", "a8642a")
INDIGO = ramp("4656c0", "8094f4", "28307a")
RUST = ramp("d8642c", "ff9e54", "84301e")
AUBURN = ramp("b04a22", "e0783a", "6c2a1c")
LEATHER = ramp("7c5438", "b08458", "46302a")
PLATE = ramp("8c8a94", "d0ccd0", "504c60")
HOT = ramp("ff9428", "ffe67c", "c4481a")
INK = ramp("4c6cac", "8cb0ec", "2a3870")
MINT = ramp("34c890", "98ffd0", "187258")
BROWN = ramp("6e4028", "a86c40", "3c2220")
SILVER = ramp("c4c0dc", "ffffff", "8480ac")
BLACK = ramp("2e2a44", "5c5880", "181628")
FAIR = ramp("e8b08c", "ffd8b4", "b06c5c")
DARK = ramp("9c6444", "cc9468", "603a34")
TAN = ramp("d08c60", "f4bc8c", "8c5040")


def gait(f):
    walk = 2 <= f <= 7
    return walk, math.sin((f - 2) / 6 * math.tau) if walk else 0.0


def polar(a, d, x=0.0, y=0.0):
    return x + math.cos(a) * d, y + math.sin(a) * d


def falling(f):
    return (f - 11) / 4 if 12 <= f <= 15 else 0.0


def sprawl(p, k):
    """A dark spill under a fallen hero."""
    if k > 0.4:
        p.oval(-4, 0, 20 * k, 14 * k, ramp("241c38", "2e2646", "161024"), edge=False, shade=False)


def struck(p):
    for x, y in ((14, -10), (16, 6), (-8, 15), (2, -17)):
        p.oval(x, y, 1.4, 1.4, WHITE, edge=False)


def legs(p, step, k, dash, cloth, boot, apart=4.4, w=3.4):
    """Boots pass each other in a walk, trail in a dash and stretch out behind in a fall."""
    for side in (-1, 1):
        if k:
            foot = (-8 - k * 17, side * (apart + k * (4 if side > 0 else 1.5)))
        elif dash:
            foot = (-17 if side > 0 else -10, side * apart)
        else:
            foot = (1.5 - side * step * 11, side * apart)
        p.limb((-2, side * apart * 0.8), foot, w, w * 0.86, cloth)
        p.limb((foot[0] - 2.2, foot[1]), (foot[0] + 3.8, foot[1]), w * 0.92, w * 0.8, boot)


def arm(p, shoulder, hand, sleeve, skin, w=3.2, cuff=None):
    """Upper arm, a bent elbow, forearm, cuff and a bare hand."""
    side = 1 if shoulder[1] > 0 else -1
    dx, dy = hand[0] - shoulder[0], hand[1] - shoulder[1]
    elbow = (shoulder[0] + dx * 0.45 - abs(dy) * 0.1, shoulder[1] + dy * 0.5 + side * 2.4)
    p.limb(shoulder, elbow, w, w * 0.92, sleeve)
    p.limb(elbow, hand, w * 0.92, w * 0.72, sleeve)
    if cuff:
        p.limb((elbow[0] + (hand[0] - elbow[0]) * 0.5, elbow[1] + (hand[1] - elbow[1]) * 0.5), hand, w * 0.95, w * 0.85, cuff)
    a = math.atan2(hand[1] - elbow[1], hand[0] - elbow[0])
    p.oval(*polar(a, 1.6, *hand), 2.5, 2.4, skin)


def head(p, x, skin, hair, y=0.0):
    """The crown of a head: hair, both ears, and only the brow and nose showing in front."""
    for side in (-1, 1):
        p.oval(x + 0.4, y + side * 5.8, 1.7, 1.4, skin)
    p.oval(x + 1.8, y, 6.6, 5.7, skin)
    p.poly([(x + 10, y), (x + 6.4, y - 1.8), (x + 6.4, y + 1.8)], (skin[1], skin[1], skin[0]), edge=False)
    for side in (-1, 1):
        p.oval(x + 6.6, y + side * 2.9, 0.9, 1.1, DEEP, edge=False, shade=False)
    p.oval(x - 1.9, y, 6.1, 6.2, hair)


def wanderer(p, f):
    """A roaming duellist: brown hair, sand tunic, a teal cloak with its hood down, a straight blade of light."""
    k = falling(f)
    sprawl(p, k)
    walk, step = gait(f)
    dash = f == 16
    sway = step * 2.2 + (0.8 if f == 1 else 0)
    legs(p, step, k, dash, NAVY, LEATHER)
    tail = 27 if dash else 17 + (3 if walk else 0) + k * 3
    wide = (6.5 if dash else 9.5) + k * 5
    hem = [(-tail + (0, 3.4, -1, 2.6, 1.4)[i], (i - 2) / 2 * wide * (1.12 if not dash else 1) + sway) for i in range(5)]
    p.poly([(3, -8.5), (-5, -wide - 1 + sway * 0.4)] + hem + [(-5, wide + 1 + sway * 0.4), (3, 8.5)], TEAL)
    for i in (-1, 1):  # folds
        p.limb((-3, i * 3), (-tail + 3, i * wide * 0.45 + sway), 0.7, 0.9, ramp("10485e", "1c8c9c", "0c3448"), edge=False)
    lean = 4.0 if dash else (1.4 if walk else 0.0) + k * 4
    left = (-5, -13) if dash else (6 + step * 5 + k * 5, -11.5 - k * 5)
    arm(p, (0, -8.5), left, SAND, FAIR, cuff=LEATHER)
    if 8 <= f <= 10:
        a = (1.75, 0.15, -1.35)[f - 8]
        hx, hy = polar(a, 11, 1, 0)
    else:
        a = 0.12 if dash else (0.5 + k * 0.7 if k else 0.18 - step * 0.12)
        hx, hy = (15, 5) if dash else (7 - step * 5 + k * 3, 12 + k * 4)
    lit = k < 0.6  # the blade goes out when the hand opens
    reach = 25 if 8 <= f <= 10 else 21
    base = polar(a, 5, hx, hy)
    if lit:
        p.limb(base, polar(a, reach, hx, hy), 2.3, 2.3, CYAN)
        p.oval(*polar(a, reach, hx, hy), 2.2, 2.2, CYAN)
        p.limb(base, polar(a, reach, hx, hy), 1.0, 1.0, WHITE, edge=False)
    p.limb(polar(a + math.pi, 3, hx, hy), polar(a, 6, hx, hy), 1.7, 1.7, STEEL)
    p.limb(polar(a, 3.4, hx, hy), polar(a, 4.8, hx, hy), 1.8, 1.8, DEEP, edge=False)
    arm(p, (0, 8.5), polar(a + math.pi, 1.4, hx, hy), SAND, FAIR, cuff=LEATHER)
    x = lean * 0.5
    p.oval(x - 0.5, 0, 6.4, 10.8, SAND)
    p.limb((x + 4, -6), (x - 3, 8), 1.5, 1.5, LEATHER, edge=False)  # a strap across the chest
    for side in (-1, 1):  # the cloak over each shoulder
        p.poly([(x + 3.5, side * 4), (x + 3, side * 10), (x - 3, side * 12.4), (x - 7, side * 8), (x - 5, side * 2)], TEAL)
    p.oval(x - 5.2, 0, 5.0, 7.2, TEAL)  # the hood, down
    p.oval(x - 4.2, 0, 3.0, 5.0, ramp("10485e", "1c8c9c", "0c3448"), edge=False)
    head(p, 1.6 + lean, FAIR, BROWN)
    p.poly([(lean - 3, -4.6), (lean - 9, -2.2), (lean - 8, 0.4), (lean - 10, 2.6), (lean - 3, 4.6)], BROWN)
    p.limb((lean + 3, -2.6), (lean - 3.5, -1.2), 0.8, 0.6, ramp("a86c40", "d09860", "6e4028"), edge=False)
    if f == 11:
        struck(p)


def aster(p, f):
    """A star scholar: silver hair in a knot, dark skin, a long cream robe, a staff with a ringed star."""
    k = falling(f)
    sprawl(p, k)
    walk, step = gait(f)
    dash = f == 16
    sway = step * 2.0 + (0.7 if f == 1 else 0)
    legs(p, step * 0.8, k, dash, INDIGO, LEATHER, 3.8, 2.9)
    hem = 26 if dash else 16 + (2 if walk else 0) + k * 5
    wide = (6 if dash else 10.5) + k * 3
    for grow, r in ((1.5, GOLD), (0.0, CREAM)):  # the robe
        p.poly([(3, -7), (-5, -wide * 0.86 - grow * 0.6)] + [(-hem - grow + abs(i - 2) ** 2 * 1.5, (i - 2) / 2 * (wide * 1.2 + grow * 0.6) + sway) for i in range(5)] + [(-5, wide * 0.86 + grow * 0.6), (3, 7)], r)
    for side in (-1, 1):
        p.limb((-3, side * 2.6), (-hem + 2, side * 3.6 + sway), 1.3, 1.6, INDIGO, edge=False)
    lean = 4.0 if dash else (1.0 if walk else 0.0) + k * 4
    thrust = {8: -3, 9: 6, 10: 3}.get(f, 0)
    left = (13, -8) if dash or f in (9, 10) else (7 + step * 4 + k * 5, -10.5 - k * 4)
    x = thrust - step * 2.5 + (3 if dash else 0)
    y = 12 + k * 5
    p.limb((-13 + x, y + 1), (18 + x, y - 1.5), 1.3, 1.3, LEATHER)
    star = (22 + x, y - 1.8)
    size = {9: 1.45, 10: 1.2}.get(f, 1.0)
    p.oval(*star, 5.8 * size, 5.8 * size, GOLD)
    p.oval(*star, 4.5 * size, 4.5 * size, DEEP, edge=False)
    for i in range(4):
        a = i * math.pi / 2 + (0.4 if f == 1 else 0) + (0.78 if f == 10 else 0)
        p.poly([polar(a, 5.0 * size, *star), polar(a + 0.78, 1.8 * size, *star), polar(a - 0.78, 1.8 * size, *star)], WHITE if f == 9 else CYAN, edge=False)
    arm(p, (0, -7.5), left, CREAM, DARK, 3.4, GOLD)
    arm(p, (0, 7.5), (6 + x, y - 0.6), CREAM, DARK, 3.4, GOLD)
    c = lean * 0.5
    p.oval(c - 0.5, 0, 6.0, 9.6, CREAM)
    for side in (-1, 1):
        p.poly([(c + 5, side * 1.6), (c + 3, side * 5.6), (c - 5, side * 6.2), (c - 6, side * 1.6)], INDIGO)  # the stole
        p.oval(c + 0.5, side * 8.6, 1.4, 1.4, GOLD, edge=False)
    head(p, 1.4 + lean, DARK, SILVER)
    p.limb((lean + 5.8, -3.6), (lean + 5.8, 3.6), 0.7, 0.7, GOLD, edge=False)  # a circlet
    p.limb((lean - 7, 0), (lean - 14 - (5 if dash else 0), sway * 1.4), 2.0, 0.7, SILVER)
    p.oval(lean - 5.4, 0, 3.7, 3.7, SILVER)
    p.limb((lean - 7.4, -2), (lean - 7.4, 2), 0.8, 0.8, GOLD, edge=False)
    if dash:  # starlight left behind
        for sx, sy in ((-27, -9), (-22, 10), (-31, 4), (-16, -13)):
            p.poly([(sx + 5, sy), (sx, sy - 1.7), (sx - 5, sy), (sx, sy + 1.7)], CYAN if sy > 0 else GOLD, edge=False)
    if f == 11:
        struck(p)


def brann(p, f):
    """A foundry sapper: broad, cropped red hair and beard, one plated shoulder, one bare arm, a powered hammer."""
    k = falling(f)
    sprawl(p, k)
    walk, step = gait(f)
    dash = f == 16
    lean = 5.0 if dash else (1.2 if walk else 0.0) + k * 4
    legs(p, step * 0.8, k, dash, LEATHER, GUN, 6.0, 4.4)
    c = lean * 0.4
    left = (12, -13) if dash else (8 + step * 4 + k * 6, -14.5 - k * 5)
    arm(p, (c, -11.5), left, TAN, TAN, 4.4, LEATHER)
    a, gx, gy, reach = 0.1, 7 - step * 4, 15, 14
    if 8 <= f <= 10:
        a, gx, gy, reach = ((2.5, -2, 14, 13), (0.75, 9, 11, 14), (-0.05, 13, 5, 13))[f - 8]
    elif dash:
        a, gx, gy, reach = 2.7, 0, 17, 13
    elif k:
        a, gx, gy, reach = 0.5 - k * 0.9, 9 + k * 4, 16 + k * 5, 12
    top = polar(a, reach, gx, gy)
    n = (-math.sin(a), math.cos(a))
    co, si = math.cos(a), math.sin(a)
    p.limb(polar(a + math.pi, 6, gx, gy), top, 1.5, 1.5, GUN)

    def block(half, deep, r, **kw):
        p.poly([(top[0] + n[0] * half * u + co * deep * v, top[1] + n[1] * half * u + si * deep * v) for u, v in ((1, -1), (1, 1), (-1, 1), (-1, -1))], r, flat=True, **kw)

    block(7.4, 3.6, PLATE)
    block(2.4, 3.4, HOT if k < 0.7 else DEEP, edge=False)
    p.limb((top[0] + n[0] * 6.4 - co * 2, top[1] + n[1] * 6.4 - si * 2), (top[0] + n[0] * 6.4 + co * 2, top[1] + n[1] * 6.4 + si * 2), 0.7, 0.7, HOT, edge=False)
    arm(p, (c, 11.5), (gx, gy), LEATHER, TAN, 4.4, GUN)
    p.oval(c - 0.5, 0, 8.2, 12.8, LEATHER)
    p.poly([(c - 5, -6), (c - 12, -5), (c - 13, 0), (c - 12, 5), (c - 5, 6)], PLATE, flat=True)  # the power pack
    for i in (-2.6, 0, 2.6):
        p.limb((c - 11, i), (c - 7, i), 0.8, 0.8, HOT if k < 0.7 else DEEP, edge=False)
    p.oval(c, -10.6, 4.4, 4.0, TAN)  # sleeveless on this side
    p.limb((c + 5, -6.4), (c - 6, -5.4), 1.3, 1.3, GUN, edge=False)
    p.poly([(c + 6, 7), (c + 7, 13), (c + 2, 17), (c - 5, 17), (c - 8, 12), (c - 6, 7)], PLATE)  # the one plated shoulder
    p.limb((c - 5, 12.5), (c + 4, 12.5), 1.3, 1.3, RUST, edge=False)
    p.poly([(12.4 + lean, 0), (10.6 + lean, -3.4), (5 + lean, -5.4), (5 + lean, 5.4), (10.6 + lean, 3.4)], AUBURN)  # beard
    head(p, 2.0 + lean, TAN, AUBURN)
    p.limb((lean + 4.6, -2.6), (lean - 4, -2.6), 0.8, 0.8, ramp("6c2a1c", "943c20", "481a18"), edge=False)
    p.limb((lean + 4.6, 2.6), (lean - 4, 2.6), 0.8, 0.8, ramp("6c2a1c", "943c20", "481a18"), edge=False)
    if f == 11:
        struck(p)


def nyx(p, f):
    """A storm runner: slim flight suit, black hair in a long mint-tipped tail, shock bracers on bare hands."""
    k = falling(f)
    sprawl(p, k)
    walk, step = gait(f)
    dash = f == 16
    lean = 7.0 if dash else (3.0 if walk else 0.5) + k * 3
    wave = step * 3.4 + (1.2 if f == 1 else 0)
    legs(p, step * 1.15, k, dash, INK, STEEL, 3.8, 2.8)
    hands = []
    for side in (-1, 1):
        if 8 <= f <= 10:
            hand = ((3, side * 13), (15, side * 6.5), (13, side * 8.5))[f - 8]
        elif dash:
            hand = (-9, side * 11)
        else:
            hand = (6 - step * 7 * side + k * (12 if side > 0 else -5), side * (10.5 + k * 4))
        hands.append(hand)
        arm(p, (lean * 0.4, side * 6.4), hand, INK, FAIR, 2.6, STEEL)
        if k < 0.6:
            p.oval(hand[0] - 1.6, hand[1], 1.5, 1.5, CYAN, edge=False)
        if dash:
            p.limb(hand, (hand[0] - 10, hand[1] + side), 1.0, 0.3, CYAN, edge=False)
    if f in (9, 10):  # an arc between the palms
        (ax, ay), (bx, by) = hands
        last = (ax + 5, ay)
        for i in range(1, 6):
            nxt = (ax + 6 + (5 if i % 2 else -1), ay + (by - ay) * i / 5)
            p.limb(last, nxt, 1.1, 1.1, WHITE, edge=False)
            last = nxt
    c = lean * 0.4
    p.oval(c - 0.5, 0, 5.2, 8.2, INK)
    for side in (-1, 1):
        p.limb((c + 3, side * 5.6), (c - 4, side * 4.4), 1.2, 1.2, MINT, edge=False)
        p.oval(c, side * 7.6, 2.8, 2.6, STEEL)
    p.oval(lean * 0.7 - 1.6, 0, 6.0, 6.2, MINT)  # a short scarf
    head(p, 1.4 + lean, FAIR, BLACK)
    p.limb((lean + 3.6, -5.2), (lean + 3.6, 5.2), 1.3, 1.3, MINT, edge=False)  # goggles pushed up
    for side in (-1, 1):
        p.oval(lean + 4.0, side * 2.4, 1.6, 1.8, CYAN if k < 0.6 else DEEP, edge=False)
    tail = 29 if dash else (24 if walk else 19)
    mid = (lean - tail * 0.62, 1.5 + wave * 0.8 + k * 5)
    p.limb((lean - 6, 0), mid, 1.7, 2.5, BLACK)
    p.limb(mid, (lean - tail, -1 - wave * 0.6 + k * 7), 2.4, 0.6, BLACK)
    p.limb((mid[0] - 2, mid[1] - 0.8), (lean - tail, -1 - wave * 0.6 + k * 7), 1.0, 0.4, MINT, edge=False)
    p.limb((lean - 6.2, -2.2), (lean - 6.2, 2.2), 1.0, 1.0, MINT, edge=False)
    if f == 11:
        struck(p)
