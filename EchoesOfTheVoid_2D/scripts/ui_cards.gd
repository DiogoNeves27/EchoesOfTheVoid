class_name UiCards
## What a choice is, in words, and how it looks as a card or as a row on a merchant's cloth.

const TITLES := {"chest": "A champion's chest", "boon": "The shrine answers", "merchant": "The merchant spreads a cloth", "altar": "The altar asks a price", "artifact": "An artifact. Take one"}


static func title(sim: Sim) -> String:
	return TITLES.get(sim.choice_kind, "Level %d. Choose one" % sim.level)


static func as_rows(sim: Sim) -> bool:
	return sim.choice_kind in ["merchant", "altar"]


static func can_take(sim: Sim, i: int) -> bool:
	return sim.motes >= sim.choices[i].get("price", 0)


## {name, icon, kind, color, text, notes: [[text, color], ...], pips: [held, most], fancy, from: the weapon it grew out of}
static func describe(sim: Sim, c: Dictionary) -> Dictionary:
	var out := {"name": "", "icon": c.id, "kind": "", "color": Ui.LINE, "text": "", "notes": [], "pips": [0, 0], "fancy": false}
	match c.type:
		"weapon":
			var d: Dictionary = Data.WEAPONS[c.id]
			out.merge({"name": d.name, "kind": "New weapon" if c.lvl == 1 else "Weapon", "color": Ui.CYAN, "text": d.levels[c.lvl - 1], "pips": [c.lvl, d.max]}, true)
			for v: Dictionary in Data.EVOLUTIONS:
				if v.from == c.id:
					var held: bool = sim.passives.has(v.with)
					out.notes.append(["At its last level, evolves with %s%s" % [Data.PASSIVES[v.with].name, ", which you hold" if held else ""], Ui.VIOLET if held else Ui.DIM])
			if c.lvl == 1:
				for b: Dictionary in Data.BONDS:
					for side in 2:
						if c.id in b.pair[side] and b.pair[1 - side].any(func(id: String) -> bool: return not sim.weapon(id).is_empty()):
							out.notes.push_front(["Bond, %s: %s" % [b.name, _lower(b.line)], Ui.GOLD])
		"passive":
			var d: Dictionary = Data.PASSIVES[c.id]
			var tree: Dictionary = Data.TREES[d.tree]
			out.merge({"name": d.name, "kind": "%s discipline" % tree.name, "color": tree.color, "text": d.levels[c.lvl - 1], "pips": [c.lvl, d.max]}, true)
			var now := sim.tree_levels(d.tree)
			for k in 3:
				var step: int = Data.PATH[k]
				if now < step:
					out.notes.append(["%s %d of %d: %s" % [tree.name, now + 1, step, tree.at[k]], tree.color])
					break
			for v: Dictionary in Data.EVOLUTIONS:
				if v.with == c.id:
					var held: bool = not sim.weapon(v.from).is_empty()
					out.notes.append(["Lets %s evolve%s" % [Data.WEAPONS[v.from].name, ", which you hold" if held else ""], Ui.VIOLET if held else Ui.DIM])
		"evolve":
			out.merge({"name": Data.WEAPONS[c.id].name, "kind": "Evolution", "color": Ui.VIOLET, "text": Data.WEAPONS[c.id].levels[0], "fancy": true, "from": c.from}, true)
			out.notes.append(["%s becomes this" % Data.WEAPONS[c.from].name, Ui.VIOLET])
		"master":
			out.merge({"name": Data.WEAPONS[c.id].name, "kind": "Mastery %d" % c.lvl, "color": Ui.GOLD, "text": "+%d%% damage with this weapon" % roundi(Data.TUNE.mastery * 100.0)}, true)
		"augment":
			var d: Dictionary = Deep.AUGMENTS[c.id]
			out.merge({"name": d.name, "kind": "Augment for %s" % Data.WEAPONS[c.weapon].name, "color": Ui.GOLD, "text": d.line, "fancy": true, "from": c.weapon}, true)
			if c.has("over"):
				out.notes.append(["Takes the place of %s" % Deep.AUGMENTS[c.over].name, Ui.RED])
			else:
				out.notes.append(["Stays with this weapon, also when it evolves", Ui.DIM])
		"swap":
			var arms: bool = c.kind == "weapon"
			out = describe(sim, {"type": c.kind, "id": c.id, "lvl": c.lvl})
			var table: Dictionary = Data.WEAPONS if arms else Data.PASSIVES
			if arms or c.lvl > 1:
				out.text = table[c.id].levels[0]
			out.kind = "New weapon, in exchange" if arms else "New discipline, in exchange"
			out.notes = [["Takes the place of %s, at level %d" % [table[c.over].name, c.lvl], Ui.RED]] + out.notes.filter(func(n: Array) -> bool: return n[0].contains("volve")).slice(0, 1)
		"boon":
			out.merge({"name": Data.BOONS[c.id].name, "kind": "Boon", "color": Ui.GOLD, "text": Data.BOONS[c.id].line}, true)
		"artifact":
			out.merge({"name": Data.ARTIFACTS[c.id].name, "kind": "Artifact", "color": Ui.VIOLET, "text": Data.ARTIFACTS[c.id].line, "fancy": true}, true)
		"mend":
			out.merge({"name": "Mend", "kind": "Rest", "color": Color("7fd8a0"), "text": "Restores %d%% of your health" % roundi(Data.TUNE.mend * 100.0)}, true)
			out.notes.append(["You have %d of %d" % [ceili(sim.hp), roundi(sim.max_hp)], Ui.DIM])
		"train":
			out.merge({"name": "Train", "kind": "Study", "color": Ui.CYAN, "text": "Choose one more upgrade, as from a chest"}, true)
		"blood":
			out.merge({"name": "Give blood", "kind": "Bargain", "color": Ui.RED, "text": "Lose %d health now. Choose one of two artifacts" % roundi(sim.max_hp * 0.35)}, true)
		"curse":
			out.merge({"name": "Take the curse", "kind": "Bargain", "color": Ui.VIOLET, "text": "A chest and motes now. %s champions come at once" % ("Three" if sim.leg >= 4 else "Two")}, true)
		"leave":
			out.merge({"name": "Leave", "kind": ""}, true)
	return out


static func _lower(line: String) -> String:
	return line[0].to_lower() + line.substr(1)


static func draw(u: Ui) -> void:
	var sim: Sim = u.game.sim
	var a := u.area()
	if sim.choices.is_empty():
		return
	var words := title(sim).split(". ")
	var mid := floorf(a.get_center().x)
	var y := a.position.y + ((36.0 if as_rows(sim) else 20.0) if u.k == 1 else 3.0)
	var c: Color = {"level": Ui.CYAN, "altar": Ui.VIOLET, "artifact": Ui.VIOLET}.get(sim.choice_kind, Ui.GOLD)
	var size := u.head + (5 if u.k == 1 else 0)
	Kit.shade(u, Rect2(mid - 210.0, y - 5.0, 420.0, size + 8.0), Color(c.darkened(0.6), 0.55), 0)
	if u.k == 1:
		u.t(words[0], Vector2(mid, y), Color.WHITE, 1, size, 2)
		if words.size() > 1:
			u.t(words[1], Vector2(mid, y + 24.0), c, 1, u.lead, 1)
	else:
		u.t(title(sim), Vector2(mid, y), Color.WHITE, 1, size, 2)
	if as_rows(sim):
		_rows(u)
		return
	for i in sim.choices.size():
		var come := clampf((u.opened - i * 0.06) / 0.22, 0.0, 1.0) if Kit.log == null else 1.0
		var on: bool = i == (u.sel if u.k == 1 and u.sel < sim.choices.size() else u.card)
		card(u, u.rect("card%d" % i), describe(sim, sim.choices[i]), on, 1.0 - pow(1.0 - come, 3.0), i)
	if sim.dealt():
		u.draw_button("Reroll", "Reroll (%d)" % sim.rerolls if u.k > 1 else "R   Reroll (%d)" % sim.rerolls)
		u.draw_button("Banish", "Banish (%d)" % sim.banishes if u.k > 1 else "X   Banish (%d)" % sim.banishes)
		if u.k == 1:
			u.t("Banish removes the highlighted card for the rest of the journey", Vector2(320, 340), Ui.DIM, 1, u.fine)
	u.draw_button("Take it", "-", 1)


## Name, picture, what it is, how far along, what it does and what it leads to. come: 0..1, how far it has arrived.
static func card(u: Ui, r: Rect2, d: Dictionary, on: bool, come: float, number: int) -> void:
	var was := Kit.fade
	Kit.fade = was * come
	r.position.y += roundf(24.0 * (1.0 - come)) - (4.0 if on and u.k == 1 else 0.0)
	var c: Color = d.color
	var rich: bool = d.fancy
	var mid := floorf(r.get_center().x)
	var wide := r.size.x - 20.0
	var body := Kit.shape(r, 12.0)
	if on:
		Kit.halo(u, r, Color(c, 0.42), 14.0, 12.0)
	elif rich:
		Kit.halo(u, r, Color(c, 0.2 + 0.06 * sin(u.opened * 3.0)), 10.0, 12.0)
	Kit.fill(u, body, Color(0.02, 0.03, 0.055, 0.98), Color(0.02, 0.03, 0.055, 0.98))
	Kit.fill(u, body, Color(c.darkened(0.45), 0.75 if on else 0.42), Color(c.darkened(0.88), 0.7))
	var icon_r := 34.0 if u.k == 1 else 27.0
	var y := r.position.y + (11.0 if u.k == 1 else 9.0)
	var eye := Vector2(mid, y + u.fine + 9.0 + icon_r)
	if rich:
		_rays(u, eye, icon_r * 1.75, c)
	u.fit(d.kind, Vector2(mid, y), wide - (28.0 if u.k == 1 else 0.0), Ui.GOLD if rich else c.lightened(0.35), 1, u.fine + 1, 1)
	if u.k == 1:
		var cap := Rect2(r.position + Vector2(8, 7), Vector2(13, 13))
		Kit.fill(u, Kit.shape(cap, 3.0), Color(1, 1, 1, 0.16), Color(1, 1, 1, 0.07))
		u.t(str(number + 1), cap.get_center() - Vector2(0, 2.8), Color.WHITE if on else Ui.SOFT, 1, u.fine, 1)
	Kit.glow(u, eye, icon_r * 1.9, Color(c, 0.5 if on else 0.3))
	var stone := Kit.octagon(eye, icon_r)
	Kit.fill(u, stone, Color(c.darkened(0.6), 0.95), Color(c.darkened(0.88), 0.98))
	Kit.edge(u, stone, Ui.GOLD if rich else Color(c, 1.0 if on else 0.6), 1.5 if rich or on else 1.0)
	u.icon(d.icon, eye - Vector2(24, 24), 48.0)
	if d.has("from"):  # what it was, on its way to what it is
		var small := eye - Vector2(icon_r + 26.0, 0)
		u.gem(d.from, small, 13.0, Ui.CYAN)
		for q in 3:
			var x := small.x + 15.0 + q * 4.0
			u.draw_polyline(PackedVector2Array([Vector2(x, eye.y - 3), Vector2(x + 3, eye.y), Vector2(x, eye.y + 3)]), Kit.soft(Ui.GOLD, 0.35 + 0.65 * float(int(u.opened * 5.0) % 3 == q)), 1.2)
	y = eye.y + icon_r + 9.0
	y = u.lines(d.name, Vector2(mid, y), wide, 2, Color("ffe7b0") if rich else Color.WHITE, 1, u.lead + 2, 2)
	if d.pips[1] > 1:
		var step := Vector2(12, 4) if u.k == 1 else Vector2(16, 5)
		Kit.pips(u, Vector2(mid - (d.pips[1] * (step.x + 3.0) - 3.0) * 0.5, y + 1.0), d.pips[0], d.pips[1], Color(c, 0.75), step, 3.0, Color.WHITE)
		y += step.y + 5.0
		u.t("Level %d of %d" % [d.pips[0], d.pips[1]], Vector2(mid, y), Ui.SOFT, 1, u.fine)
		y += u.fine * 1.3
	y = u.lines(d.text, Vector2(mid, y + 5.0), wide, 4, Ui.BONE, 1, u.lead if u.k == 1 else u.body)
	var rows := []
	for n: Array in d.notes:
		for line in Kit.wrap(n[0], wide, u.fine):
			rows.append([line, n[1]])
	var step := u.fine * 1.25
	if Kit.log != null and rows.size() > int((r.end.y - 8.0 - y) / step):
		Kit.log.append([null, "notes of " + d.name])
	rows = rows.slice(0, maxi(0, int((r.end.y - 8.0 - y) / step)))
	var ny := r.end.y - 7.0 - rows.size() * step
	if not rows.is_empty():
		Kit.shade(u, Rect2(r.position.x + 12.0, ny - 6.0, r.size.x - 24.0, 1.0), Color(c, 0.5), 0)
	for row: Array in rows:
		u.t(row[0], Vector2(mid, ny), row[1], 1, u.fine)
		ny += step
	if on:
		Kit.edge(u, body, Color(c.lightened(0.25), 0.95), 1.5)
		Kit.brackets(u, r.grow(4.0 + sin(u.opened * 5.0) * 0.7), c.lightened(0.45), 11.0, 2.0)
	elif rich:
		Kit.edge(u, body, Color(Ui.GOLD, 0.55), 1.0)
	else:
		Kit.thread(u, r.position + Vector2(0, 0.5), Vector2(r.end.x - 12, r.position.y + 0.5), Color(c, 0.9), 1.5)
	if rich:  # a light that runs round the edge
		var way := fposmod(u.opened * 0.3 + number * 0.3, 1.0) * (r.size.x + r.size.y) * 2.0
		for tail in 14:
			var at := _round_edge(r, way - tail * 4.0)
			Kit.glow(u, at, 5.0 - tail * 0.25, Color(1.0, 0.9, 0.7, 0.8 - tail * 0.055))
	Kit.fade = was


## Light turning behind something precious.
static func _rays(u: Ui, at: Vector2, far: float, c: Color) -> void:
	for i in 12:
		var a := i * TAU / 12.0 + u.opened * 0.25
		var side := 0.13 if i % 2 == 0 else 0.07
		var long := far * (1.0 if i % 2 == 0 else 0.8)
		var tint := Ui.GOLD if i % 2 == 0 else c
		u.draw_polygon(PackedVector2Array([at, at + Vector2.from_angle(a - side) * long, at + Vector2.from_angle(a + side) * long]), PackedColorArray([Kit.soft(tint, 0.55), Color(tint, 0.0), Color(tint, 0.0)]))


static func _round_edge(r: Rect2, way: float) -> Vector2:
	way = fposmod(way, (r.size.x + r.size.y) * 2.0)
	if way < r.size.x:
		return r.position + Vector2(way, 0)
	way -= r.size.x
	if way < r.size.y:
		return r.position + Vector2(r.size.x, way)
	way -= r.size.y
	if way < r.size.x:
		return r.end - Vector2(way, 0)
	return Vector2(r.position.x, r.end.y - (way - r.size.x))


static func _rows(u: Ui) -> void:
	var sim: Sim = u.game.sim
	for i in sim.choices.size():
		var c: Dictionary = sim.choices[i]
		if c.type == "leave":
			u.draw_button("card%d" % i, "Leave")
			continue
		row(u, u.rect("card%d" % i), describe(sim, c), u._heat.get("card%d" % i, 0.0), c.get("price", -1), can_take(sim, i))
	if u.k == 1:
		u.item(sim.choice_kind, Vector2(134, 50), 1.0)
	if sim.choice_kind == "merchant":
		var first := u.rect("card0")
		var at := Vector2(first.end.x, 50.0 if u.k == 1 else u.area().position.y + 5.0)
		u.t(str(sim.motes), at, Ui.GOLD, 2, u.head, 2)
		u.icon("coin", at - Vector2(Kit.width(str(sim.motes), u.head, 2) + 20.0, 3.0), 16.0)
		if u.k == 1:
			u.t("You hold", at - Vector2(0, 11), Ui.DIM, 2, u.fine)


static func row(u: Ui, r: Rect2, d: Dictionary, lit: float, price: int, can: bool) -> void:
	var c: Color = d.color
	u.surface(r, c, lit if can else lit * 0.35)
	u.gem(d.icon, Vector2(r.position.x + 30.0, r.get_center().y), 20.0, c, 0.35 + 0.65 * lit if can else 0.0, Color.WHITE if can else Color(0.6, 0.64, 0.72))
	var x := r.position.x + 60.0
	var wide := r.end.x - x - (62.0 if price >= 0 else 12.0)
	var tall := u.lead + 2.0 + 6.0 + Kit.wrap(d.text, wide, u.body).size() * u.body * 1.25
	var y := r.get_center().y - tall * 0.5 + 1.0
	u.t(d.name, Vector2(x, y), Color.WHITE if can else Ui.DIM, 0, u.lead + 2, 1)
	u.t(d.kind, Vector2(x + Kit.width(d.name, u.lead + 2, 1) + 9.0, y + 2.0), Color(c.lightened(0.2), 1.0 if can else 0.6), 0, u.fine, 1)
	u.lines(d.text, Vector2(x, y + u.lead + 7.0), wide, 2, Ui.BONE if can else Ui.DIM)
	if price >= 0:
		u.t(str(price), Vector2(r.end.x - 14.0, r.get_center().y - u.head * 0.35), Ui.GOLD if can else Ui.RED, 2, u.head, 2)
		u.icon("coin", Vector2(r.end.x - 34.0 - Kit.width(str(price), u.head, 2), r.get_center().y - 8.0), 16.0)
