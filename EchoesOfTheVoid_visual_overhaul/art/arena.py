"""Each tyrant in its fight at the size it would be played, and the smaller cast baked one by one. python arena.py"""
import importlib
import math
import os
import random
import sys
from multiprocessing import Pool

import finds
import foes
import heroes
import look
import places
import roster
from arms import bolt, scorch, smear
from ink import Img, Pose, load

T = math.tau
OWN = dict(zip(foes.PLANETS, "sovereign matriarch devourer magistrate mother tyrant kraken unmade stag regent conductor king horologe redactor window eclipse".split()))
WARN = dict(zip(foes.PLANETS, "sweep fall fall sweep stay fall sweep stay sweep stay fall sweep sweep fall sweep fall".split()))


class Shifted:
    """A window onto a bigger picture, so a mark drawn for its own small panel can be laid anywhere."""
    def __init__(self, im, x, y, w, h):
        self.im, self.x, self.y, self.w, self.h = im, x, y, w, h

    def get(self, x, y):
        return self.im.get(min(self.im.w - 1, max(0, x + self.x)), min(self.im.h - 1, max(0, y + self.y)))

    def put(self, x, y, c):
        if 0 <= x + self.x < self.im.w and 0 <= y + self.y < self.im.h:
            self.im.put(x + self.x, y + self.y, c)


def fight(planet):
    for f in look.FILES:
        importlib.import_module(f)
    b, pl = roster.ALL[OWN[planet]], places.PLACES[planet]
    im, rnd = load(f"../originals/ground/{foes.PLANETS.index(planet)}.png"), random.Random(planet)
    hx, hy, bx, by = 236, 268, 372, 142
    turn = round(math.atan2(hy - by, hx - bx) / (T / 8)) * T / 8
    todo = [(places.raw(b["draw"], b["size"], b["shade"], b["sun"], Pose(t=0.2, w=0.8), turn), bx, by, 0.7)]
    for i in range(11):
        role = ("crowd",) * 4 + ("ranged", "striker")
        v, t = foes.FOES[planet, role[i % 6]], rnd.uniform(1.6, 5.2)
        x, y = hx + math.cos(t) * rnd.uniform(80, 200), hy + math.sin(t) * rnd.uniform(60, 90)
        if 24 < x < 616 and 24 < y < 336 and math.hypot(x - bx, y - by) > 130:
            todo.append((places.raw(v["draw"], v["size"], b["shade"], b["sun"], Pose(t=rnd.random()), round(math.atan2(hy - y, hx - x) / (T / 8)) * T / 8), x, y, 0.45))
    name = list(heroes.HEROES)[foes.PLANETS.index(planet)]
    who = heroes.HEROES[name]
    me = (places.raw(who["draw"], 104, heroes.DARK, heroes.SUN, Pose(t=0.1, s=0.6), -T / 8), hx, hy, 0.45)
    kind = WARN[planet]
    mark = lambda o: finds.warn(kind)(Shifted(o, hx - 65, hy - 50, 130, 100))
    def foot(o):  # the ring that always tells where you are
        for i in range(200):
            o.put(round(hx + 21 * math.cos(i * T / 200)), round(hy + 21 * math.sin(i * T / 200)), (120, 200, 210))
    hits = [(hx + 40, hy - 48), (hx + 92, hy - 78)]
    out = places.compose(im, todo + [me], pl["amb"], [(hx, hy, 70, "ffe0b0", 0.4), (bx - 20, by + 50, 90, "ffd0a0", 0.3)], [mark, foot, scorch(*hits[1], 8, 3)],
                         ([smear(hx, hy, 24, 44, -1.7, 0.1, ("4c6470", "8cb4bc", "d4f0ec", "ffffff"))] if name == "wanderer" else []) + [bolt(hits[0], hits[1], 5), lambda o: o.blit(me[0][1], hx - 52, hy - 52)])
    out.save(f"../showcase/fights/{planet}.png")


def small(job):
    where, name, mod, key = job
    (foes if mod == "foes" else heroes).draw(key).save(f"../showcase/{where}/{name}.png")


if __name__ == "__main__":
    for d in ("fights", "foes", "heroes"):
        os.makedirs("../showcase/" + d, exist_ok=True)
    jobs = [("foes", f"{p}_{r}{h}", "foes", (p, r, "", h)) for p, r in foes.FOES for h in ("", "s")]
    jobs += [("foes", f"elite_{e}_{p}", "foes", (p, "striker", e)) for e in foes.ELITE for p in ("ruins", "ember", "tide", "steppe")]
    jobs += [("heroes", f"{k}_{h or 'rest'}", "heroes", (k, h)) for k in heroes.HEROES for h in ("", "s", "w", "d0", "d6")]
    with Pool(12) as pool:
        a = pool.map_async(small, jobs, 4)
        pool.map(fight, sys.argv[1:] or foes.PLANETS, 1)
        a.get()
