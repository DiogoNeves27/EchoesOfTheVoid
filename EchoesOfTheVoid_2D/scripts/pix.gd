class_name Pix
extends RefCounted
## The pixel font of the world itself: numbers over foes and the like. The interface writes with Kit.
## It is 5 wide and 7 high with room for tails below the line. Larger sizes have their own rounded letters.

const TALL := 10  # a cell, times the size
const WIDE := 6

static var _fonts := {}  # size -> texture
static var _steps := PackedInt32Array()  # how far each letter moves the next one, at size 1


static func _font(scale: int) -> Texture2D:
	if not _fonts.has(scale):
		_fonts[scale] = load("res://assets/art/font%s.png" % ("" if scale == 1 else str(scale)))
	return _fonts[scale]


static func _measure() -> void:
	var img := _font(1).get_image()
	img.decompress()
	_steps.resize(95)
	for i in 95:
		var used := 0
		for x in WIDE:
			for y in TALL:
				if img.get_pixel(i % 16 * WIDE + x, i / 16 * TALL + y).a > 0.5:
					used = x + 1
		_steps[i] = 6 if i >= 16 and i < 26 else (used + 1 if used > 0 else 4)


static func _code(ch: String) -> int:
	var c := ch.unicode_at(0) - 32
	return c if c >= 0 and c < 95 else 31  # what the font lacks shows as a line, never as nothing


static func width(text: String, scale: int = 1) -> int:
	if _steps.is_empty():
		_measure()
	var out := 0
	for ch in text:
		out += _steps[_code(ch)]
	return maxi(0, out - 1) * scale


## align: 0 left, 1 centre, 2 right. `at` is the top of the capitals.
static func draw(c: CanvasItem, text: String, at: Vector2, color: Color = Color("dfe7ea"), scale: int = 1, align: int = 0) -> void:
	scale = clampi(scale, 1, 4)
	var origin := Vector2(at.x - [0, width(text, scale) / 2, width(text, scale)][align], at.y).round()
	if _steps.is_empty():
		_measure()
	var font := _font(scale)
	var cell := Vector2(WIDE - 1, TALL - 1) * scale
	for pass_i in 2:
		var tint := Color(0, 0, 0, 0.85 * color.a) if pass_i == 0 else color
		var o := origin + (Vector2(maxi(1, scale - 1), maxi(1, scale - 1)) if pass_i == 0 else Vector2.ZERO)
		for ch in text:
			var i := _code(ch)
			if i > 0:
				c.draw_texture_rect_region(font, Rect2(o, cell), Rect2(Vector2(i % 16 * WIDE, i / 16 * TALL) * scale, cell), tint)
			o.x += _steps[i] * scale
