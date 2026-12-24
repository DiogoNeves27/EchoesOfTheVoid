class_name ViewDeep
## How the weapons that turn up farther out look, and what augments and disciplines of that kind show on the ground.

const S := 0.5


static func under(v: View, me: Vector2) -> void:
	var sim := v.sim
	for w: Dictionary in sim.weapons:
		match w.id:
			"breaker", "deluge":
				for q: Dictionary in w.get("waves", []):
					_wave(v, q, w.id == "deluge", w.id == "deluge" or w.lvl >= 5)
			"posts", "cradle":
				var web: bool = w.id == "cradle"
				var c := Color("b48cff") if web else Color("ffc860")
				var i := 0
				for line: Array in sim.strings(w):
					i += 1
					var a := v.p(line[0]) - Vector2(0, 5)
					var b := v.p(line[1]) - Vector2(0, 5)
					v.draw_line(a, b, Color(c, 0.2), 5.0)
					v.draw_line(a, b, Color(c, 0.8), 1.0)
					var bead := a.lerp(b, fposmod(v.clock * 0.7 + i * 0.37, 1.0)).round()
					v.draw_rect(Rect2(bead - Vector2.ONE, Vector2(3, 3)), Color(1, 1, 1, 0.9))
				for q: Dictionary in w.get("posts", []):
					var fade := minf(1.0, q.life)
					v._shadow(v.p(q.pos) + Vector2(3, 6), 6.0)
					ViewForge.put(v, "cradle_post" if web else "post", v.p(q.pos), 0.0, 1.0, Color(1, 1, 1, fade))
	if sim.at_home and sim._rank("homestead") > 0:
		v.draw_arc(me, 21.0, PI * 0.15, PI * 0.85, 14, Color(1.0, 0.8, 0.45, 0.7), 1.0)


## A crest of broken water: short straight strokes, foam on its lip.
static func _wave(v: View, q: Dictionary, great: bool, foam: bool) -> void:
	var way := Vector2.from_angle(q.a)
	var side := way.orthogonal()
	var at := v.p(q.pos)
	var fade := clampf((q.life - q.t) * 5.0, 0.0, 1.0)
	var deep := Color("4a3c9c") if great else Color("1f6f8c")
	var lit := Color("b4a0ff") if great else Color("7fe0ea")
	var lip := PackedVector2Array()
	var foot := PackedVector2Array()
	for i in 13:
		var f := i / 6.0 - 1.0
		var bow := (1.0 - f * f) * 9.0 + sin(v.clock * 11.0 + i * 1.7) * 1.5
		lip.append((at + side * f * q.wide * S + way * bow).round())
		foot.append((at + side * f * q.wide * S * 0.94 + way * (bow - 12.0 + absf(f) * 6.0)).round())
	for i in 12:
		v.draw_colored_polygon(PackedVector2Array([lip[i], lip[i + 1], foot[i + 1], foot[i]]), Color(deep, 0.62 * fade))
	v.draw_polyline(foot, Color(deep.darkened(0.3), 0.8 * fade), 1.0)
	v.draw_polyline(lip, Color(lit, fade), 3.0)
	v.draw_polyline(lip, Color(1, 1, 1, 0.9 * fade), 1.0)
	for i in range(0, 13, 1 if foam else 2):
		var up := fposmod(v.clock * 2.3 + i * 0.41, 1.0)
		v.draw_rect(Rect2((lip[i] + way * (2.0 + up * 6.0)).round(), Vector2(2, 2)), Color(1, 1, 1, (1.0 - up) * fade))


static func over(v: View, me: Vector2) -> void:
	var sim := v.sim
	for w: Dictionary in sim.weapons:
		if w.id in ["stampede", "wildhunt"]:
			var kind := "beast" if w.id == "stampede" else "hound"
			var i := 0
			for q: Dictionary in w.get("herd", []):
				i += 1
				var at := v.p(q.pos)
				var way := Vector2.from_angle(q.a)
				var stride := int(v.clock * 14.0 + i) % 2
				v.draw_line(at - way * 26.0, at - way * 10.0, Color(0.6, 0.95, 1.0, 0.3) if kind == "beast" else Color(0.7, 0.5, 1.0, 0.35), 5.0)
				ViewForge.put(v, kind + ("_b" if stride else ""), at, q.a, 1.0 if kind == "beast" else 1.25, Color(1, 1, 1, clampf(q.t * 8.0, 0.2, 0.92)))
	if sim.skin > 0.5 and not sim.ended:  # the barrier: a closed ring, fuller the more it holds
		var k: float = clampf(sim.skin / maxf(1.0, sim.max_hp * 0.2), 0.25, 1.0)
		v.draw_arc(me, 18.0, 0.0, TAU, 28, Color(0.55, 0.9, 1.0, 0.25 + 0.5 * k), 1.0 if k < 0.6 else 2.0)


static func shot(v: View, s: Dictionary, at: Vector2, dir: Vector2) -> void:
	v.draw_line(at - dir * 22.0, at - dir * 6.0, Color(0.9, 0.25, 0.3, 0.4), 3.0)
	ViewForge.put(v, "blood", at, dir.angle(), 1.2 if s.source == "bloodmoon" else 0.95)


## What an augment has done to a foe.
static func marks(v: View, e: SimCore.Foe, at: Vector2) -> void:
	if v.sim.t < e.branded:
		var r := e.r * S + 4.0
		for i in 4:
			var d := Vector2.from_angle(i * PI * 0.5 + 0.785)
			v.draw_line(at + d * r, at + d * (r + 4.0), Color("ff8a4c"), 2.0)
