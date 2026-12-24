class_name UiSettings
extends RefCounted
## Settings: three pages behind three tabs, every choice in sight, and the game itself behind it all, so a change shows at once.

const TABS := ["Sound", "Play", "Picture"]
const PAGES := [["music", "sfx"], ["aim", "speed", "shake"], ["preset", "lighting", "shadows", "particles", "weather", "after", "limit"]]
const SIDE := ["display", "size", "", "vsync", "fps"]  # the plate on the right of Picture; the empty one only tells
const ROWS := {
	"music": ["Music", "Click, drag, or use the arrows"], "sfx": ["Sounds", "Weapons, foes and buttons"],
	"aim": ["Aiming", "Mouse: weapons fire where you point"], "speed": ["Game speed", "The fight and all in it, not the menus"], "shake": ["Screen shake", "The picture jolts with heavy blows"],
	"preset": ["Preset", "Sets the five rows below in one go"], "lighting": ["Lighting", "All: shots and blasts light the ground"],
	"shadows": ["Shadows", "Cast: walls and creatures block light"], "particles": ["Particles", "Sparks, splinters, dust, soot"],
	"weather": ["Weather", "Rain, snow, spores, haze"], "after": ["After-effects", "Colour of the hour, darker edges"],
	"limit": ["Frame limit", "Match your screen, or lower it for quiet"],
	"display": ["Display", ""], "size": ["Resolution", ""], "vsync": ["VSync", ""], "fps": ["Frame counter", ""]}
const CHOICES := {"aim": ["Automatic", "Mouse"], "speed": ["1×", "1.25×", "1.5×"], "preset": ["Light", "Balanced", "Full"], "lighting": ["Off", "Lamps", "All"], "shadows": ["Off", "Simple", "Cast"],
	"particles": ["Few", "Half", "All"], "limit": ["60", "120", "144", "None"], "display": ["Window", "Borderless", "Full screen"]}


static func choices(key: String) -> Array:
	return Save.SIZES if key == "size" else CHOICES.get(key, ["Off", "On"])


## Which of its choices a setting stands at; -1 for a preset of one's own.
static func at(u: Ui, key: String) -> int:
	return u.game.save.preset() if key == "preset" else int(u.game.save.settings[key])


## What the page holds: aiming is the mouse's, and a phone has no window.
static func rows(u: Ui) -> Array:
	if u.k == 1:
		return PAGES[u.leaf]
	return [PAGES[0], ["speed", "shake"], PAGES[2] + ["fps"]][u.leaf]


## Where a row lies. For fingers the picture's eight stand in two columns.
static func _row(u: Ui, i: int) -> Rect2:
	if u.k == 1:
		return Rect2(12, 55 + i * 36.5, 430, 36)
	var s := Screen.safe
	if u.leaf == 2:
		var w := floorf((s.size.x - 8.0) / 2.0)
		return Rect2(s.position.x + (i % 2) * (w + 8.0), s.position.y + 52.0 + (i / 2) * 56.0, w, 52)
	return Rect2(s.get_center().x - 290.0, s.position.y + 60.0 + i * 58.0, 580, 52)


static func build(u: Ui) -> void:
	var g := u.game
	var s := Screen.safe
	for i in 3:
		u._button(Rect2(330 + i * 98, 16, 93, 26) if u.k == 1 else Rect2(s.end.x - 366 + i * 123, s.position.y, 120, 44), u.leaf_to.bind(i), TABS[i])
	var keys := rows(u)
	for i in keys.size():
		var key: String = keys[i]
		var r := _row(u, i)
		if key in Ui.VOLUMES:
			if u.k == 1:
				u._button(Rect2(r.end.x - 194, r.position.y + 5, 186, 26), g.change_setting.bind(key, 1), key)
			else:
				u._button(Rect2(r.end.x - 252, r.position.y + 4, 60, 44), g.change_setting.bind(key, -1), key + "-")
				u._button(Rect2(r.end.x - 64, r.position.y + 4, 60, 44), g.change_setting.bind(key, 1), key + "+")
			continue
		var list := choices(key)
		var room := 189.0 if u.k == 1 else clampf(r.size.x - 118.0, 188.0, 228.0)
		var w := floorf(room / list.size())
		for j in list.size():
			u._button(Rect2(r.end.x - 5.0 - w * (list.size() - j), r.position.y + (7.0 if u.k == 1 else 4.0), w - 3.0, 22 if u.k == 1 else 44), g.set_setting.bind(key, j), "%s:%d" % [key, j])
	if u.k == 1:
		if u.leaf == 2:
			for i in SIDE.size():
				if SIDE[i] != "":
					u._button(Rect2(454, 190 + i * 24.5, 170, 22), g.change_setting.bind(SIDE[i], 1), SIDE[i], SIDE[i] != "size" or g.save.settings.display == 0)  # a full screen has the size of the screen
		elif u.leaf == 1:
			u._button(Rect2(458, 286, 162, 24), g.erase, "Erase progress", g.sim == null)
		u._button(Rect2(12, 324, 110, 26), g.leave_settings, "Back")
		u._button(Rect2(488, 324, 140, 26), g.undo_settings, "Undo changes", g.settings_changed())
	else:
		var foot := s.end.y - 46.0
		u._button(Rect2(s.position.x, foot, 192, 46), g.leave_settings, "Back")
		if u.leaf == 1:
			u._button(Rect2(s.position.x + s.size.x * 0.5 - 100, foot, 200, 46), g.erase, "Erase progress", g.sim == null)
		u._button(Rect2(s.end.x - 200, foot, 200, 46), g.undo_settings, "Undo changes", g.settings_changed())


static func draw(u: Ui) -> void:
	var s := Screen.safe
	if u.k == 1:
		_plate(u, Rect2(12, 10, 616, 38))
		_plate(u, Rect2(12, 54, 430, 260))
	u.t("Settings", Vector2(24, 22) if u.k == 1 else s.position + Vector2(4, 14), Color.WHITE, 0, u.head + 4, 2)
	for i in 3:
		u.draw_button(TABS[i], "-", 1 if i == u.leaf else 0)
	var keys := rows(u)
	for i in keys.size():
		_line(u, keys[i], _row(u, i), i)
	if u.k == 1:
		_side(u)
	elif u.leaf == 1:
		u.draw_button("Erase progress", "-", 2)
	u.draw_button("Back")
	u.draw_button("Undo changes")


static func _plate(u: Ui, r: Rect2) -> void:
	Kit.fill(u, Kit.shape(r, 7.0), Color(Kit.TOP, 0.86), Color(Kit.LOW, 0.9))
	Kit.thread(u, r.position + Vector2(0, 0.5), Vector2(r.end.x - 7.0, r.position.y + 0.5), Color(Ui.CYAN, 0.35))


static func _line(u: Ui, key: String, r: Rect2, i: int) -> void:
	if u.k > 1:
		_plate(u, r)
		u.fit(ROWS[key][0], Vector2(r.position.x + 9.0, r.get_center().y - u.body * 0.35), (u.rect(key + (":0" if not key in Ui.VOLUMES else "-")).position.x - r.position.x) - 14.0, Color.WHITE, 0, u.body, 1)
	else:
		if i > 0:
			u.draw_rect(Rect2(r.position + Vector2(10, -0.5), Vector2(r.size.x - 20, 1)), Kit.soft(Color(Ui.LINE, 0.4)))
		u.t(ROWS[key][0], r.position + Vector2(12, 8), Color.WHITE, 0, u.lead, 1)
		u.t(ROWS[key][1], r.position + Vector2(12, 22), Ui.SOFT, 0, u.fine)
	if key in Ui.VOLUMES:
		if u.k == 1:
			u.surface(u.rect(key), Ui.CYAN, u._heat.get(key, 0.0))
			u.t(str(u.game.save.settings[key]), Vector2(u.rect(key).position.x + 28.0, r.get_center().y - u.lead * 0.35), Ui.CYAN, 2, u.lead, 1)
			u._volume(u._bars(u.rect(key)), u.game.save.settings[key])
		else:
			u.draw_button(key + "-", "<")
			u.draw_button(key + "+", ">")
			u._volume(Vector2(u.rect(key + "-").end.x + 15.0, r.get_center().y - 8.0), u.game.save.settings[key])
		return
	var on := at(u, key)
	var list := choices(key)
	for j in list.size():
		u.draw_button("%s:%d" % [key, j], list[j], 1 if j == on else 0)


## The picture as it will look, and what is known of the window.
static func _side(u: Ui) -> void:
	_plate(u, Rect2(450, 54, 178, 122))
	u.draw_rect(Rect2(457, 61, 164, 93), Kit.soft(Color.BLACK))
	u.t("Seen as it will look", Vector2(458, 162), Ui.SOFT, 0, u.fine)
	_plate(u, Rect2(450, 184, 178, 130))
	if u.leaf == 2:
		var px := u.get_window().size
		var facts := [choices("display")[at(u, "display")], "%d × %d" % [px.x, px.y], ("%d × %d, exact" if Screen.density == floorf(Screen.density) else "%.2f × %.2f") % [Screen.density, Screen.density], choices("vsync")[at(u, "vsync")], choices("fps")[at(u, "fps")]]
		for i in SIDE.size():
			var r := Rect2(454, 190 + i * 24.5, 170, 22)
			if SIDE[i] != "":
				u.surface(r, Ui.CYAN, u._heat.get(SIDE[i], 0.0))
			u.t(ROWS[SIDE[i]][0] if SIDE[i] != "" else "Pixel size", Vector2(r.position.x + 7.0, r.get_center().y - u.body * 0.35), Ui.SOFT)
			u.t(facts[i], Vector2(r.end.x - 7.0, r.get_center().y - u.body * 0.35), Ui.CYAN if SIDE[i] != "" and u.buttons[u.find(SIDE[i])][2] else Color.WHITE, 2, u.body, 1)
		return
	var told: Array = [["M", "mutes everything"], ["Arrows", "turn a volume"], ["Wheel", "turns it too"]] if u.leaf == 0 else [["WASD", "moves"], ["Mouse", "aims"], ["Space", "dashes"], ["F", "uses"], ["Q", "unleashes"], ["Tab", "opens the map"], ["T", "changes the speed"]]
	for i in told.size():
		u.t(told[i][0], Vector2(460, 191 + i * 13.2), Ui.CYAN, 0, u.body, 1)
		u.t(told[i][1], Vector2(618, 191 + i * 13.2), Ui.SOFT, 2)
	if u.leaf == 1:
		u.draw_button("Erase progress", "-", 2)


## The window in the plate: a piece of the real picture, round the hero if there is one.
static func glance(u: Ui, s: Sprite2D) -> void:
	var g := u.game
	s.texture = g.stage.get_texture()
	s.material = g._picture.material
	s.position = u.origin() + Vector2(458, 62)
	var mid: Vector2 = Screen.size * 0.5
	if g.sim != null and not g.view.demo:
		mid = g.view.p(g.sim.pos) + g.view._offset()
	s.region_rect = Rect2((mid - Vector2(81, 45.5)).round().clamp(Vector2.ZERO, Screen.size - Vector2(162, 91)), Vector2(162, 91))
