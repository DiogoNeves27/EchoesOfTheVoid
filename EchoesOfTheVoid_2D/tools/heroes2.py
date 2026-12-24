"""The four who join later. Same frames as heroes.py: 0-1 idle, 2-7 walk, 8-10 strike, 11 hurt, 12-15 fall, 16 dash."""
import math

from heroes import (AUBURN, BLACK, BROWN, CREAM, DARK, FAIR, GOLD, LEATHER, PLATE, SILVER, TAN, WHITE, arm, falling, gait, head, legs, polar,
                    sprawl, struck)
from make_art import CYAN, DEEP, GUN, STEEL, ramp

ROYAL = ramp("3458a8", "6c94e8", "1c2e68")
IVORY = ramp("d8dce4", "ffffff", "8c94ac")
BLOND = ramp("dcb060", "ffe49c", "946a34")
SHADE = ramp("3c3454", "665a88", "1e1a30")
ROSE = ramp("c84c8c", "ff94c4", "702850")
ASHEN = ramp("dcd8e4", "ffffff", "9c94b0")
PLUM = ramp("6c3c94", "a470d0", "3c2058")
OCHRE = ramp("c88c3c", "f4c878", "7c5024")
EBONY = ramp("70462e", "a06c48", "442a22")
MOSSY = ramp("5c7444", "90ac68", "364828")
RUSTY = ramp("a06034", "d49458", "603620")
COPPER = ramp("c07040", "f0a468", "74402c")
PACK = ramp("5c6878", "94a4b4", "363e4e")
GLOWV = ramp("b080ff", "f0dcff", "6838b8")


def cassia(p, f):
    """A vanguard: blond braid, white plate over royal blue, a tall shield on the left arm and a short lance of light."""
    k = falling(f)
    sprawl(p, k)
    walk, step = gait(f)
    dash = f == 16
    sway = step * 1.8 + (0.6 if f == 1 else 0)
    legs(p, step * 0.85, k, dash, ROYAL, IVORY, 5.0, 3.8)
    lean = 5.0 if dash else (1.2 if walk else 0.0) + k * 4
    tail = 22 if dash else 13 + k * 4
    p.poly([(0, -9), (-tail, -8 + sway), (-tail - 2, 0 + sway), (-tail, 8 + sway), (0, 9)], ROYAL)  # a short cape
    p.limb((-3, 0), (-tail, sway), 1.0, 1.4, GOLD, edge=False)
    c = lean * 0.4
    bash = {8: -2, 9: 8, 10: 5}.get(f, 0)
    # the lance hand
    hx, hy = (5 + step * 4 + k * 3, 13 + k * 5)
    a = 0.05 + (k * 0.9)
    if 8 <= f <= 10:
        hx, a = {8: (1, 0.35), 9: (12, 0.0), 10: (9, -0.1)}[f]
        hy = 11
    elif dash:
        hx, hy, a = 8, 12, 0.0
    p.limb(polar(a + math.pi, 8, hx, hy), polar(a, 9, hx, hy), 1.5, 1.5, STEEL)
    if k < 0.6:
        p.limb(polar(a, 9, hx, hy), polar(a, 20, hx, hy), 2.0, 0.5, CYAN)
        p.limb(polar(a, 9, hx, hy), polar(a, 17, hx, hy), 0.8, 0.4, WHITE, edge=False)
    arm(p, (c, 9.5), (hx, hy), IVORY, FAIR, 3.8, GOLD)
    # the shield, seen edge on from above: a curved wall in front of the left side
    sx = 12 + bash + (5 if dash else 0) - step * 1.5 + k * 6
    sy = -5 if dash or f in (9, 10) else -9 - k * 6
    arm(p, (c, -9.5), (sx - 3, sy), IVORY, FAIR, 3.8, GOLD)
    curve = [(sx + 3.4 - (i - 3) ** 2 * 0.62, sy + (i - 3) * 4.4) for i in range(7)]
    p.poly(curve + [(x - 3.8, y) for x, y in reversed(curve)], IVORY)
    for i in range(1, 6):
        p.limb((curve[i][0] - 0.8, curve[i][1] - 1.4), (curve[i][0] - 0.8, curve[i][1] + 1.4), 0.9, 0.9, GOLD if i != 3 else CYAN, edge=False)
    p.oval(c - 0.5, 0, 7.0, 11.0, IVORY)
    p.limb((c + 4.6, 0), (c - 5, 0), 1.5, 1.5, ROYAL, edge=False)
    for side in (-1, 1):  # pauldrons
        p.oval(c, side * 10, 5.0, 4.6, IVORY)
        p.limb((c - 3, side * 11.6), (c + 3, side * 11.6), 0.9, 0.9, GOLD, edge=False)
    head(p, 1.8 + lean, FAIR, BLOND)
    p.limb((lean - 4, -4), (lean + 3, -5), 1.2, 1.0, GOLD, edge=False)
    p.limb((lean - 4, 4), (lean + 3, 5), 1.2, 1.0, GOLD, edge=False)
    p.limb((lean - 5, 0), (lean - 13, sway * 1.5), 2.2, 1.2, BLOND)
    p.oval(lean - 13, sway * 1.5, 1.6, 1.6, GOLD, edge=False)
    if f == 11:
        struck(p)


def sable(p, f):
    """A wraith: ash-white cropped hair, pale face, a torn violet-black mantle and two short rose blades held backwards."""
    k = falling(f)
    sprawl(p, k)
    walk, step = gait(f)
    dash = f == 16
    wave = step * 2.6 + (1.0 if f == 1 else 0)
    legs(p, step * 1.1, k, dash, BLACK, SHADE, 3.6, 2.7)
    lean = 8.0 if dash else (3.2 if walk else 1.0) + k * 3
    tail = 30 if dash else 19 + (3 if walk else 0) + k * 3
    wide = (5 if dash else 9) + k * 5
    hem = []
    for i in range(7):  # the mantle ends in rags
        hem.append((-tail + (0 if i % 2 else 6), (i - 3) / 3 * wide * 1.1 + wave * (0.4 + i % 2)))
    p.poly([(4, -7), (-4, -wide)] + hem + [(-4, wide), (4, 7)], SHADE)
    for i in (-1, 0, 1):
        p.limb((-2, i * 3), (-tail + 7, i * wide * 0.5 + wave), 0.6, 0.8, BLACK, edge=False)
    c = lean * 0.4
    for side in (-1, 1):
        if 8 <= f <= 10:
            hand, a = {8: ((-1, side * 14), side * 1.9), 9: ((12, side * 7), -side * 0.5), 10: ((11, side * 3), -side * 1.4)}[f]
        elif dash:
            hand, a = (-6, side * 11), math.pi - side * 0.2
        else:
            hand, a = (4 - step * 6 * side + k * 6, side * (11 + k * 5)), side * 2.5
        if k < 0.6:
            p.limb(polar(a, 3, *hand), polar(a, 15, *hand), 1.9, 0.5, ROSE)
            p.limb(polar(a, 4, *hand), polar(a, 12, *hand), 0.7, 0.3, WHITE, edge=False)
        p.limb(polar(a + math.pi, 2, *hand), polar(a, 3, *hand), 1.4, 1.4, STEEL)
        arm(p, (c, side * 6.6), hand, SHADE, ASHEN, 2.7, BLACK)
    p.oval(c - 0.5, 0, 5.4, 8.6, SHADE)
    for side in (-1, 1):
        p.poly([(c + 4, side * 2), (c + 3, side * 8), (c - 3, side * 10.4), (c - 7, side * 6), (c - 4, side)], BLACK)
        p.limb((c + 3, side * 7.6), (c - 3, side * 9.6), 0.7, 0.7, ROSE, edge=False)
    p.oval(lean * 0.6 - 3.0, 0, 5.0, 6.6, BLACK)  # a collar turned up
    head(p, 1.6 + lean, ASHEN, SILVER)
    for i in range(5):  # cropped, swept back
        y = (i - 2) * 2.4
        p.limb((lean + 1, y * 0.8), (lean - 7.6 - (i % 2) * 2, y), 1.5, 0.4, SILVER, edge=False)
    p.limb((lean + 6.4, -4.2), (lean + 6.4, 4.2), 1.1, 1.1, BLACK, edge=False)  # a band across the eyes
    for side in (-1, 1):
        p.oval(lean + 6.9, side * 2.2, 0.8, 0.9, ROSE if k < 0.6 else DEEP, edge=False)
    if f == 11:
        struck(p)


def orin(p, f):
    """An arcanist: an older man, bald and bearded, plum robe with ochre bands, an open book floating by one hand."""
    k = falling(f)
    sprawl(p, k)
    walk, step = gait(f)
    dash = f == 16
    sway = step * 1.6 + (0.7 if f == 1 else 0)
    legs(p, step * 0.7, k, dash, PLUM, LEATHER, 4.0, 3.0)
    hem = 25 if dash else 15 + (2 if walk else 0) + k * 5
    wide = (6.5 if dash else 11.5) + k * 3
    for grow, r in ((1.6, OCHRE), (0.0, PLUM)):
        p.poly([(3, -8), (-5, -wide * 0.9 - grow * 0.6)] + [(-hem - grow + (i - 2) ** 2 * 1.7, (i - 2) / 2 * (wide * 1.1 + grow * 0.6) + sway) for i in range(5)] + [(-5, wide * 0.9 + grow * 0.6), (3, 8)], r)
    p.limb((-4, 0), (-hem + 2, sway), 2.4, 2.8, OCHRE, edge=False)
    p.limb((-4, 0), (-hem + 3, sway), 0.7, 0.7, PLUM, edge=False)
    lean = 4.0 if dash else (0.8 if walk else 0.0) + k * 4
    c = lean * 0.4
    # the casting hand, a sign turning over the palm
    reach = {8: 8, 9: 15, 10: 13}.get(f, 9 - step * 3)
    hand = (reach + k * 4, 11.5 + k * 5 - (4 if f in (9, 10) else 0))
    arm(p, (c, 8.5), hand, PLUM, EBONY, 3.8, OCHRE)
    if k < 0.6:
        size = {8: 3.4, 9: 7.0, 10: 5.6}.get(f, 3.8)
        cx, cy = hand[0] + size + 1.5, hand[1]
        turn = f * 0.5
        pts = [polar(turn + i * math.tau / 3, size, cx, cy) for i in range(3)]
        for i in range(3):
            p.limb(pts[i], pts[(i + 1) % 3], 0.8, 0.8, GLOWV, edge=False)
        p.oval(cx, cy, 1.5, 1.5, WHITE, edge=False)
    # the book
    bx, by = (9 + step * 3 + k * 8, -12 - k * 7)
    arm(p, (c, -8.5), (bx - 5, by + 1.5), PLUM, EBONY, 3.8, OCHRE)
    for side in (-1, 1):
        p.poly([(bx - 5, by), (bx - 4, by + side * 6.4), (bx + 5, by + side * 6.4), (bx + 5, by)], LEATHER, flat=True)
        p.poly([(bx - 3.8, by + side * 0.6), (bx - 3.2, by + side * 5.2), (bx + 3.8, by + side * 5.2), (bx + 3.8, by + side * 0.6)], CREAM, flat=True, edge=False)
        for i in range(3):
            p.limb((bx - 2 + i * 2.2, by + side * 1.8), (bx - 2 + i * 2.2, by + side * 4.4), 0.45, 0.45, GLOWV if i == 1 and k < 0.6 else DEEP, edge=False)
    p.oval(c - 0.5, 0, 6.6, 10.2, PLUM)
    p.oval(c - 1.5, 0, 5.4, 7.8, OCHRE)  # a stiff collar
    p.oval(c - 1.0, 0, 4.4, 6.4, PLUM, edge=False)
    p.poly([(lean + 12.5, 0), (lean + 10, -2.8), (lean + 4, -4.6), (lean + 4, 4.6), (lean + 10, 2.8)], SILVER)  # beard
    for side in (-1, 1):
        p.oval(lean + 1.8, side * 5.8, 1.7, 1.4, EBONY)
    p.oval(lean + 1.6, 0, 7.4, 6.3, EBONY)  # a bare crown that catches the light
    p.oval(lean - 0.6, -1.8, 2.6, 1.8, ramp("a06c48", "d0a078", "70462e"), edge=False)
    p.limb((lean - 5.0, -3.6), (lean - 5.6, 3.6), 1.0, 1.0, SILVER, edge=False)
    p.poly([(lean + 5.6, 0), (lean + 4, -1.5), (lean + 2.4, 0), (lean + 4, 1.5)], GLOWV if k < 0.6 else DEEP, edge=False)
    if f == 11:
        struck(p)


def maren(p, f):
    """A reclaimer: copper hair under goggles, a patched green coat, a salvage pack with a lit coil and a mechanical left hand."""
    k = falling(f)
    sprawl(p, k)
    walk, step = gait(f)
    dash = f == 16
    legs(p, step, k, dash, LEATHER, GUN, 4.6, 3.4)
    lean = 5.0 if dash else (1.6 if walk else 0.2) + k * 4
    c = lean * 0.4
    sway = step * 1.4
    for side in (-1, 1):  # coat tails
        p.poly([(-2, side * 2), (-4, side * 9), (-14 - (8 if dash else 0), side * (9 + k * 3) + sway), (-15 - (8 if dash else 0), side * 3 + sway)], MOSSY)
        p.limb((-5, side * 8), (-13 - (7 if dash else 0), side * 8.4 + sway), 0.7, 0.7, RUSTY, edge=False)
    # the machine hand: a three-fingered claw
    if 8 <= f <= 10:
        hand = ((2, -14), (17, -6), (13, -8))[f - 8]
    elif dash:
        hand = (13, -10)
    else:
        hand = (7 + step * 5 + k * 5, -12.5 - k * 5)
    p.limb((c, -9), ((c + hand[0]) * 0.5 - 1, (hand[1] - 9) * 0.5 - 2.4), 3.6, 3.0, PLATE)
    p.limb(((c + hand[0]) * 0.5 - 1, (hand[1] - 9) * 0.5 - 2.4), hand, 2.6, 2.6, COPPER)
    p.oval(*hand, 3.2, 3.2, PLATE)
    spread = 0.75 if f != 9 else 0.4
    for i in (-1, 0, 1):
        p.limb(hand, polar(i * spread, 6.4, *hand), 1.4, 0.7, PLATE)
    p.oval(*hand, 1.4, 1.4, CYAN if k < 0.6 else DEEP, edge=False)
    # the other hand holds a stubby cutter
    other = (6 - step * 5 + k * 3 + (4 if dash else 0), 12 + k * 5)
    p.limb(other, (other[0] + 8, other[1] - 0.6), 1.9, 1.4, GUN)
    if k < 0.6:
        p.limb((other[0] + 8, other[1] - 0.6), (other[0] + (13 if f in (8, 9, 10) else 10.6), other[1] - 0.8), 1.3, 0.5, GOLD, edge=False)
    arm(p, (c, 9), other, MOSSY, TAN, 3.6, LEATHER)
    p.oval(c - 0.5, 0, 7.0, 10.6, MOSSY)
    p.poly([(c + 5, 3), (c + 3, 8), (c - 1, 8), (c, 3)], RUSTY, edge=False)  # a patch
    p.poly([(c - 4, -7.4), (c - 13, -7), (c - 15, -3), (c - 15, 3), (c - 13, 7), (c - 4, 7.4)], PACK, flat=True)  # the pack
    p.oval(c - 9.4, 0, 4.0, 4.0, GUN)
    p.oval(c - 9.4, 0, 2.5, 2.5, CYAN if k < 0.6 else DEEP, edge=False)
    for side in (-1, 1):
        p.limb((c - 13, side * 4.6), (c - 6, side * 4.6), 0.9, 0.9, GOLD, edge=False)
    p.limb((c - 13, 6.5), (c - 21 - (3 if dash else 0), 10 + sway), 0.6, 0.4, STEEL)  # an aerial
    head(p, 1.8 + lean, TAN, AUBURN)
    for side in (-1, 1):  # two bunches
        p.oval(lean - 4.4, side * 6.0, 3.0, 2.8, AUBURN)
        p.limb((lean - 5.6, side * 7), (lean - 10, side * 9.4 + sway), 1.8, 0.6, AUBURN)
    p.limb((lean + 1.8, -6), (lean + 1.8, 6), 1.5, 1.5, LEATHER, edge=False)
    for side in (-1, 1):
        p.oval(lean + 2.6, side * 2.8, 2.4, 2.4, GOLD)
        p.oval(lean + 2.8, side * 2.8, 1.4, 1.4, CYAN if k < 0.6 else DEEP, edge=False)
    if f == 11:
        struck(p)
