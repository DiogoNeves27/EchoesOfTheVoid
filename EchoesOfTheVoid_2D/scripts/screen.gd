class_name Screen
extends RefCounted
## Fits the picture to any window or phone: whole pixels where they fit, more of the world on wide or tall screens.

const LEAST := Vector2(640, 360)
const MOST := Vector2(860, 520)  # foes appear outside this on every device, so nobody sees more of the fight

static var size := LEAST  # the picture, in its own pixels
static var safe := Rect2(Vector2.ZERO, LEAST)  # the part no notch or rounded corner covers
static var density := 1.0  # screen pixels to one of the picture
static var cutout := Rect2i()  # tools pretend a phone's safe area here, in window pixels


## The picture for a window of this many pixels.
static func measure(px: Vector2) -> Vector2:
	var k := _scale(px)
	return (px / maxf(k, 0.01)).floor().clamp(LEAST, MOST)


static func _scale(px: Vector2) -> float:
	var real := minf(px.x / LEAST.x, px.y / LEAST.y)
	var whole := floorf(real)
	return whole if whole >= 1.0 and whole / real >= 0.75 else real  # a small loss of size is worth even pixels, a big one is not


## The part of the window no notch covers, or nothing when all of it is free.
static func clear_area() -> Rect2i:
	return DisplayServer.get_display_safe_area() if cutout.size == Vector2i.ZERO and OS.has_feature("mobile") else cutout


static func fit(window: Window) -> void:
	var k := _scale(window.size)
	var even := k >= 1.0 and k == floorf(k)
	size = measure(window.size)
	density = maxf(1.0, minf(window.size.x / size.x, window.size.y / size.y))
	density = floorf(density) if even else density
	window.content_scale_size = Vector2i(size)
	window.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER if even else Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	safe = Rect2(Vector2.ZERO, size)
	var area := clear_area()
	if area.size != Vector2i.ZERO:
		var seen := window.get_final_transform().affine_inverse() * Rect2(area)
		safe = safe.intersection(seen)
		if safe.size.x < 480.0 or safe.size.y < 300.0:  # a phone that reports nonsense
			safe = Rect2(Vector2.ZERO, size)
	safe = safe.grow_individual(-4, -4, -4, -4)
