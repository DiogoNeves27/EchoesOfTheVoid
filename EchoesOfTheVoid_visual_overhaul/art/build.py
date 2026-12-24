"""Writes ../showcase/*.html and ../docs/*.html from the same files that draw the art. python build.py"""
import glob
import html
import importlib
import json
import os
import re
from collections import Counter

import arms
import finds
import foes
import heroes
import ink
import look
import places
import roster
import words

for f_ in look.FILES:
    importlib.import_module(f_)
FACTS = json.load(open("../check/facts.json", encoding="utf-8"))
LINES = json.load(open("../check/outlines.json"))
USED = Counter(p for v in FACTS["lords"].values() for p in v["layers"])
PLANET = {p["id"]: p["name"] for p in FACTS["planets"]}
TYRANT = {p["id"]: p["boss"] for p in FACTS["planets"]}
E = html.escape
PAGES = [("index", "Start"), ("bosses", "Bosses"), ("fights", "Fights"), ("foes", "Enemies"), ("heroes", "Heroes"), ("places", "Planets"), ("arms", "Weapons and finds"), ("ui", "Screens"), ("fidelity", "PC and phone")]


def img(src, k=2, alt="", lazy=True, cls=""):
    p = os.path.join("../showcase", src)
    if src.endswith(".gif"):
        w, h = [int.from_bytes(open(p, "rb").read(10)[i:i + 2], "little") for i in (6, 8)]
    else:
        b = open(p, "rb").read(24)
        w, h = int.from_bytes(b[16:20], "big"), int.from_bytes(b[20:24], "big")
    return f'<img src="{src}" width="{round(w * k)}" height="{round(h * k)}" alt="{E(alt)}"{" loading=lazy" if lazy else ""}{f" class={cls}" if cls else ""}>'


def fig(cap, *a, **k):
    return f"<figure>{img(*a, **k)}<figcaption>{cap}</figcaption></figure>"


def page(folder, name, title, body, intro=""):
    up = "" if folder == "showcase" else "../showcase/"
    nav = "".join(f'<a href="{up}{n}.html"{" aria-current=page" if n == name else ""}>{t}</a>' for n, t in PAGES)
    docs = "../docs/" if folder == "showcase" else ""
    nav += "".join(f'<a href="{docs}{n}.html"{" aria-current=page" if n == name else ""}>{t}</a>' for n, t in (("audit", "Audit"), ("design", "Design document")))
    text = f'''<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>{title} | Echoes of the Void</title><link rel="stylesheet" href="{up}page.css"></head>
<body><a class="skip" href="#main">Skip to content</a><nav aria-label="Pages">{nav}</nav><main id="main"><h1>{title}</h1>{f"<p class=lead>{intro}</p>" if intro else ""}
{body}</main></body></html>'''
    with open(f"../{folder}/{name}.html", "w", encoding="utf-8") as f:
        f.write(text)


def stem(key):
    return key.replace("/", "_")


def old(key):
    return f"../originals/m_{FACTS['lords'][key]['i']}_front.png" if "/" in key else f"../originals/t_{key}_front.png"



def today(key):
    """What the files and the measurement say about this one boss."""
    m = LINES[key]["today"]
    near = roster.ALL[m["like"]]["name"]
    same = f"Its outline is {m['mirror']:.0%} the same as its mirror image and {m['share']:.0%} the same as {E(near)}."
    if "/" not in key:
        a, b = words.TYRANT_NOW[key]
        return a, f"{b} {same}"
    l = FACTS["lords"][key]
    shared = [f"{p.split('_')[0]} \"{p.split('_')[1]}\" ({USED[p]} minibosses)" for p in l["layers"] if not p.startswith("sig_")]
    own = [p[4:] for p in l["layers"] if p.startswith("sig_")]
    n = max((USED[p] for p in l["layers"] if not p.startswith("sig_")), default=0)
    first = f"Stock parts: {', '.join(shared)}. Its own part: {', '.join(own) or 'none'}. {m['w']} x {m['h']} pixels."
    why = "Stock parts with a wide audience hide the one that is its own. " if n > 15 else "The own part is glued to a body that has nothing to do with it. "
    if m["share"] > 0.75:
        why = "In play it is easily taken for another boss. "
    elif m["mirror"] > 0.9:
        why = "Both halves are the same, so it has no working side. "
    return first, why + same


ORDER = [(q, [k for k in roster.ALL if k.startswith(q + "/")] + [TYRANT[q]]) for q in foes.PLANETS]


def bosses():
    out = ['<p class="jump">' + "".join(f'<a href="#{q}">{E(PLANET[q])}</a>' for q in foes.PLANETS) + "</p>"]
    n = 0
    for q, keys in ORDER:
        out.append(f'<section id="{q}"><h2>{E(PLANET[q])}</h2><div class="cast">')
        for k in keys:
            b, s = roster.ALL[k], stem(k)
            n += 1
            shots = "".join(fig(t, f"bosses/{s}_{p}.png", 1, f"{b['name']}, {t.lower()}") for p, t in (("wind", "Gathering"), ("strike", "Striking"), ("broken", "Damaged"), ("side", "From the side")))
            out.append(f'''<article class="boss{' tyrant' if b['tyrant'] else ''}" id="{s}"><header><h3>{E(b['name'])}</h3><p>{'Tyrant' if b['tyrant'] else 'Miniboss, ' + E(FACTS['lords'][k]['level'])}</p></header>
<div class="pair">{fig("Today", old(k), 2, b['name'] + " as it is today")}{fig("Proposed, moving", f"moving/{s}.gif", 2, b['name'] + ", proposed: " + b['outline'], cls="moves")}</div>
<div class="poses">{shots}</div><p>{E(b['outline'])}. {E(b['who'])}.</p></article>''')
        out.append("</div></section>")
    assert n == 117, n
    page("showcase", "bosses", "Bosses", "\n".join(out), "All 117: 101 minibosses and 16 tyrants. Two screen pixels to one art pixel; the four small poses are one to one. Damaged is the second half of the fight. The moving picture shows waiting, gathering and striking. Walking, impact and death are described in the design document and not drawn. On some bosses gathering and striking are still close, and would be pushed further in production.")


def fights():
    out = ['<div class="wide">']
    for q in foes.PLANETS:
        out.append(fig(f"<b>{E(roster.ALL[TYRANT[q]]['name'])}</b>, {E(PLANET[q])}", f"fights/{q}.png", 2, f"{roster.ALL[TYRANT[q]]['name']} fighting a hero on {PLANET[q]}"))
    page("showcase", "fights", "Fights at real size", "\n".join(out) + "</div>", "Each tyrant winding up, with the crowd of its planet, one hero, one weapon and a warning, on the real ground of the game. This is the exact pixel size of play. Composed pictures: the new art is not in the game yet. The new light is not on them either.")


ROLE = {"crowd": "Crowd", "ranged": "Shooter", "striker": "Charger", "heavy": "Heavy"}


def cast():
    have = {l.split("|")[0]: int(l.split("|")[2]) for l in open("../originals/foes.txt")}
    out = []
    for i, q in enumerate(foes.PLANETS):
        out.append(f'<section><h2>{E(PLANET[q])}</h2><div class="four three">')
        for r in foes.ROLES:
            v = foes.FOES[q, r]
            f = v["family"]
            out.append(f'''<article><h3>{E(v['name'])}</h3><p class="tag">{ROLE[r]}, kind "{f}"</p><div class="pair">{fig("Today", f"../originals/f_{f}_{i % have[f]}_front.png", 2, "the same kind today")}{fig("Proposed", f"foes/{q}_{r}.png", 2, v['name'])}{fig("Attacking", f"foes/{q}_{r}s.png", 2, v['name'] + ' attacking')}</div><p>{E(v['line'])}</p></article>''')
        out.append("</div></section>")
    out.append('<section><h2>Elites</h2><p>Today an elite is the same creature, larger, with a coloured bar and a ring that the body mostly hides. Here it wears the reason.</p><div class="four">')
    for e, t in foes.ELITE.items():
        out.append(f'<article><h3>{e.capitalize()}</h3><div class="pair">{fig("Today", f"../originals/ec_{e}.png", 2, e + " elite today")}{fig("Proposed", f"foes/elite_{e}_ruins.png", 2, e + " elite")}{fig("", f"foes/elite_{e}_steppe.png", 2, e + " elite on another creature")}</div><p>{t}.</p></article>')
    out.append("</div><h3>The other traits, in words</h3><dl>" + "".join(f"<dt>{a.capitalize()}</dt><dd>{b}.</dd>" for a, b in words.ELITE_REST) + "</dl></section>")
    out.append("<section><h2>Kinds not drawn yet</h2><p>These 13 kinds are described and not drawn.</p><dl>" + "".join(f"<dt>{a.capitalize()}</dt><dd>{b}</dd>" for a, b in words.FOE_REST) + "</dl></section>")
    page("showcase", "foes", "Enemies", "\n".join(out), "Four roles for each planet, 64 drawings. The names are working names. The picture of today shows one version of the same kind.")


def people():
    out = ['<h2>The sixteen</h2><div class="four three">']
    for k, v in heroes.HEROES.items():
        out.append(f'''<article><h3>{E(v['name'])}</h3><div class="pair">{fig("Today", f"../originals/h_{k}_front.png", 2, v['name'] + " today")}{fig("Proposed", f"heroes/{k}_rest.png", 2, v['name'] + ", proposed")}</div><div class="poses">{fig("Striking", f"heroes/{k}_s.png", 1, "striking")}{fig("Side", f"heroes/{k}_d0.png", 1, "from the side")}{fig("Away", f"heroes/{k}_d6.png", 1, "from behind")}</div><p><b>Kept:</b> {E(v['keeps'])}. <b>New:</b> {E(v['new'])}.</p></article>''')
    page("showcase", "heroes", "Heroes", "\n".join(out) + "</div>", "Sixteen travellers with the colours players know and an outline of their own.")


def worlds():
    out = []
    for i, q in enumerate(foes.PLANETS):
        b = places.PLACES[q]
        props = ", ".join(v["name"].lower() for v in places.PROPS.values() if v["planet"] == q)
        out.append(f'''<section><h2>{E(PLANET[q])}</h2><div class="duo">{fig("Today", f"../originals/env_{i}.png", 1, PLANET[q] + " today")}{fig("Proposed: " + E(b['name'].lower()), f"places/{q}.png", 1, PLANET[q] + ", " + b['name'])}</div><p>{E(b['story'])} New props: {E(props)}.</p></section>''')
    page("showcase", "places", "Planets", "\n".join(out), "The grounds are the ones in the game. New are the landmark, the props, the wear, the creatures and the light.")


def tools():
    out = ['<h2>Drawn pairs</h2>']
    for k, v in arms.PAIRS.items():
        cells = "".join(f'<div class="today" role="img" aria-label="{E(n)} today" style="background-image:url(../originals/w_{w}.png)"></div>{img(f"arms/{w}.png", 2, n + ", proposed")}' for w, n in ((v["a"], v["names"][0]), (v["b"], v["names"][1])))
        out.append(f'''<article class="arm"><h3>{E(v['names'][0])}, then {E(v['names'][1])}</h3><p class="tag">{v['family']}. Order: today, proposed; today, proposed</p><div class="strip">{cells}</div><p>{E(v['made'])}. {E(v['turns'])}.</p></article>''')
    rows = "".join(f'<tr><th scope="row">{E(a)}, then {E(b)}</th><td>{f}</td><td>{E(m)}</td><td>{E(t)}</td></tr>' for a, b, f, m, t in arms.REST.values())
    out.append(f'<section><h2>The other 16 pairs, in words</h2><div class="scroll"><table><thead><tr><th>Weapon</th><th>Family</th><th>First form</th><th>Evolved form</th></tr></thead><tbody>{rows}</tbody></table></div></section>')
    out.append('<section><h2>Pickups, chest and artifact</h2>' + img("finds/all.png", 4, "All finds on the ground of the first planet") + "<dl>" + "".join(f"<dt>{v['name']}</dt><dd>{v['words']}.</dd>" for v in finds.FINDS.values()) + "</dl></section>")
    out.append('<section><h2>Warnings</h2><p>Red is for danger and the marked place is exactly the place that hurts. The drawing now also says what is coming.</p><div class="four">' + "".join(fig(t, f"finds/warn_{k}.png", 2, t) for k, t in (("fall", "Something falls: the shadow closes in"), ("line", "Something runs along here, in this direction"), ("sweep", "Something swings, in this order"), ("stay", "This ground stays harmful"))) + "</div></section>")
    page("showcase", "arms", "Weapons and finds", "\n".join(out), "Sixteen weapons and what they become, drawn at play size on the real ground, twice enlarged.")


def screens():
    out = []
    for new, was, t, say in (("title", "title", "Title", "Letters on separate plates, and one is dead. The background is the last planet: chairs set out to watch the eclipse."), ("hud", "play", "In play", "Health is a sight glass, the clock flips, weapon levels are notches."),
                             ("cards", "cards", "Level up", "Paper tags on a rail. An evolution is the ochre one and shows what it replaces."), ("planet", "planet", "Choosing a level", "A route board from a depot."),
                             ("sanctum", "sanctum0", "The Sanctum", "A shop wall with price labels. Locked rows are slate and show only the outline."), ("settings", "settings", "Settings", "The new graphics page with a live picture of the result.")):
        out.append(f'<section><h2>{t}</h2><div class="duo">{fig("Today", f"../originals/u_{was}.png", .5, t + " today")}{fig("Proposed", f"ui/{new}.png", .5, t + ", proposed")}</div><p>{say} <a href="ui/{new}.html">Open the proposed screen at full size</a>.</p></section>')
    out.append(f'<section><h2>Phone</h2><div class="duo">{fig("Today", "../originals/u_touch.png", .5, "Phone play today")}{fig("Proposed", "ui/phone_hud.png", 1 / 3, "Phone play, proposed")}{fig("Level up on a phone", "ui/phone_cards.png", 1 / 3, "Phone level up, proposed")}</div><p>Everything reached by a thumb is a round dial of at least 64 points. Plates are smaller than on PC and the labels under small bars are gone.</p></section>')
    page("showcase", "ui", "Screens", "\n".join(out), "The layout stays close to today's so nothing has to be learned again. Some labels are reworded, and the new wording is part of the proposal. Numbers on these screens are examples.")


def light():
    out = []
    for q, t in (("ember", "Ember Refinery, crowd"), ("nadir", "Nadir, The Last Eclipse"), ("ruins", "Drowned Temple, crowd"), ("city", "Vanta City, crowd"), ("dunes", "Sunscar Waste, The Hullback"), ("hive", "Mellivane, Quartermaster Bezz")):
        out.append(f'<section><h2>{t}</h2><div class="duo">{fig("PC today", f"fidelity/{q}_current.png", .5, t + ", PC today")}{fig("PC proposed", f"fidelity/{q}_pc.png", .5, t + ", PC proposed")}{fig("Phone, light setting", f"fidelity/{q}_mobile.png", 1 / 3, t + ", phone")}</div></section>')
    out.append(f'<section><h2>3440 x 1440</h2>{fig("Today", "fidelity/wide_current.png", .5, "Wide screen today")}{fig("Proposed", "fidelity/wide_pc.png", .5, "Wide screen proposed")}<p>860 x 360 art pixels at exactly four to one. <a href="fidelity/wide_pc.png">Open the full picture</a>.</p></section>')
    out.append(bench())
    page("showcase", "fidelity", "PC and phone", "\n".join(out), "Captured in a copy of the real game, with the art the game has today, at the same moment of the same fight. The phone column shows today's art on the light setting the game already has, at the A55's screen shape and captured on the PC. The new boss art is not in these pictures.")


BOTTLENECK = "Where the time goes: one processor core, not the graphics card. The rules take about 3.4 ms with 200 foes and the drawing scripts 2.9 ms, against 0.5 ms on the graphics card. The new light adds about 2 ms. Nearly all of its extra draw calls come from drawing every creature a second time, for the shadows: with that left out, one trial fell from 351 calls to 157 and from 9.4 to 8.9 ms. Listing the lamps costs almost nothing. The first fix is to draw those creature shapes in one group. The rest of the 2 ms has not been traced to one part. A steady 144 frames a second with 200 foes would need faster rules as well."


def bench():
    got = {}
    for l in open("../check/bench.txt"):
        m = re.search(r"BENCH (\w+) planet \d+ window \((\d+), (\d+)\) foes (\d+) .*calls (\d+) (.*)", l)
        v = {k: tuple(map(float, q.split("/"))) for k, q in zip(m[6].split()[::2], m[6].split()[1::2])}
        got.setdefault((m[2] + " x " + m[3], m[1]), []).append((v, int(m[5]), int(m[4])))
    mid = lambda v, k, i=0: sorted(x[0][k][i] for x in v)[len(v) // 2]
    name = dict(cur="Today", new="Proposed light", mob="Phone setting")
    rows = "".join(f"<tr><td>{size}</td><td>{name[who]}</td><td>{mid(v, 'frame'):.1f} ms</td><td>{mid(v, 'frame', 1):.1f} ms</td><td>{mid(v, 'rules'):.1f} ms</td><td>{mid(v, 'paint'):.1f} ms</td><td>{mid(v, 'gpu'):.1f} ms</td><td>{min(x[1] for x in v)} to {max(x[1] for x in v)}</td></tr>" for (size, who), v in sorted(got.items(), key=lambda q: (list(name).index(q[0][1]) > 1, q[0][0])))
    foes = [x[2] for v in got.values() for x in v]
    return f'''<section><h2>Speed</h2><div class="scroll"><table><thead><tr><th>Window</th><th>Picture</th><th>Typical frame</th><th>Slowest 1%</th><th>Of it, game rules</th><th>Of it, drawing scripts</th><th>Graphics card</th><th>Draw calls</th></tr></thead><tbody>{rows}</tbody></table></div>
<p>{min(foes)} to {max(foes)} foes, Ember and Nadir, three runs of six seconds on each (one run on each for the phone setting), VSync off, on this PC: Ryzen 7 8845HS and GeForce RTX 4060 Laptop. The whole frame is timed, rules included, and the middle run is shown. Slower graphics chips and the phone itself were not measured.</p>
<p>{BOTTLENECK}</p></section>'''


def cost():
    total = sum(os.path.getsize(p) for p in glob.glob("../showcase/bosses/*.png"))
    n = len(glob.glob("../showcase/bosses/*.png"))
    each = total / n
    size = {t: sorted(b["size"] for b in roster.ALL.values() if b["tyrant"] == t) for t in (True, False)}
    mem = lambda s: s * s * 4 * 64 / 1e6
    return n, each, size, mem


def index():
    row = "".join(img(f"bosses/{k}_rest.png", 1, roster.ALL[k]["name"]) for k in ("king", "stag", "tyrant", "redactor", "conductor", "horologe"))
    links = "".join(f'<li><a href="{n}.html">{t}</a> {say}</li>' for (n, t), say in zip(PAGES[1:], ("All 117, today beside proposed, moving.", "The 16 tyrants at play size.", "64 creatures and the elites.", "All 16.", "All 16 with their landmarks.", "16 weapons with evolutions, 16 more in words, pickups, warnings.", "Six PC screens and two phone screens.", "Light test in the real engine, wide screen, speed.")))
    page("showcase", "index", "Visual overhaul: concepts for approval", f'''<div class="hero">{img("fights/marrow.png", 2, "The Marrow King in a fight", lazy=False)}</div>
<section><h2>The idea</h2><p>Sixteen worlds went dark and the staff stayed on. Every boss is a job, and a body bent by doing it for too long. Weapons are made things with weight. Screens are the enamel signs of a workplace that is still open.</p><div class="line">{row}</div></section>
<section><h2>What to look at</h2><ul class="list">{links}<li><a href="../docs/audit.html">Audit</a> What works today and what does not.</li><li><a href="../docs/design.html">Design document</a> The direction for every category and every single boss, with how it would be built.</li></ul></section>
<section><h2>What was measured</h2><p>Pairs of bosses whose outlines overlap by more than 70%: 305 today, 28 proposed, out of 6,786 pairs. The middle boss is 88% the same as its mirror image today and 53% in the proposal.</p></section>
<section><h2>What this is not</h2><p>The game has not been changed. Bosses, creatures, weapons and screens here are drawn pictures and are not playable. Only the light on the page <a href="fidelity.html">PC and phone</a> ran in a copy of the game.</p></section>''')


def audit():
    out = []
    for name, link, *cells in words.AUDIT:
        out.append(f'<section><h2>{name}</h2><dl class="rows">' + "".join(f"<dt>{t}</dt><dd>{c}</dd>" for t, c in zip(("Works well", "Generic or unfinished", "Not distinct enough", "Could improve", "Keep"), cells)) + f'</dl><p><a href="../showcase/{link}.html">See the pictures</a></p></section>')
    page("docs", "audit", "Audit of the current art", "\n".join(out), "Based on the game's own files: art sheets, drawing scripts, data and captures of every screen, creature and weapon. Numbers were measured on the sprites.")


def design():
    n, each, size, mem = cost()
    out = ['<p class="jump">' + "".join(f'<a href="#c_{k}">{v[0]}</a>' for k, v in words.DESIGN.items()) + '<a href="#menu">Settings</a><a href="#cost">Cost and route</a><a href="#every">Every boss</a></p>']
    near = {"bosses": 0, "foes": 1, "heroes": 2, "arms": 3, "finds": 4, "places": 5, "ui": 9, "fidelity": 10}
    for k, (t, rows) in words.DESIGN.items():
        a = words.AUDIT[near[k]]
        out.append(f'<section id="c_{k}"><h2>{t}</h2><dl class="rows"><dt>As it is</dt><dd>{a[2]}</dd><dt>Problems</dt><dd>{a[3]} {a[4]}</dd>' + "".join(f"<dt>{x}</dt><dd>{y}</dd>" for x, y in rows) + "</dl></section>")
    out.append('<section id="menu"><h2>Graphics settings</h2><div class="scroll"><table><thead><tr><th>Setting</th><th>Choices</th><th>Phone starts at</th><th>PC starts at</th><th>What it does</th></tr></thead><tbody>' + "".join("<tr>" + "".join(f"<td>{E(c)}</td>" for c in r) + "</tr>" for r in words.MENU) + "</tbody></table></div><p>No setting changes what can be seen: warnings, shots and the hero look the same on all of them.</p></section>")
    out.append(f'''<section id="cost"><h2>Cost and route</h2><dl class="rows">
<dt>Boss sheets</dt><dd>Eight directions and eight frames each. Canvas: minibosses {size[False][0]} to {size[False][-1]} pixels (middle {size[False][len(size[False]) // 2]}), tyrants {size[True][0]} to {size[True][-1]} (middle {size[True][len(size[True]) // 2]}). The bodies are lopsided on purpose, so left cannot be made by flipping right.</dd>
<dt>Disk</dt><dd>The {n} pictures baked for this showcase average {each / 1000:.1f} KB. At 64 frames each, 117 bosses would take about {each * 64 * 117 / 1e6:.0f} MB. The game's art folder is 28 MB today and the shared parts would shrink. This is an estimate.</dd>
<dt>Memory</dt><dd>A middle miniboss takes about {mem(size[False][len(size[False]) // 2]):.0f} MB and the largest tyrant about {mem(size[True][-1]):.0f} MB while it is on screen. A level needs one of each at most, loaded with the level.</dd>
<dt>Phone</dt><dd>The new light stays off. A boss becomes one picture where it is now four or five layers. The A55 must be measured again after each step.</dd>
<dt>Order of work</dt><dd>1. One planet complete (bosses, creatures, landmark), in the game, for you to play. 2. Weapons and warnings. 3. Screens. 4. PC light and settings. 5. The other fifteen planets. Each step is tested on PC and phone and can be undone alone.</dd>
<dt>Going back</dt><dd>New sheets get new file names and the old ones stay until you accept the step. Saves are not touched.</dd></dl></section>''')
    out.append('<section id="every"><h2>Every boss</h2><p>The first two entries describe the boss in the game today. Percentages compare black outlines. Attacks keep the names and numbers they have in the code.</p></section>')
    lab = [("plan", "Body plan"), ("outline", "Outline"), ("uneven", "Uneven side"), ("stuff", "Palette and materials"), ("who", "Character"), ("shows", "Link to its attacks"), ("idle", "Idle"), ("walk", "Movement"), ("wind", "Preparation"), ("strike", "Attack"), ("hurt", "Impact"), ("broken", "Phase change"), ("death", "Death")]
    count = 0
    for q, keys in ORDER:
        out.append(f'<section class="every"><h2>{E(PLANET[q])}</h2>')
        for k in keys:
            b, (a, why), m = roster.ALL[k], today(k), LINES[k]["proposed"]
            count += 1
            move = ", ".join(FACTS["lords"][k]["moves"]) if "/" in k else ", ".join(dict.fromkeys(x for v in FACTS["tyrants"][k]["phases"].values() for x in v))
            pics = fig("Today", old(k), 1, b["name"] + " today") + fig("Proposed", f"bosses/{stem(k)}_rest.png", 1, b["name"] + ", proposed")
            pics = pics.replace('src="bosses', 'src="../showcase/bosses')
            out.append(f'<article id="{stem(k)}"><h3>{E(b["name"])}</h3><div class="pair">{pics}</div><dl class="rows"><dt>Today</dt><dd>{a}</dd><dt>Problem</dt><dd>{why}</dd>' + "".join(f"<dt>{t}</dt><dd>{E(b[w])}.</dd>" for w, t in lab) +
                       f'<dt>To build</dt><dd>{b["size"]} pixel canvas, body {m["w"]} x {m["h"]}. Attacks kept: {E(move)}. Nearest other outline: {E(roster.ALL[m["like"]]["name"])}, {m["share"]:.0%}.</dd></dl></article>')
        out.append("</section>")
    assert count == 117
    page("docs", "design", "Design document", "\n".join(out), "For approval. Nothing here is in the game yet.")


CSS = """@font-face{font-family:Plate;src:url(ui/fonts/BarlowCondensed-SemiBold.ttf);font-weight:600}
@font-face{font-family:Dial;src:url(ui/fonts/B612-Regular.ttf);font-weight:400}
@font-face{font-family:Dial;src:url(ui/fonts/B612-Bold.ttf);font-weight:700}
:root{--ground:#1b1d1e;--well:#3a3836;--rule:#45484a;--text:#e4dcc4;--quiet:#b8b19b;--ochre:#e0a63c;--green:#2c4640}
*{box-sizing:border-box}
html{scroll-padding-top:4rem}html,body{overflow-x:clip}
body{margin:0;background:var(--ground);color:var(--text);font:400 1rem/1.55 Dial,Verdana,sans-serif}
h1,h2,h3,nav,th,dt{font-family:Plate,"Arial Narrow",sans-serif;font-weight:600;line-height:1.1}
h1{font-size:clamp(2.2rem,5vw,3.6rem);margin:0 0 .6rem;text-wrap:balance}
h2{font-size:2rem;margin:0 0 .8rem;color:var(--ochre)}
h3{font-size:1.45rem;margin:0}
p{margin:.5rem 0;max-width:68ch}.lead{font-size:1.1rem;color:var(--quiet)}.tag{color:var(--quiet);font-size:.9rem}
a{color:var(--ochre);text-underline-offset:.2em}a:hover{color:#ffd27a}a:active{color:var(--text)}a:focus-visible{outline:3px solid var(--ochre);outline-offset:3px}
.skip{position:absolute;left:-99rem}.skip:focus{left:1rem;top:1rem;background:var(--ground);padding:.6rem;z-index:9}
nav{position:sticky;top:0;z-index:5;display:flex;gap:.2rem 1.4rem;overflow-x:auto;padding:.2rem clamp(1rem,3vw,3rem);background:var(--green);border-bottom:2px solid #0c0e0e;font-size:1.15rem}
nav a{color:var(--text);text-decoration:none;padding:.7rem 0;white-space:nowrap}nav a[aria-current]{box-shadow:inset 0 -4px var(--ochre)}
main{padding:2.5rem clamp(1rem,3vw,3rem) 5rem;max-width:1720px;margin:auto}
section{margin:3rem 0}
img{image-rendering:pixelated;max-width:100%;height:auto;display:block}
figure{margin:0}figcaption{font-size:.85rem;color:var(--quiet);padding:.35rem 0}
.jump{display:flex;flex-wrap:wrap;gap:.3rem 1.2rem;max-width:none}.jump a{padding:.35rem 0}
.cast{display:grid;grid-template-columns:repeat(auto-fill,minmax(min(100%,600px),1fr));gap:2.5rem 2rem}
.boss{border-top:2px solid var(--rule);padding-top:1rem;min-width:0}
.tyrant{grid-column:1/-1;border-color:var(--ochre)}
.boss header{display:flex;flex-wrap:wrap;align-items:baseline;gap:0 1rem}.boss header p{color:var(--quiet);font-size:.9rem;margin:0}
.pair,.poses,.duo,.line{display:flex;flex-wrap:wrap;gap:1rem;align-items:flex-end;margin:.8rem 0}
.pair figure,.poses figure{background:var(--well);padding:.3rem .5rem 0;min-width:0}.pair figure{flex:0 1 auto}
.poses{gap:.5rem}.poses figure{padding:.3rem .3rem 0}
.four{display:grid;grid-template-columns:repeat(auto-fill,minmax(min(100%,370px),1fr));gap:2rem}.three{grid-template-columns:repeat(auto-fill,minmax(min(100%,500px),1fr))}
.wide{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,640px),1fr));gap:1.5rem}
.duo{align-items:flex-start}.duo figure{flex:1 1 440px;max-width:780px}.duo img{width:100%}
.arm{margin:2.5rem 0}.strip{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:.5rem;margin:.8rem 0}.strip img{width:100%}
.today{background-position:center;background-size:290.9%;aspect-ratio:220/150;image-rendering:pixelated}
.line{background:var(--well);justify-content:space-around;padding:1rem}
.hero img{width:100%}
.list{padding:0;list-style:none}.list li{padding:.5rem 0;border-top:1px solid var(--rule)}.list a{font:600 1.3rem Plate,sans-serif;margin-right:.6rem}
dl{display:grid;grid-template-columns:minmax(8rem,14rem) minmax(0,70ch);gap:.5rem 1.5rem;margin:1rem 0}dt{color:var(--ochre);font-size:1.12rem;padding-top:.1rem}dd{margin:0}
.every article{border-top:2px solid var(--rule);padding:1.2rem 0}
.scroll{overflow-x:auto}table{border-collapse:collapse;font-size:.95rem;min-width:44rem}th,td{text-align:left;vertical-align:top;padding:.55rem 1.4rem .55rem 0;border-top:1px solid var(--rule);font-variant-numeric:tabular-nums}thead th{color:var(--ochre);border:0;font-size:1.1rem}
@media(max-width:640px){dl{grid-template-columns:1fr;gap:.1rem}dd{margin-bottom:.7rem}.strip{grid-template-columns:repeat(2,minmax(0,1fr))}}
@media print{nav{display:none}}
"""

if __name__ == "__main__":
    with open("../showcase/page.css", "w") as f:
        f.write(CSS)
    for fn in (index, bosses, fights, cast, people, worlds, tools, screens, light, audit, design):
        fn()
    miss = [(p, s) for p in glob.glob("../showcase/*.html") + glob.glob("../docs/*.html") for s in re.findall(r'(?:src|href)="([^"#]+)"', open(p, encoding="utf-8").read()) if not os.path.exists(os.path.join(os.path.dirname(p), s))]
    print("broken links:", miss[:5], len(miss))
