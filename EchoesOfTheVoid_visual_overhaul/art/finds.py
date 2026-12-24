"""What lies on the ground: pickups, chests, warnings. python finds.py out_folder"""
import math
import os
import sys

import foes
import ink
from ink import Fig, Img, Lit, Mat, on, load, noise, rgb
from places import box, compose, ragged, raw

T = math.tau
SHADE, SUN = "141c24", "ece8c8"
FINDS = {}


def find(key, name, words, size=40):
    def keep(fn):
        FINDS[key] = dict(name=name, words=words, size=size, draw=fn)
        return fn
    return keep


BR, IR, WD = foes.BRA, foes.IRO, foes.WOO


@find("frag1", "Fragment", "A chip of something that mattered", 16)
def f(p):
    p.plate([(4, 0), (0, -3), (-4, 0), (0, 3)], Mat("glass", "5cc8d0"), 4, 1.2)


@find("frag2", "Large fragment", "Two that stayed together", 20)
def f(p):
    p.plate([(6, -1), (0, -5), (-4, -1), (1, 2)], Mat("glass", "78a0f0"), 5, 1.6)
    p.plate([(2, 2), (-4, 0), (-5, 5), (0, 6)], Mat("glass", "5cc8d0"), 4, 1.4)


@find("frag3", "Great fragment", "Cased in brass by whoever kept it", 26)
def f(p):
    p.plate([(9, 0), (3, -7), (-7, -5), (-8, 4), (1, 8)], BR, 3, 1.4)
    p.plate([(6, 0), (2, -5), (-5, -3), (-5, 3), (1, 5)], Mat("glass", "e8c060"), 6, 2)


@find("magnet", "Magnet", "A lodestone in an iron strap")
def f(p):
    p.tube([(8, -8), (-4, -9), (-10, 0), (-4, 9), (8, 8)], 4.4, Mat("iron", "8c4c4c", "5c3c3c", 0.3, 4), 4)
    for y in (-8, 8):
        p.tube([(7, y), (12, y)], 4.4, foes.CHR, 5, smooth=False)


@find("bomb", "Starburst", "A foundry pot with a short fuse")
def f(p):
    p.oval(-1, 1, 11, 11, IR, 3, high=0.9)
    p.tube([(-9, -4), (8, 7)], 1.4, BR, 14, smooth=False)
    p.tube([(6, -7), (11, -12), (15, -9)], [1.8, 1.4, 1], WD, 12)
    p.lamp(14, -9, 1.6, Lit("ffa850"))


@find("freeze", "Stillness", "A pocket watch, stopped, with frost inside the glass")
def f(p):
    p.oval(0, 0, 11, 11, foes.CHR, 3, high=0.3)
    p.oval(0, 0, 8.4, 8.4, Mat("glass", "b8e0ec"), None, high=0.2)
    p.line([(0, 0), (0, -6)], "2c3448")
    p.line([(0, 0), (4, 2)], "2c3448")
    p.tube([(-11, 0), (-15, 3), (-13, 8)], 1.2, foes.CHR, 3)
    p.oval(0, 0, 1.2, 1.2, foes.CHR, None)


@find("overdrive", "Overdrive", "A governor with its weights thrown wide")
def f(p):
    foes.cog(p, 0, 0, 9, 9, BR, 3)
    for t in (0.4, 2.5, 4.6):
        p.tube([(0, 0), on(t, 12)], 1.4, IR, 8, smooth=False)
        p.oval(*on(t, 13), 3.4, 3.4, Mat("iron", "d8743c", "7c4438", 0.2, 3), 9)
    p.oval(0, 0, 3, 3, BR, 12)


@find("heal", "Mending", "A tin with a bandage and one clean cloth")
def f(p):
    box(p, 0, 0, 21, 17, Mat("iron", "c4c8bc", "8c6c50", 0.24, 4), 3, 2.4)
    p.oval(-3, 0, 5.4, 5.4, Mat("cloth", "ece4d0"), None, high=0.5)
    p.oval(-3, 0, 2, 2, Mat("plain", "8c8474"), None)
    box(p, 7, 0, 5, 12, Mat("cloth", "6cb884"), None, 1)


@find("chest", "Cache", "A soldered crate with a shipping tag. The tag gives the rarity, the crate never changes", 56)
def f(p):
    box(p, 0, 0, 36, 27, WD, 3, 3)
    for x in (-11, 11):
        box(p, x, 0, 5, 30, IR, 9, 1.2)
        p.rivets([(x, -10), (x, 0), (x, 10)])
    box(p, 0, 0, 9, 9, BR, 10, 1.6)
    p.line([(12, 12), (17, 17)], "d8c8a0")
    box(p, 21, 19, 12, 7, Mat("paper", "e8b850"), 3, 0.8, 0.5)


@find("artifact", "Artifact", "Wrapped, tied, and heavier than it looks", 48)
def f(p):
    p.plate([(14, -4), (6, -13), (-10, -11), (-15, 2), (-6, 12), (10, 10)], Mat("cloth", "8c5c6c", "5c3c54", 0.3, 4), 3, 2, True, puff=0.8)
    p.tube([(-12, -6), (0, 0), (11, 7)], 1.4, Mat("bone", "e0d0a8"), 14)
    p.tube([(-6, 11), (0, 0), (5, -12)], 1.4, Mat("bone", "e0d0a8"), 14)
    p.oval(0, 0, 2.4, 2.4, Mat("bone", "e0d0a8"), 17)
    p.lamp(8, -7, 1.6, Lit("d8a8ff"))


def warn(kind, k=0.6):
    """Red is still only for danger, and the marked place is exactly the place that hurts. The way it is drawn says what is coming."""
    red, pale, deep = rgb("e8443c"), rgb("ffb0a0"), rgb("7c2420")
    def f(o):
        cx, cy = o.w // 2, o.h // 2
        for y in range(o.h):
            for x in range(o.w):
                dx, dy = x - cx, y - cy
                d, t = math.hypot(dx, dy), math.atan2(dy, dx) % T
                c = None
                if kind == "fall":  # something lands: a stitched ring and a shadow closing in
                    if abs(d - 42) < 1 and int(t * 42 / 5) % 3 != 0:
                        c = red
                    elif d < 42 and abs(d - 42 * (1 - k * 0.7)) < 1:
                        c = pale
                    elif d < 42 * (1 - k * 0.7):
                        c = "dark"
                elif kind == "line":  # something runs or fires along it: rails with ticks that march
                    if abs(abs(dy) - 13) < 1 and x > 14:
                        c = red
                    elif abs(dy) < 12 and x > 14 and (x + abs(dy)) % 16 < 3:
                        c = red if x < 14 + k * (o.w - 14) else deep
                elif kind == "sweep":  # something swings: a fan with its strokes in the order it will pass
                    a = (math.atan2(dy, dx + 40) + 0.75) / 1.5
                    r = math.hypot(dx + 40, dy)
                    if 0 < a < 1 and 14 < r < 82:
                        if r > 80 or abs(a * 9 - round(a * 9)) * r < 2.4:
                            c = red if a < k else deep
                        if r > 80:
                            c = red
                elif kind == "stay":  # ground that keeps hurting: painted hatching, worn in the middle
                    r = 40 * (0.86 + 0.3 * noise(math.cos(t) * 2 + 5, math.sin(t) * 2 + 5, 2))
                    if abs(d - r) < 1.2:
                        c = red
                    elif d < r and (x + y) % 9 < 2 and noise(x / 4, y / 4, 6) > 0.3:
                        c = deep if d < r * 0.5 else red
                if c == "dark":
                    p = o.get(x, y)
                    o.put(x, y, tuple(int(v * 0.45) for v in p[:3]))
                elif c:
                    o.put(x, y, c)
    return f


if __name__ == "__main__":
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    for k, b in FINDS.items():
        raw(b["draw"], b["size"], SHADE, SUN)[1].save(f"{out}/{k}.png")
    g = load("../originals/ground/0.png")
    for kind in ("fall", "line", "sweep", "stay"):
        im = Img(130, 100)
        for y in range(100):
            for x in range(130):
                im.put(x, y, g.get(x + 380, y + 100))
        compose(im, [], (0.9, 0.92, 0.95), [], (), [warn(kind)]).save(f"{out}/warn_{kind}.png")
    at = [("frag1", 16, 20), ("frag2", 42, 20), ("frag3", 70, 20), ("magnet", 26, 58), ("bomb", 66, 58), ("freeze", 104, 58), ("overdrive", 142, 58), ("heal", 180, 58), ("chest", 128, 22), ("artifact", 180, 20)]
    im = Img(210, 82)
    for y in range(82):
        for x in range(210):
            im.put(x, y, g.get(x + 330, y + 100))
    compose(im, [(raw(FINDS[k]["draw"], FINDS[k]["size"], SHADE, SUN), x, y, 0.6) for k, x, y in at], (0.95, 0.96, 0.98), []).save(f"{out}/all.png")
