class_name ViewStrange
## How the stranger finds look: errands, riddles, bargains and rings.

const S := 0.5
const AMBER := Color("ffc46a")
const ICE := Color("a8ecff")


static func _ring(v: View, at: Vector2, e: Dictionary, whole: float, c: Color) -> void:
	var r: float = SimEvents.RING * S
	var out: bool = e.get("out", 0.0) > 0.0
	v.draw_circle(at, r, Color(c, 0.05))
	v.draw_arc(at, r, 0.0, TAU, 72, Color("ffe9b0") if out and fmod(v.clock, 0.3) < 0.15 else Color(c, 0.8), 3.0 if out else 2.0)
	if whole > 0.0:
		v.draw_arc(at, r + 5.0, -PI * 0.5, -PI * 0.5 + TAU * clampf(e.left / whole, 0.0, 1.0), 72, Color(c, 0.45), 2.0)


static func ground(v: View, e: Dictionary, at: Vector2, open: bool) -> void:
	if not Strange.KINDS.has(e.kind):
		return
	var grey := Color.WHITE if open else Color(0.45, 0.46, 0.52)
	var on: bool = e.state == "on"
	match e.kind:
		"parcel":
			if on:  # the mark it is wanted at
				for i in 3:
					v.draw_arc(at, 14.0 + fposmod(v.clock * 14.0 + i * 11.0, 33.0), 0.0, TAU, 32, Color(AMBER, 0.6 - fposmod(v.clock * 14.0 + i * 11.0, 33.0) / 60.0), 1.0)
				v._item("post", at)
			elif open:
				v._item("parcel", at)
		"duel":
			v._item("duel", at, grey)
			if on:
				_ring(v, at, e, 60.0, Color("ff9a5c"))
		"captive":
			if on:
				v._shadow(at, 8.0)
				v.draw_set_transform(v._offset() + at, e.get("aim", 0.0))
				v._item("ally", Vector2.ZERO)
				v.draw_set_transform(v._offset())
			else:
				v._item("captive", at, grey)
		"chimes":
			if not on:
				v._item("chime", at, grey)
				return
			var lit := -1
			if e.show > 0.0 and fmod(3.2 - e.show, 0.8) < 0.55:
				lit = e.order[clampi(int((3.2 - e.show) / 0.8), 0, 3)]
			for i in 4:
				var p := v.p(e.stones[i])
				var done: bool = e.order.slice(0, e.n).has(i)
				if i == lit or done:
					v.draw_circle(p, 22.0, Color(ICE, 0.25))
				v._item("chime_lit" if i == lit or done else "chime", p)
			if e.show <= 0.0:
				v.draw_arc(at, 12.0, -PI * 0.5, -PI * 0.5 + TAU * e.left / 40.0, 24, Color(ICE, 0.6), 2.0)
		"tear":
			if open:
				v.draw_circle(at, 17.0 + 3.0 * sin(v.clock * 6.0), Color(0.55, 0.2, 0.9, 0.25))
			v._item("tear", at, grey)
			if on:
				_ring(v, at, e, 13.0, Color("b48cff"))
				for i in e.wave:
					v.draw_rect(Rect2(at + Vector2(-8 + i * 8, 24), Vector2(5, 5)), AMBER)
		"flower":
			v._item("flower", at, Color.WHITE)
			if on:
				_ring(v, at, e, 0.0, Color("c8f07c"))
				v.draw_arc(at, 26.0, -PI * 0.5, -PI * 0.5 + TAU * float(e.fed) / e.want, 40, Color("ffd0e4"), 3.0)
		"thaw":
			v._item("thaw", at, grey)
			if on:
				v.draw_arc(at, 55.0, 0.0, TAU, 48, Color(AMBER, 0.6), 1.0)
				v.draw_arc(at, 30.0, -PI * 0.5, -PI * 0.5 + TAU * e.warm / 9.0, 40, AMBER, 3.0)
		"oasis":
			if on:
				for i in e.pools.size():
					var p := v.p(e.pools[i])
					var real: bool = i == e.real
					v._item("oasis", p + (Vector2.ZERO if real else Vector2(roundf(sin(v.clock * 7.0 + i) * 1.5), 0)), Color(1, 1, 1, 1.0 if real else 0.8 + 0.15 * sin(v.clock * 9.0 + i)))
					if real:  # only real water makes rings
						var k := fposmod(v.clock * 0.7, 1.0)
						v.draw_arc(p, 4.0 + 10.0 * k, 0.0, TAU, 20, Color(1, 1, 1, 0.5 * (1.0 - k)), 1.0)
			else:
				v._item("oasis", at, grey)
		"race":
			if on:
				var last := at
				for i in range(e.n, e.gates.size()):
					var p := v.p(e.gates[i])
					if i > e.n:
						v.draw_dashed_line(last, p, Color(ICE, 0.35), 1.0, 5.0)
					last = p
					v._item("gate", p, Color.WHITE if i == e.n else Color(1, 1, 1, 0.45))
				v.draw_arc(at, 29.0, 0.0, TAU, 32, Color(ICE, 0.5 + 0.4 * sin(v.clock * 8.0)), 2.0)
			elif open:
				v._item("race", at)
		"strikes":
			v._item("strikes", at, grey)
			if on:
				_ring(v, at, e, 13.0, ICE)
		"pages":
			if on:
				for p: Vector2 in e.pages:
					var q := v.p(p)
					v.draw_circle(q, 13.0 + 2.0 * sin(v.clock * 3.0 + p.x), Color(1.0, 0.94, 0.75, 0.14))
					v._item("page", q + Vector2(0, roundf(sin(v.clock * 2.0 + p.x) * 2.0)))
		"vein":
			if open:
				for i in 6:
					var a := i * TAU / 6.0 + 0.4
					var q := at + Vector2.from_angle(a) * 27.0
					v.draw_colored_polygon(PackedVector2Array([q + Vector2(0, -9), q + Vector2(4, 0), q + Vector2(0, 4), q + Vector2(-4, 0)]), Color("9a6cf0"))
					v.draw_line(q + Vector2(0, -9), q + Vector2(0, 3), Color("e8d4ff"), 1.0)
		_:
			v._item(e.kind, at, grey)
