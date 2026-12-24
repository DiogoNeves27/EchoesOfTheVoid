"""python look.py out.png cols zoom key[:pose] ...   poses: w wind-up, s strike, x broken; :dN another direction"""
import importlib
import math
import os
import re
import sys
from multiprocessing import Pool

import ink
import roster

FILES = sorted(os.path.splitext(f)[0] for f in os.listdir(os.path.dirname(os.path.abspath(__file__))) if re.match(r"b\d\d_", f))


def draw(job):
    for f in FILES:
        importlib.import_module(f)
    key, _, how = job.partition(":")
    b = roster.ALL[key]
    d = int(how[1:]) if how.startswith("d") else 2
    pose = ink.Pose(t=0.12, w=float("w" in how), s=float("s" in how), x=float("x" in how))
    f = ink.Fig(b["size"], d * math.pi / 4, b["shade"], b["sun"])
    b["draw"](f, pose)
    return f.render()


if __name__ == "__main__":
    out, cols, k, jobs = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4:]
    for f in FILES:
        importlib.import_module(f)
    jobs = [k + j.partition("*")[2] for j in jobs for k in (roster.ALL if "*" in j else [j]) if "*" not in j or k.startswith(j.partition("*")[0])]
    with Pool(12) as pool:
        ims = pool.map(draw, jobs, 1)
    ink.show(ims, out, cols, k, back=(74, 72, 70))
