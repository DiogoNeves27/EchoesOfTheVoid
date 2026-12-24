"""What was measured about every boss outline, today and proposed. Writes ../check/outlines.json"""
import importlib
import json
from multiprocessing import Pool

import gate
import look
import roster

if __name__ == "__main__":
    for f in look.FILES:
        importlib.import_module(f)
    lords = json.load(open("../check/facts.json", encoding="utf-8"))["lords"]
    keys = list(roster.ALL)
    now = [f"../originals/m_{lords[k]['i']}_front.png" if "/" in k else f"../originals/t_{k}_front.png" for k in keys]
    new = [f"../showcase/bosses/{k.replace('/', '_')}_rest.png" for k in keys]
    with Pool(12) as pool:
        got = [pool.map(gate.outline, now, 4), pool.map(gate.outline, new, 4)]
    out = {k: {} for k in keys}
    for name, l in zip(("today", "proposed"), got):
        for i, a in enumerate(l):
            near = max(((a["bits"] & b[q]).bit_count() / (a["bits"] | b[q]).bit_count(), keys[j]) for j, b in enumerate(l) if j != i for q in ("bits", "back"))
            out[keys[i]][name] = dict(like=near[1], share=round(near[0], 2), mirror=round(a["mirror"], 2), w=a["w"], h=a["h"])
        v = [(a["bits"] & b["bits"], a["bits"] | b["bits"], a["bits"] & b["back"], a["bits"] | b["back"]) for i, a in enumerate(l) for b in l[i + 1:]]
        print(name, "pairs over 0.70:", sum(max(p.bit_count() / q.bit_count(), r.bit_count() / s.bit_count()) > 0.7 for p, q, r, s in v), "of", len(v))
    json.dump(out, open("../check/outlines.json", "w"), indent=1)
