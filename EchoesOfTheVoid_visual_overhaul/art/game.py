"""Bakes the approved art into the game's sheets. python game.py planet... | names | marks
A sheet has eight directions down. Across: 0-3 walk, 4-5 gathering, 6 striking, 7-11 falling apart.
Bosses have a second sheet, _x, for when they are wounded; the whole one ends at 6, since nobody dies whole.
_big: champions. _card: small, only the walk, for the records and the planet page."""
import importlib
import json
import math
import os
import sys
from multiprocessing import Pool

import foes
import foes_marrow
import ink
import kin
import look
import roster

OUT = "../../EchoesOfTheVoid_2D/assets/art/"
BEASTS = json.load(open("beasts.json"))  # which kinds live where, from the game
FOE_BIG = 1.35  # marked ones are drawn larger instead of being stretched
LARGE = ("splitter", "sentinel", "mauler", "turret", "pod", "warder", "tollkeeper", "jammer", "welder", "waxer", "nurse", "thunderhead", "raiser", "pendulum", "refractor", "anchorite")
MOVES = [ink.Pose(t=i / 4) for i in range(4)] + [ink.Pose(w=0.5), ink.Pose(w=1.0), ink.Pose(s=1.0)]


def families(planet):
    return BEASTS["families"][planet]


def tone(planet):
    """The shadow and the sun of a planet, as its bosses have them."""
    for f in look.FILES:
        importlib.import_module(f)
    b = next(v for k, v in roster.ALL.items() if k.startswith(planet + "/"))
    return b["shade"], b["sun"]


def subject(name):
    """(size, drawing, shade, sun, is it a boss) of a sheet's name."""
    planet, what = name.split("_")[:2]
    shade, sun = tone(planet)
    for key in (planet + "/" + what, what):
        if key in roster.ALL and (key != what or BEASTS["tyrant"][planet] == what):
            b = roster.ALL[key]
            return b["size"], b["draw"], b["shade"], b["sun"], True
    size, fn = foes_marrow.KINDS[what] if planet == "marrow" and what in foes_marrow.KINDS else kin.pick(planet, what)
    return size, fn, shade, sun, False


def fall(p, im, k):
    """The figure in its own parts, k of the way to the ground: what was near the edge flies furthest, and the small parts vanish first."""
    n, own = p.n, p.own
    parts = {}
    for q in range(n * n):
        if own[q]:
            parts.setdefault(own[q], []).append(q)
    out = ink.Img(n, n)
    taken = {}
    total = sum(len(v) for v in parts.values())
    for i, qs in parts.items():
        if len(qs) < total * 0.004 * k * 3:
            continue
        cx, cy = sum(q % n for q in qs) / len(qs) - n / 2, sum(q // n for q in qs) / len(qs) - n / 2
        a = math.atan2(cy, cx) + (i * 7 % 5 - 2) * 0.22
        d = (math.hypot(cx, cy) * 0.42 + n * 0.05 + i * 13 % 7 * n * 0.006) * (1 - (1 - k) ** 2)
        dx, dy = round(math.cos(a) * d), round(math.sin(a) * d)
        t = (i * 11 % 7 - 3) * 0.22 * k
        co, si = math.cos(t), math.sin(t)
        mine = set(qs)
        mx, my = cx + n / 2, cy + n / 2
        at = [((q % n - mx) * co - (q // n - my) * si + mx, (q % n - mx) * si + (q // n - my) * co + my) for q in qs]
        dx = max(2 - math.floor(min(e[0] for e in at)), min(n - 3 - math.ceil(max(e[0] for e in at)), dx))  # nothing is cut off by its frame
        dy = max(2 - math.floor(min(e[1] for e in at)), min(n - 3 - math.ceil(max(e[1] for e in at)), dy))
        r = int(max(math.hypot(q % n - mx, q // n - my) for q in qs)) + 2
        for y in range(max(0, int(my + dy) - r), min(n, int(my + dy) + r + 1)):
            for x in range(max(0, int(mx + dx) - r), min(n, int(mx + dx) + r + 1)):
                u, v = x - mx - dx, y - my - dy
                xx, yy = round(mx + u * co + v * si), round(my + v * co - u * si)
                if 0 <= xx < n and 0 <= yy < n and yy * n + xx in mine and taken.get(y * n + x, (0, -99))[1] <= p.high[yy * n + xx]:
                    taken[y * n + x] = i, p.high[yy * n + xx]
                    c = im.get(xx, yy)[:3]
                    out.put(x, y, tuple(int(v * (1 - 0.34 * k)) for v in c))
    dark = tuple(int(v * 0.6) for v in ink.rgb(p.shade))
    for y in range(n):
        for x in range(n):
            if y * n + x not in taken and any(b * n + a in taken for a, b in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)) if 0 <= a < n and 0 <= b < n):
                out.put(x, y, dark)
    return out


def figure(size, d, shade, sun, fn, pose, big=1.0, at=(0, 0)):
    p = ink.Fig(size, d * math.pi / 4, shade, sun)
    p.k = big
    p.bx, p.by = at
    fn(p, pose)
    return p, p.render()


def spots(name, x):
    """Every pixel it ever covers when it faces right, from its middle."""
    size, fn, shade, sun, boss = subject(name)
    n = size + 140
    out = set()
    for q in MOVES:
        p = ink.Fig(n, 0.0, shade, sun)
        fn(p, ink.Pose(q.t, q.w, q.s, x))
        im = p.render()  # what it lights up reaches further than what it is made of
        out.update((i % n - n // 2, i // n - n // 2) for i in range(n * n) if im.p[i * 4 + 3])
    p = ink.Fig(n, 0.0, shade, sun)
    fn(p, ink.Pose(0.12, 0, 0, x))
    return out, {(i % n - n // 2, i // n - n // 2) for i in range(n * n) if p.own[i]}


def fit(name):
    """How large the frame has to be, and for a boss how far to move it so that it covers the circle it is hit in."""
    kind = name.split("_")[2:]
    x = float(kind == ["x"])
    all_, rest = spots("_".join(name.split("_")[:2]), x)
    at, cover = (0, 0), 1.0
    boss = subject(name)[4]
    if boss:
        planet, what = name.split("_")[:2]
        r = BEASTS["r"].get(planet + "/" + what, BEASTS["r"].get(what, 0)) / 2 or 17
        disc = [(u, v) for u in range(-int(r), int(r) + 1) for v in range(-int(r), int(r) + 1) if u * u + v * v < r * r]
        tried = sorted((math.hypot(u, v), u, v) for u in range(-40, 41, 4) for v in range(-40, 41, 4))
        got = [(sum((a - u, b - v) in rest for a, b in disc) / len(disc), d, u, v) for d, u, v in tried]
        best = max(g[0] for g in got)
        cover, _, *at = next(g for g in got if g[0] >= min(0.9, best - 0.04))
    big = 1.0
    if kind == ["big"]:
        big = FOE_BIG
    elif kind == ["card"]:
        tall = max(a for a, b in rest) - min(a for a, b in rest)  # facing down, its length is its height
        wide = max(b for a, b in rest) - min(b for a, b in rest)
        big = min(1.0, 90 / tall, 136 / wide) if boss else min(1.0, (88 if name.split("_")[1] in LARGE else 44) / tall)  # a line of the records
        if boss:
            at = tuple(-round(big * (max(p[i] for p in rest) + min(p[i] for p in rest)) / 2) for i in (0, 1))
    reach = 0
    for d in range(8):
        co, si = math.cos(d * math.pi / 4), math.sin(d * math.pi / 4)
        for a, b in all_:
            a, b = a * big + at[0], b * big + at[1]
            reach = max(reach, abs(a * co - b * si), abs(a * si + b * co))
    if kind != ["card"]:  # some swing wider on a slant than their outline says
        _, fn, shade, sun, _ = subject(name)
        for q in MOVES[-2:]:
            im = figure(480, 1, shade, sun, fn, ink.Pose(q.t, q.w, q.s, x), big, at)[1]
            reach = max([reach] + [max(abs(i % 480 - 240), abs(i // 480 - 240)) for i in range(480 * 480) if im.p[i * 4 + 3]])
    return name, dict(size=2 * math.ceil(reach + 3), at=at, big=big, cover=cover)


def row(job):
    """One direction of one sheet."""
    name, f, d = job
    _, fn, shade, sun, boss = subject(name)
    size, big, at = f["size"], f["big"], f["at"]
    kind = name.split("_")[2:]
    broken = float(kind == ["x"])
    cells = [figure(size, d, shade, sun, fn, ink.Pose(q.t, q.w, q.s, broken), big, at)[1] for q in (MOVES[:4] if kind == ["card"] else MOVES)]
    if kind != ["card"] and (not boss or broken):
        p, im = figure(size, d, shade, sun, fn, ink.Pose(0.12, 0, 0, broken), big, at)
        cells += [fall(p, im, k) for k in (0.12, 0.35, 0.6, 0.82, 1.0)]
    strip = ink.Img(size * len(cells), size)
    for i, im in enumerate(cells):
        strip.blit(im, i * size, 0)
        if any(im.get(a, b)[3] for k in range(size) for a, b in ((k, 0), (k, size - 1), (0, k), (size - 1, k))):
            print("CUT OFF", name, "row", d, "column", i, flush=True)
    return name, d, strip.w, bytes(strip.p)


WORN = ["frenzied", "weaving", "stoneskin", "spined", "chilling", "mending", "swift", "armored", "volatile", "rallying", "warping", "siphoning", "freezing", "anchored"]


def worn(p, what):
    """What a creature has over its kin, or carries as a champion: a thing on its back, the same thing on every body."""
    M, on = ink.Mat, ink.on
    if what == "frenzied":  # torn open, and it has not noticed
        for i, (x, y) in enumerate(((-6, -5), (-9, 1), (-5, 6))):
            p.tube([(x, y), (x - 9, y * 1.5), (x - 14 - i, y * 1.3 + 2)], [2.4, 1.8, 0.7], M("cloth", "c83c44"), 13)
        for y in (-3, 3):
            p.tube([(4, y), (-5, y + 1)], [1.8, 0.7], M("flesh", "e05858"), 14)
    elif what == "weaving":  # horns to either side
        for s in (-1, 1):
            p.tube([(-1, s * 4), (-3, s * 12), (5, s * 17), (11, s * 15)], [2.8, 2.4, 1.7, 0.7], M("bone", "8c6c4c"), 13)
    elif what == "stoneskin":
        for x, y, r in ((3, -5, 4.6), (-5, 3, 5.6), (-9, -5, 3.8), (4, 5, 3.6)):
            p.plate([on(k * math.tau / 6 + x, r * (1 if k % 2 else 0.8), x, y) for k in range(6)], M("stone", "8c94a0", "5c7c58", 0.3, 5), 13, 1.6)
    elif what == "spined":
        for i in range(9):
            t = math.pi + (i - 4) * 0.42
            p.tube([on(t, 3, -3, 0), on(t, 13 if i % 2 else 16, -3, 0)], [2, 0.6], M("bone", "f0dc9c"), 13, smooth=False)
    elif what == "chilling":
        for x, y, t, l in ((-4, -3, 2.5, 11), (-5, 3, 3.6, 13), (-2, 0, 3.1, 8), (0, 5, 4.6, 7), (0, -5, 1.4 + math.pi / 2 - 0.2, 7)):
            p.tube([(x, y), on(t, l, x, y)], [2.8, 0.8], M("glass", "a4dcf8"), 13, smooth=False)
    elif what == "mending":  # sewn up, and the thread still working
        p.plate([(4, -5), (-9, -4), (-10, 4), (3, 5)], M("flesh", "d08c94"), 13, 1.4, smooth=True)
        p.line([(4, 0), (-10, 0)], ink.Lit("70f4a8"))
        for x in (-8, -5, -2, 1):
            p.line([(x, -3), (x, 3)], ink.Lit("70f4a8"))
    elif what == "warping":  # a broken hoop it stands half outside of
        for i in range(5):
            t = i * math.tau / 5 + 0.3
            p.tube([on(t + k * 0.22, 15 + (i % 2) * 1.6) for k in range(4)], [1.2, 2, 2, 1], M("glass", "8c9cff"), 13)
    elif what == "siphoning":  # a bottle, and the hose that fills it
        p.tube([(8, 4), (2, 10), (-6, 9), (-9, 2)], 1.6, M("flesh", "f06c9c"), 13)
        p.oval(-9, -1, 5.4, 4.6, M("glass", "ff6c9c"), 14, high=0.9)
        p.tube([(-4, -1), (-1, -1)], 2, M("iron", "c8b890"), 15, smooth=False)
    elif what == "freezing":  # a crown of ice standing off its shoulders
        for i in range(7):
            t = i * math.tau / 7 + 0.2
            p.tube([on(t, 10), on(t, 17 if i % 2 else 14)], [2.8, 0.8], M("glass", "d4f4ff"), 13, smooth=False)
    elif what == "anchored":  # chained to a weight it drags
        ink.chain(p, [(6, -6), (-4, 0), (-13, 3)], M("iron", "d8b070"), 1.4)
        p.oval(-17, 4, 5, 5, M("iron", "8c7450"), 6, high=0.9)
        p.tube([(5, -8), (7, 0), (4, 8)], 1.6, M("iron", "d8b070"), 13)
    else:
        import foes
        foes._badge(what, p, ink.Pose(0.12))


def worn_row(job):
    big, d = job
    n = 84 if big else 60
    strip = ink.Img(n * len(WORN), n)
    for i, what in enumerate(WORN):
        p, im = figure(n, d, foes_marrow.DARK, foes_marrow.SUN, lambda p, a, w=what: worn(p, w), None, 1.4 if big else 1.0)
        strip.blit(im, i * n, 0)
    return big, d, strip.w, bytes(strip.p)


def chip(p, a):
    """A loose bone of the king's."""
    p.tube([(-5, 0), (5, 0)], 1.6, foes_marrow.BOA, 3, smooth=False)
    for x, y in ((-6, -1.6), (-6, 1.6), (6, -1.6), (6, 1.6)):
        p.oval(x, y, 2.2, 2, foes_marrow.BOA, 4)


def landmark(planet):
    """The one place a planet is known by, with its shadow, and its solid shape in slabs: [left, right, top, bottom] from its middle, in the game's units."""
    import places
    b = places.PLACES[planet]
    p = ink.Fig(b["size"], 0.0, *tone(planet))
    b["draw"](p)
    im, n = p.render(), p.n
    out = ink.Img(n, n)
    for q in range(n * n):
        if p.own[q]:
            for s in range(1, int(max(2, min(30, p.high[q] * 0.8))) + 1):
                x, y = q % n + round(s * 0.62), q // n + round(s * 0.78)
                if x < n and y < n:
                    out.put(x, y, (4, 5, 10, 150))
    for q in range(n * n):
        c = im.get(q % n, q // n)
        if c[3]:
            out.put(q % n, q // n, c)
    out.save(OUT + "set_mark_%s.png" % planet)
    m = n // 8 + 7  # cells of eight pixels, with room round them
    cells = {(x, y) for y in range(n // 8 + 1) for x in range(n // 8 + 1)
             if sum(p.own[v * n + u] and p.high[v * n + u] > 2 for v in range(y * 8, min(n, y * 8 + 8)) for u in range(x * 8, min(n, x * 8 + 8))) > 16}
    near = [(a, b) for a in range(-2, 3) for b in range(-2, 3)]
    wide = {(x + a, y + b) for x, y in cells for a, b in near}  # gaps too narrow to walk through are closed, or someone could be shut in there
    cells = {(x, y) for x in range(-3, m) for y in range(-3, m) if all((x + a, y + b) in wide for a, b in near)}
    slabs = []
    for y in range(-3, m):
        runs = []
        for x in range(-3, m):
            if (x, y) in cells:
                if runs and runs[-1][1] == x * 8:
                    runs[-1][1] += 8
                else:
                    runs.append([x * 8, x * 8 + 8])
        for a, e in runs:
            old = next((s for s in slabs if s[3] == y * 8 and s[0] == a and s[1] == e), None)
            if old:
                old[3] += 8
            else:
                slabs.append([a, e, y * 8, y * 8 + 8])
    return planet, [[(v - n // 2) * 2 for v in s] for s in slabs]


def marks():
    """set_mark_*.png and scripts/marks.gd."""
    with Pool(14) as pool:
        got = dict(pool.map(landmark, foes.PLANETS, 1))
    with open("../../EchoesOfTheVoid_2D/scripts/marks.gd", "w", newline="\n") as f:
        f.write("class_name Marks\nextends RefCounted\n## The solid shape of each planet's landmark, as slabs: [left, right, top, bottom] from its middle.\n\nconst SLABS := {\n")
        for q in foes.PLANETS:
            f.write('\t"%s": %s,\n' % (q, json.dumps(got[q])))
        f.write("}\n")
    for q in foes.PLANETS:
        s = got[q]
        print(q, len(s), "slabs", min(v[0] for v in s), max(v[1] for v in s), min(v[2] for v in s), max(v[3] for v in s))


def others():
    with Pool(14) as pool:
        got = {}
        for big, d, w, p in pool.imap_unordered(worn_row, [(b, d) for b in (0, 1) for d in range(8)], 1):
            got.setdefault(big, {})[d] = p
            if len(got[big]) == 8:
                im = ink.Img(w, len(p) // (w * 4) * 8)
                im.p = bytearray(b"".join(got[big][i] for i in range(8)))
                im.save(OUT + ("worn_big" if big else "worn") + ".png")
        bits = ink.Img(24, 24 * 8)
        for d in range(8):
            bits.blit(figure(24, d, foes_marrow.DARK, foes_marrow.SUN, chip, None)[1], 0, d * 24)
        bits.save(OUT + "marrow_bits.png")


def names(planet):
    out = [planet + "_" + f + e for f in families(planet) for e in ("", "_big", "_card")]
    bosses = [k.split("/")[1] for k in roster.ALL if k.startswith(planet + "/")] + [BEASTS["tyrant"][planet]]
    return out + [planet + "_" + b + e for b in bosses for e in ("", "_x")] + [planet + "_" + BEASTS["tyrant"][planet] + "_card"]


if __name__ == "__main__":
    for f in look.FILES:
        importlib.import_module(f)
    if sys.argv[1:] == ["marks"]:
        marks()
        sys.exit()
    if sys.argv[1:] == ["others"]:
        others()
        sys.exit()
    want = [n for a in sys.argv[1:] for n in (names(a) if a in foes.PLANETS else [a])]
    got = {}
    with Pool(14) as pool:
        fits = dict(pool.imap_unordered(fit, want, 1))
        for n, f in fits.items():
            if f["cover"] < 0.6:
                print("THIN", n, "covers %d%% of its circle" % (f["cover"] * 100), flush=True)
        for n in [n for n in fits if n.endswith("_card") and fits[n]["big"] == 1.0]:  # small enough as it is
            del fits[n]
        for name, d, w, p in pool.imap_unordered(row, [(n, f, d) for n, f in fits.items() for d in range(8)], 1):
            got.setdefault(name, {})[d] = p
            if len(got[name]) == 8:
                im = ink.Img(w, len(p) // (w * 4) * 8)
                im.p = bytearray(b"".join(got[name][i] for i in range(8)))
                im.save(OUT + name + ".png")
                print(name, im.h // 8, os.path.getsize(OUT + name + ".png") // 1000, "KB", flush=True)
                got[name] = {0: 0}
