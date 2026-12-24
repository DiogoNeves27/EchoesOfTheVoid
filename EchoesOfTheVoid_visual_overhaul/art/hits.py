"""Hit circles over the bosses: python hits.py out.png"""
import importlib, math, sys
from multiprocessing import Pool
import game, ink, look, roster
KEYS = ["marrow/" + n for n in ("ribs", "chambers", "spine", "well", "jaw", "heart")] + ["king"]
JOBS = [(k, x, d) for x, d in ((0, 0), (0, 2), (1, 0), (1, 2)) for k in KEYS]


def one(job):
    k, x, d = job
    for f in look.FILES:
        importlib.import_module(f)
    b = roster.ALL[k]
    p, im = game.figure(320, d, b["shade"], b["sun"], b["draw"], ink.Pose(0.12, 0, 0, x))
    r, n = 28 if k == "king" else 17, 320
    full = sum(1 for q in range(n * n) if p.own[q] and math.hypot(q % n - 160, q // n - 160) < r)
    for i in range(240):
        im.put(int(160 + math.cos(i / 240 * math.tau) * r), int(160 + math.sin(i / 240 * math.tau) * r), (255, 40, 40))
    return "%s %s row %d: %d%%" % (k, "broken" if x else "whole", d, 100 * full / (math.pi * r * r)), im


if __name__ == "__main__":
    with Pool(14) as pool:
        got = pool.map(one, JOBS, 1)
    print("\n".join(g[0] for g in got))
    ink.show([g[1] for g in got], sys.argv[1], 7, 1, back=(92, 76, 84))
