class_name ViewWild
## Paints what only the far worlds have: ground that acts, the odd shapes of blows, and what their creatures do while they do it.

const S := View.S
const HONEY := Color(1.0, 0.72, 0.22)
const WIND := Color(0.95, 0.88, 0.7)
const LIVE := Color(0.62, 0.8, 1.0)
const INK := Color(0.36, 0.34, 0.62)
## A creature that readies itself along a line: how long and how wide the line is.
const LINES := {"kite": [230.0, 13.0], "trample": [250.0, 18.0], "swarm": [90.0, 8.0], "shatter": [150.0, 13.0], "shade": [95.0, 11.0], "skate": [170.0, 12.0], "mirage": [65.0, 5.0], "fold": [40.0, 10.0]}


## Creatures that show something even when they do not ready a blow, and those that can be hard to see.
const SHOWS := {"burrow": 1, "jam": 1, "weld": 1, "arc": 1, "pend": 1, "tick": 1, "lampeat": 1, "anchor": 1, "refract": 1}
const HIDES := {"burrow": 1, "shade": 1, "fold": 1, "mirage": 1}


static func zone(v: View, z: Dictionary, at: Vector2) -> void:
	var now: float = v.sim.t if v.sim != null and not v.demo else v.clock
	var r: float = z.get("r", 0.0) * S
	match z.kind:
		"gust":
			var beat := SimWild.gust_beat(z, now)
			var on := beat > 5.0
			var soon := clampf((beat - 3.6) / 1.4, 0.0, 1.0)
			var a: float = z.dir.angle()
			for i in 3:  # an open horn: this way
				v._arrow(at + z.dir * (i - 1) * 26.0, z.dir, 9, Color(WIND, 0.12 + 0.34 * soon))
			v.draw_set_transform(v._offset())
			v.draw_arc(at, r, 0.0, TAU, 40, Color(WIND, 0.1 + 0.25 * soon), 1.0)
			if soon > 0.0:
				v.draw_set_transform(v._offset() + at, a)
				for i in 16 if on else 6:
					var y := sin(i * 12.9) * r * 0.9
					var half := sqrt(maxf(0.0, r * r - y * y))
					var x := fposmod(now * (420.0 if on else 90.0) + i * 97.0, half * 2.0) - half
					v.draw_rect(Rect2(x, y, 26.0 if on else 8.0, 1), Color(WIND, 0.62 if on else 0.35))
				v.draw_set_transform(v._offset())
		"honey":
			v.draw_texture_rect(v._pool(int(r)), Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(HONEY, 1.0))
			for i in 7:  # it breathes: slow bubbles
				var k := fposmod(now * 0.3 + i * 0.37, 1.0)
				var q := at + Vector2.from_angle(i * 2.4) * r * fposmod(i * 0.43 + 0.2, 0.85)
				v.draw_arc(q, 1.0 + k * 4.0, 0.0, TAU, 8, Color(1.0, 0.9, 0.55, 0.7 * (1.0 - k)), 1.0)
		"rod":
			var beat := SimWild.rod_beat(z, now)
			v.draw_arc(at, r, 0.0, TAU, 40, Color(LIVE, 0.14 + 0.05 * beat), 1.0)
			v.draw_arc(at, 11.0, -PI / 2.0, -PI / 2.0 + TAU * minf(1.0, beat / 4.0), 20, Color(LIVE, 0.85), 2.0)
			if beat > 2.6:
				for i in 3:
					_wire(v, at, at + Vector2.from_angle(now * 5.0 + i * 2.1) * (10.0 + 10.0 * (beat - 2.6)), Color(LIVE, 0.75), i)
		"heart":
			var beat := SimWild.heart_beat(z, now)
			var k := beat / 3.6
			v._light_ring(at, r * minf(1.0, beat * 2.2), Color(0.42, 0.95, 0.78, maxf(0.0, 0.7 - beat * 1.3)))
			for i in 8:
				var way := Vector2.from_angle(i * TAU / 8.0 + 0.2 * sin(i * 3.0))
				v.draw_line(at + way * 16.0, at + way * (r * 0.42), Color(0.3, 0.72, 0.6, 0.3), 1.0)
				v.draw_rect(Rect2((at + way * r * 0.42 * fposmod(k + i * 0.21, 1.0)).round(), Vector2(2, 2)), Color(0.6, 1.0, 0.86, 0.85))
			var swell := 13.0 + 6.0 * maxf(0.0, 1.0 - beat * 3.0) + 2.0 * maxf(0.0, k - 0.8) * 5.0
			v.draw_circle(at, swell + 1.5, Color("241a26"))
			v.draw_circle(at, swell, Color("7c4a5c"))
			v.draw_circle(at - Vector2(3, 3), swell * 0.55, Color("b87c84"))
			v.draw_arc(at, swell * 0.7, 0.4, 2.4, 10, Color("4c2c3c"), 1.0)
		"hand":
			var a := SimWild.hand_angle(z, now)
			v.draw_arc(at, r, 0.0, TAU, 56, Color(0.9, 0.75, 0.42, 0.3), 1.0)
			for i in 12:
				var way := Vector2.from_angle(i * TAU / 12.0)
				v.draw_line(at + way * (r - 7.0), at + way * r, Color(0.9, 0.75, 0.42, 0.55), 1.0)
			v._wedge(at, a + 0.22 * z.turn, 0.44, r, Color(View.DANGER, 0.12))  # where it goes next
			v.draw_set_transform(v._offset() + at, a)
			v.draw_rect(Rect2(-22, -3, r + 22.0, 6), Color("2a2010"))
			v.draw_rect(Rect2(-22, -2, r + 21.0, 4), Color("c89c4c"))
			v.draw_rect(Rect2(-22, -2, r + 21.0, 1), Color("ffe6a0"))
			v.draw_rect(Rect2(0, -4, r, 1), Color(View.DANGER_EDGE, 0.7))
			v.draw_rect(Rect2(0, 4, r, 1), Color(View.DANGER_EDGE, 0.7))
			v.draw_set_transform(v._offset())
			v.draw_circle(at, 9.0, Color("2a2010"))
			v.draw_circle(at, 7.5, Color("b0843c"))
			v.draw_circle(at, 3.0, Color("78e4d8"))
		"ink":
			v.draw_circle(at, r, Color(0.03, 0.03, 0.09, 0.62))
			v.draw_arc(at, r - 1.0, 0.0, TAU, 40, Color(INK, 0.9), 2.0)
			for i in 6:  # words that will not stay under
				var q := at + Vector2.from_angle(i * 1.9 + now * 0.14) * r * (0.25 + 0.6 * fposmod(i * 0.37, 1.0))
				v.draw_rect(Rect2(q.round(), Vector2(5 + i % 4 * 3, 1)), Color(0.72, 0.74, 1.0, 0.24 + 0.2 * sin(now * 1.6 + i)))
		"focus":
			var spot := v.p(SimWild.focus_at(z, now))
			for i in 24:  # the way it wanders
				var dot := v.p(SimWild.focus_at(z, now + i * TAU / 0.8 / 24.0))
				v.draw_rect(Rect2(dot, Vector2.ONE), Color(1.0, 0.9, 0.6, 0.4))
			v.draw_line(at, spot, Color(1.0, 0.95, 0.75, 0.25), 3.0)
			v.draw_circle(spot, 23.0, Color(1.0, 0.72, 0.4, 0.3))
			v.draw_circle(spot, 12.0 + sin(now * 9.0), Color(1.0, 0.93, 0.72, 0.65))
			v.draw_arc(spot, 23.0, 0.0, TAU, 28, View.DANGER_EDGE, 1.0)
		"lamp":
			v.draw_circle(at, r, Color(1.0, 0.9, 0.62, 0.06))
			v.draw_circle(at, r * 0.6, Color(1.0, 0.9, 0.62, 0.05))
			v.draw_arc(at, r, 0.0, TAU, 48, Color(1.0, 0.9, 0.62, 0.32), 1.0)


static func _wire(v: View, a: Vector2, b: Vector2, c: Color, salt := 0) -> void:
	v.draw_polyline(_zigzag(v, a, b, salt), c, 1.0)


static func _zigzag(v: View, a: Vector2, b: Vector2, salt: int) -> PackedVector2Array:
	var line := PackedVector2Array([a])
	var n := clampi(int(a.distance_to(b) / 12.0), 2, 14)
	var side := (b - a).normalized().orthogonal()
	var beat := int(v.clock * 18.0) + salt * 7
	for i in range(1, n):
		line.append(a.lerp(b, i / float(n)) + side * sin(i * 5.3 + beat * 2.7) * 4.5)
	line.append(b)
	return line


## A blow with a shape of its own. True when nothing else is to be painted for it.
static func hazard(v: View, h: Dictionary, k: float, fired: bool, fade: float) -> bool:
	if h.type == "dark":
		_dark(v, h, k, fired, fade)
		return true
	var at := v.p(h.pos)
	if h.get("bolt", false):
		if fired:
			var r: float = h.r * S
			v._disc(at, r, Color(LIVE, 0.42 * fade))
			for i in 2:
				_wire(v, at + Vector2(30.0 - 60.0 * i, -190.0), at, Color(0.95, 0.98, 1.0, fade), i)
			var forks := PackedVector2Array()  # five sparks in one drawing
			for i in 5:
				var line := _zigzag(v, at, at + Vector2.from_angle(i * 1.26 + h.pos.x) * r, i)
				for j in range(1, line.size()):
					forks.append(line[j - 1])
					forks.append(line[j])
			v.draw_multiline(forks, Color(LIVE, 0.8 * fade), 1.0)
			return true
		if k > 0.7:
			_wire(v, at + Vector2(12, -60), at, Color(LIVE, (k - 0.7) * 2.0))
		return false
	if not h.has("look"):
		if h.get("teeth", false) and h.t >= h.warn and not h.done:
			_teeth(v, h, at)
		return false
	var look: String = h.look
	if h.type == "circle" and h.dur > 0.0 and h.t >= h.warn:
		match look:
			"whirl":
				v.draw_circle(at, h.r * S, Color(View.DANGER, 0.14))
				for i in 5:
					var a := -v.clock * (5.0 + i) + i * 1.3
					v.draw_arc(at, h.r * S * (0.2 + 0.2 * i), a, a + 3.6, 16, Color(WIND, 0.8 - i * 0.1), 2.0)
			"gear":
				_gear(v, at, h.r * S)
			"shadow":
				v.draw_circle(at, h.r * S, Color(0.02, 0.02, 0.04, 0.85))
				for i in 14:
					var way := Vector2.from_angle(i * TAU / 14.0 + v.clock * 0.6)
					v.draw_line(at + way * h.r * S, at + way * (h.r * S + 5.0 + 3.0 * sin(v.clock * 5.0 + i * 2.0)), Color(0.95, 0.92, 1.0, 0.75), 1.0)
		v.draw_arc(at, h.r * S, 0.0, TAU, 32, View.DANGER_EDGE, 1.0)
		return true
	match look:
		"cell", "square":
			var n := 6 if look == "cell" else 4
			var pts := PackedVector2Array()
			for i in n + 1:
				pts.append(at + Vector2.from_angle((i + 0.5) * TAU / n) * h.r * S * (1.1 if n == 6 else 1.38))
			v.draw_colored_polygon(pts.slice(0, n), Color(1.0, 0.5, 0.3, 0.55 * fade) if fired else Color(View.DANGER, 0.1 + 0.2 * k))
			v.draw_polyline(pts, View.DANGER_EDGE if not fired else Color(View.DANGER_EDGE, fade), 1.0)
			return true
		"bone":
			if fired and h.type == "circle":
				v.draw_circle(at, h.r * S, Color(View.DANGER, 0.2 * fade))
				for i in 5:
					var way := Vector2.from_angle(i * TAU / 5.0 + h.pos.y)
					v.draw_colored_polygon(PackedVector2Array([at + way * h.r * S * 1.1, at + way.orthogonal() * 4.0, at - way.orthogonal() * 4.0]), Color(0.94, 0.88, 0.74, fade))
				return true
			if fired:
				v.draw_set_transform(v._offset() + at, h.a)
				var w: float = h.w * S
				v.draw_rect(Rect2(0, -w * 0.5, h.len * S, w), Color(View.DANGER, 0.25 * fade))
				v.draw_colored_polygon(PackedVector2Array([Vector2(0, -w * 0.42), Vector2(h.len * S * 0.8, -w * 0.24), Vector2(h.len * S, w * 0.2), Vector2(h.len * S * 0.7, w * 0.26), Vector2(0, w * 0.42)]), Color(0.9, 0.84, 0.7, fade))
				v.draw_line(Vector2(0, -w * 0.2), Vector2(h.len * S * 0.9, 0), Color(1.0, 0.98, 0.9, fade), 1.0)
				v.draw_set_transform(v._offset())
				return true
		"void":
			if fired:
				v._disc(at, h.r * S, Color(0.98, 0.96, 1.0, 0.7 * fade))
				return true
			v._disc(at, h.r * S * k, Color(0.0, 0.0, 0.0, 0.5))
		"ray":
			if fired:
				v.draw_set_transform(v._offset() + at, h.a)
				var w: float = h.w * S
				for i in 5:
					v.draw_rect(Rect2(0, w * (i / 5.0 - 0.5), h.len * S, w / 5.0), Color.from_hsv(0.9 - i * 0.15, 0.4, 1.0, 0.85 * fade))
				v.draw_rect(Rect2(0, -0.5, h.len * S, 1), Color(1, 1, 1, fade))
				v.draw_set_transform(v._offset())
				return true
	return false


static func _gear(v: View, at: Vector2, r: float) -> void:
	for i in 10:
		var way := Vector2.from_angle(i * TAU / 10.0 + v.clock * 7.0)
		v.draw_line(at + way * r * 0.7, at + way * r, Color("d8b060"), 4.0)
	v.draw_circle(at, r * 0.76, Color("8c6a30"))
	v.draw_circle(at, r * 0.5, Color("2a2010"))
	for i in 3:
		var way := Vector2.from_angle(i * PI / 3.0 + v.clock * 7.0) * r * 0.7
		v.draw_line(at - way, at + way, Color("c89c4c"), 3.0)


static func _teeth(v: View, h: Dictionary, at: Vector2) -> void:
	var r := SimCore.ring_radius(h) * S
	var pts := PackedVector2Array()
	for i in 26:
		var a := i * TAU / 26.0
		if absf(angle_difference(h.gap, a)) < h.gap_w * 0.5:
			continue
		var way := Vector2.from_angle(a)
		var side := way.orthogonal() * 3.0
		pts.append(at + way * (r + 7.0) + side)
		pts.append(at + way * (r + 7.0) - side)
		pts.append(at + way * (r - 7.0))
	if not pts.is_empty():  # all of them at once
		RenderingServer.canvas_item_add_triangle_array(v.get_canvas_item(), range(pts.size()), pts, [Color(0.95, 0.9, 0.78)])


## The light goes everywhere but in a few places. Those places are what has to be seen.
static func _dark(v: View, h: Dictionary, k: float, fired: bool, fade: float) -> void:
	var off := v._offset()
	v.draw_rect(Rect2(-off, Screen.size), Color(1.0, 0.94, 0.9, 0.5 * fade) if fired else Color(0.02, 0.0, 0.03, 0.5 * k))
	for q: Vector2 in h.safe:
		var at := v.p(q)
		v.draw_circle(at, h.safe_r * S, Color(1.0, 0.92, 0.6, 0.18 + 0.16 * k))
		v.draw_arc(at, h.safe_r * S, 0.0, TAU, 36, Color(1.0, 0.95, 0.7), 2.0)
		v.draw_arc(at, h.safe_r * S * (1.0 + 0.6 * (1.0 - k)), 0.0, TAU, 36, Color(1.0, 0.95, 0.7, 0.5), 1.0)
		var way := at - v.p(v.sim.pos)
		if way.length() > h.safe_r * S:  # this way to the light
			v._arrow(v.p(v.sim.pos) + way.normalized() * 30.0, way.normalized(), 9, Color(1.0, 0.95, 0.7, 0.9))
			v.draw_set_transform(off)


## Under the creatures: what they are about to do and what they hold.
static func tell(v: View, e: SimCore.Foe) -> void:
	var at := v.p(e.pos)
	var now := v.sim.t
	var k := clampf(1.0 - e.wind / maxf(e.wind_max, 0.01), 0.0, 1.0)
	if e.wind > 0.0 and LINES.has(e.ai):
		v._warn_line(at, e.aim, LINES[e.ai][0], LINES[e.ai][1], k)
	match e.ai:
		"toll", "raise", "wax":
			if e.wind > 0.0:
				var c: Color = {"toll": HONEY, "raise": Color(0.5, 1.0, 0.85), "wax": HONEY}[e.ai]
				v.ring(at, (135.0 if e.ai == "toll" else 40.0) * k, Color(c, 0.6))
				v.dial(at, 14, k, c)
		"burrow":
			if e.under:
				for i in 4:
					var q := at - e.dir * i * 7.0 + e.dir.orthogonal() * sin(now * 14.0 + i) * 2.0
					v._disc(q, 6.5 - i * 1.3, Color(0.42, 0.3, 0.17, 0.8 - i * 0.15))
				v.bow(at, e.dir.angle(), 7, 1.2, 1.0, Color(0.85, 0.66, 0.4))
		"jam":
			for i in 3:
				var out := fposmod(now * 0.5 + i / 3.0, 1.0)
				v.ring(at, 102.0 * out, Color(0.75, 0.55, 1.0, 0.36 * (1.0 - out)))
			v.ring(at, 102.0, Color(0.75, 0.55, 1.0, 0.4))
		"puff":
			if e.wind > 0.0:
				v._warn_circle(at, 30.0, k)
		"weld":
			if e.n == 1:
				_wire(v, at, v.p(e.mark), Color(0.5, 1.0, 0.72, 0.9))
				v.draw_circle(v.p(e.mark), 2.0 + 2.0 * absf(sin(now * 20.0)), Color(0.85, 1.0, 0.9))
		"arc":
			if e.n == 2:
				_wire(v, at, v.p(e.mark), View.DANGER_EDGE)
				_wire(v, at, v.p(e.mark), Color(1.0, 0.95, 1.0), 1)
			elif e.n == 1:
				v.draw_dashed_line(at, v.p(e.mark), Color(View.DANGER_EDGE, 0.6), 1.0, 4.0)
		"pend":
			var tip := v.p(e.mark)
			v.stamp(v._tex.rod, at, (tip - at).angle(), Rect2(0, -1.5, at.distance_to(tip), 3))
			v.stamp(v._tex.weight, tip, 0.0, Rect2(-14, -14, 28, 28))
		"tick":
			if e.n > 0:
				v.dial(at, 13, clampf(e.wind / 3.0, 0.0, 1.0), View.DANGER_EDGE)
		"lampeat":
			if e.n == 1:
				for i in 7:
					var q := v.p(v.sim.pos).lerp(at, fposmod(now * 0.9 + i / 7.0, 1.0))
					v.draw_rect(Rect2(q.round() - Vector2.ONE, Vector2(2, 2)), Color(1.0, 0.9, 0.55, 0.9))
		"anchor":
			if e.wind > 0.0:
				v.ring(at, 135.0 * (1.0 - 0.5 * k), Color(0.8, 0.6, 1.0, 0.5))
			elif e.dash > 0.0:
				var to := v.p(v.sim.pos)
				if at.distance_to(to) < 150.0:
					_chain(v, at, to)
		"refract":  # the face that turns a shot away
			v.bow(at, e.aim, roundi(e.r * S + 7.0), 1.0, 2.0, Color(0.72, 0.95, 1.0, 0.75))
		"rod":
			if e.wind > 0.0:
				_wire(v, at, at + Vector2(0, -34.0 * k), LIVE)
	match e.elite:
		"siphoning":
			v.draw_arc(at, 105.0, now, now + 5.4, 40, Color(0.9, 0.4, 0.6, 0.35), 1.0)
		"freezing":
			v.draw_arc(at, 75.0, -now, -now + 5.4, 40, Color(0.7, 0.92, 1.0, 0.45), 1.0)
		"anchored":
			if at.distance_to(v.p(v.sim.pos)) < 135.0:
				_chain(v, at, v.p(v.sim.pos))
	if e.hasty > 0.0:  # rung on by somebody
		v.stamp(v._tex.haste, at, e.dir.angle(), Rect2(-20.0 - e.r * S, -6, 18, 12), Color(1.0, 0.8, 0.35, 0.8))


static func _chain(v: View, a: Vector2, b: Vector2) -> void:
	var n := int(a.distance_to(b) / 7.0)
	for i in range(1, n):
		var q := a.lerp(b, i / float(n)).round()
		v.draw_rect(Rect2(q - Vector2(2, 1), Vector2(4, 2)) if i % 2 else Rect2(q - Vector2(1, 2), Vector2(2, 4)), Color(0.75, 0.6, 1.0, 0.75))


## How much of a creature can be seen.
static func shown(v: View, e: SimCore.Foe) -> float:
	if e.under:
		return 0.0
	if e.ai == "shade" and e.lit <= 0.0 and e.flash <= 0.0 and e.wind <= 0.0 and e.dash <= 0.0:
		return clampf(1.25 - e.pos.distance_to(v.sim.pos) / 240.0, 0.24, 1.0)
	if e.ai == "fold" and e.n == 1 and e.wind <= 0.0:
		return 0.75
	if e.ai == "mirage" and e.n == 2:
		return 0.7
	return 1.0


## A wind over the whole field, on top of everything.
static func gale(v: View) -> void:
	var g: Dictionary = v.sim.gale
	if g.is_empty():
		return
	var on: bool = g.left < g.lasts
	var a: float = g.dir.angle()
	var middle := Screen.size * 0.5
	v.draw_set_transform(middle, a)
	var far := Screen.size.length() * 0.5
	for i in 34 if on else 12:
		var y := sin(i * 7.7) * far
		var x := fposmod(v.clock * (620.0 if on else 180.0) + i * 131.0, far * 2.0) - far
		v.draw_rect(Rect2(x, y, 44.0 if on else 14.0, 1), Color(WIND, 0.42))
	v.draw_set_transform(v._offset())
