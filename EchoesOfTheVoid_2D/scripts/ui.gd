class_name Ui
extends Node2D
## Every screen for keyboard, mouse and gamepad: what can be pressed on it, and how it is drawn. Menus keep to a 640x360
## panel in the middle of the screen, the HUD to its edges. TouchUi lays the same screens out for fingers. The larger
## screens are drawn by UiHud, UiCards, UiHeroes, UiJourney, UiRecords and UiGalaxy, which both interfaces share; letters
## and surfaces come from Kit.

const GOLD := Color("ffc861")
const CYAN := Color("62e2ee")
const TEAL := Color("1f8fa3")
const VIOLET := Color("bf95ff")
const BONE := Color("eaf2f7")
const SOFT := Color("b3c3d1")
const DIM := Color("8195a8")
const RED := Color("ff5a5f")
const LINE := Color("4d6378")
const LOGO := preload("res://assets/art/logo.png")
const VOLUMES := ["music", "sfx"]
const TABS := ["Achievements", "Creatures", "Worlds", "Arsenal", "Mastery"]

var game: Node  # main.gd
var k := 1  # 1 for keys, 2 for fingers
var fine := 8  # the sizes of letters: side notes,
var body := 9  # what is read,
var lead := 11  # names,
var head := 15  # headings
var grand := 24  # and the title of a screen
var screen := "title"
var buttons: Array = []  # [Rect2, Callable, enabled, name]
var sel := 0
var opened := 0.0  # seconds on this screen: stops a held key from answering at once
var card := 0  # the card last pointed at, for banishing
var looked := "wanderer"  # the hero whose page is open
var about := ""  # what the card on the pause screen is about, once it was clicked or tapped
var knob := ""  # the volume the mouse has hold of
var spot := 0  # the planet or level looked at
var tab := 0  # of the records
var page := 0
var wing := 0  # the page of the Sanctum
var leaf := 2  # of the settings
var _glance := Sprite2D.new()  # a piece of the game, in the settings
var _heat := {}  # button -> how lit it is, 0..1
var _hit := {}  # button -> the flash of a press, running out
var _since_drawn := 0.0
var _beat := 0.0  # from the last drawing to this one
var _lags := {}  # bar -> where it stood a moment ago
var _veil := 0.0  # the dark between the fight and what is opened over it
var _curtain := 1.0  # the dark between the fight and the stars
var _was_cosmic := true
var _last_frame := 0
var _slowest := 0
var _since := 0
var _shown := ""


## Where the menu panel starts, and the room menus have, measured from there.
func origin() -> Vector2:
	return ((Screen.size - Screen.LEAST) * 0.5).floor()


func area() -> Rect2:
	return Rect2(Vector2.ZERO, Screen.LEAST)


# ---- what is pressed -------------------------------------------------------------------------------------------------
func _button_at(at: Vector2) -> int:
	for i in buttons.size():
		if (buttons[i][0] as Rect2).has_point(at - origin()):
			return i
	return -1


## The number of the button with this name, or -1.
func find(label: String) -> int:
	for i in buttons.size():
		if buttons[i][3] == label:
			return i
	return -1


func rect(label: String) -> Rect2:
	var i := find(label)
	return buttons[i][0] if i >= 0 else Rect2()


func open(name: String) -> void:
	if name != "play":
		game.touch.release()
	if name != screen:
		_heat.clear()
		about = ""
	screen = name
	sel = 0
	card = 0
	opened = 0.0
	if name == "heroes":
		looked = game.save.hero
	queue_redraw()
	_build()
	if name == "heroes":
		sel = Data.CHARACTERS.keys().find(looked)
	elif name in ["galaxy", "planet"]:
		sel = spot
	_look_out()


func _ready() -> void:
	_glance.centered = false
	_glance.region_enabled = true
	_glance.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_glance)


func _process(dt: float) -> void:
	opened += dt
	if screen == "pause" and game.sim != null:
		Proof.work(game.sim)
	_glance.visible = screen == "settings" and k == 1 and opened > 0.1
	if _glance.visible:
		UiSettings.glance(self, _glance)
	var on: String = buttons[sel][3] if sel < buttons.size() and not game.touch.visible else ""
	for b: Array in buttons:
		_heat[b[3]] = move_toward(_heat.get(b[3], 0.0), 1.0 if b[3] == on else 0.0, dt * 9.0)
	for label: String in _hit.keys():
		_hit[label] -= dt * 5.0
		if _hit[label] <= 0.0:
			_hit.erase(label)
	_veil = move_toward(_veil, 0.0 if screen == "play" or _cosmic(screen) else 1.0, dt * 7.0)
	_curtain = move_toward(_curtain, 0.0, dt * 3.5)
	_look_out()
	_since_drawn += dt
	# in a fight 60 times a second is plenty, however fast the screen; a phone does it while the world has nothing new to paint
	if screen != "play" or (_since_drawn > 0.0155 and (k == 1 or not game.view.drew)) or _since_drawn > 0.03:
		queue_redraw()


## Whether a screen has the stars behind it. The others lie over the fight.
func _cosmic(name: String) -> bool:
	match name:
		"play":
			return false
		"levelup", "pause", "map":
			return game.sim == null or game.sim.phase != "level"
		"settings":
			return false  # the game shows what a setting does
		"confirm":
			return game.asked.back != "confirm" and _cosmic(game.asked.back)
	return true


## Turns the view behind the screen the way this screen wants it.
func _look_out() -> void:
	var far := _cosmic(screen)
	game.view.visible = not far
	game.cosmos.visible = far
	if far:
		game.stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	if far != _was_cosmic:
		_was_cosmic = far
		_curtain = 1.0
	if not far:
		return
	game.cosmos.calm = 0.0 if screen in ["title", "galaxy", "crossing"] else 1.0
	match screen:
		"title":
			game.cosmos.turn_to(TEAL, Vector2(0.735, 0.36), 70.0)
		"heroes":
			game.cosmos.turn_to((Data.CHARACTERS[looked].color as Color).darkened(0.25), Vector2(0.2, -0.45), 60.0)
		"over":
			game.cosmos.turn_to(Color("6a3fc0"), Vector2(0.5, -0.1), 96.0)
		"victory", "passage":
			game.cosmos.turn_to(Color("c98a3a"), Vector2(0.5, -0.1), 96.0)
		"galaxy", "crossing", "planet":
			game.cosmos.turn_to(TEAL, Vector2(0.4, -0.6), 0.0)
		_:
			game.cosmos.turn_to(TEAL, Vector2(0.5, -0.45), 110.0)


func activate(i: int) -> void:
	if i < 0 or i >= buttons.size() or opened < {"levelup": 0.35, "passage": 0.6}.get(screen, 0.15):
		return
	if not buttons[i][2]:
		game.sfx.play("deny")
		return
	_hit[buttons[i][3]] = 1.0
	buttons[i][1].call()


## Moves the selection to the nearest button that way; past the last one it comes round again.
func steer(way: Vector2) -> void:
	if buttons.is_empty():
		return
	var here: Vector2 = (buttons[sel][0] as Rect2).get_center()
	var best := -1
	var least := INF
	for lap in 2:
		var from := here - way * (2000.0 if lap == 1 else 0.0)
		for i in buttons.size():
			var to: Vector2 = (buttons[i][0] as Rect2).get_center() - from
			var ahead := to.dot(way)
			if i == sel or ahead < 4.0:
				continue
			var cost := ahead + absf(to.dot(way.orthogonal())) * (2.5 if lap == 0 else 40.0)
			if lap == 0 and absf(to.dot(way.orthogonal())) > ahead * 4.0:
				continue
			if cost < least:
				least = cost
				best = i
		if best >= 0:
			break
	if best < 0:
		return
	sel = best
	if screen == "heroes" and sel < Data.CHARACTERS.size() and game.save.unlocked(buttons[sel][3]):
		game.save.hero = buttons[sel][3]  # keys pick as they go; the mouse only looks
	_point()
	game.sfx.play("move")


func hover(at: Vector2) -> void:
	var i := _button_at(at)
	if i < 0 and screen == "pause" and sel < buttons.size() and buttons[sel][3].contains(":"):
		sel = 0  # nothing under the mouse: the card goes away, unless it was clicked
	if i >= 0 and i != sel:
		sel = i
		_point()
		game.sfx.play("move")


## Opens the card about a thing that is carried, or closes it.
func inspect(id: String) -> void:
	about = "" if about == id else id
	game.sfx.play("move")
	_build()
	queue_redraw()


func click(at: Vector2) -> void:
	var i := _button_at(at)
	if i < 0 and about != "":
		inspect(about)
		return
	if i >= 0:
		sel = i
		if screen == "settings" and buttons[i][3] in VOLUMES:
			if at.x - origin().x >= _bars(buttons[i][0]).x - 10.0:  # its name does nothing
				knob = buttons[i][3]
				turn(at)
			return
		activate(i)


## Sets the volume the mouse has hold of to where the mouse is.
func turn(at: Vector2) -> void:
	_set_volume(knob, ceili((at.x - origin().x - _bars(rect(knob)).x) / 10.0))


func wheel(at: Vector2, step: int) -> void:
	var i := _button_at(at)
	if screen == "settings" and i >= 0 and buttons[i][3] in VOLUMES:
		sel = i
		_set_volume(buttons[i][3], game.save.settings[buttons[i][3]] + step)


func _set_volume(key: String, level: int) -> void:
	var step: int = clampi(level, 0, 10) - game.save.settings[key]
	if step != 0:
		game.change_setting(key, step)


## Where the ten bars of a volume start on its row.
func _bars(r: Rect2) -> Vector2:
	return Vector2(r.end.x - 112, r.get_center().y - 8)


func _point() -> void:
	if screen == "levelup" and sel < game.sim.choices.size():
		card = sel
	elif screen == "heroes":
		looked = Data.CHARACTERS.keys()[sel] if sel < Data.CHARACTERS.size() else game.save.hero
		_build()
	elif screen in ["galaxy", "planet"] and buttons[sel][3].begins_with("planet" if screen == "galaxy" else "level"):
		spot = sel
		_build()


## Opens the page of a planet or a level.
func look(i: int) -> void:
	spot = i
	game.sfx.play("move")
	rebuild()


## Left and right turn a volume when one is selected.
func sideways(step: int) -> bool:
	if screen == "settings" and buttons[sel][3] in VOLUMES:
		game.change_setting(buttons[sel][3], step)
		return true
	return false


# ---- pieces every screen is made of ----------------------------------------------------------------------------------
func t(text: String, at: Vector2, color: Color = BONE, align: int = 0, size: int = 0, weight: int = 0) -> void:
	Kit.write(self, text, at, color, size if size > 0 else body, align, weight)


## Letters that lie on the fight itself.
func over(text: String, at: Vector2, color: Color = BONE, align: int = 0, size: int = 0, weight: int = 1) -> void:
	Kit.write(self, text, at, color, size if size > 0 else body, align, weight, true)


## One line, as large as asked if it fits and smaller if it does not.
func fit(text: String, at: Vector2, width: float, color: Color = BONE, align: int = 0, size: int = 0, weight: int = 0) -> void:
	var want := size if size > 0 else body
	var got := want
	while got > fine and Kit.width(text, got, weight) > width:
		got -= 1
	if Kit.log != null and Kit.width(text, got, weight) > width + 1.0:
		Kit.log.append([null, text])
	Kit.write(self, text, at + Vector2(0, (want - got) * Kit.CAP * 0.5), color, got, align, weight)


## Wrapped text in no more lines than given, smaller if it must be. Returns where the next line goes.
func lines(text: String, at: Vector2, width: float, most: int, color: Color = SOFT, align: int = 0, size: int = 0, weight: int = 0) -> float:
	var got := size if size > 0 else body
	while got > fine and Kit.wrap(text, width, got, weight).size() > most:
		got -= 1
	var rows := Kit.wrap(text, width, got, weight)
	if Kit.log != null and (rows.size() > most or Array(rows).any(func(l: String) -> bool: return Kit.width(l, got, weight) > width + 1.0)):
		Kit.log.append([null, text])
	for line in rows:
		Kit.write(self, line, at, color, got, align, weight)
		at.y += roundf(got * 1.25)
	return at.y


## The size nearest this one at which every pixel of a picture is a whole number of the screen's.
static func crisp(size: float, cell: float) -> float:
	return maxf(1.0, floorf(size * Screen.density / cell + 0.01)) * cell / Screen.density


func icon(id: String, at: Vector2, size: float = 24.0, tint: Color = Color.WHITE) -> void:
	var real := crisp(size, 24.0)
	draw_texture_rect_region(game.view._tex.icons, Rect2(at + Vector2.ONE * (size - real) * 0.5, Vector2(real, real)), Rect2(View.ICONS.find(id) * 24, 0, 24, 24), Kit.soft(tint))


func item(id: String, mid: Vector2, scale: float = 1.0) -> void:
	var real := Vector2.ONE * crisp(48.0 * scale, 48.0)
	game.view.item(self, id, Rect2(mid - real * 0.5, real), Kit.soft(Color.WHITE))


## inside: a frame that hides whatever reaches past it.
func sprite(id: String, mid: Vector2, dir: int = 2, col: int = 0, tint: Color = Color.WHITE, scale: float = 1.0, inside: Rect2 = Rect2()) -> void:
	var name := Art.tyrant(id)
	scale = crisp(scale, 1.0)
	if inside.has_area():
		var tex: Texture2D = game.view.card(name) if name != "" else game.view._sheet(id, false)
		var n := tex.get_height() / 8
		var all := Rect2((mid - Vector2.ONE * n * scale * 0.5).round(), Vector2.ONE * n * scale)
		var seen := all.intersection(inside)
		if seen.has_area():
			draw_texture_rect_region(tex, seen, Rect2(Vector2(col, dir) * n + (seen.position - all.position) / scale, seen.size / scale), Kit.soft(tint))
	elif name != "":
		game.view._cell(self, game.view.card(name), mid, dir, col, false, Kit.soft(tint), scale)
	else:
		game.view._sprite(self, id, mid, dir, col, false, Kit.soft(tint), scale)


## The step a sprite is at when it walks on the spot.
func stride() -> int:
	return 2 + int(game.view.clock * 10.0) % 6


## An icon set in an eight-sided stone of its own colour.
func gem(id: String, mid: Vector2, r: float, color: Color, lit: float = 0.0, tint: Color = Color.WHITE) -> void:
	if lit > 0.0:
		Kit.glow(self, mid, r * 2.1, Color(color, 0.38 * lit))
	var stone := Kit.octagon(mid, r)
	Kit.fill(self, stone, Color(color.darkened(0.55), 0.95), Color(color.darkened(0.86), 0.98))
	Kit.edge(self, stone, Color(color, 0.45 + 0.5 * lit), 1.0)
	var real := 24.0 * maxf(1.0, roundf(r * 1.6 * Screen.density / 24.0)) / Screen.density
	if real > r * 2.05 and real * Screen.density > 24.5:
		real -= 24.0 / Screen.density
	icon(id, mid - Vector2.ONE * real * 0.5, real, tint)


## A lit surface. accent shows as a thread of light along its top.
func panel(r: Rect2, accent: Color = LINE, strength: float = 1.0) -> void:
	var points := Kit.shape(r, 8.0)
	Kit.fill(self, points, Color(Kit.TOP, Kit.TOP.a * strength), Color(Kit.LOW, Kit.LOW.a * strength))
	Kit.thread(self, r.position + Vector2(0, 0.5), Vector2(r.end.x - 8, r.position.y + 0.5), Color(accent, 0.95), 1.5)


## A quieter surface inside a panel, or a row of a list.
func plate(r: Rect2, color: Color = Color(0.45, 0.66, 0.9), strength: float = 1.0) -> void:
	Kit.fill(self, Kit.shape(r, 5.0), Color(color, 0.13 * strength), Color(color, 0.05 * strength))


func bar(r: Rect2, part: float, color: Color, lag: float = 0.0) -> void:
	Kit.bar(self, r, part, color, lag)


## Where a bar stood a moment ago: it follows losses slowly, so a blow can be seen.
func lag(key: String, now: float) -> float:
	var was: float = _lags.get(key, now)
	_lags[key] = now if now >= was else maxf(now, was - _beat * 0.45)
	return _lags[key]


## The dark laid over the fight while something is open on top of it.
func _draw_veil() -> void:
	if _veil > 0.0:
		var all := Rect2(Vector2.ZERO, Screen.size)
		draw_rect(all, Color(0.012, 0.02, 0.045, 0.62 * _veil))
		Kit.fade = _veil
		Kit.fill(self, PackedVector2Array([all.position, Vector2(all.end.x, 0), all.end, Vector2(0, all.end.y)]), Color(0.02, 0.05, 0.1, 0.5), Color(0.012, 0.015, 0.035, 0.62))
		Kit.fade = 1.0


## The name of a screen, in its upper left corner.
func header(text: String, note: String = "") -> void:
	var at := area().position + (Vector2(16, 14) if k == 1 else Vector2(2, 6))
	draw_rect(Rect2(at + Vector2(0, -1), Vector2(3, head + 1)), Kit.soft(CYAN))
	t(text, at + Vector2(10, 1), Color.WHITE, 0, head + 3, 2)
	if note != "":
		t(note, at + Vector2(20 + Kit.width(text, head + 3, 2), 6.0 if k == 1 else 5.0), DIM, 0, fine)


func heading(text: String, y: float, color: Color = Color.WHITE, size: int = 0) -> void:
	t(text, Vector2(floorf(area().get_center().x), y), color, 1, size if size > 0 else grand, 2)


## A button as it looks with a name on it, or without when something else is drawn over it. kind: 1 is the one most
## likely wanted, 2 cannot be undone.
func draw_button(label: String, text: String = "-", kind: int = 0) -> void:
	var i := find(label)
	if i < 0:
		return
	var r: Rect2 = buttons[i][0]
	var ok: bool = buttons[i][2]
	var lit: float = _heat.get(label, 0.0)
	var hit: float = _hit.get(label, 0.0)
	var c: Color = [CYAN, CYAN, RED][kind]
	if ok:
		surface(r, c, lit, kind == 1)
	else:
		Kit.fill(self, Kit.shape(r, 6.0), Color(0.1, 0.14, 0.2, 0.55), Color(0.05, 0.07, 0.11, 0.55))
		if lit > 0.0:
			Kit.brackets(self, r.grow(2.0), Color(DIM, lit * 0.8), 5.0)
	if hit > 0.0:
		Kit.fill(self, Kit.shape(r, 6.0), Color(1, 1, 1, 0.35 * hit), Color(1, 1, 1, 0.1 * hit))
	var ink := Color("04202a") if kind == 1 and ok else (Color.WHITE if ok else DIM)
	if kind == 2 and ok:
		ink = Color("ffc9c9").lerp(Color.WHITE, lit)
	elif kind == 0 and ok:
		ink = Color("d5e4ee").lerp(Color.WHITE, lit)
	var size := lead if r.size.y > 20.0 or k > 1 else body
	fit(label if text == "-" else text, r.get_center() - Vector2(0, size * Kit.CAP * 0.5), r.size.x - 12.0, ink, 1, size, 2 if kind == 1 else 1)


## What can be pressed: a surface that lights up when it is selected.
func surface(r: Rect2, c: Color, lit: float, solid: bool = false) -> void:
	var points := Kit.shape(r, 6.0)
	if lit > 0.0:
		Kit.halo(self, r, Color(c, 0.3 * lit), 9.0)
	if solid:
		Kit.fill(self, points, c.lightened(0.25 + 0.3 * lit), c.darkened(0.22 - 0.2 * lit))
	else:
		Kit.fill(self, points, Color(0.115, 0.175, 0.26, 0.92).lerp(Color(c.darkened(0.45), 0.96), lit * 0.85), Color(0.05, 0.08, 0.135, 0.94).lerp(Color(c.darkened(0.78), 0.97), lit * 0.85))
		Kit.thread(self, r.position + Vector2(0, 0.5), Vector2(r.end.x - 6, r.position.y + 0.5), Color(c, 0.3 + 0.6 * lit))
	if lit > 0.0:
		Kit.brackets(self, r.grow(2.5 + sin(opened * 5.0) * 0.5), Color(Color.WHITE if solid else c.lightened(0.3), lit))


static func clock_text(seconds: float) -> String:
	return "%d:%02d" % [int(seconds) / 60, int(seconds) % 60]


static func thousands(n: int) -> String:
	return str(n) if n < 10000 else "%d %03d" % [n / 1000, n % 1000]


# ---- where the buttons are: rebuilt whenever a screen opens or its values change -------------------------------------
func _button(r: Rect2, fn: Callable, label: String, enabled: bool = true) -> void:
	buttons.append([r, fn, enabled, label])


func rebuild() -> void:
	_build()
	queue_redraw()
	for b: Array in buttons:  # what is new on the screen starts unlit
		_heat[b[3]] = _heat.get(b[3], 0.0)


func _go(name: String) -> Callable:
	return func() -> void: game.show_screen(name)


## The entries of the title screen, on both interfaces.
func _doors() -> Array:
	var out := [["Play", _go("heroes")], ["Sanctum", _go("sanctum")], ["Achievements", _shelf.bind(0)], ["Records", _shelf.bind(1)], ["Settings", _go("settings")]]
	if not game.save.journey.is_empty():
		out.push_front(["Continue", game.resume_journey])
	if not OS.has_feature("ios"):  # Apple's rules: an app does not close itself
		out.append(["Quit", game.quit_game])
	return out


## Opens the records at one of their tabs.
func _shelf(at: int) -> void:
	tab = at
	page = 0
	game.show_screen("records")


func _build() -> void:
	buttons = []
	match screen:
		"title":
			var y := 160.0
			for d: Array in _doors():
				var first := buttons.is_empty()
				_button(Rect2(44, y, 176 if first else 150, 27 if first else 19), d[1], d[0])
				y += 33.0 if first else 21.0
		"confirm":
			_button(Rect2(172, 206, 144, 26), game.asked_no, game.asked.no)
			_button(Rect2(324, 206, 144, 26), game.asked_yes, game.asked.yes)
		"heroes":
			var ids := Data.CHARACTERS.keys()
			for i in ids.size():
				_button(Rect2(16 + i % 8 * 76.5, 234 + i / 8 * 43, 73, 40), _enter.bind(ids[i]), ids[i])
			_button(Rect2(16, 326, 96, 24), _go("title"), "Back")
			_button(Rect2(462, 322, 162, 28), game.begin, "Begin", game.save.unlocked(looked))
		"records":
			for i in TABS.size():
				_button(Rect2(16 + i * 122.4, 40, 118, 22), _turn.bind(i, 0), TABS[i])
			if UiRecords.pages(self) > 1:
				_button(Rect2(248, 326, 40, 24), _turn.bind(tab, page - 1), "<")
				_button(Rect2(352, 326, 40, 24), _turn.bind(tab, page + 1), ">")
			_button(Rect2(16, 326, 120, 24), _go("title"), "Back")
		"map":
			_button(Rect2(Minimap.sheet(self).end.x + 14.0, 322, 624.0 - Minimap.sheet(self).end.x - 14.0, 26), game.resume, "Close the map")
		"sanctum":
			_wings(Rect2(16, 46, 608, 22))
			var shelf := _shelf_of(wing)
			for i in shelf.size():
				_perk(shelf[i], Rect2(16 + (i % 2) * 308, 76 + (i / 2) * 80, 300, 74))
			_button(Rect2(16, 326, 120, 24), _go("title"), "Back")
			_button(Rect2(462, 322, 162, 28), _go("heroes"), "Play")
		"settings":
			UiSettings.build(self)
		"levelup":
			_build_choices()
		"pause":
			for i in 4:
				_button(Rect2(16, 84 + i * 31, 168, 26), [game.resume, _go("settings"), game.leave, game.end_journey][i], ["Resume", "Settings", "Leave for now", "End the journey"][i])
			_button(Rect2(16, 208, 168, 26), game.change_setting.bind("speed", 1), "speed")
			for id: String in UiInfo.entries(game.sim):
				_button(UiInfo.place(self, id), inspect.bind(id), id)
		"passage":
			for i in game.sim.choices.size():
				_button(Rect2(16 + i * 205, 146, 198, 116), game.choose.bind(i), "gift%d" % i)
		"galaxy", "planet":
			UiGalaxy.build(self)
		"over", "victory":
			_button(Rect2(16, 326, 200, 26), game.begin, "Play again")
			_button(Rect2(248, 326, 144, 26), _go("sanctum"), "Sanctum")
			_button(Rect2(480, 326, 144, 26), _go("title"), "Title")
	sel = clampi(sel, 0, maxi(0, buttons.size() - 1))


func _build_choices() -> void:
	var sim: Sim = game.sim
	var n := sim.choices.size()
	if UiCards.as_rows(sim):
		for i in n:
			_button(Rect2(110, 88 + i * 62, 420, 55) if sim.choices[i].type != "leave" else Rect2(240, 96 + i * 62, 160, 26), game.choose.bind(i), "card%d" % i, UiCards.can_take(sim, i))
		return
	for i in n:
		_button(Rect2(320 - (n * 198 - 12) / 2 + i * 198, 66, 186, 226), game.choose.bind(i), "card%d" % i)
	if sim.dealt():
		_button(Rect2(170, 306, 146, 24), game.reroll, "Reroll", sim.can_reroll())
		_button(Rect2(324, 306, 146, 24), game.banish, "Banish", sim.banishes > 0)


func _shelf_of(w: int) -> Array:
	return Data.PERKS.filter(func(p: Dictionary) -> bool: return p.wing == w)


func _wings(r: Rect2) -> void:
	var n := Legacy.WINGS.size()
	var w := floorf((r.size.x - (n - 1) * 4.0) / n)
	for i in n:
		_button(Rect2(r.position + Vector2(i * (w + 4.0), 0), Vector2(w, r.size.y)), _to_wing.bind(i), Legacy.WINGS[i])


func leaf_to(i: int) -> void:
	leaf = i
	game.sfx.play("move")
	rebuild()
	sel = find(UiSettings.TABS[i])


func _to_wing(i: int) -> void:
	wing = i
	game.sfx.play("move")
	rebuild()


func _perk(perk: Dictionary, r: Rect2) -> void:
	var lvl: int = game.save.perks[perk.id]
	_button(r, game.buy.bind(perk.id), perk.id, lvl < perk.max and game.save.open_to(perk) and game.save.gold >= Save.perk_cost(perk, lvl))


## The first press on a hero picks them, the second sets out.
func _enter(id: String) -> void:
	looked = id
	if game.save.hero == id:
		game.begin()
	else:
		game.pick_hero(id)


func _turn(to_tab: int, to_page: int) -> void:
	tab = to_tab
	page = posmod(to_page, UiRecords.pages(self))
	game.sfx.play("move")
	rebuild()


# ---- drawing ---------------------------------------------------------------------------------------------------------
func _draw() -> void:
	_beat = minf(_since_drawn, 0.1)
	_since_drawn = 0.0
	Kit.fade = 1.0
	Kit.shift = Vector2.ZERO
	if screen in ["play", "levelup"] and game.sim != null and (screen == "play" or game.sim.phase == "level"):
		if screen == "play":
			ViewFinds.ways(self)
			ViewFinds.prompt(self)
		var log: Variant = Kit.log
		if screen != "play":  # what lies under the cards may be covered by them
			Kit.log = null
		_hud()
		Kit.log = log
	_draw_veil()
	if _curtain > 0.0:
		draw_rect(Rect2(Vector2.ZERO, Screen.size), Color(0.008, 0.012, 0.026, _curtain))
	Kit.fade = clampf(opened / 0.16, 0.0, 1.0) if Kit.log == null else 1.0
	Kit.shift = origin()
	home()
	_menu()
	Kit.fade = 1.0
	Kit.shift = Vector2.ZERO
	draw_set_transform(Vector2.ZERO)
	if game.save.settings.fps:
		_frame_counter()


## Back to the panel's own corner, after something was drawn turned or moved.
func home() -> void:
	draw_set_transform(origin() + Vector2(0, roundf((1.0 - Kit.fade) * 8.0)))


func _hud() -> void:
	UiHud.keys(self)


## For testing on a real device: frames each second, the worst wait in the last second, and the cost of one step.
func _frame_counter() -> void:
	var now := Time.get_ticks_msec()
	_slowest = maxi(_slowest, now - _last_frame)
	_last_frame = now
	if now - _since > 1000:
		_since = now
		_shown = "%d fps  worst %d ms  step %.1f ms  %dx%d" % [Engine.get_frames_per_second(), _slowest, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, Screen.size.x, Screen.size.y]
		_slowest = 0
	over(_shown, Vector2(Screen.size.x * 0.5, Screen.safe.end.y - 6.0), GOLD, 1, 8)


func _menu() -> void:
	match screen:
		"title":
			_title()
		"confirm":
			_confirm()
		"heroes":
			UiHeroes.draw(self)
		"records":
			UiRecords.draw(self)
		"sanctum":
			_sanctum()
		"settings":
			UiSettings.draw(self)
		"levelup":
			UiCards.draw(self)
		"pause":
			_pause()
		"map":
			Minimap.full(self)
		"passage":
			UiJourney.passage(self)
		"crossing":
			UiGalaxy.crossing(self)
		"galaxy":
			UiGalaxy.galaxy(self)
		"planet":
			UiGalaxy.planet(self)
		"over", "victory":
			UiJourney.end(self)


func _title() -> void:
	var save: Save = game.save
	var a := area()
	var x: float = (buttons[0][0] as Rect2).position.x
	_company()
	var wide := crisp(430.0 if k == 1 else 330.0, 300.0)
	var tall := wide * 92.0 / 300.0
	draw_texture_rect(LOGO, Rect2(x - wide * 0.05, a.position.y + (18.0 if k == 1 else 0.0) + sin(opened * 0.8), wide, tall), false, Kit.soft(Color.WHITE))
	if k == 1:
		t("Sixteen planets. Sixteen tyrants. One journey.", Vector2(x, 139), SOFT, 0, lead)
	for i in buttons.size():
		var label: String = buttons[i][3]
		if i == 0:
			draw_button(label, "-", 1)
		elif k > 1:
			draw_button(label)
		else:
			_door(label)
	if not save.journey.is_empty():
		var r: Rect2 = buttons[0][0]
		var from := Vector2(r.end.x + 12, r.position.y + (4.0 if k == 1 else 8.0))
		t("%s, level %d" % [Data.CHARACTERS[save.journey.hero].name, save.journey.level], from, Color.WHITE, 0, body, 1)
		t("Waits in %s" % game.whereabouts(), from + Vector2(0, body * 1.4), SOFT, 0, fine)
	if save.has_progress():
		var facts := [["Relics", thousands(save.gold)], ["Journeys won", str(save.journeys)], ["Achievements", "%d of %d" % [save.achieved.size(), Data.ACHIEVEMENTS.size()]]]
		var right := a.end.x - (16.0 if k == 1 else 4.0)
		var y := a.end.y - (24.0 if k == 1 else 16.0)
		for i in range(2, -1, -1):
			var w := maxf(Kit.width(facts[i][0], fine), Kit.width(facts[i][1], lead, 1))
			t(facts[i][0], Vector2(right - w, y - fine - 4.0), DIM, 0, fine)
			t(facts[i][1], Vector2(right - w, y), GOLD if i == 0 else BONE, 0, lead, 1)
			right -= w + 20.0
	if k == 1:
		t("WASD moves    The mouse aims, weapons fire    Space dashes    F uses    Q unleashes    Tab opens the map", Vector2(44, 342), DIM, 0, fine)
	if save.was_damaged:
		t("The save file was damaged. A copy was kept and a new one started.", Vector2(a.end.x - 6.0, a.position.y + 6.0), RED, 2, fine)


## An entry of the title screen: a name, lit from the left when it is selected.
func _door(label: String) -> void:
	var r := rect(label)
	var lit: float = _heat.get(label, 0.0)
	if lit > 0.0:
		Kit.shade(self, r.grow_individual(8, 0, 40, 0), Color(TEAL, 0.55 * lit), 1)
		draw_rect(Rect2(r.position + Vector2(-8, 0), Vector2(2, r.size.y)), Kit.soft(CYAN, lit))
	t(label, r.position + Vector2(2.0 + 5.0 * lit, r.size.y * 0.5 - lead * Kit.CAP * 0.5), SOFT.lerp(Color.WHITE, lit), 0, lead, 1)


## The heroes, standing under the eclipse. Those who have not joined yet are shadows.
func _company() -> void:
	var ids := Data.CHARACTERS.keys()
	var mid := Vector2(Screen.size.x * 0.735, Screen.size.y * 0.36) - origin()
	var boss: String = Data.STAGES[int(opened / 7.0) % Data.STAGES.size()].boss
	var seen := sin(fmod(opened, 7.0) / 7.0 * PI)
	sprite(boss, mid, 2, int(opened * 3.0) % 4, Color(0.34, 0.26, 0.55, 0.9 * seen), 1.0)
	var from := 0.0  # clear of whatever can be pressed
	for b: Array in buttons:
		from = maxf(from, b[0].end.x + 24.0)
	var gap := minf(38.0, (area().end.x - 18.0 - from) / 7.0)
	var row := clampf(mid.x, from + gap * 3.5, area().end.x - 18.0 - gap * 3.5)
	for i in ids.size():  # those of the far worlds stand behind
		var j := (i + 8) % ids.size()
		var front := j < 8
		var x := j % 8 - 3.5
		var at := Vector2(row, mid.y) + Vector2(x * gap * (1.0 if front else 0.94), (118.0 if front else 82.0) + absf(x) * -5.0)
		var here: bool = game.save.unlocked(ids[j])
		var c: Color = Data.CHARACTERS[ids[j]].color
		Kit.glow(self, at + Vector2(0, 8), 26.0, Color(c, 0.3 if here else 0.07), 0.5)
		sprite(ids[j], at, 2, int(opened * 2.0 + j * 0.5) % 2, (Color.WHITE if front else Color(0.78, 0.8, 0.9)) if here else Color(0.1, 0.13, 0.2), 1.0)


func _confirm() -> void:
	var a := area()
	var mid := floorf(a.get_center().x)
	var r := rect(game.asked.no).merge(rect(game.asked.yes))
	var box := Rect2(r.position.x - 24.0, r.position.y - 104.0, r.size.x + 48.0, r.size.y + 124.0)
	Kit.halo(self, box, Color(0, 0, 0, 0.5), 24.0)
	panel(box, GOLD)
	t(game.asked.title, Vector2(mid, box.position.y + 20.0), Color.WHITE, 1, head + 2, 2)
	lines(game.asked.line, Vector2(mid, box.position.y + 48.0), box.size.x - 40.0, 3, SOFT, 1, lead)
	draw_button(game.asked.no)
	draw_button(game.asked.yes, "-", 2 if game.asked.yes in ["Erase", "End it", "Start anew"] else 0)


## One of a row of tabs, lit when it is the open one.
func chip(label: String, on: bool) -> void:
	var r := rect(label)
	surface(r, CYAN, _heat.get(label, 0.0))
	if on:
		Kit.fill(self, Kit.shape(r, 6.0), Color(TEAL, 0.7), Color(TEAL.darkened(0.55), 0.85))
		draw_rect(Rect2(r.position.x + 6, r.end.y - 2, r.size.x - 6, 2), Kit.soft(CYAN))
	fit(label, r.get_center() - Vector2(0, lead * 0.35), r.size.x - 10.0, Color.WHITE if on else SOFT, 1, lead, 1)


func _sanctum() -> void:
	var a := area()
	header("The Sanctum", "What you buy here with relics stays with every hero, on every journey." if k == 1 else "")
	var purse := thousands(game.save.gold)
	var end := Vector2(a.end.x - (16.0 if k == 1 else 4.0), a.position.y + (14.0 if k == 1 else 6.0))
	t(purse, end, GOLD, 2, head, 2)
	icon("relic", end - Vector2(Kit.width(purse, head, 2) + 22.0, 3.0), 16.0)
	for i in Legacy.WINGS.size():
		chip(Legacy.WINGS[i], i == wing)
	for perk: Dictionary in _shelf_of(wing):
		var lvl: int = game.save.perks[perk.id]
		var open: bool = game.save.open_to(perk)
		var r := rect(perk.id)
		var ok: bool = buttons[find(perk.id)][2]
		var full: bool = lvl >= perk.max
		var lit: float = _heat.get(perk.id, 0.0)
		surface(r, CYAN, lit if ok else lit * 0.4)
		if _hit.has(perk.id):
			Kit.fill(self, Kit.shape(r), Color(GOLD, 0.4 * _hit[perk.id]), Color(GOLD, 0.1 * _hit[perk.id]))
		var mid := Vector2(r.position.x + 34.0, r.get_center().y)
		gem(perk.id if open else "lock", mid, 22.0, GOLD if full else CYAN, 0.4 + 0.6 * lit if ok or full else 0.0, Color.WHITE if ok or lvl > 0 else Color(0.7, 0.74, 0.8))
		var x := r.position.x + 68.0
		var y := r.get_center().y - lead * 1.75
		fit(perk.name, Vector2(x, y), r.end.x - x - 62.0, Color.WHITE if ok or lvl > 0 else SOFT, 0, lead, 1)
		fit(perk.desc, Vector2(x, y + lead * 1.4), r.end.x - x - 62.0, SOFT)
		Kit.pips(self, Vector2(x, y + lead * 1.4 + body * 1.35), lvl, perk.max, GOLD if full else CYAN, Vector2(13, 4))
		if not open:
			var on: Dictionary = Data.PERKS.filter(func(p: Dictionary) -> bool: return p.id == perk.needs[0])[0]
			fit("Needs %s %d" % [on.name, perk.needs[1]] if on.max > 1 else "Needs %s" % on.name, Vector2(r.end.x - 10, r.position.y + 7.0), r.size.x * 0.4, Color("ffb86b"), 2, fine)
		elif full:
			t("Complete", Vector2(r.end.x - 10, r.get_center().y - 3.0), GOLD, 2, fine, 1)
		else:
			var cost := str(Save.perk_cost(perk, lvl))
			t(cost, Vector2(r.end.x - 12, r.get_center().y - 4.0), GOLD if ok else DIM, 2, lead, 1)
			icon("relic", Vector2(r.end.x - 32.0 - Kit.width(cost, lead, 1), r.get_center().y - 8.0), 16.0, Color.WHITE if ok else Color(0.6, 0.6, 0.66))
	draw_button("Back")
	draw_button("Play", "-", 1)


func _volume(at: Vector2, level: int) -> void:
	for i in 10:
		var tall := 5.0 + i * 0.9
		var r := Rect2(at + Vector2(i * 10, 8.0 - tall * 0.5), Vector2(7, tall))
		draw_rect(r, Kit.soft(CYAN.lerp(Color.WHITE, i * 0.03) if i < level else Kit.EMPTY))


func _pause() -> void:
	t("Paused", Vector2(16, 18), Color.WHITE, 0, grand, 2)
	fit(game.sim.task.get("name", game.sim.stage.name), Vector2(16, 44), 170.0, CYAN, 0, lead, 1)
	if not game.sim.task.is_empty():
		fit(game.sim.stage.name, Vector2(16, 59), 170.0, DIM, 0, fine)
	for i in 4:
		draw_button(buttons[i][3], "-", [1, 0, 0, 2][i])
	draw_button("speed", "Game speed  " + UiSettings.choices("speed")[game.save.settings.speed], 0)
	lines("If you leave, the journey waits beyond the gate." if game.sim.way_open else "If you leave, the journey waits at the start of this level.", Vector2(16, 241), 168.0, 3, DIM, 0, fine)
	Kit.glow(self, Vector2(52, 300), 56.0, Color(game.sim.hero.color, 0.3), 0.7)
	sprite(game.sim.hero_id, Vector2(52, 292), 2, stride(), Color.WHITE, 1.67)
	t(game.sim.hero.name, Vector2(98, 278), Color.WHITE, 0, lead, 1)
	t("Level %d" % game.sim.level, Vector2(98, 293), game.sim.hero.color, 0, body, 1)
	t("%d of %d health" % [ceili(game.sim.hp), roundi(game.sim.max_hp)], Vector2(98, 306), SOFT, 0, fine)
	var on: String = buttons[sel][3] if sel < buttons.size() else ""
	on = on if on.contains(":") else about
	if on == "" or Kit.log == null:  # when the words are checked, only those that can be seen
		UiJourney.build(self, UiInfo.panel(self))
	if on != "":
		UiInfo.draw(self, on)
	else:
		t("Point at a weapon or a discipline to read about it", Vector2(412, 351), DIM, 1, fine)
