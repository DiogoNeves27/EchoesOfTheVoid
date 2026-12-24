extends SceneTree
## The stranger finds, each played to its end: won, lost or paid for. And where they turn up.
##   godot --headless --path . -s tools/test_strange.gd

const DT := 1.0 / 60.0
var _world: World
var _fails := 0
var _passes := 0
var _hands := 0  # chests and artifacts already opened


func _check(ok: bool, what: String, detail: String = "") -> void:
	print("%s  %s%s" % ["PASS" if ok else "FAIL", what, "" if detail == "" else "  (" + detail + ")"])
	_passes += int(ok)
	_fails += int(not ok)


func _found(kind: String, leg: int = 1) -> Sim:
	seed(3)
	_hands = 0
	var s := Sim.new(_world, {}, 5, {"hero": "wanderer"})
	s.leg = leg
	s.enemies.clear()
	s.gems.clear()
	s.weapons.assign([])
	s.events = [{"kind": kind, "pos": s.pos, "hold": 0.0, "state": "wait"}]
	s._formation_in = 1.0e6
	s._spawn = -1.0e6
	s._elite_in = 1.0e6
	s._urn_in = 1.0e6
	s._weather_in = 1.0e6
	s.god = true
	return s


func _go(s: Sim, secs: float) -> void:
	for i in int(secs / DT):
		_hands += int(not s.choices.is_empty())
		s.choices = []
		s.step(DT, Vector2.ZERO)
		s._formation_in = 1.0e6


## What has been earned: motes, chests and artifacts, on the ground or in hand.
func _purse(s: Sim) -> Array:
	var out := [s.motes, s.chests_waiting, s.relics_waiting, _hands]
	for g: Dictionary in s.gems:
		if not g.has("gone"):
			out[0] += g.get("mote", 0)
			out[1] += int(g.has("chest"))
			out[2] += int(g.has("relic"))
	return out


func _state(s: Sim) -> String:
	return s.events[0].state


func _initialize() -> void:
	_world = World.new()
	_where()
	_errands()
	_rings()
	_bargains()
	print("RESULT  passed=%d failed=%d" % [_passes, _fails])
	quit(0 if _fails == 0 else 1)


func _where() -> void:
	var met := {}
	var wrong := []
	for c in Data.STAGES.size():
		for l in 4:
			for i in 3:
				var s := Sim.new(World.new(Data.STAGES[c].id, 70 + i, Planets.levels(c)[l]), {}, i)
				for e: Dictionary in s.events:
					met.get_or_add(e.kind, {})[Data.STAGES[c].id] = true
					if Strange.KINDS.has(e.kind) and not Strange.bound(e.kind, Data.STAGES[c].id):
						wrong.append([e.kind, Data.STAGES[c].id])
	var kinds := Strange.KINDS.keys()
	_check(kinds.size() == 18 and kinds.all(func(k: String) -> bool: return met.has(k)), "all 18 turn up somewhere", str(kinds.filter(func(k: String) -> bool: return not met.has(k))))
	_check(wrong.is_empty(), "and the bound ones only at home", str(wrong.slice(0, 4)))
	_check(kinds.all(func(k: String) -> bool: return ViewFinds.ICON.get(k, "") in View.ICONS and (k in ["vein", "oasis", "pages"] or SimEvents.USES.has(k))), "each has a mark on the map and words for its prompt")
	_check(["parcel", "duel", "wager", "captive", "ally", "chime", "chime_lit", "tear", "grave", "thaw", "oasis", "terminal", "flower", "forge", "race", "gate", "strikes", "page", "bell", "honey"].all(func(n: String) -> bool: return n in View.ITEMS), "and a picture")


func _errands() -> void:
	var s := _found("parcel")
	s.use()
	var from: Vector2 = s.events[0].from
	_check(_state(s) == "on" and s.events[0].pos.distance_to(from) > 200.0 and s.world.reachable(s.events[0].pos) and s.goals()[0][2] > 10.0, "a parcel is wanted somewhere else, in time")
	s.pos = s.events[0].pos
	_go(s, 0.1)
	_check(_state(s) == "done" and _purse(s)[0] >= 4 and _purse(s)[1] == 1, "and pays on delivery", str(_purse(s)))
	s = _found("parcel")
	s.use()
	_go(s, s.events[0].left + 0.5)
	_check(_state(s) == "done" and _purse(s) == [0, 0, 0, 0], "late, it pays nothing")
	s = _found("race")
	s.use()
	var gates: Array = s.events[0].gates.duplicate()
	var fair := range(gates.size() - 1).all(func(i: int) -> bool: return gates[i].distance_to(gates[i + 1]) < 520.0 and s.world.reachable(gates[i]))
	for g: Vector2 in gates:
		s.pos = g
		_go(s, 0.05)
	_check(gates.size() >= 4 and fair and _state(s) == "done" and _purse(s)[1] == 1, "a race goes through its gates in order", "%d gates" % gates.size())
	s = _found("race")
	s.use()
	_go(s, 20.0)
	_check(_state(s) == "done" and _purse(s) == [0, 0, 0, 0], "and is lost standing still")
	s = _found("pages")
	s.events[0].pages = [s.pos + Vector2(200, 0), s.pos + Vector2(-200, 0), s.pos + Vector2(0, 200)]
	s.events[0].all = 3
	s.events[0].state = "on"
	for p: Vector2 in s.events[0].pages.duplicate():
		s.pos = p
		_go(s, 0.05)
	_check(_state(s) == "done" and _purse(s)[2] == 1, "all the pages together are an artifact")
	s = _found("oasis")
	var at := s.pos
	s.events[0].merge({"pools": [at + Vector2(300, 0), at + Vector2(-300, 0), at + Vector2(0, 300)], "real": 2, "state": "on"}, true)
	s.hp = 20.0
	s.pos = at + Vector2(300, 0)
	_go(s, 0.05)
	var fooled: bool = s.hp < 21.0 and s.events[0].pools.size() == 2
	s.pos = at + Vector2(0, 300)
	_go(s, 0.05)
	_check(fooled and _state(s) == "done" and s.hp > 60.0, "one oasis is real, the others are light", "%.0f" % s.hp)
	s = _found("vein")
	var pod := s.spawn_foe(s.brood.waves[0][0], s.pos + Vector2(100, 0))
	s.events[0].merge({"foe": pod, "state": "on", "next": 0.75}, true)
	pod.speed = 0.0
	pod.hp = 1000.0
	pod.max_hp = 1000.0
	s.hurt_foe(pod, 300.0, s.pos, 0.0, "test")
	_go(s, 0.05)
	var shed := s.gems.size() >= 4 or s.xp > 0
	s.hurt_foe(pod, 1.0e6, s.pos, 0.0, "test")
	_go(s, 0.05)
	_check(shed and _state(s) == "done" and _purse(s)[0] >= 3, "a vein sheds crystal as it breaks")
	s = _found("terminal")
	var seen := s.explored_n
	s.use()
	_check(_state(s) == "done" and s.explored_n > seen * 3 and s.seen_share() < 0.7, "the terminal shows a good part of the map, not all", "%d to %d cells, %.0f%%" % [seen, s.explored_n, s.seen_share() * 100.0])


func _rings() -> void:
	var s := _found("duel", 3)
	s.use()
	var foe: SimCore.Foe = s.events[0].foe
	var other := s.spawn_foe(s.brood.waves[0][0], s.pos + Vector2(60, 0))
	s.step(DT, Vector2.ZERO)
	_check(foe.elite != "" and other.pos.distance_to(s.events[0].pos) > SimEvents.RING - 20.0, "a duel lets nobody else in")
	s.hurt_foe(foe, 1.0e9, s.pos, 0.0, "test")
	_go(s, 0.05)
	_check(_state(s) == "done" and _purse(s)[2] == 1, "and pays with an artifact")
	s = _found("duel", 3)
	s.use()
	s.pos += Vector2(700, 0)
	_go(s, 2.0)
	_check(_state(s) == "done" and _purse(s)[2] == 0, "whoever leaves has lost it")
	s = _found("tear", 3)
	s.use()
	_go(s, 13.5)
	var one := _purse(s)
	_go(s, 13.0)
	var two := _purse(s)
	_go(s, 13.0)
	_check(one[0] >= 4 and two[1] + two[3] > one[1] + one[3] and _state(s) == "done" and _purse(s)[1] + _purse(s)[2] + _hands >= 3, "a tear pays more with every wave", str([one, two, _purse(s)]))
	s = _found("tear", 3)
	s.use()
	_go(s, 14.0)
	s.pos += Vector2(700, 0)
	_go(s, 2.0)
	_check(_state(s) == "done" and s.events_done == 1, "stepping out after the first keeps what it paid")
	s = _found("chimes")
	s.use()
	_go(s, 3.4)
	for i: int in s.events[0].order.duplicate():
		s.pos = s.events[0].stones[i]
		_go(s, 0.05)
	_check(_state(s) == "done" and _purse(s)[1] == 1, "the stones touched in their order open")
	s = _found("chimes")
	s.use()
	_go(s, 3.4)
	s.pos = s.events[0].stones[s.events[0].order[2]]
	_go(s, 0.05)
	_check(_state(s) == "on" and s.events[0].slips == 1 and s.events[0].n == 0 and not s.hazards.is_empty(), "a wrong one calls company, and the song starts again")
	s = _found("flower")
	s.use()
	for i in s.events[0].want:
		s.hurt_foe(s.spawn_foe(s.brood.waves[0][0], s.pos + Vector2(100, 0)), 1.0e9, s.pos, 0.0, "test")
	_go(s, 0.05)
	_check(_state(s) == "done" and _purse(s)[1] == 1, "a fed flower blooms")
	s = _found("strikes")
	s.use()
	_go(s, 5.0)
	var struck := s.hazards.size()
	_go(s, 9.0)
	_check(struck > 0 and _state(s) == "done" and s.reso >= 60.0, "the storm pays whoever stays")
	s = _found("thaw")
	s.use()
	_go(s, 9.5)
	_check(_state(s) == "done" and _purse(s)[1] + _purse(s)[2] + _hands == 1, "the ice gives after nine seconds")


func _bargains() -> void:
	var s := _found("wager")
	s.use()
	_check(_state(s) == "wait" and s.motes == 0, "no motes, no wager")
	var won := 0
	var lost := 0
	for i in 40:
		s = _found("wager")
		s.rng.seed = i
		s.motes = 5
		s.use()
		if _purse(s)[0] > 5:
			won += 1
		elif not s.hazards.is_empty():
			lost += 1
	_check(won + lost == 40 and won > 12 and lost > 8, "a wager is won or it is collected", "%d won, %d lost" % [won, lost])
	s = _found("captive")
	s.use()
	var e := s.spawn_foe(s.brood.waves[0][0], s.pos + Vector2(180, 0))
	e.hp = 1.0e6
	e.max_hp = 1.0e6
	e.speed = 0.0
	_go(s, 5.0)
	_check(e.max_hp - e.hp > 100.0, "a freed captive fights along", "%.0f" % (e.max_hp - e.hp))
	_go(s, 41.0)
	_check(_state(s) == "done" and _purse(s)[0] >= 3, "and goes, leaving something")
	s = _found("grave")
	s.crit = 0.0
	e = s.spawn_foe(s.brood.waves[0][0], s.pos + Vector2(300, 0))
	e.hp = 1.0e6
	e.max_hp = 1.0e6
	s.hurt_foe(e, 1000.0, s.pos, 0.0, "test")
	var plain := e.max_hp - e.hp
	s.use()
	s.hurt_foe(e, 1000.0, s.pos, 0.0, "test")
	_check(absf((e.max_hp - e.hp - plain) / plain - 1.35) < 0.01 and s.hazards.any(func(h: Dictionary) -> bool: return h.has("elite")), "a borrowed blade cuts deeper, and is wanted back")
	_go(s, 46.0)
	_check(s.fury_t == 0.0, "it is only borrowed")
	s = _found("forge")
	s.weapons.assign([{"id": "nova", "lvl": 1, "t": 9.0}])
	s.motes = 18
	s.use()
	s.events[0].hold = 0.0
	s.use()
	_check(s.motes == 0 and s.mastery.nova == 2 and _state(s) == "done", "a forge tempers twice, the second time dearer")
	s = _found("bell")
	e = s.spawn_foe(s.brood.waves[0][0], s.pos + Vector2(700, 0))
	_go(s, 0.05)
	s.use()
	_check(e.slow > 5.0 and _state(s) == "done", "the bell slows everything near")
	s = _found("honey")
	var full := s.max_hp
	s.use()
	_check(s.max_hp == full + 10.0 and s.mired > 0.0 and Checkpoint.pack(s).boons.life == 10.0, "royal honey lasts the whole journey")
