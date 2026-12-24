class_name Minimap
## The level seen from above, in the corner: one point for each cell of the real level. What nobody has seen yet is fog, what the
## hero has seen stays as a dark drawing, what lies on the screen now is bright. The picture changes only when the hero has moved
## to another cell; all else on it are a few marks.

const FOG := Color(0.03, 0.045, 0.085, 0.92)
const EDGE := Color("8a6cf0")
const SPAN := Vector2(90, 67.5)

static var _of: World  # the level the picture shows
static var _ground: PackedColorArray
static var _img: Image
static var _tex: ImageTexture
static var _at := Vector2i(-99, -99)
static var _n := 0
static var _given := 0


static func rect(u: Ui) -> Rect2:
	var s := Screen.safe
	return Rect2(s.end.x - SPAN.x - 2.0, s.position.y + 50.0, SPAN.x, SPAN.y) if u.k > 1 else Rect2(Screen.size.x - SPAN.x - 8.0, 41, SPAN.x, SPAN.y)


## The colour of every cell: floor, sunken ground, cliffs and walls, what stands about.
static func _survey(w: World) -> void:
	_of = w
	_at = Vector2i(-99, -99)
	var look: Dictionary = Ground.LOOKS.get(w.stage_id, {})
	var tint: Color = Data.STAGES[Planets.index_of(w.stage_id)].color
	var floor_ := Color("66788f").lerp(tint, 0.35)
	var low: Color = Color(look.low[look.low.size() / 2]).lerp(Color.BLACK, 0.1) if look.has("low") else Color("0c1420")
	var wall := Color("222b3b").lerp(tint, 0.16)
	_ground.resize(w._cols * w._rows)
	for i in _ground.size():
		var mid := Vector2(i % w._cols + 0.5, i / w._cols + 0.5) * World.CELL
		var c := floor_
		if w.in_wall(mid) or (w.plan != null and w.plan.high.size() == _ground.size() and w.plan.high[i] == 1):
			c = wall
		elif w.plan != null and w.plan.low.size() == _ground.size() and w.plan.low[i] == 1:
			c = low
		elif w.blocked(mid, 4.0):
			c = wall.lightened(0.12)
		_ground[i] = c
	for z: Dictionary in w.zones:  # what the ground does here: ice, wind, honey, lanes
		if z.kind == "shrine":
			continue
		var tone := tint.lightened(0.45)
		var box: Rect2 = z.rect if z.has("rect") else Rect2(z.pos, Vector2.ZERO).grow_individual(z.get("rx", z.get("r", 60.0)), z.get("ry", z.get("r", 60.0)), z.get("rx", z.get("r", 60.0)), z.get("ry", z.get("r", 60.0)))
		var a := w._cell(box.position)
		var b := w._cell(box.end)
		for y in range(a.y, b.y + 1):
			for x in range(a.x, b.x + 1):
				var i := y * w._cols + x
				var q := (Vector2(x + 0.5, y + 0.5) * World.CELL - box.get_center()) / (box.size * 0.5)
				if (z.has("rect") or q.length() <= 1.0) and _ground[i] == floor_:
					_ground[i] = _ground[i].lerp(tone, 0.5 if (x + y) % 2 else 0.3)
	_img = Image.create_empty(w._cols, w._rows, false, Image.FORMAT_RGBA8)
	_img.fill(FOG)
	_tex = ImageTexture.create_from_image(_img)


static func _paint(sim: Sim) -> void:
	var c := sim.world._cell(sim.pos)
	if c == _at and _n == sim.explored_n:
		return
	var far := sim.sight()
	var near := Rect2i(c, Vector2i.ONE).grow_individual(far.x, far.y, far.x, far.y)
	if _at.x < 0 or _n > sim.explored_n or _given != sim.shown:
		near = Rect2i(Vector2i.ZERO, _img.get_size())
	else:
		near = near.merge(Rect2i(_at, Vector2i.ONE).grow_individual(far.x, far.y, far.x, far.y))
	near = near.intersection(Rect2i(Vector2i.ZERO, _img.get_size()))
	_at = c
	_n = sim.explored_n
	_given = sim.shown
	for y in range(near.position.y, near.end.y):
		for x in range(near.position.x, near.end.x):
			var i := y * sim.world._cols + x
			var q := FOG
			if sim.explored[i] == 1:
				q = _ground[i] if SimGoals.sees_cell(c, Vector2i(x, y)) else _ground[i].darkened(0.34)
			_img.set_pixel(x, y, q)
	_tex.update(_img)


static func draw(u: Ui) -> void:
	_show(u, rect(u), 1.0)


## The marks that belong on the map now: [kind, icon, place, colour].
static func marks(sim: Sim) -> Array:
	var out := []
	for e: Dictionary in sim.events:
		if not e.state in ["done", "due"] and ViewFinds.ICON.has(e.kind) and e.kind != "hunt" and sim.charted(e.pos):
			out.append([e.kind, ViewFinds.ICON[e.kind], e.pos, Ui.GOLD if e.has("goal") or e.state == "on" else Color(ViewFinds.AMBER, 0.6)])
	if sim.lord != null and sim.lord.hp > 0.0 and (sim.in_sight(sim.lord.pos) or (sim.lord.asleep and sim.charted(sim.lord.pos))):
		out.append(["lord", "lord", sim.lord.pos, Ui.RED])
	if sim.way_open:
		out.append(["gate", ViewFinds.ICON.gate, sim.gate.pos, Color("8ff0ff")])
	if sim.boss != null and sim.in_sight(sim.boss.pos):
		out.append(["crown", "crown", sim.boss.pos, Ui.RED])
	return out


## The picture and everything on it, in the corner or across the screen. much: how large the marks are.
static func _show(u: Ui, r: Rect2, much: float) -> void:
	var sim: Sim = u.game.sim
	if sim.explored.is_empty():
		return
	if _of != sim.world:
		_survey(sim.world)
	_paint(sim)
	var k := r.size / sim.world.size
	u.draw_rect(r.grow(2.0), Color(0.01, 0.02, 0.045, 0.85))
	u.draw_texture_rect(_tex, r, false, Kit.soft(Color.WHITE))
	u.draw_rect(r.grow(1.5), Color(EDGE, 0.55), false, 1.0)
	for q: Vector2 in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:  # its corners
		var s := (r.get_center() - q).sign()
		u.draw_rect(Rect2(q - s * 2.0, Vector2(s.x * 9.0, s.y)).abs(), Ui.CYAN)
		u.draw_rect(Rect2(q - s * 2.0, Vector2(s.x, s.y * 9.0)).abs(), Ui.CYAN)
	if Kit.log != null:
		Kit.log.append([r, "map"])
	for e: SimCore.Foe in sim.enemies:  # who is near, and only them
		if e.hp > 0.0 and e != sim.lord and e != sim.boss and e.ai != "none" and sim.in_sight(e.pos):
			var size := (2.4 if e.elite != "" or e.goal else 1.4) * much
			u.draw_rect(Rect2(r.position + e.pos * k - Vector2.ONE * size * 0.5, Vector2.ONE * size), Color("ff8a4a") if e.elite != "" or e.goal else Color("ff4d5e"))
	for z: Dictionary in sim.world.zones:
		if z.kind == "shrine" and sim.known(z.pos):
			u.draw_rect(Rect2(r.position + z.pos * k - Vector2.ONE * 1.5 * much, Vector2.ONE * 3.0 * much), Ui.VIOLET)
	for g: Dictionary in sim.gems:
		if (g.has("chest") or g.has("relic") or g.has("power")) and sim.known(g.pos):
			u.draw_rect(Rect2(r.position + g.pos * k - Vector2.ONE * much, Vector2.ONE * 2.0 * much), Ui.GOLD)
	var all := marks(sim)
	for m: Array in all:  # all the stones, then all the pictures
		var at: Vector2 = (r.position + m[2] * k).clamp(r.position + Vector2.ONE * 4.0 * much, r.end - Vector2.ONE * 4.0 * much)
		u.draw_rect(Rect2(at - Vector2.ONE * 5.0 * much, Vector2.ONE * 10.0 * much), Color(0.01, 0.02, 0.045, 0.9))
		u.draw_rect(Rect2(at - Vector2.ONE * 5.0 * much, Vector2.ONE * 10.0 * much), Color(m[3], 0.9), false, 1.0)
	for m: Array in all:
		var at: Vector2 = (r.position + m[2] * k).clamp(r.position + Vector2.ONE * 4.0 * much, r.end - Vector2.ONE * 4.0 * much)
		u.icon(m[1], at - Vector2.ONE * (4.5 if much == 1.0 else 8.0), 9.0 if much == 1.0 else 16.0)
	var way := Vector2.from_angle(sim.face)
	var me := r.position + sim.pos * k
	for big: float in [6.0 * much, 4.4 * much]:  # the hero: an arrow, the one bright thing on it
		u.draw_colored_polygon(PackedVector2Array([me + way * big, me - way * big * 0.7 + way.orthogonal() * big * 0.72, me - way * big * 0.7 - way.orthogonal() * big * 0.72]), Color(0.0, 0.05, 0.1) if big > 5.0 * much else Color("d8fbff"))


# ---- the open map ----------------------------------------------------------------------------------------------------
## Where the great map lies, and the column beside it.
static func sheet(u: Ui) -> Rect2:
	var a := u.area()
	var tall := a.size.y - (24.0 if u.k == 1 else 4.0)
	var wide := minf(a.size.x - 190.0, tall * 4.0 / 3.0)
	return Rect2(a.position + Vector2(12.0 if u.k == 1 else 0.0, 12.0 if u.k == 1 else 2.0), Vector2(wide, wide * 0.75))


static func full(u: Ui) -> void:
	var sim: Sim = u.game.sim
	var r := sheet(u)
	_show(u, r, 2.0)
	var x := r.end.x + 14.0
	var wide := u.area().end.x - x - (12.0 if u.k == 1 else 0.0)
	var y := r.position.y
	u.fit(sim.task.get("name", sim.stage.name), Vector2(x, y), wide, Color.WHITE, 0, u.head, 2)
	y += u.head + 5.0
	u.fit(sim.stage.name, Vector2(x, y), wide, sim.stage.color.lightened(0.3), 0, u.body)
	y += u.body + 6.0
	if not sim.task.is_empty():
		y = u.lines(Planets.KINDS[sim.task.kind].line, Vector2(x, y), wide, 3, Ui.SOFT, 0, u.fine) + 4.0
	var seen := sim.seen_share()
	u.t("Seen", Vector2(x, y), Ui.DIM, 0, u.fine)
	u.t("%d%%" % roundi(seen * 100.0), Vector2(x + wide, y), Ui.GOLD if seen * 100.0 >= Legacy.CHARTED else Ui.CYAN, 2, u.fine, 1)
	y += u.fine + 4.0
	u.draw_rect(Rect2(x, y, wide, 3), Color(1, 1, 1, 0.12))
	u.draw_rect(Rect2(x, y, wide * seen, 3), Ui.CYAN)
	u.draw_rect(Rect2(x + wide * Legacy.CHARTED / 100.0, y - 1.0, 1, 5), Ui.GOLD)
	y += 12.0
	var rows := {}
	for m: Array in marks(sim):
		rows.get_or_add(m[0], [m[1], 0])[1] += 1
	for z: Dictionary in sim.world.zones:
		if z.kind == "shrine" and sim.known(z.pos):
			rows.get_or_add("shrine", ["shrine_", 0])[1] += 1
	var foot := u.rect(u.buttons[0][3]).position.y - 6.0
	var step := 19.0
	if rows.is_empty():
		u.lines("Nothing found yet. What you walk past is drawn here.", Vector2(x, y), wide, 3, Ui.DIM, 0, u.fine)
	for id: String in rows:
		if y + step > foot:
			break
		if rows[id][0] == "shrine_":
			u.draw_rect(Rect2(x + 4, y + 4, 8, 8), Ui.VIOLET)
		else:
			u.icon(rows[id][0], Vector2(x, y), 16.0)
		var name: String = Strange.NAMES[id]
		if id == "lord" and not sim._lord_table().is_empty():
			name = sim._lord_table().name
		u.fit(name + (" x%d" % rows[id][1] if rows[id][1] > 1 else ""), Vector2(x + 22.0, y + 8.0 - u.body * 0.35), wide - 22.0, Ui.RED if id in ["lord", "crown"] else Ui.BONE, 0, u.body)
		y += step
	u.draw_button(u.buttons[0][3], "-", 1)
