class_name ViewFinds
## How the things to be found in a world look, and the marks at the edge of the screen that show the way to them.

const S := 0.5
const AMBER := Color("ffc46a")
const ICON := {"gate": "gate", "merchant": "coin", "altar": "blood", "trial": "clock", "titan": "skull", "spring": "life", "star": "star", "hunt": "skull", "beacon": "beacon", "cache": "chest", "nest": "nest", "lord": "lord", "parcel": "heirloom", "duel": "bane", "wager": "dice", "captive": "key", "chimes": "cadence",
	"tear": "singularity", "grave": "sharp", "vein": "sense", "thaw": "frostbite", "oasis": "life", "terminal": "eye", "flower": "wildwood", "forge": "anvil", "race": "swiftdash",
	"strikes": "tempest", "pages": "student", "bell": "bell", "honey": "balm"}


static func ground(v: View, seen: Rect2) -> void:
	if v.sim.way_open and seen.grow(130.0).has_point(v.p(v.sim.gate.pos)):
		_gate(v)
	for e: Dictionary in v.sim.events:
		var at := v.p(e.pos)
		if e.state == "due" or not seen.grow(130.0).has_point(at):
			continue
		var open: bool = e.state != "done"
		match e.kind:
			"merchant":
				v._item("merchant", at, Color.WHITE if open else Color(0.5, 0.5, 0.55))
			"altar":
				v._item("altar" if open else "altar_used", at)
			"spring":
				if open:
					v.draw_arc(at, 27.0 + 3.0 * sin(v.clock * 2.0), 0.0, TAU, 32, Color(0.5, 0.9, 0.94, 0.4), 1.0)
				v._item("spring" if open else "spring_used", at)
			"cache":
				var k: float = e.hold / SimEvents.FINDS.cache[2] if e.state == "opening" else 0.0
				if e.state == "opening":  # it shakes, light runs round it, then the lid is up
					at += Vector2(roundf(sin(v.clock * 60.0) * 1.4 * (1.0 - k)), -roundf(k * 3.0))
					v.draw_circle(at, 12.0 + 20.0 * k, Color(1.0, 0.85, 0.5, 0.1 + 0.25 * k))
				v._item("cache" if open and k < 0.6 else "cache_open", at, Color.WHITE if open else Color(0.62, 0.62, 0.66))
				if e.state == "wait":
					var near := clampf(1.6 - v.sim.pos.distance_to(e.pos) / 190.0, 0.0, 1.0)  # its reach shows as the hero comes near
					if e.has("goal"):
						v.draw_arc(at, 24.0 + 2.0 * sin(v.clock * 3.0), 0.0, TAU, 32, Color(AMBER, 0.6), 1.0)
					if near > 0.0:
						v.draw_arc(at, SimEvents.REACH * S, 0.0, TAU, 40, Color(AMBER, 0.5 * near), 1.0)
			"beacon":
				v.draw_arc(at, 40.0, 0.0, TAU, 40, Color(AMBER, 0.35 if open else 0.12), 1.0)
				v._item("beacon" if open else "beacon_lit", at)
			"star":
				if open:
					var k: float = clampf(e.left / 32.0, 0.0, 1.0)
					v.draw_circle(at, 26.0 + 2.0 * sin(v.clock * 5.0), Color(1.0, 0.77, 0.42, 0.08 + 0.12 * k))
					v._item("fallen", at)
					v.draw_arc(at, 28.0, -PI * 0.5, -PI * 0.5 + TAU * k, 40, AMBER, 2.0)
			"trial":
				if e.state == "wait":
					v._item("post", at)
				elif open:
					var r: float = SimEvents.RING * S
					var out: bool = e.out > 0.0
					v.draw_circle(at, r, Color(1.0, 0.77, 0.42, 0.05))
					v.draw_arc(at, r, 0.0, TAU, 72, Color("ffe9b0") if out and fmod(v.clock, 0.3) < 0.15 else Color(AMBER, 0.8), 3.0 if out else 2.0)
					v.draw_arc(at, r + 5.0, -PI * 0.5, -PI * 0.5 + TAU * clampf(e.left / (20.0 + v.sim.leg), 0.0, 1.0), 72, Color(AMBER, 0.45), 2.0)
					for i in 6:
						v._item("post", at + Vector2.from_angle(i * TAU / 6.0) * r)
		ViewStrange.ground(v, e, at, open)
		if (e.state == "wait" or e.state == "opening") and e.hold > 0.0 and SimEvents.FINDS[e.kind][2] < 50.0:  # how long there is still to stand here
			v.draw_arc(v.p(e.pos), 31.0, -PI * 0.5, -PI * 0.5 + TAU * minf(1.0, e.hold / SimEvents.FINDS[e.kind][2]), 32, Color("ffe9b0"), 3.0)


## The way on: a well of light no planet has of its own, with the ring that shows how long there is still to stand.
static func _gate(v: View) -> void:
	var g: Dictionary = v.sim.gate
	var at := v.p(g.pos).round()
	var k: float = clampf(g.t * 1.6, 0.0, 1.0)
	var r := SimEvents.GATE * S * k
	for i in 4:  # a column of light, seen from afar
		v.draw_rect(Rect2(at + Vector2(-9.0 + i * 2.0, -92.0 * k), Vector2(18.0 - i * 4.0, 92.0 * k)), Color(0.45, 0.9, 1.0, 0.07))
	v.draw_circle(at, r + 12.0, Color(0.35, 0.8, 1.0, 0.10 + 0.04 * sin(v.clock * 3.0)))
	v.draw_circle(at, r, Color("04101c"))
	for i in 9:  # it turns inward
		var in_ := fposmod(v.clock * 0.35 + i / 9.0, 1.0)
		v.draw_arc(at, r * (1.0 - in_), v.clock * 1.7 + i * 2.3, v.clock * 1.7 + i * 2.3 + 2.2, 20, Color(0.45, 0.9, 1.0, 0.75 * in_ * k), 2.0)
	v.draw_circle(at, 4.0 * k, Color("dffaff"))
	v.draw_arc(at, r, 0.0, TAU, 40, Color("8ff0ff"), 2.0)
	for i in 8:
		var p := at + Vector2.from_angle(i * TAU / 8.0 + v.clock * 0.4) * (r + 5.0)
		v.draw_rect(Rect2(p.round() - Vector2(1, 1), Vector2(3, 3)), AMBER if i % 2 == 0 else Color("8ff0ff"))
	for i in 7:  # sparks rise from it
		var up := fposmod(v.clock * 0.5 + i * 0.37, 1.0)
		v.draw_rect(Rect2((at + Vector2(sin(i * 2.7) * r * 0.8, -up * 46.0)).round(), Vector2(2, 2)), Color(0.7, 0.96, 1.0, (1.0 - up) * k))
	if g.hold > 0.0:
		v.draw_arc(at, r + 9.0, -PI * 0.5, -PI * 0.5 + TAU * minf(1.0, g.hold / SimGoals.PASSING), 40, Color("ffe9b0"), 3.0)


## Over the fight: who sleeps, whose head is wanted.
static func marks(v: View, seen: Rect2) -> void:
	for f: SimCore.Foe in v.sim.enemies:
		if f.goal and f.speed > 0.0 and seen.has_point(v.p(f.pos)):
			v.draw_arc(v.p(f.pos), f.r * S + (28.0 if f == v.sim.lord else 9.0), v.clock * 1.5, v.clock * 1.5 + 4.4, 32, Color(AMBER, 0.9), 2.0)
	for e: Dictionary in v.sim.events:
		if not e.has("foe") or e.state == "done" or e.foe.hp <= 0.0:
			continue
		var at := v.p(e.foe.pos)
		if not seen.has_point(at):
			continue
		if e.foe.asleep:
			for i in 3:
				var k := fposmod(v.clock * 0.5 + i / 3.0, 1.0)
				Pix.draw(v, "z", at + Vector2(8.0 + k * 12.0, -12.0 - k * 20.0), Color(0.75, 0.85, 0.95, 1.0 - k))
		else:
			v.draw_arc(at, e.foe.r * S + 9.0, v.clock * 2.0, v.clock * 2.0 + 4.4, 28, Color(AMBER, 0.9), 2.0)


## What the hero can use here, over the thing itself, with the key or button that does it.
static func prompt(ui: Ui) -> void:
	var v: View = ui.game.view
	var it := v.sim.offer()
	if it.is_empty() or not v.sim.choices.is_empty():
		return
	var touch := ui.k > 1
	var key: String = "Tap" if touch else ("A" if ui.game._padded else "F")
	var at := v.p(it.pos) - v._cam - Vector2(0, 34.0 if not touch else 42.0)
	var size := ui.body
	var w := Kit.width(it.line, size, 1)
	var box := Kit.width(key, size, 1) + 10.0
	var r := Rect2(roundf(at.x - (w + box + 18.0) * 0.5), roundf(at.y - size), w + box + 18.0, size + 8.0)
	r.position = r.position.clamp(Screen.safe.position + Vector2(4, 4), Screen.safe.end - r.size - Vector2(4, 4))
	Kit.fill(ui, Kit.shape(r, 5.0), Color(0.05, 0.085, 0.14, 0.92), Color(0.015, 0.025, 0.05, 0.94))
	Kit.edge(ui, Kit.shape(r, 5.0), Color(AMBER, 0.8), 1.0)
	var cap := Rect2(r.position + Vector2(4, 3), Vector2(box, r.size.y - 6.0))
	Kit.fill(ui, Kit.shape(cap, 3.0), AMBER, AMBER.darkened(0.2))
	var y := r.get_center().y - size * 0.36
	Kit.write(ui, key, Vector2(cap.get_center().x, y), Color("1a1206"), size, 1, 1)
	Kit.write(ui, it.line, Vector2(cap.end.x + 7.0, y), Color.WHITE, size, 0, 1)


## Marks at the edge of the screen for what is out of sight.
static func ways(ui: Ui) -> void:
	var v: View = ui.game.view
	var touch := ui.k > 1
	var room := Rect2(Screen.safe.position + Vector2(26, 112), Screen.safe.size - Vector2(52, 170))
	var held := Screen.safe.position + (Vector2(196, 172) if touch else Vector2(116, 66)) + Vector2(0, UiHud.running(v.sim) * 20.0)  # below what stands in the left corner
	var from := v.hero_at()
	var used: Array[Vector2] = []
	var map := Minimap.rect(ui).grow_individual(17.0, 17.0, 17.0, 17.0 if touch else 32.0)
	for g: Array in v.sim.goals():
		if g[2] == -1.0 and not v.sim.known(g[1]):
			continue  # nobody has seen it yet: that is what looking round is for
		var at := v.p(g[1]) - v._cam
		if Rect2(Vector2.ZERO, Screen.size).grow(-14.0).has_point(at):
			continue
		var d := (at - from).normalized()
		var far := minf(((room.end.x if d.x > 0.0 else room.position.x) - from.x) / d.x if d.x != 0.0 else INF, ((room.end.y if d.y > 0.0 else room.position.y) - from.y) / d.y if d.y != 0.0 else INF)
		var spot := from + d * (maxf(0.0, far - 3.0) if room.has_point(from) else 0.0)
		var mid := UiHud.mid_of()
		if not v.sim.banner.is_empty() and spot.y < 176.0 and absf(spot.x - mid) < 240.0:  # beside what is being announced
			spot.x = mid + (240.0 if spot.x >= mid else -240.0)
		if touch and (spot.x < Screen.safe.position.x + 132.0 or spot.x > Screen.safe.end.x - 168.0):  # above the thumbs
			spot.y = minf(spot.y, Screen.safe.end.y - 118.0)
		if spot.x < held.x:
			spot.y = maxf(spot.y, held.y)
		if map.has_point(spot):
			spot.y = map.end.y
		var down := 28.0 if spot.y < Screen.size.y * 0.5 or spot.x < held.x else -28.0
		for turn in 6:  # one below the other, however many there are
			if used.any(func(u: Vector2) -> bool: return u.distance_to(spot) < 26.0):
				spot.y += down
		used.append(spot)
		if Kit.log != null:
			Kit.log.append([Rect2(spot, Vector2.ZERO).grow(12.0), "marker"])
		var urgent: bool = g[2] >= 0.0
		ui.gem(ICON[g[0]], spot, 12.0, AMBER, 0.9 if urgent else 0.0)
		var tip := spot + d * 21.0
		var side := d.orthogonal() * 4.0
		ui.draw_colored_polygon(PackedVector2Array([tip, tip - d * 6.0 + side, tip - d * 6.0 - side]), Color(AMBER, 1.0 if urgent else 0.55))
		if urgent:
			ui.over(str(ceili(g[2])), spot + Vector2(0, 15), AMBER, 1, ui.fine, 2)


static func glows(v: View, seen: Rect2) -> void:
	for e: Dictionary in v.sim.events:
		if e.kind == "beacon" and e.state == "done" and seen.has_point(v.p(e.pos)):
			v._light("glow_amber", v.p(e.pos), 240.0, 0.8)
		if e.state in ["wait", "on"] and e.kind != "hunt" and e.kind != "cache" and e.kind != "titan" and seen.has_point(v.p(e.pos)):
			v._light({"spring": "glow_cyan", "altar": "glow_violet", "nest": "glow_violet"}.get(e.kind, "glow_amber"), v.p(e.pos), 120.0 if e.kind == "star" else 84.0, 0.6 + 0.12 * sin(v.clock * 2.5))
