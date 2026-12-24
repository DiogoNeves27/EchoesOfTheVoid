class_name Proof
## What the hero's things really come to: each weapon is tried on a dummy under the rules of the fight itself, with everything that is carried.
## So nothing shown can differ from what happens. Kept until the build changes.

const SECONDS := 6.0
const STEP := 1.0 / 30.0
const SPOTS := [70.0, 150.0, 260.0]  # how far off the dummy stands: the best of the three counts

static var _yard: World
static var _known := {}  # weapon -> what was found
static var _of := ""  # the build that was tried


static func _same(sim: Sim) -> void:
	var now := str([sim.hero_id, sim.level, sim.weapons.map(func(w: Dictionary) -> Array: return [w.id, w.lvl, w.get("aug", [])]), sim.passives, sim.mastery, sim.artifacts, sim.perks])
	if now != _of:
		_of = now
		_known = {}


## Draws the yard. While a level loads nobody sees it; on the pause screen it was a jolt.
static func ready() -> void:
	if _yard == null:
		_yard = World.new()


## The same hero on an empty yard, with one weapon in hand and the rest at rest.
static func _double(sim: Sim, id: String) -> Sim:
	ready()
	var s := Sim.new(_yard, sim.perks, 1, {"hero": sim.hero_id})
	for list: Array in [s.enemies, s.events, s.shrines]:
		list.clear()
	for key: String in ["_formation_in", "_elite_in", "_urn_in", "_weather_in"]:
		s.set(key, 1.0e6)
	s._spawn = -1.0e6
	s.level = sim.level
	s.weapons = []
	for w: Dictionary in sim.weapons:
		s.weapons.append({"id": w.id, "lvl": w.lvl, "t": 0.0 if w.id == id else 1.0e6, "aug": w.get("aug", [])})
	s.passives = sim.passives.duplicate()
	s.mastery = sim.mastery.duplicate()
	s.artifacts.assign(sim.artifacts)
	s.bosses_felled.assign(sim.bosses_felled)
	s.derive()
	s.weapons = s.weapons.filter(func(w: Dictionary) -> bool: return w.id == id)
	s.hp = s.max_hp
	s.god = true
	return s


## Whoever only hurts where the hero has walked is tried while pacing round the dummy.
const PACED := ["wake", "comet", "posts", "cradle"]

static var _job := {}  # the trial under way


## {blow: a usual blow without a critical, second: damage a second to one foe with criticals counted, blows: a second}. Empty while it is being found out.
static func weapon(sim: Sim, id: String) -> Dictionary:
	_same(sim)
	if not _known.has(id) and _job.get("id", "") != id:
		_job = {"id": id, "of": _of, "spot": -1, "left": 0, "best": {"blow": 0.0, "second": 0.0, "blows": 0.0}}
	return _known.get(id, {})


## Goes on with the trial for so many milliseconds. A screen that shows it calls this once a frame.
static func work(sim: Sim, most: float = 6.0) -> void:
	_same(sim)
	for w: Dictionary in sim.weapons if _job.is_empty() else []:  # the others while nothing is asked for, so they are known when they are looked at
		if not _known.has(w.id):
			weapon(sim, w.id)
			break
	if _job.is_empty():
		return
	if _job.of != _of:
		_job = {}
		return
	var until := Time.get_ticks_usec() + int(most * 1000.0)
	while Time.get_ticks_usec() < until and not _job.is_empty():
		if _job.left <= 0:
			_next(sim)
			continue
		_job.left -= 1
		var s: Sim = _job.sim
		s.numbers.clear()
		var way := Vector2.ZERO
		if _job.id in PACED:
			var off: Vector2 = s.pos - _job.mid
			way = off.orthogonal().normalized() - off.normalized() * clampf((off.length() - 110.0) / 40.0, -1.0, 1.0)
		s.step(STEP, way)
		s.choices.clear()
		for n: Dictionary in s.numbers:
			_job.blows.append(n.v)


## Reads off the trial that is over and sets up the one after it.
static func _next(sim: Sim) -> void:
	if _job.spot >= 0 and not _job.blows.is_empty():
		var s: Sim = _job.sim
		var blows: Array = _job.blows
		blows.sort()
		var second: float = s.damage_by.get(_job.id, 0.0) / SECONDS * (1.0 + minf(1.0, _job.crit) * (s.crit_mul - 1.0))
		if second > _job.best.second:
			_job.best = {"blow": float(blows[blows.size() / 2]), "second": second, "blows": blows.size() / SECONDS}
	_job.spot += 1
	if _job.spot >= (1 if _job.id in PACED else SPOTS.size()):
		_known[_job.id] = _job.best
		_job = {}
		return
	var s := _double(sim, _job.id)
	var e := s.spawn_foe(s.brood.waves[0][0], s.pos + Vector2({"wake": 220.0, "comet": 220.0, "posts": 195.0, "cradle": 195.0}.get(_job.id, SPOTS[_job.spot]), 0))
	_job.mid = s.pos
	if _job.id in PACED:
		_job.mid = s.pos + Vector2(110, 0)
	e.max_hp = 1.0e9
	e.hp = 5.0e8  # neither whole nor nearly gone
	e.speed = 0.0
	e.dmg = 0.0
	_job.crit = s.crit
	s.crit = 0.0
	_job.sim = s
	_job.blows = []
	_job.left = int(SECONDS / STEP)


## What one discipline adds up to on this hero: [name, without it, with it], as the rules work it out.
static func passive(sim: Sim, id: String) -> Array:
	_same(sim)
	if _known.has("p:" + id):
		return _known["p:" + id]
	var s := _double(sim, "")
	var with := _sheet(s)
	s.passives.erase(id)
	s.derive()
	var without := _sheet(s)
	var out := []
	for i in with.size():
		if with[i][1] != without[i][1]:
			out.append([with[i][0], without[i][1], with[i][1]])
	_known["p:" + id] = out
	return out


static func _sheet(s: Sim) -> Array:
	var share := func(v: float) -> String: return "%d%%" % roundi(v * 100.0)
	return [["Damage", share.call(s.dmg_mul)], ["Health", str(roundi(s.max_hp))], ["Mending a second", "%.1f" % s.regen], ["Speed", share.call(s.spd_mul)], ["Time between blows", share.call(s.cd_mul)],
		["Size", share.call(s.area)], ["Critical chance", share.call(s.crit)], ["Critical damage", share.call(s.crit_mul)], ["Duration", share.call(s.duration)],
		["Pickup reach", share.call(s.pull / Data.TUNE.pickup_radius)], ["Shield returns after", "%.1f s" % s.ward if s.ward > 0.0 else "never"], ["Dash returns after", "%.1f s" % s.dash_cooldown()], ["Barrier", str(roundi(s.skin_most()))]]
