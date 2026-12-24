extends SceneTree
## Rule checks for the planets and their levels. No window. All of it takes a while; --planet=N (0..7) and --part=rules split it.
## godot --headless --path . --script res://tools/test_galaxy.gd

const DT := 1.0 / 60.0
const SEEDS := 10

var _fails := 0
var _passes := 0


func _check(ok: bool, what: String, detail: String = "") -> void:
	_passes += int(ok)
	_fails += int(not ok)
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _initialize() -> void:
	var planet := -1
	var part := ""
	for a in OS.get_cmdline_user_args():
		planet = a.get_slice("=", 1).to_int() if a.begins_with("--planet=") else planet
		part = a.get_slice("=", 1) if a.begins_with("--part=") else part
	for c in Data.STAGES.size():
		if part == "" and planet in [-1, c]:
			_levels(c)
	var jobs: Array = []
	if planet < 0 and part != "rules":
		jobs.append(_lords)
		jobs.append_array(range(Data.STAGES.size()).map(func(c: int) -> Callable: return _fights.bind(c)))
		jobs.append_array(range(Data.STAGES.size()).map(func(c: int) -> Callable: return _fights.bind(c, true)))
	if planet < 0 and part != "lords":
		jobs.append_array(range(Data.STAGES.size()).map(func(c: int) -> Callable: return _kinds.bind(c)))
		jobs.append_array([_data, _roads, _idle, _dragging, _carried, _any_order, _stops, _old_journeys, _marks, _omens])
	_share(jobs)
	print("RESULT  passed=%d failed=%d" % [_passes, _fails])
	quit(0 if _fails == 0 else 1)


## Part of the checks, so that several can run side by side: --slice=0/4 is the first of four.
func _share(jobs: Array) -> void:
	var at := 0
	var of := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--slice="):
			at = a.get_slice("=", 1).get_slice("/", 0).to_int()
			of = a.get_slice("/", 1).to_int()
	for i in jobs.size():
		if i % of == at:
			jobs[i].call()


func _at(planet: int, level: int, seed_value: int = 7, leg: int = 0, freed: bool = false) -> Sim:
	var s := Sim.new(null, {}, seed_value, {})
	s.leg = leg
	s.land(planet, freed)
	s.chests_waiting = 0
	s.go(level)
	return s


## The same without its miniboss, for what is about something else.
func _quiet(kind: String) -> Sim:
	var s := _at(_first(kind)[0], _first(kind)[1])
	s._mini_reset()
	s.enemies = s.enemies.filter(func(e: Sim.Foe) -> bool: return e.ai != "lord")
	return s


func _first(kind: String) -> Array:
	for c in Data.STAGES.size():
		for l in Planets.levels(c).size():
			if Planets.levels(c)[l].kind == kind:
				return [c, l]
	return []


## Every level of a planet over many seeds: it can be drawn, walked and finished, and is not the level next to it.
func _levels(c: int) -> void:
	var id: String = Data.STAGES[c].id
	var bad := []
	var cells := []  # by level, the walkable cells of each seed
	var pockets := 0
	for l in Planets.levels(c).size():
		var spec: Dictionary = Planets.levels(c)[l]
		cells.append([])
		if not Atlas.new(id, 1, spec).sound():
			bad.append("%s: its last resort is not sound" % spec.id)
		for seed_value in SEEDS:
			var s := _at(c, l, seed_value, c)
			for g: Array in s.goals():
				if not ViewFinds.ICON.get(g[0], "") in View.ICONS:
					bad.append("%s: no picture points to its %s" % [spec.id, g[0]])
			var w := s.world
			cells[l].append(w._open.duplicate())
			pockets += int(w.level.has("deep") and not spec.has("deep"))
			if w.fell_back:
				bad.append("%s seed %d fell back" % [spec.id, seed_value])
			if spec.has("count") and s.needed() != spec.count:
				bad.append("%s seed %d has room for %d" % [spec.id, seed_value, s.needed()])
			for e: Dictionary in s.events:
				if e.state != "due" and (not w.reachable(e.pos) or w.blocked(e.pos, 13.0)):
					bad.append("%s seed %d: %s out of reach" % [spec.id, seed_value, e.kind])
			var drawn: Array = w.zones.filter(func(z: Dictionary) -> bool: return z.kind == "shrine").map(func(z: Dictionary) -> Vector2: return z.pos)
			if drawn != s.shrines.map(func(z: Dictionary) -> Vector2: return z.pos) or drawn.size() != int(spec.kind != "boss"):
				bad.append("%s seed %d draws %d shrines, %d of them work" % [spec.id, seed_value, drawn.size(), s.shrines.size()])
			for z: Dictionary in s.shrines:
				if not w.reachable(z.pos):
					bad.append("%s seed %d: shrine out of reach" % [spec.id, seed_value])
			if spec.has("deep") and w.plan.deep.count(1) == 0:
				bad.append("%s seed %d has lost its sub-biome" % [spec.id, seed_value])
			var away := 0
			for i in 12:
				away += int(s.spawn_point(14.0) != Vector2.INF)
			if away < 6:
				bad.append("%s seed %d: foes find no place to come from" % [spec.id, seed_value])
	_check(bad.is_empty(), "%s: all %d levels are sound over %d seeds" % [id, cells.size(), SEEDS], str(bad.slice(0, 6)))
	var again := Planets.world(3, c, 1)
	var same := Planets.world(3, c, 1)
	_check(str(again.walls) == str(same.walls) and str(again.zones) == str(same.zones) and str(again.props) == str(same.props) and again._open == same._open, "%s: the same seed draws the same level" % id)
	var alike := []
	var least := 1.0
	for a in cells.size():
		var own := _apart(cells[a][0], cells[a][1])
		if own < 0.01:
			alike.append("%s is the same on two journeys" % Planets.levels(c)[a].id)
		for b in a:
			var d := 0.0
			for k in 4:
				d += _apart(cells[a][k], cells[b][k]) / 4.0
			least = minf(least, d)
			if d < 0.12:
				alike.append("%s and %s differ by %d%%" % [Planets.levels(c)[a].id, Planets.levels(c)[b].id, d * 100.0])
	_check(alike.is_empty(), "%s: no two levels are laid out alike" % id, "least %d%% %s" % [least * 100.0, str(alike)])
	print("      %s: %d of %d levels opened on a pocket of the sub-biome" % [id, pockets, cells.size() * SEEDS])


## The share of cells that can be walked in one and not in the other.
func _apart(a: PackedByteArray, b: PackedByteArray) -> float:
	var n := 0
	var either := 0
	for i in a.size():
		n += int(a[i] != b[i])
		either += int(a[i] == 1 or b[i] == 1)
	return float(n) / maxi(1, either)


func _data() -> void:
	var odd := []
	var counts := []
	for c in Data.STAGES.size():
		var all := Planets.levels(c)
		counts.append(all.size())
		var ids := {}
		for l: Dictionary in all:
			ids[l.id] = true
			if not Planets.KINDS.has(l.kind) or (l.get("shape", "") != "" and not AtlasTools.SHAPES.has(l.shape)) or (l.has("mix") and not Brood.MIXES.has(l.mix)) or not Planets.LIGHTS.has(l.get("light", "")) or (l.has("deep") and Planets.DEEPS[l.deep].on != Data.STAGES[c].id):
				odd.append(l.id)
			if not Planets.KINDS[l.kind].icon in View.ICONS:
				odd.append("no picture for " + l.kind)
		if ids.size() != all.size() or all[-1].kind != "boss" or all[-1].get("optional", false) or all.filter(func(l: Dictionary) -> bool: return l.kind == "boss").size() != 1 or all.size() < 5 or all.size() > 8:
			odd.append(Data.STAGES[c].id)
		if not all.any(func(l: Dictionary) -> bool: return l.get("whole", false)) or not all.any(func(l: Dictionary) -> bool: return l.kind == "lord"):
			odd.append("%s lacks a sub-biome or a warlord" % Data.STAGES[c].id)
	_check(odd.is_empty(), "sixteen planets with their own number of levels, each ending with its tyrant", "%s %s" % [counts, odd])
	for kind: String in Planets.KINDS:
		_check(not _first(kind).is_empty(), "there is a level of the kind %s" % kind)


func _roads() -> void:
	var all := Planets.levels(0)
	var side: int = range(all.size()).filter(func(i: int) -> bool: return all[i].get("optional", false))[0]
	_check(Planets.open(0, []) == [0], "a planet begins with its first level")
	var before := range(side)
	_check(Planets.open(0, before) == [side, side + 1], "a side road opens beside the main one", str(Planets.open(0, before)))
	_check(Planets.open(0, before + [side]) == [side + 1], "and closes once it is done")
	_check(Planets.open(0, before + [side + 1])[0] == side + 2, "or passed by")
	_check(Planets.open(0, range(all.size())).is_empty(), "nothing is left after the tyrant")
	var steps := []
	for c in Data.STAGES.size():
		var end := 0.0
		for l in Planets.levels(c).size():
			if not Planets.levels(c)[l].get("optional", false):
				var over := Planets.stretch(c, l)
				steps.append(absf(over.x - end) < 0.001)
				end = over.x + over.y
		steps.append(absf(end - 1.0) < 0.001)
	_check(not steps.has(false), "difficulty climbs through a planet without a gap")


func _play(s: Sim, seconds: float) -> void:
	for i in int(seconds / DT):
		if s.ended:
			return
		if not s.choices.is_empty():
			s.choose(0)
			continue
		s.step(DT, Vector2.ZERO)


## Whatever a level asks for brings out its miniboss, and only its fall ends the level: no clock does, on any of the 101.
func _kinds(c: int) -> void:
	var bad := []
	for l in Planets.levels(c).size():
		var s := _at(c, l)
		var kind: String = s.task.kind
		s.god = true
		s.weapons = []
		s._formation_in = 1.0e6
		var asleep: bool = s.lord != null and s.lord.asleep
		if kind in ["survive", "storm"]:
			s.world_kills = s.needed() - 1
			_play(s, 0.5)
			if s.lord != null:
				bad.append(s.task.id + ": comes too soon")
			s.world_kills += 1
		elif kind == "hunt":
			for i in 60 * 120:
				if s._marks_out == s.needed() and s.score() == s.needed():
					break
				for e: SimCore.Foe in s.enemies.filter(func(e: SimCore.Foe) -> bool: return e.goal):
					s.hurt_foe(e, 1.0e9, s.pos, 0.0, "test")
				_play(s, DT)
		for e: Dictionary in s.events.filter(func(e: Dictionary) -> bool: return e.has("goal")):
			if kind == "nests":
				s.hurt_foe(e.foe, 1.0e9, s.pos, 0.0, "test")
				_play(s, 0.2)
				continue
			for i in 420:
				if e.state == "done" or s.ended:
					break
				s.pos = e.pos
				_play(s, DT)
		if kind in ["lord", "boss"]:
			s.t = maxf(s.t, s._lord_at)
		_play(s, 1.0)
		if s.ended or not s.lord_fights() or s.score() != s.needed() or (kind == "vault") != asleep:
			bad.append("%s: ended %s, fights %s, %d of %d, asleep %s" % [s.task.id, s.ended, s.lord_fights(), s.score(), s.needed(), asleep])
			continue
		s.t = s.run_length * 5.0
		_play(s, 3.0)
		if s.ended or s.boss != null:
			bad.append(s.task.id + ": a clock ended it")
		s.hurt_foe(s.lord, 1.0e9, s.pos, 0.0, "test")
		_play(s, 4.0)
		if kind == "boss":
			if s.boss == null or s.ended:
				bad.append(s.task.id + ": no tyrant after its guard")
		elif not s.won:
			bad.append(s.task.id + ": not cleared by its fall")
	_check(bad.is_empty(), "%s: only the fall of its boss clears a level" % Data.STAGES[c].name, str(bad))


func _idle() -> void:
	var idle := _at(0, 0)  # and standing about for ever clears nothing, though the miniboss does come
	idle.god = true
	for i in int(idle.run_length * 2.0):
		idle.weapons = []
		_play(idle, 1.0)
	_check(not idle.ended and idle.lord_fights(), "outlasting a level does not clear it", "%.0f s, ended %s, lord %s, called %s" % [idle.t, idle.ended, idle.lord, idle.called()])


## A level nobody finishes cannot be farmed.
func _dragging() -> void:
	var s := _quiet("beacons")
	s.god = true
	s.weapons = []
	var came := []
	for from: float in [0.5, 3.0]:
		s.t = s.run_length * from
		s._elite_in = 1.0e6
		var n := 0
		for i in 60 * 20:
			s.enemies.clear()
			s.choices = []
			s.step(DT, Vector2.ZERO)
			n += s.enemies.size()
		came.append(n)
	_check(came[1] > 0 and came[1] < came[0] * 0.4, "a level that drags on empties out", str(came))


## Every miniboss: its own name, look and attacks; it comes, strikes with all of them, and its fall is booked.
func _lords() -> void:
	var names := {}
	var looks := {}
	var sets := {}
	var bad := []
	for c in Data.STAGES.size():
		var first := {}
		for l: Dictionary in Planets.levels(c):
			var m := Minibosses.of(Data.STAGES[c].id, l.id)
			if m.is_empty():
				bad.append("none in " + l.id)
				continue
			var sig: String = m.layers.filter(func(n: String) -> bool: return n.begins_with("sig_"))[0]
			for q: Array in [[names, m.name], [looks, sig], [sets, str(m.moves)], [first, str(m.moves[0])]]:
				if q[0].has(q[1]):
					bad.append("%s twice" % q[1])
				q[0][q[1]] = true
			for n: String in m.layers:
				if not ResourceLoader.exists("res://assets/art/part_%s_g.png" % n):
					bad.append("no picture of " + n)
	_check(bad.is_empty() and names.size() == 101, "101 levels, 101 minibosses, no two alike", str(bad))


func _fights(c: int, freed: bool = false) -> void:
	var weak := []
	for l in Planets.levels(c).size():
		var kind: String = Planets.levels(c)[l].kind
		var s := _at(c, l, 7, c, freed)
		s.god = true
		var due := Minibosses.of(Data.STAGES[c].id, Planets.lord_of(s.run_seed, c, l, s.omen))
		if kind != "boss" and (due.name == Minibosses.of(Data.STAGES[c].id, Planets.levels(c)[l].id).name) == freed:
			weak.append("%s: the wrong miniboss is due" % Planets.levels(c)[l].id)
		if s._lord_table().name != due.name or s.brood.foes.lord.name != due.name:
			weak.append("%s: %s comes instead of %s" % [Planets.levels(c)[l].id, s.brood.foes.lord.name, due.name])
		s.weapons = []
		s._lord_at = 2.0  # not at its hour: this is about the fight
		if s.lord != null:
			s.lord.hp -= 1.0  # a sleeper that is struck gets up
		var moves: Array = s.brood.foes.lord.moves
		var i := 0
		while i < 60 * 40 and not s.ended and s.boss_n < moves.size() + 1:
			i += 1
			_play(s, DT)
		var came := s.lord != null and s.boss == null and s.lord_fights()
		var part: float = s.lord.max_hp / s.tyrant_hp() if came else 0.0
		if not came or s.boss_n < moves.size() + 1 or part < 0.12 or part > 0.5:
			weak.append("%s: came %s, %d blows, %.2f of a tyrant" % [Planets.levels(c)[l].id, came, s.boss_n, part])
			continue
		s.hurt_foe(s.lord, 1.0e9, s.pos, 0.0, "test")
		_play(s, 2.0)
		if not s.lord_felled or (kind == "lord") != s.won or s.world_felled.get("sentinel", 0) < 1:
			weak.append("%s: felled %s, won %s, booked %s" % [Planets.levels(c)[l].id, s.lord_felled, s.won, s.world_felled])
	_check(weak.is_empty(), "%s%s: every miniboss comes, strikes and falls" % [Data.STAGES[c].name, ", freed before" if freed else ""], str(weak))


func _clear(s: Sim) -> void:
	if s.task.kind == "boss":
		s.spawn_boss()
	s.end_run(true)


## A whole planet, level after level: the build stays, health comes back a little at a time.
func _carried() -> void:
	var s := _at(1, 0)
	s.weapons = [{"id": "tempest", "lvl": 1, "t": 0.0}, {"id": "mines", "lvl": 4, "t": 0.0}]
	s.passives = {"focus": 2, "vitality": 1}
	s.mastery = {"tempest": 3}
	s.artifacts.assign(["moons"])
	s.derive()
	var level := s.level
	var clean := true
	var gained := []
	var foes := str(s.brood.foes.crawler)
	for i in 6:
		s.hp = s.max_hp * 0.5
		var last: bool = s.task.kind == "boss"
		_clear(s)
		if last:
			break
		clean = clean and not s.planet_won() and s.bosses_felled.is_empty()
		s.camp()
		gained.append(snappedf(s.hp / s.max_hp - 0.5, 0.01))
		clean = clean and s.phase == "path"
		s.go(Planets.open(1, s.done)[0])
		clean = clean and not s.ended and s.t == 0.0 and s.foe_shots.is_empty() and str(s.brood.foes.crawler) == foes
	_check(clean and s.planet_won() and s.bosses_felled == ["matriarch"], "a planet is freed by its tyrant, and by nothing before it")
	_check(gained.max() <= 0.1 and gained.min() > 0.0, "between levels a hero gets back a little health, not all of it", str(gained))
	_check(s.weapons[0].id == "tempest" and s.weapons[1].lvl == 4 and s.passives == {"focus": 2, "vitality": 1} and s.mastery.tempest == 3 and s.artifacts == ["moons"] and s.level >= level, "the whole build goes from level to level")
	s.rest()
	_check(s.phase == "space" and s.choices.size() == 3 and s.leg == 1 and s.done.is_empty() and s.silenced(1), "after the tyrant: three gifts, and open space")
	s = _at(0, 0)
	s.hp = 10.0
	s.motes = s.bed_price()
	_clear(s)
	s.camp()
	var before := s.hp
	_check(s.sleep_over() and s.hp > before and s.hp < s.max_hp * 0.5 and not (s.motes >= s.bed_price() and s.sleep_over() and s.sleep_over()), "a rest costs motes and mends a part")


## The sixteen tyrants may fall in any order; the difficulty follows the number that have.
func _any_order() -> void:
	var s := Sim.new(null, {}, 11, {})
	var order := [3, 0, 7, 1, 6, 2, 5, 4, 12, 8, 15, 9, 14, 10, 13, 11]
	var threat := 0.0
	var harder := true
	for i in 16:
		s.land(order[i])
		s.go(Planets.levels(order[i]).size() - 1)
		var early := _at(order[i], 0, 11, i)
		harder = harder and early.threat() > threat and s.threat() > early.threat()
		threat = early.threat()
		_clear(s)
		if i < 15:
			harder = harder and not s.journey_won()
			s.rest()
	_check(harder and s.journey_won(), "sixteen tyrants in any order make a journey, each harder than the last")


## A journey put away in space, on a planet's path and inside a level comes back as it was.
func _stops() -> void:
	var path := "user://test_galaxy.json"
	DirAccess.remove_absolute(path)
	var save := Save.new(path)
	var s := Sim.new(null, {}, 21, {"hero": "wanderer"})
	save.mark(s)
	var r := Checkpoint.restore(Save.new(path).journey, {})
	_check(r.phase == "space" and r.world == null and r.leg == 0, "a journey waits in space")
	s.land(1)
	s.go(0)
	save.mark(s)
	r = Checkpoint.restore(Save.new(path).journey, {})
	_check(r.phase == "level" and r.level_i == 0 and str(r.world.props) == str(s.world.props) and str(r.brood.foes) == str(s.brood.foes) and str(r.brood.waves) == str(s.brood.waves), "or in a level, with the same ground and the same creatures")
	s.t = 40.0
	_clear(s)
	save.record_world(s)
	s.camp()
	save.mark(s)
	r = Checkpoint.restore(Save.new(path).journey, {})
	_check(r.phase == "path" and r.done == [0] and r.past == 40.0 and r.chapter == 1 and r.leg == 0 and Planets.open(1, r.done) == [1], "or on the path between two", "%s %s" % [r.done, r.past])
	s.go(5)
	_clear(s)
	save.record_world(s)
	s.rest()
	save.mark(s)
	r = Checkpoint.restore(Save.new(path).journey, {})
	_check(r.phase == "space" and r.bosses_felled == ["matriarch"] and r.leg == 1 and r.chests_waiting == s.chests_waiting + 1 and save.reached(2) and not save.reached(3), "or in space after a tyrant, the next route open and a chest for the gift not chosen")
	s.choices = []
	s.land(2)
	for hand: Array in [["chest", "chests_waiting"], ["artifact", "relics_waiting"]]:
		var owed: int = s.get(hand[1])
		s.choice_kind = hand[0]
		s.choices = [{"type": "train", "id": "train", "lvl": 1}]
		save.mark(s)
		s.choices = []
		_check(Checkpoint.restore(Save.new(path).journey, {}).get(hand[1]) == owed + 1, "closing the game on an open %s hand: it is still owed" % hand[0])
	var j: Dictionary = save.journey.duplicate(true)
	j.phase = "level"
	j.node = 99
	j.done = [0, "x", -4, 77]
	_check(Checkpoint.restore(Checkpoint.read(j), {}).phase == "path", "a journey saved with nonsense waits on the path")
	DirAccess.remove_absolute(path)


## Journeys and saves from before planets had levels.
func _old_journeys() -> void:
	var s := Sim.new(World.new("city", Sim.place_of(5, 3)), {}, 5, {"hero": "brann"})
	s.level = 26
	s.bosses_felled.assign(["sovereign", "matriarch", "devourer"])
	var old := Checkpoint.pack(s)
	for key: String in ["leg", "phase", "node", "done", "omen"]:
		old.erase(key)
	var r := Checkpoint.restore(Checkpoint.read(JSON.parse_string(JSON.stringify(old))), {})
	_check(r.phase == "path" and r.chapter == 3 and r.leg == 3 and r.done.is_empty() and r.level == 26 and r.hero_id == "brann" and r.bosses_felled.size() == 3, "a journey from the version before waits on the path of its planet")
	r.go(0)
	_check(not r.ended and r.world.level.id == "boulevard", "and goes on from there")
	var path := "user://test_galaxy_old.json"
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify({"gold": 854, "depth": 4, "stages": {"ruins": {"wins": 2, "best": 300}}, "achieved": ["first"]}))
	f.close()
	var save := Save.new(path)
	_check(save.gold == 854 and save.reached(4) and not save.reached(5) and save.freed(0) and save.marks(0).x == 0 and not save.was_damaged, "an older save keeps its relics and opens the planets it had reached")
	DirAccess.remove_absolute(path)


func _marks() -> void:
	var path := "user://test_galaxy_marks.json"
	DirAccess.remove_absolute(path)
	var save := Save.new(path)
	var s := _at(0, 0)
	s.lowest = 0.3
	_clear(s)
	save.record_world(s)
	_check(save.trail(0, 0) == [1, 1] and save.marks(0) == Vector2i(1, 18) and save.wins == 0 and save.runs == 0, "clearing a level marks it, and is not yet a win", str(save.trail(0, 0)))
	s = Sim.new(null, {}, 3, {})
	s.land(0)
	s.go(0)
	s.lord_felled = true
	s.lord_clean = true
	_clear(s)
	save.record_world(s)
	_check(save.trail(0, 0) == [2, 27], "a clean run with the miniboss felled unhurt earns the other two", str(save.trail(0, 0)))
	s = _at(0, 2)
	_clear(s)
	_check(save.record_world(s).has("detour"), "a side road has its achievement")
	_check(Save.new(path).trails == save.trails, "marks are there after a restart")
	DirAccess.remove_absolute(path)


## What changes on a planet freed before.
func _omens() -> void:
	_check(Planets.omen_of(4, 2, false) == "calm" and Planets.omen_of(4, 2, true) != "calm", "a first visit is plain, a later one is not")
	var rolled := {}
	for i in 60:
		rolled[Planets.omen_of(i, 2, true)] = true
	_check(rolled.size() == Planets.OMENS.size() - 1, "every condition can come up")
	var s := Sim.new(null, {}, 4, {})
	s.land(2)
	s.omen = "strange"
	s.chests_waiting = 0
	s.go(0)
	s.god = true
	s.weapons = []
	_play(s, 40.0)
	_check(s.feats.has("stray") and s.brood.foes.stray.from[0] != "dunes", "a strange planet sends a stray from another", s.brood.foes.stray.home)
	for e: SimCore.Foe in s.enemies.filter(func(e: SimCore.Foe) -> bool: return e.owed == "stray"):
		s.hurt_foe(e, 1.0e9, s.pos, 0.0, "test")
	_check(s.world_met.get(s.brood.foes.stray.family, []) == s.brood.foes.stray.from and s.gems.any(func(g: Dictionary) -> bool: return g.has("chest")), "which carries a chest, and is remembered with its own home")
	var deep := 0
	for i in 30:
		deep += int(Planets.world(i, 2, 0, "strange").level.has("deep"))
	_check(deep > 8, "and its ground opens more often", "%d of 30" % deep)
