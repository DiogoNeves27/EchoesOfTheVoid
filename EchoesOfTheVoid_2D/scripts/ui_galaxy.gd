class_name UiGalaxy
## The map of the galaxy, the page of a planet with the road through its levels, and the flights between. Both interfaces share it.

const SPOT := 48.0  # what can be pressed round a planet or a level: a fingertip
const BIG := preload("res://assets/art/planets.png")
const SMALL := preload("res://assets/art/planets_small.png")
const SHIP := preload("res://assets/art/ship.png")


static var arm := 0  # the half of the map that is shown


## Turns the map to the arm a planet lies in.
static func _face(i: int) -> void:
	arm = i / Data.ARM


static func _side(u: Ui) -> float:
	return 204.0 if u.k == 1 else 236.0


static func _panel(u: Ui) -> Rect2:
	var a := u.area()
	var w := _side(u)
	return Rect2(a.end.x - w - (8.0 if u.k == 1 else 0.0), a.position.y + (8.0 if u.k == 1 else 0.0), w, a.size.y - (16.0 if u.k == 1 else 0.0))


## Where a planet lies on the screen.
static func place(u: Ui, i: int) -> Vector2:
	var a := u.area()
	var room := Rect2(a.position, Vector2(_panel(u).position.x - a.position.x, a.size.y)).grow_individual(-26, -34, -26, -40 if u.k == 1 else -70)
	if i / Data.ARM != arm:  # over the edge: where the road leaves this half, or comes into it
		return (room.position + room.size * (Vector2(1.03, 0.02) if arm == 0 else Vector2(-0.03, 0.9))).round()
	return (room.position + room.size * Planets.SKY[Data.STAGES[i].id].at).round()


## The planets of the arm that is shown.
static func _here() -> Array:
	return range(arm * Data.ARM, mini(Data.STAGES.size(), (arm + 1) * Data.ARM))


## Where a level lies on its planet's page.
static func stop(u: Ui, i: int) -> Vector2:
	var all := Planets.levels(u.game.sim.chapter)
	var r := _ground(u)
	var gap := (r.size.x - SPOT) / maxi(1, all.size() - 1)
	var y := 0.36 if i % 2 == 0 else 0.58
	if all[i].get("optional", false):
		y = 0.86
	elif all[i].kind == "boss":
		y = 0.42
	return Vector2(r.position.x + SPOT * 0.5 + gap * i, r.position.y + 14.0 + (r.size.y - 32.0) * y).round()


static func _ground(u: Ui) -> Rect2:
	var a := u.area()
	var left := _side(u) + (16.0 if u.k == 1 else 6.0)
	return Rect2(a.position.x + left, a.position.y + (8.0 if u.k == 1 else 0.0), a.size.x - left - (8.0 if u.k == 1 else 0.0), a.size.y - (124.0 if u.k == 1 else 128.0))


static func build(u: Ui) -> void:
	var g: Node = u.game
	var tall := 24.0 if u.k == 1 else 46.0
	var p := _panel(u)
	if u.screen == "galaxy":
		_face(u.spot)
		if Data.STAGES.size() > Data.ARM:
			var a := u.area()
			var other := (1 - arm) * Data.ARM
			u._button(Rect2(p.position.x - 128.0 - 12.0, a.end.y - tall - 8.0, 128.0, tall), g.look_at_planet.bind(other), "The far arm" if arm == 0 else "The near arm")
		for i: int in _here():
			u._button(Rect2(place(u, i) - Vector2(SPOT, SPOT) * 0.5, Vector2(SPOT, SPOT)), g.look_at_planet.bind(i), "planet%d" % i)
		u._button(Rect2(p.position.x + 8, p.end.y - tall * 2.0 - 14.0, p.size.x - 16, tall), g.fly, "Fly here", can_fly(u, u.spot))
		u._button(Rect2(p.position.x + 8, p.end.y - tall - 8.0, p.size.x - 16, tall), g.leave, "Leave for now")
		return
	p.position.x = u.area().position.x + (8.0 if u.k == 1 else 0.0)
	var r := _ground(u)
	for i in Planets.levels(g.sim.chapter).size():
		u._button(Rect2(stop(u, i) - Vector2(SPOT, SPOT) * 0.5 + Vector2(1, 0), Vector2(SPOT - 2.0, SPOT)), g.look_at_level.bind(i), "level%d" % i)
	var foot := u.area().end.y - (8.0 if u.k == 1 else 0.0)
	var wide := 130.0 if u.k == 1 else 150.0
	u._button(Rect2(r.end.x - wide - 8.0, foot - tall - 8.0, wide, tall), g.enter_level, "Enter", Planets.open(g.sim.chapter, g.sim.done).has(u.spot))
	u._button(Rect2(p.position.x + 8, p.end.y - tall * 2.0 - 14.0, p.size.x - 16, tall), g.sleep_over, "Rest", g.sim.motes >= g.sim.bed_price() and g.sim.hp < g.sim.max_hp)
	u._button(Rect2(p.position.x + 8, p.end.y - tall - 8.0, p.size.x - 16, tall), g.leave, "Leave for now")


static func can_fly(u: Ui, i: int) -> bool:
	return u.game.save.reached(i) and not u.game.sim.silenced(i)


## The road between two planets bends, as roads through space do.
static func _bend(from: Vector2, to: Vector2, k: float) -> Vector2:
	return from.lerp(to, k) + (to - from).orthogonal() * 0.16 * sin(k * PI)


## A line of dashes from one place to another. run: how fast they travel.
static func _dashes(u: Ui, from: Vector2, to: Vector2, clear: Vector2, color: Color, wide: float, dash: float, run: float, bent: bool = false) -> void:
	var long := from.distance_to(to)
	var step := dash * 2.0
	var at := clear.x + fposmod(u.opened * run, step)
	while at < long - clear.y:
		var a := at / long
		var b := minf(at + dash, long - clear.y) / long
		u.draw_line(_bend(from, to, a) if bent else from.lerp(to, a), _bend(from, to, b) if bent else from.lerp(to, b), Kit.soft(color), wide, true)
		at += step


static func small(u: Ui, i: int, at: Vector2, scale: float = 1.0, tint: Color = Color.WHITE) -> void:
	var n := SMALL.get_height()
	var size := Vector2.ONE * n * Ui.crisp(scale, 1.0)
	u.draw_texture_rect_region(SMALL, Rect2(at - size * 0.5, size), Rect2(i * n, 0, n, n), Kit.soft(tint))


## Routes and planets. pick: the planet looked at, or -1.
static func _sky(u: Ui, pick: int) -> void:
	var g: Node = u.game
	var clock: float = g.view.clock
	for i in range(maxi(0, arm * Data.ARM - 1), mini(Data.STAGES.size() - 1, (arm + 1) * Data.ARM)):
		var known: bool = g.save.reached(i + 1)
		var a := place(u, i)
		var b := place(u, i + 1)
		var gap := Vector2(28, 28)
		if g.sim.silenced(i):  # travelled in this journey
			var line := PackedVector2Array()
			var long := a.distance_to(b)
			for k in 17:
				line.append(_bend(a, b, lerpf(gap.x / long, 1.0 - gap.y / long, k / 16.0)))
			u.draw_polyline(line, Kit.soft(Ui.GOLD, 0.25), 5.0, true)
			u.draw_polyline(line, Kit.soft(Ui.GOLD, 0.95), 1.5, true)
		elif known:
			_dashes(u, a, b, gap, Color(Ui.CYAN, 0.85), 1.5, 5.0, 9.0, true)
		else:
			_dashes(u, a, b, gap, Color("56647e", 0.7), 1.0, 2.5, 0.0, true)
	for i: int in _here():
		var id: String = Data.STAGES[i].id
		var at := place(u, i)
		var sky: Dictionary = Planets.SKY[id]
		var known: bool = g.save.reached(i)
		var freed: bool = g.sim.silenced(i)
		var flat := Vector2(1.0, 0.55)
		var sun: Vector2 = at - Vector2.from_angle(sky.orbit.y) * sky.orbit.x * flat
		var ring := PackedVector2Array()
		for k in 41:  # the path round its star
			ring.append(sun + Vector2.from_angle(k * TAU / 40.0) * sky.orbit.x * flat)
		u.draw_polyline(ring, Kit.soft(sky.star, 0.28 if known else 0.12), 1.0, true)
		Kit.glow(u, sun, 15.0 * (1.0 + 0.08 * sin(clock * 1.7 + i)), Color(sky.star, 0.75 if known else 0.25))
		u.draw_circle(sun, 2.5, Kit.soft((sky.star as Color).lightened(0.5), 1.0 if known else 0.4), true, -1.0, true)
		var moon: Vector2 = sun + Vector2.from_angle(clock * 0.35 + i) * sky.orbit.x * 0.5 * flat
		u.draw_circle(moon, 1.6, Kit.soft(sky.star.lerp(Color("3a4254"), 0.4), 0.9 if known else 0.4), true, -1.0, true)
	for i: int in _here():
		var at := place(u, i)
		var known: bool = g.save.reached(i)
		var freed: bool = g.sim.silenced(i)
		var on := i == pick
		var c: Color = Ui.GOLD if freed else (Ui.CYAN if known else Color("64738c"))
		if known:
			Kit.glow(u, at, 50.0 if on else 40.0, Color(Data.STAGES[i].color if not freed else Ui.GOLD, 0.5 if on else 0.28))
		small(u, i, at, 1.0, Color.WHITE if known else Color(0.16, 0.2, 0.29))
		_progress(u, i, at, 27.0, c, known)
		if on:
			var wide := 33.0 + sin(clock * 4.0)
			for q in 4:
				u.draw_arc(at, wide, q * PI * 0.5 + 0.45 + u.opened * 0.3, q * PI * 0.5 + 1.12 + u.opened * 0.3, 12, Kit.soft(Color.WHITE), 1.5, true)
		if not known:
			u.icon("lock", at - Vector2(8, 8), 16.0)
		if freed:
			u.gem("crown", at + Vector2(19, -19), 9.5, Ui.GOLD, 0.6)
		var name: String = Data.STAGES[i].name if known else "Unknown"
		u.over(name, at + Vector2(0, 34), Color.WHITE if on else (Ui.GOLD if freed else (Ui.BONE if known else Ui.DIM)), 1, u.fine + 1 if u.k == 1 else u.fine, 2 if on else 1)


## The levels of a planet as a ring round it, one arc for each: lit when it has ever been cleared.
static func _progress(u: Ui, i: int, at: Vector2, r: float, c: Color, known: bool) -> void:
	var all := Planets.levels(i)
	var part := TAU / all.size()
	for q in all.size():
		var had: bool = u.game.save.trail(i, q)[0] > 0
		u.draw_arc(at, r, -PI / 2.0 + q * part + 0.07, -PI / 2.0 + (q + 1) * part - 0.07, 10, Kit.soft(c if had else Color("6f82a0"), 1.0 if had else (0.42 if known else 0.2)), 2.2 if had else 1.2, true)


static func _ship(u: Ui, at: Vector2, a: float, burning: bool) -> void:
	Kit.glow(u, at, 24.0, Color(Ui.CYAN, 0.35))
	u.draw_set_transform(u.origin() + at, a)
	if burning:
		var r := 16.0 + 6.0 * sin(u.opened * 40.0)
		for y: float in [-3.0, 3.0]:
			u.draw_polygon(PackedVector2Array([Vector2(-13, y - 1.8), Vector2(-13 - r, y), Vector2(-13, y + 1.8)]), PackedColorArray([Color("d8fbff"), Color(Ui.CYAN, 0.0), Color("d8fbff")]))
	u.draw_texture(SHIP, -SHIP.get_size() * 0.5, Kit.soft(Color.WHITE))
	u.home()


## Where the ship waits: by the planet it left last, or at the edge of the map.
static func _berth(u: Ui) -> Vector2:
	var sim: Sim = u.game.sim
	return Vector2(u.area().position.x + 24.0, u.area().get_center().y - 40.0) if sim.bosses_felled.is_empty() else place(u, sim.chapter) + Vector2(-26, -24)


static func galaxy(u: Ui) -> void:
	_face(u.spot)
	_sky(u, u.spot)
	var sim: Sim = u.game.sim
	var a := u.area()
	var keys := u.k == 1
	_ship(u, _berth(u), -0.5, false)
	u.header("Choose where to fly")
	u.t("%s, level %d. Tyrants broken: %d of %d" % [sim.hero.name, sim.level, sim.bosses_felled.size(), Data.STAGES.size()], a.position + (Vector2(26, 37) if keys else Vector2(12, 31)), Ui.SOFT, 0, u.fine)
	var foot := a.end.y - (14.0 if keys else 10.0)
	var x := a.position.x + (16.0 if keys else 4.0)
	for e: Array in [["Freed", Ui.GOLD], ["Open", Ui.CYAN], ["No route yet", Color("64738c")]]:
		u.draw_circle(Vector2(x + 3.0, foot + u.fine * 0.35), 3.0, Kit.soft(e[1]), true, -1.0, true)
		u.t(e[0], Vector2(x + 10.0, foot), Ui.SOFT, 0, u.fine)
		x += Kit.width(e[0], u.fine) + 24.0
	var r := _panel(u)
	var i := u.spot
	var st: Dictionary = Data.STAGES[i]
	var known := u.game.save.reached(i) as bool
	var freed: bool = sim.silenced(i)
	var y := _portrait_panel(u, r, i, 128.0 if keys else 96.0, known, "Freed" if freed else ("Open" if known else "No route yet"), Ui.GOLD if freed else (Ui.CYAN if known else Ui.DIM))
	if not known:
		u.lines("No route yet. Break the tyrant of %s first." % (Data.STAGES[i - 1].name if u.game.save.reached(i - 1) else "the planet before it"), Vector2(r.position.x + 12, y), r.size.x - 24.0, 4, Ui.SOFT)
	else:
		_facts(u, i, r.position.x + 12.0, y, r.size.x - 24.0)
	u.draw_button("Fly here", "Tyrant broken" if freed else ("No route yet" if not known else "Fly here"), 1)
	u.draw_button("Leave for now")
	if Data.STAGES.size() > Data.ARM:
		u.draw_button("The far arm" if arm == 0 else "The near arm")


## A panel with the planet rising behind its name. Returns where the words begin.
static func _portrait_panel(u: Ui, r: Rect2, i: int, tall: float, known: bool, state: String, c: Color) -> float:
	var st: Dictionary = Data.STAGES[i]
	u.panel(r, st.color if known else Ui.LINE)
	var sky := Rect2(r.position + Vector2(1, 1), Vector2(r.size.x - 2.0, tall))
	Kit.glow(u, Vector2(sky.get_center().x, sky.position.y + tall * 0.75), minf(tall, sky.size.x * 0.5), Color(st.color, 0.4 if known else 0.1), 0.6)
	var n := float(BIG.get_height())
	var k := Ui.crisp(sky.size.x * 0.92 / 100.0, 1.0)
	var part := Vector2(minf(n, floorf(sky.size.x / k)), floorf((tall - 6.0) / k))
	u.draw_texture_rect_region(BIG, Rect2(Vector2(sky.get_center().x - part.x * k * 0.5, sky.position.y + 6.0), part * k), Rect2(Vector2(i * n + floorf((n - part.x) * 0.5), 6), part), Kit.soft(Color.WHITE if known else Color(0.1, 0.13, 0.2)))
	Kit.fill(u, PackedVector2Array([Vector2(sky.position.x, sky.end.y - tall * 0.62), Vector2(sky.end.x, sky.end.y - tall * 0.62), Vector2(sky.end.x, sky.end.y + 0.5), Vector2(sky.position.x, sky.end.y + 0.5)]), Color(0.055, 0.085, 0.14, 0.0), Color(0.055, 0.085, 0.14, 1.0))
	if not known:
		u.gem("lock", Vector2(sky.get_center().x, sky.position.y + tall * 0.4), 16.0, Ui.LINE)
	var y := sky.end.y - u.head - 6.0
	u.over(state, Vector2(r.position.x + 12, y - u.fine - 3.0), c, 0, u.fine)
	u.over(st.name if known else "Unknown", Vector2(r.position.x + 12, y), Color.WHITE, 0, u.head + 1, 2)
	return y + u.head + 6.0


## What is known of a planet.
static func _facts(u: Ui, i: int, x: float, y: float, wide: float, short: bool = false) -> float:
	var st: Dictionary = Data.STAGES[i]
	var sky: Dictionary = Planets.SKY[st.id]
	var save: Save = u.game.save
	var sim: Sim = u.game.sim
	if not short:
		y = u.lines(sky.text, Vector2(x, y), wide, 4, Ui.SOFT, 0, u.body if u.k == 1 else u.fine) + 4.0
	var step := u.fine * 1.55
	var side := x + (46.0 if u.k == 1 else 56.0)
	u.t("Danger", Vector2(x, y), Ui.DIM, 0, u.fine)
	Kit.pips(u, Vector2(side, y + 0.5), sky.danger, Data.STAGES.size(), Color("ff9a5a"), Vector2(9.0 * 8.0 / Data.STAGES.size(), 5))
	y += step
	u.t("Levels", Vector2(x, y), Ui.DIM, 0, u.fine)
	u.t("%d of %d known" % [save.levels_cleared(i), Planets.levels(i).size()], Vector2(side, y), Ui.BONE, 0, u.fine, 1)
	y += step
	u.t("Tyrant", Vector2(x, y), Ui.DIM, 0, u.fine)
	var fell: bool = save.freed(i)
	u.fit(Data.BOSSES[st.boss].name.get_slice(",", 0) if fell else "Unseen", Vector2(side, y), wide - side + x, Ui.BONE if fell else Ui.DIM, 0, u.fine, 1)
	y += step
	var omen: Dictionary = Planets.OMENS[Planets.omen_of(sim.run_seed, i, fell)]
	if fell and not sim.silenced(i):
		u.t("Now", Vector2(x, y), Ui.DIM, 0, u.fine)
		u.t(omen.name, Vector2(side, y), Ui.VIOLET, 0, u.fine, 1)
		return u.lines(omen.line, Vector2(x, y + step), wide, 2, Ui.VIOLET, 0, u.fine)
	u.t("Sky", Vector2(x, y), Ui.DIM, 0, u.fine)
	return u.lines(sky.sky, Vector2(side, y), wide - side + x, 2, Ui.BONE, 0, u.fine)


# ---- a planet --------------------------------------------------------------------------------------------------------
static func planet(u: Ui) -> void:
	var sim: Sim = u.game.sim
	var a := u.area()
	var i: int = sim.chapter
	var keys := u.k == 1
	var r := Rect2(a.position.x + (8.0 if keys else 0.0), a.position.y + (8.0 if keys else 0.0), _side(u), a.size.y - (16.0 if keys else 0.0))
	var y := _portrait_panel(u, r, i, 104.0 if keys else 72.0, true, "You are here", Ui.CYAN)
	var x := r.position.x + 12.0
	_facts(u, i, x, y, r.size.x - 24.0, not keys)
	var top := u.rect("Rest").position.y
	u.t("Health", Vector2(x, top - 24.0 - u.fine * 0.6), Ui.DIM, 0, u.fine)
	u.t("%d of %d" % [ceili(sim.hp), roundi(sim.max_hp)], Vector2(x + (46.0 if keys else 56.0), top - 24.0 - u.fine * 0.6), Color.WHITE, 0, u.fine, 1)
	u.t("%d" % sim.motes, Vector2(r.end.x - 12, top - 24.0 - u.lead * 0.6), Ui.GOLD, 2, u.lead, 1)
	u.icon("coin", Vector2(r.end.x - 31.0 - Kit.width(str(sim.motes), u.lead, 1), top - 28.0 - u.lead * 0.5), 16.0)
	u.bar(Rect2(x, top - 16.0, r.size.x - 24.0, 7), sim.hp / sim.max_hp, Ui.RED if sim.hp < sim.max_hp * 0.3 else UiHud.BLOOD)
	u.draw_button("Rest", "Rest: %d motes" % sim.bed_price())
	u.draw_button("Leave for now")
	_road(u)


static func _road(u: Ui) -> void:
	var sim: Sim = u.game.sim
	var all := Planets.levels(sim.chapter)
	var open := Planets.open(sim.chapter, sim.done)
	var r := _ground(u)
	var c0: Color = sim.stage.color
	var pic: Texture2D = u.game.view._ground._pic("ground_" + sim.stage.id)
	u.draw_texture_rect_region(pic, r, Rect2(Vector2(200, 160), r.size), Kit.soft(Color(0.42, 0.46, 0.55)))
	var tint := Color(0.012, 0.022, 0.05, 0.0)
	var dark := Color(0.012, 0.022, 0.05, 0.92)
	Kit.fill(u, PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.position.y + 54), Vector2(r.position.x, r.position.y + 54)]), dark, tint)
	Kit.fill(u, PackedVector2Array([Vector2(r.position.x, r.end.y - 40), Vector2(r.end.x, r.end.y - 40), r.end, Vector2(r.position.x, r.end.y)]), tint, dark)
	for side in 2:
		var x0 := r.position.x if side == 0 else r.end.x
		var x1 := x0 + (50.0 if side == 0 else -50.0)
		u.draw_polygon(PackedVector2Array([Vector2(x0, r.position.y), Vector2(x1, r.position.y), Vector2(x1, r.end.y), Vector2(x0, r.end.y)]), PackedColorArray([Kit.soft(dark), Kit.soft(tint), Kit.soft(tint), Kit.soft(dark)]))
	var road := range(all.size()).filter(func(i: int) -> bool: return not all[i].get("optional", false))
	u.t("The road to the tyrant", r.position + Vector2(10, 9), Color.WHITE, 0, u.lead, 1)
	u.t("%d of %d levels cleared" % [road.slice(0, -1).filter(func(i: int) -> bool: return sim.done.has(i)).size(), road.size() - 1], Vector2(r.end.x - 10, r.position.y + 10), Ui.SOFT, 2, u.fine)
	for j in road.size() - 1:
		var from := stop(u, road[j])
		var to := stop(u, road[j + 1])
		if sim.done.has(road[j]):
			var gap := (to - from).normalized() * 19.0
			u.draw_line(from + gap, to - gap, Kit.soft(Ui.GOLD, 0.25), 6.0, true)
			u.draw_line(from + gap, to - gap, Kit.soft(Ui.GOLD), 2.0, true)
		else:
			_dashes(u, from, to, Vector2(19, 21), Color("a9bccd", 0.75), 1.5, 4.0, 0.0)
	for i in all.size():
		if all[i].get("optional", false):  # a side road
			for next: int in [i - 1, i + 1]:
				_dashes(u, stop(u, i), stop(u, next), Vector2(18, 20), Color(Ui.GOLD if sim.done.has(i) else Ui.VIOLET, 0.75), 1.2, 2.5, 0.0)
	var pick := u.spot
	for i in all.size():
		var l: Dictionary = all[i]
		var at := stop(u, i)
		var done: bool = sim.done.has(i)
		var can := open.has(i)
		var boss: bool = l.kind == "boss"
		var deep: bool = l.get("whole", false)
		var c: Color = Ui.GOLD if done else (Ui.RED if boss else (Ui.VIOLET if deep or l.get("optional", false) else Ui.CYAN))
		var half := 19.0 if boss else 15.0
		if can and not done:
			var beat := fposmod(u.opened * 0.8, 1.0)
			Kit.edge(u, Kit.octagon(at, half + 2.0 + beat * 9.0), Color(c, 0.8 * (1.0 - beat)), 1.5)
		if boss and not done:
			Kit.glow(u, at, 44.0 + 3.0 * sin(u.opened * 2.0), Color(Ui.RED, 0.45 if can else 0.22))
		u.gem(Planets.KINDS[l.kind].icon, at, half, c if can or done else c.lerp(Color("5a6a80"), 0.6), (1.0 if i == pick else 0.35) if can or done else 0.0, Color.WHITE if can or done else Color(0.5, 0.55, 0.65))
		if deep:  # its hidden place: a second rim
			Kit.edge(u, Kit.octagon(at, half + 3.0), Color(Ui.VIOLET, 0.9 if can or done else 0.4), 1.0)
		if done:
			var tick := at + Vector2(half - 3.0, -half + 3.0)
			u.draw_circle(tick, 5.0, Kit.soft(Ui.GOLD), true, -1.0, true)
			u.draw_polyline(PackedVector2Array([tick + Vector2(-2.4, 0), tick + Vector2(-0.6, 1.9), tick + Vector2(2.6, -1.9)]), Kit.soft(Color("2a1c05")), 1.4, true)
		if i == pick:
			Kit.brackets(u, Rect2(at, Vector2.ZERO).grow(half + 5.0 + sin(u.opened * 5.0) * 0.6), Color.WHITE, 6.0, 1.5)
		var m: int = u.game.save.trail(sim.chapter, i)[1]
		for q in 3:
			var dot := at + Vector2(-7 + q * 7, half + 6.0)
			u.draw_colored_polygon(PackedVector2Array([dot + Vector2(0, -2.6), dot + Vector2(2.6, 0), dot + Vector2(0, 2.6), dot + Vector2(-2.6, 0)]), Kit.soft(Ui.GOLD if m >> q & 1 else Color("3b4a5f")))
	_level(u, Rect2(r.position.x, r.end.y + 6.0, r.size.x, u.area().end.y - r.end.y - 6.0 - (8.0 if u.k == 1 else 0.0)), all, pick, open)


## The level looked at: what waits there, what it gives, and what has been earned in it.
static func _level(u: Ui, r: Rect2, all: Array, pick: int, open: Array) -> void:
	var sim: Sim = u.game.sim
	var keys := u.k == 1
	var l: Dictionary = all[pick]
	var kind: Dictionary = Planets.KINDS[l.kind]
	var boss: bool = l.kind == "boss"
	var c: Color = Ui.RED if boss else (Ui.VIOLET if l.get("whole", false) or l.get("optional", false) else Ui.CYAN)
	u.panel(r, c)
	var right := u.rect("Enter").position.x - 10.0
	var x := r.position.x + 12.0
	if boss:  # its ruler, a shadow until it has been broken once
		var known: bool = u.game.save.freed(sim.chapter)
		var mid := Vector2(r.position.x + 48.0, r.get_center().y)
		Kit.glow(u, mid, 60.0, Color(Ui.RED, 0.4), 0.8)
		u.sprite(sim.stage.boss, mid, 2, int(u.game.view.clock * 3.0) % 4 if known else 0, Color.WHITE if known else Color(0.03, 0.03, 0.06), 0.67)
		x += 88.0
	else:
		u.gem(kind.icon, r.position + Vector2(27, 26), 16.0, c, 0.5)
		x += 38.0
	var y := r.position.y + 11.0
	u.fit(l.name, Vector2(x, y), r.end.x - x - 12.0, Color.WHITE, 0, u.head, 2)
	y += u.head + 3.0
	u.t(kind.name + (", off the main road" if l.get("optional", false) else ""), Vector2(x, y), c.lightened(0.2), 0, u.fine, 1)
	y += u.fine * 1.6
	if not boss:
		x = r.position.x + 12.0
		y = maxf(y, r.position.y + 50.0) if keys else y
	u.fit("%s rules this planet." % Data.BOSSES[sim.stage.boss].name if boss and u.game.save.freed(sim.chapter) else String(kind.line), Vector2(x, y), r.end.x - x - 12.0, Ui.BONE)
	y += u.body * 1.4
	var more := ""
	if l.has("deep"):
		more = ("A hidden place: all of it lies in %s." if keys else "Hidden place: %s.") % Planets.DEEPS[l.deep].name
	elif l.get("optional", false) and keys:  # on a phone the line above says as much
		more = "It may be passed by. Miniboss: %s." % Minibosses.of(sim.stage.id, Planets.lord_of(sim.run_seed, sim.chapter, Planets.levels(sim.chapter).find(l), sim.omen)).name
	elif keys or not boss:
		more = "Miniboss: %s." % Minibosses.of(sim.stage.id, Planets.lord_of(sim.run_seed, sim.chapter, Planets.levels(sim.chapter).find(l), sim.omen)).name
	if more != "":  # beside the button when it comes as low as that
		u.fit(more, Vector2(x, y), (right if y + u.body > u.rect("Enter").position.y - 1.0 else r.end.x - 12.0) - x, Ui.VIOLET, 0, u.body, 1)
	var gives := "Gives: " + String(kind.gain)
	u.fit(gives, Vector2(r.end.x - 12, r.position.y + 14.0 + u.head if boss and not keys else u.rect("Enter").position.y - u.fine - 2.0), 170.0, Ui.GOLD, 2, u.fine, 1)
	var had: int = u.game.save.trail(sim.chapter, pick)[1]
	var my := r.end.y - 9.0 - u.fine * Kit.CAP
	var mx := x
	for q in 3:  # what it can be marked for
		var name: String = Data.MARKS[q]
		var w := Kit.width(name, u.fine) + 16.0
		if mx + w > right:
			mx = x
			my -= u.fine * 1.4
		var dot := Vector2(mx + 3.0, my + u.fine * 0.35)
		u.draw_colored_polygon(PackedVector2Array([dot + Vector2(0, -3), dot + Vector2(3, 0), dot + Vector2(0, 3), dot + Vector2(-3, 0)]), Kit.soft(Ui.GOLD if Save.marked(had, q) else Color("46566c")))
		u.t(name, Vector2(mx + 9.0, my), Ui.BONE if Save.marked(had, q) else Ui.DIM, 0, u.fine)
		mx += w
	var label := "Enter"
	if sim.done.has(pick):
		label = "Cleared"
	elif not open.has(pick):
		label = "Passed by" if sim.done.any(func(d: int) -> bool: return d > pick) else "Locked"
	u.draw_button("Enter", label, 1)


# ---- on the way ------------------------------------------------------------------------------------------------------
## The flight from one planet to the next, or the moment before a level begins.
static func crossing(u: Ui) -> void:
	var sim: Sim = u.game.sim
	var way: Dictionary = u.game.way
	if way.has("level"):
		_door(u, Planets.levels(sim.chapter)[way.level])
		return
	_face(way.to)
	_sky(u, way.to)
	var k := smoothstep(0.0, 1.0, clampf((u.opened - 0.3) / 1.7, 0.0, 1.0))
	var to := place(u, way.to) + Vector2(0, -8)
	var from: Vector2 = _berth(u)
	var trail := PackedVector2Array()
	var tints := PackedColorArray()
	for i in 19:
		trail.append(_bend(from, to, maxf(0.0, k - (18 - i) * 0.02)))
		tints.append(Kit.soft(Ui.CYAN, i / 18.0 * 0.9))
	if k > 0.02:
		u.draw_polyline_colors(trail, tints, 2.5, true)
	_ship(u, _bend(from, to, k), (_bend(from, to, minf(1.0, k + 0.02)) - _bend(from, to, maxf(0.0, k - 0.02))).angle(), k > 0.0 and k < 1.0)
	var r := _panel(u)
	var st: Dictionary = Data.STAGES[way.to]
	var y := _portrait_panel(u, r, way.to, 150.0 if u.k == 1 else 120.0, true, "Ahead", Ui.CYAN)
	var x := r.position.x + 12.0
	var wide := r.size.x - 24.0
	y = u.lines(Planets.SKY[st.id].sky, Vector2(x, y), wide, 2, Ui.BONE)
	if not sim.bosses_felled.is_empty():
		y += 12.0
		u.t("Behind you", Vector2(x, y), Ui.DIM, 0, u.fine)
		y += u.fine * 1.4
		u.fit(sim.stage.name, Vector2(x, y), wide, Ui.GOLD, 0, u.lead, 2)
		y += u.lead * 1.35
		y = u.lines("%s is broken" % Data.BOSSES[sim.stage.boss].name.get_slice(",", 0), Vector2(x, y), wide, 2, Ui.SOFT, 0, u.fine)
		u.t("%d levels, %s relics so far" % [way.levels, sim.gold], Vector2(x, y), Ui.SOFT, 0, u.fine)
	var foot := r.end.y - 14.0
	u.t("Tyrants broken", Vector2(x, foot - u.fine - 4.0), Ui.DIM, 0, u.fine)
	Kit.pips(u, Vector2(x, foot), sim.bosses_felled.size(), Data.STAGES.size(), Ui.GOLD, Vector2(floorf(wide / Data.STAGES.size()) - 2.0, 5), 2.0)


## The moment before a level: its name, and its ruler if one waits there.
static func _door(u: Ui, l: Dictionary) -> void:
	var sim: Sim = u.game.sim
	var a := u.area()
	var mid := a.get_center().floor()
	var great: bool = l.kind in ["boss", "lord"]
	var c: Color = Ui.RED if great else sim.stage.color
	var open := 1.0 - pow(1.0 - clampf(u.opened / 0.45, 0.0, 1.0), 3.0) if Kit.log == null else 1.0
	Kit.glow(u, mid, 300.0, Color(c, 0.2), 0.5)
	if l.kind == "boss":
		var known: bool = u.game.save.freed(sim.chapter)
		Kit.glow(u, mid - Vector2(0, 88), 120.0 + 6.0 * sin(u.opened * 5.0), Color(Ui.RED, 0.5))
		u.sprite(sim.stage.boss, mid - Vector2(0, 88), 2, int(u.opened * 4.0) % 4, Color.WHITE if known else Color(0.05, 0.03, 0.07), 1.0)
	else:
		u.gem(Planets.KINDS[l.kind].icon, mid - Vector2(0, 72), 25.0, c, 1.0)
	var y := mid.y - 14.0
	for line: float in [y - 9.0, y + 45.0]:
		Kit.shade(u, Rect2(mid.x - 230.0 * open, line, 460.0 * open, 1.0), Color(c, 0.9), 0)
	Kit.shade(u, Rect2(mid.x - 250.0, y - 9.0, 500.0, 54.0), Color(0.01, 0.02, 0.045, 0.7), 0)
	u.t(sim.stage.name, Vector2(mid.x, y), (sim.stage.color as Color).lightened(0.2), 1, u.lead, 1)
	u.heading(l.name, y + 17.0, Color.WHITE, u.grand)
	u.lines(Planets.KINDS[l.kind].line, Vector2(mid.x, y + 60.0), 460.0, 2, Ui.BONE, 1, u.lead)
