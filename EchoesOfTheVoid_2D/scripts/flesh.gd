class_name Flesh
extends SubViewport
## Puts one creature together from its parts, once: a sheet like the hand-drawn ones (eight directions down, twelve frames across),
## with the same again in white to its right.

const CELL := {"y": 40, "s": 60, "m": 72, "l": 100, "g": 168}
const FRAMES := 12


## A palette in the tones the pictures are drawn with: shadows lean to indigo, lights to cream.
static func tones(palette: Array) -> PackedColorArray:
	var out := PackedColorArray()
	for hex: String in palette:
		var mid := Color(hex)
		var dark := mid.lerp(Color(0.05, 0.03, 0.14), 0.5)
		var light := mid.lerp(Color(1.0, 0.98, 0.94), 0.45)
		out.append_array([dark.lerp(Color(0.06, 0.04, 0.17), 0.45), dark, mid, light, light.lerp(Color(1.0, 0.96, 0.87), 0.55)])
	return out


func _init(look: Dictionary) -> void:
	var n: int = CELL[look.size]
	size = Vector2i(n * FRAMES * 2, n * 8)
	disable_3d = true
	transparent_bg = true
	canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	render_target_update_mode = SubViewport.UPDATE_ONCE
	for half in 2:
		var skin := ShaderMaterial.new()
		skin.shader = preload("res://assets/flesh.gdshader")
		skin.set_shader_parameter("tones", tones(look.tones))
		skin.set_shader_parameter("white", half == 1)
		var x := half * n * FRAMES
		for part: String in look.layers + ["burst_husk"]:
			var s := Sprite2D.new()
			s.texture = load("res://assets/art/part_%s_%s.png" % [part, look.size])
			s.centered = false
			s.position.x = x + (n * 8 if part == "burst_husk" else 0)
			s.material = skin
			add_child(s)
