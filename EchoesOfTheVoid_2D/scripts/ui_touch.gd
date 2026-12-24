class_name TouchUi
extends Ui
## The same screens for fingers: larger letters, nothing to press smaller than a fingertip, and everything
## inside the safe area. Cards are chosen first and taken with a second button, so a thumb still tapping Dash picks nothing.


func _init() -> void:
	k = 2
	fine = 11
	body = 12
	lead = 14
	head = 17
	grand = 23


func origin() -> Vector2:
	return Vector2.ZERO


func area() -> Rect2:
	return Screen.safe


func _build() -> void:
	buttons = []
	var s := Screen.safe
	var mid := floorf(s.get_center().x)
	var foot := s.end.y - 46.0
	match screen:
		"title":
			var doors := _doors()
			var wide := minf(330.0, s.size.x * 0.52)
			var x := s.position.x + 12.0
			var rows := ceili((doors.size() - 1) / 2.0) + 1
			var y := s.end.y - 4.0 - rows * 50.0
			_button(Rect2(x, y, floorf(wide * (0.5 if doors[0][0] == "Continue" else 1.0)), 46), doors[0][1], doors[0][0])
			for i in range(1, doors.size()):
				_button(Rect2(x + ((i - 1) % 2) * floorf(wide * 0.5 + 2.0), y + 50.0 * ((i + 1) / 2), floorf(wide * 0.5) - 2.0, 46), doors[i][1], doors[i][0])
		"confirm":
			_button(Rect2(mid - 250, 224, 240, 54), game.asked_no, game.asked.no)
			_button(Rect2(mid + 10, 224, 240, 54), game.asked_yes, game.asked.yes)
		"heroes":
			var ids := Data.CHARACTERS.keys()
			for i in ids.size():
				_button(Rect2(s.position + Vector2(i % 4 * 66, 1 + i / 4 * 45), Vector2(62, 44)), _look.bind(ids[i]), ids[i])
			_button(Rect2(s.position.x, foot, 192, 46), _go("title"), "Back")
			_button(Rect2(s.end.x - 250, foot, 250, 46), game.begin, "Begin", game.save.unlocked(looked))
		"records":
			var w := floorf((s.size.x - 16.0) / 5.0)
			for i in TABS.size():
				_button(Rect2(s.position + Vector2(i * (w + 4.0), 0), Vector2(w, 44)), _turn.bind(i, 0), TABS[i])
			_button(Rect2(s.position.x, foot, 192, 46), _go("title"), "Back")
			if UiRecords.pages(self) > 1:
				_button(Rect2(s.end.x - 230, foot, 60, 46), _turn.bind(tab, page - 1), "<")
				_button(Rect2(s.end.x - 60, foot, 60, 46), _turn.bind(tab, page + 1), ">")
		"map":
			var left := Minimap.sheet(self).end.x + 14.0
			_button(Rect2(left, foot, s.end.x - left, 46), game.resume, "Close the map")
		"sanctum":
			var w := floorf((s.size.x - 8.0) / 2.0)
			_wings(Rect2(s.position.x, s.position.y + 24, s.size.x, 44))
			var shelf := _shelf_of(wing)
			var tall := minf(82.0, floorf((foot - s.position.y - 74.0) / 3.0) - 4.0)
			for i in shelf.size():
				_perk(shelf[i], Rect2(s.position.x + (i % 2) * (w + 8.0), s.position.y + 72 + (i / 2) * (tall + 4.0), w, tall))
			_button(Rect2(s.position.x, foot, 192, 46), _go("title"), "Back")
			_button(Rect2(s.end.x - 230, foot, 230, 46), _go("heroes"), "Play")
		"settings":
			UiSettings.build(self)
		"levelup":
			_build_choices()
		"pause":
			for i in 4:
				_button(Rect2(s.position.x, s.position.y + 50 + i * 54, 204, 48), [game.resume, _go("settings"), game.leave, game.end_journey][i], ["Resume", "Settings", "Leave for now", "End the journey"][i])
			_button(Rect2(s.position.x, s.position.y + 266, 204, 48), game.change_setting.bind("speed", 1), "speed")
			if about != "":
				var r := UiInfo.panel(self)
				_button(Rect2(r.position.x + 4, r.end.y - 50, 60, 46), _leaf_through.bind(-1), "<")
				_button(Rect2(r.position.x + 68, r.end.y - 50, 60, 46), _leaf_through.bind(1), ">")
				_button(Rect2(r.end.x - 154, r.end.y - 50, 150, 46), func() -> void: inspect(about), "Close")
		"passage":
			var w := floorf((s.size.x - 16.0) / 3.0)
			for i in game.sim.choices.size():
				_button(Rect2(s.position.x + i * (w + 8.0), s.position.y + 112, w, 142), game.choose.bind(i), "gift%d" % i)
		"galaxy", "planet":
			UiGalaxy.build(self)
		"over", "victory":
			var w := floorf((s.size.x - 16.0) / 3.0)
			for i in 3:
				_button(Rect2(s.position.x + i * (w + 8.0), foot, w, 46), [game.begin, _go("sanctum"), _go("title")][i], ["Play again", "Sanctum", "Title"][i])
	sel = clampi(sel, 0, maxi(0, buttons.size() - 1))
	card = clampi(card, 0, maxi(0, game.sim.choices.size() - 1)) if screen == "levelup" else 0


func _build_choices() -> void:
	var s := Screen.safe
	var sim: Sim = game.sim
	var n := sim.choices.size()
	var mid := floorf(s.get_center().x)
	var foot := s.end.y - 46.0
	if UiCards.as_rows(sim):
		var w := minf(600.0, s.size.x)
		for i in n:
			var leave: bool = sim.choices[i].type == "leave"
			_button(Rect2(mid - 120, foot, 240, 46) if leave else Rect2(mid - w * 0.5, s.position.y + 32 + i * 86, w, 80), game.choose.bind(i), "card%d" % i, UiCards.can_take(sim, i))
		return
	var w := minf(250.0, floorf((s.size.x - (n - 1) * 8.0) / n))
	var tall := minf(320.0, s.size.y - 80.0)  # on a tablet the cards stand in the middle
	for i in n:
		_button(Rect2(roundf(mid - (n * (w + 8.0) - 8.0) / 2.0) + i * (w + 8.0), s.position.y + 26 + floorf((s.size.y - 80.0 - tall) * 0.5), w, tall), _point_at.bind(i), "card%d" % i)
	if sim.dealt():
		_button(Rect2(s.position.x, foot, 176, 46), game.reroll, "Reroll", sim.can_reroll())
		_button(Rect2(s.position.x + 182, foot, 176, 46), game.banish, "Banish", sim.banishes > 0)
	_button(Rect2(s.end.x - 230, foot, 230, 46), func() -> void: game.choose(card), "Take it")


func _point_at(i: int) -> void:
	card = i
	game.sfx.play("move")


## A tap opens a hero's page and, if they have joined, picks them. Setting out is a button of its own.
func _look(id: String) -> void:
	looked = id
	if game.save.unlocked(id):
		game.pick_hero(id)
	else:
		game.sfx.play("move")
	rebuild()


## With a gamepad on a phone: left and right go to the arrows of a row like to any other button.
func sideways(_step: int) -> bool:
	return false


## The next thing that is carried, or the one before.
func _leaf_through(step: int) -> void:
	var all := UiInfo.entries(game.sim)
	inspect(all[posmod(all.find(about) + step, all.size())])


## The rows of the list are lower than a fingertip: the nearest one counts, and the arrows on the card go on from there.
func click(at: Vector2) -> void:
	if screen == "pause" and about == "" and UiInfo.panel(self).has_point(at) and opened > 0.15:
		var best := ""
		var least := 22.0
		for id: String in UiInfo.entries(game.sim):
			var r := UiInfo.place(self, id)
			var off := at.distance_to(at.clamp(r.position, r.end))
			if off < least:
				least = off
				best = id
		if best != "":
			inspect(best)
		return
	super(at)


func _hud() -> void:
	UiHud.fingers(self)


func _pause() -> void:
	var s := Screen.safe
	t("Paused", s.position + Vector2(4, 6), Color.WHITE, 0, grand, 2)
	fit(game.sim.task.get("name", game.sim.stage.name), s.position + Vector2(4, 31), 200.0, CYAN, 0, lead, 1)
	for i in 4:
		draw_button(buttons[i][3], "-", [1, 0, 0, 2][i])
	draw_button("speed", "Game speed  " + UiSettings.choices("speed")[game.save.settings.speed], 0)
	if about == "":
		UiJourney.build(self, UiInfo.panel(self))
		if game.sim.artifacts.is_empty() and game.sim.bonds.is_empty():  # later their names fill that space
			t("Tap a weapon or a discipline to read about it", Vector2(UiInfo.panel(self).get_center().x, UiInfo.panel(self).end.y - 14.0), DIM, 1, fine)
	else:
		UiInfo.draw(self, about)
		for label: String in ["<", ">", "Close"]:
			draw_button(label)
	lines("If you leave, the journey waits beyond the gate." if game.sim.way_open else "If you leave, the journey waits at the start of this level.", Vector2(s.position.x + 4, s.position.y + 321), 200.0, 4, DIM, 0, fine)
