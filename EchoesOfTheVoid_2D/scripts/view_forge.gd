class_name ViewForge
## How the weapons of the second half of the forge look, and what the disciplines that came with them do to a foe.

const S := 0.5
const ART := ["gun_base", "gun_head", "fort_base", "fort_head", "anvil", "moon", "shell", "scythe", "reaper", "hornet", "hornet_b", "orb", "maelstrom", "die", "post", "cradle_post", "beast", "beast_b", "hound", "hound_b", "blood"]
const SPOTS := {1: [Vector2(0, 0)], 2: [Vector2(-1, -1), Vector2(1, 1)], 3: [Vector2(-1, -1), Vector2(0, 0), Vector2(1, 1)],
	4: [Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1)], 5: [Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(0, 0)],
	6: [Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, 0), Vector2(1, 0)]}


static func put(v: View, id: String, at: Vector2, a: float = 0.0, scale: float = 1.0, tint: Color = Color.WHITE) -> void:
	v.draw_set_transform(v._offset() + at.round(), a, Vector2(scale, scale))
	v.draw_texture_rect_region(v._tex.arms_new, Rect2(-24, -24, 48, 48), Rect2(ART.find(id) * 48, 0, 48, 48), tint)
	v.draw_set_transform(v._offset())


static func under(v: View, me: Vector2) -> void:
	var sim := v.sim
	for w: Dictionary in sim.weapons:
		match w.id:
			"outpost", "bastille":
				var kind := "gun" if w.id == "outpost" else "fort"
				for g: Dictionary in w.get("guns", []):
					var at := v.p(g.pos)
					var fade := minf(1.0, g.life)
					v._shadow(at + Vector2(3, 5), 9.0)
					put(v, kind + "_base", at, 0.0, 1.0, Color(1, 1, 1, fade))
					var kick := Vector2.from_angle(g.a) * -3.0 * maxf(0.0, 1.0 - (sim.t - g.shot) * 8.0)
					put(v, kind + "_head", at + kick, g.a, 1.0, Color(1, 1, 1, fade))
					if kind == "fort":
						v.draw_arc(at, 29.0, v.clock, v.clock + 5.4, 28, Color(1.0, 0.8, 0.45, 0.35 * fade), 1.0)
			"briar", "wildwood":
				for q: Dictionary in w.get("vines", []):
					_vine(v, v.p(q.from), v.p(q.foe.pos), clampf((sim.t - q.born) * 5.0, 0.0, 1.0), q.foe.r * S, w.id == "wildwood")
			"tether", "webwork":
				var ties: Array = w.get("ties", [])
				for i in ties.size():
					var a := v.p(ties[i].pos)
					v.draw_arc(a, ties[i].r * S + 3.0, 0.0, TAU, 16, Color(0.85, 0.6, 1.0, 0.6), 1.0)
					if i > 0:
						_thread(v, v.p(ties[i - 1].pos), a, i)
					if w.id == "webwork" and i > 1:
						_thread(v, v.p(ties[i - 2].pos), a, i + 5)
			"mirror", "gallery":
				var i := 0
				for at: Vector2 in w.get("selves", []):
					i += 1
					if at.distance_to(sim.pos) < 14.0:
						continue
					var cut: float = 1.0 - clampf((sim.t - w.get("cut", -9.0)) / 0.24, 0.0, 1.0)
					v._sprite(v, sim.hero_id, v.p(at), v.row(w.get("aim", sim.face)), int(v.clock * 7.0 + i) % 4, false, Color(0.6, 0.9, 1.0, 0.62 - i * 0.12))
					if cut > 0.0:
						var r: float = (59.0 if w.id == "gallery" else [0.0, 41.0, 46.0, 48.0, 52.0, 55.0][mini(w.lvl, 5)]) * sim.area
						v.draw_arc(v.p(at), r * (1.1 - cut * 0.4), v.clock * 18.0, v.clock * 18.0 + 4.6, 30, Color(0.85, 0.97, 1.0, cut), 3.0)
						v.draw_arc(v.p(at), r * (0.95 - cut * 0.4), v.clock * 18.0 + 0.4, v.clock * 18.0 + 4.0, 26, Color(0.4, 0.85, 0.95, cut * 0.7), 1.0)
	if sim._rank("vigil") > 0 and sim.still_t > 0.6:
		v.draw_arc(me, 19.0, -v.clock, -v.clock + 5.2, 26, Color(1.0, 0.9, 0.6, 0.5), 1.0)


static func _thread(v: View, a: Vector2, b: Vector2, i: int) -> void:
	var side := (b - a).normalized().orthogonal() * sin(v.clock * 9.0 + i) * 4.0
	var line := PackedVector2Array([a, a.lerp(b, 0.33) + side, a.lerp(b, 0.66) - side, b])
	v.draw_polyline(line, Color(0.62, 0.35, 0.95, 0.45), 3.0)
	v.draw_polyline(line, Color(0.94, 0.84, 1.0, 0.9), 1.0)


static func _vine(v: View, a: Vector2, b: Vector2, k: float, r: float, great: bool) -> void:
	var side := (b - a).orthogonal() * 0.12
	var line := PackedVector2Array()
	for i in 9:
		var f := i / 8.0 * k
		line.append(a.lerp(b, f) + side * sin(f * 9.0))
	v.draw_polyline(line, Color("1f3a20"), 4.0)
	v.draw_polyline(line, Color("7fbc4e"), 2.0)
	for i in range(1, 8):
		var d := (line[i] - line[i - 1]).normalized().orthogonal() * (4.0 if i % 2 else -4.0)
		v.draw_line(line[i], line[i] + d, Color("cfe08a"), 1.0)
	if k >= 1.0:
		for i in 6:
			var way := Vector2.from_angle(i * TAU / 6.0 + 0.3)
			v.draw_line(b + way * (r + 5.0), b + way * (r - 2.0), Color("7fbc4e"), 3.0)
			v.draw_rect(Rect2((b + way * (r + 5.0)).round() - Vector2.ONE, Vector2(3, 3)), Color("ff9cc0") if great else Color("cfe08a"))


static func over(v: View) -> void:
	var sim := v.sim
	var me := v.p(sim.pos)
	for w: Dictionary in sim.weapons:
		match w.id:
			"anvil", "moonfall":
				if w.get("left", 0.0) <= 0.0:
					continue
				for ball: Vector2 in w.get("balls", []):
					var at := v.p(ball)
					var a: float = (ball - sim.pos).angle()
					v.draw_arc(me, me.distance_to(at), a - 0.7, a, 12, Color(0.9, 0.93, 1.0, 0.28), 9.0)
					for i in range(1, 7):  # the chain, link by link
						v.draw_rect(Rect2(me.lerp(at, i / 7.0).round() - Vector2(2, 2), Vector2(4, 4)), Color("2a313c"))
						v.draw_rect(Rect2(me.lerp(at, i / 7.0).round() - Vector2(1, 1), Vector2(2, 2)), Color("aab8c8"))
					v._shadow(at + Vector2(4, 7), 8.0)
					put(v, "anvil" if w.id == "anvil" else "moon", at, a if w.id == "anvil" else v.clock, sqrt(sim.area))
			"mortar", "barrage":
				for s: Dictionary in w.get("shells", []):
					if s.t < 0.0:
						continue
					var k: float = s.t / s.life
					var to := v.p(s.to)
					v.draw_arc(to, 6.0 + 14.0 * (1.0 - k), 0.0, TAU, 20, Color(1.0, 0.8, 0.45, 0.35 + 0.4 * k), 1.0)
					var high := sin(k * PI) * 46.0
					v._shadow(v.p(s.from).lerp(to, k), 4.0)
					put(v, "shell", v.p(s.from).lerp(to, k) - Vector2(0, high), v.clock * 9.0, 0.9 + sin(k * PI) * 0.5)
			"cinder", "pyre":
				if w.get("on", false) and w.has("reach"):
					_fire(v, me, w)
			"orb", "maelstrom":
				for o: Dictionary in w.get("orbs", []):
					var at := v.p(o.pos)
					var great: bool = w.id == "maelstrom"
					var fade := minf(1.0, o.life * 2.0)
					var r: float = (27.0 if great else [0.0, 14.0, 16.0, 17.0, 19.0, 22.0][mini(w.lvl, 5)]) * sim.area
					v.draw_circle(at, r * 1.7, Color(0.6, 0.35, 0.9, 0.16 * fade) if great else Color(0.4, 0.85, 1.0, 0.13 * fade))
					put(v, w.id, at, v.clock * (-3.0 if great else 4.0), r / (16.0 if great else 13.0), Color(1, 1, 1, 0.62 * fade))
					if great:
						for i in 4:
							var k := fposmod(1.0 - v.clock * 0.8 + i * 0.25, 1.0)
							v.draw_arc(at, 95.0 * sim.area * k, i * 1.7 - v.clock * 3.0, i * 1.7 - v.clock * 3.0 + 1.5, 14, Color(0.85, 0.65, 1.0, 0.5 * (1.0 - k) * fade), 1.0)
			"scythe", "harvester":
				for b: Dictionary in w.get("blades", []):
					var at := v.p(b.pos)
					var r: float = (46.0 if w.id == "harvester" else [0.0, 28.0, 31.0, 33.0, 37.0, 40.0][mini(w.lvl, 5)]) * sim.area
					var a := v.clock * 13.0
					v.draw_arc(at, r * 0.92, a, a + 2.4, 18, Color(0.86, 0.94, 1.0, 0.75), 3.0)
					v.draw_arc(at, r * 0.92, a + PI, a + PI + 2.4, 18, Color(0.86, 0.62, 1.0, 0.75) if w.id == "harvester" else Color(0.86, 0.94, 1.0, 0.4), 2.0)
					put(v, "scythe" if w.id == "scythe" else "reaper", at, a, r / 26.0)
			"railbow", "horizon":
				var k: float = w.get("hold", 0.0)
				var a: float = (sim.aim_at - sim.pos).angle() if sim.manual else w.get("aim", sim.face)
				var f := Vector2.from_angle(a)
				var tip := me + f * 19.0
				var c := Color("9ff0ff") if w.id == "railbow" else Color("ffd48a")
				v.draw_arc(me + f * 6.0, 15.0, a - 1.1, a + 1.1, 12, Color(c, 0.35 + 0.65 * k), 2.0)
				v.draw_line(me + f * (14.0 - 8.0 * k), tip, Color(c, k), 2.0)
				if k >= 1.0 and fmod(v.clock, 0.16) < 0.1:
					v.draw_rect(Rect2(tip.round() - Vector2(2, 2), Vector2(4, 4)), Color.WHITE)
			"gong", "reckoning":
				var since: float = sim.t - w.get("rung", -9.0)
				if since < 0.35:
					v.draw_arc(me, 12.0 + since * 40.0, 0.0, TAU, 24, Color(1.0, 0.86, 0.5, 1.0 - since / 0.35), 3.0)


static func _fire(v: View, me: Vector2, w: Dictionary) -> void:
	var reach: float = w.reach * S
	var great: bool = w.id == "pyre"
	v._wedge(me, w.aim, w.arc, reach * 0.94, Color(1.0, 0.45, 0.12, 0.16))
	var n := 34 if great else 22
	for i in n:
		var k := fposmod(v.clock * 2.6 + i * 0.6180, 1.0)
		var a: float = w.aim + (fposmod(i * 0.37, 1.0) - 0.5) * w.arc
		var at := me + Vector2.from_angle(a) * (12.0 + (reach - 12.0) * k)
		var size := (2.0 + 7.0 * k * (1.0 if great else 0.8)) * (1.0 - maxf(0.0, k - 0.8) * 3.0)
		var c := Color("fff3c0").lerp(Color("ffb03c"), minf(1.0, k * 2.5)).lerp(Color("c8401c"), maxf(0.0, k * 1.6 - 0.8))
		v.draw_rect(Rect2((at - Vector2(size, size) * 0.5).round(), Vector2(size, size).round()), Color(c, 0.92 - k * 0.5))


static func shot(v: View, s: Dictionary, at: Vector2, dir: Vector2) -> void:
	v.draw_line(at - dir * 11.0, at - dir * 4.0, Color(1.0, 0.75, 0.3, 0.35), 1.0)
	put(v, "hornet" if fmod(v.clock * 24.0 + s.pos.x, 2.0) < 1.0 else "hornet_b", at, dir.angle(), 1.25 if s.source == "swarmlord" else 0.95)


static func effect(v: View, f: Dictionary, k: float) -> void:
	var me := v.p(v.sim.pos)
	match f.type:
		"lash":
			var line := PackedVector2Array()
			var out := minf(1.0, k * 3.0)
			for i in 15:
				var s := i / 14.0
				line.append(me + Vector2.from_angle(f.a + f.side * sin(s * 5.0 - k * 7.0) * 0.26 * (1.0 - s * 0.4)) * f.r * S * s * out)
			var c := Color("5fe0ea") if f.tide else Color("4fb8cc")
			v.draw_polyline(line, Color(c, 0.4 * (1.0 - k)), 6.0)
			v.draw_polyline(line, Color(c.lightened(0.35), 1.0 - k), 3.0)
			v.draw_polyline(line, Color(1, 1, 1, 1.0 - k), 1.0)
			for i in 6:
				var a := i * TAU / 6.0
				v.draw_line(line[-1] + Vector2.from_angle(a) * 3.0, line[-1] + Vector2.from_angle(a) * (6.0 + 8.0 * k), Color(1, 1, 1, 1.0 - k), 1.0)
		"frost":
			var r: float = f.r * S * minf(1.0, 0.35 + k * 1.6)
			v._wedge(me, f.a, f.arc, r, Color(0.75, 0.93, 1.0, 0.26 * (1.0 - k)))
			var n := int(f.arc * 11.0)
			for i in n:
				var a: float = f.a - f.arc * 0.5 + f.arc * (i + 0.5) / n
				var d := Vector2.from_angle(a)
				var far := r * (0.72 + 0.28 * fposmod(i * 0.618, 1.0))
				v.draw_line(me + d * far * 0.55, me + d * far, Color(0.9, 0.98, 1.0, 1.0 - k), 2.0 if i % 2 else 1.0)
				v.draw_rect(Rect2((me + d * far).round() - Vector2(1, 1), Vector2(3, 3)), Color(1, 1, 1, 1.0 - k))
		"crack":
			var at := v.p(f.pos)
			var d := Vector2.from_angle(f.a)
			var side := d.orthogonal()
			var wide: float = f.r * S * 0.4 * (1.0 - k)
			v.draw_colored_polygon(PackedVector2Array([at - d * 11.0, at + side * (wide + 1.0), at + d * 11.0, at - side * (wide + 1.0)]), Color(0.06, 0.04, 0.05, 0.85 * (1.0 - k)))
			v.draw_line(at - d * 9.0, at + d * 9.0, Color(1.0, 0.62, 0.25, 1.0 - k), 2.0)
			for s: float in [-1.0, 1.0]:
				v.draw_rect(Rect2((at + side * s * f.r * S * (0.4 + k * 0.6) - Vector2(0, sin(k * PI) * 7.0)).round(), Vector2(3, 3)), Color(0.72, 0.6, 0.48, 1.0 - k))
		"rail":
			var a := v.p(f.pos)
			var b: Vector2 = a + Vector2.from_angle(f.a) * f.r * S
			var wide: float = f.w * S
			v.draw_line(a, b, Color(0.45, 0.88, 1.0, 0.35 * (1.0 - k)), wide * 1.6)
			v.draw_line(a, b, Color(0.8, 0.97, 1.0, 0.9 * (1.0 - k)), maxf(1.0, wide * (1.0 - k)))
			v.draw_line(a, b, Color(1, 1, 1, 1.0 - k), maxf(1.0, wide * 0.4 * (1.0 - k)))
			for i in range(1, 9):
				v.draw_arc(a.lerp(b, i / 9.0), wide * (0.7 + k * 1.2), f.a + 1.0, f.a + 2.1, 6, Color(0.8, 0.97, 1.0, 0.7 * (1.0 - k)), 1.0)
		"dice":
			var at := v.p(f.pos)
			var fade := 1.0 - maxf(0.0, k - 0.6) * 2.5
			for i in f.faces.size():
				var spot: Vector2 = at + Vector2((i - (f.faces.size() - 1) * 0.5) * 23.0, -sin(minf(1.0, k * 3.0) * PI) * 18.0)
				put(v, "die", spot, 0.0, 1.0, Color(1.0, 0.88, 0.5, fade) if f.pair else Color(1, 1, 1, fade))
				var n: int = f.faces[i] if k > 0.2 else 1 + int(v.clock * 30.0 + i) % 6
				for dot: Vector2 in SPOTS[n]:
					v.draw_rect(Rect2((spot + dot * 5.0).round() - Vector2(1, 1), Vector2(3, 3)), Color(0.1, 0.08, 0.12, fade))


## Fire on somebody shows as small flames, cold as a white rim.
static func marks(v: View, e: SimCore.Foe, at: Vector2) -> void:
	if e.burn_t > 0.0:
		for i in 3:
			var k := fposmod(v.clock * 1.9 + i * 0.33, 1.0)
			v.draw_rect(Rect2((at + Vector2((i - 1) * e.r * 0.42, -k * 13.0 - 1.0)).round(), Vector2(3, 4) if k < 0.6 else Vector2(2, 2)), Color("ffd27a").lerp(Color("d2481c"), k))
	for i in e.cold:
		v.draw_rect(Rect2((at + Vector2(i * 5 - 4, e.r * S + 3.0)).round(), Vector2(3, 3)), Color("dff6ff"))
