extends SceneTree
## Photographs the real screen to see whether what is drawn lies under the real cursor, in every kind of window and after every change.
## Opens a window and moves the mouse for about half a minute:  godot --path . --script res://tools/test_screen.gd

var game: Node
var dot: ColorRect
var fails := 0
var passes := 0


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _check(ok: bool, what: String, detail: String) -> void:
	passes += int(ok)
	fails += int(not ok)
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _initialize() -> void:
	game = load("res://main.tscn").instantiate()
	game.save_path = "user://test_screen.json"
	root.add_child(game)
	_run()


## How far, in pixels of the screen, a mark drawn where the game believes the mouse to be lies from the cursor itself.
func _look(what: String) -> void:
	await create_timer(0.9).timeout  # Windows zooms a window into place
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		print("      %s  not photographed: the picture goes past Windows, and a photograph shows its first moment only (ffmpeg's ddagrab does see it)" % what)
		return
	var worst := 0.0
	var at := ""
	for f: Vector2 in [Vector2(0.03, 0.04), Vector2(0.97, 0.05), Vector2(0.5, 0.5), Vector2(0.04, 0.95), Vector2(0.96, 0.96)]:
		var size := DisplayServer.window_get_size()
		DisplayServer.warp_mouse(Vector2i(root.get_final_transform() * (Screen.size * f)))  # inside the picture: a very wide window has bars beside it
		await _frames(14)
		dot.position = (game.view.p(game.sim.aim_at) + game.view._offset()) if game.sim != null and game.ui.screen == "play" else game.pointer.floor()
		dot.position -= Vector2(1, 1)
		await _frames(3)
		var mouse := DisplayServer.mouse_get_position()
		var origin := DisplayServer.screen_get_position(DisplayServer.window_get_current_screen())
		var sum := Vector2.ZERO
		var n := 0
		for photo in 12:  # until the mark is in one
			var shot := DisplayServer.screen_get_image(DisplayServer.window_get_current_screen())
			for y in range(maxi(0, mouse.y - origin.y - 60), mini(shot.get_height(), mouse.y - origin.y + 60)):
				for x in range(maxi(0, mouse.x - origin.x - 60), mini(shot.get_width(), mouse.x - origin.x + 60)):
					var c := shot.get_pixel(x, y)
					if c.r > 0.94 and c.g < 0.1 and c.b > 0.94:
						sum += Vector2(x, y)
						n += 1
			if n > 0:
				break
			await create_timer(0.08).timeout
		var off := (sum / n).distance_to(Vector2(mouse - origin)) if n > 0 else INF
		if off > worst:
			worst = off
			at = "at %s of %s" % [f, size]
	_check(worst < 6.0, what, "%.1f px %s, picture %s x %.2f" % [worst, at, Screen.size, Screen.density])


func _run() -> void:
	await _frames(20)
	var layer := CanvasLayer.new()
	layer.layer = 90
	root.add_child(layer)
	dot = ColorRect.new()
	dot.size = Vector2(3, 3)
	dot.color = Color(1, 0, 1)
	layer.add_child(dot)
	if not OS.get_cmdline_user_args().has("--play"):
		for road: Array in [["window"], ["full screen", "window"], ["borderless", "window"], ["maximised", "window"], ["maximised", "full screen", "window"], ["borderless", "full screen", "window"]]:
			for m: String in road:
				if m == "maximised":
					DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
				else:
					game.set_setting("display", ["window", "borderless", "full screen"].find(m))
				await _look("%s, by way of %s" % [m, ", ".join(road)])
	else:
		game.start_run("ruins", 5)
		game.sim.god = true
		game.sim.weapons = []  # no kills, no cards in the way
		for px: Vector2i in [Vector2i(1280, 720), Vector2i(1000, 700), Vector2i(1890, 810), Vector2i(1900, 540), Vector2i(1440, 900), Vector2i(1111, 777), Vector2i(800, 600)]:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			DisplayServer.window_set_position(Vector2i(8, 40))
			DisplayServer.window_set_size(px)
			await _look("aiming in a window of %s" % px)
		for m: int in [1, 2, 0]:
			game.set_setting("display", m)
			await _look("aiming, %s, changed in the middle of a level" % ["window", "borderless", "full screen"][m])
	print("RESULT  passed=%d failed=%d" % [passes, fails])
	quit(0 if fails == 0 else 1)
