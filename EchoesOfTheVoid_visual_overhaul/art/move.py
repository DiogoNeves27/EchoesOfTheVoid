"""Moving previews of every boss: waiting, gathering, striking. python move.py out_folder [prefix]"""
import importlib
import math
import os
import subprocess
import sys
from multiprocessing import Pool

import ink
import look
import roster

STEPS = [(i / 8, 0, 0) for i in range(8)] * 2 + [(0, 0.35, 0), (0, 0.7, 0), (0, 1, 0), (0, 1, 0), (0, 1, 0), (0, 0.3, 0.6), (0, 0, 1), (0, 0, 1), (0, 0, 1), (0, 0, 0.5)]


def one(job):
    key, out = job
    for f in look.FILES:
        importlib.import_module(f)
    b = roster.ALL[key]
    done, raw = {}, b""
    for t, w, s in STEPS:
        if (t, w, s) not in done:
            f = ink.Fig(b["size"], math.pi / 2, b["shade"], b["sun"])
            b["draw"](f, ink.Pose(t=t, w=w, s=s))
            im = f.render()
            done[t, w, s] = bytes(im.p)
        raw += done[t, w, s]
    n = b["size"]
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgba", "-s", f"{n}x{n}", "-r", "9", "-i", "-", "-vf", "split[a][b];[a]palettegen=max_colors=128:reserve_transparent=1[p];[b][p]paletteuse=dither=none:alpha_threshold=128", f"{out}/{key.replace('/', '_')}.gif"], input=raw, check=True)


if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    for f in look.FILES:
        importlib.import_module(f)
    with Pool(12) as pool:
        pool.map(one, [(k, sys.argv[1]) for k in roster.ALL if k.startswith(sys.argv[2] if len(sys.argv) > 2 else "")], 1)
