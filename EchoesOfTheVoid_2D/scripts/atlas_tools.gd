class_name AtlasTools
extends RefCounted
## The layers of a map and the tools to draw on them. AtlasFirst and Atlas hold the plans of the worlds.

const SIZE := Vector2(6400, 4800)  # the whole level
const HEART := Vector2(3200, 2400)  # what a layout draws; _grow lays the outskirts round it
const EDGE := 40.0
const CELL := 40.0
const NX := 160
const NY := 120
const PROPS := {"pillar": Vector2(64, 64), "crystal": Vector2(64, 56), "machine": Vector2(120, 80), "shelf": Vector2(150, 48), "rubble": Vector2(90, 60),
	"obelisk": Vector2(56, 56), "icerock": Vector2(88, 72), "icespire": Vector2(56, 56), "furnace": Vector2(130, 90), "anvil": Vector2(90, 56),
	"tree": Vector2(90, 90), "bulb": Vector2(64, 60), "monolith": Vector2(60, 100), "shard_stone": Vector2(80, 64), "statue": Vector2(110, 90),
	"speeder": Vector2(120, 60), "kiosk": Vector2(64, 64), "planter": Vector2(80, 80), "mast": Vector2(70, 70), "crate": Vector2(70, 60),
	"ribs": Vector2(130, 80), "dish": Vector2(110, 110), "fighter": Vector2(170, 150), "coil": Vector2(70, 70),
	"kitemast": Vector2(60, 60), "cairn": Vector2(70, 64), "drumstone": Vector2(100, 80), "comb": Vector2(84, 76), "cocoon": Vector2(60, 90), "waxspire": Vector2(56, 56),
	"rodmast": Vector2(60, 60), "capacitor": Vector2(110, 80), "hexstone": Vector2(80, 70), "vertebra": Vector2(90, 80), "tooth": Vector2(56, 56), "ribarch": Vector2(140, 60),
	"gear": Vector2(92, 92), "pendulumcase": Vector2(70, 110), "astrolabe": Vector2(100, 100), "bookstack": Vector2(70, 60), "lectern": Vector2(60, 60), "globe": Vector2(80, 80),
	"prism": Vector2(60, 70), "pane": Vector2(130, 50), "glassflower": Vector2(80, 80), "mourner": Vector2(70, 70), "blackstele": Vector2(56, 110), "lamppost": Vector2(50, 50)}
## Buildings come in these sizes, because their roofs are pictures.
const ROOFS := {
	"rime": [Vector2(360, 180), Vector2(180, 260), Vector2(160, 120)],
	"city": [Vector2(420, 320), Vector2(420, 260), Vector2(300, 320), Vector2(300, 420), Vector2(260, 260), Vector2(520, 300)],
	"tide": [Vector2(200, 100), Vector2(120, 160)],
	"rift": [Vector2(320, 100), Vector2(100, 300), Vector2(380, 120)],
}

## What a level can cut into a layout, so that two levels on the same one still play differently.
const SHAPES := {
	"basin": "one bowl, closed all round", "gorge": "a long winding way", "cross": "two ways that meet", "chambers": "rooms joined by necks", "twin": "two fields and a pass",
	"band": "a broad street laid over the gaps", "raft": "a great floor laid over the gaps", "plaza": "a wide clearing in the middle", "thicket": "blocks everywhere, no long view", "scar": "a trench with a few crossings"}
const CLOSED := ["basin", "gorge", "cross", "chambers", "twin"]  # these shut whatever lies outside them

var stage := ""
var field := HEART  # the layouts draw on this; from _grow on it is SIZE
var nx := 80
var ny := 60
var start := HEART * 0.5
var walls: Array[Rect2] = []  # tall: they stop shots
var props: Array = []  # [kind, Rect2]
var zones: Array = []
var low := PackedByteArray()  # sunken cells: water, lava, the void
var high := PackedByteArray()  # cliffs and canopy
var area := PackedByteArray()  # where the second kind of ground lies
var ford := PackedByteArray()  # shallow water
var stops: Array[Rect2] = []  # shut without being drawn: pockets nobody can reach
var pits: Array[Rect2] = []  # sunken rectangles that are not on the grid
# only for the painter
var roofs: Array = []  # [name, Rect2, variant]
var rounds: Array = []  # [name, centre, radius]
var strips: Array[Rect2] = []  # masonry or pipes
var stamps: Array = []  # [name, centre, angle, strength]
var decks: Array = []  # [centre, radii]
var bulk: Array[Rect2] = []  # its solid shape
var landmark := Vector2.INF  # the middle of the one place a redrawn planet is known by
var deep := PackedByteArray()  # the part that lies in the sub-biome
var level := {}  # the entry of Planets.LEVELS, or empty
var form := 0  # which of the world's three layouts this is
var arena := Vector2.INF  # the widest of the outlying places, kept clear for a fight
var places: Array[Vector2] = []  # the middles of the outlying places
var sites: Array[Vector2] = []  # open places anyone can walk to, for what may be found there
var share := 0.0  # how much of the map can be walked
var roomy := 0.0  # how much of that a boss fits through
var _rng := RandomNumberGenerator.new()
var _keep: Array[Rect2] = []  # nothing else goes here
var _seen := PackedByteArray()
var _sway := 0.0


func _init(the_stage: String, place: int, the_level: Dictionary = {}) -> void:
	stage = the_stage
	level = the_level
	_rng.seed = hash([the_stage, place])
	_sway = _f(0.0, 100.0)
	low.resize(nx * ny)
	high.resize(nx * ny)
	area.resize(nx * ny)
	ford.resize(nx * ny)
	walls = [Rect2(0, 0, field.x, EDGE), Rect2(0, field.y - EDGE, field.x, EDGE), Rect2(0, 0, EDGE, field.y), Rect2(field.x - EDGE, 0, EDGE, field.y)]
	_keep = [Rect2(start - Vector2(230, 190), Vector2(460, 380))]
	deep.resize(nx * ny)
	form = level.get("form", absi(hash([the_stage, place, "form"])) % 3)
	call("_" + stage + ["", "_two", "_three"][form])
	for at: Vector2 in places:  # what is worth finding lies out there first
		if at != arena and _seen[_cell_at(at)] == 1 and _free(Rect2(at, Vector2.ZERO).grow(90.0), 0.0):
			sites.append(at)
			_keep.append(Rect2(at, Vector2.ZERO).grow(90.0))
	for at: Vector2 in _spots(20 - sites.size(), 90.0, 430.0, 430.0):
		if not sites.any(func(o: Vector2) -> bool: return o.distance_to(at) < 430.0):
			sites.append(at)
	if level.get("whole", false):  # the hazards of the open sky do not reach down here
		zones = zones.filter(func(z: Dictionary) -> bool: return z.has("deep") or z.kind in ["shrine", "portal", "belt", "lane"])
	share = float(_seen.count(1)) / (nx * ny)
	roomy = float(_flood(50.0).count(1)) / maxf(1.0, _seen.count(1))


## Whether the map is worth playing. World tries the next seed when it is not.
func sound() -> bool:
	if not level.is_empty():
		var fights: bool = level.kind in ["boss", "lord"]
		return share > 0.16 and (roomy > (0.6 if fights else 0.36) or stage == "tide") and (fights or sites.size() >= level.get("count", 0) + 1)
	var shrines := zones.filter(func(z: Dictionary) -> bool: return z.kind == "shrine").size()
	return shrines == 2 and (share > 0.36 if stage in ["tide", "orrery"] else share > 0.4 and roomy > 0.5)  # its boss swims


# ---- tools of the trade ----------------------------------------------------------------------------------------------
func _f(a: float, b: float) -> float:
	return _rng.randf_range(a, b)


func _i(a: int, b: int) -> int:
	return _rng.randi_range(a, b)


func _pick(from: Array) -> Variant:
	return from[_rng.randi() % from.size()]


func _coin(k: float = 0.5) -> bool:
	return _rng.randf() < k


func _shuffled(from: Array) -> Array:
	var out := from.duplicate()
	for i in range(out.size() - 1, 0, -1):  # Array.shuffle would not follow the seed
		var j := _i(0, i)
		var x: Variant = out[i]
		out[i] = out[j]
		out[j] = x
	return out


func _snap(v: float) -> float:
	return roundf(v / CELL) * CELL


## Bends a straight edge into a natural one: about -1 to 1.
func _wobble(p: Vector2) -> float:
	return (sin(p.x * 0.011 + _sway) + sin(p.y * 0.013 + _sway * 2.0) + sin((p.x + p.y) * 0.007 + _sway * 3.0)) / 3.0


func _oval(layer: PackedByteArray, c: Vector2, r: Vector2, rough: float = 0.2, v: int = 1) -> void:
	var g := r * (1.0 + rough)
	for y in range(maxi(0, int((c.y - g.y) / CELL)), mini(ny, int((c.y + g.y) / CELL) + 1)):
		for x in range(maxi(0, int((c.x - g.x) / CELL)), mini(nx, int((c.x + g.x) / CELL) + 1)):
			var p := Vector2(x + 0.5, y + 0.5) * CELL
			if ((p - c) / r).length() < 1.0 + rough * _wobble(p + c):
				layer[y * nx + x] = v


func _box(layer: PackedByteArray, r: Rect2, v: int = 1) -> void:
	for y in range(maxi(0, roundi(r.position.y / CELL)), mini(ny, roundi(r.end.y / CELL))):
		for x in range(maxi(0, roundi(r.position.x / CELL)), mini(nx, roundi(r.end.x / CELL))):
			layer[y * nx + x] = v


## A river, crevasse or bridge along a bent line.
func _run(layer: PackedByteArray, line: PackedVector2Array, half: float, rough: float, v: int = 1) -> void:
	for i in line.size() - 1:
		var r := Rect2(line[i], Vector2.ZERO).expand(line[i + 1]).grow(half + rough)
		for y in range(maxi(0, int(r.position.y / CELL)), mini(ny, int(r.end.y / CELL) + 1)):
			for x in range(maxi(0, int(r.position.x / CELL)), mini(nx, int(r.end.x / CELL) + 1)):
				var p := Vector2(x + 0.5, y + 0.5) * CELL
				if p.distance_to(Geometry2D.get_closest_point_to_segment(p, line[i], line[i + 1])) < half + rough * _wobble(p):
					layer[y * nx + x] = v


## Evenly spaced points along a line, with the direction there.
func _along(line: PackedVector2Array, every: float) -> Array:
	var out := []
	var left := every * 0.6
	for i in line.size() - 1:
		var d := line[i].distance_to(line[i + 1])
		while left < d:
			out.append([line[i].lerp(line[i + 1], left / d), (line[i + 1] - line[i]).angle()])
			left += every
		left -= d
	return out


## A line that wanders from one point to another.
func _wander(a: Vector2, b: Vector2, steps: int, stray: float) -> PackedVector2Array:
	var out := PackedVector2Array([a])
	var side := (b - a).normalized().orthogonal()
	for i in range(1, steps):
		out.append(a.lerp(b, float(i) / steps) + side * _f(-stray, stray))
	out.append(b)
	return out


func _slabs(layer: PackedByteArray) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var open_ := {}
	for y in ny + 1:
		var row := {}
		var x := 0
		while x < nx and y < ny:
			var x0 := x
			while x < nx and layer[y * nx + x] == 1:
				x += 1
			if x > x0:
				var key := Vector2i(x0, x)
				row[key] = open_.get(key, y)
			x += 1
		for key: Vector2i in open_:
			if not row.has(key):
				out.append(Rect2(key.x * CELL, open_[key] * CELL, (key.y - key.x) * CELL, (y - open_[key]) * CELL))
		open_ = row
	return out


func _free(r: Rect2, margin: float) -> bool:
	var g := r.grow(margin)
	if not Rect2(Vector2(EDGE, EDGE), field - Vector2(EDGE, EDGE) * 2.0).encloses(r.grow(minf(margin, 20.0))):
		return false
	for list: Array in [walls, pits, _keep]:
		for w: Rect2 in list:
			if g.intersects(w):
				return false
	for q: Array in props:
		if g.intersects(q[1]):
			return false
	for y in range(maxi(0, int(g.position.y / CELL)), mini(ny, int(g.end.y / CELL) + 1)):
		for x in range(maxi(0, int(g.position.x / CELL)), mini(nx, int(g.end.x / CELL) + 1)):
			if low[y * nx + x] == 1 or high[y * nx + x] == 1:
				return false
	return true


func _put(kind: String, at: Vector2, margin: float = 0.0) -> bool:
	var r := Rect2((at - PROPS[kind] * 0.5).round(), PROPS[kind])
	if not _free(r, margin):
		return false
	props.append([kind, r])
	return true


func _scatter(kind: String, n: int, within: Rect2 = Rect2(Vector2.ZERO, field), margin: float = 60.0) -> void:
	for i in n:
		for attempt in 30:
			if _put(kind, within.position + within.size * Vector2(_rng.randf(), _rng.randf()), maxf(margin, 70.0)):  # a gap foes can find a way through
				break


func _wall(r: Rect2) -> void:
	walls.append(r)
	strips.append(r)


func _roof(size: int, at: Vector2) -> Rect2:
	var r := Rect2(at, ROOFS[stage][size])
	walls.append(r)
	roofs.append(["%s_%d" % [stage, size], r, _i(0, 2)])
	return r


## A round building: solid as a stack of slabs, drawn as one roof.
func _round(name: String, at: Vector2, r: float) -> void:
	var y := -r
	while y < r:
		var w := sqrt(maxf(0.0, r * r - pow(y + 10.0, 2.0)))
		if w > 10.0:
			walls.append(Rect2(at.x - w, at.y + y, w * 2.0, 20.0))
		y += 20.0
	rounds.append([name, at, r])


func _mirror(at: Vector2) -> Array:
	var d := at - start
	return [start + d, start + Vector2(-d.x, d.y), start + Vector2(d.x, -d.y), start - d]


## Every cell someone this wide can walk to from the start.
func _flood(clear: float) -> PackedByteArray:
	var shut := PackedByteArray()
	shut.resize(nx * ny)
	var reach := int((clear + 19.0) / CELL)
	for y in ny:
		for x in nx:
			if low[y * nx + x] == 1 or high[y * nx + x] == 1:
				for yy in range(maxi(0, y - reach), mini(ny, y + reach + 1)):
					for xx in range(maxi(0, x - reach), mini(nx, x + reach + 1)):
						shut[yy * nx + xx] = 1
	var solid: Array = walls + pits + bulk
	for q: Array in props:
		solid.append(q[1])
	for r: Rect2 in solid:
		var g := r.grow(clear)
		for y in range(maxi(0, ceili(g.position.y / CELL - 0.5)), mini(ny, floori(g.end.y / CELL - 0.5) + 1)):
			for x in range(maxi(0, ceili(g.position.x / CELL - 0.5)), mini(nx, floori(g.end.x / CELL - 0.5) + 1)):
				shut[y * nx + x] = 1
	var seen := PackedByteArray()
	seen.resize(nx * ny)
	var todo := PackedInt32Array([int(start.y / CELL) * nx + int(start.x / CELL)])
	while not todo.is_empty():
		var i := todo[-1]
		todo.remove_at(todo.size() - 1)
		if seen[i] == 1 or shut[i] == 1:
			continue
		seen[i] = 1
		var x := i % nx
		if x > 0:
			todo.append(i - 1)
		if x < nx - 1:
			todo.append(i + 1)
		if i >= nx:
			todo.append(i - nx)
		if i < nx * (ny - 1):
			todo.append(i + nx)
	return seen


## Ground that cannot be walked to is filled in, so nothing can be stranded there. Small pockets behind props just close.
func _seal(into: PackedByteArray) -> void:
	_cut(into)
	into = _grow(into)
	_sink()
	if landmark != Vector2.INF:
		for q: Array in Marks.SLABS[stage]:
			bulk.append(Rect2(landmark + Vector2(q[0], q[2]), Vector2(q[1] - q[0], q[3] - q[2])))
	_seen = _flood(15.0)
	var solid: Array = walls + pits + bulk
	for q: Array in props:
		solid.append(q[1])
	var lost := {}
	for i in nx * ny:
		if _seen[i] == 0 and low[i] == 0 and high[i] == 0:
			var c := Vector2(i % nx + 0.5, i / nx + 0.5) * CELL
			if not solid.any(func(r: Rect2) -> bool: return r.grow(15.0).has_point(c)):
				lost[i] = true
	while not lost.is_empty():
		var patch := [lost.keys()[0]]
		lost.erase(patch[0])
		var head := 0
		while head < patch.size():
			var i: int = patch[head]
			head += 1
			for j: int in [i - 1, i + 1, i - nx, i + nx]:
				if lost.erase(j):
					patch.append(j)
		for i: int in patch:
			if patch.size() >= 9:
				into[i] = 1
			else:
				stops.append(Rect2(i % nx * CELL, i / nx * CELL, CELL, CELL))
	_stock()


## Places on open ground, clear of everything and of each other.
func _spots(n: int, clear: float, from_start: float, apart: float) -> Array:
	var out := []
	for attempt in 900:
		if out.size() >= n:
			break
		var at := Vector2(_snap(_f(120.0, field.x - 120.0)), _snap(_f(120.0, field.y - 120.0))) + Vector2(20, 20)
		if _seen[int(at.y / CELL) * nx + int(at.x / CELL)] == 0 or at.distance_to(start) < from_start:
			continue
		if out.any(func(o: Vector2) -> bool: return o.distance_to(at) < apart) or not _free(Rect2(at, Vector2.ZERO).grow(clear), 0.0):
			continue
		out.append(at)
	for at: Vector2 in out:
		_keep.append(Rect2(at, Vector2.ZERO).grow(clear))
	return out


func _shrines() -> void:
	for at: Vector2 in _spots(2, 80.0, 760.0 if level.is_empty() else 420.0, 1300.0):
		zones.append({"kind": "shrine", "pos": at})


func _zone(kind: String, at: Vector2, r: float) -> void:
	zones.append({"kind": kind, "pos": at, "r": r})


## A corner or a side of the map, for what should stand away from the middle.
func _quarter(i: int) -> Vector2:
	return Vector2(field.x * (0.2 if i % 2 == 0 else 0.8), field.y * (0.2 if i < 2 else 0.8))


# ---- what a level does to a layout -----------------------------------------------------------------------------------
func _cell_at(p: Vector2) -> int:
	return clampi(int(p.y / CELL), 0, ny - 1) * nx + clampi(int(p.x / CELL), 0, nx - 1)


func _touches(r: Rect2, layer: PackedByteArray) -> bool:
	for y in range(clampi(int(r.position.y / CELL), 0, ny - 1), clampi(int(r.end.y / CELL), 0, ny - 1) + 1):
		for x in range(clampi(int(r.position.x / CELL), 0, nx - 1), clampi(int(r.end.x / CELL), 0, nx - 1) + 1):
			if layer[y * nx + x] == 1:
				return true
	return false


## Takes away everything that stands on these cells, picture and wall together. masonry: loose walls as well as buildings.
func _raze(where: PackedByteArray, masonry: bool = true) -> void:
	for q: Array in roofs.filter(func(x: Array) -> bool: return _touches(x[1], where)):
		walls.erase(q[1])
		roofs.erase(q)
	for q: Array in rounds.filter(func(x: Array) -> bool: return _touches(Rect2(x[1], Vector2.ZERO).grow(x[2]), where)):
		rounds.erase(q)
		walls = walls.filter(func(w: Rect2) -> bool: return not (absf(w.get_center().x - q[1].x) < 1.0 and w.size.y == 20.0 and absf(w.get_center().y - q[1].y) <= q[2]))
	if masonry:
		for r: Rect2 in strips.filter(func(x: Rect2) -> bool: return _touches(x, where)):
			walls.erase(r)
			strips.erase(r)
	props = props.filter(func(q: Array) -> bool: return not _touches(q[1], where))
	pits = pits.filter(func(r: Rect2) -> bool: return not _touches(r, where))
	stamps = stamps.filter(func(q: Array) -> bool: return where[_cell_at(q[1])] == 0)


## Cuts the level's shape into the layout. into: the layer this layout closes things with.
func _cut(into: PackedByteArray) -> void:
	var shape: String = level.get("shape", "")
	if stage == "city" and not level.get("whole", false):
		into = low  # a city has no rock: what is closed is open air, down to the streets below
	if shape == "":
		return
	var room := PackedByteArray()
	room.resize(nx * ny)
	var tall := _coin(0.35)
	var across := func(half: float, up: bool) -> void:
		var bend := _f(120.0, 260.0) * (1.0 if _coin() else -1.0)
		var line := PackedVector2Array([Vector2(start.x + bend, 0), Vector2(start.x - bend, field.y * 0.27), start, Vector2(start.x + bend, field.y * 0.73), Vector2(start.x - bend, field.y)]) if up else \
			PackedVector2Array([Vector2(0, start.y + bend), Vector2(field.x * 0.27, start.y - bend * 1.4), start, Vector2(field.x * 0.73, start.y + bend * 1.4), Vector2(field.x, start.y - bend)])
		_run(room, line, half, 60.0)
	match shape:
		"basin":
			_oval(room, start, Vector2(_f(1080, 1200), _f(800, 880)), 0.14)
		"gorge":
			across.call(_f(400.0, 450.0), tall)
		"cross":
			across.call(300.0, true)
			across.call(300.0, false)
			_oval(room, start, Vector2(560, 440), 0.1)
		"chambers":
			_oval(room, start, Vector2(_f(620, 700), _f(470, 530)), 0.14)
			var turn := _f(0.0, TAU)
			var n := _i(3, 4)
			for i in n:
				var a := turn + i * TAU / n + _f(-0.15, 0.15)
				var c := start + Vector2(cos(a) * 1080.0, sin(a) * 760.0)
				_oval(room, c, Vector2(_f(430, 520), _f(350, 420)), 0.16)
				_run(room, PackedVector2Array([start, c]), 150.0, 20.0)
		"twin":
			var to := Vector2(_pick([-1.0, 1.0]) * _f(1000, 1100), _pick([-1.0, 1.0]) * _f(160, 420))
			_oval(room, start, Vector2(_f(660, 740), _f(560, 640)), 0.14)
			_oval(room, start + to, Vector2(_f(560, 620), _f(560, 640)), 0.14)
			_run(room, PackedVector2Array([start, start + to]), 190.0, 24.0)
		"band":
			across.call(_f(300.0, 350.0), tall)
		"raft":
			_oval(room, start, Vector2(_f(880, 980), _f(660, 740)), 0.05)
		"plaza":
			_oval(room, start, Vector2(_f(800, 880), _f(600, 660)), 0.08)
		"thicket":
			for y in 7:
				for x in 9:
					var at := Vector2((x + 0.5 + (0.25 if y % 2 else -0.25)) * field.x / 9.0 + _f(-60, 60), (y + 0.5) * field.y / 7.0 + _f(-45, 45))
					if at.distance_to(start) > 380.0 and _coin(0.62):
						_oval(room, at, Vector2(_f(75, 125), _f(65, 105)), 0.22)
		"scar":
			var off := _pick([-1.0, 1.0]) as float * _f(480.0, 620.0)
			var line := _wander(Vector2(start.x + off, 0), Vector2(start.x + off, field.y), 6, 90.0) if tall else _wander(Vector2(0, start.y + off), Vector2(field.x, start.y + off), 7, 90.0)
			_run(room, line, 78.0, 22.0)
			for q: Array in _along(line, 620.0):
				_oval(room, q[0], Vector2(150, 150), 0.0, 0)
	for z: Dictionary in zones:
		if z.kind == "lane":  # the traffic keeps its road through anything
			_box(room, z.rect.grow(20.0), 1 if shape in CLOSED else 0) if shape != "plaza" else null
	if shape in ["band", "raft", "plaza"]:  # laid over the gaps
		_raze(room)
		for i in nx * ny:
			if room[i] == 1:
				low[i] = 0
				high[i] = 0
				ford[i] = 0
		return
	var shut := room
	if shape in CLOSED:
		_oval(room, start, Vector2(340, 280), 0.0)
		shut = PackedByteArray()
		shut.resize(nx * ny)
		var filled := low.count(1) + high.count(1) > nx * ny * 0.45  # a layout of islands has no floor of its own out there
		for i in nx * ny:
			shut[i] = 1 - room[i]
			if filled and room[i] == 1:
				low[i] = 0
				high[i] = 0
	else:
		_oval(shut, start, Vector2(340, 280), 0.0, 0)
	_raze(shut)
	for i in nx * ny:
		if shut[i] == 1:
			low[i] = 0
			high[i] = 0
			ford[i] = 0
			into[i] = 1


## Lays the sub-biome: what stood there goes, pools of its own open, its own things grow.
func _sink() -> void:
	if not level.has("deep"):
		return
	var kit: Dictionary = Planets.DEEPS[level.deep]
	if level.get("whole", false):
		deep.fill(1)
	else:
		var best := start
		var most := -1
		for attempt in 12:  # where the most of it can be walked on
			var at := field * 0.5 + Vector2.from_angle(_f(0.0, TAU)) * Vector2(_f(900, 1700), _f(700, 1300))
			var open := 0
			for y in range(-6, 7):
				for x in range(-9, 10):
					var i := _cell_at(at + Vector2(x, y) * 60.0)
					open += 1 - maxi(low[i], high[i])
			if open > most:
				most = open
				best = at
		_oval(deep, best, Vector2(_f(840, 980), _f(640, 740)), 0.3)
		_oval(deep, start, Vector2(300, 260), 0.0, 0)
		for z: Dictionary in zones:
			if z.kind == "lane":
				_box(deep, z.rect.grow(20.0), 0)
	_raze(deep, false)
	zones = zones.filter(func(z: Dictionary) -> bool: return not (z.kind == "ice" and deep[_cell_at(z.pos)] == 1) and not (z.kind == "lane" and level.get("whole", false)))
	for i in ceili(kit.pools * 1.5):
		for attempt in 20:
			var at := Vector2(_f(160, field.x - 160), _f(160, field.y - 160))
			if deep[_cell_at(at)] == 1 and at.distance_to(start) > 470.0 and _free(Rect2(at, Vector2.ZERO).grow(110.0), 80.0):
				_oval(low, at, Vector2(_f(100, 190), _f(80, 130)), 0.26)
				break
	for i in nx * ny:  # and nothing of it leaks past its edge
		if deep[i] == 1:
			area[i] = 0
			ford[i] = 0
	for kind: String in kit.props:
		for i in ceili(kit.props[kind] * (1.6 if level.get("whole", false) else 0.8)):
			for attempt in 40:
				var at := Vector2(_f(100, field.x - 100), _f(100, field.y - 100))
				if deep[_cell_at(at)] == 1 and _put(kind, at, 70.0):
					break


## The hazards of the sub-biome, once it is known where anyone can walk.
func _stock() -> void:
	if not level.has("deep"):
		return
	var kit: Dictionary = Planets.DEEPS[level.deep]
	for kind: String in kit.zones:
		var clear: float = {"vent": 84.0, "well": 175.0, "spore": 125.0, "rod": 90.0, "heart": 110.0, "hand": 110.0, "focus": 110.0, "lamp": 110.0}.get(kind, 150.0)
		for i in ceili(kit.zones[kind] * (1.8 if level.get("whole", false) else 0.7)):
			for attempt in 60:
				var at := Vector2(_snap(_f(120.0, field.x - 120.0)), _snap(_f(120.0, field.y - 120.0))) + Vector2(20, 20)
				if deep[_cell_at(at)] == 0 or _seen[_cell_at(at)] == 0 or at.distance_to(start) < 340.0 or not _free(Rect2(at, Vector2.ZERO).grow(clear), 0.0):
					continue
				zones.append({"kind": kind, "pos": at, "r": {"vent": 78.0, "well": 170.0, "sink": _pick([110.0, 130.0]), "spore": _pick([100.0, 120.0]), "gust": 230.0, "honey": 120.0, "rod": 125.0, "heart": 330.0, "hand": 260.0, "ink": 120.0, "focus": 200.0, "lamp": 240.0}[kind],
					"dir": Vector2.from_angle(_f(0.0, TAU)), "turn": 1.0 if _coin() else -1.0, "phase": _f(0.0, 6.0), "deep": true})
				_keep.append(Rect2(at, Vector2.ZERO).grow(clear))
				break


# ---- the outskirts ---------------------------------------------------------------------------------------------------
## Lays the finished layout into the whole level. The land runs on past its old edges, mirrored; places of their own are
## opened out there, with ways to them. into: the layer this layout closes things with.
func _grow(into: PackedByteArray) -> PackedByteArray:
	var asked_low := is_same(into, low)
	if stage == "city" and not level.get("whole", false):
		into = low
	var sunken := is_same(into, low)
	var spare := SIZE - HEART
	var off := Vector2(_snap(spare.x * _pick([0.0, 0.35, 0.5, 0.65, 1.0])), _snap(spare.y * _pick([0.0, 0.5, 1.0])))
	var heart := Rect2(off, HEART)
	var core := _flood(50.0)
	_spread(off)
	walls = walls.slice(4)
	for list: Array in [walls, pits, strips, _keep]:
		for i in list.size():
			list[i] = Rect2(list[i].position + off, list[i].size)
	for q: Array in props + roofs:
		q[1] = Rect2(q[1].position + off, q[1].size)
	for q: Array in rounds + stamps:
		q[1] += off
	for q: Array in decks:
		q[0] += off
	for z: Dictionary in zones:
		if z.has("pos"):
			z.pos += off
		if z.kind == "lane":  # the traffic crosses all of it
			z.rect.position += off
			if z.rect.size.x > z.rect.size.y:
				z.rect.position.x = 0.0
				z.rect.size.x = SIZE.x
			else:
				z.rect.position.y = 0.0
				z.rect.size.y = SIZE.y
		elif z.has("rect"):
			z.rect.position += off
	start += off
	walls.append_array([Rect2(0, 0, SIZE.x, EDGE), Rect2(0, SIZE.y - EDGE, SIZE.x, EDGE), Rect2(0, 0, EDGE, SIZE.y), Rect2(SIZE.x - EDGE, 0, EDGE, SIZE.y)])
	field = SIZE
	nx = NX
	ny = NY
	into = low if sunken else high
	var open := PackedByteArray()
	open.resize(NX * NY)
	var rooms := _places(heart)
	var ends: Array[Vector2] = []
	var lines: Array = []
	for i in rooms.size():
		var c: Vector2 = rooms[i][0]
		_oval(open, c, rooms[i][1], 0.18)
		var to := start
		for k in core.size():  # the nearest ground of the old layout that a big foe can stand on
			if core[k] == 1:
				var p := Vector2(k % 80 + 0.5, k / 80 + 0.5) * CELL + off
				if p.distance_squared_to(c) < to.distance_squared_to(c):
					to = p
		if i > 0 and i % 2 == 1 and ends[i - 1].distance_to(c) < 1500.0:  # every other one is also joined to the last
			lines.append([ends[i - 1], c, 105.0])
		lines.append([to, c, 72.0 if rooms[i][2] == "nook" else _f(125.0, 175.0)])
		ends.append(c)
		places.append(c)
	arena = ends[0]
	for q: Array in lines:
		_run(open, _wander(q[0], q[1], maxi(2, int(q[0].distance_to(q[1]) / 260.0)), 70.0), q[2], 22.0)
	for z: Dictionary in zones:
		if z.kind == "lane":
			var beyond := PackedByteArray()
			beyond.resize(NX * NY)
			_box(beyond, z.rect.grow(20.0))
			for i in NX * NY:
				if beyond[i] == 1 and not heart.has_point(Vector2(i % NX + 0.5, i / NX + 0.5) * CELL):
					open[i] = 1
	_raze(open)
	for i in NX * NY:
		if open[i] == 1:
			low[i] = 0
			high[i] = 0
			ford[i] = 0
	_furnish(rooms, heart)
	return low if asked_low else high


## Every layer onto the larger grid. Outside the old edges the land is its own mirror picture.
func _spread(off: Vector2) -> void:
	var o := Vector2i(off / CELL)
	var turn := func(v: int, n: int) -> int:
		v = posmod(v, 2 * n)
		return v if v < n else 2 * n - 1 - v
	var from := PackedInt32Array()
	from.resize(NX * NY)
	for y in NY:
		for x in NX:
			from[y * NX + x] = turn.call(y - o.y, 60) * 80 + turn.call(x - o.x, 80)
	var grown := []
	for layer: PackedByteArray in [low, high, area, ford]:
		var out := PackedByteArray()
		out.resize(NX * NY)
		for i in NX * NY:
			out[i] = layer[from[i]]
		grown.append(out)
	low = grown[0]
	high = grown[1]
	area = grown[2]
	ford = grown[3]
	deep.resize(NX * NY)


## Where the outlying places lie: [middle, radii, kind]. The first is the arena.
func _places(heart: Rect2) -> Array:
	var out := []
	var kinds := ["arena", "camp", "field", "camp", "nook", "field", "camp", "nook", "field", "camp", "nook", "field"].slice(0, _i(10, 12))
	if Art.DONE.has(stage):
		kinds[2] = "landmark"
	for kind: String in kinds:
		var r: Vector2 = Vector2(480, 355) if kind == "landmark" else {"arena": Vector2(_f(480, 560), _f(400, 460)), "camp": Vector2(_f(330, 400), _f(280, 330)), "field": Vector2(_f(340, 440), _f(280, 340)), "nook": Vector2(_f(170, 210), _f(150, 180))}[kind]
		var best := Vector2.INF
		var most := -INF
		for attempt in 60:
			var c := Vector2(_f(r.x + 60.0, SIZE.x - r.x - 60.0), _f(r.y + 60.0, SIZE.y - r.y - 60.0))
			var inside := Rect2(c - r, r * 2.0).intersection(heart).get_area() / (r.x * r.y * 4.0)
			var near := 1500.0
			for q: Array in out:
				near = minf(near, c.distance_to(q[0]) - r.x - q[1].x)
			var worth := near * 0.6 - inside * 2600.0 - maxf(0.0, 900.0 - c.distance_to(start)) * 4.0
			if worth > most:
				most = worth
				best = c
		if most > -1500.0 or kind == "arena":
			out.append([best, r, kind])
	return out


## Puts there what stands in the old layout too, so the outskirts look like the same world.
func _furnish(rooms: Array, heart: Rect2) -> void:
	_keep.append(Rect2(arena, Vector2.ZERO).grow(330.0))
	for q: Array in rooms:
		if q[2] == "camp":
			_camp(q[0], q[1])
		elif q[2] == "landmark":
			landmark = q[0].round()
			_keep.append(Rect2(landmark, Vector2.ZERO).grow_individual(400, 270, 400, 270))
		elif q[2] == "arena":  # a ring of pillars, wide enough apart to run between
			var kind: String = {"ruins": "pillar", "rime": "icespire", "dunes": "obelisk", "city": "mast", "bloom": "bulb", "ember": "coil", "tide": "mast", "rift": "monolith",
				"steppe": "drumstone", "hive": "waxspire", "thunder": "rodmast", "marrow": "tooth", "orrery": "pendulumcase", "archive": "globe", "glass": "prism", "nadir": "blackstele"}[stage]
			var turn := _f(0.0, TAU)
			for i in 6:
				_put(kind, q[0] + Vector2.from_angle(turn + i * TAU / 6.0) * q[1] * 0.84)
	if stage in ["archive", "glass", "nadir"]:  # what is built there goes on out here, mirrored like the land
		for r: Rect2 in strips.duplicate():
			for sx in 3:
				for sy in 3:
					var x: float = [2.0 * heart.position.x - r.end.x, r.position.x, 2.0 * heart.end.x - r.end.x][sx]
					var y: float = [2.0 * heart.position.y - r.end.y, r.position.y, 2.0 * heart.end.y - r.end.y][sy]
					var to := Rect2(Vector2(x, y), r.size)
					if (sx != 1 or sy != 1) and _free(to, 24.0) and not rooms.any(func(q: Array) -> bool: return Rect2(q[0] - q[1] * 0.85, q[1] * 1.7).intersects(to)):
						_wall(to)
	var outside := func(at: Vector2) -> bool: return not heart.has_point(at)
	if stage == "city":  # and the city goes on
		for i in 26:
			for attempt in 12:
				var size := _i(0, 5)
				var r := Rect2(Vector2(_snap(_f(80, SIZE.x - 600)), _snap(_f(80, SIZE.y - 500))), ROOFS.city[size])
				if not heart.intersects(r) and _free(r, 110.0) and not rooms.any(func(q: Array) -> bool: return Rect2(q[0], Vector2.ZERO).grow(120.0).intersects(r)):
					_roof(size, r.position)
					break
	var tally := {}
	for q: Array in props:
		tally[q[0]] = tally.get(q[0], 0) + 1
	for kind: String in tally:
		for i in ceili(tally[kind] * 0.9):
			for attempt in 24:
				var at := Vector2(_f(80, SIZE.x - 80), _f(80, SIZE.y - 80))
				if outside.call(at) and _put(kind, at, 72.0):
					break
	for st: Array in stamps.duplicate():
		if _coin(0.6):
			var at := Vector2(_f(200, SIZE.x - 200), _f(200, SIZE.y - 200))
			if outside.call(at) and low[_cell_at(at)] == 0 and high[_cell_at(at)] == 0:
				stamps.append([st[0], at, st[2] + _f(-0.4, 0.4) if st[2] != 0.0 else 0.0, st[3]])


## A place somebody built: huts, a broken enclosure, stores.
func _camp(at: Vector2, r: Vector2) -> void:
	_keep.append(Rect2(at, Vector2.ZERO).grow(95.0))  # the middle stays free for what is found there
	var side := 1.0 if _coin() else -1.0
	if ROOFS.has(stage) and stage != "city":
		var size := _i(1, ROOFS[stage].size() - 1) if stage != "rift" else 0
		var s: Vector2 = ROOFS[stage][size]
		var to := Rect2((at + Vector2(side * (r.x * 0.62) - s.x * 0.5, -s.y * 0.5)).round(), s)
		if _free(to, 24.0):
			_roof(size, to.position)
	elif stage in ["ruins", "bloom", "ember", "hive", "marrow", "orrery", "archive", "glass", "nadir"]:
		for w: Rect2 in [Rect2(-200, -170, 150, 40), Rect2(60, -170, 140, 40), Rect2(side * 200.0 - 20.0, -130, 40, 110), Rect2(side * 200.0 - 20.0, 70, 40, 100), Rect2(-side * 120.0 - 60.0, 140, 120, 40)]:
			var wall := Rect2(w.position + at.round(), w.size)
			if _coin(0.8) and _free(wall, 0.0):
				_wall(wall)
	elif stage == "dunes" and _free(Rect2(at + Vector2(side * r.x * 0.6, 0), Vector2.ZERO).grow(130.0), 20.0):
		_round("dome_dunes", (at + Vector2(side * r.x * 0.6, 0)).round(), 100.0)
	for i in 5:
		var a := _f(0.0, TAU)
		_put({"ruins": "rubble", "rime": "crate", "dunes": "crate", "city": "crate", "bloom": "rubble", "ember": "crate", "tide": "crate", "rift": "shard_stone",
			"steppe": "cairn", "hive": "cocoon", "thunder": "hexstone", "marrow": "vertebra", "orrery": "gear", "archive": "bookstack", "glass": "glassflower", "nadir": "mourner"}[stage], at + Vector2(cos(a) * r.x, sin(a) * r.y) * _f(0.5, 0.8), 26.0)
