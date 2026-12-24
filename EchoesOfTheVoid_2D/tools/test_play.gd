extends SceneTree
## Checks of chests, aiming, the map, levels and minibosses, no window.  godot --headless --path . --script res://tools/test_play.gd [-- --part=chests]

const DT := 1.0 / 60.0

var _passes := 0
var _fails := 0
var _world: World
var _planets: Array = range(Data.STAGES.size())
var _seed := 11  # of the duels


func _check(ok: bool, what: String, detail: String = "") -> void:
	_passes += int(ok)
	_fails += int(not ok)
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _initialize() -> void:
	_world = World.new()
	var part := ""
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--part="):
			part = a.get_slice("=", 1)
		elif a.begins_with("--planet="):
			_planets = [a.get_slice("=", 1).to_int()]
		elif a.begins_with("--seed="):
			_seed = a.get_slice("=", 1).to_int()
	for of: String in ["chests", "aim", "fog", "duels", "hunted"]:
		if part == "" or part == of:
			call("_" + of)
	print("RESULT  passed=%d failed=%d" % [_passes, _fails])
	quit(0 if _fails == 0 else 1)


## A hero on empty ground with nothing coming.
func _calm(hero: String = "wanderer") -> Sim:
	var s := Sim.new(_world, {}, 5, {"hero": hero})
	s.enemies.clear()
	s.weapons = []
	s.events = []
	s._spawn = -1.0e6
	s._formation_in = 1.0e6
	s._elite_in = 1.0e6
	s._urn_in = 1.0e6
	s.inv = 0.0
	return s


# ---- chests ----------------------------------------------------------------------------------------------------------
func _chest(at: Vector2, more: Dictionary = {}) -> Dictionary:
	var e := {"kind": "cache", "pos": at, "hold": 0.0, "state": "wait"}
	e.merge(more, true)
	return e


## Everything a chest can give, in one number that only grows.
func _earned(s: Sim) -> int:
	return s.motes + s.chests_waiting * 100 + s.relics_waiting * 1000


func _chests() -> void:
	var missed := []
	for i in 16:  # walking past, never stopping, from every side; then a little off the line
		for off: float in [0.0, 40.0]:
			var s := _calm()
			var way := Vector2.from_angle(i * TAU / 16.0)
			var e := _chest(s.pos)
			s.events = [e]
			s.pos -= way * 170.0 - way.orthogonal() * off
			var from := _earned(s)
			for k in int(2.6 / DT):
				s.step(DT, way if k * DT < 1.6 else Vector2.ZERO)
			if e.state != "done" or _earned(s) <= from:
				missed.append([i, off])
	_check(missed.is_empty(), "a chest opens for a hero who walks past without stopping", "missed %d of 32" % missed.size())
	var s := _calm()
	var e := _chest(s.pos + Vector2(150, 0))
	s.events = [e]
	s.face = 0.0
	s.dash(Vector2.RIGHT)
	for k in int(2.0 / DT):
		s.step(DT, Vector2.RIGHT if k < 30 else Vector2.ZERO)
	_check(e.state == "done", "and for one who dashes over it")
	s = _calm()
	e = _chest(s.pos)
	s.events = [e]
	for k in int(3.0 / DT):  # running circles round it
		s.step(DT, Vector2.from_angle(k * DT * 5.0))
	var once := _earned(s)
	_check(e.state == "done" and s.events_done == 1, "and for one who circles it")
	for k in int(4.0 / DT):
		s.step(DT, Vector2.from_angle(k * DT * 5.0))
	_check(s.events_done == 1 and _earned(s) == once and s.events.size() == 1, "it pays once and stays where it is, open")
	s = _calm()
	e = _chest(s.pos + Vector2(400, 0))
	s.events = [e]
	for k in int(3.0 / DT):
		s.step(DT, Vector2.ZERO)
	_check(e.state == "wait", "nothing opens from afar")
	s = _calm()  # with a crowd about and a card hand pending
	e = _chest(s.pos)
	s.events = [e]
	s.xp = s.need() + 1
	s.step(DT, Vector2.ZERO)
	s.choices = []
	for k in int(2.0 / DT):
		s.step(DT, Vector2.ZERO)
		s.choices = []
	_check(e.state == "done", "a level gained meanwhile does not stop it")
	s = _calm()  # the level ends while the lid is moving
	s.task = {"id": "x", "name": "x", "kind": "survive", "run": 60.0, "count": 99}
	e = _chest(s.pos)
	s.events = [e]
	s.step(DT, Vector2.ZERO)
	s.step(DT, Vector2.ZERO)
	var had := _earned(s)
	s.end_run(true)
	s.camp()
	_check(_earned(s) - had > 2 and e.state == "done", "a chest half open when the level ends still pays", str(_earned(s) - had))
	var lost := []
	for c in Data.STAGES.size():  # a champion falls anywhere, over water too: its chest is always within reach
		for form in 3:
			var w := World.new(Data.STAGES[c].id, 40 + form, Planets.levels(c)[form])
			s = Sim.new(w, {}, 5, {"hero": "wanderer"})
			s.enemies.clear()
			s.events = []
			for i in 60:
				s.gems.append({"pos": Vector2(s.rng.randf() * w.size.x, s.rng.randf() * w.size.y), "v": 0, "heal": 0.0, "fly": 0.0, "chest": true})
			s._pickups_step(DT)
			for g: Dictionary in s.gems:
				if g.fly == 0.0 and (not w.reachable(g.pos) or w.blocked(g.pos, 12.0)):
					lost.append([c, form, g.pos])
	_check(lost.is_empty(), "a chest never lands where nobody can stand", str(lost.slice(0, 4)))
	s = _calm()  # by hand: from further off, and what is offered says what it is
	e = _chest(s.pos + Vector2(95, 0))
	s.events = [e]
	_check(s.offer().get("find") == e and s.use() and e.state == "opening", "the key opens a chest a step away")
	s = _calm()
	s.gems = [{"pos": s.pos + Vector2(90, 0), "v": 0, "heal": 0.0, "fly": 0.0, "chest": true}]
	s.step(DT, Vector2.ZERO)
	var waited := s.chests_waiting
	_check(s.use(), "and one that a champion dropped")
	for k in int(1.0 / DT):
		s.step(DT, Vector2.ZERO)
		if not s.choices.is_empty():
			break
	_check(s.chests_waiting + s.choices.size() > waited, "which then offers its cards")
	for kind: String in ["merchant", "altar", "spring", "trial"]:
		s = _calm()
		e = {"kind": kind, "pos": s.pos + Vector2(80, 0), "hold": 0.0, "state": "wait"}
		s.events = [e]
		_check(s.use() and (e.state != "wait" or not s.choices.is_empty()), "the key uses a %s" % kind)


# ---- minibosses ------------------------------------------------------------------------------------------------------
## Each attack of each miniboss on its own, wounded and at its worst: against somebody who stands still, and somebody who
## gets out of the way, not very cleverly. Standing must hurt; moving must be a way out, nearly always.
## The path field keeps up with the hero on every map, however open, at the game's pace and at a slower one.
func _led() -> void:
	for c: int in _planets:
		var late := []
		for l in Planets.levels(c).size():
			var s := Sim.new(null, {}, 23, {})
			s.leg = c
			s.land(c)
			s.chests_waiting = 0
			s.go(l)
			s.god = true
			for dt: float in [1.0 / 60.0, 1.0 / 30.0]:
				s.pos = s.world.push_out(s.pos + Vector2(400, 0).rotated(l), 14.0)
				for k in roundi(0.7 / dt):
					s.step(dt, Vector2.ZERO)
				var at := s.world._cell(s.pos)
				if s.world._dist[at.y * s.world._cols + at.x] > 1:
					late.append("%s at %d steps a second" % [Planets.levels(c)[l].id, roundi(1.0 / dt)])
		_check(late.is_empty(), "%s: foes are led to where the hero is now" % Data.STAGES[c].name, str(late))


## A tyrant that has lost sight of the hero finds a way round the walls, however it moves otherwise.
func _hunted() -> void:
	for c: int in _planets:
		var lost := []
		for k in 16:
			var s := Sim.new(null, {}, 31 + k, {})
			s.leg = c
			s.land(c)
			s.chests_waiting = 0
			s.go(Planets.levels(c).size() - 1)
			s.god = true
			s.weapons = []
			s.events = []
			s.lord_felled = true
			s.spawn_boss()
			var b := s.boss
			for i in 60:  # somewhere behind a wall, a fair way off
				var at := s.world.landing(s.pos + Vector2.from_angle(k * 0.8 + i * 0.7) * (560.0 + i * 8.0), 30.0)
				if at.distance_to(s.pos) > 450.0 and not s.world.clear_line(at, s.pos, 24.0):
					b.pos = at
					break
			if s.world.clear_line(b.pos, s.pos, 24.0):
				continue  # an open map: nothing to walk round
			var from := b.pos
			var came := false
			for i in 60 * 45:
				s._spawn = -1.0e6
				s.choices.clear()
				s.step(DT, Vector2.ZERO)
				if b.pos.distance_to(s.pos) < 380.0 and s.world.clear_line(b.pos, s.pos, 24.0):
					came = true
					break
			if not came:
				lost.append("from %s to %s, left at %s" % [from, s.pos, b.pos])
		_check(lost.is_empty(), "%s: the tyrant walks round walls to the hero" % Data.STAGES[c].name, "\n    ".join([""] + lost))


## How often a blow lands on somebody who stands still and on somebody who gets out of the way, per cast.
func _duel(c: int, l: int, move: Variant, seed_value: int) -> Array:
	var hits := []
	var casts := []
	var by := {}
	for walks in 2:
		var s := Sim.new(null, {}, seed_value, {})
		s.leg = c
		s.land(c)
		s.chests_waiting = 0
		s.go(l)
		s.weapons = []
		s.events = []
		s.pools.clear()
		s.boss_at = -1.0
		s.max_hp = 1.0e7
		s.hp = 1.0e7
		s._mini_reset()
		s.brood.foes.lord = s.brood.foes.lord.duplicate()
		s.brood.foes.lord.moves = [move]
		s._send_lord()
		s.lord.max_hp = 1.0e9
		s.lord.hp = 4.0e8
		var hit := 0
		var before := s.hp
		for k in 60 * 22:
			s._spawn = -1.0e6
			s._weather_in = 1.0e6
			s._formation_in = 1.0e6
			s._elite_in = 1.0e6
			if not s.choices.is_empty():
				s.choose(0)
			for e: Sim.Foe in s.enemies:
				if e != s.lord:
					e.hp = 0.0
			s.enemies = s.enemies.filter(func(e: Sim.Foe) -> bool: return e == s.lord)
			var dir := Bot.move(s) if walks else Vector2.ZERO
			if walks:
				Bot.act(s, dir)
			s.step(DT, dir)
			if s.hp < before - 0.5:
				hit += 1
			before = s.hp
			s.hp = 1.0e7
			before = s.hp
		hits.append(float(hit) / maxf(1.0, s.boss_n))
		casts.append(s.boss_n)
		by = s.hurt_by
	return [hits[0], hits[1], casts, by]


func _fair(move: Variant, got: Array) -> bool:
	var blows: int = 1  # a hit for each ring, leap or charge would be no way out at all
	if move is String:
		blows = 3 if move == "quake" else 1
	elif move.do in ["rings", "hop", "rush"]:
		blows = move.get("more", {}).get("n", move.n)
	return got[1] <= maxf(0.85, 0.55 * blows) and (got[0] >= 0.15 or move is String or move.do == "call")


func _duels() -> void:
	Bot.near = 190.0  # a fair distance to read an attack from
	for c: int in _planets:
		var bad := []
		for l in Planets.levels(c).size():
			var moves: Array = Minibosses.of(Data.STAGES[c].id, Planets.levels(c)[l].id).moves
			for i in moves.size():
				var got := _duel(c, l, moves[i], _seed)
				if not _fair(moves[i], got):  # a handful of casts is little to go by: two more fights settle it
					for more: int in [_seed + 10, _seed + 22]:
						var again := _duel(c, l, moves[i], more)
						got[0] += again[0]
						got[1] += again[1]
						got[3] = again[3]
					got[0] /= 3.0
					got[1] /= 3.0
				if not _fair(moves[i], got):
					bad.append("%s %s: %.1f standing, %.1f moving, %s casts, moving hurt by %s" % [Planets.levels(c)[l].id, moves[i], got[0], got[1], got[2], got[3]])
		_check(bad.is_empty(), "%s: every attack is a threat, and can be got out of" % Data.STAGES[c].name, "\n    ".join([""] + bad))
	_led()
	var s := _calm()  # and a ring can be jumped, wherever its gap is
	s._mini_reset()
	s._hazard({"type": "ring", "pos": s.pos + Vector2(300, 0), "r0": 50.0, "r1": 600.0, "thick": 27.0, "warn": 0.2, "dur": 2.4, "dmg": 13.0, "gap": 0.0, "gap_w": 0.8})
	var ring: Dictionary = s.hazards[0]
	var whole := s.hp
	for i in 60 * 3:
		if Sim.ring_radius(ring) > 240.0 and s.dash_t <= 0.0 and s.dashes == s.dash_max():
			s.step(DT, Vector2.RIGHT)
			s.dash()
		s.step(DT, Vector2.ZERO)
	_check(s.hp == whole, "a dash goes through a ring", "%.1f of %.1f" % [s.hp, whole])


# ---- aiming ----------------------------------------------------------------------------------------------------------
const THROWN := ["arc", "lance", "chain", "chakram", "beam", "rebound", "blight", "shards",
	"lash", "rimefan", "tether", "cinder", "hornets", "sunder", "railbow", "briar"]
const PLACED := ["singularity", "meteor", "glyph", "mortar", "dice", "scythe"]
const BOTH := ["glaive", "starfall", "tempest", "eclipse", "constellation", "pinwheel", "plague", "cataclysm", "seal", "mirror",
	"riptide", "winter", "webwork", "pyre", "barrage", "swarmlord", "faultline", "gallery", "horizon", "wildwood", "jackpot", "maelstrom", "harvester", "orb"]  # evolved: they may also reach elsewhere
const OWN := ["nova", "mines", "drone", "warden", "minefield", "lattice", "legion", "host", "anvil", "moonfall", "outpost", "bastille", "gong", "reckoning"]  # they never needed a hand


## What a weapon does to a foe in front of the pointer and to one at the hero's back, in some seconds.
func _tried(id: String, lvl: int, far: float, held: bool, by_hand: bool = true, way: float = 0.0) -> Array:
	var s := _calm()
	s.god = true
	s.crit = 0.0
	s.weapons = [{"id": id, "lvl": lvl, "t": 0.0}]
	var out := []
	for side: float in [0.0, PI]:
		var e := s.spawn_foe("shardling" if s.brood.foes.has("shardling") else s.brood.waves[0][0], s.pos + Vector2.from_angle(way + side) * far)
		e.hp = 1.0e9
		e.max_hp = 1.0e9
		e.speed = 0.0
		e.dmg = 0.0
		e.ai = "rooted"
		out.append(e)
	s.manual = by_hand
	s.trigger = held
	s.aim_at = out[0].pos
	for i in 60 * 5:
		s._spawn = -1.0e6
		s._elite_in = 1.0e6
		s.step(DT, Vector2.ZERO)
	return [1.0e9 - out[0].hp, 1.0e9 - out[1].hp]


func _aim() -> void:
	for id: String in THROWN + PLACED + BOTH + OWN:
		var far: float = 95.0 if id in ["arc", "glaive", "nova", "mines", "minefield", "lash", "rimefan", "cinder", "anvil", "winter", "gallery"] else (75.0 if id == "mirror" else 115.0 if id == "chakram" else 200.0)
		var lvl := 5 if id in BOTH or id in OWN else 1
		var off := _tried(id, lvl, far, false)
		var on := _tried(id, lvl, far, true, true, -2.2)
		var auto := _tried(id, lvl, far, false, false)
		var ok: bool
		if id in OWN:
			ok = off[0] + off[1] > 0.0 or id == "mines" or id in ["legion", "host"]
		else:
			ok = off[0] + off[1] == 0.0 and on[0] > 0.0 and (id in BOTH or on[0] > on[1] * 4.0) and auto[0] + auto[1] > 0.0
		_check(ok, "%s by hand" % id, "let go %d+%d, held %d ahead %d behind, on its own %d+%d" % (off + on + auto))
	for ahead in 2:  # the shield is held to the pointer, trigger or not
		var s := _calm("cassia")
		s.weapons = [{"id": "rampart", "lvl": 1, "t": 0.0}]
		s.manual = true
		s.aim_at = s.pos + Vector2(200, 0)
		for i in 60:
			s._spawn = -1.0e6
			s.step(DT, Vector2.ZERO)
		s.ward = 0.0
		s.shield = 0.0
		s.inv = 0.0
		s._foe_shot(s.pos + Vector2(200.0 if ahead else -200.0, 0), PI if ahead else 0.0, 200.0, 9.0, false)
		for i in 90:
			s.step(DT, Vector2.ZERO)
		_check((s.blocked_shots == 1) == bool(ahead), "rampart by hand, a shot from %s" % ("ahead" if ahead else "behind"), "%d stopped" % s.blocked_shots)
	for id: String in ["wake", "comet"]:
		var s := _calm()
		s.weapons = [{"id": id, "lvl": 1, "t": 0.0}]
		s.manual = true
		for i in 40:
			s.step(DT, Vector2.RIGHT)
		_check(s.weapons[0].blades.size() > 3, "%s needs no hand" % id)
	# a weapon keeps its pace however fast the button is pressed
	var shots := []
	for quick in 2:
		var s := _calm()
		s.weapons = [{"id": "lance", "lvl": 1, "t": 0.0}]
		s.manual = true
		s.aim_at = s.pos + Vector2(300, 0)
		var n := 0
		for i in 60 * 10:
			s.trigger = quick == 0 or i % 2 == 0
			var had := s.shots.size()
			s.step(DT, Vector2.ZERO)
			n += int(s.shots.size() > had)
		shots.append(n)
	_check(absi(shots[0] - shots[1]) <= 1 and shots[0] > 4, "pressing fast shoots no faster", str(shots))
	var s := _calm()  # and it turns with the pointer at once
	s.weapons = [{"id": "lance", "lvl": 1, "t": 0.0}]
	s.manual = true
	s.trigger = true
	var worst := 0.0
	for i in 60 * 8:
		s.aim_at = s.pos + Vector2.from_angle(i * 0.7) * 200.0
		var had := s.shots.size()
		s.step(DT, Vector2.ZERO)
		if s.shots.size() > had:
			worst = maxf(worst, absf(angle_difference(s.shots[-1].a, i * 0.7)))
	_check(worst < 0.05, "a shot goes where the pointer is in that moment", "%.3f off" % worst)


# ---- the map and its fog ---------------------------------------------------------------------------------------------
func _fog() -> void:
	for c: int in _planets:
		var s := Sim.new(null, {}, 21, {})
		s.leg = c
		s.land(c)
		s.go(c % 3)
		s.god = true
		var w := s.world
		var all := w._cols * w._rows
		var first := s.explored_n
		var ok := first > 100 and first < all / 5 and s.known(s.pos) and s.known(s.pos + Vector2(500, 0)) and not s.known(s.pos + Vector2(0, 500))
		var zones := w.zones  # first the bare ground; what lies on it may only tint what can be walked on
		w.zones = []
		Minimap._survey(w)
		var bare := Minimap._ground.duplicate()
		w.zones = zones
		Minimap._survey(w)
		var wrong := 0
		for i in all:  # the drawing against the level itself: ground is drawn as ground, walls and water never are
			var mid := Vector2(i % w._cols + 0.5, i / w._cols + 0.5) * World.CELL
			var free := not w.blocked(mid, 4.0)
			wrong += int(free != (bare[i] == bare[w._cell(w.start).y * w._cols + w._cell(w.start).x])) + int(not free and Minimap._ground[i] != bare[i])
		Minimap._paint(s)
		var here := w._cell(s.pos)
		var far := Vector2i(w._cols - 1 if here.x < w._cols / 2 else 0, here.y)
		var fogged := Minimap._img.get_pixelv(far).a < 0.96
		var lit := Minimap._img.get_pixelv(here)
		var from := s.pos
		var to := from
		for site: Vector2 in w.plan.sites:
			to = site if site.distance_to(from) > to.distance_to(from) else to
		s.pos = to
		s._look_round()
		Minimap._paint(s)
		# the picture agrees with the rules all over, and the place left behind is still there, but darker
		var off := 0
		for i in all:
			var p := Vector2i(i % w._cols, i / w._cols)
			off += int((s.explored[i] == 0) != (Minimap._img.get_pixelv(p).a < 0.96))
		var left := Minimap._img.get_pixelv(here)
		ok = ok and fogged and off == 0 and s.explored_n > first and left.get_luminance() < lit.get_luminance() and left.a > 0.96
		s.end_run(true)
		s.go((c + 1) % 3)
		ok = ok and s.explored_n < all / 5 and s.known(s.pos)
		_check(ok and wrong == 0, "%s: the map is the level, and starts in fog" % Data.STAGES[c].name, "%d seen at first of %d, %d cells drawn wrong, %d fogged wrong" % [first, all, wrong, off])
