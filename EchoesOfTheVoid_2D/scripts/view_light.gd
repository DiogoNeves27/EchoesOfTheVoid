class_name ViewLight
extends View
## The same drawing with real light on it, for whoever has a graphics card to spare. Three small extra pictures: what stands in the way
## of light, the lamps, and the two joined over the finished picture. None of them exists while both settings are off.

const GLOWS := {"glow_cyan": Color(0.45, 0.92, 1.0), "glow_violet": Color(0.78, 0.5, 1.0), "glow_amber": Color(1.0, 0.66, 0.3), "glow_white": Color(1, 1, 1)}
const AMBIENT := {"ruins": Color(0.70, 0.78, 0.80), "rime": Color(0.74, 0.80, 0.92), "dunes": Color(0.92, 0.82, 0.70), "city": Color(0.60, 0.62, 0.80), "bloom": Color(0.72, 0.80, 0.68),
	"ember": Color(0.70, 0.62, 0.64), "tide": Color(0.66, 0.76, 0.84), "rift": Color(0.66, 0.64, 0.84), "steppe": Color(0.90, 0.80, 0.72), "hive": Color(0.86, 0.76, 0.62),
	"thunder": Color(0.62, 0.68, 0.84), "marrow": Color(0.74, 0.76, 0.74), "orrery": Color(0.76, 0.76, 0.74), "archive": Color(0.82, 0.76, 0.66), "glass": Color(0.80, 0.84, 0.88), "nadir": Color(0.60, 0.60, 0.74)}

var picture: Sprite2D  # what shows the finished picture on the screen
var _mask: SubViewport
var _lamps: SubViewport
var _bodies: Node2D
var _burn: Node2D
var _join: ShaderMaterial
var _lit: Array = []  # [place, reach, colour]


## Builds or takes away what the settings ask for.
func tune() -> void:
	var on := lighting > 0 or shadows == 2
	if on == (_join != null):
		return
	_ground.measure(on)
	if not on:
		picture.material = null
		_mask.queue_free()
		_lamps.queue_free()
		_join = null
		bodies = null
		return
	_mask = _small()
	_lamps = _small()
	_bodies = Node2D.new()
	_bodies.material = _skin("light_mask")
	_bodies.draw.connect(_draw_mask)
	_mask.add_child(_bodies)
	_burn = Node2D.new()
	_burn.material = _skin("light_lamp")
	_burn.material.set_shader_parameter("mask", _mask.get_texture())
	_burn.draw.connect(_draw_lamps)
	_lamps.add_child(_burn)
	_join = _skin("light_join")
	_join.set_shader_parameter("mask", _mask.get_texture())
	_join.set_shader_parameter("lamps", _lamps.get_texture())
	bodies = []


func _skin(n: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/%s.gdshader" % n)
	return m


func _small() -> SubViewport:
	var v := SubViewport.new()
	v.disable_3d = true
	v.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	v.size = Vector2i(Screen.size)
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.size = Screen.MOST
	v.add_child(black)
	add_child(v)
	return v


func _process(dt: float) -> void:
	if bodies != null and _stale:
		bodies.clear()
	super(dt)
	if _join == null:
		return
	picture.material = _join if visible else null  # the stars have no lamps
	if not drew or not visible:
		return
	for v: SubViewport in [_mask, _lamps]:
		if v.size != Vector2i(Screen.size):
			v.size = Vector2i(Screen.size)
		v.render_target_update_mode = SubViewport.UPDATE_ONCE
	_bodies.queue_redraw()
	_burn.queue_redraw()
	var c: Color = AMBIENT[world.stage_id]
	if lighting == 0:
		c = Color(0.806, 0.806, 0.806)  # as bright as it was drawn: only the shadows are new
	elif not after:
		c = Color(0.74, 0.74, 0.74)
	var air: Array = Data.STAGES[Planets.index_of(world.stage_id)].air
	_burn.material.set_shader_parameter("steps", 16 if shadows == 2 else 0)
	for q: Array in [["ambient", Vector3(c.r, c.g, c.b)], ["air", Vector3(air[0].r, air[0].g, air[0].b)], ["wind", air[1]], ["clock", clock], ["cam", -_offset()],
			["haze", 0.16 if weather and lighting > 0 else 0.0], ["shade_len", 13 if shadows == 2 else 0], ["occlude", shadows == 2],
			["low_glow", Color(1.0, 0.5, 0.2, 0.55) if world.stage_id == "ember" and lighting > 0 else Color(0, 0, 0, 0)]]:
		_join.set_shader_parameter(q[0], q[1])


## The soft glows are not painted over the picture while there is real light: each becomes a lamp.
func _light(tex: String, at: Vector2, size: float, strength: float = 1.0) -> void:
	if lighting == 0:
		super(tex, at, size, strength)
	else:
		_lit.append([at, maxf(size * 1.05, 40.0), Color(GLOWS[tex], strength)])


func _draw_glows() -> void:
	_lit.clear()
	super()
	if lighting > 0 and sim != null and not demo:
		_lit.append([p(sim.pos), 104.0, Color(Color(sim.hero.color).lerp(Color.WHITE, 0.5), 0.7)])
		if lighting == 2:
			_gather()


## What a fight throws light with.
func _gather() -> void:
	for h: Dictionary in sim.hazards:
		if h.has("pos") and _lit.size() < 160:
			var fired: bool = h.done or (h.dur > 0.0 and h.t >= h.warn)
			var c := Color(1.0, 0.62, 0.36, 0.5) if fired else Color(1.0, 0.36, 0.3, 0.4)
			if h.type == "circle":
				_lit.append([p(h.pos), h.r * S * (2.3 if fired else 1.3), c])
			elif h.type == "line" or (h.type == "beam" and fired):
				var a: float = h.a if h.type == "line" else SimCore.beam_angle(h)
				for i in 5:
					_lit.append([p(h.pos + Vector2.from_angle(a) * h.len * (i + 0.5) / 5.0), 56.0, Color(c, c.a * (0.7 if h.type == "line" else 1.0))])
	for f: Dictionary in sim.fx:
		if f.has("pos") and _lit.size() < 200:
			var tint: Color = TINT.get(f.get("tint", "amber"), Color(1.0, 0.8, 0.5))
			_lit.append([p(f.pos), clampf(f.get("r", 40.0) * S * 1.8, 30.0, 170.0), Color(tint, 0.26 * (1.0 - f.t / maxf(f.life, 0.01)))])


func _draw_lamps() -> void:
	if lighting == 0:
		return
	_burn.draw_set_transform(_offset())
	var seen := Rect2(-_offset(), Screen.size)
	for l: Array in _lit:
		if seen.grow(l[1]).has_point(l[0]):
			_burn.draw_texture_rect(_tex.disc, Rect2(l[0] - Vector2(l[1], l[1]), Vector2(l[1], l[1]) * 2.0), false, l[2])


func _draw_mask() -> void:
	var off := _offset()
	var seen := Rect2(-off, Screen.size)
	_bodies.draw_set_transform(off)
	_bodies.draw_texture_rect_region(_ground.heights_tex, seen, seen)
	for pr: Array in world.props:
		var r: Rect2 = pr[1]
		if seen.intersects(Rect2(r.position * S, r.size * S).grow(16.0)):
			_bodies.draw_texture(_tex[pr[0]], (r.position * S - Vector2(8, 8)).round(), Color(0.62, 0, 0))
	if sim == null or demo:
		return
	for b: Array in bodies:  # just as they were drawn a moment ago
		_bodies.draw_texture_rect_region(b[0], b[1], b[2], Color(b[3], 0, 1))
	var f := _player_frame()
	_sprite(_bodies, sim.hero_id, p(sim.pos), f.x, f.y, false, Color(0.45, 0, 1))
