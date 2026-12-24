class_name UiInfo
## The card about one weapon or discipline, on the pause screen: hover or click with a mouse, tap with a finger.


## Everything that can be looked at, in the order it lies there: "w:arc", "p:focus".
static func entries(sim: Sim) -> Array:
	return sim.weapons.map(func(w: Dictionary) -> String: return "w:" + w.id) + sim.passives.keys().map(func(id: String) -> String: return "p:" + id)


## Where the list stands on the pause screen.
static func panel(u: Ui) -> Rect2:
	if u.k == 1:
		return Rect2(200, 14, 424, 336)
	var s := Screen.safe
	return Rect2(s.position.x + 214, s.position.y + 2, s.size.x - 214.0, s.size.y - 4.0)


static func slot(u: Ui, side: int, i: int) -> Rect2:
	var r := panel(u)
	var half := floorf((r.size.x - 20.0) / 2.0)
	var tall := 26.0 if u.k == 1 else 25.0
	return Rect2(r.position.x + 8.0 + side * (half + 4.0), r.position.y + 14.0 + u.lead + i * tall, half, tall - 2.0)


static func place(u: Ui, id: String) -> Rect2:
	var sim: Sim = u.game.sim
	var i := entries(sim).find(id)
	return slot(u, 0, i) if i < sim.weapons.size() else slot(u, 1, i - sim.weapons.size())


## The card lies over the other column, so the thing itself stays in sight. With fingers it leaves room below for its three buttons.
static func sheet(u: Ui, id: String) -> Rect2:
	var r := panel(u)
	var half := floorf((r.size.x - 20.0) / 2.0)
	if u.k == 2:
		return Rect2(r.position + Vector2(4, 4), Vector2(r.size.x - 8.0, r.size.y - 60.0))
	return Rect2(r.position.x + 8.0 + (half + 4.0 if id.begins_with("w:") else 0.0), r.position.y + 6.0, half, r.size.y - 12.0)


## [big line, rows of [text, colour, bright], facts of [name, value]]: all of it read from the tables and the rules.
static func about(sim: Sim, id: String) -> Dictionary:
	var what := id.substr(2)
	var arms := id.begins_with("w:")
	var d: Dictionary = Data.WEAPONS[what] if arms else Data.PASSIVES[what]
	var out := {"name": d.name, "facts": [], "steps": [], "notes": []}
	if arms:
		var w := sim.weapon(what)
		var evolved: bool = d.get("evolved", false)
		out.kind = "Evolved weapon" if evolved else "Weapon, level %d of %d" % [w.lvl, d.max]
		out.color = Ui.VIOLET if evolved else Ui.CYAN
		var found := Proof.weapon(sim, what)
		var wait := found.is_empty()
		out.facts.append(["Damage a blow", "..." if wait else str(roundi(found.blow))])
		out.facts.append(["Blows a second", "..." if wait else "%.1f" % found.blows])
		out.facts.append(["Damage a second", "..." if wait else str(roundi(found.second))])
		out.facts.append(["Critical", "%d%%, %.1f× damage" % [roundi(minf(1.0, sim.crit) * 100.0), sim.crit_mul]])
		out.facts.append(["Dealt so far", Ui.thousands(int(sim.damage_by.get(what, 0.0)))])
		if sim.mastery.get(what, 0) > 0:
			out.facts.append(["Mastery %d" % sim.mastery[what], "+%d%% damage" % roundi(sim.mastery[what] * Data.TUNE.mastery * 100.0)])
		for a: String in w.get("aug", []):
			out.notes.append(["%s: %s" % [Deep.AUGMENTS[a].name, UiCards._lower(Deep.AUGMENTS[a].line)], Ui.GOLD])
		for b: Dictionary in Data.BONDS:
			if b.id in sim.bonds and b.pair.any(func(side: Array) -> bool: return what in side):
				out.notes.append(["Bond, %s: %s" % [b.name, UiCards._lower(b.line)], Ui.GOLD])
		for v: Dictionary in Data.EVOLUTIONS:
			if v.from == what:
				var held: bool = sim.passives.has(v.with)
				out.notes.append(["Evolves at level %d with %s%s. It becomes %s: %s" % [d.max, Data.PASSIVES[v.with].name, ", which you hold" if held else "", Data.WEAPONS[v.to].name, UiCards._lower(Data.WEAPONS[v.to].levels[0])], Ui.VIOLET if held else Ui.SOFT])
			elif v.to == what:
				out.notes.append(["Grew out of %s" % Data.WEAPONS[v.from].name, Ui.SOFT])
	else:
		var tree: Dictionary = Data.TREES[d.tree]
		out.kind = "%s discipline, level %d of %d" % [tree.name, sim.passives[what], d.max]
		out.color = tree.color
		for f: Array in Proof.passive(sim, what):
			out.facts.append([f[0], "%s from %s" % [f[2], f[1]]])
		for v: Dictionary in Data.EVOLUTIONS:
			if v.with == what:
				var held := not sim.weapon(v.from).is_empty()
				out.notes.append(["Lets %s evolve%s" % [Data.WEAPONS[v.from].name, ", which you hold" if held else ""], Ui.VIOLET if held else Ui.SOFT])
	var lvl: int = sim.weapon(what).lvl if arms else sim.passives[what]
	for i in d.max:
		out.steps.append([d.levels[i], i < lvl])
	return out


static func draw(u: Ui, id: String) -> void:
	var sim: Sim = u.game.sim
	if not entries(sim).has(id):
		return
	var a := about(sim, id)
	var r := sheet(u, id)
	var from := place(u, id)
	var c: Color = a.color
	if u.k == 1:  # what it is about stays in sight beside it
		Kit.edge(u, Kit.shape(from, 5.0), Color(c, 0.95), 1.0)
	Kit.halo(u, r, Color(0, 0, 0, 0.6), 12.0, 12.0)
	Kit.fill(u, Kit.shape(r, 10.0), Color(0.02, 0.03, 0.055, 1.0), Color(0.02, 0.03, 0.055, 1.0))
	Kit.fill(u, Kit.shape(r, 10.0), Color(c.darkened(0.55), 0.6), Color(c.darkened(0.88), 0.7))
	Kit.edge(u, Kit.shape(r, 10.0), Color(c, 0.8), 1.0)
	var x := r.position.x + 10.0
	var wide := r.size.x - 20.0
	var y := r.position.y + 9.0
	u.icon(id.substr(2), Vector2(x, y))
	u.fit(a.name, Vector2(x + 31.0, y + 1.0), wide - 31.0, Color.WHITE, 0, u.lead + 1, 2)
	u.t(a.kind, Vector2(x + 31.0, y + u.lead + 5.0), c.lightened(0.25), 0, u.fine, 1)
	y += u.lead + u.fine + 13.0
	var top := y
	# with fingers the card is wide: numbers and notes to the right of the levels
	var two := u.k == 2
	var part := floorf((wide - 14.0) * 0.5) if two else wide
	var left := x
	if not a.facts.is_empty():
		for f: Array in a.facts:
			u.t(f[0], Vector2(left, y), Ui.SOFT, 0, u.fine)
			u.t(f[1], Vector2(left + part, y), Color.WHITE, 2, u.fine, 1)
			y += roundf(u.fine * 1.45)
		if id.begins_with("w:"):
			y = u.lines("Measured on one foe that stands still, with all you carry", Vector2(left, y), part, 2, Ui.DIM, 0, u.fine)
		y += 5.0
	var low := y
	if two:
		left = x + part + 14.0
		y = top
	for i in a.steps.size():
		var has: bool = a.steps[i][1]
		u.draw_rect(Rect2(left, y + u.fine * 0.2, 3, 3), Kit.soft(c if has else Ui.LINE))
		y = u.lines(a.steps[i][0], Vector2(left + 8.0, y), part - 8.0, 3, Ui.BONE if has else Ui.DIM, 0, u.fine) + 1.0
	y += 4.0
	for n: Array in a.notes:
		if two and low <= y:  # into the shorter column
			low = u.lines(n[0], Vector2(x, low), part, 5, n[1], 0, u.fine) + 3.0
		else:
			y = u.lines(n[0], Vector2(left, y), part, 5, n[1], 0, u.fine) + 3.0
	if Kit.log != null and maxf(y, low) > r.end.y:
		Kit.log.append([null, "card about " + id])
