"""python gate.py sheet.png   how much each outline overlaps its own mirror image, itself turned, and every other boss.
The same is measured on the bosses the game has today."""
import importlib
import math
import sys
from multiprocessing import Pool

import ink
import look
import roster

N = 56
PLANETS = "ruins rime dunes city bloom ember tide rift steppe hive thunder marrow orrery archive glass nadir".split()


def outline(path):
    im = ink.load(path)
    pts = [(x, y) for y in range(im.h) for x in range(im.w) if im.p[(y * im.w + x) * 4 + 3] > 127]
    edge = sum(1 for x, y in pts if x in (0, im.w - 1) or y in (0, im.h - 1))
    lit = sum(1 for x, y in pts if min(im.get(x, y)[:3]) > 90 and max(im.get(x, y)[:3]) == 255)
    cx, cy = sum(p[0] for p in pts) / len(pts), sum(p[1] for p in pts) / len(pts)
    k = math.sqrt(len(pts) / (N * N * 0.2))
    have = set(pts)

    def bits(t, flip):
        b = 0
        for j in range(N):
            for i in range(N):
                u, v = (i - N / 2 + 0.5) * k * flip, (j - N / 2 + 0.5) * k
                b = b << 1 | ((int(cx + u * math.cos(t) - v * math.sin(t)), int(cy + u * math.sin(t) + v * math.cos(t))) in have)
        return b
    me = bits(0, 1)
    both = lambda a, b: (a & b).bit_count() / (a | b).bit_count()
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    return dict(bits=me, back=bits(0, -1), mirror=both(me, bits(0, -1)), turned=sum(both(me, bits(q * math.pi / 3, 1)) for q in range(1, 6)) / 5,
                edge=edge, w=max(xs) - min(xs) + 1, h=max(ys) - min(ys) + 1, area=len(pts), lit=lit / len(pts))


def report(title, names, got):
    print(f"\n{title}: {len(names)}")
    for q in ("mirror", "turned"):
        v = sorted(g[q] for g in got)
        print(f"  {q}: middle {v[len(v) // 2]:.2f}, highest {v[-1]:.2f}")
    pairs = sorted(((max((a["bits"] & b["bits"]).bit_count() / (a["bits"] | b["bits"]).bit_count(), (a["bits"] & b["back"]).bit_count() / (a["bits"] | b["back"]).bit_count()), names[i], names[j])
                    for i, a in enumerate(got) for j, b in enumerate(got) if i < j), reverse=True)
    v = [q[0] for q in pairs]
    print(f"  against others: middle {v[len(v) // 2]:.2f}, pairs over 0.70: {sum(q > 0.7 for q in v)}, over 0.60: {sum(q > 0.6 for q in v)}")
    for q in pairs[:10]:
        print("   %.2f %s / %s" % q)
    return pairs


if __name__ == "__main__":
    for f in look.FILES:
        importlib.import_module(f)
    keys = list(roster.ALL)
    minis = [k for k in keys if "/" in k]
    seen, now = {}, []
    for k in keys:
        if "/" in k:
            q = k.split("/")[0]
            seen[q] = seen.get(q, -1) + 1
            now.append(f"../originals/m_{PLANETS.index(q)}_{seen[q]}_front.png")
        else:
            now.append(f"../originals/t_{k}_front.png")
    new = [f"../showcase/bosses/{k.replace('/', '_')}_rest.png" for k in keys]
    with Pool(12) as pool:
        a, b = pool.map(outline, now, 4), pool.map(outline, new, 4)
    report("today", keys, a)
    report("proposed", keys, b)
    for k, o, g in zip(keys, a, b):
        note = [n for n, bad in (("touches the frame", g["edge"]), (f"mirror {g['mirror']:.2f}", g["mirror"] > 0.8), (f"turned {g['turned']:.2f}", g["turned"] > 0.62), (f"lit {g['lit']:.1%}", g["lit"] > 0.05)) if bad]
        if note:
            print(" ", k, ", ".join(note))
    for t in (True, False):
        for n, l in (("today", a), ("proposed", b)):
            v = sorted(max(g["w"], g["h"]) for k, g in zip(keys, l) if ("/" not in k) == t)
            print("tyrants" if t else "minibosses", n, "longest side: smallest", v[0], "middle", v[len(v) // 2], "largest", v[-1])
    if len(sys.argv) > 1:
        black = []
        for p in new:
            im = ink.load(p)
            o = ink.Img(im.w, im.h)
            o.blit(im, 0, 0, 1, (12, 12, 14))
            black.append(o)
        ink.show(black, sys.argv[1], 13, 1, back=(150, 148, 142))
