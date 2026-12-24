"""The eight who join from the far worlds, drawn like the others: people from straight above, seventeen frames."""
import math

from heroes import (AUBURN, BLACK, BROWN, CREAM, DARK, FAIR, GOLD, HOT, LEATHER, NAVY, PLATE, SILVER, TAN, TEAL, WHITE, arm, falling, gait, head, legs, polar, sprawl, struck)
from make_art import CYAN, DEEP, GUN, STEEL, ramp

CORAL = ramp("e0587c", "ff9cb4", "8c2c50")
SEA = ramp("2890a0", "84e0dc", "145060")
EBONY = ramp("70462e", "a06c48", "442a22")
OLIVE = ramp("b08058", "dcac80", "744c38")
RAVEN = ramp("241e30", "4c4464", "141020")
ROCK = ramp("8c7c6c", "c8b8a0", "544840")
CLAY = ramp("a85c38", "dc9060", "6c3424")
HONEY = ramp("eca428", "ffe07c", "a06414")
WAX = ramp("f0d8a0", "fff8dc", "b4905c")
STORM = ramp("3c5c84", "7ca4d0", "20344c")
SKY = ramp("70c8ff", "d8f4ff", "3078b4")
BONE = ramp("dcd0b4", "fffae4", "988870")
MOSS = ramp("5c8440", "a4cc68", "344c28")
WINE = ramp("7c2c48", "b85070", "481828")
BRASS = ramp("c49448", "f4d890", "7c5424")
MIRROR = ramp("a8d8e8", "ffffff", "5c90ac")
GREY = ramp("5c6880", "98a8c0", "343c50")
NIGHT = ramp("302850", "5c4c90", "1c1634")
SUN = ramp("ffc04c", "fff0a8", "c07820")


def pose(f):
    k = falling(f)
    walk, step = gait(f)
    dash = f == 16
    return k, walk, step, dash, (5.0 if dash else (1.4 if walk else 0.0) + k * 4)


def hand_at(f, side, step, k, dash, out=11.5, fore=7):
    """Where a hand is when it only swings along."""
    return (-5, side * out) if dash else (fore - 1 - side * step * 5 + k * 4, side * (out + k * 5))


def ilka(p, f):
    """A dancer: a black plait that swings, bare arms, a coral sash with long tails, a sea-blue whip in the right hand."""
    k, walk, step, dash, lean = pose(f)
    sprawl(p, k)
    sway = step * 3.0 + (1.2 if f == 1 else 0)
    legs(p, step * 1.1, k, dash, SEA, CORAL, 3.6, 2.7)
    long = 25 if dash else 17 + k * 4
    for side in (-1, 1):  # the ends of the sash
        p.poly([(-2, side * 2), (-3, side * 6), (-long, side * 8 - sway), (-long + 5, side * 4 - sway)], CORAL)
        p.limb((-4, side * 4), (-long + 4, side * 6 - sway), 0.6, 0.6, GOLD, edge=False)
    c = lean * 0.4
    arm(p, (c, -7), (-6, -14) if 8 <= f <= 10 else hand_at(f, -1, step, k, dash), OLIVE, OLIVE, 2.5, GOLD)
    hand, a = (hand_at(f, 1, step, k, dash), 0.5 + step * 0.2)
    if 8 <= f <= 10:
        hand, a = (((0, 14), 2.3), ((13, 9), 0.1), ((11, 3), -0.9))[f - 8]
    if k < 0.6:
        pts = [polar(a + math.sin(i * 0.9 + f) * 0.35 * i / 6, 3 + i * (3.2 if f == 9 else 2.2), *hand) for i in range(8)]
        for i in range(7):
            p.limb(pts[i], pts[i + 1], 1.5 - i * 0.14, 1.4 - i * 0.14, CYAN, edge=i < 5)
        p.oval(*pts[-1], 1.3, 1.3, WHITE, edge=False)
    p.limb(polar(a + math.pi, 2, *hand), polar(a, 4, *hand), 1.6, 1.4, GOLD)
    arm(p, (c, 7), hand, OLIVE, OLIVE, 2.5, GOLD)
    p.oval(c - 0.5, 0, 5.4, 8.4, SEA)
    p.limb((c + 3, -7), (c - 4, 7), 1.4, 1.4, CORAL, edge=False)
    p.limb((lean - 5, 0), (lean - 12, sway), 2.5, 2.1, RAVEN)
    p.limb((lean - 12, sway), (lean - 19, sway * 2.2), 2.1, 1.0, RAVEN)
    p.oval(lean - 19, sway * 2.2, 1.7, 1.7, GOLD, edge=False)
    head(p, 1.6 + lean, OLIVE, RAVEN)
    p.limb((lean + 2.6, -5), (lean + 2.6, 5), 0.9, 0.9, CORAL, edge=False)
    if f == 11:
        struck(p)


def dorn(p, f):
    """A quarryman the size of a door: slabs of stone strapped to the shoulders, a bald dark head, an anvil on a chain."""
    k, walk, step, dash, lean = pose(f)
    sprawl(p, k)
    legs(p, step * 0.8, k, dash, LEATHER, ROCK, 6.0, 4.6)
    c = lean * 0.4
    p.poly([(-2, -10), (-13 - k * 3, -8 + step), (-14 - k * 3, 8 + step), (-2, 10)], CLAY)  # a leather apron, from behind
    left = {8: (2, -17), 9: (14, -9), 10: (12, -7)}.get(f, hand_at(f, -1, step, k, dash, 15, 8))
    right = {8: (-3, 17), 9: (16, 7), 10: (14, 3)}.get(f, hand_at(f, 1, step, k, dash, 15, 8))
    far = {8: (-14, 20), 9: (28, 2), 10: (24, -9)}.get(f, (right[0] + 6, right[1] + 5))
    for i in range(1, 4):
        p.oval(right[0] + (far[0] - right[0]) * i / 4, right[1] + (far[1] - right[1]) * i / 4, 1.5, 1.5, STEEL)
    p.poly([(far[0] - 5, far[1] - 5), (far[0] + 5, far[1] - 4), (far[0] + 5, far[1] + 4), (far[0] - 5, far[1] + 5), (far[0] - 3, far[1])], GUN)
    p.limb((far[0] - 2, far[1] - 2), (far[0] + 3, far[1] - 2), 0.8, 0.8, STEEL, edge=False)
    arm(p, (c, -11), left, DARK, DARK, 4.6, LEATHER)
    arm(p, (c, 11), right, DARK, DARK, 4.6, LEATHER)
    p.oval(c - 0.5, 0, 8.4, 13, CLAY)
    p.limb((c + 5, -8), (c - 5, 8), 1.7, 1.7, LEATHER, edge=False)
    p.limb((c + 5, 8), (c - 5, -8), 1.7, 1.7, LEATHER, edge=False)
    for side in (-1, 1):  # slabs of the quarry he came from
        p.poly([(c + 6, side * 8), (c + 4, side * 16), (c - 5, side * 17), (c - 8, side * 11), (c - 3, side * 7)], ROCK)
        p.limb((c + 2, side * 10), (c - 4, side * 14), 0.6, 0.6, DEEP, edge=False)
        p.oval(c - 1, side * 12, 1.1, 1.1, GOLD, edge=False)
    head(p, 2.2 + lean, DARK, DARK)
    p.oval(lean - 1, -2, 2.6, 1.8, ramp("cc9468", "e8b890", "9c6444"), edge=False)
    p.poly([(lean + 11.5, 0), (lean + 8, -4), (lean + 5, -4.4), (lean + 5, 4.4), (lean + 8, 4)], RAVEN)
    if f == 11:
        struck(p)


def vesna(p, f):
    """A hive keeper: a wide straw hat with a veil, a wax-cream coat with honey bands, a smoker in one hand, bees about her."""
    k, walk, step, dash, lean = pose(f)
    sprawl(p, k)
    sway = step * 1.6
    legs(p, step * 0.9, k, dash, WAX, LEATHER, 4.0, 3.0)
    hem = 22 if dash else 14 + k * 4
    p.poly([(3, -8), (-5, -10), (-hem, -9.5 + sway), (-hem - 2, sway), (-hem, 9.5 + sway), (-5, 10), (3, 8)], WAX)
    for x in (0.45, 0.75):
        p.limb((-hem * x, -9.6 + sway * x), (-hem * x, 9.6 + sway * x), 1.2, 1.2, HONEY, edge=False)
    c = lean * 0.4
    arm(p, (c, -8), hand_at(f, -1, step, k, dash) if not 8 <= f <= 10 else (13, -7), WAX, FAIR, 3.2, HONEY)
    hand = {8: (3, 13), 9: (14, 7), 10: (13, 6)}.get(f, hand_at(f, 1, step, k, dash))
    p.limb(hand, (hand[0] + 6, hand[1]), 2.8, 2.4, STEEL)
    p.limb((hand[0] + 6, hand[1]), (hand[0] + 10, hand[1] - 1), 1.8, 0.8, GUN)
    if k < 0.6:
        p.oval(hand[0] + 5, hand[1], 1.2, 1.2, HOT, edge=False)
    arm(p, (c, 8), hand, WAX, FAIR, 3.2, HONEY)
    p.oval(c - 0.5, 0, 6.2, 10, WAX)
    head(p, 1.8 + lean, FAIR, AUBURN)
    p.oval(lean + 0.6, 0, 10.6, 10.6, HONEY, n=24)  # the hat
    p.oval(lean + 0.6, 0, 8.4, 8.4, ramp("ffd468", "fff0b0", "d08c24"), n=20, edge=False)
    p.oval(lean, 0, 5.4, 5.4, HONEY)
    p.limb((lean - 4.6, -3), (lean - 4.6, 3), 1.0, 1.0, CLAY, edge=False)
    if k < 0.6:
        for i in range(3):
            x, y = polar(i * 2.1 + f * 0.55, 16 + i, lean, 0)
            p.oval(x, y, 1.7, 1.4, HONEY)
            p.dot(x - 0.8, y, (20, 16, 24, 255))
    if f == 11:
        struck(p)


def ruun(p, f):
    """A storm gunner: a slate long coat with a split tail, a white crest of hair, goggles, a rail rifle as long as they are tall."""
    k, walk, step, dash, lean = pose(f)
    sprawl(p, k)
    sway = step * 1.8
    legs(p, step, k, dash, GUN, STORM, 4.2, 3.1)
    tail = 25 if dash else 17 + k * 4
    for side in (-1, 1):
        p.poly([(1, side), (-3, side * 9), (-tail, side * 10 + sway), (-tail + 3, side * 2 + sway)], STORM)
        p.limb((-3, side * 8), (-tail + 1, side * 9 + sway), 0.6, 0.6, SKY, edge=False)
    c = lean * 0.4
    kick = {9: -4, 10: -2}.get(f, 0)
    a = 0.0 if 8 <= f <= 10 or dash else (0.28 + k * 0.9 - step * 0.05)
    grip = (4 + kick + lean * 0.4, 6)
    p.limb(polar(a + math.pi, 9, *grip), polar(a, 6, *grip), 2.5, 2.3, GUN)
    for s in (-1.5, 1.5):  # two rails with light between them
        x, y = polar(a + math.pi / 2, s, *grip)
        p.limb(polar(a, 5, x, y), polar(a, 26, x, y), 1.0, 0.9, STEEL)
    if k < 0.6:
        p.limb(polar(a, 7, *grip), polar(a, 27 if f == 9 else 24, *grip), 0.9, 1.6 if f == 9 else 0.7, SKY, edge=False)
    if f == 9:
        p.oval(*polar(a, 28, *grip), 3, 3, WHITE, edge=False)
    arm(p, (c, 8), polar(a, 1, *grip), STORM, EBONY, 3.2, SKY)
    arm(p, (c, -8), polar(a, 14, grip[0], grip[1] - 1), STORM, EBONY, 3.2, SKY)
    p.oval(c - 0.5, 0, 6.2, 10, STORM)
    for side in (-1, 1):
        p.poly([(c + 3, side * 6), (c + 1, side * 11.6), (c - 5, side * 10), (c - 4, side * 5)], GUN)
    p.oval(lean * 0.6 - 3.4, 0, 4.6, 6.8, SKY)  # a scarf
    head(p, 1.8 + lean, EBONY, EBONY)
    for i in range(5):  # the crest
        p.poly([(lean + 5 - i * 3, -1.8), (lean + 5 - i * 3, 1.8), (lean - 0.5 - i * 3, 0)], SILVER, edge=i == 4)
    p.limb((lean + 5.2, -5), (lean + 5.2, 5), 1.3, 1.3, GUN, edge=False)
    for side in (-1, 1):
        p.oval(lean + 6, side * 2.7, 1.7, 1.7, SKY)
    if f == 11:
        struck(p)


def thessaly(p, f):
    """A gardener of bones: a moss-green shawl, a crown of small ribs and buds over grey hair, a sickle, a basket of seeds."""
    k, walk, step, dash, lean = pose(f)
    sprawl(p, k)
    sway = step * 1.6 + (0.6 if f == 1 else 0)
    legs(p, step * 0.85, k, dash, WINE, LEATHER, 4.0, 3.0)
    hem = 23 if dash else 15 + k * 4
    p.poly([(2, -8), (-5, -11)] + [(-hem + abs(i - 2) * 2 - (i % 2) * 2.5, (i - 2) * 5.4 + sway) for i in range(5)] + [(-5, 11), (2, 8)], MOSS)
    for i in range(3):
        x, y = -hem * 0.62, (i - 1) * 6 + sway * 0.6
        p.oval(x, y, 1.7, 1.7, CORAL, edge=False)
        p.dot(x, y, (255, 250, 220, 255))
    c = lean * 0.4
    left = hand_at(f, -1, step, k, dash)
    p.oval(left[0] + 1, left[1] - 1, 5, 4.4, BROWN)
    p.oval(left[0] + 1, left[1] - 1, 3.4, 2.9, BONE, edge=False)
    arm(p, (c, -8), left, MOSS, TAN, 3.2, BONE)
    hand, a = hand_at(f, 1, step, k, dash), 0.4
    if 8 <= f <= 10:
        hand, a = (((1, 15), 1.5), ((13, 8), 0.0), ((11, 2), -1.1))[f - 8]
    if k < 0.6:  # a sickle of bone
        x, y = polar(a, 8, *hand)
        for i in range(7):
            u, v = a - 1.5 + i * 0.42, a - 1.5 + (i + 1) * 0.42
            p.limb(polar(u, 7, x, y), polar(v, 7, x, y), 1.9 - i * 0.18, 1.7 - i * 0.18, BONE)
    p.limb(polar(a + math.pi, 3, *hand), polar(a, 4, *hand), 1.5, 1.5, BROWN)
    arm(p, (c, 8), hand, MOSS, TAN, 3.2, BONE)
    p.oval(c - 0.5, 0, 6.4, 10.2, MOSS)
    p.limb((c + 4, -5), (c + 4, 5), 1.0, 1.0, WINE, edge=False)
    head(p, 1.8 + lean, TAN, SILVER)
    p.oval(lean - 5.8, 0, 3.6, 3.8, SILVER)
    for i in range(7):  # the crown
        x, y = polar(math.pi / 2 + i * math.pi / 6, 6.2, lean, 0)
        u, v = polar(math.pi / 2 + i * math.pi / 6, 10, lean, 0)
        p.limb((x, y), (u, v), 1.1, 0.5, BONE)
    for y in (-5.4, 5.4):
        p.oval(lean + 1.4, y, 1.8, 1.8, CORAL)
    if f == 11:
        struck(p)


def corvin(p, f):
    """A clockmaker: a wine tailcoat, a tall hat with a dial on its crown, a great brass key on his back that turns."""
    k, walk, step, dash, lean = pose(f)
    sprawl(p, k)
    sway = step * 1.4
    legs(p, step, k, dash, BLACK, BLACK, 3.8, 2.8)
    tail = 22 if dash else 15 + k * 4
    for side in (-1, 1):
        p.poly([(0, side), (-3, side * 8), (-tail, side * 6.4 + sway), (-tail - 2, side * 2.4 + sway)], WINE)
        p.limb((-3, side * 7), (-tail + 1, side * 5.6 + sway), 0.6, 0.6, BRASS, edge=False)
    c = lean * 0.4
    left = (12, -8) if 8 <= f <= 10 else hand_at(f, -1, step, k, dash)
    arm(p, (c, -7.5), left, WINE, FAIR, 3.0, CREAM)
    p.oval(left[0] + 3, left[1], 3.2, 3.2, BRASS)  # a watch
    p.oval(left[0] + 3, left[1], 2.0, 2.0, CREAM, edge=False)
    hand, a = hand_at(f, 1, step, k, dash), 0.25
    if 8 <= f <= 10:
        hand, a = (((1, 13), 0.9), ((13, 7), 0.0), ((10, 5), -0.5))[f - 8]
    p.limb(polar(a + math.pi, 5, *hand), polar(a, 14, *hand), 1.2, 1.0, BLACK)  # a cane with a cog
    p.oval(*polar(a, 14, *hand), 3.0, 3.0, BRASS)
    p.oval(*polar(a, 14, *hand), 1.2, 1.2, CYAN if k < 0.6 else DEEP, edge=False)
    arm(p, (c, 7.5), hand, WINE, FAIR, 3.0, CREAM)
    p.oval(c - 0.5, 0, 5.8, 9.2, WINE)
    p.limb((c - 5, 0), (c - 10, 0), 1.3, 1.3, BRASS)
    turn = f * 0.5
    for s in (0, math.pi):
        x, y = c - 11, 0
        u, v = polar(turn + s, 4.4, x, y)
        p.oval(u, v, 2.8, 2.8, BRASS)
        p.oval(u, v, 1.1, 1.1, DEEP, edge=False)
    head(p, 1.8 + lean, FAIR, GREY)
    p.oval(lean + 0.8, 0, 9.0, 9.0, BLACK, n=22)
    p.oval(lean + 0.4, 0, 6.2, 6.2, BLACK)
    p.oval(lean + 0.4, 0, 5.0, 5.0, CREAM, edge=False)
    p.limb((lean + 0.4, 0), polar(f * 0.7, 3.8, lean + 0.4, 0), 0.6, 0.5, DEEP, edge=False)
    p.limb((lean + 0.4, 0), polar(-1.2, 2.6, lean + 0.4, 0), 0.7, 0.6, WINE, edge=False)
    if f == 11:
        struck(p)


def lior(p, f):
    """A thief of mirrors: a grey hood and half-cape set with shards of glass, one hand bright, one dark."""
    k, walk, step, dash, lean = pose(f)
    sprawl(p, k)
    wave = step * 2.4 + (0.8 if f == 1 else 0)
    legs(p, step * 1.1, k, dash, NAVY, BLACK, 3.6, 2.7)
    tail = 26 if dash else 16 + k * 4
    p.poly([(3, -7), (-4, -10), (-tail, -7 + wave), (-tail + 5, -1 + wave), (-tail - 2, 4 + wave), (-6, 7), (3, 6)], GREY)
    for i, (x, y) in enumerate(((-7, -6), (-11, -1), (-13, -6), (-8, 3), (-15, 2))):  # shards sewn in
        y += wave * -x / 18
        p.poly([(x + 2.6, y), (x, y - 1.7), (x - 2.4, y + 0.4), (x + 0.2, y + 1.9)], MIRROR if (i + f) % 3 else WHITE, edge=False)
    c = lean * 0.4
    for side, skin in ((-1, MIRROR), (1, OLIVE)):
        hand, a = hand_at(f, side, step, k, dash), side * 0.5
        if 8 <= f <= 10:
            hand, a = (((-2, side * 13), side * 1.2), ((13, side * 7), 0.0), ((12, side * 3), -side * 0.8))[f - 8]
        if k < 0.6:  # a sliver of glass in each hand
            tip = polar(a, 14, *hand)
            p.poly([tip, polar(a + 0.24, 6, *hand), polar(a, 2, *hand), polar(a - 0.24, 6, *hand)], MIRROR)
            p.limb(polar(a, 4, *hand), polar(a, 11, *hand), 0.5, 0.4, WHITE, edge=False)
        arm(p, (c, side * 6.6), hand, NAVY, skin, 2.7, GREY)
    p.oval(c - 0.5, 0, 5.4, 8.6, NAVY)
    p.poly([(c + 4, -2), (c + 3, -9), (c - 4, -11), (c - 7, -5), (c - 3, 0)], GREY)
    head(p, 1.6 + lean, OLIVE, GREY)
    p.poly([(lean + 5, -5.4), (lean + 7, 0), (lean + 5, 5.4), (lean - 5, 6.8), (lean - 11, 1), (lean - 5, -6.8)], GREY)  # the hood
    p.oval(lean + 5, 0, 3.0, 3.8, DEEP, edge=False)
    p.poly([(lean + 7.4, -3.4), (lean + 8, 0), (lean + 5.4, 0), (lean + 5.4, -3.6)], MIRROR, edge=False)  # half a mask
    p.oval(lean + 6.6, 2, 0.8, 0.8, WHITE, edge=False)
    if f == 11:
        struck(p)


def solenne(p, f):
    """A priest of eclipses: robe half night, half dawn, a black disc rimmed with fire standing behind the head, a hand bell."""
    k, walk, step, dash, lean = pose(f)
    sprawl(p, k)
    sway = step * 1.5 + (0.6 if f == 1 else 0)
    legs(p, step * 0.7, k, dash, NIGHT, GOLD, 4.0, 3.0)
    hem = 25 if dash else 16 + k * 4
    p.poly([(3, 0), (2, -8), (-5, -11), (-hem, -11 + sway), (-hem - 2, sway)], NIGHT)
    p.poly([(3, 0), (2, 8), (-5, 11), (-hem, 11 + sway), (-hem - 2, sway)], CREAM)
    p.limb((-3, 0), (-hem, sway), 1.1, 1.3, GOLD, edge=False)
    for x, y in ((-8, -6), (-13, -4), (-11, -9)):
        p.dot(x, y + sway * 0.5, (220, 210, 255, 255))
    c = lean * 0.4
    arm(p, (c, -8), {8: (3, -13), 9: (13, -8), 10: (12, -7)}.get(f, hand_at(f, -1, step, k, dash)), NIGHT, DARK, 3.4, GOLD)
    hand = {8: (0, 14), 9: (14, 6), 10: (13, 3)}.get(f, hand_at(f, 1, step, k, dash))
    p.limb(hand, (hand[0] + 4, hand[1]), 1.2, 1.2, BROWN)
    p.poly([(hand[0] + 4, hand[1] - 1.6), (hand[0] + 10, hand[1] - 4.4), (hand[0] + 10, hand[1] + 4.4), (hand[0] + 4, hand[1] + 1.6)], GOLD)
    p.oval(hand[0] + 10.6, hand[1] + (1.5 if f == 9 else 0), 1.4, 1.4, SUN, edge=False)
    arm(p, (c, 8), hand, CREAM, DARK, 3.4, GOLD)
    p.oval(c - 0.5, -3.4, 6.2, 6.8, NIGHT)
    p.oval(c - 0.5, 3.4, 6.2, 6.8, CREAM)
    p.limb((c + 5, 0), (c - 6, 0), 1.2, 1.2, GOLD, edge=False)
    if k < 0.6:
        for i in range(10):
            a = i * math.tau / 10 + f * 0.1
            p.poly([polar(a, 13.2 if i % 2 else 11.6, lean - 6, 0), polar(a + 0.24, 8, lean - 6, 0), polar(a - 0.24, 8, lean - 6, 0)], SUN, edge=False)
    p.oval(lean - 6, 0, 9, 9, SUN if k < 0.6 else GOLD, n=22)
    p.oval(lean - 6, 0, 7.2, 7.2, RAVEN, n=20, edge=False)
    head(p, 1.8 + lean, DARK, RAVEN)
    p.limb((lean + 3.4, -4.6), (lean + 3.4, 4.6), 0.9, 0.9, GOLD, edge=False)
    p.oval(lean + 4.4, 0, 1.3, 1.3, SUN, edge=False)
    if f == 11:
        struck(p)


ALL = (ilka, dorn, vesna, ruun, thessaly, corvin, lior, solenne)
