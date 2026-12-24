class_name AtlasFar
extends AtlasFirst
## The layouts of the far arm: three for each of its eight planets, drawn with the same tools as the near ones.


## Opens a way through a layer along a bent line.
func _way(layer: PackedByteArray, line: PackedVector2Array, half: float, rough: float = 0.0) -> void:
	_run(layer, line, half, rough, 0)


## A straight run of masonry, broken by gaps wide enough for the largest foe. flat: it lies along x.
func _row(from: Vector2, long: float, flat: bool, piece: float, gap: float = 190.0) -> void:
	var at := _f(0.0, piece * 0.5)
	while at < long:
		var bit := minf(piece * _f(0.8, 1.2), long - at)
		var r := Rect2((from + (Vector2(at, 0) if flat else Vector2(0, at))).round(), (Vector2(bit, 40) if flat else Vector2(40, bit)).round())
		if bit > 70.0 and _free(r, 24.0):
			_wall(r)
		at += bit + gap


# ---- Windward Steppe: open grass, standing stones, ravines the wind has cut -------------------------------------------
func _ravine(from: Vector2, to: Vector2, half: float) -> void:
	var line := _wander(from, to, 6, 170.0)
	_run(low, line, half, 26.0)
	for q: Array in _along(line, 520.0):
		_oval(low, q[0], Vector2(130, 130), 0.0, 0)


func _dress_steppe(kites: int, cairns: int) -> void:
	_oval(low, start, Vector2(330, 280), 0.0, 0)
	_oval(high, start, Vector2(360, 300), 0.0, 0)
	stamps.append(["spiral", start + Vector2.from_angle(_f(0, TAU)) * _f(700, 1000), _f(0, TAU), 0.75])
	_scatter("kitemast", kites)
	_scatter("cairn", cairns)
	_scatter("drumstone", _i(3, 5))
	_seal(high)
	for at: Vector2 in _spots(_i(6, 8), 130.0, 380.0, 620.0):
		zones.append({"kind": "gust", "pos": at, "r": 230.0, "dir": Vector2.from_angle(_f(0, TAU)), "phase": _f(0.0, 6.0)})
	_shrines()


func _steppe() -> void:
	for i in _i(4, 6):
		_oval(high, Vector2(_f(300, 2900), _f(250, 2150)), Vector2(_f(130, 260), _f(110, 200)), 0.25)
	_ravine(Vector2(_f(300, 1100), 0), Vector2(_f(1900, 2900), field.y), 62.0)
	if _coin():
		_ravine(Vector2(0, _f(500, 1900)), Vector2(field.x, _f(500, 1900)), 50.0)
	var ring := start + Vector2(_pick([-1.0, 1.0]) * _f(620, 860), _pick([-1.0, 1.0]) * _f(300, 520))
	_oval(high, ring, Vector2(430, 360), 0.0, 0)
	_oval(low, ring, Vector2(430, 360), 0.0, 0)
	_oval(area, ring, Vector2(380, 310), 0.15)
	for i in 9:  # a ring of drums the wind plays
		if i % 3 != 2:
			_put("drumstone", ring + Vector2.from_angle(i * TAU / 9.0) * Vector2(330, 260))
	_dress_steppe(_i(8, 11), _i(8, 11))


func _steppe_two() -> void:
	var tilt := _pick([-1.0, 1.0]) as float * _f(120, 260)
	for i in 5:  # long windbreaks of rock, each with its passes in other places
		var y := 260.0 + i * 470.0
		var line := _wander(Vector2(_f(-100, 200), y - tilt), Vector2(field.x + _f(-200, 100), y + tilt), 6, 60.0)
		_run(high, line, 62.0, 24.0)
		var off := _f(200, 500)
		for q: Array in _along(line, 780.0):
			_oval(high, q[0] + Vector2(off if i % 2 else 0.0, 0), Vector2(190, 170), 0.1, 0)
	for i in 3:
		_oval(area, Vector2(_f(400, 2800), _f(400, 2000)), Vector2(_f(260, 380), _f(180, 260)), 0.25)
	_dress_steppe(_i(9, 12), _i(5, 8))


func _steppe_three() -> void:
	high.fill(1)
	var turn := _f(0, TAU)
	var ring := PackedVector2Array()
	for i in 13:
		var a := turn + i * TAU / 12.0
		ring.append(start + Vector2(cos(a) * _f(1050, 1200), sin(a) * _f(700, 830)))
	ring[12] = ring[0]
	_way(high, ring, 280.0, 50.0)
	_oval(high, start, Vector2(620, 470), 0.15, 0)
	for i in 4:
		_way(high, PackedVector2Array([start, ring[i * 3 + 1]]), 170.0, 30.0)
	for i: int in _shuffled(range(12)).slice(0, 3):
		_oval(low, ring[i], Vector2(120, 90), 0.2)
	_oval(area, start, Vector2(480, 350), 0.2)
	_dress_steppe(_i(9, 12), _i(7, 10))


# ---- Mellivane: a world of wax, cell on cell -------------------------------------------------------------------------
func _dress_hive(honey: int) -> void:
	_oval(low, start, Vector2(320, 270), 0.0, 0)
	stamps.append(["queenseal", start, 0.0, 0.8])
	_scatter("comb", _i(9, 12))
	_scatter("cocoon", _i(6, 9))
	_scatter("waxspire", _i(5, 8))
	_seal(high)
	for at: Vector2 in _spots(honey, 130.0, 360.0, 380.0):
		zones.append({"kind": "honey", "pos": at, "r": _pick([110.0, 140.0])})
	_shrines()


func _hive() -> void:
	high.fill(1)
	var cells := {}
	for row in range(-2, 3):
		for col in range(-3, 4):
			var at := start + Vector2(col * 560.0 + (280.0 if row % 2 != 0 else 0.0), row * 480.0)
			if Rect2(Vector2(150, 130), field - Vector2(300, 260)).has_point(at) and (at == start or _coin(0.88)):
				cells[Vector2i(col, row)] = at
	for k: Vector2i in cells:
		var r := Vector2(_f(240, 300), _f(200, 250)) * (1.45 if k == Vector2i.ZERO else 1.0)
		for i in 6:  # six sides, as near as squares allow
			_way(high, PackedVector2Array([cells[k], cells[k] + Vector2.from_angle(i * TAU / 6.0) * r * 0.62]), r.y * 0.52, 0.0)
		if _coin(0.3):
			_oval(area, cells[k], r * 0.9, 0.0)
		elif k != Vector2i.ZERO and _coin(0.22):
			_oval(low, cells[k], Vector2(110, 90), 0.1)
		for o: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1 if k.y % 2 != 0 else -1, 1)]:
			if cells.has(k + o) and _coin(0.8):
				_way(high, PackedVector2Array([cells[k], cells[k + o]]), 105.0, 0.0)
	_dress_hive(_i(6, 8))


func _hive_two() -> void:
	for ring in 3:  # great combs, one within the other
		var r := Vector2(560.0 + ring * 420.0, 430.0 + ring * 320.0)
		var doors := _shuffled(range(12)).slice(0, 5 + ring)
		for i in 12:
			var a := i * TAU / 12.0
			var line := PackedVector2Array([start + Vector2.from_angle(a) * r, start + Vector2.from_angle(a + TAU / 12.0) * r])
			if not i in doors:
				_run(high, line, 46.0, 0.0)
	for i in 5:
		_oval(low, start + Vector2.from_angle(_f(0, TAU)) * _f(760, 1300), Vector2(_f(100, 170), _f(80, 120)), 0.2)
	_oval(area, start, Vector2(480, 360), 0.0)
	_dress_hive(_i(7, 9))


func _hive_three() -> void:
	low.fill(1)
	var stands := [start]
	_oval(low, start, Vector2(_f(520, 600), _f(390, 450)), 0.1, 0)
	for i in 9:
		var a := i * TAU / 9.0 + _f(-0.15, 0.15)
		var at := start + Vector2(cos(a) * _f(960, 1250), sin(a) * _f(640, 860))
		stands.append(at)
		_oval(low, at, Vector2(_f(280, 400), _f(230, 300)), 0.12, 0)
	for i in 9:
		_way(low, PackedVector2Array([stands[1 + i], stands[1 + (i + 1) % 9]]), 120.0, 10.0)
		if i % 2 == 0:
			_way(low, PackedVector2Array([start, stands[1 + i]]), 130.0, 10.0)
	for i in 3:
		_oval(area, stands[1 + i * 3], Vector2(260, 200), 0.1)
	_dress_hive(_i(4, 6))


# ---- Thunder Reach: black rock over a sea of cloud -------------------------------------------------------------------
func _dress_thunder(into: PackedByteArray, rods: int) -> void:
	stamps.append(["circuit", start, _pick([0.0, PI * 0.5]), 0.7])
	_scatter("rodmast", _i(6, 9))
	_scatter("capacitor", _i(4, 6))
	_scatter("hexstone", _i(9, 13))
	_seal(into)
	for at: Vector2 in _spots(rods, 90.0, 360.0, 460.0):
		zones.append({"kind": "rod", "pos": at, "r": 125.0, "phase": _f(0.0, 7.0)})
	_shrines()


func _thunder() -> void:
	low.fill(1)
	var tops := [start]
	_oval(low, start, Vector2(640, 470), 0.2, 0)
	for i in 6:
		var a := i * TAU / 6.0 + _f(-0.2, 0.2)
		var at := start + Vector2(cos(a) * _f(1050, 1180), sin(a) * _f(700, 830))
		tops.append(at)
		_oval(low, at, Vector2(_f(420, 540), _f(300, 380)), 0.28, 0)
	for i in 6:
		_way(low, _wander(tops[1 + i], tops[1 + (i + 1) % 6], 3, 60.0), 125.0, 20.0)
		if i % 2 == 0:
			_way(low, _wander(start, tops[1 + i], 3, 50.0), 150.0, 20.0)
	for i: int in [2, 5]:
		_oval(area, tops[i], Vector2(300, 210), 0.1)
	_dress_thunder(low, _i(6, 8))


func _thunder_two() -> void:
	low.fill(1)
	var flip := _pick([-1.0, 1.0]) as float
	var ridge := _wander(Vector2(100, start.y - 760.0 * flip), start, 4, 120.0)
	ridge.append_array(_wander(start, Vector2(field.x - 100.0, start.y + 760.0 * flip), 4, 120.0).slice(1))
	_way(low, ridge, 330.0, 60.0)
	for q: Array in _along(ridge, 640.0):  # spurs to either side, joined at their ends now and then
		var side := Vector2.from_angle(q[1] + PI * 0.5)
		for k: float in [-1.0, 1.0]:
			if _coin(0.85):
				var tip: Vector2 = q[0] + side * k * _f(620, 900)
				_way(low, PackedVector2Array([q[0], tip]), 135.0, 24.0)
				_oval(low, tip, Vector2(_f(260, 360), _f(210, 280)), 0.25, 0)
				if _coin(0.4):
					_oval(area, tip, Vector2(220, 170), 0.1)
	_dress_thunder(low, _i(6, 8))


func _thunder_three() -> void:
	for i in _i(3, 4):  # a plain cut by long trenches, with pylons in ranks
		var x := 500.0 + i * 720.0 + _f(-100, 100)
		var line := _wander(Vector2(x, 0), Vector2(x + _f(-400, 400), field.y), 5, 110.0)
		_run(low, line, 74.0, 24.0)
		for q: Array in _along(line, 560.0):
			_oval(low, q[0], Vector2(150, 150), 0.0, 0)
	for i in 5:
		_oval(high, Vector2(_f(250, 2950), _f(250, 2150)), Vector2(_f(110, 190), _f(90, 150)), 0.2)
	_oval(low, start, Vector2(340, 280), 0.0, 0)
	_oval(high, start, Vector2(340, 280), 0.0, 0)
	for y in 4:
		for x in 5:
			_put("rodmast", Vector2(420.0 + x * 590.0, 380.0 + y * 540.0) + Vector2(_f(-30, 30), _f(-30, 30)), 60.0)
	_oval(area, start, Vector2(520, 380), 0.1)
	_dress_thunder(high, _i(7, 9))


# ---- Ossuran: the inside of something that died standing -------------------------------------------------------------
func _dress_marrow() -> void:
	_oval(low, start, Vector2(320, 270), 0.0, 0)
	_scatter("vertebra", _i(8, 11))
	_scatter("tooth", _i(8, 11))
	_scatter("ribarch", _i(4, 6))
	_seal(high)
	for at: Vector2 in _spots(_i(3, 4), 110.0, 480.0, 900.0):
		zones.append({"kind": "heart", "pos": at, "r": 330.0, "phase": _f(0.0, 5.0)})
	_shrines()


func _marrow() -> void:
	for side: float in [-1.0, 1.0]:  # the cage: ribs curving in from both flanks
		_run(high, _wander(Vector2(0, start.y + side * 1080.0), Vector2(field.x, start.y + side * 1080.0), 5, 50.0), 130.0, 40.0)
		for i in 7:
			var x := 260.0 + i * 450.0 + _f(-30, 30)
			if absf(x - start.x) < 160.0:
				continue
			var tip := start.y + side * _f(330, 480)
			var bend := (x - start.x) * 0.18
			_run(high, PackedVector2Array([Vector2(x, start.y + side * 960.0), Vector2(x + bend, start.y + side * 700.0), Vector2(x - bend * 0.4, tip)]), 34.0, 6.0)
			_oval(high, Vector2(x + bend * 0.8, start.y + side * _f(790, 850)), Vector2(125, 115), 0.0, 0)
	stamps.append(["spinal", start, 0.0, 0.8])
	for i in 4:
		_oval(low, Vector2(_f(300, 2900), start.y + _pick([-1.0, 1.0]) * _f(520, 760)), Vector2(_f(90, 130), _f(60, 90)), 0.2)
	_oval(area, start, Vector2(1300, 260), 0.1)
	_dress_marrow()


func _marrow_two() -> void:
	high.fill(1)
	var rooms := [start]
	_oval(high, start, Vector2(560, 430), 0.12, 0)
	for at: Vector2 in [Vector2(-1080, -560), Vector2(1080, -560), Vector2(-1120, 480), Vector2(1120, 480), Vector2(0, -900), Vector2(_f(-200, 200), 880)]:
		var c := start + at + Vector2(_f(-70, 70), _f(-50, 50))
		rooms.append(c)
		_oval(high, c, Vector2(_f(380, 480), _f(270, 340)), 0.2, 0)
	for q: Array in [[0, 1], [0, 2], [0, 3], [0, 4], [1, 5], [5, 2], [3, 6], [6, 4], [1, 3], [2, 4]]:
		if q[0] == 0 or _coin(0.8):
			_way(high, _wander(rooms[q[0]], rooms[q[1]], 3, 80.0), 125.0, 24.0)
	for i in range(1, rooms.size()):
		if _coin(0.45):
			_oval(low, rooms[i] + Vector2(_f(-90, 90), _f(-60, 60)), Vector2(130, 95), 0.25)
		elif _coin():
			_oval(area, rooms[i], Vector2(260, 190), 0.2)
	stamps.append(["spinal", rooms[5], 0.0, 0.7])
	_dress_marrow()


func _marrow_three() -> void:
	var sway := _pick([-1.0, 1.0]) as float
	var spine := PackedVector2Array()
	for i in 9:
		spine.append(Vector2(i * field.x / 8.0, start.y + sin(i * PI / 4.0) * 620.0 * sway))
	for q: Array in _along(spine, 250.0):  # one great back, bone by bone
		if q[0].distance_to(start) > 380.0:
			_oval(high, q[0], Vector2(105, 95), 0.1)
	for i in 3:
		var x := _f(300, 900) + i * 900.0
		var line := _wander(Vector2(x, 0), Vector2(x + _f(-300, 300), field.y), 6, 120.0)
		_run(low, line, 48.0, 18.0)
		_run(ford, line, 44.0, 18.0)
		for q: Array in _along(line, 460.0):
			_oval(low, q[0], Vector2(140, 140), 0.0, 0)
	stamps.append(["spinal", start + Vector2(0, -520.0 * sway), 0.2, 0.7])
	_oval(area, start + Vector2(0, 560.0 * sway), Vector2(620, 260), 0.2)
	_dress_marrow()


# ---- The Meridian: a clock the size of a world -----------------------------------------------------------------------
func _dress_orrery(hands: int) -> void:
	_scatter("gear", _i(6, 9))
	_scatter("astrolabe", _i(3, 5))
	_scatter("pendulumcase", _i(5, 7))
	_seal(low)
	for at: Vector2 in _spots(hands, 110.0, 520.0, 720.0):
		zones.append({"kind": "hand", "pos": at, "r": 260.0, "phase": _f(0.0, TAU), "turn": _pick([-1.0, 1.0])})
	_shrines()


func _orrery() -> void:
	low.fill(1)
	_oval(low, start, Vector2(480, 400), 0.0, 0)
	stamps.append(["dial", start, 0.0, 0.85])
	for r: Vector2 in [Vector2(870, 660), Vector2(1370, 1010)]:
		var ring := PackedVector2Array()
		for i in 25:
			ring.append(start + Vector2.from_angle(i * TAU / 24.0) * r)
		_way(low, ring, 125.0, 0.0)
	var turn := _f(0, TAU)
	for i in 6:
		var way := Vector2.from_angle(turn + i * TAU / 6.0)
		_way(low, PackedVector2Array([start + (way * 200.0 if i % 2 == 0 else way * Vector2(870, 660)), start + way * Vector2(1370, 1010)]), 115.0, 0.0)
	for i in 5:
		var at := start + Vector2.from_angle(turn + (i + 0.5) * TAU / 5.0) * Vector2(1120, 830)
		_oval(low, at, Vector2(270, 240), 0.0, 0)
		if i < 3:
			_round("bigwheel", at.round(), 100.0)
		else:
			_oval(area, at, Vector2(210, 180), 0.0)
	_dress_orrery(_i(3, 4))


func _orrery_two() -> void:
	low.fill(1)
	var made := {}
	for y in 4:
		for x in 5:
			if _coin(0.86) or Vector2i(x, y) in [Vector2i(2, 1), Vector2i(2, 2)]:
				var r := Rect2(Vector2(140.0 + x * 600.0, 130.0 + y * 560.0), Vector2(520, 440))
				made[Vector2i(x, y)] = r.get_center()
				_box(low, r, 0)
				if (x + y) % 3 == 0:
					_box(area, r.grow(-80.0))
	for k: Vector2i in made:
		for o: Vector2i in [Vector2i(1, 0), Vector2i(0, 1)]:
			if made.has(k + o) and _coin(0.85):
				_way(low, PackedVector2Array([made[k], made[k + o]]), 105.0, 0.0)
	_oval(low, start, Vector2(420, 340), 0.0, 0)
	stamps.append(["dial", start, 0.0, 0.85])
	for k: Vector2i in _shuffled(made.keys()).slice(0, 3):
		if made[k].distance_to(start) > 560.0:
			_round("bigwheel", made[k].round(), 100.0)
	_dress_orrery(_i(3, 4))


func _orrery_three() -> void:
	low.fill(1)
	var turn := _f(0, TAU)
	var hand := _pick([-1.0, 1.0]) as float
	var coil := PackedVector2Array()
	for i in 46:  # one spring, wound outwards
		var a := turn + hand * i * 0.34
		coil.append(start + Vector2.from_angle(a) * Vector2(1.0, 0.76) * (150.0 + i * 29.0))
	_way(low, coil, 135.0, 0.0)
	_oval(low, start, Vector2(420, 340), 0.0, 0)
	for i in 4:  # and the bars that keep it from unwinding
		var way := Vector2.from_angle(turn + i * TAU / 4.0 + 0.4)
		_way(low, PackedVector2Array([start + way * 200.0, start + way * Vector2(1300, 980)]), 95.0, 0.0)
	for i in 4:
		var q := coil[45 - i * 5]
		_oval(low, q, Vector2(300, 250), 0.0, 0)
		if i % 2 == 0:
			_oval(area, q, Vector2(230, 180), 0.0)
	stamps.append(["dial", start, 0.0, 0.7])
	_dress_orrery(_i(3, 4))


# ---- Vellum: every shelf there ever was ------------------------------------------------------------------------------
func _dress_archive(ink: int) -> void:
	_scatter("bookstack", _i(9, 13))
	_scatter("lectern", _i(6, 8))
	_scatter("globe", _i(3, 5))
	_seal(high)
	for at: Vector2 in _spots(ink, 130.0, 360.0, 480.0):
		zones.append({"kind": "ink", "pos": at, "r": _pick([105.0, 130.0])})
	_shrines()


func _archive() -> void:
	_keep.append(Rect2(start, Vector2.ZERO).grow(330.0))
	var tall := _coin()
	for i in 9 if tall else 7:  # long aisles
		var off := 260.0 + i * (330.0 if tall else 310.0)
		_row(Vector2(off, 170) if tall else Vector2(170, off), (field.y if tall else field.x) - 340.0, not tall, _f(300, 420))
	for i in 3:
		_oval(area, Vector2(_f(400, 2800), _f(400, 2000)), Vector2(_f(260, 380), _f(170, 260)), 0.05)
	stamps.append(["sigil", start, 0.0, 0.8])
	_dress_archive(_i(6, 8))


func _archive_two() -> void:
	_keep.append(Rect2(start, Vector2.ZERO).grow(330.0))
	for i in range(1, 4):  # reading rooms, each with two doors or more
		_row(Vector2(field.x * i / 4.0, 80), field.y - 160.0, false, 330.0, 220.0)
	for i in range(1, 4):
		_row(Vector2(80, field.y * i / 4.0), field.x - 160.0, true, 330.0, 220.0)
	for y in 4:
		for x in 4:
			var c := Vector2((x + 0.5) * field.x / 4.0, (y + 0.5) * field.y / 4.0)
			var what := _i(0, 5)
			if what == 0 and c.distance_to(start) > 600.0:
				_oval(low, c, Vector2(150, 100), 0.05)
			elif what == 1:
				_oval(area, c, Vector2(280, 210), 0.0)
			elif what == 2:
				for k in 3:
					var r := Rect2((c + Vector2(-130, -110 + k * 100)).round(), Vector2(260, 40))
					if k != 1 and _free(r, 40.0):
						_wall(r)
	stamps.append(["sigil", start, 0.0, 0.8])
	_dress_archive(_i(5, 7))


func _archive_three() -> void:
	_keep.append(Rect2(start, Vector2.ZERO).grow(380.0))
	var moat := PackedVector2Array()
	for i in 25:
		moat.append(start + Vector2.from_angle(i * TAU / 24.0) * Vector2(640, 500))
	_run(low, moat, 62.0, 0.0)
	for i in 5:
		_oval(low, start + Vector2.from_angle(i * TAU / 5.0 + 0.3) * Vector2(640, 500), Vector2(140, 140), 0.0, 0)
	for ring in 2:  # shelves standing round the reading floor
		for i in 10 + ring * 4:
			var a := i * TAU / (10 + ring * 4) + ring * 0.2
			var at := start + Vector2.from_angle(a) * Vector2(960 + ring * 340, 740 + ring * 270)
			var flat := absf(sin(a)) > 0.7
			var size := Vector2(240, 40) if flat else Vector2(40, 220)
			var r := Rect2((at - size * 0.5).round(), size)
			if _coin(0.86) and _free(r, 30.0):
				_wall(r)
	_oval(area, start, Vector2(540, 410), 0.0)
	stamps.append(["sigil", start, 0.0, 0.9])
	_dress_archive(_i(6, 8))


# ---- Vitrail: glass, and light that was let in on purpose -------------------------------------------------------------
func _dress_glass(foci: int) -> void:
	_oval(low, start, Vector2(320, 270), 0.0, 0)
	stamps.append(["rosace", start, 0.0, 0.85])
	_scatter("prism", _i(8, 11))
	_scatter("pane", _i(5, 7))
	_scatter("glassflower", _i(6, 9))
	_seal(high)
	for at: Vector2 in _spots(foci, 110.0, 420.0, 640.0):
		zones.append({"kind": "focus", "pos": at, "r": 200.0, "phase": _f(0.0, TAU), "turn": _pick([-1.0, 1.0])})
	_shrines()


func _glass() -> void:
	var lean := _f(0.5, 0.9) * (1.0 if _coin() else -1.0)
	for i in 13:  # broken ridges, all leaning one way
		var at := Vector2(_f(200, 3000), _f(200, 2200))
		if at.distance_to(start) < 430.0:
			continue
		var way := Vector2.from_angle(lean + _f(-0.2, 0.2)) * _f(180, 330)
		_run(high, PackedVector2Array([at - way, at + way]), 50.0, 0.0)
	_oval(high, start, Vector2(360, 300), 0.0, 0)
	for i in 4:
		_oval(area, Vector2(_f(400, 2800), _f(400, 2000)), Vector2(_f(220, 340), _f(160, 240)), 0.3)
	_dress_glass(_i(4, 5))


func _glass_two() -> void:
	_keep.append(Rect2(start, Vector2.ZERO).grow(330.0))
	for side: float in [-1.0, 1.0]:  # nave, aisles and side chapels
		for i in 8:
			_put("prism", Vector2(270.0 + i * 380.0, start.y + side * 330.0))
		_row(Vector2(120, start.y + side * 640.0 - 20.0), field.x - 240.0, true, 420.0, 230.0)
		for i in 6:
			var x := 330.0 + i * 510.0 + _f(-30, 30)
			var r := Rect2(Vector2(x, start.y + (720.0 if side > 0.0 else -1080.0)).round(), Vector2(40, 330))
			if _free(r, 26.0):
				_wall(r)
	_oval(area, start, Vector2(1450, 230), 0.0)
	for i in 3:
		_oval(low, Vector2(_f(300, 2900), start.y + _pick([-1.0, 1.0]) * _f(900, 1000)), Vector2(110, 80), 0.0)
	_dress_glass(_i(4, 5))


func _glass_three() -> void:
	for y in range(-2, 3):  # a garden of round pools, and one path as good as another
		for x in range(-3, 4):
			var at := start + Vector2(x * 470.0 + (235.0 if y % 2 != 0 else 0.0), y * 460.0)
			if at.distance_to(start) < 380.0:
				continue
			var r := Vector2(_f(110, 160), _f(100, 145))
			if _coin(0.55):
				_oval(low, at, r, 0.0)
			elif _coin(0.5):
				_oval(high, at, r * 0.86, 0.1)
			else:
				_oval(area, at, r * 1.3, 0.0)
	_dress_glass(_i(4, 6))


# ---- Nadir: the place the light has not reached yet ------------------------------------------------------------------
func _dress_nadir(lamps: int) -> void:
	_scatter("mourner", _i(6, 9))
	_scatter("blackstele", _i(8, 11))
	_scatter("lamppost", _i(4, 6))
	_seal(low)
	for at: Vector2 in _spots(lamps, 110.0, 300.0, 640.0):
		zones.append({"kind": "lamp", "pos": at, "r": 240.0, "phase": _f(0.0, 20.0)})
	_shrines()


func _nadir() -> void:
	low.fill(1)
	_oval(low, start, Vector2(620, 480), 0.0, 0)
	stamps.append(["eclipse", start, 0.0, 0.9])
	_way(low, PackedVector2Array([Vector2(120, start.y), Vector2(field.x - 120.0, start.y)]), 210.0, 0.0)
	_way(low, PackedVector2Array([Vector2(start.x, 100), Vector2(start.x, field.y - 100.0)]), 210.0, 0.0)
	var ring := PackedVector2Array()
	for i in 25:
		ring.append(start + Vector2.from_angle(i * TAU / 24.0) * Vector2(1180, 860))
	_way(low, ring, 150.0, 0.0)
	for at: Vector2 in _mirror(start + Vector2(_f(820, 900), _f(600, 640))):
		if _coin(0.75):
			_oval(low, at, Vector2(300, 240), 0.0, 0)
			_oval(area, at, Vector2(220, 170), 0.0)
	_dress_nadir(_i(5, 6))


func _nadir_two() -> void:
	_keep.append(Rect2(start, Vector2.ZERO).grow(330.0))
	for ring in 3:  # arcs of black wall round nothing in particular
		var n := 9 + ring * 4
		var gap := _i(0, 3)
		for i in n:
			if i % 4 == gap:
				continue
			var a := i * TAU / n
			var at := start + Vector2.from_angle(a) * Vector2(560 + ring * 400, 450 + ring * 300)
			var size := Vector2(190, 40) if absf(sin(a)) > 0.7 else Vector2(40, 180)
			var r := Rect2((at - size * 0.5).round(), size)
			if _free(r, 34.0):
				_wall(r)
	for i in 5:
		var at := start + Vector2.from_angle(_f(0, TAU)) * _f(700, 1300)
		_oval(low, at, Vector2(_f(110, 190), _f(90, 140)), 0.0)
	_oval(area, start, Vector2(430, 340), 0.0)
	stamps.append(["eclipse", start, 0.0, 0.9])
	_dress_nadir(_i(5, 7))


func _nadir_three() -> void:
	var way := Vector2.from_angle(_f(0, TAU))
	low.fill(1)  # a crescent, and a dark sun in its arms
	_oval(low, start, Vector2(1480, 1100), 0.0, 0)
	_oval(low, start + way * Vector2(760, 560), Vector2(700, 540), 0.0, 1)
	_oval(low, start, Vector2(430, 340), 0.0, 0)
	for k: float in [-1.0, 1.0]:  # its horns are joined again, or half the night would be a dead end
		_way(low, PackedVector2Array([start, start + way.rotated(k * 1.1) * Vector2(1250, 930)]), 150.0, 0.0)
	_way(low, PackedVector2Array([start, start + way * Vector2(1300, 980)]), 120.0, 0.0)
	for i in 3:
		_oval(area, start - way.rotated(_f(-1.2, 1.2)) * Vector2(1000, 740), Vector2(260, 200), 0.0)
	stamps.append(["eclipse", start, 0.0, 0.9])
	_dress_nadir(_i(5, 6))
