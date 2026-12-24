"""Every creature and boss, seen from straight above. Foes: 0-3 walk, 4-5 wind-up, 6 attack, 7 hurt, 8-11 death.
Bosses: 0-3 walk, 4-5 wind-up, 6 cast, 7 hurt."""
import math
import random

from make_art import AMBER, BONE, BRONZE, CHITIN, CYAN, DEEP, GLOW, GUN, LEG, STONE, VOID, ramp, rgb

WHITE = (rgb("d8fbff"), rgb("ffffff"), rgb("ffffff"))
HOTTEST = (rgb("ffe9b0"), rgb("fff7e0"), rgb("ffffff"))
BLACK = ramp("0c0a16", "14101f", "06050c")
ASH = ramp("b4a48c", "e8dcc0", "786a60")
ICE = ramp("70b8e4", "c8f0ff", "3a74a8")
FROST = ramp("c4dcea", "ffffff", "7c9cb8")
COLD = ramp("35618c", "6aa8d4", "1c3654")
GLACIER = ramp("3a78aa", "8ccfee", "1c4066")
FUR = ramp("dce6ee", "ffffff", "8ea4bc")
IRON = ramp("5c5460", "8e8490", "342e3c")
BRASS = ramp("c08a3c", "f4cc74", "704a28")
SLAG = ramp("8c4c34", "c47c50", "502a24")
MOLTEN = ramp("f08a28", "ffd878", "a8401c")
CAP = ramp("a03c78", "dc74ac", "54204c")
BARK = ramp("7a5a40", "ac8460", "48321f")
LEAF = ramp("4c8c3c", "a0d060", "285030")
PETAL = ramp("8c3470", "cc6298", "481c44")
SPORE = ramp("b4dc50", "ecff98", "6c8c28")
NIGHT = ramp("5a54a8", "8c86dc", "343070")
STAR = ramp("c0b0ff", "f4eeff", "7664c8")
ROSE = ramp("f0609c", "ffb8d4", "982c60")
TIDE = ramp("3c9cc8", "8ce4f4", "205c8c")


def bar(p, x0, y0, x1, y1, r, **k):
    p.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], r, flat=True, **k)


def on(a, d, x=0.0, y=0.0):
    return x + math.cos(a) * d, y + math.sin(a) * d


def step_of(f):
    return (0, 1, 0, -1)[f % 4] if f < 4 else 0


def swell(f):
    return {4: 0.5, 5: 1.0, 6: 0.3}.get(f, 0.0)


def eyes(p, x, y, r, c=GLOW):
    """Two narrow slits, slanted in toward the snout."""
    for side in (-1, 1):
        p.limb((x - r * 1.2, side * (y + r * 0.9)), (x + r * 1.1, side * (y - r * 0.5)), r * 0.5, r * 0.75, c, edge=False, shade=False)


def hook(p, a, b, c, w, r, tip=None):
    """A limb with one joint that ends in a point; the last stretch can be another material."""
    p.limb(a, b, w, w * 0.8, r)
    p.limb(b, c, w * 0.8, 0.4, tip or r)


def spikes(p, at, r, w=2.0):
    """Blades: each is (x, y, direction, length)."""
    for x, y, a, d in at:
        p.poly([on(a, d, x, y), on(a + 1.57, w, x, y), on(a + math.pi, w, x, y), on(a - 1.57, w, x, y)], r)


def teeth(p, r0, r1, n, r, x=0.0, y=0.0, turn=0.0):
    """A ring of fangs pointing inward."""
    for i in range(n):
        a = turn + i * math.tau / n
        p.poly([on(a + math.pi / n * 0.8, r0, x, y), on(a, r1, x, y), on(a - math.pi / n * 0.8, r0, x, y)], r)


def burst(p, f, r, size, core=GLOW):
    """A death: a flash, then the shell flies apart and its light goes out."""
    k = (f - 7) / 4
    rnd = random.Random(int(size * 10))
    if f == 8:
        for i in range(8):
            a = i * math.tau / 8 + 0.2
            p.poly([on(a, size * 1.05), on(a + 0.3, size * 0.5), on(a - 0.3, size * 0.5)], core, edge=False)
        p.oval(0, 0, size * 0.62, size * 0.62, WHITE, edge=False)
    elif f < 11:
        for i in range(9):
            p.oval(*on(i * math.tau / 9 + 0.3, size * (0.3 + k * 0.6)), size * 0.2 * (1.2 - k), size * 0.2 * (1.2 - k), DEEP, edge=False)
        p.oval(0, 0, size * 0.34 * (1 - k), size * 0.34 * (1 - k), core)
    for i in range(7):
        a = i * math.tau / 7 + rnd.random() * 0.7
        x, y = on(a, size * (0.3 + k * 0.85))
        s = size * 0.36 * (1.05 - k * 0.8)
        t = a + k * 4
        p.poly([on(t, s, x, y), on(t + 1.9, s * 0.8, x, y), on(t + 3.7, s * 0.9, x, y)], r)


PLATE = ramp("5a6480", "a4b0cc", "30364c")
VISOR = (rgb("ff70c0"), rgb("ffd0f0"), rgb("ffffff"))
HUSK = ramp("b0683c", "eab078", "683420")
SHELL = ramp("34788c", "84d0d4", "1c4454")


# ---- parts of the foes --------------------------------------------------------------------------------------------------
# The game puts every foe together from these: legs, arms, body, back, head, in that order. They are drawn in marker colours,
# four materials of five tones each, which flesh.gdshader swaps for a palette: hide, second hide, horn, light.
def marks(m):
    return tuple((10 + (m * 5 + t) * 9, 0, 255, 255) for t in range(5))


A, B, C, L = (marks(m) for m in range(4))
SIZES = {"y": (0.62, 40), "s": (0.85, 60), "m": (1.0, 72), "l": (1.35, 100), "g": (2.25, 168)}  # scale, cell; g is only for minibosses


def paws_at(p, foot, r=C, n=(-0.5, 0.0, 0.5), d=6):
    for t in n:
        p.limb(foot, on(t, d, *foot), 1.2, 0.3, r)


# legs
def legs_spider(p, f):
    step = step_of(f)
    for side in (-1, 1):
        for i, x in enumerate((4, -2, -9)):
            s = step * (2.6 if i % 2 == 0 else -2.6) * side
            hook(p, (x * 0.6, side * 3), (x * 1.2 + s * 0.5, side * 12), (x * 1.8 + s, side * 17.5), 2.0, B, C)


def legs_paws(p, f):
    step = step_of(f)
    crouch, reach = (3.0 if f in (4, 5) else 0.0), (5.0 if f == 6 else 0.0)
    hook(p, (-9, 0), (-17 - reach * 0.4, step * 3), (-25 - reach * 0.4, step * -2), 2.2, B, C)
    for side in (-1, 1):
        for x, s in ((7 - crouch, step), (-8 + crouch, -step)):
            foot = (x + (5 if x > 0 else -4) + s * 4.6 * side + (reach if x > 0 else -reach), side * (12 + crouch * 0.6))
            p.limb((x, side * 3.5), foot, 3.6, 2.0, B)
            paws_at(p, foot)


def legs_boots(p, f):
    step = step_of(f)
    for side in (-1, 1):
        x = step * 5.5 * side
        p.limb((-3, side * 4), (x + 2, side * 6), 3.6, 3.2, B)
        p.poly([(x + 8, side * 4), (x + 7, side * 9), (x - 3, side * 9.4), (x - 3, side * 3.4)], B, flat=True)
        p.limb((x + 6, side * 4.6), (x + 6, side * 8.6), 0.8, 0.8, C, edge=False)


def legs_shroud(p, f):
    bob = math.sin(f / 4 * math.tau) if f < 4 else 0.0
    for y, d in ((-10, 15), (-5, 23), (0, 18), (5, 24), (10, 14)):
        p.poly([(4, y * 0.7 - 3.6), (-d * 0.6, y * 1.1 - 2.8 + bob), (-d - bob, y * 1.3 + bob * 2), (-d * 0.6, y * 1.1 + 2.8 + bob), (4, y * 0.7 + 3.6)], A if y % 10 else B)


def legs_tail(p, f):
    k = swell(f)
    wave = lambda x: math.sin(x * 0.2 + f * math.pi / 2) * (6.0 - k * 3.4) * min(1.0, (8 - x) / 14)
    for i in range(8, 0, -1):
        x = 8 - i * 4.2
        y, w = wave(x), 6.4 - i * 0.62
        for side in (-1, 1):
            p.poly([(x + 3, y + side * w * 0.6), (x - 3, y + side * (w + 5)), (x - 4, y + side * w * 0.5)], C if i % 2 else B)
        p.oval(x, y, 3.8, w, A)
        if i % 2:
            p.oval(x, y, 1.2, w * 0.4, L, edge=False)


def legs_wings(p, f):
    dive, s = f == 6, step_of(f)
    crouch = 3.0 if f in (4, 5) else 0.0
    wide = 12 if dive else 21 - crouch
    for side in (-1, 1):
        p.limb((-7, side * 2.6), (-23 - (4 if dive else 0), side * 3.4 + s * 2), 2.2, 0.4, C)
        p.poly([(9 - crouch, side * 2), (3, side * (wide * 0.6)), (1 + s, side * wide), (10 + s - (10 if dive else 0), side * (wide + 3)), (-4 + s, side * (wide + 1.5)), (-14 + s * 1.5, side * (wide * 0.7)), (-7, side * (wide * 0.45)), (-12, side * 3)], B)
        p.limb((5, side * 4), (s, side * wide * 0.92), 1.0, 0.6, C, edge=False)
        p.limb((-3, side * 4), (-10 + s, side * wide * 0.66), 0.9, 0.5, L, edge=False)


def legs_roots(p, f):
    sway = step_of(f) * 0.06
    for i in range(6):
        a = i * math.tau / 6 + 0.3 + sway
        mid = on(a, 14)
        p.limb((0, 0), mid, 4.0, 3.0, B)
        p.limb(mid, on(a + 0.35, 25), 3.0, 0.5, B)
        spikes(p, [(*mid, a - 1.1, 7), (*on(a + 0.16, 19), a + 1.4, 6)], C, 1.4)


def legs_stand(p, f):
    for i in range(4):
        a = math.pi / 4 + i * math.pi / 2
        p.limb((0, 0), on(a, 16), 4.8, 3.6, B)
        for t in (-0.35, 0.35):
            p.limb(on(a, 14), on(a + t, 22), 2.2, 0.6, C)


# bodies
def body_shell(p, f):
    k = swell(f)
    p.poly([(8, -5), (8, 5), (0, 10.4), (-9, 9), (-16 - k, 4), (-13, 0), (-16 - k, -4), (-9, -9), (0, -10.4)], A)
    for side in (-1, 1):
        p.poly([(5, side * 1.2), (3, side * 7.8), (-6, side * 9.6), (-14, side * (5 + k)), (-13, side * (1.4 + k))], A)
        p.limb((2, side * 4.6), (-9, side * 5.4), 1.0, 0.6, B, edge=False)
    p.limb((4, 0), (-12, 0), 0.8, 1.0 + k, L, edge=False)


def body_hull(p, f):
    p.poly([(11, -4), (11, 4), (4, 10), (-9, 9), (-14, 4), (-14, -4), (-9, -9), (4, -10)], A, flat=True)
    for side in (-1, 1):
        p.poly([(9, side * 4), (3, side * 9), (-8, side * 8), (-3, side * 3)], B, flat=True)
        p.oval(-13, side * 4, 2.0, 2.0, L, edge=False)
    p.poly([(5, -3.4), (5, 3.4), (-7, 2.8), (-9, 0), (-7, -2.8)], C, flat=True)
    for x in (-5, -2, 1):
        p.limb((x, -2.2), (x, 2.2), 0.6, 0.6, L if f in (4, 5) else B, edge=False)


def body_ribs(p, f):
    crouch, reach = (3.0 if f in (4, 5) else 0.0), (3.0 if f == 6 else 0.0)
    p.oval(-8 + crouch * 0.6, 0, 6.4, 5.4, B)
    p.oval(3 + reach, 0, 9.4, 8.4, B)
    for x in (-10, -6, -2, 2, 6):
        w = 8.6 - abs(x - 2) * 0.35
        for side in (-1, 1):
            p.limb((x + reach * 0.5, 0), (x - 3.6, side * w), 1.3, 0.7, C)
    p.limb((9 + reach, 0), (-13, 0), 1.6, 1.0, A)
    p.oval(3 + reach, 0, 2.2 + swell(f) * 1.4, 1.8 + swell(f) * 1.4, L, edge=False)


def body_robe(p, f):
    for side in (-1, 1):
        p.poly([(5, side * 3), (4, side * 11), (-3, side * 13), (-11, side * 8), (-9, side * 2)], A)
    p.oval(-2, 0, 9, 9.4, A)
    p.poly([(5, 0), (-2, -4), (-13, -2.4), (-13, 2.4), (-2, 4)], B)
    p.limb((-1, 0), (-12, 0), 0.7, 0.7, L, edge=False)


def body_plate(p, f):
    p.poly([(4, -11), (7, -4), (7, 4), (4, 11), (-6, 9), (-9, 0), (-6, -9)], B)
    for side in (-1, 1):
        p.poly([(6, side * 6), (4, side * 15), (-4, side * 14.6), (-8, side * 7), (-2, side * 4.6)], A)
        p.poly([(4, side * 9), (3, side * 16), (-3, side * 15), (-3, side * 9)], C, flat=True)
        p.limb((-4, side * 11), (2, side * 12), 0.9, 0.9, L, edge=False)


def body_bulk(p, f):
    crouch = 2.0 if f in (4, 5) else 0.0
    p.oval(-4 - crouch, 0, 13, 14, B)
    for i in range(11):
        a = math.pi + (i - 5) * 0.38
        d = 19 if i % 2 == 0 else 14.5
        p.poly([on(a, d, -3 - crouch), on(a + 0.34, 8, -3 - crouch), on(a - 0.34, 8, -3 - crouch)], A)
    p.oval(-2 - crouch, 0, 9, 11, A)
    for side in (-1, 1):
        p.poly([(2, side * 7), (-7, side * 10), (-4, side * 16.5), (4, side * 14)], A)


def body_sac(p, f):
    k = swell(f)
    p.poly([(11, -6), (12, 0), (11, 6), (3, 11), (-9, 9.4), (-14, 0), (-9, -9.4), (3, -11)], A)
    for a, d, r in ((2.4, 6.6, 4.0), (3.9, 6.4, 4.4), (3.14, 2.2, 4.6), (1.7, 6.8, 3.0), (4.6, 7, 2.8)):
        p.oval(*on(a, d, -3), r + k * 1.4, r + k * 1.4, B)
        p.oval(*on(a, d, -2.6), r * 0.45 + k * 1.3, r * 0.45 + k * 1.3, L, edge=False)


def body_crust(p, f):
    p.poly([(12, 0), (8, -9), (-3, -12.5), (-13, -7), (-15, 0), (-13, 7), (-3, 12.5), (8, 9)], B)
    for i, (a, n) in enumerate(((0.6, 5), (1.6, 4), (2.6, 5), (3.7, 4), (4.7, 5), (5.7, 4))):
        p.poly([on(a - 0.42, 12, -2), on(a + 0.4, 12.6, -2), on(a + 0.3, 5 + n % 2, -2), on(a - 0.3, 4.6, -2)], A if i % 2 else C, flat=True)
        p.limb(on(a + 0.5, 11, -2), on(a + 0.45, 4, -2), 0.7 + swell(f), 0.9 + swell(f), L, edge=False)
    p.oval(-2, 0, 3.0 + swell(f) * 1.6, 3.0 + swell(f) * 1.6, L)


# backs
def back_blades(p, f):
    k = swell(f)
    spikes(p, [(-3, side * 4, side * 2.5, 13 + k * 3) for side in (-1, 1)] + [(-8, side * 2.4, side * 2.85, 12) for side in (-1, 1)] + [(-3, 0, math.pi, 14 + k * 2)], C, 2.6)


def back_spines(p, f):
    for i in range(5):
        x = 6 - i * 4.6
        p.poly([(x + 3, 0), (x - 1, -2.2), (x - 8 - swell(f) * 3, 0), (x - 1, 2.2)], C if i % 2 else L)
        for side in (-1, 1):
            spikes(p, [(x - 2, side * 4.4, side * 2.2, 7 - i * 0.6)], C, 1.4)


def back_crystals(p, f):
    k = swell(f)
    for x, y, t, d in ((-5, 5, 2.75, 17), (-1, 9, 2.1, 9), (-8, 2, 3.0, 11)):  # shards of uneven length, all raked back
        for side in (-1, 1):
            a, at = side * t, (x, side * y)
            e = d + k * 2 + (2 if side > 0 else -2)
            p.poly([on(a, e, *at), on(a + 0.32 * side, e * 0.5, *at), on(a + 1.57, 2.6, *at), on(a + math.pi, 3, *at), on(a - 1.57, 2.6, *at)], C if d > 10 else A, flat=True)
            p.limb(on(a, e * 0.55, *at), at, 0.4, 1.1, L, edge=False)


def back_pack(p, f):
    p.poly([(-3, -7), (-3, 7), (-14, 8), (-16, 0), (-14, -8)], B, flat=True)
    for y in (-4, 4):
        p.oval(-10, y, 3.4, 3.4, C)
        p.oval(-10, y, 1.7 + swell(f), 1.7 + swell(f), L, edge=False)
        p.limb((-14, y), (-21, y * 1.5), 1.2, 0.6, C)


def back_horns(p, f):
    for side in (-1, 1):
        p.limb((-3, side * 8), (-9, side * 14), 3.2, 2.4, B)
        p.limb((-9, side * 14), (4, side * 21), 2.6, 0.4, C)
        spikes(p, [(-8, side * 6, side * 2.6, 11)], C, 2.2)


# heads
def head_fangs(p, f):
    x, k = (3.0 if f == 6 else 0.0), swell(f)
    for side in (-1, 1):
        p.limb((12 + x, side * 4), (19 + x, side * (5 - k * 2)), 2.0, 1.2, B)
        p.limb((19 + x, side * (5 - k * 2)), (23 + x, side * (1.4 + k)), 1.4, 0.3, C)
    p.poly([(15 + x, -2.4), (15 + x, 2.4), (9 + x, 7), (2, 5.4), (2, -5.4), (9 + x, -7)], A)
    p.limb((2, 0), (10 + x, 0), 1.4, 0.7, B, edge=False)
    eyes(p, 10.5 + x, 3.4, 2.1, L)


def head_skull(p, f):
    x = 12 + (5 if f == 6 else 0) - (3 if f in (4, 5) else 0)
    jaw = 1.8 + swell(f) * 2.6 + (f == 6) * 1.6
    for side in (-1, 1):
        p.poly([(x - 1, side * 2), (x - 3, side * 6), (x - 13, side * 9.6), (x - 5, side * 1.5)], C)
        p.poly([(x + 1, side * 1), (x + 3, side * (4.2 + jaw * 0.5)), (x + 12, side * jaw), (x + 6, side * 0.8)], B)
        for j in range(3):
            p.poly([(x + 4 + j * 2.4, side * (2.8 + jaw * 0.5)), (x + 6 + j * 2.4, side * (2.4 + jaw * 0.5)), (x + 5 + j * 2.4, side * 0.6)], C, edge=False)
    p.poly([(x + 9, 0), (x + 4, -3), (x, -5.6), (x - 5, -3.4), (x - 5, 3.4), (x, 5.6), (x + 4, 3)], C)
    eyes(p, x + 1.2, 3.0, 2.0, L)


def head_helm(p, f):
    p.oval(2, 0, 9.6, 8.4, BLACK)
    p.poly([(11, -2.6), (11, 2.6), (7, 6.8), (-2, 7), (-7, 3.4), (-7, -3.4), (-2, -7), (7, -6.8)], A)
    p.limb((-8, 0), (6, 0), 1.6, 1.0, C)
    for side in (-1, 1):
        p.poly([(4, side * 6), (-3, side * 6.6), (-9, side * 11), (-5, side * 5)], C)
    p.poly([(12, -4), (12, 4), (7.6, 6), (8.4, 0), (7.6, -6)], BLACK)
    p.limb((10.4, -3.8), (10.4, 3.8), 1.0 + swell(f) * 0.6, 1.0 + swell(f) * 0.6, L, edge=False, shade=False)


def head_cowl(p, f):
    for side in (-1, 1):
        spikes(p, [(0, side * 6.4, side * 2.2, 10)], C, 2.0)
    p.poly([(13, 0), (8, -6.4), (-1, -7.8), (-9, -3), (-14, 0), (-9, 3), (-1, 7.8), (8, 6.4)], B)
    p.poly([(11.6, 0), (8, -4.8), (2, -4.8), (0, 0), (2, 4.8), (8, 4.8)], BLACK, edge=False)
    eyes(p, 6.6, 2.4, 2.0 + swell(f) * 0.5, L)


def head_maw(p, f):
    k = swell(f)
    x = 9 + (3 if f == 6 else 0)
    p.oval(x, 0, 9 + k, 9.6 + k * 1.4, A)
    p.oval(x + 1.4, 0, 7 + k, 7.4 + k * 1.4, BLACK)
    teeth(p, 7.8 + k, 3.2 - (f == 6) * 1.6 + k * 0.6, 9, C, x + 1.4, 0, 0.2)
    p.oval(x + 1.4, 0, 1.4 + k * 1.4, 1.4 + k * 1.4, L, edge=False)
    for side in (-1, 1):
        for ex, ey in ((-6, 6.4), (-3, 8.6)):
            p.oval(x + ex, side * ey, 1.4, 1.0, L, edge=False, shade=False)


def head_horned(p, f):
    x = -2.0 if f in (4, 5) else 3.0 if f == 6 else 0.0
    for side in (-1, 1):
        p.limb((5 + x, side * 5), (1 + x, side * 12), 3.0, 2.4, B)
        p.limb((1 + x, side * 12), (15 + x, side * 14), 2.6, 0.4, C)
    p.poly([(16 + x, -2.6), (16 + x, 2.6), (10 + x, 6.6), (0, 6.4), (0, -6.4), (10 + x, -6.6)], A)
    p.limb((0, 0), (9 + x, 0), 2.6, 1.0, C)
    for side in (-1, 1):
        p.limb((14 + x, side * 2.8), (19 + x, side * 2), 1.3, 0.3, C)
    eyes(p, 10 + x, 3.5, 2.2, L)


def head_lens(p, f):
    k = swell(f)
    p.poly([on(i * math.tau / 8 + math.pi / 8, 10, 3) for i in range(8)], A, flat=True)
    p.oval(4, 0, 7.4, 7.2, BLACK)
    p.poly([(11, 0), (5, -5.2), (-3, 0), (5, 5.2)], L, edge=False)
    p.poly([(10, 0), (4.6, -1.4 - k * 1.6), (-2, 0), (4.6, 1.4 + k * 1.6)], BLACK, edge=False)
    p.oval(5, 0, 0.9, 0.8, WHITE, edge=False)
    for side in (-1, 1):  # heavy lids, drawn in
        p.poly([(12, side * 1.6), (8, side * 7), (0, side * 8.6), (-3, side * 6), (5, side * 4.6 - side * k)], A)


def head_beak(p, f):
    x, k = (4.0 if f == 6 else 0.0), swell(f)
    for side in (-1, 1):
        p.poly([(5 + x, side * 5), (12 + x, side * (5 + k * 3)), (24 + x, side * (0.8 + k * 3)), (13 + x, side * 1)], C)
        p.poly([(3, side * 4), (-3, side * 9), (-12, side * 10), (-4, side * 3)], B)
    p.poly([(18 + x, 0), (11 + x, -4.4), (5, -6.4), (-3, -4), (-3, 4), (5, 6.4), (11 + x, 4.4)], A)
    p.limb((-3, 0), (12 + x, 0), 1.4, 0.4, B, edge=False)
    eyes(p, 8 + x, 3.6, 2.1, L)


# arms: what a foe does shows in what it carries
def arms_scythes(p, f):
    rear, lunge = (3.0 if f in (4, 5) else 0.0), (4.0 if f == 6 else 0.0)
    for side in (-1, 1):
        a = (10 + lunge - rear, side * (14 + rear))
        p.limb((3, side * 5), a, 2.8, 2.2, B)
        p.poly([(a[0] - 3, a[1] + side), (a[0] + 2, a[1] + side * 2.6), (a[0] + 11, a[1] - side * 2), (a[0] + 15, a[1] - side * (9 + lunge)), (a[0] + 7, a[1] - side * 3.6), (a[0], a[1] - side * 1.8)], C)


def arms_shears(p, f):
    lunge = 3 if f == 6 else 0
    for side in (-1, 1):
        p.limb((5, side * 5), (12 + lunge, side * 9), 2.4, 2.0, B)
        p.poly([(11 + lunge, side * 11), (17 + lunge, side * 10), (25 + lunge, side * (3 - lunge)), (16 + lunge, side * 6), (11 + lunge, side * 6.6)], C)


def arms_pincers(p, f):
    k = swell(f)
    for side in (-1, 1):
        x = 14 + (5 if f == 6 else 0) - k * 3
        p.limb((4, side * 7), (x - 4, side * 13), 2.8, 2.8, B)
        g = 1.5 + k * 3
        p.poly([(x - 5, side * 10), (x + 2, side * (16 + g)), (x + 12, side * (11 + g * 0.4)), (x + 3, side * (12 + g * 0.5))], A)
        p.poly([(x - 5, side * 15), (x - 1, side * 8), (x + 10, side * (8 - g * 0.4)), (x + 2, side * 12)], C)


def arms_claws(p, f):
    step, k = step_of(f), swell(f)
    for side in (-1, 1):
        hand = (12 + step * 3 * side + k * -3 + (6 if f == 6 else 0), side * (13 - (4 if f == 6 else 0)))
        p.limb((1, side * 8), hand, 3.4, 2.4, A)
        paws_at(p, hand, C, (-0.7, -0.2, 0.3, 0.8), 9)


def arms_baton(p, f):
    k, swing = swell(f), (5.0 if f == 6 else 0.0)
    p.limb((0, 10), (10 - k * 4 + swing, 12 - swing), 2.8, 2.2, B)
    p.limb((10 - k * 4 + swing, 12 - swing), (24 - k * 6 + swing, 9 + k * 8 - swing * 2), 1.8, 1.8, BLACK)
    p.limb((14 - k * 4 + swing, 11 - swing), (24 - k * 6 + swing, 9 + k * 8 - swing * 2), 1.5, 1.5, L, edge=False)
    p.limb((0, -10), (9, -12), 2.8, 2.2, B)
    p.poly([(11, -20), (15, -14), (15, -7), (12, -3), (9, -8), (8, -15)], A)
    p.limb((12.4, -16), (13, -6.4), 0.8, 0.8, L, edge=False)


def arms_orb(p, f):
    k = swell(f)
    for side in (-1, 1):
        hand = (15 + k * 2, side * (11 - k * 4))
        p.limb((0, side * 8), hand, 3.6, 2.2, A)
        paws_at(p, hand, C, (-side * 0.95, -side * 0.35, side * 0.25), 7.5)
    r = 3.4 + k * 3.6
    p.oval(21, 0, r + 1.5, r + 1.5, L)
    p.oval(21, 0, r, r, BLACK, edge=False)
    p.oval(21, 0, r * 0.35, r * 0.35, WHITE, edge=False)


def arms_rifle(p, f):
    k, kick = swell(f), (-3.0 if f == 6 else 0.0)
    p.limb((0, 10), (10, 7), 3.0, 2.4, B)
    p.limb((0, -10), (16 + kick, 2), 2.8, 2.2, B)
    p.limb((4 + kick, 6), (28 + kick, 5), 3.2, 2.0, BLACK)
    p.limb((7 + kick, 5.2), (20 + kick, 4.8), 1.2, 1.2, C, edge=False)
    p.oval(28 + kick, 5, 1.6 + k * 2.6, 1.6 + k * 2.6, L, edge=False)


def arms_edges(p, f):
    s, k = step_of(f), swell(f)
    for side in (-1, 1):
        hand = (10 + s * 3 * side - k * 5 + (6 if f == 6 else 0), side * (13 - (4 if f == 6 else 0)))
        p.limb((1, side * 7), hand, 3.0, 2.2, B)
        a = -side * (0.2 + (0.5 if f == 6 else 0)) + side * k * 0.4
        p.limb(on(a, 2, *hand), on(a, 17, *hand), 2.0, 1.6, L)
        p.limb(on(a, 3, *hand), on(a, 16, *hand), 0.7, 0.7, WHITE, edge=False)
        p.limb(on(a + math.pi, 3, *hand), on(a, 2.4, *hand), 1.5, 1.5, BLACK)


def arms_tusks(p, f):
    dive = f == 6
    for side in (-1, 1):
        a = (14 + (5 if dive else 0), side * (10 - (4 if dive else 0)))
        p.limb((4, side * 5), a, 3.0, 2.2, B)
        p.limb(a, (30 + (5 if dive else 0), side * (3 if dive else 6)), 2.4, 0.4, C)


def arms_fists(p, f):
    step = step_of(f)
    up, slam = {4: 3.0, 5: 5.0}.get(f, 0.0), f == 6
    for side in (-1, 1):
        fist = (12 + (7 if slam else 0) - up * 1.8 - step * 3 * side, side * (18 - (8 if slam else 0) + up * 0.6))
        p.limb((-1, side * 12), fist, 5.0, 4.4, B)
        p.poly([on(i * math.tau / 6, 6.4 + up * 0.3, *fist) for i in range(6)], A)
        for t in (-0.6, 0.0, 0.6):
            spikes(p, [(*on(t, 5, *fist), t - side * 0.2, 7)], C, 1.8)
        p.limb((fist[0] + 1, fist[1] - 2.6), (fist[0] + 1, fist[1] + 2.6), 0.9 + up * 0.2, 0.9 + up * 0.2, L, edge=False)


def arms_shield(p, f):
    step = step_of(f)
    x = 17 + (6 if f == 6 else 0) - (3 if f in (4, 5) else 0)
    for side in (-1, 1):
        p.limb((-2, side * 11), (x - 3, side * 12), 4.6, 3.4, B)
    p.poly([(x + 3, -21), (x + 6, -15), (x + 6, -11), (x + 11, -7), (x + 7, -3), (x + 13, 0), (x + 7, 3), (x + 11, 7), (x + 6, 11), (x + 6, 15), (x + 3, 21), (x - 1, 12), (x + 1, 0), (x - 1, -12)], C)
    for side in (-1, 1):
        p.limb((x + 3, side * 15), (x + 4.4, 0), 0.9, 1.4, L, edge=False)


def arms_barrels(p, f):
    heat, back = {4: 0.5, 5: 1.0, 6: 1.0}.get(f, 0.0), (3 if f == 6 else 0)
    for side in (-1, 1):
        bar(p, 3 - back, side * 6 - 2.8, 25 - back, side * 6 + 2.8, B)
        bar(p, 20 - back, side * 6 - 3.6, 26 - back, side * 6 + 3.6, C)
        p.oval(26 - back, side * 6, 1.4 + heat * 2, 2.0 + heat, L, edge=False)
        p.limb((8 - back, side * 6), (18 - back, side * 6), 0.8, 0.8, L if heat else BLACK, edge=False)


def arms_petals(p, f):
    g = {4: -1.5, 5: -3, 6: 4}.get(f, 0) + (math.sin(f / 4 * math.tau) if f < 4 else 0.0)
    for n, d, r in ((7, 20, B), (7, 15, A)):
        for i in range(n):
            a = i * math.tau / n + n * 0.3 + d
            e = d + g + (2 if i % 2 else -1)
            p.poly([on(a + 0.12, e), on(a + 0.36, d * 0.66 + g), on(a + 0.42, 6), on(a - 0.42, 6), on(a - 0.36, d * 0.72 + g), on(a - 0.16, e - 2), on(a, d * 0.7 + g)], r)


def arms_wards(p, f):
    d = 18 + (math.sin(f / 4 * math.tau) if f < 4 else 0.0) - swell(f) * 3
    for i in range(4):
        a = i * math.pi / 2 + math.pi / 4
        c, n = on(a, d), a + math.pi / 2
        for side in (-1, 1):
            p.limb(on(n, 7 * side, *c), on(a, 7, *on(n, 10.5 * side, *c)), 2.4, 0.4, C)
        p.poly([on(n, 10, *c), on(n + 0.9, 6, *c), on(a, 8.4, *c), on(n - 0.9 + math.pi, 6, *c), on(n + math.pi, 10, *c), on(a + math.pi, 2.6, *c)], A)
        p.limb(on(n, 6, *c), on(n + math.pi, 6, *c), 0.9, 0.9, L, edge=False)


def arms_fuse(p, f):
    g = {4: 1.5, 5: 3.0, 6: 3.5}.get(f, 0.0)
    spikes(p, [(*on(a, 8), a, 9 + g) for a in (0.75, 1.55, 2.35, 3.14, 3.93, 4.73, 5.53)], C, 2.4)
    p.poly([on(i * math.tau / 8 + 0.39, 11 + g) for i in range(8)], B)
    for a in (1.2, 2.0, 2.8, 3.5, 4.3, 5.1):
        p.limb(on(a, 10.4 + g), on(a + 0.2, 4), 0.9 + g * 0.35, 1.0 + g * 0.3, L, edge=False)
    p.oval(-3, 0, 3.4 + g, 3.4 + g, WHITE if g else L, edge=False)


def arms_flames(p, f):
    s = step_of(f)
    for side in (-1, 1):
        for x, d in ((-3, 13), (-9, 11)):
            a = side * (2.5 + (f % 2) * 0.12)
            p.poly([on(a, d + 6 + s, x, side * 6), on(a + 0.5, d * 0.5, x, side * 6), on(a + 1.57, 3, x, side * 6), on(a - 1.57, 3, x, side * 6), on(a - 0.5, d * 0.6, x, side * 6)], L)
            p.limb((x + 2, side * 5), on(a, 6, x, side * 6), 2.6, 1.8, C)


def burst_husk(p, f):
    burst(p, f + 8, A, 15, L)


PARTS = [n for n in list(globals()) if n.split("_")[0] in ("legs", "body", "back", "head", "arms", "burst") and "_" in n]
LORD_PARTS = [n for n in PARTS if not n.startswith(("arms_petals", "arms_fuse", "legs_roots"))]


def part(size, name):
    import foes_far
    import lords
    import lords_far
    from make_art import sheet
    scale, cell = SIZES[size]
    sheet("part_%s_%s" % (name, size), cell, 4 if name.startswith("burst") else 8, globals().get(name) or next(getattr(m, name) for m in (lords, lords_far, foes_far) if hasattr(m, name)), scale)


def urn(p, f):
    if f >= 8:
        return burst(p, f, BONE, 13, AMBER)
    for side in (-1, 1):  # two handles, a painted belly, a dark mouth with something lit inside
        p.oval(0, side * 10, 4.2, 3.8, BRONZE)
        p.oval(0, side * 10.6, 1.8, 1.4, DEEP, edge=False)
    p.oval(0, 0, 11, 10, BONE)
    for i in range(12):
        a = i * math.tau / 12
        p.oval(math.cos(a) * 8.4, math.sin(a) * 7.7, 1.1, 1.1, CYAN if i % 2 else BRONZE, edge=False)
    p.oval(0, 0, 5.6, 5.2, BRONZE)
    p.oval(0, 0, 3.6, 3.3, DEEP, edge=False)
    p.oval(0, 0, 1.6, 1.6, AMBER if f % 4 in (1, 2) else BRONZE, edge=False)


# ---- the five ----------------------------------------------------------------------------------------------------------
def sovereign(p, f):
    """A king with nothing inside: a mantle of torn shadow, a hollow chest, a crowned skull."""
    step = step_of(f)
    wind = {4: 0.5, 5: 1.0}.get(f, 0.0)
    cast = f == 6
    for i in range(9):  # the mantle, two layers of rags
        a = math.pi + (i - 4) * 0.3
        d = 56 + (i % 2) * 6 - abs(i - 4) * 2 + step * (3 if i % 2 else -3)
        p.poly([on(a + 0.24, 26), on(a + 0.13, d * 0.8), on(a, d), on(a - 0.13, d * 0.8), on(a - 0.24, 26)], DEEP)
    for i in range(6):
        a = math.pi + (i - 2.5) * 0.36
        p.poly([on(a + 0.24, 20), on(a, 44 + step * (2 if i % 2 else -2)), on(a - 0.24, 20)], CHITIN)
    p.oval(-6, 0, 23, 30 + wind * 2, DEEP)
    for side in (-1, 1):
        elbow = (6 - wind * 8, side * (35 + wind * 5))
        hand = (31 + (8 if cast else 0) - wind * 6 + step * 3 * side, side * (25 + wind * 14 - (10 if cast else 0)))
        p.limb((-2, side * 22), elbow, 7.4, 5.4, CHITIN)
        p.limb(elbow, hand, 5.4, 3.8, BONE)
        for t in (-0.75, -0.25, 0.25, 0.75):
            p.limb(hand, on(t - side * 0.15, 17, *hand), 2.0, 0.3, BONE)
        p.oval(hand[0], hand[1], 4.8, 4.8, BRONZE)
        if wind or cast:
            p.oval(hand[0], hand[1], 5 + wind * 3, 5 + wind * 3, GLOW, edge=False)
            p.oval(hand[0], hand[1], 2 + wind * 1.5, 2 + wind * 1.5, WHITE, edge=False)
        for x, y, t, d in ((-14, 21, 2.3, 15), (-6, 26, 1.9, 17), (4, 25, 1.45, 14)):  # crystal grown through the shoulders
            q = side * t
            p.poly([on(q, d, x, side * y), on(q + 1.57, 4.4, x, side * y), on(q + math.pi, 5, x, side * y), on(q - 1.57, 4.4, x, side * y)], VOID)
    p.oval(-2, 0, 17, 19, CHITIN)
    p.oval(-3, 0, 12 + wind, 13 + wind, BRONZE)
    p.oval(-3, 0, 9.6 + wind, 10.6 + wind, BLACK)
    p.oval(-3, 0, 4.4 + wind * 3, 4.4 + wind * 3, GLOW, edge=False)  # the hollow where a heart was
    p.oval(-3, 0, 1.8 + wind * 1.4, 1.8 + wind * 1.4, WHITE, edge=False)
    for i in range(7):  # the crown
        a = math.pi + (i - 3) * 0.4
        p.poly([on(a, 27 - i % 2 * 7, 17), on(a + 0.32, 9, 17), on(a - 0.32, 9, 17)], AMBER)
    p.oval(19, 0, 11, 11.5, BONE)
    p.poly([(36, -4), (36, 4), (28, 8), (20, 9), (20, -9), (28, -8)], BONE)
    for side in (-1, 1):  # the jaw hangs open in two halves
        p.poly([(26, side * 6), (30, side * 9), (42, side * (4 + wind * 4)), (36, side * 3)], BONE)
        for x in (32, 36):
            p.poly([(x, side * (6.6 + wind)), (x + 3, side * (6 + wind)), (x + 1.4, side * (2.4 + wind))], WHITE, edge=False)
        p.poly([(29, side * 1.6), (23, side * 8), (18, side * 6.4), (22, side * 2)], BLACK, edge=False)
    p.oval(17, 0, 3.0, 3.0, VOID)
    eyes(p, 23.6, 4.6, 2.6)


def matriarch(p, f):
    """A winter moth gone to war: torn wings with watching slits, scythe arms, a mask full of mandibles."""
    p.s = 0.93
    s = step_of(f)
    wind = {4: 0.5, 5: 1.0}.get(f, 0.0)
    sweep = s * 3 - wind * 9

    def fold(x, y):  # in a glide the wings lie back, inside the lane she marked
        return (x * 0.95 - y * 0.45, y * 0.55) if f == 6 else (x, y)

    for side in (-1, 1):
        at = lambda q: (fold(*q)[0], side * fold(*q)[1])
        p.poly([at(q) for q in [(-6, 8), (-12, 28), (-24, 40), (-28, 33), (-42, 42 - s * 2), (-41, 32), (-56, 33 - s * 2), (-45, 22), (-50, 14), (-24, 7)]], COLD)
        for q in ((-26, 37), (-45, 37 - s * 2), (-52, 31 - s * 2)):
            p.limb((-8, side * 10), at(q), 1.7, 0.6, GLACIER, edge=False)
        p.poly([at(q) for q in [(10, 7), (20 + sweep * 0.5, 26), (30 + sweep, 50), (18 + sweep, 48), (14 + sweep, 63), (6 + sweep, 51), (-6 + sweep * 0.6, 60), (-7 + sweep * 0.6, 47), (-20, 45), (-15, 32), (-24, 24), (-10, 10)]], GLACIER)
        p.poly([at(q) for q in [(8, 10), (15 + sweep * 0.5, 27), (20 + sweep, 42), (9 + sweep, 44), (-3 + sweep * 0.6, 44), (-10, 30), (-6, 12)]], COLD)
        for q in ((30 + sweep, 50), (14 + sweep, 62), (-6 + sweep * 0.6, 59), (-20, 44)):
            p.limb((4, side * 9), at(q), 1.8, 0.6, FROST, edge=False)
        a, b, c, d = at((11 + sweep * 0.6, 36)), at((3 + sweep * 0.6, 27)), at((-6 + sweep * 0.6, 35)), at((3 + sweep * 0.6, 41))
        p.poly([a, b, c, d], BLACK)
        mid = at((2.6 + sweep * 0.6, 34.6))
        p.poly([(a[0] - 2, a[1]), (mid[0], mid[1] - 4), (c[0] + 2, c[1]), (mid[0], mid[1] + 4)], AMBER if not wind else WHITE, edge=False)
        p.limb((mid[0], mid[1] - 3.4), (mid[0], mid[1] + 3.4), 0.9, 0.9, BLACK, edge=False)
    for i in range(7):  # a barbed tail
        x, y, r = -52 + i * 7.4, (6 - i) * s * 0.5, 2.6 + i * 1.3
        for side in (-1, 1):
            spikes(p, [(x, y + side * r * 0.7, side * 2.3, 7)], FROST, 1.6)
        p.oval(x, y, 4.4 + i * 0.6, r, COLD)
    spikes(p, [(-50, 0, math.pi, 12)], FROST, 3)
    for i in range(13):  # a collar of icicles
        a = math.pi + (i - 6) * 0.4
        spikes(p, [(*on(a, 8, 4), a, 17 if i % 2 == 0 else 11)], FUR, 3.0)
    p.oval(3, 0, 11, 11, COLD)
    reach = 7 if f == 6 else 0
    for side in (-1, 1):
        elbow = (22 + reach, side * (22 - wind * 2))
        p.limb((8, side * 8), elbow, 4.0, 3.0, COLD)
        p.poly([(elbow[0] - 3, elbow[1] + side * 2), (elbow[0] + 5, elbow[1] + side * 2), (elbow[0] + 20, elbow[1] - side * 9), (elbow[0] + 24, elbow[1] - side * 18), (elbow[0] + 13, elbow[1] - side * 9), (elbow[0], elbow[1] - side * 3)], ICE)
        for i in range(3):  # branching horns
            a, b = (15 - i * 4, side * (6 + i * 5)), (11 - i * 4, side * (11 + i * 5))
            p.limb(a, b, 2.2 - i * 0.3, 1.8 - i * 0.3, GUN)
            p.limb(b, (b[0] + 9, b[1] + side * 3), 1.6, 0.4, FROST)
    p.poly([(30, 0), (24, -6), (15, -9.4), (6, -6), (4, 0), (6, 6), (15, 9.4), (24, 6)], FROST)
    p.poly([(28, 0), (22, -2.4), (17, 0), (22, 2.4)], BLACK, edge=False)
    for side in (-1, 1):
        p.limb((24, side * 4.6), (35 + wind * 2, side * (3 + wind * 4)), 2.2, 0.5, GUN)
        p.limb((22, side * 6), (32, side * (8 + wind * 3)), 1.7, 0.4, GUN)
        p.poly([(22, side * 2.6), (17, side * 7.4), (12, side * 6), (15, side * 3)], BLACK, edge=False)
    eyes(p, 17, 4.8, 2.7, CYAN)


def tyrant(p, f):
    """A foundry that learned to walk: a furnace heart, piston arms, hammers for hands."""
    s = step_of(f)
    wind = {4: 0.5, 5: 1.0}.get(f, 0.0)
    cast = f == 6
    for side in (-1, 1):
        p.oval(s * 7 * side - 6, side * 19, 14, 11, IRON)
    for side in (-1, 1):  # stacks
        for x, y in ((-30, 9), (-25, 20)):
            p.oval(x, side * y, 6.4, 6.4, IRON)
            p.oval(x, side * y, 3.8, 3.8, MOLTEN if (f + (x == -30)) % 2 else SLAG, edge=False)
    p.poly([(22, -18), (28, 0), (22, 18), (2, 32), (-22, 26), (-30, 0), (-22, -26), (2, -32)], SLAG)
    p.poly([(16, -15), (21, 0), (16, 15), (0, 25), (-18, 20), (-24, 0), (-18, -20), (0, -25)], IRON)
    for side in (-1, 1):
        for x, y in ((-12, 21), (4, 23), (15, 15)):
            p.oval(x, side * y, 1.8, 1.8, BRASS, edge=False)
    for i in (-1, 0, 1):
        p.limb((-20, i * 8), (-10, i * 7), 2.4, 2.4, MOLTEN, edge=False)
    p.oval(1, 0, 13 + wind * 2, 13 + wind * 2, BRASS)
    p.oval(1, 0, 10 + wind * 2, 10 + wind * 2, MOLTEN)
    p.oval(1, 0, 5 + wind * 3, 5 + wind * 3, HOTTEST, edge=False)
    for i in range(3):
        a = i * math.pi / 3 + 0.5
        p.limb(on(a, 12, 1), on(a + math.pi, 12, 1), 1.2, 1.2, IRON, edge=False)
    for side in (-1, 1):
        hand = (32 + (10 if cast else 0) - wind * 14, side * (32 + wind * 5 - (14 if cast else 0)))
        p.limb((-4, side * 31), hand, 8.6, 6.4, IRON)
        p.limb((0, side * 31.5), hand, 3.0, 2.6, BRASS, edge=False)
        p.oval(-5, side * 31, 13, 12, SLAG)
        p.oval(-5, side * 31, 8, 7.4, BRASS)
        p.oval(-5, side * 31, 3, 3, IRON, edge=False)
        for t in (2.2, 3.1, 4.0):
            p.poly([on(side * t, 19, -5, side * 31), on(side * (t + 0.24), 11, -5, side * 31), on(side * (t - 0.24), 11, -5, side * 31)], BONE)
        x, y = hand
        bar(p, x - 6, y - 11, x + 13, y + 11, IRON)
        bar(p, x + 7, y - 12, x + 15, y + 12, BRASS)
        bar(p, x + 11, y - 9, x + 15, y + 9, MOLTEN if not wind else HOTTEST, edge=False)
    for side in (-1, 1):  # horns
        p.limb((22, side * 6), (20, side * 18), 4.4, 3.6, BONE)
        p.limb((20, side * 18), (44, side * 23), 3.6, 0.4, BONE)
    p.poly([(37, -9), (43, -5), (43, 5), (37, 9), (28, 8), (28, -8)], BLACK)
    p.poly([(41, -4), (41, 4), (34, 6), (34, -6)], MOLTEN, edge=False)
    for y in (-7, -3.6, 0, 3.6, 7):  # a grate of teeth
        p.poly([(33, y - 1.7), (33, y + 1.7), (43 - abs(y) * 0.5, y)], BONE)
    p.poly([(36, 0), (33, 9), (20, 11), (17, 0), (20, -11), (33, -9)], IRON, flat=True)
    p.limb((18, 0), (33, 0), 2.4, 1.2, SLAG)
    eyes(p, 28, 5.4, 3.0, HOTTEST)


def mother(p, f):
    """The garden's stomach: a pit of teeth ringed with torn petals, thorned arms and small cold eyes."""
    s = step_of(f)
    wind = {4: 0.5, 5: 1.0}.get(f, 0.0)
    for i in range(9):
        a = i * math.tau / 9 + s * 0.05 + 0.2
        mid = on(a, 40)
        p.limb((0, 0), mid, 8, 5.4, BARK)
        p.limb(mid, on(a + 0.28, 63 + wind * 2), 5.4, 0.5, BARK)
        spikes(p, [(*on(a - 0.02, 41), a - 1.0, 12), (*on(a + 0.1, 48), a + 1.4, 10), (*on(a + 0.18, 55), a - 0.9, 7)], BONE, 2.2)
    grow = wind * 4 + (4 if f == 6 else 0)
    for n, d, r in ((8, 46, LEAF), (8, 39, CAP), (8, 31, PETAL)):
        for i in range(n):  # petals split down the middle, tips uneven
            a = (i + (0.5 if d == 39 else 0)) * math.tau / n + s * 0.02
            e = d + grow + (3 if i % 2 else -2)
            p.poly([on(a + 0.1, e), on(a + 0.3, d * 0.74 + grow), on(a + 0.38, d * 0.5), on(a, 12), on(a - 0.38, d * 0.5), on(a - 0.3, d * 0.8 + grow), on(a - 0.13, e - 5), on(a, d * 0.74 + grow)], r)
            p.limb(on(a, 14), on(a, d * 0.7 + grow), 1.2, 0.5, BLACK, edge=False)
    r = 21 + wind * 3
    p.oval(0, 0, r + 3, r + 3, BARK)
    for i in range(10):  # small eyes all round the lip
        a = i * math.tau / 10 + 0.31
        x, y = on(a, r + 0.6)
        p.limb(on(a + 1.57, 2.4, x, y), on(a - 1.57, 2.4, x, y), 1.0, 1.0, SPORE, edge=False, shade=False)
    p.oval(0, 0, r - 2, r - 2, CAP)
    p.oval(0, 0, r - 4, r - 4, BLACK)
    teeth(p, r - 2.4, r * 0.5 - wind * 2, 12, BONE, turn=0.1)
    p.oval(0, 0, r * 0.46, r * 0.46, CAP, edge=False)
    p.oval(0, 0, r * 0.38, r * 0.38, BLACK, edge=False)
    teeth(p, r * 0.42, r * 0.16, 8, ASH, turn=0.4 + f * 0.1)
    p.oval(0, 0, 1.8 + wind * 3.4, 1.8 + wind * 3.4, SPORE, edge=False)


def unmade(p, f):
    """A dead moon torn open: black shell, a predator's eye, broken rings that end in hooks."""
    spin = f * 0.22
    wind = {4: 0.5, 5: 1.0}.get(f, 0.0)
    d = 50 + wind * 6
    for i in range(3):
        a0 = spin + i * math.tau / 3
        for j in range(6):
            a = a0 + j * 0.24
            w = 6.4 - abs(j - 2.5) * 1.3
            p.poly([on(a, d + w), on(a + 0.24, d + w * 0.8), on(a + 0.24, d - w * 0.8), on(a, d - w)], NIGHT if j % 2 else STAR)
            if j % 2:
                spikes(p, [(*on(a + 0.12, d + 2), a + 0.5, 11)], ROSE, 2.2)
        end = on(a0 + 1.44, d)
        p.limb(end, on(a0 + 1.62, d - 13), 3.0, 0.4, STAR)
    for i in range(10):
        a = -spin * 2 + i * math.tau / 10
        p.poly([on(a + 0.14, 44 + wind * 5 - i % 2 * 9), on(a + 0.22, 23), on(a - 0.2, 23)], STAR if i % 2 else NIGHT)
    p.poly([on(i * math.tau / 11, 28 - (i * 5 % 4) * 1.1) for i in range(11)], NIGHT)
    for i, (a, n) in enumerate(((0.75, 5), (1.7, 4), (2.6, 5), (3.6, 4), (4.5, 5), (5.45, 4))):  # broken plates
        p.poly([on(a - 0.38, 25), on(a + 0.36, 26), on(a + 0.28, 16 + n % 2 * 2), on(a - 0.3, 15)], STAR if i % 2 else NIGHT, flat=True)
        p.limb(on(a + 0.45, 25), on(a + 0.42, 13), 1.1, 1.7, ROSE, edge=False)
    p.poly([(27, 0), (12, -12 - wind * 4), (-10, -11 - wind * 2), (-21, 0), (-10, 11 + wind * 2), (12, 12 + wind * 4)], BLACK)
    for side in (-1, 1):  # the lids are teeth
        for x, y, h in ((17, 8.4, 5), (10, 12, 6), (3, 12, 6.5), (-4, 11.4, 6), (-11, 9.4, 5)):
            p.poly([(x - 3, side * (y + wind * 3)), (x + 3, side * (y + wind * 3)), (x, side * (y - h + wind * 2))], STAR)
    p.oval(2, 0, 9.6 + wind, 8 + wind * 2, ROSE)
    p.oval(2, 0, 6.4 + wind, 5.4 + wind * 2, AMBER, edge=False)
    p.poly([(11, 0), (2, -1.8 - (1 - wind) * 0.6), (-7, 0), (2, 1.8 + (1 - wind) * 0.6)], BLACK, edge=False)
    if f == 6:
        for i in range(12):
            p.oval(*on(i * math.tau / 12, 33), 1.6, 1.6, WHITE, edge=False)


def magistrate(p, f):
    """The city's judge: a walking tribunal in black plate, two light glaives, a halo of drones."""
    s = step_of(f)
    k = swell(f)
    cast = f == 6
    for side in (-1, 1):
        p.limb((-6, side * 12), (8 + s * 9 * side, side * 14), 9, 7, IRON)
    for y, d in ((-20, 38), (-10, 48), (0, 44), (10, 49), (20, 37)):  # a coat in long plates
        p.poly([(0, y * 0.8 - 7), (-d * 0.7, y * 1.15 - 6), (-d, y * 1.25 + s * 2), (-d * 0.7, y * 1.15 + 6), (0, y * 0.8 + 7)], BLACK)
        p.limb((-6, y * 0.9), (-d * 0.85, y * 1.2 + s * 1.6), 0.9, 0.7, GLOW, edge=False)
    p.poly([(16, -14), (20, 0), (16, 14), (2, 27), (-16, 24), (-20, 0), (-16, -24), (2, -27)], PLATE)
    p.poly([(12, -10), (15, 0), (12, 10), (-8, 13), (-13, 0), (-8, -13)], BLACK)
    for i in range(3):
        p.limb((8 - i * 7, -8), (8 - i * 7, 8), 1.0, 1.0, GLOW, edge=False)
    for side in (-1, 1):
        hand = (24 + (14 if cast else 0) - k * 12, side * (34 + k * 8 - (16 if cast else 0)))
        p.limb((-2, side * 28), hand, 7, 5, IRON)
        a = side * (0.5 + k * 1.1 - (1.1 if cast else 0))
        tip, tail = on(a, 34, *hand), on(a + math.pi, 20, *hand)
        p.limb(tail, on(a, 8, *hand), 2.0, 2.0, GUN)
        p.limb(on(a, 6, *hand), tip, 3.6, 1.0, GLOW, shade=False)
        p.limb(on(a, 8, *hand), on(a, 31, *hand), 1.5, 0.5, WHITE, edge=False)
        p.oval(*hand, 5, 5, PLATE)
        for j, (r, c) in enumerate(((15, PLATE), (11, IRON), (6, PLATE))):  # stacked shoulder plates
            p.poly([on(side * (1.57 + t), r, -4, side * 27) for t in (-1.9, -1.0, 0, 1.0, 1.9, 3.1)], c)
        spikes(p, [(-6, side * 33, side * 2.1, 17), (2, side * 36, side * 1.5, 13)], BONE, 3)
    for i in range(6):  # the halo: six slabs of law, turning
        a = i * math.tau / 6 + f * 0.13 + 0.3
        q = on(a, 27 + k * 5, -2)
        p.poly([on(a + 1.57, 7, *q), on(a, 4, *q), on(a - 1.57, 7, *q), on(a + math.pi, 3, *q)], GUN)
        p.limb(on(a + 1.57, 4, *q), on(a - 1.57, 4, *q), 0.9, 0.9, VISOR, edge=False, shade=False)
    p.poly([(23, -4), (23, 4), (16, 11), (4, 11), (-5, 5), (-5, -5), (4, -11), (16, -11)], PLATE)
    p.poly([(27, 0), (17, 3), (-8, 2), (-13, 0), (-8, -2), (17, -3)], BONE)
    for side in (-1, 1):
        p.poly([(24, side * 2.4), (21, side * 9), (15, side * 10), (18, side * 3)], BLACK)
        p.limb((21.5, side * 3.4), (18.5, side * 8.6), 1.5, 1.1, VISOR, edge=False, shade=False)
        p.limb((4, side * 9), (-10, side * 17), 3, 0.5, BONE)


def devourer(p, f):
    """The thing under the sand: a well of teeth, a crown of mandibles, plate after plate behind it."""
    s = step_of(f)
    k = swell(f)
    cast = f == 6
    dust = ramp("8c6c48", "c09c6c", "5c4430")
    for i in range(20):
        p.oval(*on(i * math.tau / 20 + f * 0.05, 46 + (i * 7 % 5) * 2, -8), 7 - i % 3, 5, dust, edge=False)
    for i, (x, r) in enumerate(((-54, 14), (-46, 19), (-36, 24), (-25, 28), (-13, 31), (-1, 32))):
        y = math.sin(i * 0.9 + f * math.pi / 2) * (5 - i) * 0.9
        p.oval(x, y, 11, r, HUSK)
        p.limb((x + 1, y - r * 0.6), (x + 1, y + r * 0.6), 2.2, 2.2, SLAG, edge=False)
        spikes(p, [(x - 2, y + side * r * 0.86, side * 2.3, 13) for side in (-1, 1)] + [(x, y, math.pi, 13)], BONE, 3)
    x = 14 - k * 6 + (8 if cast else 0)
    gape = 1 + k * 0.3 + cast * 0.22
    for i in range(6):  # mandibles
        a = (i + 0.5) * math.tau / 6
        root, knee = on(a, 25, x), on(a + 0.16, 41 * gape, x)
        p.limb(root, knee, 7.6, 5.4, HUSK)
        p.limb(knee, on(a + 0.75, 41 * gape, x), 5.4, 0.6, BONE)
    p.oval(x, 0, 29, 30, HUSK, n=24)
    p.oval(x, 0, 24, 25, SLAG, n=24)
    p.oval(x, 0, 21.5, 22.5, BLACK, n=24)
    teeth(p, 23, 13, 15, BONE, x, 0, f * 0.05)
    teeth(p, 15, 7.6, 11, BONE, x, 0, 0.3 - f * 0.05)
    p.oval(x, 0, 6 + k * 3, 6 + k * 3, MOLTEN, edge=False)
    p.oval(x, 0, 2.8 + k * 2, 2.8 + k * 2, HOTTEST, edge=False)
    for i in range(6):  # a ring of small eyes between the mandibles
        p.oval(*on(i * math.tau / 6, 26.6, x), 2.4, 2.4, HOTTEST if i % 2 else AMBER, edge=False)


def kraken(p, f):
    """What the platforms were built above: a hooded skull, eight arms, a storm behind the eyes."""
    k = swell(f)
    cast = f == 6
    for i in range(8):
        a = (i + 0.5) * math.tau / 8
        curl = math.sin(f * math.pi / 2 + i * 1.7) * 0.22 + (0.35 if i % 2 else -0.35) * (1 - k)
        last, w = on(a, 18), 8.4
        for j in range(1, 7):
            d = 18 + j * (7.8 + cast * 0.9 - k * 1.2)
            here = on(a + curl * (j / 6) ** 1.5 * 2.2, d)
            p.limb(last, here, w, w - 1.3, SHELL)
            p.oval(*here, 1.9, 1.9, BONE if j % 2 else CYAN, edge=False)
            last, w = here, w - 1.3
        p.poly([on(a + curl * 2.6, 9, *last), on(a + 1.4, 3, *last), on(a - 1.4, 3, *last)], BONE)
    p.poly([(20, -20), (26, 0), (20, 20), (-4, 30), (-34, 18), (-46, 0), (-34, -18), (-4, -30)], SHELL)  # the hood
    p.poly([(8, -18), (13, 0), (8, 18), (-10, 21), (-30, 11), (-38, 0), (-30, -11), (-10, -21)], TIDE)
    spikes(p, [(-8 - i * 9, side * (24 - i * 4), side * 2.2, 13) for i in range(3) for side in (-1, 1)], BONE, 3)
    for i in range(4):
        x = 4 - i * 10
        for side in (-1, 1):
            p.limb((x, 0), (x - 7, side * (14 - i * 2.4)), 1.5, 0.7, CYAN, edge=False)
    p.limb((8, 0), (-36, 0), 2.4, 1.2, SHELL)
    p.oval(-14, 0, 5 + k * 3, 5 + k * 3, CYAN)
    p.oval(-14, 0, 2.4 + k * 2, 2.4 + k * 2, WHITE, edge=False)
    p.oval(22, 0, 10 + k * 2, 11 + k * 3, BLACK)
    teeth(p, 11 + k * 2.4, 5, 9, BONE, 22, 0, 0.35)
    for side in (-1, 1):
        p.poly([(22, side * 11), (14, side * 20), (4, side * 21), (8, side * 12)], SHELL)
        p.poly([(20, side * 12.4), (13, side * 18), (8, side * 17), (12, side * 12.6)], BLACK)
        p.limb((18.5, side * 12.8), (10, side * 16.8), 2.2, 1.6, GLOW, edge=False, shade=False)
        p.limb((14, side * 20), (30, side * 27), 3.4, 0.5, BONE)


ACTORS = (("urn", 40, 12, urn),) + tuple((fn.__name__, size, 8, fn) for size, fns in (
    (144, (sovereign, matriarch, tyrant, mother, unmade)), (164, (magistrate, devourer, kraken))) for fn in fns)
