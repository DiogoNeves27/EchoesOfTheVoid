"""Screens made of chipped enamel, tags and dials. python ui.py   writes ../showcase/ui/<screen>.html and their pictures"""
import math
import os
import random

import foes
import heroes
import ink
from arms import dronefig, hornet, mine, shard
from finds import FINDS
from ink import Fig, Img, Lit, Mat, Pose, chain, hsh, noise, on, rgb
from places import box, ragged

OUT = "../showcase/ui"
T = math.tau
GREEN, BLACK, OCHRE, CREAM, BRICK, SLATE = "2c4640", "22262a", "c8922e", "d8cca8", "7c3c30", "34465c"
made = {}


def paint(name, w, h, how):
    """One small picture, made once."""
    if name not in made:
        im = Img(w, h)
        for y in range(h):
            for x in range(w):
                c = how(x, y)
                if c:
                    im.put(x, y, tuple(int(max(0, min(255, v))) for v in c))
        im.save(f"{OUT}/img/{name}.png")
        made[name] = (w, h)
    return f"img/{name}.png"


def enamel(w, h, hexa, seed=1, wear=0.5, bolts=True, cut=0, hole=False):
    """Vitreous enamel on iron: even colour, a rolled edge, and chips where people have knocked it."""
    base, iron, rust = rgb(hexa), rgb("1c1a1c"), rgb("7c4a30")
    screws = [(5, 5), (w - 6, 5), (5, h - 6), (w - 6, h - 6)] if bolts and w > 26 and h > 18 else []
    def f(x, y):
        e = min(x, y, w - 1 - x, h - 1 - y)
        if cut:
            e = min(e, (x + y - cut) * 0.7, (w - 1 - x + y - cut) * 0.7)
        elif e == 0 and (x in (0, w - 1)) and (y in (0, h - 1)):
            return None
        if e < 0:
            return None
        if hole and math.hypot(x - w / 2, y - 7) < 4.6:
            return None if math.hypot(x - w / 2, y - 7) < 3 else rgb("8c7a50")
        if e < 1:
            return rgb("0c0c10")
        for sx, sy in screws:
            d = math.hypot(x - sx, y - sy)
            if d < 2.3:
                return rgb("c0b8a4") if x + y < sx + sy else rgb("6c665c") if abs(x - sx - (y - sy)) > 0 else rgb("2c2a2c")
            if d < 3.4:
                return tuple(v * 0.55 for v in base)
        n = noise(x / 5, y / 5, seed) * 0.6 + noise(x / 2, y / 2, seed + 4) * 0.4
        reach = wear * (3.4 if e > 1 else 6) * (1 + 1.6 * noise(x / 19, y / 19, seed + 9))
        near = min([e * 1.0] + [math.hypot(x - sx, y - sy) - 2 for sx, sy in screws])
        if near < reach and n > 0.70:
            return iron if n > 0.76 else rust
        k = 1.0 + (noise(x / 23, y / 23, seed + 2) - 0.5) * 0.14
        if y == 1 or x == 1:
            k += 0.30
        elif y >= h - 2 or x == w - 2:
            k -= 0.32
        if hsh(x // 9, y, seed) > 0.985:
            k += 0.08
        return tuple(v * k for v in base)
    return paint(f"e_{w}x{h}_{hexa}_{seed}_{int(bolts)}{cut}{int(hole)}", w, h, f)


def slot(w, h, hexa="14161a"):
    b = rgb(hexa)
    return paint(f"s_{w}x{h}_{hexa}", w, h, lambda x, y: rgb("060608") if x == 0 or y == 0 else tuple(v * 0.7 for v in b) if x == 1 or y == 1 else rgb("4c4a46") if x == w - 1 or y == h - 1 else b)


def gauge(w, h, k, hexa, marks=10):
    """A sight glass: the level moves behind it, the marks are cut in the plate."""
    c = rgb(hexa)
    def f(x, y):
        if x == 0 or y == 0:
            return rgb("060608")
        if x == w - 1 or y == h - 1:
            return rgb("6c665c")
        if y > h - 5 and (x * marks) % (w - 1) < marks:
            return rgb("0c0c10")
        if x < 1 + (w - 2) * k:
            return tuple(v * (1.3 if y < 3 else 0.72 if y > h - 4 else 1 + (noise(x / 7, y / 2, 3) - 0.5) * 0.2) for v in c)
        return rgb("181a1e")
    return paint(f"g_{w}x{h}_{int(k * 100)}_{hexa}", w, h, f)


def notches(n, most, hexa="e8c468"):
    """Levels are filed into the edge, so a full tool looks like a key."""
    return paint(f"n_{n}_{most}_{hexa}", most * 5, 5, lambda x, y: None if x % 5 == 4 else rgb("0c0c10") if x % 5 == 3 or y == 4 else (rgb(hexa) if x // 5 < n else rgb("3c3a38")))


ICONS = {}


def icon(name, size=36, turn=-math.pi / 4):
    def keep(fn):
        ICONS[name] = (fn, size, turn)
        return fn
    return keep


@icon("arc")
def f(p):
    p.tube([(-15, 0), (-7, 0)], 1.8, foes.WOO, 4, smooth=False)
    p.tube([(-7, -4), (-7, 4)], 1.5, foes.BRA, 6, smooth=False)
    p.plate([(-6, -2.4), (11, -2.4), (16, 0.8), (11, 2), (-6, 2)], foes.CHR, 4, 1)


@icon("glaive", 40)
def f(p):
    for k in range(3):
        a = k * T / 3
        p.plate([on(a, 5), on(a + 0.5, 15), on(a + 1.3, 17), on(a + 1.2, 11), on(a + 1.5, 5)], foes.CHR, 4 + k, 1.4)
    p.oval(0, 0, 5, 5, foes.BRA, 9)


@icon("scythe")
def f(p):
    p.tube([(-13, 9), (0, 0), (11, -5)], 1.4, foes.WOO, 4)
    p.plate([(10, -8), (15, -1), (12, 10), (3, 14), (8, 7), (9, 0)], foes.CHR, 8, 1.4, True)


@icon("wrath")
def f(p):
    for k in range(7):
        p.tube([on(k * T / 7, 5), on(k * T / 7 + 0.3, 11 + k % 3 * 2)], [2.6, 0.8], Mat("iron", "b85c3c", "6c3434", 0.3, 3), 3)
    p.oval(0, 0, 6, 6, foes.IRO, 6)
    p.lamp(0, 0, 2.6, Lit("ff9a4c"))


@icon("storm")
def f(p):
    p.tube([(-12, 0), (12, 0)], 4.6, Mat("wax", "d8d0c0"), 3, smooth=False)
    for x in range(-9, 11, 4):
        p.line([(x, -5), (x, 5)], "b86c40", 2)
    p.tube([(12, 0), (16, 0)], 1.6, foes.COP, 4, smooth=False)


@icon("bow", 42)
def f(p):
    p.tube([(-15, 0), (15, 0)], 1.7, foes.IRO, 6, smooth=False)
    p.tube([(5, -14), (11, -7), (12, 0), (11, 7), (5, 14)], [1, 1.8, 2.2, 1.8, 1], Mat("iron", "7ca8d4"), 8)
    p.line([(5, -14), (-8, 0), (5, 14)], "dcecf8")


@icon("anvil", 40, 0)
def f(p):
    p.plate([(-14, -8), (12, -8), (15, -3), (6, 1), (6, 6), (11, 11), (-11, 11), (-6, 6), (-6, 1), (-12, -2)], Mat("iron", "7c8094", "a05c38", 0.24, 4), 4, 2.4)


@icon("gate", 40, 0)
def f(p):
    for k in range(3):
        box(p, -9 + k * 9, 0, 8.4, 25, foes.WOO, 4, 1.4)
    for y in (-8, 8):
        box(p, 0, y, 29, 4, foes.IRO, 8, 1)


@icon("sight")
def f(p):
    p.oval(0, 0, 12, 12, foes.BRA, 3, high=0.3)
    p.oval(0, 0, 9, 9, Mat("glass", "5c94a4"), None, high=0.4)
    p.line([(-9, 0), (9, 0)], "1c2430")
    p.line([(0, -9), (0, 9)], "1c2430")


@icon("boot", 36, 0)
def f(p):
    p.plate([(-7, -13), (3, -13), (4, 0), (13, 5), (13, 11), (-8, 11)], foes.LEA, 4, 2.6, True, puff=0.6)
    p.plate([(-8, 9), (13, 9), (13, 13), (-8, 13)], foes.INK, 7, 1)


@icon("ward", 36, 0)
def f(p):
    p.plate([(0, -14), (11, -9), (10, 3), (0, 14), (-10, 3), (-11, -9)], foes.PLA, 4, 3)
    p.line([(0, -11), (0, 11)], "c8922e", 2)


@icon("heart", 36, 0)
def f(p):
    p.plate([(0, 12), (-11, 1), (-10, -8), (-4, -10), (0, -5), (5, -10), (11, -7), (10, 2)], Mat("stone", "a45c54", "6c4448", 0.3, 4), 4, 3.4, True, puff=0.6)
    p.seam([(1, -5), (-2, 0), (2, 4), (0, 10)])


@icon("pull", 36, 0)
def f(p):
    p.tube([(8, -9), (-3, -9), (-10, 0), (-3, 9), (8, 9)], 4, Mat("iron", "8c4c4c"), 4)
    for y in (-9, 9):
        p.tube([(7, y), (12, y)], 4, foes.CHR, 5, smooth=False)


@icon("lens", 36, 0)
def f(p):
    p.oval(-2, -2, 11, 11, foes.IRO, 3, high=0.3)
    p.oval(-2, -2, 8, 8, Mat("glass", "e8c468"), None, high=0.9)
    p.tube([(7, 7), (14, 14)], 2.4, foes.WOO, 3, smooth=False)


@icon("bell", 36, 0)
def f(p):
    p.oval(0, 0, 13, 13, foes.BRZ, 3, high=0.7)
    p.oval(0, 0, 8, 8, foes.BRZ, None, high=0.5)
    p.oval(0, 0, 3, 3, foes.BRZ, None)


@icon("skull", 36, 0)
def f(p):
    p.oval(0, -2, 11, 10, foes.BOA, 3, high=0.8)
    box(p, 0, 9, 11, 7, foes.BOA, 5, 1.6)
    for x in (-5, 5):
        p.pit([(x - 3, -3), (x + 3, -3), (x + 2, 3), (x - 2, 3)])


@icon("crown", 36, 0)
def f(p):
    p.plate([(-13, 9), (-14, -7), (-6, 0), (-1, -12), (5, 0), (14, -9), (12, 9)], foes.BRA, 4, 2)


@icon("beacon", 36, 0)
def f(p):
    p.oval(0, 2, 11, 10, Mat("stone", "8c8c80"), 2)
    p.oval(0, 0, 7, 7, foes.IRO, 8, high=0.4)
    p.lamp(0, 0, 4, Lit("ffb860"))


@icon("cloud", 40, 0)
def f(p):
    for x, y, r in ((-7, 2, 8), (6, 3, 8), (0, -5, 9)):
        p.oval(x, y, r, r * 0.8, foes.CLD, 3, high=0.8)
    p.line([(2, 4), (-2, 9), (3, 11), (0, 16)], Lit("fff48c"))


@icon("mark", 36, 0)
def f(p):
    p.plate(ragged(12, 8, 3, 0.15), Mat("stone", "7c7c74", "4a6c44", 0.3, 4), 3, 3)
    p.line([(-5, 0), (-1, 5), (7, -5)], "e8c468", 2)


for k_, big in (("drone", False),):
    ICONS[k_] = (dronefig(big), 40, -0.5)
ICONS["mine"] = (mine, 32, 0.3)
ICONS["shard"] = (shard(12), 36, -0.8)
for k_, b_ in FINDS.items():
    ICONS["f_" + k_] = (b_["draw"], b_["size"], 0)


def pic(name):
    if "i_" + name not in made:
        if name[:2] == "h_":
            p = Fig(104, math.pi / 2, heroes.DARK, heroes.SUN)
            heroes.HEROES[name[2:]]["draw"](p, Pose(t=0.1))
        else:
            fn, size, turn = ICONS[name]
            p = Fig(size, turn, "14181c", "f4ecd0")
            fn(p)
        im = p.render()
        im.save(f"{OUT}/img/i_{name}.png")
        made["i_" + name] = (im.w, im.h)
    return f"img/i_{name}.png", made["i_" + name]


# ---- laying out
class Page:
    def __init__(self, name, title, w=1280, h=720, back=None, shade=0.0, k=2):
        self.name, self.title, self.w, self.h, self.k, self.out = name, title, w, h, k, []
        if back:
            self.out.append(f'<img class="px" alt="" src="{back[0]}" style="left:{back[1]}px;top:{back[2]}px;width:{back[3]}px">')
        if shade:
            self.out.append(f'<i style="inset:0;background:rgba(12,14,16,{shade})"></i>')

    def img(self, src, x, y, w, h, more=""):
        self.out.append(f'<img class="px" alt="" src="{src}" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;{more}">')

    def plate(self, x, y, w, h, hexa=GREEN, seed=1, tag="div", **how):
        self.img(enamel(w // self.k, h // self.k, hexa, seed, **how), x, y, w, h)

    def slot(self, x, y, w, h, hexa="14161a"):
        self.img(slot(w // self.k, h // self.k, hexa), x, y, w, h)

    def icon(self, name, cx, cy, k=None, more=""):
        src, (w, h) = pic(name)
        k = k or self.k
        self.img(src, round(cx - w * k / 2), round(cy - h * k / 2), w * k, h * k, more)

    def text(self, x, y, size, words, cls="", w=None, colour=None):
        self.out.append(f'<p class="{cls}" style="left:{x}px;top:{y}px;font-size:{size}px;{f"width:{w}px;" if w else ""}{f"color:{colour};" if colour else ""}">{words}</p>')

    def button(self, x, y, w, h, words, hexa=OCHRE, size=26, seed=5, key=""):
        self.plate(x, y, w, h, hexa, seed)
        self.out.append(f'<button style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;font-size:{size}px;color:{"#17140c" if hexa in (OCHRE, CREAM) else "#e8dcb8"}">{words}{f"<kbd>{key}</kbd>" if key else ""}</button>')

    def save(self):
        with open(f"{OUT}/{self.name}.html", "w", encoding="utf-8") as f:
            f.write(f'''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>{self.title}</title><link rel="stylesheet" href="ui.css"></head>
<body><main style="width:{self.w}px;height:{self.h}px"><h1 class="far">{self.title}</h1>
''' + "\n".join(self.out) + "\n</main></body></html>\n")


CSS = """@font-face{font-family:Plate;src:url(fonts/BarlowCondensed-SemiBold.ttf);font-weight:600}
@font-face{font-family:Plate;src:url(fonts/BarlowCondensed-Bold.ttf);font-weight:700}
@font-face{font-family:Dial;src:url(fonts/B612-Regular.ttf);font-weight:400}
@font-face{font-family:Dial;src:url(fonts/B612-Bold.ttf);font-weight:700}
*{margin:0;box-sizing:border-box}
body{background:#101214}
main{position:relative;overflow:hidden;background:#15181a;color:#e4d9b8;font-family:Dial,sans-serif}
main>*{position:absolute}
.px{image-rendering:pixelated}
.far{width:1px;height:1px;overflow:hidden;clip-path:inset(50%)}
p{line-height:1.32}
.sign{font-family:Plate,sans-serif;font-weight:600;line-height:1.02}
.big{font-family:Plate,sans-serif;font-weight:700;line-height:.96}
.num{font-weight:700;font-variant-numeric:tabular-nums}
.mid{text-align:center}.end{text-align:right}
.ink{color:#1c1910}.dim{color:#b9b196}.lit{color:#f0c860}
.rim{text-shadow:2px 0 #0c0e10,-2px 0 #0c0e10,0 2px #0c0e10,0 -2px #0c0e10}
button{background:none;border:0;font-family:Plate,sans-serif;font-weight:700;cursor:pointer;touch-action:manipulation}
button:hover{filter:brightness(1.15)}button:active{transform:translateY(2px)}button:focus-visible{outline:3px solid #f0c860;outline-offset:3px}
kbd{font:700 15px Dial,sans-serif;margin-left:12px;padding:2px 7px;border:2px solid currentColor}
"""


def title():
    p = Page("title", "Title screen", back=("../places/nadir.png", -330, -190, 1920))
    p.out.append('<i style="inset:0;background:linear-gradient(90deg,rgba(10,10,16,.78),rgba(10,10,16,.3) 45%,transparent 70%)"></i>')
    p.plate(64, 56, 344, 44, BLACK, 3)
    p.text(64, 62, 30, "Echoes of the", "sign mid", 344)
    for i, c in enumerate("VOID"):
        p.plate(64 + i * 88, 104, 80, 116, OCHRE if i != 2 else BLACK, 11 + i, wear=0.9)
        p.text(64 + i * 88, 108, 112, c, "big mid", 80, "#17140c" if i != 2 else "#4a4740")
    p.text(64, 228, 19, "Sixteen worlds went dark.<br>The staff stayed on.", "rim", 420)
    p.button(64, 288, 344, 68, "Play", OCHRE, 38, 21)
    for i, w in enumerate(("Sanctum", "Achievements", "Records", "Settings", "Quit")):
        p.button(64, 368 + i * 52, 260, 46, w, GREEN, 25, 31 + i)
    p.plate(948, 634, 308, 64, BLACK, 8, bolts=False)
    for x, a, b in ((964, "1840", "relics"), (1056, "0", "journeys won"), (1156, "48 / 75", "achievements")):
        p.text(x, 640, 23, a, "num lit")
        p.text(x, 670, 13, b, "dim")
    p.save()


def hud(boss=False):
    p = Page("hud", "In play, PC", back=("hud_scene.png", 0, 0, 1280))
    p.plate(16, 14, 372, 96, GREEN, 41)
    p.plate(26, 24, 72, 76, BLACK, 42, bolts=False)
    p.text(26, 26, 14, "level", "mid dim", 72)
    p.text(26, 42, 46, "29", "big mid lit", 72)
    p.img(gauge(134, 17, 134 / 167, "b4543c"), 108, 26, 268, 34)
    p.text(108, 30, 21, "134 / 167", "num mid rim", 268)
    p.img(gauge(58, 8, 1, "78b4b4", 1), 108, 68, 56, 16)
    p.img(gauge(58, 8, 1, "78b4b4", 1), 170, 68, 56, 16)
    p.text(108, 84, 14, "dash", "dim")
    p.img(gauge(68, 8, 0.19, "c8922e", 4), 240, 68, 136, 16)
    p.text(240, 84, 14, "ultimate", "dim")
    p.text(318, 84, 14, "19%", "num end", 46)
    for i, d in enumerate("4:10"):
        x = 556 + i * 44 - (14 if i > 1 else 0)
        if d == ":":
            p.text(x + 8, 10, 44, ":", "big rim")
        else:
            p.plate(x, 12, 40, 56, BLACK, 60 + i, bolts=False)
            p.text(x, 14, 48, d, "big mid", 40)
            p.out.append(f'<i style="left:{x}px;top:39px;width:40px;height:2px;background:#08090a"></i>')
    p.plate(536, 78, 208, 40, CREAM, 71, bolts=False, wear=0.3)
    p.text(536, 86, 18, "Beacons lit: 1 of 4", "ink mid", 208)
    p.plate(1068, 14, 196, 222, GREEN, 43)
    p.slot(1080, 28, 172, 130, "1c2420")
    for x, y, w, h in ((1096, 44, 60, 34), (1150, 60, 70, 60), (1100, 104, 48, 38), (1200, 40, 40, 30)):
        p.out.append(f'<i style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;background:#46584e"></i>')
    for x, y, c in ((1112, 58, "#f0c860"), (1212, 52, "#c8c0a4"), (1116, 120, "#c8c0a4"), (1180, 88, "#7ff0e8")):
        p.out.append(f'<i style="left:{x}px;top:{y}px;width:8px;height:8px;background:{c}"></i>')
    p.text(1084, 166, 15, "felled", "dim")
    p.text(1160, 162, 22, "2155", "num end", 88)
    p.text(1084, 200, 15, "motes", "dim")
    p.text(1160, 196, 22, "23", "num end lit", 88)
    p.plate(16, 634, 316, 72, BLACK, 44)
    for i, (n, l) in enumerate((("bow", 7), ("storm", 8), ("anvil", 6), ("arc", 4), ("gate", 2))):
        p.slot(28 + i * 60, 642, 52, 44)
        p.icon(n, 54 + i * 60, 662, 1)
        p.img(notches(l, 8), 28 + i * 60, 690, 52, 7)
    p.plate(344, 646, 268, 60, BLACK, 45)
    for i, (n, l) in enumerate((("sight", 3), ("boot", 2), ("ward", 3), ("pull", 1), ("bell", 2))):
        p.icon(n, 376 + i * 50, 668, 1)
        p.img(notches(l, 5, "a8c0b0"), 358 + i * 50, 690, 36, 7)
    p.save()


def cards():
    p = Page("cards", "Level up, PC", back=("hud_scene.png", 0, 0, 1280), shade=0.72)
    p.text(0, 28, 54, "Level 29", "big mid", 1280)
    p.text(0, 86, 20, "Take one", "mid dim", 1280)
    p.out.append('<i style="left:130px;top:134px;width:1020px;height:8px;background:#8c8474;border-bottom:3px solid #2c2a28"></i>')
    data = (("Evolution", "Eclipse Glaive", "The blade never stops. A full wheel of steel that sheds crescents.", "Arc Blade becomes this", OCHRE, "glaive", 0, "1"),
            ("New weapon", "Pale Scythe", "Goes out, turns on the spot, and takes the nearly dead.", "Later evolves with Old Maps", CREAM, "scythe", 1, "2"),
            ("Discipline: Voidborn", "Deep Wrath", "Your ultimate fills 12% faster and hits 15% harder.", "Lets Storm Orb evolve", CREAM, "wrath", 1, "3"))
    for i, (kind, name, line, foot, hexa, pic_, lvl, key) in enumerate(data):
        x, y = 160 + i * 330, 158 + (0 if i else 10)
        p.out.append(f'<i style="left:{x + 148}px;top:140px;width:4px;height:{y - 118}px;background:#c0b8a4"></i>')
        p.plate(x, y, 300, 408, hexa, 81 + i, bolts=False, cut=16, hole=True, wear=0.35)
        p.text(x, y + 32, 19, kind, "mid ink", 300)
        p.slot(x + 30, y + 62, 240, 128, "20282a")
        if not i:
            p.icon("arc", x + 78, y + 126, 2, "opacity:.55")
            p.text(x + 110, y + 104, 34, "&rarr;", "mid", 30)
            p.icon("glaive", x + 196, y + 126, 3)
        else:
            p.icon(pic_, x + 150, y + 126, 3)
        p.text(x + 20, y + 200, 38, name, "big mid ink", 260)
        p.text(x + 26, y + 246, 18, line, "mid ink", 248)
        if lvl:
            p.img(notches(1, 8 if i == 1 else 5, "7c3c30"), x + (110 if i == 1 else 125), y + 334, 80 if i == 1 else 50, 10)
        p.text(x + 20, y + 354, 16, foot, "mid ink", 260)
        p.text(x + 12, y + 374, 17, key, "num ink")
    p.button(392, 616, 236, 56, "Reroll, 2 left", GREEN, 26, 91, "R")
    p.button(652, 616, 236, 56, "Banish, 2 left", GREEN, 26, 92, "X")
    p.save()


def planet():
    p = Page("planet", "Choosing a level, PC", back=("../places/orrery.png", 0, 0, 1280), shade=0.62)
    p.plate(24, 22, 392, 676, GREEN, 101)
    p.text(48, 40, 17, "You are here", "lit")
    p.text(48, 62, 54, "The Meridian", "big")
    p.text(48, 124, 18, "It kept time for the whole galaxy. It has been wrong since the eclipse.", "", 340)
    for i, (a, b) in enumerate((("Danger", "13 of 16"), ("Levels", "6 of 6 known"), ("Tyrant", "The Horologe"), ("Sky", "Stormy"))):
        p.out.append(f'<i style="left:48px;top:{204 + i * 42}px;width:340px;height:2px;background:#1c2e2a"></i>')
        p.text(48, 212 + i * 42, 18, a, "dim")
        p.text(180, 212 + i * 42, 18, b, "num end", 208)
    p.slot(48, 382, 344, 118, "1c2422")
    p.text(64, 390, 18, "The sky joins every fight. Relics up by half.", "lit", 312)
    p.text(64, 446, 18, "Rest costs 12 motes. You hold 32.", "", 312)
    p.img(gauge(172, 14, 1, "b4543c"), 48, 516, 344, 28)
    p.text(48, 518, 18, "167 / 167", "num mid rim", 344)
    p.button(48, 560, 344, 54, "Rest", BLACK, 26, 102)
    p.button(48, 626, 344, 54, "Leave for now", BLACK, 26, 103)
    p.plate(440, 22, 816, 432, BLACK, 104)
    p.text(468, 38, 32, "Route board", "sign")
    p.text(960, 44, 18, "2 of 6 cleared", "end dim", 268)
    pts = {"a": (516, 190), "b": (640, 330), "c": (780, 190), "d": (930, 330), "e": (1040, 190), "f": (1160, 250)}
    for a, b, on_ in (("a", "b", 1), ("b", "c", 1), ("c", "d", 0), ("c", "e", 0), ("d", "e", 0), ("e", "f", 0)):
        (x0, y0), (x1, y1) = pts[a], pts[b]
        l, t = math.hypot(x1 - x0, y1 - y0), math.degrees(math.atan2(y1 - y0, x1 - x0))
        p.out.append(f'<i style="left:{x0}px;top:{y0 - 5}px;width:{l:.0f}px;height:10px;transform-origin:0 50%;transform:rotate({t:.1f}deg);background:{"#c8922e" if on_ else "#3c4244"};border:2px solid #0c0e10"></i>')
    for k, (i, w, s) in {"a": ("mark", "The Outer Rim", 1), "b": ("beacon", "Checkered Works", 1), "c": ("skull", "The Mainspring", 2), "d": ("cloud", "The Hour That Stayed", 0), "e": ("skull", "Escapement", 0), "f": ("crown", "The Clock Face", 0)}.items():
        x, y = pts[k]
        p.plate(x - 38, y - 38, 76, 76, OCHRE if s == 2 else GREEN if s else SLATE, 110 + ord(k), wear=0.4)
        p.icon(i, x, y, 1.5 if False else 2, "" if s else "filter:brightness(.62)")
        p.text(x - 100, y + 44, 17, w, "mid" + ("" if s else " dim"), 200)
        if s == 1:
            p.plate(x + 18, y - 50, 32, 28, CREAM, 130, bolts=False)
            p.text(x + 18, y - 49, 20, "✓", "num mid ink", 32)
    p.plate(440, 470, 816, 228, GREEN, 105)
    p.slot(464, 492, 88, 88)
    p.icon("skull", 508, 536)
    p.text(572, 488, 42, "The Mainspring", "big")
    p.text(572, 534, 18, "Champion hunt", "lit")
    p.text(464, 594, 18, "Fell the champions, then their master, Mainspring Mave. Pays a chest and motes.", "", 440)
    p.text(464, 654, 16, "Marks: cleared, never below 60% health, miniboss unhurt", "dim", 520)
    p.button(1000, 604, 232, 70, "Enter", OCHRE, 40, 106)
    p.save()


def sanctum():
    p = Page("sanctum", "The Sanctum, PC", back=("../places/archive.png", 0, 0, 1280), shade=0.7)
    p.plate(24, 20, 1232, 84, BLACK, 141)
    p.text(48, 32, 50, "The Sanctum", "big")
    p.text(330, 46, 18, "What you buy here stays, for every hero, on every journey.", "dim", 620)
    p.icon("f_frag3", 1078, 62)
    p.text(1100, 42, 34, "1840", "num lit end", 126)
    for i, w in enumerate(("Arms", "Body", "Stride", "Fortune", "Rift")):
        p.button(24 + i * 248, 116, 240, 50, w, OCHRE if not i else GREEN, 28, 150 + i)
    data = (("shard", "Honed Crystals", "+6% damage", 2, 5, "240", ""), ("storm", "Steady Hands", "Weapons work 3% faster", 2, 5, "360", ""), ("arc", "Keen Edge", "+3% critical chance", 1, 5, "240", ""),
            ("lens", "Wide Arc", "Everything reaches 5% wider", 0, 5, "90", ""), ("crown", "Giant's Bane", "+6% on champions and bosses", 1, 4, "", "Needs Honed Crystals 3"), ("anvil", "Second Nature", "Your weapon starts a level higher", 2, 2, "", "Needs Steady Hands 3"))
    for i, (ic, n, l, a, b, c, need) in enumerate(data):
        x, y = 24 + i % 2 * 620, 180 + i // 2 * 148
        p.plate(x, y, 612, 138, GREEN if not need else SLATE, 160 + i)
        p.slot(x + 18, y + 18, 102, 102, "1c2624")
        p.icon(ic, x + 69, y + 69, 2, "filter:brightness(0) opacity(.45)" if need else "")
        p.text(x + 138, y + 14, 34, n, "sign")
        p.text(x + 138, y + 52, 18, l, "", 330)
        p.img(notches(a, b), x + 138, y + 92, b * 20, 20)
        if c:
            p.plate(x + 476, y + 38, 112, 62, CREAM, 170 + i, bolts=False, wear=0.3)
            p.text(x + 476, y + 50, 28, c, "num mid ink", 112)
        else:
            p.text(x + 452, y + 44, 17, need, "end lit", 136)
    p.button(24, 640, 220, 60, "Back", BLACK, 28, 180)
    p.button(976, 640, 280, 60, "Play", OCHRE, 34, 181)
    p.save()


def settings():
    p = Page("settings", "Graphics settings, PC", back=("../places/ember.png", 0, 0, 1280), shade=0.72)
    p.plate(24, 20, 1232, 76, BLACK, 191)
    p.text(48, 28, 50, "Settings", "big")
    for i, w in enumerate(("Sound", "Play", "Picture")):
        p.button(660 + i * 196, 32, 186, 50, w, OCHRE if i == 2 else GREEN, 27, 192 + i)
    rows = (("Preset", ("Light", "Balanced", "Full"), 2, "Sets the six rows below in one go"), ("Lighting", ("Off", "Lamps", "All"), 2, "All: shots and blasts light the ground"), ("Shadows", ("Off", "Simple", "Cast"), 2, "Cast: walls and big foes block light"),
            ("Particles", ("Few", "Half", "All"), 2, "Sparks, splinters, dust, soot"), ("Weather", ("Off", "On"), 1, "Rain, snow, spores, haze"), ("Surface light", ("Off", "On"), 1, "Bosses and landmarks catch light by shape"),
            ("After-effects", ("Off", "On"), 1, "Colour of the hour, darker edges"), ("Frame limit", ("60", "120", "144", "None"), 2, "Match your screen, or lower it for quiet"))
    p.plate(24, 108, 860, 520, GREEN, 196)
    for i, (n, o, at, l) in enumerate(rows):
        y = 124 + i * 61
        if i:
            p.out.append(f'<i style="left:46px;top:{y - 5}px;width:816px;height:2px;background:#1c2e2a"></i>')
        p.text(46, y, 27, n, "sign")
        p.text(46, y + 29, 15, l, "dim", 420)
        w = 372 // len(o)
        for k, v in enumerate(o):
            p.plate(490 + k * w, y + 3, w - 6, 44, OCHRE if k == at else BLACK, 200 + i * 5 + k, bolts=False, wear=0.35)
            p.text(490 + k * w, y + 12, 18, v, "mid num" + (" ink" if k == at else " dim"), w - 6)
    p.plate(900, 108, 356, 250, BLACK, 197)
    p.out.append('<div style="left:916px;top:124px;width:324px;height:182px;overflow:hidden"><img class="px" alt="" src="../places/ember.png" style="position:absolute;left:-330px;top:-180px;width:1280px"></div>')
    p.text(916, 316, 16, "Seen as it will look", "dim", 324)
    p.plate(900, 370, 356, 258, GREEN, 198)
    for i, (a, b) in enumerate((("Window", "Full screen"), ("Resolution", "3440 × 1440"), ("Pixel size", "4 × 4, exact"), ("VSync", "On"), ("Frame counter", "Off"))):
        p.text(922, 388 + i * 46, 18, a, "dim")
        p.text(1050, 388 + i * 46, 18, b, "num end", 184)
        if i:
            p.out.append(f'<i style="left:922px;top:{379 + i * 46}px;width:312px;height:2px;background:#1c2e2a"></i>')
    p.button(24, 644, 220, 58, "Back", BLACK, 28, 199)
    p.button(976, 644, 280, 58, "Undo changes", BLACK, 26, 190)
    p.save()


def phone():
    p = Page("phone_hud", "In play, phone", 780, 360, ("phone_scene.png", 0, 0, 780), k=1)
    p.plate(10, 8, 214, 52, GREEN, 241)
    p.plate(16, 14, 40, 40, BLACK, 242, bolts=False)
    p.text(16, 17, 28, "29", "big mid lit", 40)
    p.img(gauge(156, 20, 0.8, "b4543c"), 62, 14, 156, 20)
    p.text(62, 15, 14, "134 / 167", "num mid rim", 156)
    p.img(gauge(74, 11, 1, "78b4b4", 2), 62, 40, 74, 12)
    p.img(gauge(74, 11, 0.19, "c8922e", 4), 142, 40, 76, 12)
    for i, n in enumerate(("bow", "storm", "anvil", "arc")):
        p.slot(10 + i * 38, 66, 34, 34)
        p.icon(n, 27 + i * 38, 83, 0.8 if False else 1, "clip-path:inset(1px)")
    p.plate(346, 8, 88, 34, BLACK, 243)
    p.text(346, 10, 28, "4:10", "big mid", 88)
    p.plate(326, 46, 128, 24, CREAM, 244, bolts=False, wear=0.3)
    p.text(326, 50, 13, "Beacons: 1 of 4", "mid ink", 128)
    p.plate(648, 8, 74, 60, GREEN, 245, bolts=False)
    p.slot(653, 13, 64, 50, "1c2420")
    for x, y, w, h in ((658, 20, 22, 14), (678, 26, 28, 26), (660, 44, 18, 13)):
        p.out.append(f'<i style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;background:#46584e"></i>')
    p.out.append('<i style="left:690px;top:37px;width:4px;height:4px;background:#7ff0e8"></i>')
    p.button(728, 8, 46, 60, "II", BLACK, 22, 246)
    def knob(cx, cy, r, hexa, word, k=1.0):
        c = rgb(hexa)
        def f(x, y):
            d = math.hypot(x - r + 0.5, y - r + 0.5) / r
            t = math.atan2(y - r, x - r)
            if d > 1:
                return None
            if d > 0.95:
                return rgb("0c0c10")
            if d > 0.84:
                return tuple(v * (1.25 if (x + y) < 2 * r else 0.6) for v in c) if int(t * 9) % 2 else tuple(v * 0.8 for v in c)
            return tuple(v * (1.05 - 0.25 * d + (0.2 if x + y < r * 1.2 and d > 0.76 else 0) + (noise(x / 5, y / 5, 4) - 0.5) * 0.1) for v in c)
        p.img(paint(f"k_{r}_{hexa}", r * 2, r * 2, f), cx - r, cy - r, r * 2, r * 2, f"opacity:{k}")
        if word:
            p.out.append(f'<button style="left:{cx - r}px;top:{cy - r}px;width:{r * 2}px;height:{r * 2}px;font-size:{24 if r > 36 else 20}px;color:{"#17140c" if hexa == OCHRE else "#e8dcb8"}">{word}</button>')
    knob(98, 272, 58, BLACK, "", 0.55)
    knob(112, 262, 26, GREEN, "", 0.9)
    knob(704, 284, 46, GREEN, "Dash")
    knob(612, 312, 32, OCHRE, "Ult")
    p.save()

    p = Page("phone_cards", "Level up, phone", 780, 360, ("phone_scene.png", 0, 0, 780), 0.74, k=1)
    p.text(0, 6, 28, "Level 29", "big mid", 780)
    data = (("Evolution", "Eclipse Glaive", "A full wheel of steel that sheds crescents.", OCHRE, "glaive"), ("New weapon", "Pale Scythe", "Turns on the spot and takes the nearly dead.", CREAM, "scythe"), ("Voidborn", "Deep Wrath", "Ultimate fills 12% faster, hits 15% harder.", CREAM, "wrath"))
    for i, (kind, name, line, hexa, ic) in enumerate(data):
        x = 40 + i * 236
        p.plate(x, 40, 226, 250, hexa, 250 + i, bolts=False, cut=12, hole=True, wear=0.35)
        p.text(x, 58, 15, kind, "mid ink", 226)
        p.slot(x + 24, 80, 178, 78, "20282a")
        p.icon(ic, x + 113, 119, 2)
        p.text(x + 8, 164, 29, name, "big mid ink", 210)
        p.text(x + 14, 198, 15, line, "mid ink", 198)
    p.button(196, 302, 188, 48, "Reroll, 2 left", GREEN, 22, 260)
    p.button(396, 302, 188, 48, "Banish, 2 left", GREEN, 22, 261)
    p.save()


def scenes():
    """The fight behind the screens: a real ground, a crowd, one weapon at work."""
    import places
    from arms import band, bolt, scorch, smear, RUINS_SHADE, RUINS_SUN
    for name, w, h, hx, hy in (("hud_scene", 640, 360, 306, 196), ("phone_scene", 780, 360, 372, 196)):
        g, src = Img(w, h), ink.load("../originals/ground/0.png")
        for y in range(h):
            for x in range(w):
                g.put(x, y, src.get(x if x < 626 else 1251 - x, y))
        rnd = random.Random(4)
        todo = [(places.raw(places.PROPS[n]["draw"], 72, RUINS_SHADE, RUINS_SUN), x, y, 0.8) for n, x, y in (("candles", 186, 102), ("bench", 470, 120), ("bench", 150, 254), ("candles", 500, 270))]
        for i in range(34):
            t, r = rnd.uniform(0, T), rnd.uniform(74, 190)
            x, y = hx + math.cos(t) * r * 1.35, hy + math.sin(t) * r * 0.8
            if not (30 < x < w - 30 and 62 < y < h - 46):
                continue
            role = ("crowd",) * 7 + ("striker", "ranged")
            v = foes.FOES["ruins", role[i % 9]]
            todo.append((places.raw(v["draw"], v["size"], RUINS_SHADE, RUINS_SUN, Pose(t=rnd.random()), round((math.atan2(hy - y, hx - x)) / (T / 8)) * T / 8), x, y, 0.45))
        v = foes.FOES["ruins", "heavy"]
        todo.append((places.raw(v["draw"], v["size"], RUINS_SHADE, RUINS_SUN, Pose(), 2.6), hx + 150, hy + 40, 0.5))
        me = (places.raw(heroes.HEROES["wanderer"]["draw"], 104, heroes.DARK, heroes.SUN, Pose(t=0.1, s=0.5), 0.2), hx, hy, 0.45)
        q = [(hx + 8, hy), (hx + 74, hy - 34), (hx + 126, hy - 62), (hx + 96, hy + 72)]
        places.compose(g, todo + [me], (0.80, 0.86, 0.92), [(186, 102, 80, "ffb060", 0.6), (500, 270, 80, "ffb060", 0.6)] + [(*a, 50, "8cb8ff", 0.4) for a in q[1:]], [scorch(*a, 9, i) for i, a in enumerate(q[1:])],
                       [smear(hx, hy, 26, 50, -0.8, 1.1, ("4c6470", "8cb4bc", "d4f0ec", "ffffff"))] + [bolt(a, b, i + 3) for i, (a, b) in enumerate(zip(q, q[1:]))] + [lambda o: o.blit(me[0][1], hx - 52, hy - 52)]).save(f"{OUT}/{name}.png")


if __name__ == "__main__":
    os.makedirs(OUT + "/img", exist_ok=True)
    with open(OUT + "/ui.css", "w") as f:
        f.write(CSS)
    scenes()
    for fn in (title, hud, cards, planet, sanctum, settings, phone):
        fn()
