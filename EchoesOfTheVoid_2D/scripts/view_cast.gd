class_name ViewCast
## What the eight from the far worlds bring to the picture: dances, bees, marks, seeds, clock hands, doubles and eclipses.

const S := 0.5


static func under(v: View, me: Vector2) -> void:
	var sim := v.sim
	var c: Color = sim.hero.color
	for s: Dictionary in sim.seeds:
		var at := v.p(s.pos)
		var fade := clampf((24.0 - s.t) * 0.5, 0.0, 1.0)
		var beat := 0.5 + 0.5 * sin(v.clock * 4.0 + s.pos.x)
		v.draw_circle(at, 11.0 + beat * 2.0, Color(0.66, 0.85, 0.44, 0.2 * fade))
		v.draw_arc(at, 11.0 + beat * 2.0, 0.0, TAU, 20, Color(0.8, 1.0, 0.6, 0.7 * fade), 1.0)
		for i in 5:
			v.draw_rect(Rect2((at + Vector2.from_angle(i * TAU / 5.0 + v.clock * 0.4) * 4.0).round() - Vector2(2, 2), Vector2(4, 4)), Color(1.0, 0.62, 0.76, fade))
		v.draw_rect(Rect2(at.round() - Vector2(1, 1), Vector2(3, 3)), Color(1.0, 0.96, 0.7, fade))
	for a: Dictionary in sim.patches:
		if a.has("root"):
			for i in 6:
				var q: Vector2 = v.p(a.pos) + Vector2.from_angle(i * 1.05 + a.pos.x) * a.r * S * 0.6
				v.draw_line(q, q + Vector2(3 - i, -6), Color(0.86, 0.82, 0.7, minf(1.0, a.life)), 2.0)
	for d: Dictionary in sim.doubles:
		var fade := minf(1.0, d.life * 2.0)
		v._sprite(v, sim.hero_id, v.p(d.pos), int(v.clock * 9.0) % 8, 8 + int(v.clock * 14.0) % 3, false, Color(0.7, 0.95, 1.0, 0.7 * fade))
		v.draw_arc(v.p(d.pos), 44.0 * sim.area * 0.92, v.clock * 16.0, v.clock * 16.0 + 3.8, 26, Color(0.85, 0.97, 1.0, 0.7 * fade), 2.0)
	if sim.quarry != null and sim.quarry.hp > 0.0:
		var at := v.p(sim.quarry.pos)
		var r := sim.quarry.r * S + 7.0
		for i in 4:
			var a := v.clock * 0.9 + i * TAU / 4.0
			v.draw_arc(at, r, a + 0.2, a + 1.1, 8, Color(c, 0.95), 2.0)
			v.draw_line(at + Vector2.from_angle(a) * (r - 3.0), at + Vector2.from_angle(a) * (r + 5.0), Color.WHITE, 1.0)
	match sim.hero_id:
		"dorn":
			if sim.still_t > 0.5:
				for i in 7:
					var a := i * TAU / 7.0 + 0.3
					var at := me + Vector2.from_angle(a) * 24.0
					v.draw_rect(Rect2(at.round() - Vector2(4, 3), Vector2(8, 7)), Color("4e443c"))
					v.draw_rect(Rect2(at.round() - Vector2(3, 3), Vector2(6, 4)), Color("a8947c"))
		"ilka":
			for i in sim.encore:
				var a := v.clock * 3.0 + i * TAU / maxf(1.0, sim.encore)
				v.draw_rect(Rect2((me + Vector2.from_angle(a) * 26.0).round() - Vector2(1, 1), Vector2(3, 3)), Color(c.lightened(0.3), 0.9))
		"solenne":
			var night: bool = sim.night or sim.reign_t > 0.0
			v.draw_circle(me, 26.0, Color(0.16, 0.08, 0.32, 0.35) if night else Color(1.0, 0.85, 0.45, 0.16))
			for i in 12:
				var a := i * TAU / 12.0 + v.clock * 0.3
				v.draw_line(me + Vector2.from_angle(a) * 27.0, me + Vector2.from_angle(a) * (30.0 + (i % 2) * 3.0), Color(0.75, 0.55, 1.0, 0.8) if night else Color(1.0, 0.86, 0.5, 0.8), 1.0)


static func over(v: View) -> void:
	var sim := v.sim
	var me := v.p(sim.pos)
	var c: Color = sim.hero.color
	match sim.hero_id:
		"vesna":
			for i in sim.bees:
				var a: float = v.clock * 2.4 + i * TAU / sim.bees
				ViewForge.put(v, "hornet" if int(v.clock * 20.0 + i) % 2 else "hornet_b", me + Vector2.from_angle(a) * Vector2(27.0, 24.0), a + PI * 0.5, 0.75)
		"lior":
			for i in sim.glimmers:  # panes that will take a blow
				var a: float = v.clock * 1.1 + i * PI
				var at := me + Vector2.from_angle(a) * 24.0
				var side := Vector2.from_angle(a).orthogonal()
				v.draw_colored_polygon(PackedVector2Array([at + side * 8.0, at + Vector2.from_angle(a) * 3.0, at - side * 8.0, at - Vector2.from_angle(a) * 2.0]), Color(0.72, 0.93, 1.0, 0.75))
				v.draw_line(at + side * 6.0, at - side * 3.0, Color.WHITE, 1.0)
		"corvin":
			var a: float = -PI / 2.0 + TAU * sim.hour / sim.C.hour
			v.draw_line(me + Vector2.from_angle(a) * 17.0, me + Vector2.from_angle(a) * 26.0, Color(1.0, 0.92, 0.7), 2.0)
	if sim.reign_t <= 0.0:
		return
	var seen := Rect2(me - Vector2(330, 190), Vector2(660, 380))
	match sim.hero.ult:
		"carousel":
			for i in 8:
				var line := PackedVector2Array()
				for j in 10:
					var s := j / 9.0
					line.append(me + Vector2.from_angle(v.clock * 5.0 + i * TAU / 8.0 - s * 1.5) * s * 117.0 * sim.area)
				v.draw_polyline(line, Color(c, 0.5), 4.0)
				v.draw_polyline(line, Color(1, 1, 1, 0.9), 1.0)
		"garden":
			for i in 30:
				var at := me + Vector2.from_angle(i * 2.4) * (28.0 + i * 6.8)
				var up := 9.0 + 4.0 * sin(v.clock * 5.0 + i)
				v.draw_line(at, at + Vector2(sin(i * 1.7) * 5.0, -up), Color("4c6c34"), 4.0)
				v.draw_line(at, at + Vector2(sin(i * 1.7) * 5.0, -up), Color("e8e0c0"), 2.0)
		"borrowed":
			for i in 12:
				var a := i * TAU / 12.0
				v.draw_line(me + Vector2.from_angle(a) * 82.0, me + Vector2.from_angle(a) * (90.0 if i % 3 else 96.0), Color(c, 0.85), 2.0)
			v.draw_arc(me, 100.0, 0.0, TAU, 60, Color(c, 0.5), 1.0)
			v.draw_line(me, me + Vector2.from_angle(v.clock * 6.0) * 76.0, Color(c, 0.6), 2.0)
			v.draw_line(me, me + Vector2.from_angle(v.clock * 0.9) * 50.0, Color(c, 0.6), 3.0)
		"totality":
			v.draw_rect(seen.grow(60.0), Color(0.05, 0.01, 0.14, 0.34))
			var at := me + Vector2(0, -74)
			for i in 20:
				var a := i * TAU / 20.0 + v.clock * 0.2
				v.draw_line(at + Vector2.from_angle(a) * 27.0, at + Vector2.from_angle(a) * (34.0 + 7.0 * sin(v.clock * 3.0 + i * 2.0)), Color(1.0, 0.8, 0.42, 0.75), 2.0)
			v.draw_circle(at, 27.0, Color(1.0, 0.86, 0.5, 0.9))
			v.draw_circle(at, 25.0, Color("0a0614"))


## A boulder comes down.
static func rock(v: View, f: Dictionary, k: float) -> void:
	var at := v.p(f.pos)
	if k < 0.35:
		var up := (0.35 - k) * 420.0
		v.draw_circle(at, 9.0 + 20.0 * k, Color(0, 0, 0, 0.4))
		v.draw_rect(Rect2((at - Vector2(9, 9 + up)).round(), Vector2(19, 18)), Color("4e443c"))
		v.draw_rect(Rect2((at - Vector2(8, 9 + up)).round(), Vector2(15, 11)), Color("b8a288"))
	else:
		for i in 8:
			var q := at + Vector2.from_angle(i * TAU / 8.0 + f.pos.x) * (k - 0.2) * 56.0
			v.draw_rect(Rect2(q.round() - Vector2(3, 3), Vector2(6, 6)), Color(0.66, 0.58, 0.48, 1.0 - k))
