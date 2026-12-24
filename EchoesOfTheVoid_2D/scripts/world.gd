class_name World
extends RefCounted
## The ground of one run, drawn up by Atlas from a seed: what is solid, collision against it, and a shared path field toward the hero.

const CELL := 40.0
const BUCKET := 200.0

var size := Vector2.ZERO
var stage_id := "ruins"
var place := 1  # the seed of the map
var home := 1  # the seed of the creatures: one for a whole planet
var level := {}  # the entry of Planets.LEVELS this is, or empty
var fell_back := false  # no seed worked out, which no level may do
var plan: Atlas
var start := Vector2.ZERO
var zones: Array = []  # floor effects and shrines
var walls: Array[Rect2] = []
var props: Array = []  # [kind, Rect2]
var _solids := {}  # bucket -> Array[Rect2]
var _tall := {}  # bucket -> the walls only
var _cols := 0
var _rows := 0
var _open := PackedByteArray()
var _dist := PackedInt32Array()
var _roomy := PackedByteArray()  # cells with nothing solid within ROOM of any point in them
var _wave := PackedInt32Array()  # a path field still being worked out
var _queue := PackedInt32Array()
var _head := -1
var _reach := PackedByteArray()  # cells anyone can walk to

const ROOM := 46.0  # no common foe is wider


func _init(stage: String = "ruins", the_place: int = 1, the_level: Dictionary = {}, the_home: int = -1) -> void:
	stage_id = stage
	place = the_place
	level = the_level
	plan = Atlas.new(stage, place, level)
	for attempt in 12:  # a plan that did not work out is drawn again from the next seed
		if plan.sound():
			break
		place = hash([place, attempt])
		plan = Atlas.new(stage, place, level)
	if not plan.sound():
		fell_back = true
		place = 1
		plan = Atlas.new(stage, place, level)  # known to be good: the tests check it
	home = place if the_home < 0 else the_home
	size = Atlas.SIZE
	start = plan.start
	zones = plan.zones
	walls = plan.walls
	props = plan.props
	for r: Rect2 in plan._slabs(plan.low) + plan.pits + plan.stops + plan.bulk:  # solid to walk, open to shoot across
		_add(r, _solids)
	for r: Rect2 in walls + plan._slabs(plan.high):
		_add(r, _solids)
		_add(r, _tall)
	for q: Array in props:
		_add(q[1], _solids)
	_cols = int(size.x / CELL)
	_rows = int(size.y / CELL)
	_open.resize(_cols * _rows)
	_dist.resize(_cols * _rows)
	_dist.fill(-1)
	for y in _rows:
		for x in _cols:
			_open[y * _cols + x] = 0 if blocked(Vector2(x + 0.5, y + 0.5) * CELL, 14.0) else 1
	var roomy := PackedByteArray()
	roomy.resize(_cols * _rows)
	for y in _rows:
		for x in _cols:
			roomy[y * _cols + x] = 0 if blocked(Vector2(x + 0.5, y + 0.5) * CELL, ROOM + CELL * 0.71) else 1
	_roomy = roomy
	flow_to(start)
	_reach.resize(_cols * _rows)
	for i in _dist.size():
		_reach[i] = 1 if _dist[i] >= 0 else 0


func _add(r: Rect2, into: Dictionary) -> void:
	var g := r.grow(80.0)
	for x in range(floori(g.position.x / BUCKET), floori(g.end.x / BUCKET) + 1):
		for y in range(floori(g.position.y / BUCKET), floori(g.end.y / BUCKET) + 1):
			var k := Vector2i(x, y)
			if not into.has(k):
				into[k] = []
			into[k].append(r)


## Open ground all round: most of a map, and no need to look at any wall there.
func _clear(p: Vector2) -> bool:
	if _roomy.is_empty() or p.x < 0.0 or p.y < 0.0 or p.x >= size.x or p.y >= size.y:
		return false
	return _roomy[int(p.y / CELL) * _cols + int(p.x / CELL)] == 1


func _near(p: Vector2) -> Array:
	return _solids.get(Vector2i(floori(p.x / BUCKET), floori(p.y / BUCKET)), [])


## True when a circle of this radius would touch a wall or ruin, or leave the map.
func blocked(p: Vector2, radius: float) -> bool:
	if radius <= ROOM and _clear(p):
		return false
	if p.x < radius or p.y < radius or p.x > size.x - radius or p.y > size.y - radius:
		return true
	for r: Rect2 in _near(p):
		if p.distance_squared_to(p.clamp(r.position, r.end)) < radius * radius or r.has_point(p):
			return true
	return false


## True when a point is inside one of the tall walls (ruins are low enough to shoot over).
func in_wall(p: Vector2) -> bool:
	for r: Rect2 in _tall.get(Vector2i(floori(p.x / BUCKET), floori(p.y / BUCKET)), []):
		if r.has_point(p):
			return true
	return false


## The nearest place a circle can stand, sliding along whatever it hit.
func push_out(p: Vector2, radius: float) -> Vector2:
	if radius <= ROOM and p.x >= 0.0 and p.y >= 0.0 and p.x < size.x and p.y < size.y and not _roomy.is_empty() and _roomy[int(p.y / CELL) * _cols + int(p.x / CELL)] == 1:
		return p  # as _clear says, without the call: every foe asks this in every step
	for r: Rect2 in _near(p):
		var closest := p.clamp(r.position, r.end)
		var away := p - closest
		var d := away.length()
		if d > 0.001:
			if d < radius:
				p = closest + away / d * radius
		elif r.has_point(p):  # the centre is inside: leave through the closest face
			var exits := [Vector2(r.position.x - radius, p.y), Vector2(r.end.x + radius, p.y), Vector2(p.x, r.position.y - radius), Vector2(p.x, r.end.y + radius)]
			exits.sort_custom(func(x: Vector2, y: Vector2) -> bool: return x.distance_squared_to(p) < y.distance_squared_to(p))
			var best: Vector2 = exits[0]
			for e: Vector2 in exits:  # a round pit is a stack of slabs: never leave one into the next
				if not blocked(e, radius * 0.9):  # clear of every solid and inside the map
					best = e
					break
			p = best
	return p.clamp(Vector2(radius, radius), size - Vector2(radius, radius))


## Where something dropped here can still be picked up: the nearest open ground the hero can walk to.
func landing(p: Vector2, radius: float = 14.0) -> Vector2:
	p = push_out(p, radius)
	if reachable(p) and not blocked(p, radius):
		return p
	for far in range(1, 80):  # rock can be very thick at the rim of a map
		for i in 8 + far * 2:
			var at := p + Vector2.from_angle(i * TAU / (8 + far * 2)) * far * CELL * 0.6
			if not blocked(at, radius) and reachable(at):
				return at
	return p


func clear_line(a: Vector2, b: Vector2, radius: float) -> bool:
	var steps := ceili(a.distance_to(b) / 20.0)
	for i in range(1, steps):
		if blocked(a.lerp(b, float(i) / steps), radius):
			return false
	return true


## Whether this spot lies in the level's sub-biome.
func in_deep(p: Vector2) -> bool:
	var c := _cell(p)
	return plan.deep[c.y * _cols + c.x] == 1


func _cell(p: Vector2) -> Vector2i:
	return Vector2i(clampi(int(p.x / CELL), 0, _cols - 1), clampi(int(p.y / CELL), 0, _rows - 1))


## Breadth-first distances from the Wanderer, shared by every foe that cannot see them.
func flow_to(target: Vector2) -> void:
	flow_from(target)
	flow_work(_cols * _rows)


## Starts a new field; the old one is used until flow_work has finished it.
func flow_from(target: Vector2) -> void:
	_wave.resize(_cols * _rows)
	_wave.fill(-1)
	var c := _cell(target)
	_queue = PackedInt32Array([c.y * _cols + c.x])
	_wave[_queue[0]] = 0
	_head = 0


## The last field asked for is finished. Starting over sooner would leave everyone on an old one.
func flowed() -> bool:
	return _head < 0


func cells() -> int:
	return _cols * _rows


func flow_work(count: int) -> void:
	if _head < 0:
		return
	var stop := _head + count
	var last := _wave.size() - _cols
	while _head < _queue.size() and _head < stop:
		var i := _queue[_head]
		_head += 1
		var x := i % _cols
		var next := _wave[i] + 1
		if x > 0 and _wave[i - 1] < 0 and _open[i - 1] == 1:
			_wave[i - 1] = next
			_queue.append(i - 1)
		if x < _cols - 1 and _wave[i + 1] < 0 and _open[i + 1] == 1:
			_wave[i + 1] = next
			_queue.append(i + 1)
		if i >= _cols and _wave[i - _cols] < 0 and _open[i - _cols] == 1:
			_wave[i - _cols] = next
			_queue.append(i - _cols)
		if i < last and _wave[i + _cols] < 0 and _open[i + _cols] == 1:
			_wave[i + _cols] = next
			_queue.append(i + _cols)
	if _head >= _queue.size():
		var old := _dist
		_dist = _wave
		_wave = old
		_head = -1


func reachable(p: Vector2) -> bool:
	var c := _cell(p)
	return _reach[c.y * _cols + c.x] == 1


## Direction of travel along the path field from a point, or zero when there is none.
func flow_dir(p: Vector2) -> Vector2:
	var c := _cell(p)
	var here := _dist[c.y * _cols + c.x]
	var best := here if here >= 0 else 1 << 30
	var to := Vector2i.ZERO
	for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
		var n := c + o
		if n.x < 0 or n.y < 0 or n.x >= _cols or n.y >= _rows:
			continue
		var d := _dist[n.y * _cols + n.x]
		if d < 0 or d >= best:
			continue
		if o.x != 0 and o.y != 0 and (_open[c.y * _cols + n.x] == 0 or _open[n.y * _cols + c.x] == 0):
			continue  # no corner cutting
		best = d
		to = o
	if to == Vector2i.ZERO:
		return Vector2.ZERO
	return ((Vector2(c + to) + Vector2(0.5, 0.5)) * CELL - p).normalized()
