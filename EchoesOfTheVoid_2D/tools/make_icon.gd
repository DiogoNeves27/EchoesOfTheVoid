extends SceneTree
## Makes the app icons from the Wanderer's own sheet: godot --headless --path . --script res://tools/make_icon.gd

const NIGHT := Color("0a1420")


func _init() -> void:
	var sheet := (load("res://assets/art/wanderer.png") as Texture2D).get_image()
	sheet.convert(Image.FORMAT_RGBA8)
	var n := sheet.get_height() / 8
	var hero := sheet.get_region(Rect2i(0, 2 * n, n, n))
	hero = hero.get_region(hero.get_used_rect())
	var front := _ring(108, true)  # the outer third may be cut off by the phone, so everything keeps to the middle
	_put(front, hero)
	var back := _ring(108, false)
	var both := back.duplicate() as Image
	both.blend_rect(front, Rect2i(0, 0, 108, 108), Vector2i.ZERO)
	var whole := both.get_region(Rect2i(16, 16, 76, 76))
	for job: Array in [[front, 432, "icon_front"], [back, 432, "icon_back"], [whole, 1024, "icon"]]:
		var img := (job[0] as Image).duplicate() as Image
		img.resize(job[1], job[1], Image.INTERPOLATE_NEAREST)
		if job[2] == "icon":
			img.convert(Image.FORMAT_RGB8)  # Apple refuses see-through icons
		img.save_png("res://assets/%s.png" % job[2])
	quit()


func _put(on: Image, hero: Image) -> void:
	on.blend_rect(hero, Rect2i(Vector2i.ZERO, hero.get_size()), Vector2i(54, 54) - hero.get_size() / 2)


## Clear with the hero's ring, or the ground behind it.
func _ring(size: int, ring: bool) -> Image:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for i in size * size:
		var d := Vector2(i % size - size / 2.0 + 0.5, i / size - size / 2.0 + 0.5).length()
		if ring:
			img.set_pixel(i % size, i / size, Color("7fe6f0") if absf(d - 31.0) < 1.1 else Color.TRANSPARENT)
		else:
			img.set_pixel(i % size, i / size, NIGHT.lerp(Color("2c6478"), maxf(0.0, 1.0 - floorf(d / 6.0) * 6.0 / 48.0)))
	return img
