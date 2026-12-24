"""How much of each boss changes between poses, by outline and by picture. python poses.py [least]"""
import importlib
import sys
from multiprocessing import Pool

import ink
import look
import roster

PAIRS = (("rest", "wind"), ("wind", "strike"), ("rest", "broken"))


def one(key):
    im = {p: ink.load(f"../showcase/bosses/{key.replace('/', '_')}_{p}.png") for p in ("rest", "wind", "strike", "broken")}
    out = []
    for a, b in PAIRS:
        a, b = im[a].p, im[b].p
        body = changed = 0
        for i in range(0, len(a), 4):
            on = a[i + 3] > 127 or b[i + 3] > 127
            body += on
            changed += on and (abs(a[i] - b[i]) + abs(a[i + 1] - b[i + 1]) + abs(a[i + 2] - b[i + 2]) > 60 or (a[i + 3] > 127) != (b[i + 3] > 127))
        out.append(changed / body)
    return key, out


if __name__ == "__main__":
    for f in look.FILES:
        importlib.import_module(f)
    with Pool(12) as pool:
        got = pool.map(one, list(roster.ALL), 4)
    least = float(sys.argv[1]) if len(sys.argv) > 1 else 0.12
    for n, (a, b) in enumerate(PAIRS):
        v = sorted((o[n], k) for k, o in got)
        print(f"{a} to {b}: middle {v[len(v) // 2][0]:.0%}, under {least:.0%}: {sum(q < least for q, _ in v)}")
        print("  " + ", ".join(f"{k} {q:.0%}" for q, k in v if q < least))
