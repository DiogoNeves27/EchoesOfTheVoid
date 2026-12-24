class_name ViewArms
## How the later weapons, their shots and the later heroes' powers look. Numbers of anything are drawn as pictures or rectangles.

const S := 0.5
const VENOM := Color("a8e05a")


static func under(v: View, me: Vector2) -> void:
	var sim := v.sim
	for w: Dictionary in sim.weapons:
		match w.id:
			"glyph", "seal":
				for g: Dictionary in w.get("signs", []):
					_sign(v, g, w.id == "seal")
			"wake", "comet":
				var hot: bool = w.id == "comet"
				for b: Dictionary in w.get("blades", []):
					var k := minf(1.0, b.life * 2.5)
					v.draw_set_transform(v._offset() + v.p(b.pos), b.a)
					v.draw_rect(Rect2(-9, -2.5, 18, 5), Color(1.0, 0.55, 0.2, 0.4 * k) if hot else Color(0.3, 0.8, 0.95, 0.3 * k))
					v.draw_rect(Rect2(-7, -1, 15, 2), Color(1.0, 0.86, 0.5, 0.95 * k) if hot else Color(0.8, 0.98, 1.0, 0.9 * k))
				v.draw_set_transform(v._offset())
	if not sim.converge.is_empty():
		var at := v.p(sim.converge.pos)
		v.draw_circle(at, 75.0 * sim.area, Color(0.4, 0.2, 0.65, 0.25))
		for i in 5:
			var k := fposmod(1.0 - v.clock * 0.9 + i * 0.2, 1.0)
			v.draw_arc(at, 160.0 * sim.area * k, v.clock * 4.0 + i * 1.3, v.clock * 4.0 + i * 1.3 + 3.6, 32, Color(0.8, 0.6, 1.0, 0.75 * (1.0 - k) + 0.1), 2.0)
		v.draw_circle(at, 11.0, Color("08070d"))
		v.draw_arc(at, 12.0, 0.0, TAU, 24, Color("f0dcff"), 1.0)
	if sim.phalanx_t > 0.0:
		var r := 52.0 * sim.area
		v.draw_circle(me, r, Color(1.0, 0.8, 0.4, 0.1))
		for i in 8:
			var a := v.clock * 1.6 + i * TAU / 8.0
			v.draw_arc(me, r, a + 0.08, a + TAU / 8.0 - 0.08, 6, Color("ffe08a"), 4.0)
			v.draw_arc(me, r - 4.0, a + 0.16, a + TAU / 8.0 - 0.16, 6, Color("fffaea"), 1.0)
	if sim.hero_id == "sable" and sim.veil_t > 0.0:
		for i in 3:
			v.draw_arc(me, 24.0 + i * 3.0, -v.clock * (6.0 - i) + i, -v.clock * (6.0 - i) + i + 1.8, 14, Color(1.0, 0.58, 0.77, 0.7 - i * 0.18), 2.0)
	for m: Dictionary in sim._marked:
		var at := v.p(m.foe.pos)
		v.draw_line(at - Vector2(7, 7), at + Vector2(7, 7), Color("ff94c4"), 2.0)
		v.draw_line(at - Vector2(7, -7), at + Vector2(7, -7), Color("ff94c4"), 2.0)


static func _sign(v: View, g: Dictionary, great: bool) -> void:
	var at := v.p(g.pos)
	var r: float = g.r * S
	var k := clampf(1.0 - g.t / 1.15, 0.0, 1.0)
	var c := Color(0.86, 0.62, 1.0, 0.45 + 0.45 * k)
	v.draw_circle(at, r, Color(0.55, 0.3, 0.85, 0.08 + 0.12 * k))
	v.draw_arc(at, r, 0.0, TAU, 48, c, 1.0)
	v.draw_arc(at, r * 0.82, -v.clock * 1.5, -v.clock * 1.5 + TAU * k, 40, Color("f0dcff"), 2.0)
	var n := 4 if great else 3
	for turn in (2 if great else 1):
		var line := PackedVector2Array()
		for i in n + 1:
			line.append(at + Vector2.from_angle(v.clock * (0.9 - turn * 1.8) + i * TAU / n + turn * 0.78) * r * 0.8)
		v.draw_polyline(line, c, 1.0)
	v.draw_rect(Rect2(at - Vector2(1, 1), Vector2(3, 3)), Color.WHITE)


static func over(v: View) -> void:
	var sim := v.sim
	var me := v.p(sim.pos)
	for w: Dictionary in sim.weapons:
		if w.id in ["rampart", "citadel"]:
			var s := sim.rampart_stats(w)
			var r := 29.0 * sqrt(sim.area)
			var bash: float = 1.0 - clampf((sim.t - w.get("bash", -9.0)) / 0.2, 0.0, 1.0)
			for i in s.n:
				var a: float = w.get("a", sim.face) + i * TAU / s.n
				var lit: bool = w.get("lit", 0.0) > 0.0
				v.draw_arc(me, r + bash * 7.0, a - s.arc * 0.46, a + s.arc * 0.46, 14, Color(1.0, 0.76, 0.36, 0.55), 5.0)
				v.draw_arc(me, r + 2.0 + bash * 7.0, a - s.arc * 0.42, a + s.arc * 0.42, 14, Color.WHITE if lit else Color("ffe9b0"), 1.0)
				if bash > 0.0:
					v._wedge(me, a, s.arc, s.reach * S * sim.area * (1.2 - bash * 0.4), Color(1.0, 0.82, 0.5, 0.22 * bash))
	for q: Dictionary in sim.servants:  # the fallen, turned to light
		var fade := minf(1.0, q.life)
		var col := 6 if sim.t - q.get("struck", -9.0) < 0.15 else int(v.clock * 8.0) % 4
		if q.kind == "drone":
			v._sprite(v, "drone", v.p(q.pos), v.row(q.a), col % 2, false, Color(1.0, 0.85, 0.6, fade))
			continue
		v._sprite(v, q.kind, v.p(q.pos), v.row(q.a), col, true, Color(0.25, 0.75, 0.85, 0.5 * fade), 0.9)
		v._sprite(v, q.kind, v.p(q.pos), v.row(q.a), col, false, Color(0.55, 1.0, 1.0, 0.65 * fade), 0.9)


static func shot(v: View, s: Dictionary, at: Vector2, dir: Vector2) -> void:
	if s.kind == "needle":
		v.draw_line(at - dir * 9.0, at + dir * 3.0, Color(VENOM, 0.5), 2.0)
		v.draw_line(at - dir * 2.0, at + dir * 4.0, Color("f0ffc0"), 1.0)
		return
	var hot: float = minf(1.0, s.get("bounced", 0) / 5.0)  # it warms with every rebound
	v.draw_line(at - dir * 20.0, at, Color(0.7, 0.92, 1.0, 0.35).lerp(Color(1.0, 0.7, 0.3, 0.5), hot), 4.0)
	v.draw_set_transform(v._offset() + at, v.clock * 14.0)
	var r: float = s.r * 0.62
	for i in 2:
		v.draw_rect(Rect2(-r, -r * 0.28, r * 2.0, r * 0.56) if i == 0 else Rect2(-r * 0.28, -r, r * 0.56, r * 2.0), Color("d8f4ff").lerp(Color("ffd27a"), hot))
	v.draw_rect(Rect2(-2, -2, 4, 4), Color.WHITE)
	v.draw_set_transform(v._offset())


static func effect(v: View, f: Dictionary, k: float) -> void:
	if f.type == "slash":
		var at := v.p(f.pos)
		var d := Vector2.from_angle(f.a) * 34.0 * minf(1.0, k * 4.0)
		v.draw_line(at - d, at + d, Color(1.0, 0.55, 0.78, 1.0 - k), 5.0 * (1.0 - k))
		v.draw_line(at - d, at + d, Color(1, 1, 1, 1.0 - k), 1.0)


## Poison shows as drops on whoever carries it.
static func venom(v: View, e: SimCore.Foe, at: Vector2) -> void:
	for i in mini(3, e.venom):
		v.draw_rect(Rect2((at + Vector2(i * 5 - 6, -e.r * S - 2.0 - fposmod(v.clock * 9.0 + i * 3.0, 6.0))).round(), Vector2(3, 3)), VENOM)
