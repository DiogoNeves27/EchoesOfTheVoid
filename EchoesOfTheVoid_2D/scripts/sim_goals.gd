class_name SimGoals
extends SimMini
## What each kind of level asks for, and when it is done. Planets.KINDS names them.

const NEEDED := {"hunt": 3, "beacons": 3, "nests": 3, "vault": 4}  # where a level gives no count

var _marks_out := 0  # champions sent so far
var _mark_in := 0.0
var _stray_at := -1.0
const CHAMPION := 5  # how many a champion counts for where foes are counted
const PARTIES := [0.35, 0.7]  # how far the count has come when a war party arrives
const PASSING := 1.6  # seconds to stand in the gate
const SIGHT := Vector2i(15, 9)  # how many cells the hero sees to each side and up and down: about what every screen shows

var explored := PackedByteArray()  # one for each cell of the level: 1 once it has been seen
var explored_n := 0
var shown := 0  # how often a piece of the map was given away: the picture of it is drawn whole again
var _looked := Vector2i(-99, -99)
var _elite_in := 55.0
var _parties := 0  # sent so far
var _kills_then := 0  # when the way opened: those are paid for
var _cleared_in := -1.0  # a moment between the last blow and the end


func needed() -> int:
	return task.get("count", NEEDED.get(task.get("kind", ""), 0))


## How many of them are done.
func score() -> int:
	match task.get("kind", ""):
		"hunt":
			return _marks_out - enemies.filter(func(e: Foe) -> bool: return e.goal and e.hp > 0.0).size()
		"beacons", "nests", "vault":
			return events.filter(func(e: Dictionary) -> bool: return e.has("goal") and e.state == "done").size()
		"survive", "storm":
			return mini(world_kills + (CHAMPION - 1) * world_elites, needed())
	return 0


## What the level asks for is done, so its miniboss comes. Nothing here ends a level: only its fall does.
func called() -> bool:
	if task.kind in ["lord", "boss"]:
		return false
	return score() >= needed() or (task.kind in ["survive", "storm"] and t >= run_length * 1.4)  # it does not wait for ever on a weak build


func _claim(sites: Array, roll: RandomNumberGenerator) -> Array:
	_marks_out = 0
	_parties = 0
	_mark_in = 6.0
	_cleared_in = -1.0
	_stray_at = -1.0
	if task.is_empty():
		return sites
	if task.kind in ["survive", "storm"]:
		task = task.duplicate()
		task.count = mini(400, 45 + int(50.0 * _hour()))
	if not task.kind in ["boss", "lord", "vault"] and (Planets.OMENS[omen].has("strays") or (depth() > 1.0 and roll.randf() < 0.08)):
		_stray_at = run_length * roll.randf_range(0.25, 0.5)
	while shrines.size() > int(task.kind != "boss"):  # one to a level, none where a tyrant waits; the others leave the ground and the map too
		var extra: Vector2 = shrines.pop_at(roll.randi() % shrines.size()).pos
		for z: Dictionary in world.zones.filter(func(q: Dictionary) -> bool: return q.kind == "shrine" and q.pos == extra):
			world.zones.erase(z)
	if not task.kind in ["beacons", "nests", "vault"]:
		return sites
	sites = sites.duplicate()
	if task.kind == "vault" and not sites.is_empty():
		events.append({"kind": "merchant", "pos": sites.pop_at(roll.randi() % sites.size()), "hold": 0.0, "state": "wait"})
	for i in mini(needed(), sites.size()):
		var e := {"kind": {"beacons": "beacon", "nests": "nest", "vault": "cache"}[task.kind], "pos": sites.pop_at(roll.randi() % sites.size()), "hold": 0.0, "state": "wait", "goal": true}
		if e.kind == "nest":
			e.foe = spawn_foe("pod", e.pos)
			e.foe.hp *= 6.0
			e.foe.max_hp = e.foe.hp
			e.foe.goal = true
			e.state = "on"
		events.append(e)
	task = task.duplicate()
	task.count = events.filter(func(e: Dictionary) -> bool: return e.has("goal")).size()  # never more than there is room for
	return sites


func _open(e: Dictionary) -> void:
	super(e)
	if e.kind == "beacon":
		_got(e)
		_ring(e.pos, 260.0, "amber", 0.7)
		_blast(e.pos, 190.0, 40.0 * might(), 30.0, "amber", "power")
		_formation_in = minf(_formation_in, 1.0)  # the light is seen from far off
		sounds.append("rise")
		say("Beacon %d of %d" % [score(), needed()], "")


func _go_on(e: Dictionary, dt: float) -> void:
	super(e, dt)
	if e.kind == "nest" and e.foe.hp <= 0.0:
		_got(e)
		var from := gems.size()
		_drop_motes(e.pos, 1)
		_mark_loot(from)
		_formation_in = minf(_formation_in, 1.0)
		say("Nest %d of %d broken" % [score(), needed()], "")


static func sees_cell(from: Vector2i, c: Vector2i) -> bool:
	return pow(float(c.x - from.x) / SIGHT.x, 2.0) + pow(float(c.y - from.y) / SIGHT.y, 2.0) <= 1.0


func in_sight(p: Vector2) -> bool:
	return sees_cell(world._cell(pos), world._cell(p))


## A find or a sleeping miniboss belongs on the map: seen, or pointed out by the compass.
func charted(p: Vector2) -> bool:
	return known(p) or artifacts.has("compass")


## Whether the hero has seen this place in this level.
func known(p: Vector2) -> bool:
	var c := world._cell(p)
	return not explored.is_empty() and explored[c.y * world._cols + c.x] == 1


## How far the hero sees now, in cells: some things carry the eye further.
func sight() -> Vector2i:
	return Vector2i((Vector2(SIGHT) * (1.0 + 0.12 * perks.get("eye", 0)) * (2.0 if artifacts.has("atlas") else 1.0)).round())


func _look_round() -> void:
	var c := world._cell(pos)
	if c == _looked:
		return
	_looked = c
	var far := sight()
	for y in range(maxi(0, c.y - far.y), mini(world._rows, c.y + far.y + 1)):
		for x in range(maxi(0, c.x - far.x), mini(world._cols, c.x + far.x + 1)):
			var i := y * world._cols + x
			if explored[i] == 0 and pow(float(c.x - x) / far.x, 2.0) + pow(float(c.y - y) / far.y, 2.0) <= 1.0:
				explored[i] = 1
				explored_n += 1


## How much of the ground anyone can walk to has been seen, 0..1.
func seen_share() -> float:
	if world == null or explored.is_empty():
		return 0.0
	var all := 0
	var got := 0
	for i in explored.size():
		if world._reach[i] == 1:
			all += 1
			got += explored[i]
	return float(got) / maxf(1.0, all)


func _reveal(at: Vector2, cells: Vector2i) -> void:
	var c := world._cell(at)
	for y in range(maxi(0, c.y - cells.y), mini(world._rows, c.y + cells.y + 1)):
		for x in range(maxi(0, c.x - cells.x), mini(world._cols, c.x + cells.x + 1)):
			var i := y * world._cols + x
			if explored[i] == 0 and pow(float(c.x - x) / cells.x, 2.0) + pow(float(c.y - y) / cells.y, 2.0) <= 1.0:
				explored[i] = 1
				explored_n += 1
	shown += 1


func _forget() -> void:
	explored = PackedByteArray()
	explored.resize(world._cols * world._rows)
	explored_n = 0
	_looked = Vector2i(-99, -99)
	_look_round()


func goals() -> Array:
	var out := super()
	if way_open:
		out.append(["gate", gate.pos, -2.0])
	for e: Dictionary in events:
		if e.has("goal") and e.state != "done":
			out.append([e.kind, e.pos, -2.0])
	for e: Foe in enemies:
		if e.goal and e != lord and e.speed > 0.0 and e.hp > 0.0:
			out.append(["hunt", e.pos, -2.0])
	if lord_fights():
		out.append(["lord", lord.pos, -2.0])
	return out


## Watches over what the level is about. Called once a step.
func _goal_step(dt: float) -> void:
	if task.is_empty() or ended:
		return
	if _opening:
		_open_way()
	if way_open:
		_gate_step(dt)
		return
	if _stray_at >= 0.0 and t >= _stray_at:
		_stray_at = -1.0
		_send_stray()
	_mini_watch(called())
	if _cleared_in >= 0.0:
		_cleared_in -= dt
		if _cleared_in < 0.0:
			_open_way()
		return
	if task.kind == "hunt":
		_mark_in -= dt
		if _marks_out < needed() and (_mark_in <= 0.0 or (_marks_out > 0 and score() == _marks_out)):
			_send_mark()
	if counting() and _parties < PARTIES.size() and score() >= needed() * PARTIES[_parties]:
		_parties += 1
		_send_party()
	if lord_felled and task.kind != "boss" and (task.kind == "lord" or called()):
		_cleared_in = 1.4
		_call_home()


## The level is won: paid out at once, and quiet but for what the finds still hold. The gate stands a little way off.
func _open_way() -> void:
	_opening = false
	way_open = true
	won = true
	_pay_out()
	_kills_then = kills
	inv = maxf(inv, 1.5)
	var held := []
	for e: Dictionary in events:
		if e.has("foe") and e.state != "done":
			held.append(e.foe)
	_scatter(held + enemies.filter(func(e: Foe) -> bool: return e.ai == "none" or e.owed == "stray"))
	_call_home()
	gate = {"pos": _gate_place(), "t": 0.0, "hold": 0.0}
	_ring(gate.pos, 150.0, "amber", 0.8)
	say("%s: cleared" % task.name, "The gate is open. Stay as long as you like")
	sounds.append("victory" if planet_won() else "rise")


## In sight, on free ground, and as far as may be from anything that lies there to be picked up.
func _gate_place() -> Vector2:
	var best := Vector2.INF
	var room := -1.0
	for r: float in [190.0, 240.0, 150.0]:
		for i in 12:
			var at := pos + Vector2.from_angle(i * TAU / 12.0 - PI * 0.5) * r
			if world.blocked(at, 40.0) or not world.reachable(at) or not world.clear_line(pos, at, 14.0):
				continue
			var free := 200.0
			for g: Dictionary in gems:
				free = minf(free, at.distance_to(g.pos))
			for e: Dictionary in events:
				if e.state != "done":
					free = minf(free, at.distance_to(e.pos) * 0.6)
			if free > room:
				room = free
				best = at
	return best if best != Vector2.INF else world.push_out(pos + Vector2(0, -120), 30.0)


func _gate_step(dt: float) -> void:
	gate.t += dt
	gate.hold = gate.hold + dt if pos.distance_to(gate.pos) < GATE else maxf(0.0, gate.hold - dt * 2.0)
	if gate.hold >= PASSING and choices.is_empty():
		walk_on()


## Through the gate. What was felled since the level was won is still to be paid.
func walk_on() -> void:
	if ended or not way_open:
		return
	_pay(0, kills - _kills_then)
	ended = true
	if not choices.is_empty() and choice_kind in ["level", "chest", "artifact"]:  # cards dealt in this very step are dealt again at the next stop
		if choice_kind == "artifact":
			relics_waiting += 1
		else:
			chests_waiting += 1
	choices = []
	_scatter([])
	_ring(pos, 170.0, "cyan", 0.6)
	sounds.append("portal")


## Finds the hero knows of and has not used.
func left_here() -> int:
	return events.filter(func(e: Dictionary) -> bool: return e.state in ["wait", "on"] and charted(e.pos)).size()


## Whether foes are what this level asks for, and there are still some to go.
func counting() -> bool:
	return task.get("kind", "") in ["survive", "storm"] and lord == null and score() < needed()


## Not more of the same: this planet's own hunters, in formation, behind a champion.
func _send_party() -> void:
	var known_: Array = _seen.keys().filter(func(k: String) -> bool: return brood.foes[k].speed > 0.0)
	var own := known_.filter(func(k: String) -> bool: return k != brood.waves[0][0])
	_form(["escort", "battery"][_parties % 2])
	for i in 2 + int(_hour() * 0.5):
		if not own.is_empty():
			_enter(own[(i + _parties) % own.size()], pos + Vector2.from_angle(rng.randf() * TAU) * 1000.0)
	var at := spawn_point(30.0)
	if at != Vector2.INF:
		spawn_foe(known_[-1] if not known_.is_empty() else brood.waves[0][0], at, Data.ELITES.keys()[rng.randi() % Data.ELITES.size()])
	_elite_in = maxf(_elite_in, 12.0)
	say("A war party", "Its champion counts for %d" % CHAMPION)
	sounds.append("omen")


func _send_mark() -> void:
	var at := spawn_point(30.0)
	if at == Vector2.INF:
		return
	_mark_in = 20.0
	_marks_out += 1
	var pool: Array = brood.waves.filter(func(w: Array) -> bool: return brood.foes[w[0]].speed > 0.0 and brood.foes[w[0]].ai != "cinder")
	var affix: String = Data.ELITES.keys()[rng.randi() % Data.ELITES.size()]
	var e := spawn_foe(pool[mini(pool.size() - 1, rng.randi() % (1 + _marks_out))][0], at, affix)
	e.goal = true
	say("Marked: %s" % brood.foes[e.kind].name, "%d of %d. Hunt it down" % [_marks_out, needed()])
	sounds.append("roar")


## Something that does not belong on this planet.
func _send_stray() -> void:
	var at := spawn_point(30.0)
	if at == Vector2.INF or not brood.foes.has("stray"):
		return
	var e := spawn_foe("stray", at, Data.ELITES.keys()[rng.randi() % Data.ELITES.size()])
	e.owed = "stray"
	feats.stray = true
	say("A stray from %s" % brood.foes.stray.home, "It is worth more than it is dangerous. It is dangerous")
	sounds.append("omen")


func _foe_step(e: Foe, dt: float) -> void:
	if e.ai == "lord":
		_mini_step(e, dt)
	else:
		super(e, dt)


func _kill(e: Foe) -> void:
	var from := gems.size()
	super(e)
	_mark_loot(from)


## What a foe left behind, as opposed to what a find paid.
func _mark_loot(from: int) -> void:
	for i in range(from, gems.size()):
		gems[i].loot = true


func _fallen(e: Foe) -> void:
	super(e)
	match e.owed:
		"lord":
			_lord_falls(e)
		"stray":
			_drop(e.pos + Vector2(-26, 0), {"chest": true})
			_drop_motes(e.pos, 6)
			say("The stray falls", "")
			sounds.append("rise")


## What the level asks for, in a few words, for the top of the screen.
func goal_line() -> String:
	if way_open:
		var n := left_here()
		return "The gate is open" + ("" if n == 0 else ". 1 find left here" if n == 1 else ". %d finds left here" % n)
	match task.get("kind", ""):
		"survive", "storm":
			return "Foes felled: %d of %d" % [score(), needed()]
		"hunt":
			return "Champions felled: %d of %d" % [score(), needed()]
		"beacons":
			return "Beacons lit: %d of %d" % [score(), needed()]
		"nests":
			return "Nests broken: %d of %d" % [score(), needed()]
		"vault":
			return "Caches opened: %d of %d" % [score(), needed()]
		"lord":
			return "" if lord != null and lord.hp > 0.0 else "Something is coming"
		"boss":
			return "" if boss != null or won else ("%s wakes" % Data.BOSSES[boss_id].name if lord_felled else "Something stands guard")
	return ""
