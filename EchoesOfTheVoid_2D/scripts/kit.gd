class_name Kit
extends RefCounted
## The look of the interface in one place: letters, surfaces, bars and light. Both interfaces and the thumb controls draw with it.
## Panels are lit surfaces without a frame; an outline means "selected". Red is danger only, gold is for rewards and the legendary.

const FONTS := [preload("res://assets/fonts/ChakraPetch-Medium.ttf"), preload("res://assets/fonts/ChakraPetch-SemiBold.ttf"), preload("res://assets/fonts/ChakraPetch-Bold.ttf")]
const CAP := 0.7  # height of a capital, in sizes
const TOP := Color(0.085, 0.13, 0.205, 0.95)  # a surface, from its upper edge
const LOW := Color(0.03, 0.05, 0.09, 0.96)  # to its lower one
const GLASS := Color(0.02, 0.035, 0.065, 0.72)
const EMPTY := Color(0.36, 0.48, 0.62, 0.22)  # the part of a bar not filled yet

static var fade := 1.0  # everything drawn is this much there: screens and cards fade in with it
static var shift := Vector2.ZERO  # where the menu panel starts, for the log
static var log: Variant = null  # tests put an array here: [Rect2, text] of everything written, and [null, text] of what did not fit
static var _light: ArrayMesh


static func soft(c: Color, a: float = 1.0) -> Color:
	return Color(c, c.a * a * fade)


# ---- letters ---------------------------------------------------------------------------------------------------------
static func width(text: String, size: int, weight: int = 0) -> float:
	return FONTS[weight].get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x


static func wrap(text: String, room: float, size: int, weight: int = 0) -> PackedStringArray:
	var out := PackedStringArray()
	var line := ""
	for word in text.split(" "):
		var next := word if line == "" else line + " " + word
		if line != "" and width(next, size, weight) > room:
			out.append(line)
			line = word
		else:
			line = next
	out.append(line)
	return out


## align: 0 left, 1 centre, 2 right. `at` is the top of the capitals. rim: a dark edge, for letters that lie on the fight.
static func write(c: CanvasItem, text: String, at: Vector2, color: Color, size: int, align: int = 0, weight: int = 0, rim: bool = false) -> void:
	if text == "" or fade <= 0.0:
		return
	var w := width(text, size, weight)
	var from := Vector2(at.x - [0.0, w * 0.5, w][align], at.y + size * CAP)
	from = (from * Screen.density).round() / Screen.density
	if log != null and color.a > 0.0:
		log.append([Rect2(Vector2(from.x, at.y) + shift, Vector2(w, size * (CAP + 0.16))), text])
	if rim:
		c.draw_string_outline(FONTS[weight], from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 3, soft(Color(0.01, 0.02, 0.04, 0.8), color.a))
	c.draw_string(FONTS[weight], from, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, soft(color))


# ---- surfaces --------------------------------------------------------------------------------------------------------
## A rectangle with its upper right and lower left corners cut.
static func shape(r: Rect2, cut: float = 6.0) -> PackedVector2Array:
	cut = minf(cut, minf(r.size.x, r.size.y) * 0.45)
	return PackedVector2Array([r.position, Vector2(r.end.x - cut, r.position.y), Vector2(r.end.x, r.position.y + cut), r.end, Vector2(r.position.x + cut, r.end.y), Vector2(r.position.x, r.end.y - cut)])


static func fill(c: CanvasItem, points: PackedVector2Array, top: Color, low: Color) -> void:
	var y0 := INF
	var y1 := -INF
	for p in points:
		y0 = minf(y0, p.y)
		y1 = maxf(y1, p.y)
	var colors := PackedColorArray()
	for p in points:
		colors.append(soft(top.lerp(low, (p.y - y0) / maxf(0.01, y1 - y0))))
	c.draw_polygon(points, colors)


## Darkness that thins out sideways: way 1 to the right, -1 to the left, 0 to both sides.
static func shade(c: CanvasItem, r: Rect2, color: Color, way: int) -> void:
	var clear := Color(color, 0.0)
	var stops: Array = {1: [[0.0, color], [0.55, Color(color, color.a * 0.75)], [1.0, clear]], -1: [[0.0, clear], [0.45, Color(color, color.a * 0.75)], [1.0, color]], 0: [[0.0, clear], [0.3, color], [0.7, color], [1.0, clear]]}[way]
	for i in stops.size() - 1:
		var x0: float = r.position.x + r.size.x * stops[i][0]
		var x1: float = r.position.x + r.size.x * stops[i + 1][0]
		var a := soft(stops[i][1])
		var b := soft(stops[i + 1][1])
		c.draw_polygon(PackedVector2Array([Vector2(x0, r.position.y), Vector2(x1, r.position.y), Vector2(x1, r.end.y), Vector2(x0, r.end.y)]), PackedColorArray([a, b, b, a]))


static func edge(c: CanvasItem, points: PackedVector2Array, color: Color, wide: float = 1.0) -> void:
	var line := points.duplicate()
	line.append(points[0])
	line.append(points[0].lerp(points[1], 0.02))
	c.draw_polyline(line, soft(color), wide, true)


## A thin line that thins out toward its end.
static func thread(c: CanvasItem, from: Vector2, to: Vector2, color: Color, wide: float = 1.0) -> void:
	c.draw_polyline_colors(PackedVector2Array([from, from.lerp(to, 0.4), to]), PackedColorArray([soft(color), soft(color, 0.6), soft(color, 0.0)]), wide)


## Light that spreads outward from the edge of a surface.
static func halo(c: CanvasItem, r: Rect2, color: Color, reach: float = 10.0, cut: float = 6.0) -> void:
	var inner := shape(r, cut)
	var outer := shape(r.grow(reach), cut + reach * 0.6)
	var on := soft(color)
	var off := Color(color, 0.0)
	for i in 6:
		var j := (i + 1) % 6
		c.draw_polygon(PackedVector2Array([inner[i], inner[j], outer[j], outer[i]]), PackedColorArray([on, on, off, off]))


## A round light.
static func glow(c: CanvasItem, at: Vector2, reach: float, color: Color, flat: float = 1.0) -> void:
	if _light == null:
		var points := PackedVector2Array([Vector2.ZERO])
		var colors := PackedColorArray([Color.WHITE])
		var order := PackedInt32Array()
		for ring: Array in [[0.3, 0.62], [0.62, 0.2], [1.0, 0.0]]:
			for i in 32:
				points.append(Vector2.from_angle(i * TAU / 32.0) * ring[0])
				colors.append(Color(1, 1, 1, ring[1]))
		for i in 32:
			var j := (i + 1) % 32
			order.append_array([0, 1 + i, 1 + j])
			for q in 2:
				var a := 1 + q * 32
				order.append_array([a + i, a + 32 + i, a + 32 + j, a + i, a + 32 + j, a + j])
		var parts := []
		parts.resize(Mesh.ARRAY_MAX)
		parts[Mesh.ARRAY_VERTEX] = points
		parts[Mesh.ARRAY_COLOR] = colors
		parts[Mesh.ARRAY_INDEX] = order
		_light = ArrayMesh.new()
		_light.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, parts)
	c.draw_mesh(_light, null, Transform2D(Vector2(reach, 0), Vector2(0, reach * flat), at), soft(color))


## The marks at the corners of what is selected.
static func brackets(c: CanvasItem, r: Rect2, color: Color, long: float = 7.0, wide: float = 1.5) -> void:
	for q: Array in [[r.position, Vector2(1, 1)], [Vector2(r.end.x, r.position.y), Vector2(-1, 1)], [r.end, Vector2(-1, -1)], [Vector2(r.position.x, r.end.y), Vector2(1, -1)]]:
		var p: Vector2 = q[0]
		c.draw_polyline(PackedVector2Array([p + Vector2(q[1].x * long, 0), p, p + Vector2(0, q[1].y * long)]), soft(color), wide)


## Eight sides round an icon.
static func octagon(at: Vector2, r: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 8:
		out.append(at + Vector2.from_angle(PI / 8.0 + i * PI / 4.0) * r * 1.082)
	return out


# ---- bars ------------------------------------------------------------------------------------------------------------
static func _slant(r: Rect2) -> PackedVector2Array:
	var s := minf(r.size.y * 0.5, 5.0)
	return PackedVector2Array([Vector2(r.position.x + s, r.position.y), Vector2(r.end.x, r.position.y), Vector2(r.end.x - s, r.end.y), Vector2(r.position.x, r.end.y)])


## lag: where the bar stood a moment ago; what was lost since is shown pale.
static func bar(c: CanvasItem, r: Rect2, part: float, color: Color, lag: float = 0.0) -> void:
	part = clampf(part, 0.0, 1.0)
	c.draw_colored_polygon(_slant(r.grow(1.0)), soft(Color(0.01, 0.02, 0.04, 0.85)))
	c.draw_colored_polygon(_slant(r), soft(EMPTY))
	var least := minf(r.size.y * 0.5, 5.0) * 2.0
	if lag > part + 0.004 and r.size.x * lag > least:
		c.draw_colored_polygon(_slant(Rect2(r.position, Vector2(r.size.x * minf(1.0, lag), r.size.y))), soft(Color(1.0, 0.9, 0.85, 0.75)))
	var wide := r.size.x * part
	if part > 0.0:
		wide = maxf(wide, least)
		var full := _slant(Rect2(r.position, Vector2(wide, r.size.y)))
		fill(c, full, color.lightened(0.3), color.darkened(0.18))


## Steps: how many of so many are held.
static func pips(c: CanvasItem, at: Vector2, n: int, most: int, color: Color, size: Vector2 = Vector2(6, 3), gap: float = 2.0, last: Color = Color(0, 0, 0, 0)) -> void:
	for i in most:
		c.draw_rect(Rect2(at + Vector2(i * (size.x + gap), 0), size), soft(EMPTY if i >= n else (last if last.a > 0.0 and i == n - 1 else color)))
