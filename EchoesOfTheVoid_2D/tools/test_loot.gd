extends SceneTree
## What the fallen left on the ground flies to the hero once the boss is down: all of it, once, and nothing the finds paid.
## godot --headless --path . --script res://tools/test_loot.gd

const DT := 1.0 / 60.0
const KINDS := ["crystal", "mote", "heal", "chest", "relic", "magnet", "bomb", "freeze", "overdrive", "mend"]

var _passes := 0
var _fails := 0


## Writes down all it is taught and every power it is given.
class Ledger:
	extends Sim
	var taught := 0
	var worth := 0.0
	var powers := {}

	func learn(v: float) -> void:
		taught += int(v)
		worth += lesson(v)
		super(v)

	func power(id: String, swept := false) -> void:
		powers[id] = powers.get(id, 0) + 1
		super(id, swept)


func _check(ok: bool, what: String, more: String = "") -> void:
	_passes += int(ok)
	_fails += int(not ok)
	print("%s  %s  %s" % ["ok  " if ok else "FAIL", what, more if not ok else ""])


func _initialize() -> void:
	for planet in 16:
		if planet < 15:  # the last one ends the journey: _last
			_level(planet, true)
		_level(planet, false)
	_walls()
	_magnet()
	_leaving()
	_saved()
	_early()
	_last()
	_cap()
	print("RESULT  passed=%d failed=%d" % [_passes, _fails])
	quit(0 if _fails == 0 else 1)


func _enter(planet: int, tyrant: bool, seed_value := 3) -> Ledger:
	var s := Ledger.new(null, {}, seed_value, {})
	s.leg = planet
	for i in planet:
		s.bosses_felled.append(Data.STAGES[i].boss)
	s.land(planet)
	var levels := Planets.levels(planet)
	var at := levels.size() - 1
	if not tyrant:
		at = 0
		for i in levels.size():
			if levels[i].kind == "lord":
				at = i
	s.go(at)
	_quiet(s)
	s.chests_waiting = 0
	s.relics_waiting = 0
	s.choices = []
	return s


func _quiet(s: Sim) -> void:
	s.weapons = []
	s.inv = 1.0e6
	s.god = true
	s._spawn = -1.0e6
	s._formation_in = 1.0e6
	s._elite_in = 1.0e6
	s._urn_in = 1.0e6
	s._weather_in = 1.0e6


## Free places from one end of the map to the other.
func _far_and_wide(s: Sim, n: int) -> Array:
	var out := []
	var roll := RandomNumberGenerator.new()
	roll.seed = 11
	for corner: Vector2 in [Vector2.ZERO, Vector2(1, 0), Vector2(0, 1), Vector2.ONE]:
		out.append(s.world.landing(corner * s.world.size))
	while out.size() < n:
		var at := Vector2(roll.randf() * s.world.size.x, roll.randf() * s.world.size.y)
		if not s.world.blocked(at, 14.0) and s.world.reachable(at) and at.distance_to(s.pos) > 300.0:
			out.append(at)
	return out


func _lay(s: Sim, kind: String, at: Vector2) -> Dictionary:
	var g := {"pos": at, "v": 0, "heal": 0.0, "fly": 0.0, "loot": true}
	match kind:
		"crystal":
			g.v = 7
		"mote":
			g.mote = 1
		"heal":
			g.heal = 20.0
		"chest", "relic":
			g[kind] = true
		"mend":
			g.power = "heal"
		_:
			g.power = kind
	s.gems.append(g)
	return g


func _fell_boss(s: Sim, tyrant: bool) -> void:
	if tyrant:
		s.lord_felled = true
		s.spawn_boss()
		s._kill(s.boss)
	else:
		s._send_lord()
		s.lord.hp = 0.0
		s._kill(s.lord)


func _tally(list: Array) -> Dictionary:
	var out := {"v": 0, "motes": 0, "chests": 0, "relics": 0, "powers": {}, "n": list.size()}
	for g: Dictionary in list:
		out.v += g.v
		out.motes += g.get("mote", 0)
		out.chests += int(g.has("chest"))
		out.relics += int(g.has("relic"))
		if g.has("power"):
			out.powers[g.power] = out.powers.get(g.power, 0) + 1
	return out


## Real foes felled all over a level, every kind of drop, and finds that must be left alone.
func _level(planet: int, tyrant: bool) -> void:
	var s := _enter(planet, tyrant)
	var name := "planet %d %s" % [planet + 1, "tyrant" if tyrant else "miniboss"]
	if not tyrant and s.task.kind != "lord":
		s.task = s.task.duplicate()
		s.task.kind = "lord"
	var spots := _far_and_wide(s, 60)
	for i in 36:
		var kind: String = s.brood.waves[i % s.brood.waves.size()][0]
		var e := s.spawn_foe(kind, spots[i], "volatile" if i % 9 == 0 else "")
		e.hp = 0.0
		s._kill(e)
	var dropped := s.gems.size()
	for i in 20:
		_lay(s, KINDS[i % KINDS.size()], spots[36 + i])
	var from := s.gems.size()
	s._drop(spots[56], {"chest": true})
	s._drop(spots[57], {"relic": true})
	s._drop(spots[58], {"mote": 1})
	s._drop(spots[59], {"v": 9})
	var paid := s.gems.slice(from)
	for g: Dictionary in s.gems:
		if g.fly != 0.0:
			_check(false, name + ": nothing moves before the boss is down")
	s.enemies.clear()
	var urn := s.spawn_foe("urn", s.world.push_out(s.pos + Vector2(500, 0), 14.0)) if s.brood.foes.has("urn") else null
	_fell_boss(s, tyrant)
	var pay := {"v": 0, "motes": 0, "chests": 0, "relics": 0, "powers": {}}
	var due: Array = s.gems.filter(func(g: Dictionary) -> bool: return g.has("loot"))
	var want := _tally(due)
	s.taught = 0
	s.worth = 0.0
	s.powers = {}
	var xp := 0.0
	var motes := s.motes
	var bag := Vector2i(s.chests_waiting, s.relics_waiting)
	var cards := Vector2i.ZERO
	var spent := 0
	var jump := 0.0
	var took := -1.0
	var before := s.xp + s._learnt
	for i in 60 * 12:
		var was := {}
		for g: Dictionary in due:
			if not g.has("gone"):
				was[g] = g.pos
		var level := s.level
		s.step(DT, Vector2.ZERO)
		if s.level > level:  # a card is dealt, and what it cost
			s.level = level
			spent += s.need()
			s.level = level + 1
		if not s.choices.is_empty():
			cards += Vector2i(int(s.choice_kind == "chest"), int(s.choice_kind == "artifact"))
			s.choices = []
		for g: Dictionary in due:
			if was.has(g) and g.pos.distance_to(s.pos) > 40.0:
				jump = maxf(jump, was[g].distance_to(g.pos) / maxf(1.0, g.pos.distance_to(s.pos) + was[g].distance_to(g.pos)))
		if took < 0.0 and due.all(func(g: Dictionary) -> bool: return g.has("gone")):
			took = i * DT
	xp = s.xp + s._learnt + spent - before
	var got := bag * -1 + Vector2i(s.chests_waiting, s.relics_waiting) + cards
	_check(took > 0.3 and took < 7.0, "%s: all %d drops arrive, from %d fallen" % [name, due.size(), dropped], "after %.1f, left %d" % [took, due.filter(func(g: Dictionary) -> bool: return not g.has("gone")).size()])
	_check(s.taught == want.v and absf(xp - s.worth) < 0.01, name + ": every crystal teaches once", "%d of %d, %.2f of %.2f" % [s.taught, want.v, xp, s.worth])
	_check(s.motes - motes == want.motes and got == Vector2i(want.chests, want.relics) and s.powers == want.powers, name + ": motes, chests, artifacts and powers once each", str([s.motes - motes, got, s.powers, want]))
	_check(paid.all(func(g: Dictionary) -> bool: return s.gems.has(g) and not g.has("home")), name + ": what the finds paid stays")
	_check(jump < 0.2, name + ": it flies, and never leaps", "%.2f" % jump)
	_check(urn == null or s.enemies.has(urn), name + ": an urn stays whole")
	_check(s.way_open and not s.ended and s.gate.t > 5.0, name + ": the hero stays until they choose to go")
	s.pos = s.gate.pos
	for i in 60 * 3:
		s.step(DT, (s.gate.pos - s.pos).limit_length(1.0))  # a gale would carry off whoever stands still
		s.choices = []
	_check(s.ended and s.won, name + ": and the gate still works")


## With 350 crystals on a field, at each corner of the largest map, and with the hero running and dashing away.
func _walls() -> void:
	var s := _enter(12, true)
	var spots := _far_and_wide(s, 300)
	for at: Vector2 in spots:
		_lay(s, "crystal", at)
	_fell_boss(s, true)
	s.taught = 0
	var slow := 0
	for i in 60 * 10:
		var t := Time.get_ticks_usec()
		s.step(DT, Vector2.LEFT if (i / 120) % 2 else Vector2.RIGHT)
		slow = maxi(slow, Time.get_ticks_usec() - t)
		s.choices = []
	_check(s.taught == 300 * 7, "300 crystals reach a hero on the run", str(s.taught))
	print("      slowest step with 300 in the air: %.2f ms" % (slow / 1000.0))


## A magnet that comes by itself leaves the finds alone; one that is walked to works as ever.
func _magnet() -> void:
	for swept: bool in [true, false]:
		var s := _enter(3, true)
		_fell_boss(s, true)
		s.step(DT, Vector2.ZERO)
		s.gems.clear()
		s._drop(s.world.push_out(s.pos + Vector2(700, 0), 10.0), {"chest": true})
		var chest: Dictionary = s.gems[0]
		var m := _lay(s, "magnet", s.pos)
		if swept:
			m.home = true
			m.fly = 60.0
		for i in 5:
			s.step(DT, Vector2.ZERO)
		_check((chest.fly > 0.0) != swept and s.powers == {"magnet": 1}, "a magnet that %s" % ("flew in leaves a find's chest" if swept else "was walked to pulls everything"))


## Through the gate while it is all still in the air.
func _leaving() -> void:
	var s := _enter(4, true)
	for kind: String in ["crystal", "mote", "chest", "relic", "heal", "mend"]:
		_lay(s, kind, s.world.landing(s.world.size))
	_fell_boss(s, true)
	s.step(DT, Vector2.ZERO)
	s.hp = 20.0
	s.taught = 0
	var motes := s.motes
	s.walk_on()
	for i in 30:
		s.step(DT, Vector2.ZERO)
	_check(s.taught == 0 and not s.gems.is_empty(), "nothing is given while the hero is on the way out")
	var bag := s.chests_waiting
	s._gather()
	_check(s.taught == 7 and s.motes == motes + 1 and s.chests_waiting == bag + 1 and s.relics_waiting == 1, "what was in the air comes along through the gate")
	_check(absf(s.hp - minf(s.max_hp, 20.0 + 20.0 * s.mending() + 30.0)) < 0.01, "and so does the health", str(s.hp))
	s._gather()
	_check(s.taught == 7, "once")


## Left at any moment of the flight, the save holds the same.
func _saved() -> void:
	var s := _enter(4, true)
	for i in 12:
		_lay(s, ["crystal", "mote", "chest"][i % 3], _far_and_wide(s, 16)[4 + i])
	_lay(s, "relic", s.pos + Vector2(400, 0))
	_fell_boss(s, true)
	s.step(DT, Vector2.ZERO)
	s.level = 60  # so that only chests and artifacts deal cards
	var save := Save.new("user://loot_test.json")
	save.mark(s)
	var first := [save.journey.motes, save.journey.chests_waiting, save.journey.relics_waiting]
	var odd := []
	var open := 0
	for i in 600:
		s.step(DT, Vector2.ZERO)
		if i % 20 == 0 or not s.choices.is_empty():
			save.mark(s)
			var now := [save.journey.motes, save.journey.chests_waiting, save.journey.relics_waiting]
			if now != first:
				odd.append([i, now])
		if not s.choices.is_empty():  # chosen: from here on the save owes one less
			open += 1
			first[2 if s.choice_kind == "artifact" else 1] -= 1
			s.choices = []
	_check(s.gems.is_empty() and open == 5 and odd.is_empty(), "saved in mid-flight, or with cards on the table, nothing is lost or doubled", str([open, first, odd]))
	DirAccess.remove_absolute("user://loot_test.json")


## A miniboss before a tyrant, and a keeper felled before the level is won, are not yet the end.
func _early() -> void:
	var s := _enter(6, true)
	var g := _lay(s, "crystal", _far_and_wide(s, 6)[5])
	s._send_lord()
	s.lord.hp = 0.0
	s._kill(s.lord)
	for i in 60:
		s.step(DT, Vector2.ZERO)
		s.choices = []
	_check(g.fly == 0.0 and not s.way_open, "a miniboss before the tyrant calls nothing home")
	for planet in 16:
		var levels := Planets.levels(planet)
		for i in levels.size():
			if levels[i].kind != "vault":
				continue
			s = Ledger.new(null, {}, 3, {})
			s.leg = planet
			s.land(planet)
			s.go(i)
			_quiet(s)
			g = _lay(s, "crystal", _far_and_wide(s, 6)[5])
			if s.lord == null:
				s._send_lord()
			s.lord.hp = 0.0
			s._kill(s.lord)
			for k in 120:
				s.step(DT, Vector2.ZERO)
				s.choices = []
			_check(g.fly == 0.0 and not s.way_open, "nor does a keeper that falls before the vault is open")
			return


## The journey's last tyrant ends it, and what lies there comes all the same.
func _last() -> void:
	var s := _enter(Data.STAGES.size() - 1, true)
	for kind: String in KINDS:
		_lay(s, kind, _far_and_wide(s, 20)[5 + KINDS.find(kind)])
	_fell_boss(s, true)
	_check(s.ended and s.won, "the last tyrant ends the journey")
	var gold := s.gold
	for i in 60 * 6:
		s.step(DT, Vector2.ZERO)
	_check(s.gems.is_empty() and s.taught == 7 and s.gold == gold and s.choices.is_empty(), "what lies there still comes, and changes nothing else")


## Past the cap crystals merge: a foe's never into one a find paid, which would stay behind.
func _cap() -> void:
	var s := _enter(5, true)
	s._drop(s.pos + Vector2(600, 0), {"v": 4})
	for i in 349:
		_lay(s, "crystal", s.pos + Vector2(500, 0))
	s._drop_gem(s.pos, 5)
	_check(s.gems.size() == 350 and s.gems[0].v == 4 and s.gems[1].v == 12, "past the cap a crystal joins another foe's", str([s.gems.size(), s.gems[0].v, s.gems[1].v]))


func _process(_dt: float) -> bool:
	return false
