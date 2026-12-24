class_name AtlasFirst
extends AtlasTools
## The first layout of each world.

## A drowned temple: always symmetrical, a walled sanctum with gates, long pools, chapels in the corners.
func _ruins() -> void:
	var half := Vector2(_pick([640.0, 720.0, 800.0]), _pick([440.0, 520.0, 560.0]))
	var gate: float = _pick([240.0, 320.0])
	var corner: float = _pick([0.0, 120.0, 160.0])
	_box(area, Rect2(start - half, half * 2.0))
	for s: float in [-1.0, 1.0]:
		var runs := [[-half.x + corner, -gate * 0.5]]
		if half.x > 700.0 and _coin(0.6):
			runs = [[-half.x + corner, -half.x * 0.62], [-half.x * 0.62 + 160.0, -gate * 0.5]]
		for q: Array in runs:
			for t: float in [-1.0, 1.0]:
				var x0 := minf(q[0] * t, q[1] * t)
				_wall(Rect2(_snap(start.x + x0), start.y + s * half.y - 20.0, _snap(absf(q[1] - q[0])), 40.0))
				var y0 := half.y - 40.0 - corner
				if y0 - gate * 0.5 > 60.0 and q == runs[0]:
					_wall(Rect2(start.x + s * half.x - 20.0, start.y + (gate * 0.5 if t > 0.0 else -y0), 40.0, y0 - gate * 0.5))
	var pools: int = _i(0, 2)
	if pools != 1:  # long pools beyond the side walls
		var wide := _snap(field.x * 0.5 - half.x - 440.0)
		var tall := _snap(_f(400.0, 720.0))
		for x: float in [280.0, field.x - 280.0 - wide]:
			_box(low, Rect2(x, _snap(start.y - tall * 0.5), wide, tall))
	if pools != 0:  # square ones by the processional way
		var off := _pick([240.0, 320.0, 400.0]) as float
		for x: float in [start.x - off - 200.0, start.x + off]:
			for y: float in [240.0, field.y - 440.0]:
				_box(low, Rect2(_snap(x), y, 200, 200))
	var room := Vector2(_pick([480.0, 560.0, 640.0]), _pick([360.0, 440.0]))
	var which := _i(0, 2)  # all four corners, or one pair across
	for i in 4:
		if which < 2 and (i == 0 or i == 3) != (which == 0):
			for at: Vector2 in [Vector2(300, 260), Vector2(520, 460)]:
				_put(_pick(["pillar", "crystal", "rubble"]), Vector2(at.x if i % 2 == 0 else field.x - at.x, at.y if i < 2 else field.y - at.y), 50.0)
			continue
		var x := room.x if i % 2 == 0 else field.x - room.x - 40.0
		var y := room.y if i < 2 else field.y - room.y - 40.0
		var door := 160.0
		var y0 := 40.0 if i < 2 else y + 40.0
		_wall(Rect2(x, y0, 40.0, room.y * 0.4 - 40.0))
		_wall(Rect2(x, y0 + room.y * 0.4 - 40.0 + door, 40.0, room.y * 0.6 - door))
		var x0 := 40.0 if i % 2 == 0 else x + 40.0
		_wall(Rect2(x0, y, room.x * 0.35 - 40.0, 40.0))
		_wall(Rect2(x0 + room.x * 0.35 - 40.0 + door, y, room.x * 0.65 - door + (40.0 if i % 2 == 0 else 0.0), 40.0))
		_put("shelf", Vector2(room.x * 0.5 if i % 2 == 0 else field.x - room.x * 0.5, 110.0 if i < 2 else field.y - 110.0))
		_put("crystal", Vector2(110.0 if i % 2 == 0 else field.x - 110.0, room.y - 80.0 if i < 2 else field.y - room.y + 80.0))
	for at: Vector2 in _mirror(start + Vector2(half.x * _f(0.6, 0.8), half.y * _f(0.55, 0.75))):
		_put("pillar", at)
	if _coin(0.6):
		for at: Vector2 in _mirror(start + Vector2(half.x * 0.38, half.y * 0.7)):
			_put("pillar", at)
	for at: Vector2 in _mirror(start + Vector2(140.0, half.y + 160.0)):
		_put("obelisk", at)
	for at: Vector2 in _mirror(start + Vector2(half.x + 120.0, _f(320.0, 480.0))):
		_put(_pick(["pillar", "obelisk"]), at, 40.0)
	for y: float in [170.0, field.y - 170.0]:
		_put("statue", Vector2(start.x, y))
	_scatter("rubble", 5)
	_scatter("crystal", 3)
	stamps += [["seal", start, 0.0, 1.0], ["way", Vector2(start.x, 400), 0.0, 1.0], ["way", Vector2(start.x, field.y - 400), 0.0, 1.0]]
	for i in 2:
		stamps.append(["colossus", _quarter(_i(0, 3)) + Vector2(_f(-200, 200), _f(-150, 150)), _f(0.0, TAU), 1.0])
		stamps.append(["fissure", start + Vector2(_f(-900, 900), _f(-600, 600)), _f(-0.8, 0.8), 1.0])
	_seal(high)
	_shrines()


## A frozen world: a lake, crevasses with snow bridges, cliffs, and a buried outpost.
func _rime() -> void:
	var lake := start + Vector2(_f(-260, 260), _f(-160, 160))
	var span := Vector2(_f(440, 700), _f(280, 440))
	zones.append({"kind": "ice", "pos": lake, "rx": span.x, "ry": span.y})
	stamps.append(["leviathan", lake + Vector2(_f(-60, 60), _f(-40, 40)), _pick([0.0, PI]) + _f(-0.3, 0.3), 0.36])
	for i in _i(2, 4):
		zones.append({"kind": "ice", "pos": Vector2(_f(400, 2800), _f(300, 2100)), "rx": _f(200, 320), "ry": _f(110, 200)})
	for i in 4:
		if _coin(0.75):
			var at := Vector2(0.0 if i % 2 == 0 else field.x, 0.0 if i < 2 else field.y)
			_oval(high, at, Vector2(_f(380, 680), _f(260, 460)))
	for i in _i(1, 3):
		_oval(high, Vector2(_pick([40.0, field.x - 40.0]), _f(700, 1700)), Vector2(_f(140, 230), _f(150, 260)))
	for i in _i(3, 5):  # each crosses one side of the map and can be crossed in turn
		var a := i * TAU / 4.0 + _f(-0.3, 0.3)
		var mid := start + Vector2(cos(a) * _f(820, 1100), sin(a) * _f(640, 820))
		var dir := Vector2.from_angle(a + PI * 0.5 + _f(-0.5, 0.5)) * _f(480, 760)
		var line := _wander(mid - dir, mid + dir, 5, 110.0)
		_run(low, line, 62.0, 18.0)
		for q: Array in _along(line, 640.0):
			_oval(low, q[0], Vector2(130, 130), 0.0, 0)
	_oval(low, start, Vector2(330, 270), 0.0, 0)
	_oval(high, start, Vector2(330, 270), 0.0, 0)
	var base := _quarter(_i(0, 3))
	_oval(low, base, Vector2(500, 330), 0.0, 0)
	_oval(high, base, Vector2(480, 320), 0.0, 0)
	stamps.append(["yard", base, 0.0, 1.0])
	_roof(0, base + Vector2(-420 if _coin() else 60, -270))
	_roof(1, base + Vector2(200 if _coin() else -380, 0))
	_roof(2, base + Vector2(-80, 150))
	for at: Vector2 in [Vector2(-160, 40), Vector2(80, -20), Vector2(420, -60)]:
		_put("dish" if at.x > 400.0 else "crate", base + at + Vector2(_f(-20, 20), _f(-20, 20)), 20.0)
	for i in 5:
		stamps.append(["tracks", Vector2(_f(300, 2900), _f(300, 2100)), _f(0, TAU), 1.0])
	_scatter("icerock", _i(7, 10))
	_scatter("icespire", _i(7, 11))
	_seal(high)
	_shrines()


## A desert world: mesas, a wreck half under the sand, a town of domes, and ground that swallows.
func _dunes() -> void:
	for i in 4:
		if _coin(0.7):
			_oval(high, Vector2(0.0 if i % 2 == 0 else field.x, 0.0 if i < 2 else field.y) , Vector2(_f(420, 800), _f(300, 560)))
	for i in _i(2, 4):
		var side := _coin()
		_oval(high, Vector2(_f(700, 2500), _pick([20.0, field.y - 20.0])) if side else Vector2(_pick([20.0, field.x - 20.0]), _f(700, 1700)), Vector2(_f(260, 460), _f(150, 230)) if side else Vector2(_f(190, 330), _f(220, 340)))
	for i in _i(2, 4):
		_oval(high, start + Vector2.from_angle(_f(0, TAU)) * _f(560, 900), Vector2(_f(90, 170), _f(90, 150)))
	_oval(high, start, Vector2(340, 280), 0.0, 0)
	var corners := _shuffled([0, 1, 2, 3])
	var town := _quarter(corners[0]).lerp(start, 0.14) + Vector2(_f(-60, 60), _f(-40, 40))
	_oval(high, town, Vector2(620, 470), 0.0, 0)
	_oval(area, town, Vector2(600, 420), 0.25)
	for i in _shuffled([0, 1, 2, 3, 4, 5]).slice(0, _i(4, 5)):
		var a: float = i * TAU / 6.0 + _f(-0.15, 0.15)
		var r: float = _pick([100.0, 120.0, 140.0])
		var at := (town + Vector2(cos(a) * 400.0, sin(a) * 300.0)).round()
		if _free(Rect2(at, Vector2.ZERO).grow(r), 34.0):
			_round("dome_dunes", at, r)
			_put("mast" if _coin(0.4) else "crate", at + Vector2.from_angle(a + PI + _f(-0.5, 0.5)) * (r + 60.0))
	for i in 2:
		var r := Rect2((town + Vector2(_f(-200, 60), -120.0 + i * 180.0)).round(), Vector2(200, 120))
		if _free(r, 50.0):
			walls.append(r)
			roofs.append(["hut", r, 0])
	var wreck := _quarter(corners[1]) + Vector2(_f(-80, 80), _f(-60, 60))
	_oval(high, wreck, Vector2(660, 320), 0.0, 0)
	var flip := _coin()
	var x := -520.0
	stamps.append(["debris", wreck, 0.0, 1.0])
	for i: int in ([2, 1, 0] if flip else [0, 1, 2]):
		var size: Vector2 = [Vector2(420, 160), Vector2(300, 140), Vector2(160, 100)][i]
		var r := Rect2((wreck + Vector2(x, _f(-70, 30))).round(), size)
		walls.append(r)
		roofs.append(["hull%d" % i, r, 0])
		x += size.x + 90.0
	_scatter("crate", 3, Rect2(wreck - Vector2(600, 260), Vector2(1200, 520)), 30.0)
	stamps.append(["leviathan_bone", _quarter(corners[2]) + Vector2(_f(-100, 100), 0), _f(0, TAU), 0.62])
	_scatter("ribs", _i(3, 5))
	_scatter("mast", 2)
	_seal(high)
	for at: Vector2 in _spots(_i(5, 7), 160.0, 420.0, 420.0):
		_zone("sink", at, _pick([110.0, 130.0, 150.0]))
	_shrines()


## A city at night: blocks of roofs round a wide square, and streets the traffic does not stop for.
func _city() -> void:
	_streets([_snap(_f(680, 880)), _snap(_f(2320, 2520))], [_snap(_f(560, 680)), _snap(_f(1720, 1840))], 2)


## xs, ys: where the traffic runs. The block round the start is the square; shafts: how many ways down to the lower city.
func _streets(xs: Array, ys: Array, shafts: int) -> void:
	var beat := _f(0.0, 9.0)
	for x: float in xs:
		zones.append({"kind": "lane", "rect": Rect2(x - 60.0, EDGE, 120, field.y - EDGE * 2.0), "phase": fmod(beat, 9.0)})
		beat += 4.5
	beat += 2.2
	for y: float in ys:
		zones.append({"kind": "lane", "rect": Rect2(EDGE, y - 60.0, field.x - EDGE * 2.0, 120), "phase": fmod(beat, 9.0)})
		beat += 4.5
	var cols := []
	var rows := []
	for q: Array in [[xs, field.x, cols], [ys, field.y, rows]]:
		var from := EDGE
		for v: float in q[0]:
			q[2].append([from, v - 60.0])
			from = v + 60.0
		q[2].append([from, q[1] - EDGE])
	var blocks: Array[Rect2] = []
	for row: Array in rows:
		for col: Array in cols:
			blocks.append(Rect2(col[0], row[0], col[1] - col[0], row[1] - row[0]))
	var middle := 0
	for i in blocks.size():
		if blocks[i].has_point(start):
			middle = i
	var square := blocks[middle].grow(-40.0)
	_box(area, square)
	for i in shafts:
		var a := i * TAU / shafts + _f(-0.2, 0.2) + 0.7
		var hole := Rect2((square.get_center() + Vector2(cos(a), sin(a)) * square.size * _f(0.3, 0.36) - Vector2(100, 80)).round(), Vector2(200, 160))
		if square.encloses(hole.grow(50.0)) and not hole.grow(60.0).intersects(_keep[0]):
			pits.append(hole)
	var park := (middle + _i(1, blocks.size() - 1)) % blocks.size()
	for i in blocks.size():
		if i == middle:
			continue
		var block := blocks[i].grow(-70.0)
		if i == park:  # one block was never built on
			for k in 3:
				_scatter("planter", 1, block, 50.0)
				_scatter("speeder" if k else "kiosk", 1, block, 40.0)
			continue
		var y := block.position.y
		while y < block.end.y - 240.0:  # rows of buildings with alleys between them
			var x := block.position.x
			var tallest := 0.0
			while true:
				var fits := []
				for k in ROOFS.city.size():
					if x + ROOFS.city[k].x <= block.end.x and y + ROOFS.city[k].y <= block.end.y:
						fits.append(k)
				if fits.is_empty():
					break
				var r := _roof(_pick(fits), Vector2(x, y).round())
				x = r.end.x + _f(110.0, 170.0)
				tallest = maxf(tallest, r.size.y)
			if tallest == 0.0:
				break
			y += tallest + _f(110.0, 170.0)
	stamps.append(["plaza", square.get_center(), 0.0, 1.0])
	for x: float in xs:
		stamps.append(["crossing", Vector2(x, square.get_center().y), 0.0, 1.0])
	for y: float in ys:
		stamps.append(["crossing", Vector2(square.get_center().x, y), PI * 0.5, 1.0])
	for z: Dictionary in zones:
		_keep.append(z.rect.grow(10.0))
	for at: Vector2 in _mirror(start + square.size * Vector2(_f(0.18, 0.4), _f(0.3, 0.42))):
		_put(_pick(["planter", "planter", "kiosk"]), at, 40.0)
	_scatter("speeder", 5, Rect2(Vector2.ZERO, field), 34.0)
	_scatter("kiosk", 4, Rect2(Vector2.ZERO, field), 34.0)
	_scatter("machine", 3, Rect2(Vector2.ZERO, field), 34.0)
	_seal(high)
	_shrines()


## A jungle world: a river with fords, walls of canopy, and a shrine the roots have opened.
func _bloom() -> void:
	var tall := _coin(0.6)
	var side: float = _pick([-1.0, 1.0])
	var line := PackedVector2Array()
	if tall:
		var x := start.x + side * _f(480, 700)
		line = _wander(Vector2(x + _f(-300, 300), 0), Vector2(x + _f(-300, 300), field.y), 6, 170.0)
	else:
		var y := start.y + side * _f(420, 560)
		line = _wander(Vector2(0, y + _f(-160, 160)), Vector2(field.x, y + _f(-160, 160)), 7, 150.0)
	_run(low, line, 92.0, 26.0)
	_run(ford, line, 88.0, 26.0)
	var branch := PackedVector2Array()
	if _coin():
		var from: Vector2 = line[_i(2, line.size() - 3)]
		branch = _wander(from, Vector2(field.x * (0.5 + side * 0.5), _f(300, 2100)) if tall else Vector2(_f(500, 2700), field.y * (0.5 + side * 0.5)), 3, 90.0)
		_run(low, branch, 66.0, 18.0)
		_run(ford, branch, 62.0, 18.0)
	for bed: PackedVector2Array in [line, branch]:
		for q: Array in _along(bed, 780.0 if bed == line else 460.0):
			_oval(low, q[0], Vector2(140, 140), 0.0, 0)
			stamps.append(["ford", q[0], q[1] + PI * 0.5, 1.0])
			_keep.append(Rect2(q[0], Vector2.ZERO).grow(150.0))
	for i in _i(10, 14):  # canopy: thick at the edges, a few stands inside
		var at := Vector2(_f(0, field.x), _pick([40.0, field.y - 40.0])) if i % 3 == 0 else (Vector2(_pick([40.0, field.x - 40.0]), _f(0, field.y)) if i % 3 == 1 else start + Vector2(_f(-1300, 1300), _f(-900, 900)))
		_oval(high, at, Vector2(_f(180, 400), _f(150, 260)) * (0.6 if i % 3 == 2 else 1.0), 0.24)
	for i in _keep.size():
		_oval(high, _keep[i].get_center(), Vector2(210, 210) if i else Vector2(330, 280), 0.0, 0)
	_oval(low, start, Vector2(300, 260), 0.0, 0)
	var garden := Vector2.ZERO
	for attempt in 40:  # the shrine wants dry ground
		garden = start + Vector2.from_angle(_f(0, TAU)) * Vector2(_f(620, 1000), _f(460, 700))
		if _free(Rect2(garden, Vector2.ZERO).grow(230.0), 0.0):
			break
	_oval(high, garden, Vector2(460, 340), 0.0, 0)
	_oval(area, garden, Vector2(470, 340), 0.2)
	stamps.append(["rose", garden, _f(0, TAU), 1.0])
	for q: Array in [[Vector2(-330, -230), Vector2(200, 40)], [Vector2(-350, 40), Vector2(40, 200)], [Vector2(120, 210), Vector2(180, 40)], [Vector2(320, -200), Vector2(40, 180)]]:
		var r := Rect2((garden + q[0]).round(), q[1])
		if _coin(0.8) and _free(r, 20.0):
			_wall(r)
	_scatter("rubble", 3, Rect2(garden - Vector2(420, 320), Vector2(840, 640)), 40.0)
	_scatter("tree", _i(10, 14))
	_scatter("bulb", _i(6, 9))
	_seal(high)
	for at: Vector2 in _spots(_i(6, 8), 130.0, 380.0, 380.0):
		_zone("spore", at, _pick([100.0, 120.0]))
	_shrines()


## A refinery on a molten world: steel decks and pipework over lava, live vents, belts that never stop.
func _ember() -> void:
	var walks := [_snap(_f(280, 460)), _snap(start.y), _snap(_f(1940, 2120))]  # catwalks that cross everything
	var rivers := _shuffled([-1.0, 1.0]).slice(0, _i(1, 2))
	for s: float in rivers:
		var x := start.x + s * _f(960, 1160)
		_run(low, _wander(Vector2(x, 0), Vector2(x + _f(-120, 120), field.y), 6, 130.0), 100.0, 32.0)
	for i in _i(3, 5):
		var a := i * TAU / 4.0 + _f(0.4, 1.1)
		_oval(low, start + Vector2(cos(a) * _f(560, 840), sin(a) * _f(480, 760)), Vector2(_f(130, 240), _f(90, 150)))
	for y: float in walks:
		_box(area, Rect2(EDGE, y - 100.0, field.x - EDGE * 2.0, 200.0))
	var core := Vector2(_snap(_f(440, 600)), _snap(_f(360, 480)))
	_box(area, Rect2(start - core, core * 2.0))
	for s: float in [-1.0, 1.0]:
		_box(area, Rect2(start.x + _snap(s * _f(560, 760)) - 100.0, walks[0], 200.0, walks[2] - walks[0]))
	for i in nx * ny:  # steel spans the lava, except here and there where it has gone through
		if area[i] == 1:
			low[i] = 0
	for i in _i(1, 3):
		var at := start + Vector2.from_angle(_f(0, TAU)) * Vector2(_f(380, 480), _f(300, 360))
		_oval(low, at, Vector2(_f(90, 130), _f(70, 90)))
		_oval(area, at, Vector2(170, 130), 0.0, 0)
	for i in 16:
		var at := Vector2(_pick([190.0, field.x - 190.0, _f(700, 2500)]), _pick([190.0, field.y - 190.0, _f(600, 1800)]))
		var r: float = _pick([100.0, 120.0])
		if _free(Rect2(at, Vector2.ZERO).grow(r), 70.0):
			_round("tank", at.round(), r)
	for i in _i(7, 10):
		var long_: float = _pick([300.0, 360.0, 420.0])
		var size := Vector2(long_, 60) if _coin() else Vector2(60, long_)
		for attempt in 20:
			var r := Rect2(Vector2(_f(80, field.x - 480), _f(80, field.y - 480)).round(), size)
			if _free(r, 80.0):
				_wall(r)
				break
	stamps.append(["gear", start, _f(0, TAU), 1.0])
	for i in 3:
		stamps.append(["cog", Vector2(_f(300, 2900), _pick(walks)), _f(0, TAU), 1.0])
	_scatter("furnace", 4, Rect2(Vector2.ZERO, field), 70.0)
	_scatter("anvil", 6)
	_seal(low)
	for i in _i(5, 7):
		var size := Vector2(400, 110) if _coin() else Vector2(110, 360)
		for attempt in 20:
			var r := Rect2(Vector2(_f(80, field.x - 480), _f(80, field.y - 440)).round(), size)
			if _free(r, 24.0):
				zones.append({"kind": "belt", "rect": r, "dir": (Vector2.RIGHT if size.x > size.y else Vector2.DOWN) * (1.0 if _coin() else -1.0)})
				_keep.append(r)
				break
	for at: Vector2 in _spots(_i(10, 13), 84.0, 250.0, 260.0):
		zones.append({"kind": "vent", "pos": at, "r": 78.0, "phase": _f(0.0, 6.0)})
	_shrines()


## Platforms on an ocean world: round decks and long bridges in a storm, with the sea everywhere else.
func _tide() -> void:
	low.fill(1)
	decks = [[start, Vector2(_f(500, 600), _f(380, 440))]]
	var ring := _i(6, 8)
	var turn := _f(0, TAU)
	for i in ring:
		var a := turn + i * TAU / ring + _f(-0.14, 0.14)
		var r := Vector2(_f(310, 400), _f(250, 320))
		var at := start + Vector2(cos(a) * _f(1060, 1200), sin(a) * _f(780, 860))
		decks.append([at.clamp(r + Vector2(60, 60), field - r - Vector2(60, 60)), r])
	for d: Array in decks:
		_oval(low, d[0], d[1], 0.0, 0)
	var skip := _i(0, ring - 1)  # the ring is broken in one place
	var spokes := _shuffled(range(1, ring + 1)).slice(0, _i(3, 4))
	for i in ring:
		if i != skip:
			_run(low, PackedVector2Array([decks[1 + i][0], decks[1 + (i + 1) % ring][0]]), 138.0, 0.0, 0)
		if (i + 1) in spokes or i == skip or i == (skip + 1) % ring:
			_run(low, PackedVector2Array([start, decks[1 + i][0]]), 138.0, 0.0, 0)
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
		if _coin(0.5):
			_put("coil", c + Vector2(_f(-60, 60), _pick([-170.0, 170.0])), 70.0)
	for at: Vector2 in _mirror(start + Vector2(decks[0][1].x * 0.66, decks[0][1].y * 0.5)):
		_put("coil", at, 40.0)
	for i in nx:  # the sea runs to the edge of the map
		for y: int in [0, ny - 1]:
			low[y * nx + i] = 1
	_seal(low)
	_shrines()


## A station cut into an asteroid: a core, an outer ring in arcs, and nothing at all in between.
func _rift() -> void:
	low.fill(1)
	var core := Vector2(_f(540, 680), _f(380, 470))
	_oval(low, start, core, 0.07, 0)
	var ring := Rect2(EDGE, EDGE, field.x - EDGE * 2.0, field.y - EDGE * 2.0)
	var thick := Vector2(_f(440, 540), _f(330, 390))
	_box(low, ring, 0)
	_oval(low, start, Vector2(ring.size.x * 0.5 - thick.x, ring.size.y * 0.5 - thick.y), 0.05)
	_oval(low, start, core, 0.07, 0)
	var ways := _shuffled([0, 1, 2, 3])  # bridges to the core on some sides, a gap in the ring on another
	var bridges := _i(2, 3)
	for i in 4:
		var d := Vector2.RIGHT.rotated(ways[i] * PI * 0.5)
		if i < bridges:
			_run(low, PackedVector2Array([start, start + d * (1300.0 if d.x != 0.0 else 960.0)]), 120.0, 0.0, 0)
	var gap := Vector2.RIGHT.rotated(ways[3] * PI * 0.5)
	_oval(low, start + gap * Vector2(1500, 1120), Vector2(420, 460) if gap.x != 0.0 else Vector2(560, 380), 0.12)
	for i in 4:
		if _coin(0.6):
			_oval(low, Vector2(0.0 if i % 2 == 0 else field.x, 0.0 if i < 2 else field.y), Vector2(_f(180, 300), _f(150, 240)))
	for i in nx * ny:
		var p := Vector2(i % nx + 0.5, i / nx + 0.5) * CELL
		area[i] = 1 if ((p - start) / (core + Vector2(60, 60))).length() > 1.0 else 0
	for i in _i(3, 5):  # bare rock where the deck stops short
		_oval(area, start + Vector2.from_angle(_f(0, TAU)) * Vector2(1360, 980), Vector2(_f(220, 420), _f(180, 320)), 0.25, 0)
	stamps.append(["orrery", start, 0.0, 1.0])
	for at: Vector2 in _mirror(start + core * Vector2(0.6, 0.42)):
		_put(_pick(["monolith", "shard_stone"]), at)
	var bays := _shuffled([0, 1, 2, 3])
	for i in 2:  # the hangars
		var at := _quarter(bays[i]) * Vector2(0.94, 1.0) + Vector2(96, 0)
		stamps.append(["hangar", at, 0.0, 1.0])
		for x: float in [-190.0, 190.0]:
			_put("fighter", at + Vector2(x, 0))
	for i in 9:
		var size := _i(0, 2)
		for attempt in 14:
			var box: Vector2 = ROOFS.rift[size]
			var at := Vector2(_pick([64.0, field.x - 64.0 - box.x]), _f(100, field.y - 100 - box.y)) if box.y > box.x else Vector2(_f(100, field.x - 100 - box.x), _pick([64.0, field.y - 64.0 - box.y]))
			if _free(Rect2(at.round(), box), 60.0):
				_roof(size, at.round())
				break
	_scatter("machine", 5)
	_scatter("crate", 6)
	_scatter("shard_stone", 3)
	_seal(low)
	for q: Array in [[0.0, PI], [PI * 0.5, PI * 1.5]]:  # gates: each pair joins two far sides
		var ends := []
		for a: float in q:
			var best := Vector2.INF
			for attempt in 60:
				var at := start + Vector2.from_angle(a + _f(-0.5, 0.5)) * Vector2(1300, 940) * _f(0.85, 1.0)
				if _free(Rect2(at, Vector2.ZERO).grow(110.0), 0.0) and _seen[int(at.y / CELL) * nx + int(at.x / CELL)] == 1:
					best = at.round()
					break
			ends.append(best)
		if ends[0] != Vector2.INF and ends[1] != Vector2.INF:
			for i in 2:
				zones.append({"kind": "portal", "pos": ends[i], "to": ends[1 - i] + (start - ends[1 - i]).normalized() * 80.0})
				_keep.append(Rect2(ends[i], Vector2.ZERO).grow(110.0))
	for at: Vector2 in _spots(_i(3, 5), 175.0, 700.0, 600.0):
		_zone("well", at, 170.0)
	_shrines()
