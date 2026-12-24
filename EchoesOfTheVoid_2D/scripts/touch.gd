class_name Touch
extends Node2D
## The controls of a phone or tablet: a stick that appears under the left thumb, Dash, the ultimate and Pause.
## Each finger is followed by its number, so thumbs never disturb each other.

const REACH := 34.0  # how far the stick travels
const FLICK := 26.0  # a swipe this long on the right side dashes that way

var game: Node  # main.gd
var move := Vector2.ZERO
var _stick := -1  # the finger on the stick
var _from := Vector2.ZERO
var _at := Vector2.ZERO
var _flicks := {}  # finger -> where it landed
var _pressed := {}  # finger -> button name


func dash_at() -> Vector2:
	return Screen.safe.end - Vector2(48, 46)


func ult_at() -> Vector2:
	return Screen.safe.end - Vector2(124, 34)


func pause_box() -> Rect2:
	return Rect2(Screen.safe.end.x - 46.0, Screen.safe.position.y + 6.0, 46, 44)


func release() -> void:
	move = Vector2.ZERO
	_stick = -1
	_flicks.clear()
	_pressed.clear()
	queue_redraw()


func press(finger: int, at: Vector2) -> void:
	if pause_box().grow(4.0).has_point(at):
		game.pause()
	elif Minimap.rect(game.ui).grow(3.0).has_point(at):
		game.chart()
	elif at.distance_to(dash_at()) < 42.0:
		_pressed[finger] = "dash"
		game.act("dash")
	elif at.distance_to(ult_at()) < 34.0:
		_pressed[finger] = "ult"
		game.act("ult")
	elif _offered(at):
		game.act("use")
	elif at.x < Screen.size.x * 0.5:
		if _stick < 0:
			_stick = finger
			_from = at
			_at = at
	else:
		_flicks[finger] = at


## Whether this finger landed on the thing the hero could use, or on the line above it.
func _offered(at: Vector2) -> bool:
	var it: Dictionary = game.sim.offer()
	if it.is_empty():
		return false
	var there: Vector2 = game.view.p(it.pos) - game.view._cam
	return Rect2(there - Vector2(74, 62), Vector2(148, 88)).has_point(at)


func drag(finger: int, at: Vector2) -> void:
	if finger == _stick:
		_at = at
		if _from.distance_to(at) > REACH:  # the base follows a thumb that wanders
			_from = at + (_from - at).normalized() * REACH
		var pull := (at - _from) / REACH
		move = Vector2.ZERO if pull.length() < 0.18 else pull.limit_length(1.0)
		if move.length() > 0.75:  # near the rim is full speed, as with a key
			move = move.normalized()
	elif _flicks.has(finger) and at.distance_to(_flicks[finger]) > FLICK:
		game.act("dash", at - _flicks[finger])
		_flicks.erase(finger)


func lift(finger: int) -> void:
	if finger == _stick:
		_stick = -1
		move = Vector2.ZERO
	_flicks.erase(finger)
	_pressed.erase(finger)


func _process(_dt: float) -> void:
	queue_redraw()


func _draw() -> void:
	var sim: Sim = game.sim
	if sim == null or game.ui.screen != "play":
		return
	Kit.fade = 1.0
	var base := _from if _stick >= 0 else Vector2(Screen.safe.position.x + 62.0, Screen.safe.end.y - 58.0)
	var strong := 1.0 if _stick >= 0 else 0.5
	draw_circle(base, REACH + 8.0, Color(0.02, 0.04, 0.08, 0.35 * strong), true, -1.0, true)
	draw_arc(base, REACH + 8.0, 0.0, TAU, 48, Color(Ui.CYAN, 0.45 * strong), 1.5, true)
	for i in 4:  # which ways there are
		var d := Vector2.from_angle(i * PI / 2.0)
		var tip := base + d * (REACH + 3.0)
		draw_colored_polygon(PackedVector2Array([tip, tip - d * 5.0 + d.orthogonal() * 4.0, tip - d * 5.0 - d.orthogonal() * 4.0]), Color(Ui.CYAN, 0.5 * strong))
	var knob := _at if _stick >= 0 else base
	if _stick >= 0:
		Kit.glow(self, knob, 32.0, Color(Ui.CYAN, 0.5))
	draw_circle(knob, 15.0, Color(Ui.CYAN, 0.6 * strong), true, -1.0, true)
	draw_arc(knob, 15.0, 0.0, TAU, 32, Color(1, 1, 1, 0.7 * strong), 1.0, true)
	var ready := sim.dashes > 0
	var fill := 1.0 if sim.dashes >= sim.hero.dashes else 1.0 - sim.dash_cd / sim.dash_cooldown()
	_button(dash_at(), 34.0, "Dash", Ui.CYAN, ready, fill, _pressed.values().has("dash"), 14)
	for i in sim.hero.dashes if sim.hero.dashes > 1 else 0:
		draw_circle(dash_at() + Vector2(-5 + i * 10, 14), 3.0, Ui.CYAN if i < sim.dashes else Color(Ui.DIM, 0.5), true, -1.0, true)
	var full := sim.reso >= 100.0
	if full:
		Kit.glow(self, ult_at(), 46.0 + 4.0 * sin(game.view.clock * 7.0), Color(Ui.GOLD, 0.6))
	_button(ult_at(), 27.0, "Ult" if full else "%d%%" % int(sim.reso), Ui.GOLD, full, sim.reso / 100.0, _pressed.values().has("ult"), 14 if full else 11)
	var box := pause_box().grow(-3.0)
	Kit.fill(self, Kit.shape(box), Color(0.07, 0.11, 0.18, 0.8), Color(0.02, 0.035, 0.06, 0.8))
	for x: float in [-7.0, 3.0]:
		draw_rect(Rect2(box.get_center() + Vector2(x, -8), Vector2(4, 16)), Ui.BONE)


func _button(at: Vector2, r: float, text: String, color: Color, ready: bool, fill: float, down: bool, size: int) -> void:
	draw_circle(at, r, Color(color.darkened(0.35), 0.8) if down else Color(0.02, 0.04, 0.08, 0.66), true, -1.0, true)
	if ready:
		Kit.glow(self, at, r, Color(color, 0.28))
	draw_arc(at, r - 1.0, 0.0, TAU, 48, Color(color, 0.25), 1.5, true)
	if fill > 0.0:
		draw_arc(at, r - 1.0, -PI / 2.0, -PI / 2.0 + TAU * clampf(fill, 0.0, 1.0), 48, Color(color, 1.0 if ready else 0.6), 2.5, true)
	Kit.write(self, text, at - Vector2(0, size * 0.35), Color.WHITE if ready else Ui.SOFT, size, 1, 2, true)
