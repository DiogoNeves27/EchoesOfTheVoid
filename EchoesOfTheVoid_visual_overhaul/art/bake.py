"""python bake.py [prefix]   draws every pose of every boss into ../showcase/bosses/<planet>_<level>_<pose>.png"""
import importlib
import os
import sys
from multiprocessing import Pool

import look
import roster

OUT = "../showcase/bosses"
POSES = {"rest": "", "wind": ":w", "strike": ":s", "broken": ":x", "side": ":d0", "away": ":d6"}


def one(job):
    key, pose = job
    look.draw(key + POSES[pose]).save(f"{OUT}/{key.replace('/', '_')}_{pose}.png")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for f in look.FILES:
        importlib.import_module(f)
    want = sys.argv[1] if len(sys.argv) > 1 else ""
    with Pool(12) as pool:
        pool.map(one, [(k, q) for k in roster.ALL if k.startswith(want) for q in POSES], 2)
