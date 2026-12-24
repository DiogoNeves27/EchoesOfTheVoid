class_name UiHud
## What stands over the fight: one layout for keys, one that leaves the lower corners to the thumbs.

const DARK := Color(0.008, 0.016, 0.035, 0.78)
const BLOOD := Color("e8713f")  # health: red is kept for danger, and for health that is nearly gone


static func _items(sim: Sim) -> Array:  # [icon, level, evolved, levels of mastery, augments]
	var out: Array = sim.weapons.map(func(w: Dictionary) -> Array: return [w.id, w.lvl, Data.WEAPONS[w.id].get("evolved", false), sim.mastery.get(w.id, 0), w.get("aug", []).size()])
	for id: String in sim.passives:
		out.append([id, sim.passives[id], false, 0, 0])
	return out


## Boxes first, then pictures, then letters: alternating them would cost a phone a draw call for each.
static func _slots(u: Ui, rects: Array, items: Array, weapons: int) -> void:
	for i in items.size():
		var r: Rect2 = rects[i]
		var evolved: bool = items[i][2]
		var c: Color = Ui.VIOLET if evolved else (Ui.CYAN if i < weapons else Data.TREES[Data.PASSIVES[items[i][0]].tree].color)
		Kit.fill(u, Kit.shape(r, 5.0), Color(c.darkened(0.55), 0.85) if evolved else Color(0.05, 0.085, 0.14, 0.82), Color(0.015, 0.025, 0.05, 0.86))
		if evolved:
			Kit.edge(u, Kit.shape(r, 5.0), Color(Ui.GOLD, 0.85), 1.0)
		elif items[i][3] == 0:
			var n: int = items[i][1]
			for d in n:
				u.draw_rect(Rect2(r.get_center().x - n * 2.5 + d * 5.0 + 0.5, r.end.y - 3.5, 4.0, 2.0), c)
	for i in items.size():
		for d: int in items[i][4]:  # a gold corner for each augment
			var at: Vector2 = rects[i].position + Vector2(d * 6.0 + 1.0, 1.0)
			u.draw_colored_polygon(PackedVector2Array([at, at + Vector2(6, 0), at + Vector2(0, 6)]), Ui.GOLD)
	for i in items.size():
		u.icon(items[i][0], rects[i].position + Vector2((rects[i].size.x - 24.0) / 2.0, 0.0 if not items[i][2] else (rects[i].size.y - 24.0) / 2.0))
	for i in items.size():
		if items[i][3] > 0:
			u.over("+%d" % items[i][3], Vector2(rects[i].end.x - 1, rects[i].end.y - u.fine * 0.8), Ui.GOLD, 2, u.fine, 2)


## Everything that runs out: [name, seconds left, of how many].
static func _effects(sim: Sim) -> Array:
	return [["Overdrive", sim.overdrive_t, 8.0], ["Stasis" if sim.shatter else "Stillness", sim.freeze_t, 4.0], ["Bastion", sim.bastion_t, 5.0], ["Stormfront", sim.storm_t, 6.0],
		["Phalanx", sim.phalanx_t, 5.5], ["Veil", sim.veil_t, 4.0], ["Borrowed blade", sim.fury_t, 45.0],
		["Chilled", sim.chill, 1.6, true], ["Jammed", sim.jammed, 3.0, true], ["Inked", sim.inked, 3.0, true], ["Mired", sim.mired, 5.0, true]].filter(func(e: Array) -> bool: return e[1] > 0.0)


## How many things are running out now.
static func running(sim: Sim) -> int:
	return _effects(sim).size()


## A centred line that can be read over snow and sky alike.
static func _line(u: Ui, text: String, at: Vector2, color: Color) -> void:
	var w := Kit.width(text, u.body, 1) + 60.0
	Kit.shade(u, Rect2(at.x - w * 0.5, at.y - 3.0, w, u.body * Kit.CAP + 6.0), DARK, 0)
	u.over(text, at, color, 1, u.body)


## Whether a great foe stands on the field: its bar takes the place of the goal.
static func _great(sim: Sim) -> bool:
	return sim.boss != null or sim.lord_fights()


## The one thing under way that has a clock on it.
static func _task(sim: Sim) -> String:
	for g: Array in sim.goals():
		if g[2] >= 0.0:
			return Strange.CLOCKS[g[0]] % ceili(g[2])
	return ""


## A small light for every level of this planet: done, underfoot, and to come. Those off the road are smaller.
static func _worlds(u: Ui, mid: float, y: float) -> void:
	var sim: Sim = u.game.sim
	if sim.task.is_empty():
		return
	var all := Planets.levels(sim.chapter)
	for i in all.size():
		var side: bool = all[i].get("optional", false)
		var here: bool = i == sim.level_i
		var at := Vector2(mid - (all.size() - 1) * 5.5 + i * 11, y + 2.0)
		var half := 2.0 if side else (4.0 if here else 3.0)
		var c: Color = Ui.GOLD if sim.done.has(i) else (Color("5a6c80") if not here else (Color.WHITE if fmod(u.game.view.clock, 1.2) < 0.6 else Ui.CYAN))
		for q: Array in [[half + 1.2, Color(0.01, 0.02, 0.04, 0.8)], [half, c]]:
			u.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -q[0]), at + Vector2(q[0], 0), at + Vector2(0, q[0]), at + Vector2(-q[0], 0)]), q[1])


static func _boss(u: Ui, r: Rect2) -> void:
	var sim: Sim = u.game.sim
	var foe: SimCore.Foe = sim.boss if sim.boss != null else sim.lord
	var lord: bool = foe == sim.lord
	var c := Color("e08a3c") if lord else Color("a55be0")
	var name: String = sim.brood.foes.lord.name if lord else Data.BOSSES[sim.boss_id].name
	var size := u.lead + (1 if u.k == 1 else 0)
	Kit.shade(u, Rect2(r.position.x - 50.0, r.position.y - size - 8.0, r.size.x + 100.0, size + r.size.y + 14.0), DARK, 0)
	var w := Kit.width(name, size, 2)
	u.over(name, Vector2(r.get_center().x + 9.0, r.position.y - size * Kit.CAP - 5.0), Color("f6e9ff") if not lord else Color("ffe9d2"), 1, size, 2)
	u.icon("lord" if lord else "crown", Vector2(r.get_center().x - w * 0.5 - 11.0, r.position.y - size * Kit.CAP * 0.5 - 13.0), 16.0)
	var part: float = foe.hp / foe.max_hp
	u.bar(r, part, c, u.lag("boss", part))
	for mark: float in ([0.5] if lord else [0.33, 0.66]):
		var x := r.position.x + r.size.x * mark
		u.draw_line(Vector2(x + 2.0, r.position.y - 1.0), Vector2(x - 2.0, r.end.y + 1.0), Color(0.01, 0.02, 0.04, 0.95), 2.0)
	var most := 2 if lord else 3
	for i in most:  # the phases it has: gone, now, to come
		var at := Vector2(r.get_center().x + (i - (most - 1) * 0.5) * 11.0, r.end.y + 6.0)
		var now: bool = i + 1 == sim.boss_phase
		var half := 3.2 if now else 2.2
		u.draw_colored_polygon(PackedVector2Array([at + Vector2(0, -half), at + Vector2(half, 0), at + Vector2(0, half), at + Vector2(-half, 0)]), Color.WHITE if now else (Color(c, 0.9) if i + 1 > sim.boss_phase else Color("3b4658")))
	u.over("Phase %d of %d" % [sim.boss_phase, most], Vector2(r.end.x, r.end.y + 3.5), Ui.SOFT, 2, u.fine)


static func _banner(u: Ui, mid: float, y: float) -> void:
	var sim: Sim = u.game.sim
	if sim.banner.is_empty() or u.screen != "play":
		return
	var a := clampf(minf(3.5 - sim.banner.t, sim.banner.t * 4.0), 0.0, 1.0)
	if sim.banner.has("small"):  # a power, picked up in mid-fight: keep the middle of the screen clear
		u.over(sim.banner.title if u.k > 1 else "%s: %s" % [sim.banner.title, UiCards._lower(sim.banner.sub)], Vector2(mid, y - 9), Color(1.0, 0.84, 0.54, a), 1, u.lead)
		return
	var won: bool = sim.won
	var c: Color = Ui.GOLD if won else Ui.CYAN
	var size := u.grand - 2 if u.k == 1 else u.head + 3
	var sub := _words(u, sim.banner.sub)
	var room := 440.0 if u.k == 1 else 320.0
	var rows := Kit.wrap(sub, room, u.lead, 1).size() if sub != "" else 0
	var open := 1.0 - pow(1.0 - clampf(sim.banner.t * 3.0, 0.0, 1.0), 3.0)
	var w := (maxf(Kit.width(sim.banner.title, size, 2), minf(room, Kit.width(sub, u.lead, 1))) + 130.0) * (0.4 + 0.6 * open)
	var tall := size + 10.0 + rows * u.lead * 1.3
	Kit.fade = a
	Kit.shade(u, Rect2(mid - w * 0.5, y - 8.0, w, tall), Color(0.01, 0.02, 0.045, 0.74), 0)
	for line: float in [y - 8.0, y - 8.0 + tall]:
		Kit.shade(u, Rect2(mid - w * 0.42 * open, line - 0.5, w * 0.84 * open, 1.0), Color(c, 0.9), 0)
	u.over(sim.banner.title, Vector2(mid, y), Color("ffe7b0") if won else Color.WHITE, 1, size, 2)
	if sub != "":
		u.lines(sub, Vector2(mid, y + size + 1.0), room, 2, Ui.BONE, 1, u.lead, 1)
	Kit.fade = 1.0


## The keys named in a hint, put in terms of the screen.
static func _words(u: Ui, line: String) -> String:
	return line if u.k == 1 else line.replace("Space:", "Dash:").replace("Q:", "Ult:").replace(", when the gold bar is full", ", when its ring is full")


## What has just been earned, for a few seconds. from: which way it slides in; at: its right end, or its middle for fingers.
static func _news(u: Ui, at: Vector2, from: Vector2) -> void:
	if u.game.news.is_empty():
		return
	var n: Dictionary = u.game.news[0]
	var a := clampf(minf(4.0 - n.t, n.t * 4.0), 0.0, 1.0)
	var come := 1.0 - pow(1.0 - a, 3.0)
	var w := maxf(Kit.width(n.title, u.lead, 2), Kit.width(n.line, u.fine)) + 54.0
	var r := Rect2(at.x - w * (1.0 if from.x > 0.0 else 0.5), at.y, w, 36)
	r.position += from * (1.0 - come)
	Kit.fade = a
	Kit.halo(u, r, Color(Ui.GOLD, 0.2), 8.0)
	u.panel(r, Ui.GOLD)
	if n.has("hero"):
		u.sprite(n.hero, r.position + Vector2(22, 18), 2, 0, Color.WHITE, 1.0, r.grow(-1.0))
	else:
		u.gem("relic", r.position + Vector2(21, 18), 13.0, Ui.GOLD, 0.6)
	u.t(n.title, r.position + Vector2(42, 8), Ui.GOLD, 0, u.lead, 2)
	u.t(n.line, r.position + Vector2(42, 22), Ui.SOFT, 0, u.fine)
	Kit.fade = 1.0


## The hero's health; it beats when little is left.
static func _health(u: Ui, r: Rect2, size: int) -> void:
	var sim: Sim = u.game.sim
	var part := sim.hp / sim.max_hp
	var low := part < 0.3
	if low:
		Kit.halo(u, r, Color(Ui.RED, 0.3 + 0.25 * sin(u.game.view.clock * 7.0)), 7.0)
	u.bar(r, part, Ui.RED if low else BLOOD, u.lag("hp", part))
	if sim.skin > 0.5:  # a barrier lies over it
		u.draw_rect(Rect2(r.position, Vector2(r.size.x * minf(1.0, sim.skin / sim.max_hp), 3.0)), Kit.soft(Ui.CYAN))
	u.over("%d / %d" % [ceili(sim.hp), roundi(sim.max_hp)], Vector2(r.get_center().x, r.get_center().y - size * 0.35), Color.WHITE, 1, size, 2)


## The shield of Aegis Ward, and how soon it returns.
static func _ward(u: Ui, at: Vector2) -> void:
	var sim: Sim = u.game.sim
	if sim.ward <= 0.0:
		return
	var up: bool = sim.shield <= 0.0
	u.gem("bulwark", at, 14.0, Ui.GOLD if up else Ui.LINE, 0.5 if up else 0.0, Color.WHITE if up else Color(0.55, 0.6, 0.7))
	if not up:
		u.draw_arc(at, 16.0, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - sim.shield / sim.ward), 24, Ui.GOLD, 1.5, true)


## What runs out, each with the time it has left.
static func _running(u: Ui, at: Vector2, w: float) -> void:
	for e: Array in _effects(u.game.sim):
		var tall := u.body + 5.0
		var c := Color("ff9a5c") if e.size() > 3 else Ui.GOLD  # what holds the hero back burns another colour
		Kit.shade(u, Rect2(at, Vector2(w + 24.0, tall)), DARK, 1)
		u.draw_rect(Rect2(at, Vector2(2, tall)), c)
		u.over("%s  %.0f" % [e[0], ceilf(e[1])] if e.size() < 4 else e[0], at + Vector2(7, 3), c, 0, u.body)
		u.draw_rect(Rect2(at + Vector2(2, tall - 1.5), Vector2(w * minf(1.0, e[1] / e[2]), 1.5)), c)
		at.y += tall + 3.0


static func _middle(u: Ui, mid: float, y: float) -> void:
	var sim: Sim = u.game.sim
	var touch := u.k > 1
	u.over(Ui.clock_text(sim.t), Vector2(mid, y), Color.WHITE, 1, u.head + 2, 2)
	_worlds(u, mid, y + 18.0)
	var line := y + 30.0
	if _great(sim):
		var wide := 252.0 if touch else 300.0
		_boss(u, Rect2(mid - wide * 0.5, y + 46.0, wide, 9))
	elif sim.goal_line() != "":
		_line(u, sim.goal_line(), Vector2(mid, line), Ui.BONE)
	elif not sim.won and sim.task.is_empty():
		var left := maxf(0.0, sim.run_length - sim.t)
		_line(u, ("Boss in %s" % Ui.clock_text(left)) if touch else "%s wakes in %s" % [Data.BOSSES[sim.boss_id].name, Ui.clock_text(left)], Vector2(mid, line), Ui.GOLD if left < 30.0 else Ui.BONE)
	var task := _task(sim)
	if task != "":
		_line(u, task, Vector2(mid, y + (74.0 if _great(sim) else 47.0)), Color("ffc46a"))
	_banner(u, mid, y + 92.0)


## The way to the next level, along the whole upper edge.
static func _learning(u: Ui, r: Rect2) -> void:
	var sim: Sim = u.game.sim
	var part := clampf(float(sim.xp) / sim.need(), 0.0, 1.0)
	u.draw_rect(r, Color(0.01, 0.02, 0.04, 0.8))
	Kit.fill(u, PackedVector2Array([r.position, Vector2(r.position.x + r.size.x * part, r.position.y), Vector2(r.position.x + r.size.x * part, r.end.y), Vector2(r.position.x, r.end.y)]), Ui.CYAN, Ui.TEAL)
	Kit.glow(u, Vector2(r.position.x + r.size.x * part, r.get_center().y), 9.0, Color(Ui.CYAN, 0.7))


static func keys(u: Ui) -> void:
	var sim: Sim = u.game.sim
	var wide := Screen.size.x
	var hero: Color = sim.hero.color
	Kit.shade(u, Rect2(0, 0, 262, 52), DARK, 1)
	Kit.shade(u, Rect2(wide - 130, 0, 130, 42), DARK, -1)
	_learning(u, Rect2(0, 0, wide, 3))
	var stone := Kit.octagon(Vector2(22, 24), 15.0)
	Kit.fill(u, stone, hero.darkened(0.5), hero.darkened(0.85))
	Kit.edge(u, stone, Color(hero, 0.9), 1.0)
	u.over(str(sim.level), Vector2(22, 19.5), Color.WHITE, 1, 13, 2)
	u.over("Level", Vector2(22, 43), Ui.SOFT, 1, u.fine)
	_health(u, Rect2(43, 10, 156, 14), 10)
	var most := sim.dash_max()
	var pip := 48.0 / most
	for i in most:  # one bar for each charge
		var part := 1.0 if i < sim.dashes else (1.0 - sim.dash_cd / sim.dash_cooldown() if i == sim.dashes else 0.0)
		u.bar(Rect2(43 + i * pip, 30, pip - 2.0, 5), part, Ui.CYAN if i < sim.dashes else Ui.LINE)
	u.over("Dash", Vector2(66, 40), Color.WHITE if sim.dashes > 0 else Ui.DIM, 1, u.fine)
	u.bar(Rect2(97, 30, 48, 5), sim.meter(), hero)
	u.over(sim.hero.trait_name, Vector2(121, 40), hero.lightened(0.3), 1, u.fine)
	var full := sim.reso >= 100.0
	var ult := Rect2(151, 30, 48, 5)
	if full:
		Kit.halo(u, ult, Color(Ui.GOLD, 0.45 + 0.25 * sin(u.game.view.clock * 8.0)), 7.0)
	u.bar(ult, sim.reso / 100.0, Color("fff2cf") if full else Ui.GOLD)
	u.over("Q  Ready" if full else "Q  %d%%" % int(sim.reso), Vector2(175, 40), Color("ffe7b0") if full else Ui.SOFT, 1, u.fine)
	_ward(u, Vector2(220, 24))
	_running(u, Vector2(6, 58), 96.0)
	u.over(Ui.thousands(sim.kills), Vector2(wide - 8, 10), Color.WHITE, 2, u.lead)
	u.over("felled", Vector2(wide - 13 - Kit.width(Ui.thousands(sim.kills), u.lead, 1), 12), Ui.SOFT, 2, u.fine)
	u.over(str(sim.motes), Vector2(wide - 8, 26), Ui.GOLD, 2, u.lead)
	u.icon("coin", Vector2(wide - 27 - Kit.width(str(sim.motes), u.lead, 1), 22), 16.0)
	_pace(u, Vector2(wide - 100, 10))
	if sim.leg == 0 and sim.past == 0.0 and sim.t < 15.0:  # a reminder at the start, then out of the way
		u.over("Esc pauses, M mutes", Vector2(wide - 8, 116), Ui.SOFT, 2, u.fine)
	var items := _items(sim)
	var rects := range(items.size()).map(func(i: int) -> Rect2: return Rect2(6.0 + i * 30.0 + (8.0 if i >= sim.weapons.size() else 0.0), Screen.size.y - 34.0, 27, 28))
	_slots(u, rects, items, sim.weapons.size())
	for i in sim.artifacts.size():
		u.icon(sim.artifacts[i], Vector2(wide - 24.0 - (i % 6) * 19.0, Screen.size.y - 23.0 - (i / 6) * 19.0), 16.0)
	if u.screen != "play":  # under the cards the middle belongs to their title
		return
	Minimap.draw(u)
	_middle(u, mid_of(), 9.0)
	if sim.manual and sim.leg == 0 and sim.past == 0.0 and sim.t > 1.0 and sim.t < 9.0:
		_line(u, "Point with the mouse. Your weapons keep firing that way.", Vector2(mid_of(), Screen.size.y - 62.0), Ui.BONE)
	_news(u, Vector2(wide - 8.0, Screen.size.y - 90.0), Vector2(60, 0))


## How fast the game runs, when that is not as it was made.
static func _pace(u: Ui, at: Vector2) -> void:
	var n: int = u.game.save.settings.speed
	if n > 0:
		u.over(UiSettings.choices("speed")[n], at, Ui.CYAN, 2, u.lead)


static func mid_of() -> float:
	return floorf(Screen.size.x * 0.5)


static func fingers(u: Ui) -> void:
	var sim: Sim = u.game.sim
	var s := Screen.safe
	var x := s.position.x
	var y := s.position.y
	Kit.shade(u, Rect2(0, 0, x + 240, y + 52), DARK, 1)
	_learning(u, Rect2(x, y, s.size.x, 4))
	_health(u, Rect2(x + 2, y + 9, 180, 18), 13)
	u.over("Level %d" % sim.level, Vector2(x + 4, y + 35), Color.WHITE, 0, u.body, 2)
	u.bar(Rect2(x + 68, y + 35, 114, 8), sim.meter(), sim.hero.color)
	_ward(u, Vector2(x + 202, y + 25))
	# what the hero carries sits under the health bar: the lower corners belong to the thumbs
	var items := _items(sim)
	var n := sim.weapons.size()
	_slots(u, range(items.size()).map(func(i: int) -> Rect2: return Rect2(x + 2 + (i if i < n else i - n) * 29.0, y + 52 + (0 if i < n else 31), 27, 28)), items, n)
	for i in sim.artifacts.size():
		u.icon(sim.artifacts[i], Vector2(x + 2 + (i % 6) * 19.0, y + 115 + (i / 6) * 18.0), 16.0)
	_running(u, Vector2(x + 2, y + 136 + (18 if sim.artifacts.size() > 6 else 0)), 104.0)
	if u.screen != "play":
		return
	u.over(Ui.thousands(sim.kills), Vector2(s.end.x - 54, y + 10), Color.WHITE, 2, u.lead)
	u.icon("skull", Vector2(s.end.x - 74 - Kit.width(Ui.thousands(sim.kills), u.lead, 1), y + 7), 16.0)
	u.over(str(sim.motes), Vector2(s.end.x - 54, y + 29), Ui.GOLD, 2, u.lead)
	u.icon("coin", Vector2(s.end.x - 74 - Kit.width(str(sim.motes), u.lead, 1), y + 26), 16.0)
	_pace(u, Vector2(s.end.x - 130, y + 10))
	Minimap.draw(u)
	_middle(u, mid_of(), y + 10.0)
	_news(u, Vector2(mid_of(), s.end.y - 42.0), Vector2(0, 40))
