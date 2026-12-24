extends SceneTree
## Tiles screenshots into one picture for review.  godot --headless --path . --script res://tools/sheet.gd -- out.png name name ...


func _initialize() -> void:
	var args := Array(OS.get_cmdline_user_args())
	var out: String = args.pop_front()
	var sheet := Image.create_empty(1280, 360 * ((args.size() + 1) / 2), false, Image.FORMAT_RGBA8)
	for i in args.size():
		var img := Image.load_from_file(ProjectSettings.globalize_path("res://docs/shots/%s.png" % args[i]))
		img.convert(Image.FORMAT_RGBA8)
		img.resize(640, 360, Image.INTERPOLATE_NEAREST)
		sheet.blit_rect(img, Rect2i(0, 0, 640, 360), Vector2i((i % 2) * 640, (i / 2) * 360))
	sheet.save_png(out)
	quit()
