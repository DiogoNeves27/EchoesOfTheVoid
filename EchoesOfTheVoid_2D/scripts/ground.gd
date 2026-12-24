class_name Ground
extends Node
## Paints a world's plan into two pictures, once: the floor, and the walls and drops drawn over whoever stands behind them.

const PX := Vector2i(3200, 2400)
const S := 0.5
const ART := "res://assets/art/%s.png"
## How each world is painted. low and high: palettes for sunken and raised ground, dark to light.
static var LOOKS := Far.with({
	"ruins": {"low_kind": 0, "low": ["0a1e20", "103032", "17464a", "24686a"], "foam": "6cb0a4", "low_light": "6cb0a4", "low_dark": "060e0e",
		"high": ["23261f", "3a3e33", "565a4c", "7a7e68", "a4a88c"], "glow": "3a9a94", "glow_a": 0.3, "glow_reach": 16.0, "border": false},
	"rime": {"low_kind": 1, "low": ["050c18", "0a1a2e", "123050", "1f5078", "3f84a8"], "low_light": "a8dcec", "low_dark": "081220",
		"high": ["22344a", "34506a", "4c6f8c", "6f98b4", "a0c8dc"], "cap": ["5f7f98", "7698b0", "8fb2c8", "b0d0e0"], "glow": "8cc4e0", "glow_a": 0.42},
	"dunes": {"high": ["46241c", "683626", "8c4c30", "ac6a42", "d09a66"], "ragged": 40.0, "cast": 14.0},
	"city": {"low_kind": 4, "low": ["05070d", "0a0f1a", "10192a", "1a2a40", "2c4460"], "low_light": "4c6482", "low_dark": "04060a", "glow": "38b0c8", "glow_a": 0.22, "lipped": true, "cast": 20.0, "high": ["1a202c", "283040", "353f52", "566478", "8296b0"], "border": false},
	"ember": {"low_kind": 2, "low": ["3c1410", "601e12", "8c3016", "c4521c", "f0923a", "ffd070"], "low_light": "ffb860", "low_dark": "100a0c",
		"high": ["2a2022", "3c2e2e", "524040", "6c5650", "8c7468"], "glow": "e0702a", "glow_a": 0.46, "glow_reach": 34.0, "striped": true},
	"tide": {"low_kind": 3, "low": ["06131f", "0a1f30", "0f2e44", "17435c", "246078", "5494a4"], "foam": "a4ccd4", "low_light": "0a1f30", "low_dark": "04090f",
		"border": false, "lipped": true, "cast": 22.0},
	"rift": {"low_kind": 4, "low": ["04030b", "07061a", "0e0b2a", "1a1244", "2e1c62"], "low_light": "a898f0", "low_dark": "02020a",
		"glow": "6a50c8", "glow_a": 0.36, "glow_reach": 22.0, "border": false},
	"bloom": {"low_kind": 0, "low": ["0a2426", "0f3436", "17484a", "236462", "3c8a80"], "foam": "9cc8a8", "low_light": "5ea08e", "low_dark": "071517",
		"high_kind": 1, "high": ["0a1a14", "123020", "1d4828", "306634", "4c8a40", "80b454"], "glow": "5a5a34", "glow_a": 0.55, "ragged": 26.0, "cast": 16.0},
}, Far.LOOKS)
## And each place hidden inside one: what its pools, rock and light are made of.
static var UNDER := Far.with({
	"crypt": {"low_kind": 0, "low": ["04060a", "08141a", "0c2426", "14403c"], "foam": "4c9c88", "low_light": "3c5c60", "low_dark": "020306", "high": ["12131a", "1f212c", "32364a", "4c5168", "767c98"], "glow": "2c8c74", "glow_a": 0.4},
	"magma": {"low_kind": 2, "low": ["3c1410", "6c2010", "a03a14", "dc641c", "ffa840", "ffe08c"], "low_light": "ffc070", "low_dark": "0c0c12", "high": ["151a24", "222a38", "344252", "4e6072", "7c98aa"], "glow": "e8702a", "glow_a": 0.6},
	"tomb": {"low_kind": 4, "low": ["060404", "0c0806", "140e0a", "1c140e"], "low_light": "a88858", "low_dark": "040202", "high": ["2a1c14", "44301f", "644a30", "8a6a44", "c0a070"], "glow": "1c100a", "glow_a": 0.5},
	"overgrown": {"low_kind": 0, "low": ["081a1a", "0c2a26", "144038", "1f5a48"], "foam": "7ac49a", "low_light": "5a8a70", "low_dark": "04100e", "high_kind": 1, "high": ["0a1a14", "13301e", "204a26", "346830", "508c3c", "88b850"], "glow": "2c6a40", "glow_a": 0.45},
	"crystal": {"low_kind": 0, "low": ["0a1030", "142054", "223c80", "3a6cb0"], "foam": "c8e8ff", "low_light": "88b0f0", "low_dark": "060818", "high": ["140f2a", "221a44", "352a64", "50428c", "9080d0"], "glow": "5c8cf0", "glow_a": 0.5},
	"reactor": {"low_kind": 2, "low": ["06201a", "0c3c2c", "147048", "30b06c", "88f098", "e0ffc8"], "low_light": "a0ffb0", "low_dark": "060c0a", "high": ["161c1e", "262e30", "3c484a", "586868", "88a09c"], "glow": "38d080", "glow_a": 0.6},
	"coral": {"low_kind": 3, "low": ["061320", "0a2034", "0f344c", "184c62", "2a6c7c", "64a8ac"], "foam": "b8dcd8", "low_light": "c07078", "low_dark": "080a14", "high": ["301830", "542848", "843e5c", "b8606c", "e8988c"], "glow": "e08088", "glow_a": 0.3},
	"garden": {"low_kind": 0, "low": ["081a2c", "0e2c44", "164460", "28687c"], "foam": "b0d8e0", "low_light": "6c98b4", "low_dark": "050e18", "high_kind": 1, "high": ["0c1c24", "143440", "1e5050", "307460", "549c74", "98cc94"], "glow": "7088c8", "glow_a": 0.35},
}, Far.UNDER)
const LAMPS := {"pillar": "d8923c", "crystal": "8c50d8", "machine": "3cb0c8", "obelisk": "3cb0c8", "icespire": "4aa8d0", "furnace": "e07828", "bulb": "b050a0",
	"monolith": "8058d8", "shard_stone": "7850c8", "kiosk": "3cc8d8", "coil": "4ac0e8", "mast": "d8923c",
	"drumstone": "d8a050", "cocoon": "e0a840", "waxspire": "f0b040", "rodmast": "68a8f0", "capacitor": "50b0f0", "tooth": "50c0a0", "gear": "d09840", "astrolabe": "48c0b8", "lectern": "e0b060",
	"globe": "5078d0", "prism": "60e0e0", "pane": "d070b0", "glassflower": "e080c0", "lamppost": "fff0c8", "blackstele": "8c84b8"}

## The built edge of a world without cliffs: wall, joint, joint spacing, lamp, light, dark.
const FRAMES := {"ruins": ["565a4c", "2c2f26", 22, "6c5c34", "c8ccb0", "1c1f18"], "city": ["3a4456", "1c222e", 40, "38d8e8", "7a8ca4", "141922"],
	"tide": ["1a2833", "0c141b", 24, "2c4656", "5a7484", "060c12"], "rift": ["4a5070", "222640", 32, "3a90b0", "a0a8d8", "181a2c"],
	"orrery": ["4c4430", "1e1a12", 26, "3c9c94", "c8a45c", "14120c"], "archive": ["4c3a26", "20180f", 18, "8c4c3c", "a08258", "140f0a"], "nadir": ["1c1c24", "08080c", 48, "b8b0d8", "6c6c80", "050508"]}
const NEON := ["38d8e8", "b060f0", "f0b048", "58e0a0"]

var floor_tex: Texture2D
var walls_tex: Texture2D
var heights_tex: Texture2D
var _views: Array[SubViewport] = []
var _plan: Atlas
var _world: World
var _tex := {}


func _ready() -> void:
	for i in 2:
		_add(i)
	floor_tex = _views[0].get_texture()
	walls_tex = _views[1].get_texture()


## 0 the floor, 1 what stands on it, 2 how high it all is.
func _add(i: int) -> void:
	var v := SubViewport.new()
	v.size = PX
	v.disable_3d = true
	v.transparent_bg = i == 1
	v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	v.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	var base := ColorRect.new()
	base.size = PX
	base.material = ShaderMaterial.new()
	base.material.shader = load("res://assets/ground.gdshader")
	base.material.set_shader_parameter("layer", i)
	v.add_child(base)
	var top := Node2D.new()
	top.draw.connect([_draw_floor, _draw_walls, _draw_heights][i].bind(top))
	v.add_child(top)
	add_child(v)
	_views.append(v)


## The heights, which only the light asks for: another picture as large as the map.
func measure(on: bool) -> void:
	if on and _views.size() == 2:
		_add(2)
		heights_tex = _views[2].get_texture()
		if _world != null:
			paint(_world)
	elif not on and _views.size() == 3:
		heights_tex = null
		_views.pop_back().queue_free()


func _pic(name: String) -> Texture2D:
	if not _tex.has(name):
		_tex[name] = load(ART % name)
	return _tex[name]


func repaint() -> void:
	for v in _views:
		v.get_child(1).queue_redraw()
		v.render_target_update_mode = SubViewport.UPDATE_ONCE


func paint(world: World) -> void:
	_tex.clear()  # the last world's ground is several megabytes
	_world = world
	_plan = world.plan
	var look: Dictionary = LOOKS[_plan.stage]
	var rng := RandomNumberGenerator.new()
	rng.seed = world.place
	var lay := ImageTexture.create_from_image(_distances([_plan.low, _plan.high, _plan.area, _plan.ford]))
	var hidden: bool = _plan.level.has("deep")
	var looks := [look, UNDER[_plan.level.deep] if hidden else {}]
	var under: Texture2D = ImageTexture.create_from_image(_distances([_plan.deep])) if hidden else null
	var salt := rng.randf_range(0.0, 60.0)
	var slide := Vector2(rng.randi_range(0, 9) * 160, rng.randi_range(0, 9) * 120)
	for v in _views:
		var m: ShaderMaterial = v.get_child(0).material
		var set_ := func(key: String, value: Variant) -> void: m.set_shader_parameter(key, value)
		set_.call("lay", lay)
		set_.call("ground_a", _pic("ground_" + _plan.stage))
		set_.call("ground_b", _pic("ground_%s" % _plan.stage + ("" if _plan.stage == "tide" else "_b")))
		set_.call("slide", slide)
		set_.call("salt", salt)
		set_.call("has_under", hidden)
		if hidden:
			set_.call("under", under)
			set_.call("ground_c", _pic("ground_deep_" + _plan.level.deep))
		var hour: Color = Planets.LIGHTS[_plan.level.get("light", "")]
		set_.call("light", Vector3(hour.r, hour.g, hour.b))
		var caps := PackedColorArray(look.get("cap", []).map(func(c: String) -> Color: return Color(c)))
		set_.call("cap_n", caps.size())
		caps.resize(4)
		set_.call("cap_pal", caps)
		for key: String in ["low", "high"]:
			var tones := PackedColorArray()
			for which: Dictionary in looks:
				for i in 6:
					var own: Array = which.get(key, [])
					tones.append(Color(own[i]) if i < own.size() else Color.BLACK)
			set_.call(key + "_pal", tones)
			set_.call(key + "_n", PackedInt32Array(looks.map(func(l: Dictionary) -> int: return maxi(1, l.get(key, []).size()))))
			set_.call(key + "_kind", PackedInt32Array(looks.map(func(l: Dictionary) -> int: return l.get(key + "_kind", 0))))
		for key: String in ["foam", "low_light", "low_dark"]:
			set_.call(key, PackedColorArray(looks.map(func(l: Dictionary) -> Color: return Color(l.get(key, "000000")))))
		set_.call("glow", PackedColorArray(looks.map(func(l: Dictionary) -> Color: return Color(Color(l.get("glow", "000000")), l.get("glow_a", 0.0)))))
		for key: Array in [["border", true], ["ragged", 0.0], ["striped", false], ["lipped", false], ["cast", 12.0], ["glow_reach", 12.0]]:
			set_.call(key[0], look.get(key[0], key[1]))
		var ovals: Array = _plan.decks.map(func(d: Array) -> Vector4: return Vector4(d[0].x, d[0].y, d[1].x, d[1].y) * S)
		for z: Dictionary in _plan.zones:
			if z.kind == "ice":
				ovals.append(Vector4(z.pos.x, z.pos.y, z.rx, z.ry) * S)
		set_.call("oval_n", ovals.size())
		set_.call("oval_kind", 2 if not _plan.decks.is_empty() else 1)
		ovals.resize(10)
		set_.call("ovals", PackedVector4Array(ovals.map(func(o: Variant) -> Vector4: return o if o != null else Vector4.ZERO)))
	repaint()


## Signed distance from every cell to the edge of each of these layers, one layer to a colour channel. 0.5 is the edge, 1/255 half a pixel.
func _distances(layers: Array) -> Image:
	var nx := Atlas.NX
	var ny := Atlas.NY
	var bytes := PackedByteArray()
	bytes.resize(nx * ny * 4)
	for c in layers.size():
		var layer: PackedByteArray = layers[c]
		var out := [PackedFloat32Array(), PackedFloat32Array()]
		for side in 2:
			var d: PackedFloat32Array = out[side]
			d.resize(nx * ny)
			for i in nx * ny:
				d[i] = 99.0 if layer[i] == 1 - side else 0.0
			for pass_ in 2:
				for k in nx * ny:
					var i := k if pass_ == 0 else nx * ny - 1 - k
					if d[i] == 0.0:
						continue
					var x := i % nx
					var s := -1 if pass_ == 0 else 1
					var up := i + s * nx
					var best := d[i]
					var has_x := x > 0 if pass_ == 0 else x < nx - 1
					if has_x:
						best = minf(best, d[i + s] + 1.0)
					if up >= 0 and up < nx * ny:
						best = minf(best, d[up] + 1.0)
						if x > 0:
							best = minf(best, d[up - 1] + 1.414)
						if x < nx - 1:
							best = minf(best, d[up + 1] + 1.414)
					d[i] = best
			out[side] = d
		for i in nx * ny:
			var signed: float = (out[0][i] - 0.5 if layer[i] == 1 else 0.5 - out[1][i]) * 20.0
			bytes[i * 4 + c] = clampi(roundi((signed / 128.0 + 0.5) * 255.0), 0, 255)
	return Image.create_from_data(nx, ny, false, Image.FORMAT_RGBA8, bytes)


# ---- set pieces ------------------------------------------------------------------------------------------------------
func _lamp(c: CanvasItem, at: Vector2, r: float, color: Color, k: float) -> void:
	c.draw_texture_rect(_pic("set_pool"), Rect2((at * S - Vector2(r, r)).round(), Vector2(r, r) * 2.0), false, Color(color, k))


func _draw_floor(c: Node2D) -> void:
	if _plan == null:
		return
	if _plan.stage == "city":
		_pavements(c)
	for st: Array in _plan.stamps:
		var pic := _pic("stamp_" + st[0])
		c.draw_set_transform((st[1] * S).round(), st[2])
		c.draw_texture(pic, -(pic.get_size() * 0.5).round(), Color(1, 1, 1, st[3]))
	c.draw_set_transform(Vector2.ZERO)
	for q: Array in _plan.props:
		if LAMPS.has(q[0]):
			_lamp(c, q[1].get_center(), maxf(q[1].size.x, q[1].size.y) * 0.5 + 30.0, Color(LAMPS[q[0]]), 0.3)
	for z: Dictionary in _plan.zones:
		match z.kind:
			"shrine":
				_lamp(c, z.pos, 80.0, Color("d8923c"), 0.32)
			"spore":
				_centred(c, "set_spore_%d" % z.r, z.pos)
			"sink":
				_centred(c, "set_sink_%d" % z.r, z.pos)
			"vent":
				_centred(c, "set_vent", z.pos)
			"belt":
				_belt(c, Rect2(z.rect.position * S, z.rect.size * S), z.dir.x != 0.0)
			"lane":
				_lane(c, Rect2(z.rect.position * S, z.rect.size * S))
	for q: Array in _plan.rounds:
		if q[0] == "dome_dunes":
			_lamp(c, q[1] + Vector2(0, q[2]), 74.0, Color("e09a40"), 0.32)
	if _plan.stage == "rime":
		for q: Array in _plan.roofs:
			_lamp(c, Vector2(q[1].get_center().x, q[1].end.y + 20.0), 78.0, Color("e8a040"), 0.3)


func _centred(c: CanvasItem, name: String, at: Vector2) -> void:
	var pic := _pic(name)
	c.draw_texture(pic, (at * S - pic.get_size() * 0.5).round())


func _pavements(c: Node2D) -> void:
	for i in _plan.roofs.size():
		var r: Rect2 = Rect2(_plan.roofs[i][1].position * S, _plan.roofs[i][1].size * S).grow(17.0).intersection(Rect2(Vector2(20, 20), Vector2(PX) - Vector2(40, 40)))
		c.draw_texture_rect_region(_pic("ground_city_b"), r, r, Color(1.2, 1.2, 1.15))
		c.draw_rect(r.grow(-0.5), Color("5c7086"), false, 1.0)
		c.draw_rect(r.grow(-1.5), Color("3c4a5c"), false, 1.0)
	for i in _plan.roofs.size():  # signs light the street
		var r: Rect2 = _plan.roofs[i][1]
		for k in 4:
			var side := Vector2.RIGHT.rotated(k * PI * 0.5)
			_lamp(c, r.get_center() + side * (r.size * 0.5 + Vector2(30, 30)), 66.0, Color(NEON[(i * 7 + k / 2) % 4]), 0.26)


func _belt(c: Node2D, r: Rect2, flat: bool) -> void:
	c.draw_rect(r, Color("3a3640"))
	for k in range(0, int(r.size.x if flat else r.size.y), 8):
		c.draw_rect(Rect2(r.position + (Vector2(k, 0) if flat else Vector2(0, k)), Vector2(1, r.size.y) if flat else Vector2(r.size.x, 1)), Color("201c24"))
	for far in [0.0, 1.0]:
		c.draw_rect(Rect2(r.position + (Vector2(0, (r.size.y - 3.0) * far) if flat else Vector2((r.size.x - 3.0) * far, 0)), Vector2(r.size.x, 3) if flat else Vector2(3, r.size.y)), Color("c08a48"))


## A sunken guideway with lit studs: where the traffic runs.
func _lane(c: Node2D, r: Rect2) -> void:
	var flat := r.size.x > r.size.y
	c.draw_rect(r, Color(0.03, 0.04, 0.07, 0.35))
	for far in [0.0, 1.0]:
		var edge := Rect2(r.position + (Vector2(0, (r.size.y - 3.0) * far) if flat else Vector2((r.size.x - 3.0) * far, 0)), Vector2(r.size.x, 3) if flat else Vector2(3, r.size.y))
		c.draw_rect(edge, Color("0c1018"))
		for k in range(0, int(r.size.x if flat else r.size.y), 20):
			c.draw_rect(Rect2(edge.position + (Vector2(k, 1) if flat else Vector2(1, k)), Vector2(12, 1) if flat else Vector2(1, 12)), Color("c08c3c"))
			var inner := 12.0 if far == 0.0 else -11.0
			c.draw_rect(Rect2(edge.position + (Vector2(k, inner) if flat else Vector2(inner, k)), Vector2(9, 2) if flat else Vector2(2, 9)), Color(0.42, 0.5, 0.63, 0.35))


func _shade(c: CanvasItem, pts: PackedVector2Array, reach: float) -> void:
	var all := pts.duplicate()
	for p in pts:
		all.append(p + Vector2(reach, reach))
	c.draw_colored_polygon(Geometry2D.convex_hull(all).slice(1), Color(0.015, 0.02, 0.04, 0.6))


func _corners(r: Rect2) -> PackedVector2Array:
	return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])


func _draw_walls(c: Node2D) -> void:
	if _plan == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = _plan.stamps.size()
	if _plan.stage == "ruins" and not _plan.level.get("whole", false):  # lilies on the pools
		for r: Rect2 in _plan._slabs(_plan.low):
			for i in int(r.get_area() / 5200.0):
				var at := (r.position + Vector2(rng.randf_range(24, r.size.x - 24), rng.randf_range(24, r.size.y - 24))) * S
				c.draw_texture_rect_region(_pic("set_lily"), Rect2((at - Vector2(6, 6)).round(), Vector2(12, 12)), Rect2(rng.randi_range(0, 3) * 12, 0, 12, 12))
	for r: Rect2 in _plan.pits:
		c.draw_texture(_pic("set_shaft"), (r.position * S).round() - Vector2(3, 3))
	for r: Rect2 in _plan.strips:
		_shade(c, _corners(Rect2(r.position * S, r.size * S)), 9.0)
	for q: Array in _plan.roofs:
		_shade(c, _corners(Rect2(q[1].position * S, q[1].size * S)), 14.0 if _plan.stage == "city" else 10.0)
	for q: Array in _plan.rounds:
		var ring := PackedVector2Array()
		for i in 32:
			ring.append(q[1] * S + Vector2.from_angle(i * TAU / 32.0) * (q[2] * S + 2.0))
		_shade(c, ring, 11.0)
	for r: Rect2 in _plan.strips:
		var box := Rect2(r.position * S, r.size * S)
		var flat := box.size.x > box.size.y
		c.draw_texture_rect_region(_pic("strip_%s_%s" % [_plan.stage, "h" if flat else "v"]), box, Rect2(Vector2.ZERO, box.size))
		for edge: Rect2 in [Rect2(box.end.x - 1, box.position.y, 1, box.size.y), Rect2(box.position.x, box.end.y - 1, box.size.x, 1)]:
			c.draw_rect(edge, Color(0.07, 0.07, 0.08))
	for q: Array in _plan.roofs:
		c.draw_texture(_pic("roof_%s_%d" % [q[0], q[2]]), (q[1].position * S).round())
	for q: Array in _plan.rounds:
		_centred(c, "set_%s_%d" % [q[0], q[2]], q[1])
	if _plan.landmark != Vector2.INF:
		_centred(c, "set_mark_" + _plan.stage, _plan.landmark)
	if FRAMES.has(_plan.stage):
		_frame(c, FRAMES[_plan.stage])


func _frame(c: Node2D, f: Array) -> void:
	var w := float(PX.x)
	var h := float(PX.y)
	for r: Rect2 in [Rect2(0, 0, w, 20), Rect2(0, 0, 20, h)]:
		_shade(c, _corners(r), 9.0)
	for r: Rect2 in [Rect2(0, 0, w, 20), Rect2(0, h - 20, w, 20), Rect2(0, 0, 20, h), Rect2(w - 20, 0, 20, h)]:
		var flat := r.size.x > r.size.y
		c.draw_rect(r, Color(f[0]))
		for k in range(0, int(maxf(w, h)), f[2]):
			c.draw_rect(Rect2(r.position + (Vector2(k, 0) if flat else Vector2(0, k)), Vector2(2, 20) if flat else Vector2(20, 2)), Color(f[1]))
			c.draw_rect(Rect2(r.position + (Vector2(k + f[2] * 0.36, 8) if flat else Vector2(8, k + f[2] * 0.36)), Vector2(f[2] * 0.36, 4) if flat else Vector2(4, f[2] * 0.36)), Color(f[3]))
	c.draw_rect(Rect2(0, 0, w, h).grow(-1.0), Color(f[4]), false, 2.0)
	c.draw_rect(Rect2(0, 0, w, h).grow(-19.0), Color(f[5]), false, 2.0)


func _draw_heights(c: Node2D) -> void:
	if _plan == null:
		return
	if c.material == null:
		c.material = ShaderMaterial.new()
		c.material.shader = load("res://assets/light_mask.gdshader")
	for r: Rect2 in _plan.strips:
		c.draw_texture_rect_region(_pic("strip_%s_h" % _plan.stage), Rect2(r.position * S, r.size * S), Rect2(0, 0, 1, 1), Color(1, 0, 0))
	for q: Array in _plan.roofs:
		c.draw_texture(_pic("roof_%s_%d" % [q[0], q[2]]), (q[1].position * S).round(), Color(1, 0, 0))
	for q: Array in _plan.rounds:
		var pic := _pic("set_%s_%d" % [q[0], q[2]])
		c.draw_texture(pic, (q[1] * S - pic.get_size() * 0.5).round(), Color(1, 0, 0))
	if _plan.landmark != Vector2.INF:
		var pic := _pic("set_mark_" + _plan.stage)
		c.draw_texture(pic, (_plan.landmark * S - pic.get_size() * 0.5).round(), Color(0.8, 0, 0))
