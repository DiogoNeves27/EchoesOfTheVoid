class_name Atlas
extends AtlasFar
## Draws up a map from a seed: where the ground is solid, sunken or dangerous. Each world has three layouts that play
## differently, and every one of them keeps what makes that world itself. No pictures here: World reads the solids, Ground paints.


## Clears a way through a layer.
func _clear_way(layer: PackedByteArray, line: PackedVector2Array, half: float, rough: float = 0.0) -> void:
	_run(layer, line, half, rough, 0)


## A wall along a line of the grid with one or two doors in it.
func _screen(from: Vector2, length: float, flat: bool, doors: int) -> void:
	var gaps := []
	for i in doors:
		gaps.append(_snap(length * (i + 0.5) / doors + _f(-0.16, 0.16) * length / doors) - 100.0)
	var at := 0.0
	for gap: float in gaps + [length]:
		if gap - at > 60.0:
			_wall(Rect2(from + (Vector2(at, -20) if flat else Vector2(-20, at)), Vector2(gap - at, 40) if flat else Vector2(40, gap - at)))
		at = gap + 200.0


# ---- Drowned Temple --------------------------------------------------------------------------------------------------
## The flood: courts that stand out of the water, joined by causeways.
func _ruins_two() -> void:
	low.fill(1)
	var half := Vector2(_pick([560.0, 640.0]), _pick([400.0, 440.0]))
	var hall := Rect2(start - half, half * 2.0)
	_box(low, hall, 0)
	_box(area, hall)
	var court := Vector2(_pick([720.0, 800.0]), _pick([520.0, 600.0]))
	var ends := [Vector2(520, 420), Vector2(field.x - 520, 420), Vector2(field.x - 520, field.y - 420), Vector2(520, field.y - 420)]
	for c: Vector2 in ends:
		_box(low, Rect2((c - court * 0.5).snapped(Vector2(40, 40)), court), 0)
	for i in 4:  # the outer way round; each side may have a bay built on it
		var a: Vector2 = ends[i]
		var b: Vector2 = ends[(i + 1) % 4]
		_clear_way(low, PackedVector2Array([a, b]), 140.0)
		var mid := (a + b) * 0.5
		_clear_way(low, PackedVector2Array([start, mid]), 130.0)
		if _coin(0.6):
			_box(low, Rect2((mid - Vector2(260, 200)).snapped(Vector2(40, 40)), Vector2(520, 400)), 0)
	if _coin():
		for i in 4:
			_clear_way(low, PackedVector2Array([start, ends[i]]), 100.0)
	_box(low, Rect2(0, 0, field.x, EDGE), 1)
	for c: Vector2 in ends:  # what is left of the chapels
		var s := (start - c).sign()
		_wall(Rect2(c.x - court.x * 0.5 + 40.0, c.y - s.y * (court.y * 0.5 - 60.0) - 20.0, court.x - 80.0, 40.0))
		if _coin(0.7):
			_wall(Rect2(c.x - s.x * (court.x * 0.5 - 60.0) - 20.0, c.y - 100.0, 40.0, 200.0))
		_put("shelf", c + Vector2(_f(-140, 140), -s.y * 120.0))
		_put(_pick(["crystal", "statue"]), c + Vector2(s.x * 120.0, s.y * 90.0))
	for at: Vector2 in _mirror(start + half * Vector2(0.62, 0.6)):
		_put("pillar", at)
	for at: Vector2 in _mirror(start + Vector2(half.x * 0.3, half.y - 70.0)):
		_put("obelisk", at)
	_scatter("rubble", 6)
	_scatter("pillar", 5)
	stamps += [["seal", start, 0.0, 1.0], ["colossus", ends[_i(0, 3)], _f(0.0, TAU), 1.0], ["fissure", start + Vector2(_f(-300, 300), 0), _f(-0.8, 0.8), 1.0]]
	_seal(low)
	_shrines()


## The archive: one great building of rooms and doors. Close fighting, with corners to turn.
func _ruins_three() -> void:
	var xs := [40.0, _snap(_f(680, 800)), _snap(_f(1160, 1240)), _snap(_f(1960, 2040)), _snap(_f(2400, 2520)), field.x - 40.0]
	var ys := [40.0, _snap(_f(680, 760)), _snap(_f(1640, 1720)), field.y - 40.0]
	_box(area, Rect2(xs[2], ys[1], xs[3] - xs[2], ys[2] - ys[1]))
	for i in range(1, 5):
		for j in 3:
			if (i == 2 or i == 3) and j != 1 and _coin(0.35):
				continue  # some walls have fallen
			_screen(Vector2(xs[i], ys[j] + 20.0), ys[j + 1] - ys[j] - 40.0, false, 2 if ys[j + 1] - ys[j] > 800.0 else 1)
	for j in range(1, 3):
		for i in 5:
			if _coin(0.22):
				continue
			_screen(Vector2(xs[i] + 20.0, ys[j]), xs[i + 1] - xs[i] - 40.0, true, 2 if i == 2 else 1)
	for i in 5:
		for j in 3:
			if i == 2 and j == 1:
				continue
			var room := Rect2(xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j])
			match _i(0, 3):
				0:  # a pool in the middle of the room
					var size := (room.size * 0.34).snapped(Vector2(80, 80))
					_box(low, Rect2((room.get_center() - size * 0.5).snapped(Vector2(40, 40)), size))
				1:
					for s: float in [-1.0, 1.0]:
						_put("shelf", room.get_center() + Vector2(0, s * room.size.y * 0.26))
				2:
					_put("statue", room.get_center())
				_:
					_put("crystal", room.get_center() + Vector2(_f(-60, 60), _f(-60, 60)))
	for at: Vector2 in _mirror(start + Vector2(250, 290)):
		_put("pillar", at)
	_scatter("rubble", 7)
	_scatter("obelisk", 3)
	stamps += [["seal", start, 0.0, 1.0], ["colossus", Vector2(start.x, 380), _f(0.0, TAU), 1.0], ["way", Vector2(start.x, field.y - 400), 0.0, 1.0]]
	_seal(high)
	_shrines()


# ---- Rime Expanse ----------------------------------------------------------------------------------------------------
## The pass: a frozen river at the bottom of a valley, with side valleys to duck into.
func _rime_two() -> void:
	high.fill(1)
	var tilt: float = _pick([-1.0, 1.0])
	var line := PackedVector2Array([Vector2(120, start.y - tilt * _f(420, 700)), Vector2(860, start.y - tilt * _f(260, 460)), start, Vector2(2340, start.y + tilt * _f(260, 460)), Vector2(field.x - 120, start.y + tilt * _f(420, 700))])
	_clear_way(high, line, 390.0, 60.0)
	for i in 4:  # valleys off the pass, some joined behind the ridge
		var s: float = 1.0 if i % 2 == 0 else -1.0
		var from: Vector2 = line[1 if i < 2 else 3]
		var to := Vector2(from.x + _f(-260, 260), start.y + s * _f(720, 860))
		_clear_way(high, _wander(from, to, 3, 80.0), 170.0, 30.0)
		_oval(high, to, Vector2(_f(380, 520), _f(260, 320)), 0.2, 0)
		if i >= 2 and _coin(0.75):
			_clear_way(high, _wander(to, Vector2(line[1].x, to.y), 4, 90.0), 150.0, 24.0)
	for q: Array in _along(line, 620.0):
		zones.append({"kind": "ice", "pos": q[0] + Vector2(_f(-60, 60), _f(-90, 90)), "rx": _f(260, 380), "ry": _f(130, 210)})
	stamps.append(["leviathan", start + Vector2(_f(-200, 200), _f(-60, 60)), _f(-0.3, 0.3), 0.36])
	for i in _i(2, 3):  # crevasses across the pass, always with a snow bridge
		var at: Vector2 = line[1].lerp(line[3], (i + 0.5) / 3.0) if i != 1 else line[_pick([1, 3])]
		if at.distance_to(start) < 420.0:
			continue
		var cut := PackedVector2Array([at + Vector2(_f(-60, 60), -420), at + Vector2(_f(-60, 60), 420)])
		_run(low, cut, 56.0, 14.0)
		for y: float in [_f(-240, -120), _f(120, 240)]:
			_oval(low, at + Vector2(0, y), Vector2(130, 120), 0.0, 0)
	var base: Vector2 = line[1] + Vector2(_f(-60, 60), 0)
	_oval(low, base, Vector2(440, 330), 0.0, 0)
	_oval(high, base, Vector2(500, 380), 0.0, 0)
	stamps.append(["yard", base, 0.0, 1.0])
	_roof(0, (base + Vector2(-400 if _coin() else 40, -300)).round())
	_roof(1, (base + Vector2(210 if _coin() else -390, 40)).round())
	_put("dish", base + Vector2(-60, 200), 10.0)
	_put("crate", base + Vector2(90, 60), 10.0)
	_scatter("icerock", _i(6, 9))
	_scatter("icespire", _i(9, 13))
	_seal(high)
	_shrines()


## The broken shelf: floes of ice over black water, with snow bridges between them.
func _rime_three() -> void:
	low.fill(1)
	var floes := [[start, Vector2(_f(560, 660), _f(420, 500))]]
	var n := _i(6, 7)
	var turn := _f(0, TAU)
	for i in n:
		var a := turn + i * TAU / n + _f(-0.12, 0.12)
		floes.append([start + Vector2(cos(a) * _f(1020, 1140), sin(a) * _f(740, 820)), Vector2(_f(430, 520), _f(330, 400))])
	for f: Array in floes:
		_oval(low, f[0], f[1], 0.16, 0)
	for i in n:
		if _coin(0.75):
			_clear_way(low, PackedVector2Array([floes[1 + i][0], floes[1 + (i + 1) % n][0]]), 120.0, 16.0)
		if i % 2 == 0 or _coin(0.4):
			_clear_way(low, PackedVector2Array([start, floes[1 + i][0]]), 130.0, 16.0)
	for i in nx:
		low[i] = 1
		low[(ny - 1) * nx + i] = 1
	zones.append({"kind": "ice", "pos": start + Vector2(_f(-160, 160), _f(-100, 100)), "rx": _f(330, 420), "ry": _f(220, 280)})
	for i in _i(4, 6):
		var f: Array = floes[1 + i % n]
		zones.append({"kind": "ice", "pos": f[0] + Vector2(_f(-80, 80), _f(-60, 60)), "rx": _f(200, 300), "ry": _f(120, 200)})
	stamps.append(["leviathan", start, _f(-0.4, 0.4), 0.36])
	var base: Vector2 = floes[_i(1, n)][0]
	stamps.append(["yard", base, 0.0, 1.0])
	_roof(1, (base + Vector2(-230, -130)).round())
	_roof(2, (base + Vector2(60, -20)).round())
	for i in range(1, n + 1):
		_put(_pick(["icespire", "dish"]), floes[i][0] + Vector2(_f(-190, 190), _f(-150, 150)), 30.0)
	_scatter("icerock", _i(5, 8))
	_scatter("icespire", _i(6, 9))
	_seal(low)
	_shrines()


# ---- Sunscar Waste ---------------------------------------------------------------------------------------------------
## The slots: a field of mesas with corridors between them. The sand gives way where they meet.
func _dunes_two() -> void:
	var cols := 5
	var rows := 4
	for i in cols:
		for j in rows:
			var c := Vector2((i + 0.5) / cols * field.x + (90.0 if j % 2 else -90.0), (j + 0.5) / rows * field.y) + Vector2(_f(-40, 40), _f(-30, 30))
			if c.distance_to(start) > 420.0 and _coin(0.86):
				_oval(high, c, Vector2(_f(150, 215), _f(120, 175)), 0.24)
	_oval(high, start, Vector2(430, 330), 0.0, 0)
	var wreck := _quarter(_i(0, 3)).lerp(start, 0.1)
	_oval(high, wreck, Vector2(640, 280), 0.0, 0)
	stamps.append(["debris", wreck, 0.0, 1.0])
	var x := -480.0
	for i: int in _shuffled([0, 1, 2]):
		var r := Rect2((wreck + Vector2(x, _f(-70, 0))).round(), [Vector2(420, 160), Vector2(300, 140), Vector2(160, 100)][i])
		walls.append(r)
		roofs.append(["hull%d" % i, r, 0])
		x += r.size.x + 100.0
	for i in 6:  # hermits' domes in the lee of the rock
		var at := Vector2(_f(300, 2900), _f(300, 2100)).round()
		if _free(Rect2(at, Vector2.ZERO).grow(100.0), 80.0):
			_round("dome_dunes", at, 100.0)
			_put("mast", at + Vector2(_pick([-150.0, 150.0]), _f(-40, 40)))
	stamps.append(["leviathan_bone", start + Vector2(_f(-200, 200), _f(-60, 60)), _f(0, TAU), 0.62])
	_scatter("ribs", _i(3, 4))
	_scatter("crate", 4)
	_seal(high)
	for at: Vector2 in _spots(_i(7, 9), 130.0, 400.0, 360.0):
		_zone("sink", at, _pick([110.0, 130.0]))
	_shrines()


## The dead sea: wide open, a town on each shore and a road of bones across the middle.
func _dunes_three() -> void:
	var tall := _coin()
	for i in 6:
		var at := Vector2(_f(0, field.x), _pick([0.0, field.y])) if i % 2 == 0 else Vector2(_pick([0.0, field.x]), _f(0, field.y))
		_oval(high, at, Vector2(_f(200, 380), _f(150, 280)))
	for s: float in [-1.0, 1.0]:
		var town := start + (Vector2(_f(-300, 300), s * 760.0) if tall else Vector2(s * 1120.0, _f(-240, 240)))
		_oval(high, town, Vector2(520, 380), 0.0, 0)
		_oval(area, town, Vector2(500, 330), 0.25)
		for i in 6:
			var a := i * TAU / 6.0 + _f(-0.2, 0.2)
			var r: float = _pick([100.0, 120.0, 140.0])
			var at := (town + Vector2(cos(a) * 340.0, sin(a) * 235.0)).round()
			if _free(Rect2(at, Vector2.ZERO).grow(r), 40.0):
				_round("dome_dunes", at, r)
		var hut := Rect2((town - Vector2(100, 60)).round(), Vector2(200, 120))
		if _free(hut, 50.0):
			walls.append(hut)
			roofs.append(["hut", hut, 0])
		_put("mast", town + Vector2(_pick([-190.0, 190.0]), 30), 20.0)
	for i in 3:
		stamps.append(["leviathan_bone", start + (Vector2((i - 1) * 900.0, _f(-80, 80)) if tall else Vector2(_f(-80, 80), (i - 1) * 640.0)), _f(0, TAU), 0.5])
	for i in _i(3, 5):
		_oval(high, start + Vector2.from_angle(_f(0, TAU)) * Vector2(_f(620, 900), _f(460, 640)), Vector2(_f(80, 130), _f(80, 120)))
	_scatter("ribs", _i(6, 8))
	_scatter("mast", 3)
	_scatter("crate", 4)
	_seal(high)
	for at: Vector2 in _spots(_i(8, 10), 150.0, 360.0, 330.0):
		_zone("sink", at, _pick([110.0, 130.0, 150.0]))
	_shrines()


# ---- Vanta City ------------------------------------------------------------------------------------------------------
## The boulevard: two lanes run close on either side of a long narrow square.
func _city_two() -> void:
	var y: float = _pick([_snap(_f(520, 640)), _snap(_f(1760, 1880))])
	_streets([_snap(start.x - _f(560, 640)), _snap(start.x + _f(560, 640))], [y], 3)


## The interchange: five lanes, small blocks, and open shafts round a sunken square.
func _city_three() -> void:
	_streets([_snap(_f(480, 560)), _snap(_f(1000, 1080)), _snap(_f(2200, 2320))], [_snap(_f(640, 720)), _snap(_f(1720, 1800))], 4)


# ---- Verdant Deep ----------------------------------------------------------------------------------------------------
## Canopy with clearings: the trees leave rooms and paths, and no way to see what is coming.
func _bloom_two() -> void:
	high.fill(1)
	var rooms := [start]
	_oval(high, start, Vector2(_f(480, 560), _f(360, 420)), 0.18, 0)
	var n := _i(8, 9)
	var turn := _f(0, TAU)
	for i in n:
		var a := turn + i * TAU / n + _f(-0.1, 0.1)
		var c := start + Vector2(cos(a) * _f(1000, 1160), sin(a) * _f(680, 800))
		rooms.append(c)
		_oval(high, c, Vector2(_f(380, 500), _f(290, 370)), 0.22, 0)
	for i in n:
		_clear_way(high, _wander(rooms[1 + i], rooms[1 + (i + 1) % n], 3, 60.0), 130.0, 20.0)
		if i % 2 == 0:
			_clear_way(high, _wander(start, rooms[1 + i], 4, 90.0), 150.0, 24.0)
	var bed := _wander(Vector2(_f(200, 700), 0), Vector2(_f(2500, 3000), field.y), 6, 200.0)
	_run(low, bed, 70.0, 20.0)
	_run(ford, bed, 66.0, 20.0)
	for q: Array in _along(bed, 420.0):  # stepping stones wherever the stream runs
		_oval(low, q[0], Vector2(150, 150), 0.0, 0)
		stamps.append(["ford", q[0], q[1] + PI * 0.5, 1.0])
	_oval(low, start, Vector2(330, 280), 0.0, 0)
	for i in range(1, n + 1):  # the stream never fills a whole clearing
		_oval(low, rooms[i], Vector2(170, 140), 0.0, 0)
	var garden: Vector2 = rooms[_i(1, n)]
	_oval(low, garden, Vector2(330, 260), 0.0, 0)
	_oval(area, garden, Vector2(330, 250), 0.2)
	stamps.append(["rose", garden, _f(0, TAU), 1.0])
	for q: Array in [[Vector2(-240, -170), Vector2(180, 40)], [Vector2(80, 150), Vector2(180, 40)]]:
		var r := Rect2((garden + q[0]).round(), q[1])
		if _free(r, 20.0):
			_wall(r)
	_scatter("tree", _i(6, 9))
	_scatter("bulb", _i(7, 10))
	_scatter("rubble", 3)
	_seal(high)
	for at: Vector2 in _spots(_i(6, 8), 120.0, 380.0, 340.0):
		_zone("spore", at, _pick([100.0, 120.0]))
	_shrines()


## The delta: streams spread from a lake and cut the ground into islands with many fords.
func _bloom_three() -> void:
	var s := Vector2(_pick([-1.0, 1.0]), _pick([-1.0, 1.0]))
	var lake := start + s * Vector2(_f(760, 940), _f(420, 560))
	_oval(low, lake, Vector2(_f(320, 400), _f(230, 290)), 0.24)
	_oval(ford, lake, Vector2(_f(240, 300), _f(160, 200)), 0.24)
	var mouths := [Vector2(field.x * (0.5 - s.x * 0.5), start.y - s.y * _f(200, 500)), Vector2(start.x - s.x * _f(500, 900), field.y * (0.5 - s.y * 0.5)), Vector2(start.x + s.x * _f(200, 500), field.y * (0.5 - s.y * 0.5)), Vector2(field.x * (0.5 - s.x * 0.5), start.y + s.y * _f(700, 1000))]
	for m: Vector2 in mouths:
		var way := _wander(lake, m, 5, 150.0)
		if m == mouths[0]:  # the main stream goes round the start, not through it
			way = PackedVector2Array([lake, start + Vector2(0, s.y * 560.0), start + Vector2(-s.x * 620.0, s.y * 200.0), m])
		_run(low, way, 64.0, 20.0)
		_run(ford, way, 60.0, 20.0)
		for q: Array in _along(way, 430.0):
			_oval(low, q[0], Vector2(140, 140), 0.0, 0)
			stamps.append(["ford", q[0], q[1] + PI * 0.5, 1.0])
	_oval(low, start, Vector2(330, 280), 0.0, 0)
	for i in _i(8, 11):
		var at := Vector2(_f(0, field.x), _pick([20.0, field.y - 20.0])) if i % 2 == 0 else Vector2(_pick([20.0, field.x - 20.0]), _f(0, field.y))
		_oval(high, at, Vector2(_f(170, 340), _f(130, 230)), 0.24)
	var garden := start - s * Vector2(_f(700, 900), _f(380, 520))
	_oval(high, garden, Vector2(430, 320), 0.0, 0)
	_oval(low, garden, Vector2(360, 270), 0.0, 0)
	_oval(area, garden, Vector2(400, 300), 0.2)
	stamps.append(["rose", garden, _f(0, TAU), 1.0])
	for q: Array in [[Vector2(-300, -210), Vector2(200, 40)], [Vector2(-320, 20), Vector2(40, 200)], [Vector2(120, 200), Vector2(180, 40)]]:
		var r := Rect2((garden + q[0]).round(), q[1])
		if _free(r, 20.0):
			_wall(r)
	_scatter("tree", _i(13, 17))
	_scatter("bulb", _i(6, 9))
	_seal(high)
	for at: Vector2 in _spots(_i(5, 7), 130.0, 380.0, 380.0):
		_zone("spore", at, _pick([100.0, 120.0]))
	_shrines()


# ---- Ember Refinery --------------------------------------------------------------------------------------------------
func _pipes(n: int) -> void:
	for i in n:
		var long_: float = _pick([300.0, 360.0, 420.0])
		var size := Vector2(long_, 60) if _coin() else Vector2(60, long_)
		for attempt in 20:
			var r := Rect2(Vector2(_f(80, field.x - 480), _f(80, field.y - 480)).round(), size)
			if _free(r, 80.0):
				_wall(r)
				break


func _belts_and_vents(belts: int, vents: int) -> void:
	for i in belts:
		var size := Vector2(400, 110) if _coin() else Vector2(110, 360)
		for attempt in 24:
			var r := Rect2(Vector2(_f(80, field.x - 480), _f(80, field.y - 440)).round(), size)
			if _free(r, 24.0):
				zones.append({"kind": "belt", "rect": r, "dir": (Vector2.RIGHT if size.x > size.y else Vector2.DOWN) * (1.0 if _coin() else -1.0)})
				_keep.append(r)
				break
	for at: Vector2 in _spots(vents, 84.0, 250.0, 260.0):
		zones.append({"kind": "vent", "pos": at, "r": 78.0, "phase": _f(0.0, 6.0)})


## The crucible: a ring of lava round the working floor, crossed by bridges.
func _ember_two() -> void:
	var inner := Vector2(_f(560, 640), _f(420, 480))
	var outer := inner + Vector2(_f(230, 290), _f(200, 250))
	_oval(low, start, outer, 0.07)
	_oval(low, start, inner, 0.05, 0)
	_oval(area, start, inner - Vector2(60, 60), 0.0)
	var turn: float = _pick([0.0, PI * 0.25])
	var bridges := _i(4, 5)
	for i in bridges:
		var d := Vector2.from_angle(turn + i * TAU / bridges)
		var line := PackedVector2Array([start, start + d * 1250.0])
		_clear_way(low, line, 110.0)
		_run(area, line, 100.0, 0.0)
	_box(area, Rect2(EDGE, EDGE, field.x - EDGE * 2.0, 200.0))  # a gantry round the outside
	_box(area, Rect2(EDGE, field.y - EDGE - 200.0, field.x - EDGE * 2.0, 200.0))
	for i in 4:
		var at := _quarter(i) + Vector2(_f(-120, 120), _f(-60, 60))
		if _coin(0.5):
			_oval(low, at, Vector2(_f(130, 210), _f(90, 140)))
		else:
			var r: float = _pick([100.0, 120.0])
			if _free(Rect2(at, Vector2.ZERO).grow(r), 60.0):
				_round("tank", at.round(), r)
	for at: Vector2 in _mirror(start + inner * Vector2(0.62, 0.5)):
		_put(_pick(["anvil", "furnace"]), at)
	_pipes(_i(6, 8))
	stamps.append(["gear", start, _f(0, TAU), 1.0])
	for i in 3:
		stamps.append(["cog", Vector2(_f(300, 2900), _pick([160.0, field.y - 160.0])), _f(0, TAU), 1.0])
	_scatter("furnace", 3, Rect2(Vector2.ZERO, field), 70.0)
	_scatter("anvil", 4)
	_seal(low)
	_belts_and_vents(_i(4, 6), _i(9, 12))
	_shrines()


## The floors: steel decks on a sea of lava, belts between them.
func _ember_three() -> void:
	low.fill(1)
	var cols := [_snap(_f(400, 480)), start.x, _snap(field.x - _f(400, 480))]
	var rows := [_snap(_f(340, 400)), start.y, _snap(field.y - _f(340, 400))]
	for i in 9:
		var c := Vector2(cols[i % 3], rows[i / 3])
		var size := (Vector2(_f(760, 860), _f(560, 640)) if i != 4 else Vector2(1040, 760)).snapped(Vector2(80, 80))
		var r := Rect2(c - size * 0.5, size)
		_box(low, r, 0)
		_box(area, r)
	var skip := _i(0, 3)
	for i in 3:
		for j in 2:
			for flat: bool in [true, false]:
				if (i != 1) and (i + j * 2 + int(flat)) % 5 == skip:
					continue  # a catwalk that fell in
				var line := PackedVector2Array([Vector2(cols[j], rows[i]), Vector2(cols[j + 1], rows[i])]) if flat else PackedVector2Array([Vector2(cols[i], rows[j]), Vector2(cols[i], rows[j + 1])])
				_clear_way(low, line, 110.0)
				_run(area, line, 110.0, 0.0)
	for i in nx:
		low[i] = 1
		low[(ny - 1) * nx + i] = 1
	for i in _shuffled([0, 1, 2, 3, 5, 6, 7, 8]).slice(0, 4):
		var at := Vector2(cols[i % 3], rows[i / 3]) + Vector2(_f(-120, 120), _f(-60, 60))
		_round("tank", at.round(), _pick([100.0, 120.0]))
	_pipes(_i(4, 6))
	stamps.append(["gear", start, _f(0, TAU), 1.0])
	stamps.append(["cog", Vector2(cols[0], rows[2]), _f(0, TAU), 1.0])
	stamps.append(["cog", Vector2(cols[2], rows[0]), _f(0, TAU), 1.0])
	_scatter("furnace", 4, Rect2(Vector2.ZERO, field), 60.0)
	_scatter("anvil", 7)
	_seal(low)
	_belts_and_vents(_i(6, 8), _i(8, 11))
	_shrines()


# ---- Pelagia Station -------------------------------------------------------------------------------------------------
func _dress_decks() -> void:
	for d: Array in decks:
		_oval(low, d[0], d[1], 0.0, 0)
	var made := _shuffled(range(1, decks.size()))
	for i in made.size():
		var c: Vector2 = decks[made[i]][0].round()
		if i < 3:
			_round("dome_tide", c, 120.0 if i else 100.0)
		elif i < 5:
			_put("fighter", c)
		else:
			_roof(_i(0, 1), c - Vector2(80, 60))
		_put("crate", c + Vector2(_pick([-190.0, 190.0]), _f(-60, 60)), 10.0)
		_put("coil" if _coin() else "crate", c + Vector2(_f(-60, 60), _pick([-170.0, 170.0])), 70.0)
	for at: Vector2 in _mirror(start + Vector2(decks[0][1].x * 0.66, decks[0][1].y * 0.5)):
		_put("coil", at, 40.0)
	for i in nx:  # the sea runs to the edge of the map
		for y: int in [0, ny - 1]:
			low[y * nx + i] = 1
	_seal(low)
	_shrines()


## The harbour: decks in rows, piers between them, and always another way round.
func _tide_two() -> void:
	low.fill(1)
	decks = [[start, Vector2(_f(470, 540), _f(350, 400))]]
	for i in 9:
		if i == 4:
			continue
		var r := Vector2(_f(320, 400), _f(250, 310))
		var at := Vector2([540.0, start.x, field.x - 540.0][i % 3], [380.0, start.y, field.y - 380.0][i / 3]) + Vector2(_f(-60, 60), _f(-30, 30))
		decks.append([at.clamp(r + Vector2(60, 60), field - r - Vector2(60, 60)), r])
	var at_ := func(i: int) -> Vector2: return decks[0 if i == 4 else (i + 1 if i < 4 else i)][0]
	var lost := _shuffled(range(12)).slice(0, 3)
	var k := 0
	for i in 9:
		for step: int in [1, 3]:
			if (step == 1 and i % 3 == 2) or (step == 3 and i > 5):
				continue
			if not k in lost:
				_clear_way(low, PackedVector2Array([at_.call(i), at_.call(i + step)]), 136.0)
			k += 1
	_dress_decks()


## The spiral: one long walk of platforms winding out to sea, with a few bridges across.
func _tide_three() -> void:
	low.fill(1)
	decks = [[start, Vector2(_f(480, 560), _f(360, 420))]]
	var way: float = _pick([-1.0, 1.0])
	var turn := _f(0, TAU)
	for i in 8:
		var a := turn + way * i * TAU / 7.0
		var out := lerpf(0.9, 1.12, i / 7.0)
		var r := Vector2(_f(350, 400), _f(280, 330))
		decks.append([(start + Vector2(cos(a) * 1080.0, sin(a) * 800.0) * out).clamp(r + Vector2(60, 60), field - r - Vector2(60, 60)), r])
	_clear_way(low, PackedVector2Array([start, decks[1][0]]), 136.0)
	for i in range(1, 8):
		_clear_way(low, PackedVector2Array([decks[i][0], decks[i + 1][0]]), 136.0)
	for i: int in [3, 5]:
		_clear_way(low, PackedVector2Array([start, decks[i + _i(0, 1)][0]]), 130.0)
	_dress_decks()


# ---- Umbra Station ---------------------------------------------------------------------------------------------------
## What both later layouts of the station share: hangars, modules, gates and wells.
func _dress_station(bays: Array) -> void:
	for at: Vector2 in bays:
		stamps.append(["hangar", at, 0.0, 1.0])
		for x: float in [-190.0, 190.0]:
			_put("fighter", at + Vector2(x, 0))
	for i in 12:
		var size := _i(0, 2)
		for attempt in 14:
			var box: Vector2 = ROOFS.rift[size]
			var at := Vector2(_f(70, field.x - 70 - box.x), _f(70, field.y - 70 - box.y)).round()
			if _free(Rect2(at, box), 90.0):
				_roof(size, at)
				break
	_scatter("machine", 5)
	_scatter("crate", 6)
	_scatter("monolith", 3)
	_scatter("shard_stone", 4)
	_seal(low)
	for q: Array in [[Vector2(0.14, 0.3), Vector2(0.86, 0.7)], [Vector2(0.3, 0.84), Vector2(0.7, 0.16)]]:
		var ends := []
		for k: Vector2 in q:
			for attempt in 80:
				var at := (field * k + Vector2(_f(-260, 260), _f(-220, 220))).clamp(Vector2(170, 170), field - Vector2(170, 170)).round()
				if _free(Rect2(at, Vector2.ZERO).grow(110.0), 0.0) and _seen[int(at.y / CELL) * nx + int(at.x / CELL)] == 1:
					ends.append(at)
					break
		if ends.size() == 2:
			for i in 2:
				zones.append({"kind": "portal", "pos": ends[i], "to": ends[1 - i] + (start - ends[1 - i]).normalized() * 80.0})
				_keep.append(Rect2(ends[i], Vector2.ZERO).grow(110.0))
	for at: Vector2 in _spots(_i(3, 5), 175.0, 560.0, 560.0):
		_zone("well", at, 170.0)
	_shrines()


## The rift: the rock has split down the middle. Bridges or gates are the only ways over.
func _rift_two() -> void:
	var tall := _coin(0.65)
	var off := _pick([-1.0, 1.0]) as float * _f(520, 640)
	var line := _wander(Vector2(start.x + off, -40), Vector2(start.x + off, field.y + 40), 6, 110.0) if tall else _wander(Vector2(-40, start.y + off * 0.8), Vector2(field.x + 40, start.y + off * 0.8), 7, 80.0)
	_run(low, line, 150.0, 40.0)
	for i in 4:
		_oval(low, Vector2(0.0 if i % 2 == 0 else field.x, 0.0 if i < 2 else field.y), Vector2(_f(300, 480), _f(220, 360)))
	for i in _i(3, 5):  # holes right through the deck
		var at := start + Vector2.from_angle(_f(0, TAU)) * Vector2(_f(700, 1250), _f(520, 900))
		_oval(low, at, Vector2(_f(100, 190), _f(80, 150)))
	for q: Array in _along(line, 760.0):
		var d := Vector2.from_angle(q[1] + PI * 0.5)
		_clear_way(low, PackedVector2Array([q[0] - d * 330.0, q[0] + d * 330.0]), 125.0)
	_oval(low, start, Vector2(420, 330), 0.05, 0)
	for i in nx * ny:
		area[i] = 1
	_oval(area, start, Vector2(480, 380), 0.05, 0)
	for i in _i(3, 5):
		_oval(area, Vector2(_f(300, 2900), _f(300, 2100)), Vector2(_f(200, 380), _f(160, 280)), 0.25, 0)
	stamps.append(["orrery", start, 0.0, 1.0])
	_dress_station([_quarter(_i(0, 1)), _quarter(_i(2, 3))])


## The wreckage: pieces of the station adrift, still held together by their walkways.
func _rift_three() -> void:
	low.fill(1)
	var parts := [[start, Vector2(_f(500, 580), _f(370, 430))]]
	for i in 4:
		parts.append([_quarter(i) + Vector2(_f(-50, 50), _f(-40, 40)), Vector2(_f(480, 560), _f(360, 420))])
	for d: Vector2 in [Vector2(1220, 0), Vector2(-1220, 0), Vector2(0, 880), Vector2(0, -880)]:
		if _coin(0.75):
			parts.append([start + d, Vector2(_f(280, 340), _f(230, 270))])
	for q: Array in parts:
		_oval(low, q[0], q[1], 0.14, 0)
	for i in range(1, 5):
		_clear_way(low, PackedVector2Array([start, parts[i][0]]), 120.0)
	for i in range(5, parts.size()):
		_clear_way(low, PackedVector2Array([start, parts[i][0]]), 115.0)
	for q: Array in [[1, 2], [2, 4], [4, 3], [3, 1]]:
		if _coin(0.7):
			_clear_way(low, PackedVector2Array([parts[q[0]][0], parts[q[1]][0]]), 120.0)
	for i in nx:
		low[i] = 1
		low[(ny - 1) * nx + i] = 1
	for i in nx * ny:
		area[i] = 1
	_oval(area, start, parts[0][1] + Vector2(40, 40), 0.07, 0)
	stamps.append(["orrery", start, 0.0, 1.0])
	for at: Vector2 in _mirror(start + parts[0][1] * Vector2(0.6, 0.42)):
		_put(_pick(["monolith", "shard_stone"]), at)
	var bays := _shuffled([1, 2, 3, 4])
	_dress_station([parts[bays[0]][0], parts[bays[1]][0]])
