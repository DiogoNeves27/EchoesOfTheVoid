extends Node
## Owns the screens, the save and the current run; everything else reads from here.

const BEAT := 1.0 / 60.0  # seconds of the fight in one step
const BAR := 32  # what a title bar takes, about
const KEYS := {"move_left": [KEY_A, KEY_LEFT], "move_right": [KEY_D, KEY_RIGHT], "move_up": [KEY_W, KEY_UP], "move_down": [KEY_S, KEY_DOWN]}
const PADS := {"move_left": [JOY_AXIS_LEFT_X, -1.0, JOY_BUTTON_DPAD_LEFT], "move_right": [JOY_AXIS_LEFT_X, 1.0, JOY_BUTTON_DPAD_RIGHT],
	"move_up": [JOY_AXIS_LEFT_Y, -1.0, JOY_BUTTON_DPAD_UP], "move_down": [JOY_AXIS_LEFT_Y, 1.0, JOY_BUTTON_DPAD_DOWN]}

var save_path := "user://save.json"  # tools point this elsewhere before the node enters the tree
var save: Save
var world: World
var sim: Sim
var view: View
var ui: Ui
var touch: Touch
var mobile := OS.has_feature("mobile")
var by_touch := false  # which interface is up: fingers, or keys, mouse and gamepad
var stage: SubViewport  # what the world is drawn on
var cosmos: Cosmos  # what lies behind the menus
var _picture: Sprite2D
var _layer: CanvasLayer
var _clear := Rect2i()
var sfx: Sfx
var _back_to := "title"  # where Settings returns to
var _kept := {}  # the settings as they were when it was opened
var _muted := false
var _shown := [0, 0]  # the kind of window and its size as last asked for: until they change, the window is the player's to drag and maximise
var _drift := 0.0  # how far the mouse has gone since a pad was used
var _fitted := Vector2i.ZERO  # the window the picture was last measured for
var _last_boss := false
var _booked := false  # this run is already in the save
var _won := false  # and so is the win, while the hero is still in the level
var fresh: Array = []  # achievements this journey has earned
var news: Array = []  # of these, what the HUD has still to show: {title, line, t}
var asked := {"title": "", "line": "", "no": "Back", "yes": "Yes", "fn": Callable(), "back": "title"}  # what the confirm screen is about
var way := {}  # where the crossing screen leads: {to, levels} between planets, {level} on one
var _levels_done := 0  # on the planet left last
var pointer := Vector2.ZERO  # the mouse, in the picture's own pixels
var _padded := false  # a pad was used last, not the mouse
var _crossed := false
var _stick := {}  # axis -> which way it is held, so a tilted stick counts once


func _ready() -> void:
	_bind()
	get_tree().quit_on_go_back = false  # Android's Back button steps back instead
	if mobile:
		Engine.max_physics_steps_per_frame = 3  # a slow phone slows down; it does not fall further behind
	Screen.fit(get_window())
	var turned := Timer.new()  # a phone turned end for end keeps its size, but its notch changes sides
	turned.timeout.connect(func() -> void:
		if _clear != Screen.clear_area():
			_fit())
	add_child(turned)
	turned.start(0.5)
	save = Save.new(save_path)
	world = World.new(Data.STAGES[randi() % Data.STAGES.size()].id, randi())
	sfx = Sfx.new()
	add_child(sfx)
	stage = SubViewport.new()  # the world is drawn on its own small picture; the interface over it is as fine as the screen
	stage.disable_3d = true
	stage.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	stage.snap_2d_transforms_to_pixel = true
	stage.oversampling = false
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(stage)
	_picture = Sprite2D.new()
	_picture.centered = false
	_picture.texture = stage.get_texture()
	add_child(_picture)
	stage.size = Vector2i(Screen.size)
	view = ViewLight.new()
	view.picture = _picture
	view.world = world
	stage.add_child(view)
	cosmos = Cosmos.new()
	stage.add_child(cosmos)
	_layer = CanvasLayer.new()
	add_child(_layer)
	touch = Touch.new()
	touch.game = self
	_layer.add_child(touch)
	_new_ui(mobile)
	_apply_settings()
	show_screen("title")


func _new_ui(fingers: bool) -> void:
	by_touch = fingers
	touch.visible = fingers
	touch.release()
	var old := ui
	ui = TouchUi.new() if fingers else Ui.new()
	ui.game = self
	_layer.add_child(ui)
	if old != null:
		ui.open(old.screen)
		old.queue_free()


## Whoever is played with last decides: a tap brings the touch interface up on a PC too, a key or the mouse puts it away.
func _played_with(fingers: bool) -> void:
	if by_touch != fingers and not mobile:
		_new_ui(fingers)


## Not in size_changed: that comes while the engine is still placing the picture, and it would then put it back where the old shape had it, away from the mouse.
func _process(_dt: float) -> void:
	_cross()
	if get_window().size != _fitted:
		_fit()


func _fit() -> void:
	_fitted = get_window().size
	_clear = Screen.clear_area()
	Screen.fit(get_window())
	if DisplayServer.get_name() != "headless":  # it aims from the start, and after a change of window, before it has moved
		pointer = get_window().get_final_transform().affine_inverse() * Vector2(DisplayServer.mouse_get_position() - DisplayServer.window_get_position())
	stage.size = Vector2i(Screen.size)
	touch.release()
	ui.rebuild()


func _bind() -> void:
	for action: String in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action, 0.35)
		for code: Key in KEYS[action]:
			var k := InputEventKey.new()
			k.physical_keycode = code
			InputMap.action_add_event(action, k)
		var m := InputEventJoypadMotion.new()
		m.axis = PADS[action][0]
		m.axis_value = PADS[action][1]
		InputMap.action_add_event(action, m)
		var b := InputEventJoypadButton.new()
		b.button_index = PADS[action][2]
		InputMap.action_add_event(action, b)


func _apply_settings() -> void:
	sfx.set_levels(0 if _muted else save.settings.music, 0 if _muted else save.settings.sfx)
	view.shake_on = save.settings.shake
	for key: String in ["lighting", "shadows", "particles", "weather", "after"]:
		view.set(key, save.settings[key])
	view.tune()
	Engine.physics_ticks_per_second = Save.PACES[save.settings.speed]
	Engine.max_fps = [60, 120, 144, 0][save.settings.limit]
	if DisplayServer.get_name() != "headless" and not mobile:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if save.settings.vsync else DisplayServer.VSYNC_DISABLED)
		_show_window()


func _show_window() -> void:
	var want := [save.settings.display, save.settings.size]
	if want == _shown:
		return
	_shown = want
	DisplayServer.window_set_mode([DisplayServer.WINDOW_MODE_WINDOWED, DisplayServer.WINDOW_MODE_FULLSCREEN, DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN][want[0]])
	if want[0] == 0:
		var room := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
		var px: Vector2i = Save.SIZES[want[1]] if window_fits(want[1]) else Save.SIZES[0]
		DisplayServer.window_set_size(px)
		DisplayServer.window_set_position((room.position + (room.size - px) / 2).max(room.position + Vector2i(0, BAR)))


## Whether a window of this size, with its title bar, has room on the screen it is on.
func window_fits(i: int) -> bool:
	var room := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen()).size
	return Save.SIZES[i].x <= room.x and Save.SIZES[i].y + BAR <= room.y


func show_screen(name: String) -> void:
	if name == "settings":
		_back_to = ui.screen
		_kept = save.settings.duplicate()
	if name in ["title", "sanctum", "heroes"] and sim != null:
		sim = null
		view.reset(null)
	if name in ["title", "heroes"] or (name in ["sanctum", "records"] and sim == null):
		view.demo = true
		sfx.music("music_menu")
	ui.open(name)


# ---- what the buttons do ---------------------------------------------------------------------------------------------
func pick_hero(id: String) -> void:
	if not save.unlocked(id):
		sfx.play("deny")
		return
	save.hero = id
	sfx.play("move")
	ui.rebuild()


## Puts a question on the screen before anything that cannot be undone.
func ask(title: String, line: String, no: String, yes: String, fn: Callable) -> void:
	sfx.play("confirm")
	asked = {"title": title, "line": line, "no": no, "yes": yes, "fn": fn, "back": ui.screen}
	ui.open("confirm")


func asked_no() -> void:
	sfx.play("back")
	ui.open(asked.back)


func asked_yes() -> void:
	asked.fn.call()


## Sets out, unless that would lose a journey that is still waiting.
func begin() -> void:
	if not save.unlocked(save.hero):
		save.hero = "wanderer"
	if save.journey.is_empty():
		start_run()
	else:
		ask("Start a new journey?", "%s waits in %s at level %d. A new journey ends that one." % [Data.CHARACTERS[save.journey.hero].name, whereabouts(), save.journey.level], "Keep waiting", "Start anew", start_run)


## Where the waiting journey stands.
func whereabouts() -> String:
	return "deep space" if save.journey.get("phase", "path") == "space" else Data.STAGES[save.journey.chapter].name


## A journey through the galaxy, begun in space. One seed draws every map and everything that lives there.
## id and place: tools may start on a planet of their own, played in a single piece.
func start_run(id: String = "", place: int = -1) -> void:
	sfx.play("confirm")
	var seed_value := randi()
	var there: World = null if id == "" else World.new(id, Sim.place_of(seed_value, 0) if place < 0 else place)
	_begin(Sim.new(there, Legacy.gifts(save), seed_value, {"hero": save.hero}))


func resume_journey() -> void:
	if not save.journey.is_empty():
		sfx.play("confirm")
		_begin(Checkpoint.restore(save.journey, Legacy.gifts(save)))


func _begin(the_sim: Sim) -> void:
	sim = the_sim
	fresh = []
	news = []
	if sim.phase == "level":
		_arrive()
	else:
		_station()


func _arrive() -> void:
	world = sim.world
	Proof.ready()
	_last_boss = false
	_booked = false
	_won = false
	_earn(save.mark(sim))
	view.reset(sim)
	sfx.music(sim.stage.music)
	ui.open("play")


## Between levels: what is owed is handed out first, then the map, or the road through the planet.
func _station() -> void:
	view.demo = true
	if sim.settle():
		_earn(save.mark(sim))
		ui.open("levelup")
		return
	_earn(save.mark(sim))
	sfx.music("music_menu")
	if sim.phase == "space":
		ui.spot = range(Data.STAGES.size()).filter(func(i: int) -> bool: return save.reached(i) and not sim.silenced(i))[-1]
		if sim.bosses_felled.is_empty() and save.freed(0):
			ui.spot = 0
		ui.open("galaxy")
	else:
		ui.spot = Planets.open(sim.chapter, sim.done)[-1]
		ui.open("planet")


## Shows something on the crossing screen, and goes on when it has been seen. False if the player has left meanwhile.
func _pass(to: Dictionary, seconds: float) -> bool:
	way = to
	var who := sim
	ui.open("crossing")
	sfx.play("cross")
	await get_tree().create_timer(seconds).timeout
	return sim != null and sim == who and ui.screen == "crossing"


func look_at_planet(i: int) -> void:
	if ui.spot == i and not by_touch and UiGalaxy.can_fly(ui, i):
		fly()
		return
	ui.look(i)


func look_at_level(i: int) -> void:
	if ui.spot == i and not by_touch and Planets.open(sim.chapter, sim.done).has(i):
		enter_level()
		return
	ui.look(i)


## Off to the planet looked at.
func fly() -> void:
	var to := ui.spot
	if await _pass({"to": to, "levels": _levels_done}, 2.6):
		sim.land(to, save.freed(to))
		_station()


## Down into the level looked at. It is drawn up behind its name.
func enter_level() -> void:
	var to := ui.spot
	if await _pass({"level": to}, 0.7):
		sim.go(to)
		_arrive()


func sleep_over() -> void:
	sfx.play("buy" if sim.sleep_over() else "deny")
	_earn(save.mark(sim))
	ui.rebuild()


## Back to the title with the journey kept as it was at the last stop.
func leave() -> void:
	if sim.way_open:
		sim.walk_on()
		_finish()
	sim = null
	view.reset(null)
	show_screen("title")


func erase() -> void:
	ask("Erase all progress?", "Relics, permanent upgrades, heroes, records and any waiting journey will be gone.", "Keep them", "Erase", func() -> void:
		save.reset_progress()
		show_screen("title"))


func end_journey() -> void:
	ask("End the journey here?", "What you have earned is kept, but this journey cannot be taken up again.", "Go on", "End it", abandon)


func buy(id: String) -> void:
	if save.buy(id):
		sfx.play("buy")
		ui.rebuild()


## A dash or the ultimate, from whatever was pressed. toward aims the dash; without it the hero dashes the way they walk.
func act(what: String, toward: Vector2 = Vector2.ZERO) -> void:
	if ui.screen != "play" or sim == null:
		return
	var before := sim.sounds.size()
	if what == "dash":
		sim.dash(toward)
	elif what in ["use", "click"]:
		sim.use(what == "click")
	else:
		sim.unleash()
	for i in range(before, sim.sounds.size()):  # the next step clears the list, so play these now
		sfx.play(sim.sounds[i])


## The volumes go a step round, the switches change over.
func change_setting(key: String, step: int) -> void:
	var n: int = 11 if key in Ui.VOLUMES else UiSettings.choices(key).size()
	var to := wrapi(int(save.settings[key]) + step, 0, n)
	while key == "size" and to != 0 and not window_fits(to):
		to = wrapi(to + step, 0, n)
	set_setting(key, to)


## to: which of the choices in UiSettings, or how loud.
func set_setting(key: String, to: int) -> void:
	if key == "preset":
		save.settings.merge(Save.PRESETS[to], true)
	else:
		save.settings[key] = to == 1 if save.settings[key] is bool else to
	_use_settings()
	sfx.play("confirm")


func settings_changed() -> bool:
	return save.settings != _kept


func undo_settings() -> void:
	save.settings = _kept.duplicate()
	_use_settings()
	sfx.play("back")


func _use_settings() -> void:
	_muted = false
	_apply_settings()
	save.write()
	ui.rebuild()


func leave_settings() -> void:
	sfx.play("back")
	ui.open(_back_to)


func resume() -> void:
	sfx.play("back")
	ui.open("play")


## The great map, over a fight that stands still. The same key closes it.
func chart() -> void:
	if ui.screen == "map":
		resume()
	elif ui.screen == "play" and not sim.ended:
		sfx.play("map")
		ui.open("map")


func pause() -> void:
	if ui.screen == "play" and not sim.ended:
		sfx.play("confirm")
		_keep()
		ui.open("pause")


## After the win, what has been picked up since goes into the save as well.
func _keep() -> void:
	if sim != null and sim.way_open and not sim.ended:
		_earn(save.mark(sim))


func abandon() -> void:
	sim.end_run(false)
	_finish()
	sfx.music("music_menu")
	ui.open("over")


func choose(i: int) -> void:
	var before := sim.sounds.size()
	sim.choose(i)
	if sim.sounds.size() == before:
		sfx.play("pick")
	for k in range(before, sim.sounds.size()):  # the next step clears the list
		sfx.play(sim.sounds[k])
	if not sim.choices.is_empty():
		ui.open("levelup")
	elif sim.phase != "level":
		_station()
	else:
		ui.open("play")


func reroll() -> void:
	if sim.can_reroll():
		sim.reroll()
		sfx.play("confirm")
		ui.open("levelup")
	else:
		sfx.play("deny")


func banish() -> void:
	if sim.banish(ui.card):
		sfx.play("back")
		ui.open("levelup")
	else:
		sfx.play("deny")


func quit_game() -> void:
	get_tree().quit()


func _finish() -> void:
	if _booked:
		return
	_booked = true
	_earn(save.record_rest(sim) if sim.way_open and sim.won else save.record_world(sim))
	if sim.won and not sim.journey_won():  # the way on is saved with the reward, so closing the game now cannot pay twice
		_levels_done = sim.done.size() + 1
		if sim.planet_won():
			sim.rest()
		else:
			sim.camp()
		_earn(save.mark(sim))


func _earn(earned: Array) -> void:
	fresh.append_array(earned)
	for id: String in earned:
		news.append({"title": Data.ACHIEVEMENTS[id].name, "line": Data.ACHIEVEMENTS[id].desc, "t": 0.0})
		for hero: String in Data.CHARACTERS:
			if Data.CHARACTERS[hero].get("unlock", "") == id:
				news.append({"title": "%s joins you" % Data.CHARACTERS[hero].name, "line": "Choose the %s for your next journey" % Data.CHARACTERS[hero].title, "t": 0.0, "hero": hero})
	for n: Dictionary in save.notices:
		news.append(n.merged({"t": 0.0}))
	if not save.notices.is_empty():
		sfx.play("crest")
	elif not earned.is_empty():
		sfx.play("achieve")
	save.notices.clear()


# ---- the loop --------------------------------------------------------------------------------------------------------
## The rules always go by steps of the same size; a faster game takes more of them in a second. dt is real time, for what is not the fight.
func _physics_process(dt: float) -> void:
	if sim != null and ui.screen == "play":
		_aim()
		sim.step(BEAT, _move())
		for s: String in sim.sounds:
			sfx.play(s)
		if (sim.boss != null or sim.lord_fights()) and not _last_boss:
			_last_boss = true
			sfx.music("music_boss")
		if sim.way_open and not _won:  # won, paid and saved, whatever happens to the hero or the game from here on
			_won = true
			sfx.play("boss_down" if sim.planet_won() else "chest")
			sfx.music(sim.stage.music)
			_earn(save.record_world(sim))
			_earn(save.mark(sim))
		if sim.ended and not _booked:  # the ultimate can end a run between two steps
			if sim.won and not sim.way_open:
				sfx.play("journey" if sim.journey_won() else "boss_down" if sim.planet_won() else "chest")
			_finish()
		if sim.ended and view.end_t > (0.7 if _won else 1.4 if not sim.won else 3.2 if sim.planet_won() else 1.6):
			sfx.music("music_menu")
			if sim.phase == "path":
				_station()
			elif sim.phase == "space":
				ui.open("passage")
			else:
				ui.open("victory" if sim.won else "over")
		elif not sim.ended and not sim.choices.is_empty():
			ui.open("levelup")
	if not news.is_empty() and ui.screen == "play":
		news[0].t += dt
		if news[0].t > 4.0:
			news.pop_front()
	view.update(0.0 if ui.screen in ["pause", "levelup", "map"] or (ui.screen == "confirm" and sim != null) or (ui.screen == "settings" and _back_to == "pause") else BEAT if ui.screen == "play" else dt)


## Mouse: the weapons fire at the pointer by themselves, wherever it is and whichever way the hero walks. Pad: where the right stick points, while it is pushed.
## Fingers, a pad whose right stick rests, and the "Automatic" setting leave the aiming to the weapons.
func _aim() -> void:
	sim.manual = false
	sim.trigger = false
	if by_touch or not save.settings.aim:
		return
	var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if stick.length() > 0.4:
		_padded = true
		sim.manual = true
		sim.trigger = true
		sim.aim_at = sim.pos + stick * 330.0
	elif not _padded:
		sim.manual = true
		sim.trigger = true
		sim.aim_at = view.under(pointer)


## A small cross instead of the arrow while the mouse aims. The system draws it, so it is never late.
func _cross() -> void:
	var on: bool = ui.screen == "play" and sim != null and not by_touch and not _padded and save.settings.aim
	if on == _crossed or DisplayServer.get_name() == "headless":
		return
	_crossed = on
	if not on:
		Input.set_custom_mouse_cursor(null)
		return
	var img := Image.create_empty(33, 33, false, Image.FORMAT_RGBA8)
	for edge: Array in [[1, Color(0.02, 0.04, 0.08, 0.8)], [0, Color("9ff4ff")]]:
		for q: Rect2i in [Rect2i(16, 3, 1, 8), Rect2i(16, 22, 1, 8), Rect2i(3, 16, 8, 1), Rect2i(22, 16, 8, 1), Rect2i(16, 16, 1, 1)]:
			img.fill_rect(q.grow(edge[0]), edge[1])
	Input.set_custom_mouse_cursor(ImageTexture.create_from_image(img), Input.CURSOR_ARROW, Vector2(16, 16))


func _move() -> Vector2:
	var keys := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	return keys if keys != Vector2.ZERO else touch.move


## One step back, whatever that is on this screen.
func back(from_p: bool = false) -> void:
	match ui.screen:
		"play":
			pause()
		"pause", "map":
			resume()
		"settings":
			leave_settings()
		"confirm":
			asked_no()
		"passage":
			ask("Stop here for now?", "The journey waits in space, with a chest in place of the gift.", "Stay", "Leave", leave)
		"galaxy", "planet":
			ask("Stop here for now?", "The journey waits just where it is.", "Stay", "Leave", leave)
		"levelup":
			if UiCards.as_rows(sim):  # a merchant or an altar can simply be left
				choose(sim.choices.size() - 1)
		"sanctum", "over", "victory", "heroes", "records":
			if not from_p:
				sfx.play("back")
				show_screen("title")


func _finger(event: InputEvent) -> void:
	_played_with(true)
	touch.visible = true
	if event is InputEventScreenDrag:
		touch.drag(event.index, event.position)
	elif not event.pressed or event.canceled:
		touch.lift(event.index)
	elif ui.screen == "play":
		touch.press(event.index, event.position)
	else:
		ui.click(event.position)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		_finger(event)
		return
	if event is InputEventMouse:
		pointer = event.position
	if event is InputEventMouseMotion:
		_drift = _drift + event.relative.length() if _padded else 0.0
		_padded = _padded and _drift <= 6.0  # a knock on the table is not a hand on the mouse, a slow one is
		if event.relative.length() > 2.0:
			_played_with(false)
		if event.button_mask & MOUSE_BUTTON_MASK_LEFT and ui.knob != "":
			ui.turn(event.position)
		else:
			ui.hover(event.position)
		return
	if event is InputEventMouseButton:
		_played_with(false)
		_padded = false
		if event.button_index == MOUSE_BUTTON_LEFT:
			ui.knob = ""
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if ui.screen == "play" and Minimap.rect(ui).grow(3.0).has_point(event.position):
				chart()
				return
			if ui.screen == "play":
				act("click")
			ui.click(event.position)
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			ui.wheel(event.position, 1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1)
		elif event.pressed and event.button_index == MOUSE_BUTTON_RIGHT and ui.screen == "play":
			act("dash", event.position - view.hero_at())  # toward the pointer
		return
	if event is InputEventJoypadMotion:
		var way := int(signf(event.axis_value)) if absf(event.axis_value) > 0.5 else 0
		if way == _stick.get(event.axis, 0):
			return
		_stick[event.axis] = way
		_padded = _padded or way != 0
		if way == 0 or event.axis > JOY_AXIS_LEFT_Y:
			return
	if not event.is_pressed() or event.is_echo():
		return
	_played_with(false)
	touch.visible = false  # a pad or keyboard on a phone: the thumbs are elsewhere
	var key: int = event.physical_keycode if event is InputEventKey else 0
	var pad: int = event.button_index if event is InputEventJoypadButton else -1
	_padded = _padded or pad >= 0
	if key == KEY_M:
		_muted = not _muted
		_apply_settings()
		return
	if key == KEY_ESCAPE or key == KEY_P or pad == JOY_BUTTON_START or (pad == JOY_BUTTON_B and ui.screen != "play"):
		back(key == KEY_P)
		return
	if key == KEY_T and ui.screen in ["play", "pause"]:
		change_setting("speed", 1)
		return
	if ui.screen in ["play", "map"] and (key == KEY_TAB or key == KEY_N or pad == JOY_BUTTON_BACK or pad == JOY_BUTTON_LEFT_STICK):
		chart()
		return
	if ui.screen == "play":
		if key == KEY_SPACE or key == KEY_SHIFT or pad == JOY_BUTTON_RIGHT_SHOULDER:
			act("dash")
		elif key == KEY_Q or key == KEY_E or pad == JOY_BUTTON_Y or pad == JOY_BUTTON_LEFT_SHOULDER:
			act("ult")
		elif key == KEY_F or key == KEY_ENTER or pad == JOY_BUTTON_A or pad == JOY_BUTTON_X:
			act("use")
		return
	if ui.screen in ["levelup", "passage"]:
		if key == KEY_R or pad == JOY_BUTTON_X:
			reroll()
			return
		if key == KEY_X or pad == JOY_BUTTON_Y:
			banish()
			return
		for i in sim.choices.size():
			if key == KEY_1 + i or key == KEY_KP_1 + i:
				ui.activate(i)
				return
	# Space is the dash, so it never picks a card: a player mashing it would choose by accident
	if key == KEY_ENTER or key == KEY_KP_ENTER or (key == KEY_SPACE and not ui.screen in ["levelup", "passage"]) or pad == JOY_BUTTON_A:
		ui.activate(ui.sel)
	elif event.is_action_pressed("move_up"):
		ui.steer(Vector2.UP)
	elif event.is_action_pressed("move_down"):
		ui.steer(Vector2.DOWN)
	elif event.is_action_pressed("move_left"):
		if not ui.sideways(-1):
			ui.steer(Vector2.LEFT)
	elif event.is_action_pressed("move_right"):
		if not ui.sideways(1):
			ui.steer(Vector2.RIGHT)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and ui != null:
		if ui.screen == "title":
			quit_game()
		else:
			back()
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_keep()
	if what == NOTIFICATION_APPLICATION_RESUMED and view != null:
		view.repaint()
	if what == NOTIFICATION_APPLICATION_PAUSED and ui != null and ui.screen == "play":
		pause()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and ui != null and ui.screen == "play" and save_path == "user://save.json":
		pause()
