class_name Cosmos
extends Node2D
## What lies behind the menus: the galaxy, drifting stars and the eclipse of the title. Drawn on the world's own small picture,
## so it is pixel art like the rest of the world, and it moves from one screen's view to the next instead of cutting.

const BACK := preload("res://assets/art/galaxy.png")
const SHIP := preload("res://assets/art/ship.png")

var clock := 0.0
var tint := Color("2a8fb0")
var sun := Vector2(0.75, 0.38)  # where the eclipse stands, in 0..1 of the picture
var reach := 74.0  # its size
var hush := 0.0  # how far the stars step back behind words
var calm := 0.0
var _want := [tint, sun, reach]
var _stars: Array[Vector3] = []


func _init() -> void:
	var roll := RandomNumberGenerator.new()
	roll.seed = 11
	for i in 90:
		_stars.append(Vector3(roll.randf(), roll.randf(), roll.randf()))


func turn_to(to_tint: Color, to_sun: Vector2, to_reach: float, at_once: bool = false) -> void:
	_want = [to_tint, to_sun, to_reach]
	if at_once:
		tint = to_tint
		sun = to_sun
		reach = to_reach


func _process(dt: float) -> void:
	if not visible:
		return
	clock += dt
	var k := 1.0 - exp(-5.0 * dt)
	tint = tint.lerp(_want[0], k)
	sun = sun.lerp(_want[1], k)
	reach = lerpf(reach, _want[2], k)
	hush = lerpf(hush, calm, k)
	queue_redraw()


func _draw() -> void:
	var was := Kit.fade
	Kit.fade = 1.0
	var size := Screen.size
	draw_texture_rect_region(BACK, Rect2(Vector2.ZERO, size), Rect2(((BACK.get_size() - size) * 0.5).floor(), size))
	for s in _stars:
		var at := Vector2(fposmod(s.x * (size.x + 20.0) - clock * (1.5 + s.z * 7.0), size.x + 20.0) - 10.0, s.y * size.y)
		var light := (0.25 + 0.75 * s.z) * (0.7 + 0.3 * sin(clock * (0.8 + s.z * 2.0) + s.x * 40.0))
		draw_rect(Rect2(at.round(), Vector2.ONE * (2.0 if s.z > 0.93 else 1.0)), Color(0.78, 0.9, 1.0, light))
	if hush > 0.01:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.016, 0.028, 0.06, 0.66 * hush))
	Kit.glow(self, size * Vector2(0.12, 0.95) + Vector2(sin(clock * 0.13) * 24.0, 0), 330.0, Color(tint, 0.17), 0.7)
	Kit.glow(self, size * Vector2(0.95, 0.1) + Vector2(0, cos(clock * 0.1) * 20.0), 300.0, Color(0.45, 0.25, 0.8, 0.15), 0.8)
	if reach > 2.0:
		_eclipse(size * sun)
	Kit.fill(self, PackedVector2Array([Vector2(0, size.y - 90), Vector2(size.x, size.y - 90), size, Vector2(0, size.y)]), Color(0.01, 0.015, 0.035, 0.0), Color(0.01, 0.015, 0.035, 0.75))
	Kit.fade = was


func _eclipse(at: Vector2) -> void:
	at = at.round()
	var breath := 1.0 + 0.025 * sin(clock * 0.9)
	Kit.glow(self, at, reach * 3.4 * breath, Color(0.42, 0.25, 0.75, 0.42))
	Kit.glow(self, at, reach * 2.1 * breath, Color(tint, 0.5))
	for i in 14:  # rays, turning slowly
		var a := i * TAU / 14.0 + clock * 0.035 + sin(i * 5.0) * 0.12
		var far := reach * (1.55 + 0.35 * sin(i * 3.7 + clock * 0.4))
		var side := Vector2.from_angle(a + PI / 2.0) * reach * 0.075
		var foot := at + Vector2.from_angle(a) * reach * 0.96
		draw_polygon(PackedVector2Array([foot + side, at + Vector2.from_angle(a) * far, foot - side]), PackedColorArray([Color(1.0, 0.86, 0.62, 0.22), Color(0.6, 0.6, 1.0, 0.0), Color(1.0, 0.86, 0.62, 0.22)]))
	Kit.glow(self, at, reach * 1.28 * breath, Color(1.0, 0.88, 0.66, 0.95))
	draw_circle(at, reach, Color(0.008, 0.01, 0.022))
	var from := -2.5 + sin(clock * 0.2) * 0.15
	for band: Array in [[2.6, 3.0, Color("ffd993")], [1.7, 1.0, Color("fff6df")]]:  # the bright limb
		draw_arc(at, reach - 1.0, from - band[0] * 0.5, from + band[0] * 0.5, 64, band[2], band[1])
	draw_arc(at, reach - 1.0, from + PI - 1.0, from + PI + 1.0, 48, Color(tint.lightened(0.35), 0.55), 1.0)
	for i in 3:  # the streak across it, as in the logo
		var w: float = reach * [2.1, 1.6, 1.1][i] * breath
		draw_polygon(PackedVector2Array([at + Vector2(-w, 0), at + Vector2(0, -1.5), at + Vector2(w, 0), at + Vector2(0, 1.5)]), PackedColorArray([Color(1, 0.8, 0.5, 0), Color(1, 0.9, 0.7, 0.5), Color(1, 0.8, 0.5, 0), Color(1, 0.9, 0.7, 0.5)]))
