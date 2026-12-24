extends SceneTree
## Drives the real game with key and mouse events, then times a full crowd.
##   godot --path . --script res://tools/test_ui.gd

var SAVE := "user://ui_test_save%d.json" % OS.get_process_id()  # its own file, so parts can run side by side

var heard := {}  # every sound that played

var game: Node
var _fails := 0
var _passes := 0


func _initialize() -> void:
	_run()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if ok:
		_passes += 1
	else:
		_fails += 1
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


## Waits until the screen takes input: a screen just opened ignores a key that was already held.
func _settle() -> void:
	await _frames(3)
	while game.ui.screen != "play" and game.ui.opened < (0.65 if game.ui.screen == "passage" else (0.4 if game.ui.screen == "levelup" else 0.2)):
		await physics_frame


func _key(code: Key, down: bool = true) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = code
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()


## A press and release, after the screen has had time to accept input.
func _tap(code: Key) -> void:
	await _settle()
	_key(code)
	await _frames(2)
	_key(code, false)
	await _frames(2)


## Clicks the button with this name.
func _click(label: String) -> void:
	await _settle()
	var i: int = game.ui.find(label)
	if i < 0:
		_check(false, "there is a button called %s" % label, "on " + game.ui.screen)
		return
	# window coordinates, through the same path the real mouse uses
	var at: Vector2 = root.get_final_transform() * ((game.ui.buttons[i][0] as Rect2).get_center() + game.ui.origin())
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		e.global_position = at
		Input.parse_input_event(e)
		Input.flush_buffered_events()
	await _frames(2)


func _pad(button: JoyButton) -> void:
	await _settle()
	for down in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = button
		e.pressed = down
		Input.parse_input_event(e)
		Input.flush_buffered_events()
	await _frames(2)


func _tilt(axis: JoyAxis, value: float) -> void:
	var e := InputEventJoypadMotion.new()
	e.axis = axis
	e.axis_value = value
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	await _frames(2)


func _on(screen: String, what: String) -> void:
	_check(game.ui.screen == screen, what, "on " + game.ui.screen)


func _begin() -> void:
	await _click("Begin")
	_on("galaxy", "Begin opens the galaxy")
	await _down("Begin")


## From the map of the galaxy into the first open level of the planet looked at.
func _down(what: String, press: Callable = _click) -> void:
	await press.call("Fly here")
	_on("crossing", what + ": the ship sets off")
	await create_timer(2.8).timeout
	while game.ui.screen == "levelup":
		await _take(press)
	_on("planet", what + ": and arrives at a planet")
	await press.call("Enter")
	await create_timer(1.0).timeout
	while game.ui.screen == "levelup":  # a card still owed is offered at once
		await _take(press)
	_on("play", what + ": Enter goes into the level")


## The volumes answer to the mouse: press, drag, wheel. Leaves the music at 5.
func _knobs() -> void:
	var r: Rect2 = game.ui.rect("music")
	var at := func(level: float) -> Vector2: return root.get_final_transform() * (Vector2(game.ui._bars(r).x + level * 10.0 - 5.0, r.get_center().y) + game.ui.origin())
	_mouse(at.call(8), MOUSE_BUTTON_LEFT, true)
	await _frames(2)
	_check(game.save.settings.music == 8, "a press on the bars sets the volume", str(game.save.settings.music))
	for to: Array in [[3, 3], [-4, 0], [30, 10], [5, 5]]:
		var e := InputEventMouseMotion.new()
		e.position = at.call(to[0])
		e.relative = Vector2(9, 0)
		e.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await _frames(1)
		_check(game.save.settings.music == to[1], "dragging turns it to %d" % to[1], str(game.save.settings.music))
	_mouse(at.call(5), MOUSE_BUTTON_LEFT, false)
	_check(game.ui.knob == "", "letting go lets go")
	for way: Array in [[MOUSE_BUTTON_WHEEL_UP, 6], [MOUSE_BUTTON_WHEEL_DOWN, 5]]:
		_mouse(at.call(2), way[0], true)
		await _frames(1)
		_check(game.save.settings.music == way[1], "the wheel turns it to %d" % way[1], str(game.save.settings.music))
	var beside: Vector2 = root.get_final_transform() * (Vector2(r.position.x - 60.0, r.get_center().y) + game.ui.origin())
	_mouse(beside, MOUSE_BUTTON_LEFT, true)
	_mouse(beside, MOUSE_BUTTON_LEFT, false)
	await _frames(2)
	_check(game.save.settings.music == 5, "a click on its name changes nothing", str(game.save.settings.music))


func _mouse(at: Vector2, button: MouseButton, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = down
	e.position = at
	e.global_position = at
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _point(at: Vector2) -> void:
	for off in [Vector2(30, 0), Vector2.ZERO]:
		var e := InputEventMouseMotion.new()
		e.position = at + off
		e.global_position = at + off
		e.relative = Vector2(20, 0)
		Input.parse_input_event(e)
	Input.flush_buffered_events()


func _take(press: Callable = _click) -> void:
	await press.call("card0")
	if game.ui.screen == "levelup" and game.by_touch and game.ui.find("Take it") >= 0:
		await press.call("Take it")


## Lets the level's time run out and takes whatever it gives, up to the planet's page.
## Without the miniboss, which has tests of its own.
func _alone() -> void:
	game.sim._mini_reset()
	game.sim.enemies = game.sim.enemies.filter(func(e: Sim.Foe) -> bool: return e.ai != "lord")
	game.sim.world_kills = 1000
	game.sim.lord_felled = true
	game.sim._tyrant_in = 0.0


func _cleared(press: Callable = _click) -> void:
	_alone()
	game.sim.god = true
	game.sim.t = game.sim.run_length
	var gold: int = game.save.gold
	for i in 200:
		if game.sim.way_open:
			break
		await physics_frame
	await _frames(3)
	_check(game.save.gold > gold and Save.new(SAVE).journey.phase == "path", "the reward and the way on are saved together")
	await _leave_by_gate(press)
	for i in 900:
		if game.ui.screen == "planet":
			break
		if game.ui.screen == "levelup":
			await _take(press)
		await physics_frame


## A level that is won stays open until the hero goes through the gate and says so.
func _leave_by_gate(press: Callable = _click) -> void:
	await _frames(20)
	_check(game.sim.way_open and not game.sim.ended and game.ui.screen in ["play", "levelup"], "nothing moves the hero on by itself", game.ui.screen)
	for i in 6:
		if game.ui.screen == "levelup":
			await _take(press)
		await _frames(4)
	game.sim.pos = game.sim.gate.pos
	game.sim.vel = Vector2.ZERO
	await _frames(4)
	if press == _click:
		await _tap(KEY_F)
	else:
		game.act("use")


func _start() -> void:
	DirAccess.remove_absolute(SAVE)
	game = (load("res://main.tscn") as PackedScene).instantiate()
	game.save_path = SAVE
	root.add_child(game)
	await _frames(20)


## --part=inputs, --part=touch, --part=layout, --part=words or --part=crowd runs one part of it; the crowd is timed, so run that half with nothing else going on.
func _run() -> void:
	var part := ""
	for a in OS.get_cmdline_user_args():
		part = a.get_slice("=", 1) if a.begins_with("--part=") else part
	if part in ["", "touch"]:
		await _touch()
	if part in ["", "layout"]:
		await _layout()
	if part == "" or part.begins_with("words"):  # words, or words0 to words3 for one window shape
		await _words(part.trim_prefix("words"))
	if part in ["", "inputs"]:
		await _inputs()
		await _old_save()
	if part in ["", "crowd"]:
		for kit: Array in [["glaive", "constellation", "singularity", "starfall", "warden"], ["tempest", "minefield", "cataclysm", "lattice", "eclipse"], ["citadel", "comet", "seal", "host", "pinwheel", "plague"]]:
			await _crowd(kit)
	if part == "":
		print("  sounds never triggered in this test: %s" % str(Sfx.NAMES.filter(func(n: String) -> bool: return not heard.has(n))))
	DirAccess.remove_absolute(SAVE)
	print("RESULT  passed=%d failed=%d" % [_passes, _fails])
	quit(0 if _fails == 0 else 1)


func _inputs() -> void:
	await _start()
	_on("title", "opens on the title")
	_check(game.ui.find("Continue") < 0 and game.ui.sel == 0 and game.ui.find("Play") == 0, "no Continue on a fresh save")
	await _tap(KEY_DOWN)
	await _tap(KEY_ENTER)
	_on("sanctum", "Sanctum by keys")
	await _tap(KEY_ESCAPE)
	_on("title", "Esc leaves the sanctum")
	await _click("Settings")
	_on("settings", "Settings by mouse")
	await _click("Sound")
	game.ui.sel = game.ui.find("music")
	await _tap(KEY_LEFT)
	_check(game.save.settings.music == 5, "music volume goes down")
	await _knobs()
	await _click("Picture")
	await _click("lighting:1")
	_check(game.save.settings.lighting == 1 and game.view._join != null, "a click on Lamps turns the light on")
	_check(game.view.visible and game.ui._glance.visible and game.ui._glance.material == game.view._join, "and the window shows it")
	await _click("lighting:0")
	_check(game.save.settings.lighting == 0 and game.view._join == null, "and off again")
	await _click("weather:0")
	_check(not game.view.weather, "weather can be left out")
	await _click("limit:0")
	_check(Engine.max_fps == 60, "frames can be limited")
	await _click("Undo changes")
	_check(game.view.weather and Engine.max_fps == 0 and game.save.settings.music == 6, "and all of it undone", str(game.save.settings))
	await _click("Sound")
	game.ui.sel = game.ui.find("music")
	await _tap(KEY_LEFT)
	await _click("Play")
	_check(game.ui.find("tier") < 0, "there is no difficulty to choose")
	await _click("aim:0")
	_check(not game.save.settings.aim, "weapons can be left to aim themselves")
	await _click("aim:1")
	_check(game.save.settings.aim, "or be aimed by hand again")
	await _click("shake:0")
	_check(not game.save.settings.shake and not game.view.shake_on, "screen shake toggles")
	await _click("Picture")
	await _click("display")
	_check(game.save.settings.display == 1 and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN, "the window goes borderless")
	await _frames(40)
	await _click("display")
	_check(game.save.settings.display == 2 and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN, "then full screen")
	await _frames(40)
	print("  window now ", root.size, " (the next click is made in it)")
	await _click("display")
	_check(game.save.settings.display == 0 and DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED, "and is a window again")
	await _frames(40)
	await _click("size")
	await _frames(20)
	_check(root.size == Save.SIZES[1], "a window takes the size chosen", str(root.size))
	game.set_setting("size", 0)
	await _frames(20)
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED)
	await _frames(20)
	await _click("fps")
	await _click("fps")
	await _frames(20)
	_check(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MAXIMIZED, "a maximized window stays so after a click", str(DisplayServer.window_get_mode()))
	for i in 3:
		await _click("display")
		await _frames(40)
	_check(DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED and root.size == Save.SIZES[0], "Window is a window, also after it was maximized", "%d %s" % [DisplayServer.window_get_mode(), root.size])
	for px: Vector2i in [Vector2i(1280, 720), Vector2i(1420, 860), Vector2i(1296, 759)]:  # all of them twice the size
		root.size = px
		await _frames(12)
		_check(Screen.size == Screen.measure(root.size), "the picture fills the window at %s" % root.size, str(Screen.size))
	root.size = Vector2i(1280, 720)
	await _frames(12)
	await _frames(20)
	await _tap(KEY_ESCAPE)
	_on("title", "Esc leaves settings")
	await _click("Records")
	_on("records", "Records button")
	for i in Ui.TABS.size():
		await _click(Ui.TABS[i])
		_check(game.ui.tab == i, "the %s tab opens" % Ui.TABS[i])
	await _click("Achievements")
	for i in UiRecords.pages(game.ui):
		await _click(">")
	_check(game.ui.page == 0 and UiRecords.pages(game.ui) == ceili(Data.ACHIEVEMENTS.size() / 16.0), "its pages turn and come round")
	await _tap(KEY_ESCAPE)
	_on("title", "Esc leaves records")

	# sixteen heroes, twelve of them still to be earned
	await _click("Play")
	_on("heroes", "Play asks for a hero")
	_check(Data.CHARACTERS.keys().all(func(id: String) -> bool: return game.ui.find(id) >= 0) and game.ui.looked == "wanderer", "sixteen heroes, the last one played looked at; no worlds to choose")
	await _tap(KEY_RIGHT)
	_check(game.save.hero == "aster" and game.ui.looked == "aster", "arrows choose a hero", game.save.hero)
	for i in 4:
		await _tap(KEY_RIGHT)
	_check(game.ui.looked == Data.CHARACTERS.keys()[5] and game.save.hero == "nyx", "a locked hero can be read about, not chosen", game.ui.looked)
	_check(not game.ui.buttons[game.ui.find("Begin")][2], "and cannot set out")
	await _tap(KEY_ENTER)
	_check(game.ui.screen == "heroes" and game.save.hero == "nyx", "not by Enter either")
	await _click("aster")
	_check(game.save.hero == "aster" and game.ui.screen == "heroes", "a click chooses a hero", game.save.hero)
	game.ui.hover(game.ui.origin() + game.ui.rect("brann").get_center())
	game.ui.hover(game.ui.origin() + game.ui.rect("Begin").get_center())
	_check(game.save.hero == "aster" and game.ui.looked == "aster", "passing over another hero on the way to Begin changes nothing")
	await _click("wanderer")
	_check(game.ui.find("Calm") < 0 and game.ui.find("Nightmare") < 0, "nor is there one here")
	await _begin()
	_check(game.world.stage_id == "ruins" and game.sim.chapter == 0 and game.sim.hero_id == "wanderer", "a journey begins on the first planet", game.world.stage_id)
	_check(game.sim.task.id == "steps" and game.sim.level_i == 0, "in its first level")
	await _cleared()
	_on("planet", "a level cleared leads back to the planet")
	_check(game.save.journey.phase == "path" and game.save.journey.done == [0] and game.save.trail(0, 0)[0] == 1 and game.ui.spot == 1, "the way is kept, and the next level is looked at")
	await _tap(KEY_RIGHT)
	_check(game.ui.spot == 3 and not game.ui.buttons[game.ui.find("Enter")][2], "arrows look along the road; what is closed cannot be entered", str(game.ui.spot))
	await _click("level1")
	await _tap(KEY_ESCAPE)
	await _click("Leave")
	_on("title", "the journey can be left on the path")
	await _click("Continue")
	_on("planet", "and is taken up there")
	await _click("level1")
	await create_timer(1.0).timeout
	_check(game.ui.screen == "play" and game.sim.level_i == 1 and game.sim.done == [0], "a second press on an open level goes in")
	var maps: Array = [str(game.world.zones)]
	for i in 2:
		game.start_run("ruins")
		maps.append(str(game.world.zones))
	_check(maps[0] != maps[1] or maps[1] != maps[2], "each journey has its own map")
	game.start_run("ruins", 1)  # a known map for what follows

	# dash and ultimate
	game.sim.god = true
	game.sim.events = []
	game.sim.enemies.clear()
	game.sim.face = 0.0
	var before: Vector2 = game.sim.pos
	await _tap(KEY_SPACE)
	await _frames(20)
	_check(game.sim.pos.distance_to(before) > 100.0, "Space dashes", "%.0f" % game.sim.pos.distance_to(before))
	game.sim.dash_cd = 0.0
	game.sim.dashes = 1
	before = game.sim.pos
	await _pad(JOY_BUTTON_RIGHT_SHOULDER)
	await _frames(20)
	_check(game.sim.pos.distance_to(before) > 100.0, "the right shoulder dashes")
	game.sim.reso = 100.0
	await _tap(KEY_Q)
	_check(game.sim.reso < 100.0, "Q uses the ultimate")
	game.sim.reso = 100.0
	await _pad(JOY_BUTTON_Y)
	_check(game.sim.reso < 100.0, "Y uses the ultimate")

	await _aiming()

	# eight directions
	var combos := [[[KEY_D], Vector2(1, 0)], [[KEY_D, KEY_S], Vector2(1, 1)], [[KEY_S], Vector2(0, 1)], [[KEY_A, KEY_S], Vector2(-1, 1)],
		[[KEY_A], Vector2(-1, 0)], [[KEY_A, KEY_W], Vector2(-1, -1)], [[KEY_W], Vector2(0, -1)], [[KEY_UP, KEY_RIGHT], Vector2(1, -1)]]
	game.sim.god = true
	game.sim.weapons = []
	for c: Array in combos:
		game.sim.enemies.clear()
		game.sim.pos = game.world.start
		for k: Key in c[0]:
			_key(k)
		await _frames(12)
		var moved: Vector2 = game.sim.pos - game.world.start
		var speed: float = game.sim.vel.length()
		for k: Key in c[0]:
			_key(k, false)
		await _frames(2)
		var want: Vector2 = (c[1] as Vector2).normalized()
		_check(moved.normalized().dot(want) > 0.99 and absf(speed - 215.0) < 1.0, "walks %s at full speed" % str(c[1]), "%.0f px/s" % speed)
		_check(View.row(game.sim.face) == View.row(want.angle()), "faces %s" % str(c[1]))
	# walls stop the Wanderer
	game.sim.pos = Vector2(80, 300)
	_key(KEY_A)
	await _frames(60)
	_key(KEY_A, false)
	_check(game.sim.pos.x >= 51.9, "the outer wall holds", "x %.1f" % game.sim.pos.x)
	var cam: Rect2 = game.sim.camera_rect()
	_check(cam.position.x >= 0.0 and cam.end.x <= game.world.size.x, "the camera stays inside the map")

	await _tap(KEY_ESCAPE)
	_on("pause", "Esc pauses")
	var t: float = game.sim.t
	await _frames(40)
	_check(game.sim.t == t, "time stands still while paused")
	var bare: Array = game.sim.weapons
	var arm := "arc"
	game.sim.weapons = [{"id": arm, "lvl": 3, "t": 9.0}]
	game.sim.passives = {"focus": 1}
	game.ui._build()
	var over: Rect2 = game.ui.rect("w:" + arm)
	_check(over.size.x > 100.0 and game.ui.rect("p:focus").size.x > 100.0, "the pause screen lists what is carried as things to point at")
	game.ui.hover(over.get_center() + game.ui.origin())
	_check(game.ui.buttons[game.ui.sel][3] == "w:" + arm, "pointing at a weapon opens its card")
	for i in 240:
		if not Proof.weapon(game.sim, arm).is_empty():
			break
		await process_frame
	_check(Proof.weapon(game.sim, arm).get("blow", 0.0) > 0.0, "and its numbers are found out while the card is open")
	game.ui.hover(Vector2(2, 2))
	_check(not game.ui.buttons[game.ui.sel][3].contains(":"), "pointing elsewhere closes it")
	game.ui.click(game.ui.rect("p:focus").get_center() + game.ui.origin())
	game.ui.hover(Vector2(2, 2))
	_check(game.ui.about == "p:focus", "a click keeps a card open")
	game.ui.click(Vector2(2, 2))
	_check(game.ui.about == "", "and a click elsewhere closes it")
	_check(game.sim.t == t, "none of it moves the fight on")
	game.sim.weapons = bare
	game.sim.passives = {}
	game.ui._build()
	await _click("Settings")
	_on("settings", "Settings from pause")
	await _tap(KEY_ESCAPE)
	_on("pause", "and back to pause")
	await _tap(KEY_P)
	_on("play", "P resumes")

	# the great map
	var stood: float = game.sim.t
	await _tap(KEY_TAB)
	_on("map", "Tab opens the map")
	stood = game.sim.t
	await _frames(20)
	_check(game.sim.t == stood, "the fight stands still under it")
	await _tap(KEY_TAB)
	_on("play", "Tab closes it")
	await _tap(KEY_N)
	await _tap(KEY_ESCAPE)
	_on("play", "N opens it too, Esc closes it")
	var corner: Vector2 = Minimap.rect(game.ui).get_center()
	_mouse(root.get_final_transform() * corner, MOUSE_BUTTON_LEFT, true)
	_mouse(root.get_final_transform() * corner, MOUSE_BUTTON_LEFT, false)
	await _frames(4)
	_on("map", "a click on the small map opens the great one")
	await _click("Close the map")
	_on("play", "and its button closes it")

	game.sim.xp = game.sim.need()
	await _frames(4)
	_on("levelup", "enough fragments opens the upgrade cards")
	var level: int = game.sim.level
	await _tap(KEY_1)
	_on("play", "key 1 picks a card")
	game.sim.xp = game.sim.need()
	await _frames(4)
	await _click("card2")
	_on("play", "a click picks a card")
	_check(game.sim.level == level + 1, "levels add up")
	game.sim.xp = game.sim.need()
	await _frames(4)
	await _tap(KEY_SPACE)
	_on("levelup", "Space, the dash key, never picks a card by accident")
	var rerolls: int = game.sim.rerolls
	await _tap(KEY_R)
	_check(game.sim.rerolls == rerolls - 1, "R rerolls")
	var gone: String = game.sim.choices[1].id
	await _tap(KEY_RIGHT)
	await _tap(KEY_X)
	_check(game.sim.banished.has(gone), "X banishes the highlighted card", gone)
	await _click("Reroll")
	_check(game.sim.rerolls == rerolls - 2, "the reroll button works by mouse")
	game.ui.sel = 0
	await _tap(KEY_DOWN)
	_check(game.ui.buttons[game.ui.sel][3] in ["Reroll", "Banish"], "down goes from the cards to the buttons under them", game.ui.buttons[game.ui.sel][3])
	await _tap(KEY_UP)
	await _tap(KEY_RIGHT)
	await _tap(KEY_ENTER)
	_on("play", "arrows and Enter pick a card")
	game.sim.open_chest()
	game.sim.chests_waiting = 0
	await _frames(4)
	if game.ui.screen != "levelup":
		game.ui.open("levelup")
	_check(game.sim.choice_kind == "chest", "a chest screen")
	await _click("card0")
	_on("play", "picking from a chest")

	# the merchant: rows with prices, and a way out
	game.sim.motes = 12
	game.sim.choice_kind = "merchant"
	game.sim.choices = game.sim._wares() + [{"type": "leave", "id": "leave"}]
	var dear: int = game.sim.choices.find_custom(func(c: Dictionary) -> bool: return c.get("price", 0) > 12)
	await _frames(4)
	_on("levelup", "a merchant's wares")
	if dear >= 0:
		await _click("card%d" % dear)
		_check(game.ui.screen == "levelup" and game.sim.motes == 12, "what costs too much stays on the cloth")
	await _tap(KEY_ESCAPE)
	_on("play", "Esc leaves the merchant")
	_check(game.sim.motes == 12, "and costs nothing")

	# gamepad
	await _pad(JOY_BUTTON_START)
	_on("pause", "Start pauses")
	await _pad(JOY_BUTTON_DPAD_DOWN)
	_check(game.ui.sel == 1, "d-pad moves the selection")
	await _pad(JOY_BUTTON_DPAD_UP)
	await _pad(JOY_BUTTON_A)
	_on("play", "A confirms")
	await _pad(JOY_BUTTON_BACK)
	_on("map", "Back opens the map")
	await _pad(JOY_BUTTON_B)
	_on("play", "B closes it")
	await _pad(JOY_BUTTON_START)
	await _pad(JOY_BUTTON_B)
	_on("play", "B backs out")
	game.sim.xp = game.sim.need()
	await _frames(30)
	game.ui.sel = 0
	for v: float in [0.9, 0.93, 0.91, 0.95]:
		await _tilt(JOY_AXIS_LEFT_X, v)
	_check(game.ui.sel == 1, "a held stick moves one card", "card %d" % game.ui.sel)
	await _tilt(JOY_AXIS_LEFT_X, 0.1)
	await _tilt(JOY_AXIS_LEFT_X, 0.9)
	_check(game.ui.sel == 2, "and again after letting go", "card %d" % game.ui.sel)
	await _tilt(JOY_AXIS_LEFT_X, 0.0)
	await _pad(JOY_BUTTON_A)
	_on("play", "A picks a card")

	await _tap(KEY_M)
	_check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "M mutes")
	await _tap(KEY_M)
	_check(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "M unmutes")

	# leaving, and taking the journey up again
	await _tap(KEY_ESCAPE)
	await _click("Leave for now")
	_on("title", "Leave returns to the title")
	_check(game.save.runs == 0 and not game.save.journey.is_empty(), "the journey waits, and is not counted as over")
	_check(game.ui.find("Continue") == 0, "Continue comes first")
	await _click("Play")
	await _click("Begin")
	_on("confirm", "a new journey asks before ending the one that waits")
	await _click("Keep waiting")
	_on("heroes", "and can be thought better of")
	await _tap(KEY_ESCAPE)
	await _click("Continue")
	_on("play", "Continue takes the journey up")
	await _tap(KEY_ESCAPE)
	await _click("End the journey")
	_on("confirm", "ending a journey asks first")
	await _click("Go on")
	_on("pause", "Go on goes back to the pause")
	await _click("End the journey")
	await _click("End it")
	_on("over", "ending it shows how it went")
	_check(game.save.runs == 1 and game.save.journey.is_empty(), "the journey is recorded, and nothing waits")
	await _click("Title")
	_check(game.ui.find("Continue") < 0, "so there is no Continue")
	game.save.gold = 100
	await _click("Sanctum")
	_on("sanctum", "Sanctum with progress")
	await _click("Body")
	await _click("hearty")
	_check(game.save.perks.hearty == 1 and game.save.gold == 70, "buying in the sanctum")
	var gold_before: int = game.save.gold
	await _click("Play")
	_on("heroes", "the sanctum leads to the heroes")
	await _begin()
	_check(game.sim.max_hp == game.sim.hero.hp + 10.0, "the upgrade applies to the run")
	game.sim.hp = 1.0
	game.sim.weapons = []  # unarmed, so the first crawlers reach him
	for i in 1200:
		if game.ui.screen == "over":
			break
		if not game.sim.choices.is_empty():
			game.sim.choices = []  # a level-up would hold the clock
			game.ui.open("play")
		await physics_frame
	_on("over", "dying shows the game-over screen")
	_check(game.save.runs == 2 and game.save.gold >= gold_before, "defeat is saved")
	await _click("Play again")
	_on("galaxy", "Play again")
	game.start_run("ruins", 1)

	# a boss falls: the passage, a gift, and the next world
	await _fell_boss()
	_on("passage", "felling a boss opens the way on")
	_check(game.save.runs == 2 and not game.save.journey.is_empty() and game.save.journey.phase == "space" and game.save.reached(1), "the journey goes on, and the next route is open", str(game.save.journey.get("phase")))
	_check(game.save.stages.ruins.wins == 1 and game.save.achieved.has("boss1"), "the boss counts at once")
	await _tap(KEY_SPACE)
	_on("passage", "Space takes no gift by accident")
	await _tap(KEY_ESCAPE)
	_on("confirm", "Esc offers to stop here")
	await _click("Leave")
	_check(game.ui.screen == "title" and game.save.journey.phase == "space", "the journey waits in space")
	await _click("Continue")
	_check(game.sim.phase == "space" and game.sim.leg == 1, "and is taken up there")
	while game.ui.screen == "levelup":
		await _take()
	_on("galaxy", "with the map of the galaxy")
	game.start_run("ruins", 1)
	await _fell_boss()
	game.sim.hp = 20.0
	game.sim.level = 9
	await _click("gift0")
	while game.ui.screen == "levelup":  # the gift was one more upgrade
		await _take()
	_on("galaxy", "a gift leads to the galaxy")
	_check(game.ui.spot == 1 and UiGalaxy.can_fly(game.ui, 1) and not UiGalaxy.can_fly(game.ui, 0) and not UiGalaxy.can_fly(game.ui, 2), "the next planet can be flown to, the freed one and the unknown cannot")
	await _click("planet2")
	_check(game.ui.spot == 2 and not game.ui.buttons[game.ui.find("Fly here")][2], "any planet can be looked at")
	await _click("planet1")
	await _down("the next planet")
	_check(game.sim.chapter == 1 and game.world.stage_id == "rime" and game.sim.level >= 9 and game.sim.hp < game.sim.max_hp * 0.8, "with the same hero, not made whole", "world %d, health %.0f of %.0f" % [game.sim.chapter, game.sim.hp, game.sim.max_hp])

	# the last world
	game.save.runs = 2
	game.sim.bosses_felled.assign(range(15).map(func(i: int) -> String: return Data.STAGES[i].boss))
	game.sim.leg = 15
	game.sim.enter(World.new("nadir", 1))
	game._arrive()
	var wins: int = game.save.wins
	var journeys: int = game.save.grand
	await _fell_boss()
	_on("victory", "the sixteenth boss ends the journey")
	_check(game.save.runs == 3 and game.save.grand == journeys + 1 and game.save.wins > wins and game.save.journey.is_empty(), "the victory is saved once, by the game itself")
	_check(not game.news.is_empty() or game.fresh.has("journey"), "with an achievement for it", str(game.fresh))
	await _click("Title")
	_on("title", "Title from victory")

	# a boss felled by the ultimate, which strikes between two steps
	game.start_run("ruins", 1)
	game.sim.god = true
	game.sim.weapons = []
	game.sim.spawn_boss()
	game.sim.boss_frozen = 0.0
	game.sim.boss_phase = 3
	game.sim.boss.hp = 1.0
	game.sim.boss.pos = game.sim.pos + Vector2(120, 0)
	game.sim.reso = 100.0
	var before_runs: int = game.save.runs
	var before_wins: int = game.save.wins
	var before_gold: int = game.save.gold
	await _tap(KEY_Q)
	for i in 600:
		if game.ui.screen == "passage":
			break
		await physics_frame
	_check(game.sim.won and game.save.runs == before_runs and game.save.wins == before_wins + 1 and game.save.gold > before_gold, "a boss felled by the ultimate counts once", "runs +%d, wins +%d" % [game.save.runs - before_runs, game.save.wins - before_wins])
	game.leave()
	await _click("Settings")
	await _tap(KEY_ESCAPE)
	_check(game.cosmos.visible and not game.view.visible, "the title has the stars behind it after a visit to Settings")

	# reload from disk
	wins = game.save.wins
	heard.merge(game.sfx.played)
	game.queue_free()
	await _frames(5)
	game = (load("res://main.tscn") as PackedScene).instantiate()
	game.save_path = SAVE
	root.add_child(game)
	await _frames(10)
	_check(game.save.wins == wins and wins >= 1 and game.save.perks.hearty == 1 and game.save.settings.music == 5, "progress and settings survive a restart")
	await _click("Settings")
	await _click("Play")
	await _click("Erase progress")
	_on("confirm", "Erase asks first")
	await _click("Keep them")
	_check(game.ui.screen == "settings" and game.save.has_progress(), "Keep them keeps them")
	await _click("Erase progress")
	await _click("Erase")
	_on("title", "Erase returns to the title")
	_check(game.save.perks.hearty == 0 and game.save.wins == 0 and game.save.settings.music == 5, "progress is erased, settings are not")
	heard.merge(game.sfx.played)


## Brings the boss at once and fells it with a single cut.
## The pointer in the window, the place in the world: through the same events the real mouse and pad send.
func _aiming() -> void:
	var s: Sim = game.sim
	s.god = true
	var was := s.weapons
	s.weapons = [{"id": "lance", "lvl": 1, "t": 0.0}]
	var home := root.size
	for px: Vector2i in [home, Vector2i(1024, 768), Vector2i(1500, 640)]:
		root.size = px
		await _frames(4)
		var worst := 0.0
		for off: Vector2 in [Vector2(120, 40), Vector2(-90, -70), Vector2(10, 100)]:
			var at: Vector2 = root.get_final_transform() * (game.view.hero_at() + off)
			_point(at)
			_key(KEY_D)
			await _frames(12)  # the camera moves on, the pointer stays where it is on the glass
			var want: Vector2 = game.view.under(root.get_final_transform().affine_inverse() * at)
			worst = maxf(worst, s.aim_at.distance_to(want))
			_check(s.manual and s.trigger and (s.aim_at - s.pos).normalized().dot((want - s.pos).normalized()) > 0.99, "%s: weapons shoot at the pointer with no button held" % px, "%s for %s" % [s.aim_at, want])
			_key(KEY_D, false)
		_check(worst < 12.0, "%s: no drift while the camera moves" % px, "%.1f units" % worst)
	root.size = home
	await _frames(4)
	var mid: Vector2 = root.get_final_transform() * (game.view.hero_at() + Vector2(100, 0))
	_point(mid)
	await _frames(2)
	game.pause()
	await _frames(20)
	game.resume()
	await _frames(3)
	_check(s.trigger, "after a pause the weapons go on by themselves")
	# the pad: automatic, until the right stick is pushed
	await _tilt(JOY_AXIS_RIGHT_X, 1.0)
	await _frames(3)
	_check(s.manual and s.trigger and (s.aim_at - s.pos).normalized().dot(Vector2.RIGHT) > 0.99, "the right stick aims and shoots", str(s.aim_at - s.pos))
	await _tilt(JOY_AXIS_RIGHT_X, 0.0)
	await _frames(3)
	_check(not s.manual, "and at rest the weapons aim themselves")
	for n in 3:  # the fight runs faster, what is not the fight does not
		game.set_setting("speed", n)
		await _frames(5)
		var from := s.t
		var steps := Engine.get_physics_frames()
		var since := Time.get_ticks_usec()
		while Time.get_ticks_usec() - since < 1000000:
			await process_frame
		var real := (Time.get_ticks_usec() - since) / 1000000.0
		_check(absf((s.t - from) / real - [1.0, 1.25, 1.5][n]) < 0.06, "speed %d: a second of play lasts as it should" % n, "%.3f" % ((s.t - from) / real))
		_check(absf((s.t - from) - (Engine.get_physics_frames() - steps) / 60.0) < 0.05, "and by steps of the same size")
		game.pause()
		await _frames(10)
		var held := s.t
		await _frames(20)
		_check(s.t == held, "and a pause stands still")
		game.resume()
		await _frames(2)
	await _tap(KEY_T)
	_check(game.save.settings.speed == 0, "T goes round to normal")
	var flew := false
	s.weapons = [{"id": "lance", "lvl": 1, "t": 0.0}]
	_point(mid)
	for i in 150:
		await _frames(1)
		flew = flew or not s.shots.is_empty()
	_check(flew, "with the hands off the buttons the lance goes on firing")
	for how: String in ["key", "pad", "click"]:  # a chest out of touching reach, opened by hand
		s.events = [{"kind": "cache", "pos": s.pos + Vector2(90, 0), "hold": 0.0, "state": "wait"}]
		await _frames(2)
		if how == "key":
			_key(KEY_F)
			_key(KEY_F, false)
		elif how == "pad":
			for down in [true, false]:
				var b := InputEventJoypadButton.new()
				b.button_index = JOY_BUTTON_A
				b.pressed = down
				Input.parse_input_event(b)
			Input.flush_buffered_events()
		else:
			_mouse(mid, MOUSE_BUTTON_LEFT, true)
			_mouse(mid, MOUSE_BUTTON_LEFT, false)
		await _frames(3)
		_check(s.events[0].state != "wait", "a chest opens with the %s" % how)
	s.events = []
	game.save.settings.aim = false
	_mouse(mid, MOUSE_BUTTON_LEFT, true)
	await _frames(3)
	_check(not s.manual, "Automatic leaves the mouse out of it")
	_mouse(mid, MOUSE_BUTTON_LEFT, false)
	game.save.settings.aim = true
	s.weapons = was
	s.god = false


func _fell_boss() -> void:
	_alone()
	game.sim.t = game.sim.run_length
	await _frames(5)
	_check(game.sim.boss != null, "the boss arrives on time")
	game.sim.god = true
	game.sim.boss_frozen = 0.0
	game.sim.boss_phase = 3
	game.sim.boss.hp = 1.0
	game.sim.boss.pos = game.sim.pos + Vector2(70, 0)
	game.sim.weapons = [{"id": "nova", "lvl": 5, "t": 0.2}]  # it needs no hand
	for i in 900:
		if game.ui.screen in ["passage", "victory"]:
			break
		if not game.sim.choices.is_empty() and not game.sim.won:
			game.sim.choices = []
			game.ui.open("play")
		await physics_frame


func _crowd(kit: Array) -> void:
	if is_instance_valid(game):
		game.queue_free()
		await _frames(5)
	DirAccess.remove_absolute(SAVE)
	await _start()
	var most := ""
	var count := -1
	for st: Dictionary in Data.STAGES:
		var plan := World.new(st.id, 1).plan
		var n := plan._slabs(plan.low).size() + plan._slabs(plan.high).size() + plan.pits.size()
		if n > count:
			count = n
			most = st.id
	game.save.hero = "nyx" if "tempest" in kit else "wanderer"  # the storm is the dearest ultimate
	game.start_run(most, 1)
	print("  timing the crowd on %s (%d solid rectangles)" % [most, count])
	var s: Sim = game.sim
	s.god = true
	s.t = 300.0
	s.weapons = kit.map(func(id: String) -> Dictionary: return {"id": id, "lvl": 1, "t": 0.3})
	var fill := func() -> void:
		while s.enemies.size() < 200:
			var p: Vector2 = s.world.push_out(s.pos + Vector2.from_angle(s.rng.randf() * TAU) * (80.0 + s.rng.randf() * 260.0), 24.0)
			var e := s.spawn_foe(["crawler", "crawler", "crawler", "spitter", "leaper", "pod", "enforcer", "diver"][s.rng.randi() % 8], p)
			e.hp = 1.0e9
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	fill.call()
	await _frames(120)
	var start := Time.get_ticks_usec()
	var drawn := Engine.get_frames_drawn()
	var worst := 0.0
	for i in 600:
		fill.call()
		s.storm_t = 1.0 if s.hero_id == "nyx" else 0.0
		if not s.choices.is_empty():
			s.choose(0)
			game.ui.open("play")
		await physics_frame
		worst = maxf(worst, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS))
	var seconds := (Time.get_ticks_usec() - start) / 1.0e6
	var fps := (Engine.get_frames_drawn() - drawn) / seconds
	print("PERF  200 enemies, %s: %.0f frames drawn per second, worst physics step %.1f ms, 600 steps took %.1f s (10.0 is real time)" % [", ".join(kit), fps, worst * 1000.0, seconds])
	_check(seconds < 11.0 and fps > 55.0, "holds 60 fps with a full crowd")
	heard.merge(game.sfx.played)


# ---- fingers ---------------------------------------------------------------------------------------------------------
## at is in the picture's own pixels, sent through the window like a real finger.
func _finger(n: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = n
	e.pressed = down
	e.position = root.get_final_transform() * at
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _slide(n: int, at: Vector2) -> void:
	var e := InputEventScreenDrag.new()
	e.index = n
	e.position = root.get_final_transform() * at
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func _poke(label: String) -> void:
	await _settle()
	var i: int = game.ui.find(label)
	if i < 0:
		_check(false, "there is a button called %s" % label, "on " + game.ui.screen)
		return
	var at: Vector2 = (game.ui.buttons[i][0] as Rect2).get_center()
	_finger(0, at, true)
	_finger(0, at, false)
	await _frames(2)


func _touch() -> void:
	await _start()
	_check(not game.ui is TouchUi, "a PC starts with the keyboard interface")
	_finger(0, Vector2(5, 5), true)
	_finger(0, Vector2(5, 5), false)
	await _frames(3)
	_check(game.ui is TouchUi and game.ui.screen == "title", "a tap brings up the touch interface, on the same screen")
	await _poke("Play")
	_on("heroes", "Play by touch")
	await _poke("brann")
	_check(game.save.hero == "brann" and game.ui.screen == "heroes", "a tap chooses a hero", game.save.hero)
	await _poke("brann")
	_on("heroes", "tapping the same hero again does not start by accident")
	await _poke("maren")
	_check(game.ui.looked == "maren" and game.save.hero == "brann", "a locked hero's page opens")
	await _poke("Begin")
	_on("heroes", "but they do not set out")
	await _poke("wanderer")
	await _poke("Back")
	_on("title", "Back")
	await _poke("Settings")
	_on("settings", "Settings")
	await _poke("Sound")
	await _poke("music+")
	_check(game.save.settings.music == 7, "the right arrow raises the music")
	await _poke("music-")
	_check(game.save.settings.music == 6, "the left arrow lowers it")
	await _poke("Picture")
	await _poke("preset:2")
	_check(game.save.preset() == 2 and game.view.lighting == 2 and game.view.picture.material != null, "the full preset turns the light on")
	await _poke("particles:1")
	_check(game.save.preset() == -1 and game.view.particles == 1, "one row changed makes it a preset of one's own")
	await _poke("preset:1")
	_check(game.save.preset() == 1 and game.view._join == null, "and from there the middle one, with nothing left of the light")
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _frames(2)
	_on("title", "Android's Back leaves Settings")
	await _poke("Records")
	await _poke("Creatures")
	for i in UiRecords.pages(game.ui):
		await _poke(">")
	_check(game.ui.page == 0 and game.ui.tab == 1, "the pages of the records turn and come round")
	game.back()
	await _poke("Play")
	await _poke("Begin")
	_on("galaxy", "Begin by touch")
	await _poke("planet0")
	_on("galaxy", "a tap on a planet only looks at it")
	await _down("by touch", _poke)
	await _cleared(_poke)
	_on("planet", "a level cleared by touch leads back to the planet")
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _frames(2)
	_on("confirm", "Back asks before leaving the journey")
	await _poke("Stay")
	game.start_run("ruins", 1)
	var s: Sim = game.sim
	s.god = true
	s.events = []
	s.weapons = []

	# two thumbs at once
	var from: Vector2 = s.pos
	var base := Vector2(120, 260)
	_finger(3, base, true)
	_slide(3, base + Vector2(60, 0))
	await _frames(20)
	_check(s.pos.x - from.x > 50.0 and absf(s.pos.y - from.y) < 2.0, "the stick walks", "%.0f" % (s.pos.x - from.x))
	_check(absf(s.vel.length() - s.hero.speed) < 1.0 or absf(s.vel.length() - 215.0) < 1.0, "at the same full speed as a key", "%.1f" % s.vel.length())
	from = s.pos
	_finger(7, game.touch.dash_at(), true)
	await _frames(20)
	_check(s.pos.x - from.x > 130.0, "the other thumb dashes while the first still walks", "%.0f" % (s.pos.x - from.x))
	_finger(7, game.touch.dash_at(), false)
	await _frames(3)
	_check(game.touch.move.x > 0.99, "lifting one thumb leaves the other alone")
	s.reso = 100.0
	_finger(7, game.touch.ult_at(), true)
	_finger(7, game.touch.ult_at(), false)
	await _frames(2)
	_check(s.reso < 100.0, "the ultimate button")

	# the swipe aims a dash away from the way the hero walks
	s.dashes = 1
	s.dash_cd = 0.0
	s.dash_t = 0.0
	_finger(8, Vector2(420, 200), true)
	_slide(8, Vector2(420, 160))
	await _frames(2)
	_check(s.dash_dir.dot(Vector2.UP) > 0.99, "a swipe on the right dashes that way", str(s.dash_dir))
	_finger(8, Vector2(420, 160), false)

	# cards that open under a thumb still on the stick
	s.dash_t = 0.0
	s.xp = s.need()
	await _frames(4)
	_on("levelup", "a level opens the cards")
	_check(game.touch.move == Vector2.ZERO, "and lets go of the stick")
	_finger(9, game.touch.dash_at(), true)  # a thumb still tapping where Dash was
	_finger(9, game.touch.dash_at(), false)
	await _frames(2)
	_on("levelup", "a stray tap at once takes nothing")
	await _poke("card2")
	_on("levelup", "touching a card only points at it")
	_check(game.ui.card == 2, "the third card is chosen")
	var gone: String = s.choices[2].id
	await _poke("Banish")
	_check(s.banished.has(gone), "Banish removes that card", gone)
	await _poke("card1")
	var want: Dictionary = s.choices[1].duplicate()
	await _poke("Take it")
	_on("play", "Take it takes")
	_check((want.type == "weapon" and not s.weapon(want.id).is_empty()) or (want.type == "passive" and s.passives.has(want.id)), "the card that was pointed at", want.id)
	_slide(3, base + Vector2(60, 0))
	await _frames(3)
	_check(game.touch.move == Vector2.ZERO, "the old thumb must land again to walk")
	_finger(3, base, false)

	_finger(1, game.touch.pause_box().get_center(), true)
	_finger(1, game.touch.pause_box().get_center(), false)
	await _frames(2)
	_on("pause", "the pause button")
	game.resume()
	await _frames(3)
	_finger(1, Minimap.rect(game.ui).get_center(), true)
	_finger(1, Minimap.rect(game.ui).get_center(), false)
	await _frames(3)
	_on("map", "a finger on the small map opens the great one")
	game.back()
	_on("play", "and the system's Back closes it")
	game.pause()
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _frames(2)
	_on("play", "Back resumes")
	game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	await _frames(2)
	_on("pause", "leaving the app pauses")
	await _frames(20)
	var at := UiInfo.place(game.ui, "w:" + game.sim.weapons[0].id).get_center()
	_finger(1, at, true)
	_finger(1, at, false)
	_check(game.ui.about == "w:" + game.sim.weapons[0].id, "a tap on a weapon opens its card")
	_check(["<", ">", "Close"].all(func(b: String) -> bool: return minf(game.ui.rect(b).size.x, game.ui.rect(b).size.y) >= 44.0), "with buttons a thumb can hit")
	await _frames(20)
	_finger(1, UiInfo.panel(game.ui).get_center(), true)
	_finger(1, UiInfo.panel(game.ui).get_center(), false)
	_check(game.ui.about == "" and game.ui.screen == "pause", "a tap elsewhere closes it and nothing else")
	game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	Screen.cutout = Rect2i(80, 0, root.size.x - 80, root.size.y)
	await create_timer(0.7).timeout
	var left := Screen.safe
	Screen.cutout = Rect2i(0, 0, root.size.x - 80, root.size.y)
	await create_timer(0.7).timeout
	_check(left.position.x > 20.0 and Screen.safe.position.x < 5.0 and Screen.safe.end.x < Screen.size.x - 20.0, "turning the phone round moves the safe side", "%s then %s" % [left, Screen.safe])
	Screen.cutout = Rect2i()
	await create_timer(0.7).timeout

	# from one world to the next with fingers only
	await _poke("Resume")
	await _fell_boss()
	_on("passage", "a boss felled opens the passage")
	await _poke("gift0")
	while game.ui.screen == "levelup":
		await _take(_poke)
	await _down("to the next planet by touch", _poke)
	_check(game.sim.chapter == 1 and game.sim.level_i == 0, "fingers alone lead from planet to planet")
	game.start_run("ruins", 1)
	s = game.sim
	await _tap(KEY_ESCAPE)
	_check(not game.ui is TouchUi, "a key brings the PC interface back, mid-run")
	game.ui.open("play")
	s.dashes = 1
	s.dash_cd = 0.0
	s.dash_t = 0.0
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_RIGHT
	click.pressed = true
	click.position = root.get_final_transform() * (game.view.hero_at() + Vector2(0, 90))
	Input.parse_input_event(click)
	Input.flush_buffered_events()
	await _frames(1)
	_check(s.dash_dir.dot(Vector2.DOWN) > 0.98, "right click dashes toward the pointer", str(s.dash_dir))
	game.queue_free()
	await _frames(5)


## Every screen on phones, tablets and monitors: nothing outside, nothing overlapping, nothing too small for a finger.
func _layout() -> void:
	await _start()
	game.save.gold = 500
	game.save.runs = 1
	game.start_run("ruins", 1)  # a journey that waits: the fullest title screen
	for q: Array in [[Vector2(1280, 720), 0], [Vector2(1600, 720), 70], [Vector2(2400, 1080), 110], [Vector2(2340, 1080), 90], [Vector2(2778, 1284), 140], [Vector2(2048, 1536), 0], [Vector2(1280, 800), 0], [Vector2(3440, 1440), 0], [Vector2(1366, 768), 0]]:
		var px: Vector2 = q[0]
		Screen.size = Screen.measure(px)
		var k := minf(px.x / Screen.size.x, px.y / Screen.size.y)
		Screen.safe = Rect2(Vector2(q[1] / k, 0), Screen.size - Vector2(q[1] / k, 0)).grow(-4.0)
		var used := (Screen.size * floorf(k + 0.001) if k >= 1.0 else px) / px
		var bad: Array = []
		for fingers: bool in [true, false]:
			game._new_ui(fingers)
			if game.sim == null:
				game.start_run("ruins", 1)
			var room := Screen.safe if fingers else Rect2(Vector2.ZERO, Screen.size)
			for name: String in ["title", "confirm", "heroes", "records", "sanctum", "settings", "levelup", "merchant", "altar", "artifact", "pause", "map", "passage", "crossing", "galaxy", "planet", "over", "victory"]:
				if name == "levelup":
					game.sim.choice_kind = "level"
					game.sim._draw_cards(false)
					game.sim.choices = game.sim._draw_cards(false)
				elif name in ["merchant", "altar", "artifact"]:
					game.sim.choice_kind = name
					var leave := {"type": "leave", "id": "leave"}
					game.sim.choices = game.sim._wares() + [leave] if name == "merchant" else ([{"type": "blood", "id": "blood"}, {"type": "curse", "id": "curse"}, leave] if name == "altar" else [{"type": "artifact", "id": "bell"}, {"type": "artifact", "id": "scale"}])
				elif name == "passage":
					game.sim.rest()
				elif name == "planet":
					game.sim.land(7)  # the one with the most levels
				game.way = {"to": 1, "levels": 5}
				game.ui.leaf = 2  # the fullest
				game.ui.open("levelup" if name in ["merchant", "altar", "artifact"] else name)
				var list: Array = game.ui.buttons.map(func(b: Array) -> Rect2: return Rect2(b[0].position + game.ui.origin(), b[0].size))
				for i in list.size():
					if not room.grow(0.5).encloses(list[i]):
						bad.append("%s %d outside" % [name, i])
					if fingers and minf(list[i].size.x, list[i].size.y) < 44.0:
						bad.append("%s %d small" % [name, i])
					for j in i:
						if list[i].intersects(list[j]):
							bad.append("%s %d on %d" % [name, i, j])
				game.sim.choices = []
		for at: Vector2 in [game.touch.dash_at(), game.touch.ult_at()]:
			if not Screen.safe.encloses(Rect2(at, Vector2.ZERO).grow(27.0)):
				bad.append("a thumb button is outside")
		if game.touch.dash_at().distance_to(game.touch.ult_at()) < 34.0 + 27.0 + 8.0:
			bad.append("thumb buttons touch")
		_check(bad.is_empty() and minf(used.x, used.y) > 0.74, "fits %s with a %d px notch" % [str(px), q[1]], "picture %s %s" % [str(Screen.size), str(bad.slice(0, 5))])
	Screen.fit(root)
	game.queue_free()
	await _frames(5)


## Draws what is open now and looks at everything written: nothing may run over its room, leave the screen, lie on other
## words or cross the edge of a button.
func _read(what: String) -> void:
	Kit.log = []
	game.ui.queue_redraw()
	game.touch.queue_redraw()
	await process_frame
	await process_frame
	var log: Array = Kit.log
	Kit.log = []
	var room := Screen.safe.grow(4.5) if game.ui.k == 2 else Rect2(Vector2.ZERO, Screen.size)
	var keys: Array = game.ui.buttons.map(func(b: Array) -> Rect2: return Rect2(b[0].position + game.ui.origin(), b[0].size))
	if game.ui.screen == "play" and game.ui.k == 2:
		keys.append(game.touch.pause_box().grow(-3.0))
		for q: Array in [[game.touch.dash_at(), 34.0], [game.touch.ult_at(), 27.0]]:
			keys.append(Rect2(q[0], Vector2.ZERO).grow(q[1]))
	var seen := {}
	for i in log.size():
		if log[i][1] == "marker" and keys.any(func(key: Rect2) -> bool: return key.intersects(log[i][0])):
			seen["a marker under a thumb"] = true
		if log[i][0] == null:
			seen["too long: " + log[i][1]] = true
			continue
		var r: Rect2 = log[i][0]
		_written += 1
		if not room.encloses(r):
			seen["outside: " + log[i][1]] = true
		for key: Rect2 in keys:
			if key.grow(-1.0).intersects(r) and not key.grow(1.0).encloses(r):
				seen["on the edge of a button: " + log[i][1]] = true
		for j in i:
			if log[j][0] != null and (log[j][0] as Rect2).grow(-0.6).intersects(r) and not (log[j][1] == log[i][1] and (log[j][0] as Rect2).is_equal_approx(r)):
				seen["%s | lies on | %s" % [log[i][1], log[j][1]]] = true
	if not seen.is_empty():
		_blots.append("%s %s: %s" % ["touch" if game.ui.k == 2 else "keys", what, str(seen.keys().slice(0, 4))])


## Whether arrows or a gamepad's stick lead to every button of the screen from the first one.
func _reach(what: String) -> void:
	var ui: Ui = game.ui
	var hero: String = game.save.hero
	var todo := [0]
	var been := {0: true}
	while not todo.is_empty():
		var from: int = todo.pop_back()
		for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			ui.sel = from
			ui.steer(way)
			if not been.has(ui.sel):
				been[ui.sel] = true
				todo.append(ui.sel)
	ui.sel = 0
	game.save.hero = hero
	if been.size() < ui.buttons.size():
		_blots.append("%s: arrows never reach %s" % [what, str(range(ui.buttons.size()).filter(func(i: int) -> bool: return not been.has(i)).map(func(i: int) -> String: return ui.buttons[i][3]))])


var _written := 0
var _blots: Array = []


func _words(only: String) -> void:
	await _start()
	var save: Save = game.save
	var sizes := [[Vector2(1280, 720), 0], [Vector2(1600, 720), 70], [Vector2(2048, 1536), 0], [Vector2(3440, 1440), 0]]
	for q: Array in sizes if only == "" else [sizes[only.to_int()]]:
		var px: Vector2 = q[0]
		for fingers: bool in [false, true]:
			Screen.size = Screen.measure(px)
			var k := minf(px.x / Screen.size.x, px.y / Screen.size.y)
			Screen.safe = Rect2(Vector2(q[1] / k, 0), Screen.size - Vector2(q[1] / k, 0)).grow(-4.0)
			var at := " at %s" % str(px)
			game._new_ui(fingers)
			save.gold = 98500
			save.journeys = 128
			save.runs = 9
			save.depth = 7
			save.was_damaged = true
			for full: bool in [false, true]:  # nothing found yet, and everything
				save.achieved.assign(Data.ACHIEVEMENTS.keys() if full else ["first"])
				for id: String in Data.FOES:
					save.bestiary[id] = 12345 if full else 0
				for id: String in Data.WEAPONS:
					if full and not save.seen.weapons.has(id):
						save.seen.weapons.append(id)
				for id: String in Data.ARTIFACTS:
					if full and not save.seen.artifacts.has(id):
						save.seen.artifacts.append(id)
				for id: String in save.perks:
					save.perks[id] = 5 if full and id in ["hearty", "sharp"] else 0
				save.stages = {}
				for st: Dictionary in Data.STAGES:
					if full:
						save.stages[st.id] = {"wins": 12, "best": 200}
				game.sim = null
				game.show_screen("title")
				await _read("title" + at)
				_reach("title")
				for id: String in Data.CHARACTERS:
					game.ui.open("heroes")
					game.ui.looked = id
					game.ui.rebuild()
					await _read("hero %s%s" % [id, at])
				_reach("heroes")
				for tab in 5:
					game.ui.open("records")
					game.ui._turn(tab, 0)
					for page in UiRecords.pages(game.ui):
						game.ui._turn(tab, page)
						await _read("records %d.%d%s" % [tab, page, at])
				_reach("records")
				game.ui.open("sanctum")
				await _read("sanctum" + at)
				_reach("sanctum")
				for leaf in 3:
					game.ui.leaf = leaf
					game.ui.open("settings")
					await _read("settings %d%s" % [leaf, at])
					_reach("settings")
				if not full:
					await _words_at_first(at)
			game.ask("Start a new journey?", "%s, level 34, waits in The Sealed Archive on Drowned Temple. A new journey ends that one." % "The Wanderer", "Start anew", "Keep it", func() -> void: pass)
			await _read("confirm" + at)
			_reach("confirm")
			await _words_in_run(at)
			await _words_in_levels(at)
	print("  %d pieces of text looked at" % _written)
	for line: String in _blots:
		print("  FAIL  ", line)
	_check(_blots.is_empty() and _written > 3000, "no words cut, covered or crossed on any screen, and every button within reach of a gamepad", str(_blots.size()))
	Kit.log = null
	Screen.fit(root)
	game.queue_free()
	await _frames(5)


## What someone sees who has never played: nothing known, nothing open.
func _words_at_first(at: String) -> void:
	game.save.depth = 0
	game.save.trails = {}
	game._begin(Sim.new(null, {}, 5, {}))
	game.sim.choices = []
	for i in 8:
		game.ui.spot = i
		game.ui.open("galaxy")
		await _read("first galaxy %d%s" % [i, at])
	game.sim.land(0)
	for i in Planets.levels(0).size():
		game.ui.spot = i
		game.ui.open("planet")
		await _read("first planet %d%s" % [i, at])
		game.way = {"level": i}
		game.ui.open("crossing")
		await _read("first door %d%s" % [i, at])
	game.sim = null
	game.save.depth = 7


## A level of every kind, as it is played: its goal, its lights, its warlord, and marks for things out of sight on every side.
func _words_in_levels(at: String) -> void:
	for spot: Array in [[0, 2], [3, 1], [5, 3], [4, 1], [7, 5], [6, 4], [4, 2], [5, 6]]:
		var s := Sim.new(null, {}, 5, {})
		s.leg = spot[0]
		s.land(spot[0])
		s.go(spot[1])
		game._begin(s)
		s.choices = []
		s.god = true
		game.news = []
		paused = true
		s.passives = {"bulwark": 3, "focus": 1}
		s.artifacts.assign(Data.ARTIFACTS.keys())
		s.derive()
		s.storm_t = 5.0
		s.banner = {}
		if s.task.kind == "lord":
			s._send_lord()
			for phase in 2:
				s.boss_phase = phase + 1
				s.banner = {"title": "%s is wounded" % s.brood.foes.lord.name, "sub": "It strikes faster now", "t": 1.0}
				await _read("warlord%s" % at)
			s.banner = {}
		game.ui.open("play")
		await _read("level of kind %s%s" % [s.task.kind, at])
		s.banner = {"title": "New out here", "sub": "Cards may now hold " + ", ".join(Deep.opened(spot[0])), "t": 1.0}
		await _read("what is new after %d%s" % [spot[0], at])
		s.banner = {}
		for way in 8:
			s.events.assign([{"kind": "star", "pos": s.pos + Vector2.from_angle(way * TAU / 8.0) * 900.0, "state": "on", "left": 30.0, "t": 0.0}])
			await _read("mark %d in %s%s" % [way, s.task.kind, at])
		s.events.clear()
		paused = false
		s.ended = true


func _words_in_run(at: String) -> void:
	game.start_run("ruins", 1)
	var s: Sim = game.sim
	var ui: Ui = game.ui
	s.god = true
	# every card there is, three at a time, with the fullest notes
	s.weapons = [{"id": "chain", "lvl": 1, "t": 9.0}, {"id": "mines", "lvl": 1, "t": 9.0}]
	var all: Array = []
	for id: String in Data.WEAPONS:
		if Data.WEAPONS[id].get("evolved", false):
			var from: Array = Data.EVOLUTIONS.filter(func(v: Dictionary) -> bool: return v.to == id)
			all.append({"type": "evolve", "id": id, "from": from[0].from, "lvl": 1})
			all.append({"type": "master", "id": id, "lvl": 12})
		else:
			for i in Data.WEAPONS[id].max:
				all.append({"type": "weapon", "id": id, "lvl": i + 1})
	for id: String in Data.PASSIVES:
		for i in Data.PASSIVES[id].max:
			all.append({"type": "passive", "id": id, "lvl": i + 1})
	for id: String in Data.BOONS:
		all.append({"type": "boon", "id": id, "lvl": 1})
	for id: String in Data.ARTIFACTS:
		all.append({"type": "artifact", "id": id})
	for id: String in Deep.AUGMENTS:
		all.append({"type": "augment", "id": id, "weapon": "chain", "lvl": 1})
		all.append({"type": "augment", "id": id, "weapon": "chain", "over": "slowhand", "lvl": 1})
	for id: String in ["breaker", "posts", "stampede", "debt"]:
		all.append({"type": "swap", "id": id, "over": "mines", "kind": "weapon", "lvl": 5})
	for i in ceili(all.size() / 3.0):
		s.choices = all.slice(i * 3, i * 3 + 3)
		s.choice_kind = "level"
		ui.open("levelup")
		await _read("cards %s%s" % [str(s.choices.map(func(c: Dictionary) -> String: return c.id)), at])
	_reach("cards")
	s.motes = 230
	for i in Data.ARTIFACTS.size():
		s.choices = [{"type": "artifact", "id": Data.ARTIFACTS.keys()[i], "price": 20}, {"type": "mend", "id": "mend", "price": 9}, {"type": "train", "id": "train", "price": 12}, {"type": "leave", "id": "leave"}]
		s.choice_kind = "merchant"
		ui.open("levelup")
		await _read("merchant" + at)
	_reach("merchant")
	s.choices = [{"type": "blood", "id": "blood"}, {"type": "curse", "id": "curse"}, {"type": "leave", "id": "leave"}]
	s.choice_kind = "altar"
	ui.open("levelup")
	await _read("altar" + at)
	# the fullest hands there can be
	s.weapons = ["constellation", "singularity", "starfall", "cataclysm", "minefield", "eclipse"].map(func(id: String) -> Dictionary: return {"id": id, "lvl": 1, "t": 9.0})
	for w: Dictionary in s.weapons:
		s.mastery[w.id] = 12
	s.choices = []
	s.passives = {}
	for id: String in Data.PASSIVES.keys().slice(0, Data.PASSIVE_SLOTS):
		s.passives[id] = Data.PASSIVES[id].max
	s.artifacts.assign(Data.ARTIFACTS.keys())
	s.derive()
	s.level = 88
	s.kills = 123456
	s.gold = 98765
	s.past = 5000.0
	s.damage_by = {"constellation": 9.0e5, "singularity": 8.0e5, "starfall": 7.0e5, "cataclysm": 6.0e5}
	for few in 2:
		if few:
			s.artifacts.assign(Data.ARTIFACTS.keys().slice(0, 3))
		ui.open("map")
		await _read("map" + at)
		ui.open("pause")
		await _read("pause%s" % at)
	_reach("pause")
	var held := [s.weapons, s.passives]
	for w: Dictionary in s.weapons:
		w.aug = ["brand", "slowhand"]
	await _read("pause with augments" + at)
	for id: String in Data.WEAPONS.keys() + Data.PASSIVES.keys():  # the card about each thing there is
		var arms := Data.WEAPONS.has(id)
		s.weapons = [{"id": id if arms else "arc", "lvl": 3, "t": 0.0, "aug": ["brand", "slowhand"]}]
		s.passives = {"focus" if arms else id: 5}
		if arms:
			Proof._same(s)
			Proof._known[id] = {"blow": 1234.0, "second": 12345.0, "blows": 12.5}
		ui.about = ("w:" if arms else "p:") + id
		ui._build()
		ui.buttons = ui.buttons.filter(func(b: Array) -> bool: return not b[3].contains(":"))  # those lie under the card
		await _read("card %s%s" % [id, at])
	ui.about = ""
	s.weapons = held[0]
	s.passives = held[1]
	for w: Dictionary in s.weapons:
		w.erase("aug")
	ui._build()
	for b: Dictionary in Data.BONDS.slice(0, 4):
		s.bonds[b.id] = true
	await _read("pause with bonds" + at)
	s.artifacts.assign(Data.ARTIFACTS.keys())
	game.fresh = Data.ACHIEVEMENTS.keys()
	s.bosses_felled.assign(range(7).map(func(i: int) -> String: return Data.STAGES[i].boss))
	for i in Data.STAGES.size():
		s.land(i, i % 2 == 0)
		s.done = [0]
		for level in Planets.levels(i).size():
			ui.spot = level
			ui.open("planet")
			await _read("planet %d.%d%s" % [i, level, at])
			if Planets.levels(i)[level].get("optional", false):  # on a freed planet any of its minibosses may wait there
				var was := [game.sim.run_seed, game.sim.omen]
				game.sim.omen = "swarm" if Planets.OMENS.has("swarm") else Planets.OMENS.keys()[-1]
				for luck in 8:
					game.sim.run_seed = luck
					ui.queue_redraw()
					await _read("planet %d.%d, luck %d%s" % [i, level, luck, at])
				game.sim.run_seed = was[0]
				game.sim.omen = was[1]
			if level % 3 == 0 or Planets.levels(i)[level].kind == "boss":
				game.way = {"level": level}
				ui.open("crossing")
				await _read("door %d.%d%s" % [i, level, at])
		_reach("planet")
		ui.spot = i
		ui.open("galaxy")
		await _read("galaxy %d%s" % [i, at])
		game.way = {"to": mini(7, i + 1), "levels": 6}
		ui.open("crossing")
		await _read("flight %d%s" % [i, at])
		s.boss_id = Data.STAGES[i].boss
		s.rest()
		ui.open("passage")
		await _read("passage %d%s" % [i, at])
		s.choices = []
		game.fresh = [["boss3", "reaper", "slayer"], ["first"], [], Data.ACHIEVEMENTS.keys()][i % 4]
		ui.open("over")
		await _read("over %d%s" % [i, at])
	_reach("over")
	# and the fight, with everything on it that can be there at once
	game.start_run("city", 2)
	s = game.sim
	s.god = true
	s.weapons = [{"id": "starfall", "lvl": 1, "t": 9.0}, {"id": "arc", "lvl": 5, "t": 9.0}, {"id": "mines", "lvl": 4, "t": 9.0}, {"id": "nova", "lvl": 5, "t": 9.0}, {"id": "comet", "lvl": 1, "t": 9.0}, {"id": "chain", "lvl": 5, "t": 9.0}]
	s.mastery = {"starfall": 12}
	s.passives = {"focus": 3, "surge": 3, "stride": 2, "bulwark": 3, "hunger": 1, "echo": 2}
	s.artifacts.assign(Data.ARTIFACTS.keys())
	s.derive()
	s.hp = s.max_hp * 0.2
	s.kills = 123456
	s.motes = 230
	s.level = 88
	s.reso = 100.0
	for left: String in ["overdrive_t", "freeze_t", "storm_t", "bastion_t"]:
		s.set(left, 4.0)
	paused = true
	for banner: Array in [["Champions felled", "Leaves burning ground where it runs. Heals unless you finish it. Poison stops that."], ["A stray from Drowned Temple", "It is worth more than it is dangerous. It is dangerous"]]:
		for boss: bool in [false, true]:
			if boss and s.boss == null:
				s.spawn_boss()
			s.banner = {"title": banner[0], "sub": banner[1], "t": 1.5}
			game.news = [{"title": "Quiet Fields", "line": "Fell 20000 foes in all", "t": 1.0}]
			ui.open("play")
			await _read("fight%s%s" % [" with a tyrant" if boss else "", at])
	for id: String in Data.POWERS:
		s.banner = {"title": Data.POWERS[id].name, "sub": Data.POWERS[id].line, "t": 1.0, "small": true}
		await _read("power %s%s" % [id, at])
	paused = false
	s.ended = true


func _old_save() -> void:  # a version 1 save, loaded by the game itself
	game.queue_free()
	await _frames(5)
	var old := FileAccess.open(SAVE, FileAccess.WRITE)
	old.store_string('{"gold": 210, "wins": 2, "best": 480, "runs": 5, "perks": {"hearty": 2}, "settings": {"music": 4}}')
	old.close()
	game = (load("res://main.tscn") as PackedScene).instantiate()
	game.save_path = SAVE
	root.add_child(game)
	await _frames(10)
	_check(game.save.gold == 210 and game.save.wins == 2 and game.save.perks.hearty == 2 and game.ui.find("Play") == 0, "a version 1 save keeps its progress in the game")
