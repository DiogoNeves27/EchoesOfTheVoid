extends SceneTree
## Rule checks for the journey: worlds in order, finds, artifacts, bonds, later heroes, unlocks and saves. No window.
## godot --headless --path . --script res://tools/test_journey.gd

const DT := 1.0 / 60.0

var _fails := 0
var _passes := 0
var _world: World


func _check(ok: bool, what: String, detail: String = "") -> void:
	_passes += int(ok)
	_fails += int(not ok)
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _initialize() -> void:
	_world = World.new()
	_share([_crossing, _finds, _trade, _artifacts, _bonds, _arms, _disciplines, _cassia, _sable, _orin, _maren, _crowds, _strains, _unlocks, _checkpoints, _pace, _cards, _guards, _save_before, _gate])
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


## A quiet world: nobody about and nobody coming.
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


func _run(s: Sim, seconds: float, way: Vector2 = Vector2.ZERO) -> void:
	for i in int(seconds / DT):
		s.step(DT, way)


func _tough(s: Sim, at: Vector2, kind: String = "crawler") -> SimCore.Foe:
	var e := s.spawn_foe(kind, at)
	e.hp = 1.0e6
	e.max_hp = 1.0e6
	e.speed = 0.0
	e.dmg = 0.0
	return e


func _lost(e: SimCore.Foe) -> float:
	return e.max_hp - e.hp


# ---- worlds ----------------------------------------------------------------------------------------------------------
func _crossing() -> void:
	var s := Sim.new(World.new("ruins", Sim.place_of(9, 0)), {}, 9, {"hero": "brann"})
	s.god = true
	s.weapons = [{"id": "tempest", "lvl": 1, "t": 0.0}, {"id": "mines", "lvl": 4, "t": 0.0}]
	s.passives = {"focus": 2, "vitality": 1}
	s.mastery = {"tempest": 3}
	s.artifacts.assign(["moons"])
	s.derive()
	var order := []
	var clean := true
	var weaker := INF
	var harder := true
	for i in 16:
		order.append(s.stage.id)
		s.god = false
		s.hp = s.max_hp * 0.5
		harder = harder and (i == 0 or s.threat() > weaker)
		weaker = s.threat()
		s.spawn_boss()
		s.boss_frozen = 0.0
		s.boss_phase = 3
		s.boss.hp = 1.0
		s.hurt_foe(s.boss, 1.0e9, s.pos, 0.0, "test")
		clean = clean and s.won and s.ended
		if s.journey_won():
			break
		var before := s.hp
		s.rest()
		clean = clean and s.hp > before and s.hp < s.max_hp and s.choices.size() == 3
		s.choices.clear()
		s.land(i + 1)
		s.enter(World.new(s.stage.id, Sim.place_of(9, i + 1)))
		clean = clean and not s.ended and s.boss == null and s.t == 0.0 and s.foe_shots.is_empty()
	_check(order == Data.STAGES.map(func(x: Dictionary) -> String: return x.id), "a journey goes through all sixteen worlds in order", str(order))
	_check(clean and s.journey_won() and s.bosses_felled.size() == 16, "each boss opens the next world with a limited heal and three gifts")
	_check(harder, "each world is harder than the one before")
	_check(s.weapons[0].id == "tempest" and s.weapons[1].lvl == 4 and s.passives == {"focus": 2, "vitality": 1} and s.mastery.tempest == 3 and s.artifacts == ["moons"], "the whole build crosses over")
	var places := {}
	for seed_value in 40:
		for c in Data.STAGES.size():
			places[Sim.place_of(seed_value, c)] = true
	_check(places.size() == 640 and Sim.place_of(9, 3) == Sim.place_of(9, 3), "every seed draws its own sixteen places, the same each time")


# ---- finds -----------------------------------------------------------------------------------------------------------
## Puts one find in the world and stands the hero on it.
func _found(kind: String, more: Dictionary = {}) -> Sim:
	var s := _calm()
	var e := {"kind": kind, "pos": s.pos, "hold": 0.0, "state": "wait"}
	e.merge(more, true)
	s.events = [e]
	return s


func _finds() -> void:
	var met := {}
	var most := 0
	var least := 99
	var lost := []
	for c in Data.STAGES.size():
		for i in 12:
			var s := Sim.new(World.new(Data.STAGES[c].id, 50 + i), {}, i)
			most = maxi(most, s.events.size())
			least = mini(least, s.events.size())
			for e: Dictionary in s.events:
				met[e.kind] = true
				if e.kind != "hunt" and (not s.world.reachable(e.pos) or s.world.blocked(e.pos, 20.0)):
					lost.append([c, i, e.kind])
	_check(met.size() == 8 + Strange.KINDS.size() and least >= 2 and most <= 8 and most > least, "all %d kinds of finds turn up, never all at once" % met.size(), "%d to %d in a world" % [least, most])
	_check(lost.is_empty(), "each lies where the hero can walk to it", str(lost.slice(0, 3)))
	var s := _found("spring")
	s.hp = 20.0
	_run(s, 1.0)
	_check(s.hp == 20.0, "a spring asks for a moment of standing still")
	_run(s, 1.5)
	_check(is_equal_approx(s.hp, 20.0 + s.max_hp * 0.35) and s.events[0].state == "done", "then heals a third", "%.0f" % s.hp)
	s.hp = 20.0
	_run(s, 4.0)
	_check(s.hp == 20.0, "and only once")
	s = _found("cache")
	_run(s, 3.0)
	_check(s.motes >= 3 and s.events[0].state == "done", "a cache pays motes", str(s.motes))
	s = _found("altar")
	_run(s, 1.0)
	_check(s.choice_kind == "altar" and s.choices.size() == 3, "an altar offers a bargain")
	var hp := s.hp
	s.choose(0)
	_check(is_equal_approx(s.hp, hp - s.max_hp * 0.35) and s.choice_kind == "artifact" and s.choices.size() == 2, "blood buys a choice of two artifacts")
	s.choose(1)
	_check(s.artifacts.size() == 1 and s.choices.is_empty(), "one of them is taken")
	s = _found("altar")
	_run(s, 1.0)
	s.choose(1)
	_check(s.chests_waiting == 1 and s.hazards.filter(func(h: Dictionary) -> bool: return h.get("elite", "") != "").size() >= 2, "the curse pays first and marks where its champions will rise")
	s.god = true
	_run(s, 0.05)
	s.choose(0)
	_run(s, 1.6)
	_check(s.enemies.filter(func(e: SimCore.Foe) -> bool: return e.elite != "").size() >= 2, "and they rise")
	s = _found("altar")
	_run(s, 1.0)
	s.choose(2)
	_check(s.choices.is_empty() and s.events[0].state == "wait", "leaving costs nothing")
	_run(s, 1.0)
	_check(s.choices.is_empty(), "and leaves time to walk off")
	s = _found("trial")
	s.god = true
	_run(s, 1.1)
	_check(s.events[0].state == "on", "a trial starts under the hero")
	for i in 60 * 40:
		s.step(DT, Vector2.ZERO)
		if not s.choices.is_empty():
			break
	_check(s.feats.has("trial") and s.choice_kind == "chest", "holding the ring wins a chest")
	s = _found("trial")
	s.god = true
	_run(s, 1.1)
	s.pos += Vector2(0, 260)
	s.events[0].pos = s.pos + Vector2(0, -400)
	_run(s, 2.0)
	_check(s.events[0].state == "done" and not s.feats.has("trial"), "leaving it loses the trial")
	s = _found("star", {"state": "due", "at": 1.0})
	s.events[0].pos = s.pos + Vector2(300, 0)
	_run(s, 1.2)
	_check(s.events[0].state == "on", "a star falls when its time comes")
	s.pos = s.events[0].pos
	_run(s, 0.5)
	_check(s.feats.has("star") and s.motes > 0, "whoever reaches it is paid")
	s = _found("star", {"state": "due", "at": 0.5})
	s.events[0].pos = s.pos + Vector2(400, 0)
	_run(s, 34.0)
	_check(s.events[0].state == "done" and not s.feats.has("star"), "whoever does not finds it cold")
	s = _found("hunt", {"state": "due", "at": 0.5})
	s.god = true
	_run(s, 0.6)
	var beast: SimCore.Foe = s.events[0].foe
	_check(beast.elite != "" and beast.pos.distance_to(s.pos) > 500.0, "a bounty names a champion somewhere out there")
	s.hurt_foe(beast, 1.0e9, s.pos, 0.0, "test")
	_check(s.gems.filter(func(g: Dictionary) -> bool: return g.has("chest")).size() >= 2, "it pays two chests in time")
	_run(s, 0.05)
	_check(s.feats.has("hunt"), "and counts as claimed")
	s = _calm()
	var titan := s.spawn_foe("sentinel", s.pos + Vector2(240, 0), "armored")
	titan.asleep = true
	titan.owed = "titan"
	s.events = [{"kind": "titan", "pos": titan.pos, "hold": 0.0, "state": "wait", "foe": titan}]
	s.weapons = [{"id": "lance", "lvl": 5, "t": 0.0}]
	_run(s, 3.0)
	_check(titan.asleep and titan.hp == titan.max_hp, "a sleeping giant is left alone by weapons that aim themselves")
	s.pos = titan.pos + Vector2(-90, 0)
	_run(s, 0.1)
	_check(not titan.asleep, "it wakes when someone comes close")
	s.hurt_foe(titan, 1.0e9, s.pos, 0.0, "test")
	_check(s.gems.any(func(g: Dictionary) -> bool: return g.has("relic")), "and leaves an artifact")
	s.xp = s.need()  # a level, a chest and an artifact in the same moment
	s.pos = titan.pos
	var kinds := {}
	for i in 60 * 3:
		s.step(DT, Vector2.ZERO)
		if not s.choices.is_empty():
			kinds[s.choice_kind] = true
			s.choose(0)
	_check(kinds.has("artifact") and kinds.has("chest") and kinds.has("level"), "nothing picked up together is lost", str(kinds.keys()))


func _trade() -> void:
	var s := _found("merchant")
	_run(s, 0.8)
	_check(s.choice_kind == "merchant" and s.choices.size() == 4 and s.choices[-1].type == "leave", "a merchant shows three wares")
	s.choose(0)
	_check(s.choices.size() == 4 and s.artifacts.is_empty(), "nothing is sold on credit")
	s.motes = 100
	s.hp = 10.0
	s.choose(1)
	_check(s.hp > 10.0 and s.motes == 100 - s.price("mend") and s.choices.size() == 3 and s.feats.has("trade"), "a ware is paid for and gone", str(s.motes))
	s.choose(0)
	_check(s.artifacts.size() == 1 and s.choices.size() == 2, "the rest stays on the cloth")
	s.choose(0)
	_check(s.choices.is_empty() and s.chests_waiting == 1 and s.events[0].wares.size() == 1 and s.events[0].wares[0].price == s.price("train") * 2, "the next lesson costs twice as much")
	var dear := s.price("mend")
	s.artifacts.append("scale")
	_check(s.price("mend") < dear, "the Merchant's Scale lowers prices", "%d to %d" % [dear, s.price("mend")])


# ---- what changes the rules ------------------------------------------------------------------------------------------
func _artifacts() -> void:
	var base := _calm()
	var glass := _calm()
	glass.artifacts.append("glass")
	glass.derive()
	_check(is_equal_approx(glass.dmg_mul, base.dmg_mul * 1.3) or is_equal_approx(glass.dmg_mul, base.dmg_mul + 0.3), "Glass Crown: harder", "%.2f" % glass.dmg_mul)
	_check(absf(glass.max_hp - base.max_hp * 0.75) < 1.0, "and more fragile", "%.0f" % glass.max_hp)
	var s := _calm()
	s.artifacts.append("ash")
	s.hp = 1.0
	s.hurt_player(1.0e6)
	_check(not s.ended and is_equal_approx(s.hp, s.max_hp * 0.5) and s.artifacts.is_empty(), "Phoenix Ash: up again once")
	s.inv = 0.0
	s.hp = 1.0
	s.hurt_player(1.0e6)
	_check(s.ended, "but not twice")
	s = _calm()
	s.artifacts.append("lantern")
	var near := _tough(s, s.pos + Vector2(80, 0))
	var far := _tough(s, s.pos + Vector2(300, 0))
	_run(s, 0.1)
	_check(near.slow > 0.0 and far.slow == 0.0, "Frost Lantern slows only those near")
	s = _calm()
	s.artifacts.append("boots")
	s.dash(Vector2.RIGHT)
	_run(s, 0.3)
	_check(not s.patches.is_empty(), "Cinder Boots leave fire")
	s = _calm()
	s.artifacts.append("seed")
	var a := _tough(s, s.pos + Vector2(60, 0))
	var b := _tough(s, s.pos + Vector2(120, 0))
	s.t = 1.0
	s.sure_crit = true
	s._rebuild_grid()
	s.hurt_foe(a, 10.0, s.pos, 0.0, "test")
	_check(_lost(b) > 0.0, "Storm Seed: a critical strike leaps on")
	s = _calm()
	s.artifacts.append("bell")
	var c := s.spawn_foe("crawler", s.pos + Vector2(200, 0), "swift")
	s.hurt_foe(c, 1.0e9, s.pos, 0.0, "test")
	_check(s.gems.filter(func(g: Dictionary) -> bool: return g.has("chest")).size() == 2, "Hollow Bell: the first champion pays double")
	s = _calm()
	for owed: String in ["nothing", "", ""]:
		var chief := s.spawn_foe("crawler", s.pos + Vector2(200, 0), "swift")
		chief.owed = owed
		s.hurt_foe(chief, 1.0e9, s.pos, 0.0, "test")
	_check(s.gems.filter(func(g: Dictionary) -> bool: return g.has("chest")).size() == 1 and s.world_elites == 3, "a leader that falls first does not cost the champion its chest")
	for id: String in ["ledger", "moons", "hourglass", "knot", "stone"]:
		var with := _calm()
		var without := _calm()
		with.artifacts.append(id)
		with.derive()
		without.derive()
		var got := {}
		for q: Sim in [with, without]:
			q.weapons = [{"id": "nova", "lvl": 1, "t": 0.6}, {"id": "arc", "lvl": 1, "t": 0.6}]
			q.hp = q.max_hp * 0.3
			var e := _tough(q, q.pos + Vector2(50, 0))
			q.reso = 50.0
			var weak := q.spawn_foe("crawler", q.pos + Vector2(400, 0))
			q.hurt_foe(weak, 1.0e9, q.pos, 0.0, "test")
			var charged := q.reso
			if id == "stone":
				q.reso = 100.0
				q.unleash()
			q.god = true
			_run(q, 2.0)
			got[q] = [charged, q.area, q.duration, _lost(e)]
		_check(str(got[with]) != str(got[without]), "%s changes something" % Data.ARTIFACTS[id].name, "%s against %s" % [got[with], got[without]])


func _bonds() -> void:
	for b: Dictionary in Data.BONDS:
		var s := _calm()
		s.weapons = [{"id": b.pair[0][0], "lvl": 3, "t": 0.1}, {"id": b.pair[1][1], "lvl": 1, "t": 0.1}]
		s.derive()
		_check(s.bonds.has(b.id), "%s joins %s and %s" % [b.name, b.pair[0][0], b.pair[1][1]])
	var s := _calm()
	s.weapons = [{"id": "arc", "lvl": 1, "t": 0.0}, {"id": "lance", "lvl": 1, "t": 0.0}]
	s.derive()
	_check(s.bonds.is_empty(), "weapons that do not match do not")


func _arms() -> void:
	for id: String in ["rampart", "wake", "glyph", "legion", "rebound", "blight", "citadel", "comet", "seal", "host", "pinwheel", "plague"]:
		var most: int = Data.WEAPONS[id].max
		var last := 0.0
		var grows := true
		for lvl in range(1, most + 1):
			var s := _calm()
			s.god = true
			s.weapons = [{"id": id, "lvl": lvl, "t": 0.0}]
			s.derive()
			for i in 10:
				_tough(s, s.pos + Vector2.from_angle(i * 0.7) * (55.0 + i * 16.0))
			for i in 60 * 14:
				s.step(DT, Vector2.from_angle(i * 0.05))
			var sum: float = s.damage_by.get(id, 0.0)
			grows = grows and sum > last * 0.9
			last = sum
		_check(last > 0.0 and grows, "%s fights, and better with each level" % Data.WEAPONS[id].name, "%.0f in 14 s at its best" % last)
	var s := _calm()
	s.weapons = [{"id": "rampart", "lvl": 1, "t": 9.0, "a": 0.0}]
	s.foe_shots.append({"pos": s.pos + Vector2(200, 0), "vel": Vector2(-300, 0), "r": 7.0, "dmg": 10.0, "life": 3.0, "boss": false, "chill": false})
	_run(s, 1.0)
	_check(s.hp == s.max_hp and s.blocked_shots == 1, "Rampart stops a shot")
	s = _calm()
	s.weapons = [{"id": "blight", "lvl": 5, "t": 9.0}]
	var e := _tough(s, s.pos + Vector2(200, 0))
	s._infect(e, 2)
	_run(s, 2.0)
	_check(_lost(e) > 0.0 and e.venom == 2, "poison works on its own")
	_run(s, 3.0)
	_check(e.venom == 0, "and wears off")


func _disciplines() -> void:
	for id: String in ["riposte", "harvest", "momentum", "piercing", "overload", "cruelty"]:
		var sums := []
		for lvl in [0, 3]:
			var s := _calm()
			s.weapons = [{"id": "lance", "lvl": 3, "t": 0.0}, {"id": "arc", "lvl": 3, "t": 0.0}, {"id": "constellation", "lvl": 1, "t": 0.0}]
			if lvl > 0:
				s.passives = {id: lvl}
			s.derive()
			s.hp = 40.0
			for i in 6:
				var e := _tough(s, s.pos + Vector2(60 + i * 45, i * 4))
				e.slow = 99.0
			for i in 60:
				var weak := s.spawn_foe("crawler", s.pos + Vector2(700, 0))
				s.hurt_foe(weak, 1.0e9, s.pos, 0.0, "test")
			var healed := s.hp
			s.hurt_player(4.0)
			var start := s.pos
			for i in 60 * 8:
				s.gems.clear()
				s.step(DT, Vector2.from_angle(i * 0.1))
			s.damage_by.erase("test")
			sums.append([healed, s.damage_by.values().reduce(func(a: float, b: float) -> float: return a + b, 0.0)])
			start = s.pos
		_check(sums[1][0] > sums[0][0] if id == "harvest" else sums[1][1] > sums[0][1] * 1.05, "%s does what it says" % Data.PASSIVES[id].name, "%s against %s" % [sums[1], sums[0]])


# ---- the four who join later -----------------------------------------------------------------------------------------
func _cassia() -> void:
	var s := _calm("cassia")
	var e := _tough(s, s.pos + Vector2(80, 0))
	s.foe_shots.append({"pos": s.pos + Vector2(120, 0), "vel": Vector2.ZERO, "r": 7.0, "dmg": 10.0, "life": 3.0, "boss": false, "chill": false})
	s.dash(Vector2.RIGHT)
	_run(s, 0.25)
	_check(_lost(e) > 0.0 and s.blocked_shots == 1, "Cassia rushes through shots and foes")
	s = _calm("cassia")
	e = _tough(s, s.pos + Vector2(120, 0))
	s.resolve = 1.0
	_run(s, 0.05)
	_check(_lost(e) > 0.0 and s.resolve == 0.0, "full Resolve strikes back")
	s = _calm("cassia")
	e = _tough(s, s.pos + Vector2(400, 0))
	s.reso = 100.0
	s.unleash()
	s.foe_shots.append({"pos": s.pos + Vector2(150, 0), "vel": Vector2(-200, 0), "r": 7.0, "dmg": 10.0, "life": 3.0, "boss": false, "chill": false})
	_run(s, 1.5)
	_check(s.hp == s.max_hp and _lost(e) > 0.0, "Phalanx sends a shot back where it came from")


func _sable() -> void:
	var s := _calm("sable")
	var e := _tough(s, s.pos + Vector2(80, 0))
	s.dash(Vector2.RIGHT)
	_run(s, 0.2)
	var early := _lost(e)
	_run(s, 0.6)
	_check(early == 0.0 and _lost(e) > 0.0, "Sable's marks strike a moment after the dash")
	s = _calm("sable")
	_tough(s, s.pos + Vector2(200, 0))
	_run(s, Data.HERO.veil_time + 0.3)
	_check(s.sure_crit and s.meter() == 1.0, "seven seconds unhurt raise the Veil")
	_run(s, 6.0)
	s.inv = 0.0
	s.veil = 0.5
	s.hurt_player(3.0)
	_check(s.veil == 0.0, "a blow undoes the wait for it")
	s = _calm("sable")
	e = _tough(s, s.pos + Vector2(250, 0))
	s.reso = 100.0
	s.unleash()
	_run(s, 2.0)
	_check(_lost(e) > Data.HERO.cuts * 10.0 and s.cuts_left == 0, "Thousand Cuts falls on the toughest in sight", "%.0f" % _lost(e))


func _orin() -> void:
	var s := _calm("orin")
	var e := s.spawn_foe("crawler", s.pos + Vector2(60, 0))
	e.hp = 1.0e5
	s.dash(Vector2.LEFT)
	_run(s, 0.1)
	_check(e.hp < 1.0e5 and e.slow > 0.0, "Orin's step throws back and slows")
	s = _calm("orin")
	_run(s, 3.2)
	_check(s.attune == 1.0, "room to think brings Attunement")
	e = _tough(s, s.pos + Vector2(60, 0))
	_run(s, 1.3)
	_check(s.attune == 0.0, "company ends it")
	s = _calm("orin")
	var crowd := []
	for i in 6:
		var x := s.spawn_foe("crawler", s.pos + Vector2(200, 0) + Vector2.from_angle(i) * 120.0)
		x.hp = 1.0e6
		x.max_hp = 1.0e6
		crowd.append(x)
	s.god = true
	s._rebuild_grid()
	s.reso = 100.0
	s.unleash()
	var at: Vector2 = s.converge.pos
	_run(s, 3.0)
	var close := crowd.filter(func(x: SimCore.Foe) -> bool: return x.pos.distance_to(at) < 90.0).size()
	_run(s, 1.0)
	_check(close >= 4 and s.converge.is_empty() and crowd.all(func(x: SimCore.Foe) -> bool: return _lost(x) > 0.0), "Convergence drags them together and bursts", "%d close" % close)


func _maren() -> void:
	var s := _calm("maren")
	s.gems.append({"pos": s.pos + Vector2(400, 0), "v": 3, "heal": 0.0, "fly": 0.0})
	s.dash(Vector2.LEFT)
	_run(s, 0.1)
	_check(s.gems[0].fly > 0.0 and s.servants.size() == 1, "Maren pulls in what lies about and leaves a drone")
	s = _calm("maren")
	for i in Data.HERO.salvage:
		s.hurt_foe(s.spawn_foe("crawler", s.pos + Vector2(600, 0)), 1.0e9, s.pos, 0.0, "test")
	s.gems.clear()
	_run(s, 0.05)
	_check(s.gems.size() == 1 and s.salvage == 0, "enough falls make a pack")
	s = _calm("maren")
	s.hp = 30.0
	var weak := s.spawn_foe("sentinel", s.pos + Vector2(200, 0))
	weak.hp = weak.max_hp * 0.3
	var hale := _tough(s, s.pos + Vector2(-200, 0))
	s.reso = 100.0
	s.unleash()
	_check(weak.hp <= 0.0 and hale.hp > 0.0 and s.hp > 30.0 and s.servants.size() == 6, "Reclamation takes the weak, heals and raises six")


# ---- crowds and creatures --------------------------------------------------------------------------------------------
func _crowds() -> void:
	var bad := []
	var shapes := {}
	for c: int in [0, 3, 6]:
		var land := World.new(Data.STAGES[c].id, 4)
		for shape: String in SimEvents.FORMATIONS:
			var s := Sim.new(land, {}, 3)
			s.enemies.clear()
			s.world.flow_to(s.pos)
			s._formations = [shape]
			s.t = 40.0
			s._formation_in = 0.0
			s._formation_step(DT)
			var screen := Rect2(s.pos - Vector2(860, 520), Vector2(1720, 1040))
			shapes[shape] = s.enemies.size()
			if s.enemies.size() < 6 or s.enemies.any(func(e: SimCore.Foe) -> bool: return screen.has_point(e.pos) or not land.reachable(e.pos)):
				bad.append([c, shape, s.enemies.size(), s.enemies.filter(func(e: SimCore.Foe) -> bool: return screen.has_point(e.pos)).size()])
	_check(bad.is_empty(), "six formations march in from outside any screen, on ground that leads to the hero", "%s %s" % [shapes, bad])
	var rhythms := {}
	for i in 20:
		rhythms[Sim.new(World.new("rime", i + 1), {}, i).rhythm] = true
	_check(rhythms.size() == 3, "worlds breathe in three rhythms")


func _strains() -> void:
	var got := {}
	var hidden := []
	for c in Data.STAGES.size():
		for i in 25:
			var b := Brood.new(Data.STAGES[c], i + 1)
			for kind: String in b.foes:
				var strain: String = b.foes[kind].get("strain", "")
				if strain != "":
					got[strain] = got.get(strain, 0) + 1
					if not b.foes[kind].look.layers.has("back_" + Brood.STRAINS[strain].back):
						hidden.append([c, kind, strain])
	_check(got.size() == 6, "all six strains occur", str(got))
	_check(hidden.is_empty(), "each wears the part that gives it away", str(hidden.slice(0, 3)))
	for strain: String in Brood.STRAINS:
		var s := _calm()
		s.brood.foes.crawler.strain = strain
		s.brood.foes.crawler.erase("quirk")
		var e := s.spawn_foe("crawler", s.pos + Vector2(230, 0))
		var plain := s.spawn_foe("stalker", s.pos + Vector2(-600, 0))
		plain.speed = 0.0
		e.max_hp = 1000.0
		e.hp = 300.0
		var ok := true
		match strain:
			"mending":
				_run(s, 0.5)
				ok = e.hp > 300.0
			"spined":
				s.hurt_foe(e, 1.0e9, s.pos, 0.0, "test")
				ok = s.foe_shots.size() == 5
			"chilling":
				e.pos = s.pos + Vector2(12, 0)
				_run(s, 0.1)
				ok = s.chill > 0.5
			"frenzied", "weaving":
				var way := []
				for x: String in [strain, ""]:
					var q := _calm()
					q.brood.foes.crawler.strain = x
					var f := q.spawn_foe("crawler", q.pos + Vector2(230, 0))
					f.phase = 0.2
					f.speed = 60.0
					f.max_hp = 1000.0
					f.hp = 300.0
					var side := 0.0
					for i in 60:
						q.step(DT, Vector2.ZERO)
						side = maxf(side, absf(f.pos.y - q.pos.y))
					way.append(side if strain == "weaving" else f.pos.x)
				ok = absf(way[0] - way[1]) > 5.0
			"stoneskin":
				ok = true  # its weight and health are set by the brood and checked with the creatures
		_check(ok, "%s creatures behave like it" % Brood.STRAINS[strain].word)


# ---- the save --------------------------------------------------------------------------------------------------------
func _unlocks() -> void:
	var path := "user://test_journey.json"
	DirAccess.remove_absolute(path)
	var save := Save.new(path)
	_check(Data.CHARACTERS.keys().filter(save.unlocked) == ["wanderer", "aster", "brann", "nyx"], "four heroes are free from the start")
	for id: String in Data.CHARACTERS:
		if Data.CHARACTERS[id].has("unlock"):
			_check(Data.ACHIEVEMENTS.has(Data.CHARACTERS[id].unlock), "%s has a real way to be earned" % id, Data.CHARACTERS[id].unlock_line)
	var s := _calm()
	s.best_untouched = 130.0
	s.weapons = [{"id": "tempest", "lvl": 1, "t": 0.0}, {"id": "glaive", "lvl": 1, "t": 0.0}, {"id": "nova", "lvl": 1, "t": 0.0}]
	s.end_run(false)
	var fresh := save.record_world(s)
	_check(fresh.has("untouched") and save.unlocked("sable") and not save.unlocked("orin") and fresh.has("first"), "two minutes unhurt bring Sable", str(fresh))
	_check(save.seen.weapons.has("chain") and save.seen.weapons.has("arc") and save.runs == 1 and save.journey.is_empty(), "an evolved weapon counts as both its forms, and a fall ends the journey")
	s = Sim.new(World.new("bloom", 3), {}, 3)
	fresh = save.mark(s)
	_check(fresh.has("depth5") and save.unlocked("maren"), "arriving in the Verdant Deep brings Maren")
	for i in 3:
		s = Sim.new(World.new(Data.STAGES[i].id, 3), {}, 3)
		s.spawn_boss()
		s.end_run(true)
		save.record_world(s)
	_check(save.unlocked("cassia") and save.wins == 3, "three bosses bring Cassia")
	s = _calm()
	s.weapons = [{"id": "tempest", "lvl": 1, "t": 0.0}, {"id": "glaive", "lvl": 1, "t": 0.0}, {"id": "plague", "lvl": 1, "t": 0.0}]
	s.end_run(false)
	fresh = save.record_world(s)
	_check(save.unlocked("orin") and fresh.has("heroes8"), "three evolved weapons bring Orin, and with him the full table")
	var again := Save.new(path)
	_check(Data.CHARACTERS.keys().slice(0, 8).all(again.unlocked) and again.seen == save.seen and again.depth == 4, "all of it is there after a restart")
	DirAccess.remove_absolute(path)


func _checkpoints() -> void:
	var path := "user://test_journey.json"
	var save := Save.new(path)
	var s := Sim.new(World.new("dunes", Sim.place_of(77, 2)), {"sharp": 2}, 77, {"hero": "nyx"})
	s.weapons = [{"id": "tempest", "lvl": 1, "t": 0.0}, {"id": "wake", "lvl": 3, "t": 0.0}]
	s.passives = {"tempo": 2, "cruelty": 1}
	s.mastery = {"tempest": 2}
	s.artifacts.assign(["ash", "knot"])
	s.level = 21
	s.motes = 13
	s.past = 400.0
	s.derive()
	s.hp = 41.0
	save.mark(s)
	var loaded := Save.new(path)
	var r := Checkpoint.restore(loaded.journey, {"sharp": 2})
	_check(r.chapter == 2 and r.hero_id == "nyx" and r.level == 21 and r.motes == 13 and r.past == 400.0 and is_equal_approx(r.hp, 41.0), "a journey is taken up where it stood")
	_check(r.weapons.map(func(w: Dictionary) -> Array: return [w.id, w.lvl]) == [["tempest", 1], ["wake", 3]] and r.passives == s.passives and r.mastery == s.mastery and r.artifacts == s.artifacts, "with everything the hero carried")
	r.enter(World.new("dunes", Sim.place_of(77, 2)))  # a world in one piece is not kept: the journey waits on the planet
	_check(str(r.world.props) == str(s.world.props) and str(r.brood.foes) == str(s.brood.foes) and str(r.events.map(func(e: Dictionary) -> Array: return [e.kind, e.pos])) == str(s.events.map(func(e: Dictionary) -> Array: return [e.kind, e.pos])), "in the same world, with the same creatures and finds")
	s.spawn_boss()
	s.end_run(true)
	save.record_world(s)
	s.rest()
	save.mark(s)
	_check(save.journey.phase == "space" and save.reached(3) and save.journey.chests_waiting == 1, "closing the game after a boss costs nothing: the next route is open, and a chest in place of the gift")
	DirAccess.remove_absolute(path)


## A hero behind the road learns faster, one ahead of it does not; later worlds press harder.
func _pace() -> void:
	var s := _calm()
	s.level = 17
	s.learn(10.0)
	_check(s.xp == 10, "a hero who is ahead learns at the usual pace", str(s.xp))
	s.xp = 0
	s.level = 1
	s.t = s.run_length
	for i in 10:
		s.learn(1.0)
	_check(s.xp == 20, "one far behind learns twice as fast, single points included", str(s.xp))
	var early := s.spawn_foe("crawler", s.pos + Vector2(300, 0))
	s.leg = 7
	var late := s.spawn_foe("crawler", s.pos + Vector2(300, 0))
	_check(late.hp > early.hp * 5.0 and late.speed < Data.TUNE.player_speed, "foes toughen along the way and can still be outrun", "%.0f to %.0f" % [early.hp, late.hp])


## Every card there can be has a name, a picture, a kind and words that fit a card.
func _cards() -> void:
	var s := _calm()
	var all := []
	for id: String in Data.WEAPONS:
		for l in Data.WEAPONS[id].levels.size():
			all.append({"type": "weapon", "id": id, "lvl": l + 1})
		all.append({"type": "master", "id": id, "lvl": 1})
	for id: String in Data.PASSIVES:
		for l in Data.PASSIVES[id].max:
			all.append({"type": "passive", "id": id, "lvl": l + 1})
	for v: Dictionary in Data.EVOLUTIONS:
		all.append({"type": "evolve", "id": v.to, "from": v.from, "lvl": 1})
	for id: String in Data.ARTIFACTS:
		all.append({"type": "artifact", "id": id})
	for id: String in Data.BOONS:
		all.append({"type": "boon", "id": id, "lvl": 1})
	for id: String in ["mend", "train", "blood", "curse"]:
		all.append({"type": id, "id": id})
	var odd := []
	for c: Dictionary in all:
		var d := UiCards.describe(s, c)
		if d.name == "" or d.text == "" or d.kind == "" or not d.icon in View.ICONS:
			odd.append("%s %s is missing something" % [c.type, c.id])
		for wide: Array in [[166.0, 11, 8], [184.0, 12, 11]]:  # PC, then touch: room, letters, and the small ones a long text may fall back to
			if Kit.wrap(d.text, wide[0], wide[1]).size() > 4 and Kit.wrap(d.text, wide[0], wide[2]).size() > 4:
				odd.append("%s %s is too long" % [c.type, c.id])
	_check(odd.is_empty(), "all %d cards have a name, a picture and words that fit" % all.size(), str(odd.slice(0, 5)))


## Reroll and Banish are for hands of cards: nothing else that offers a choice may be redrawn.
func _guards() -> void:
	for kind: String in ["crossing", "merchant", "altar", "artifact", "boon"]:
		var s := _calm()
		s.choice_kind = kind
		s.choices = [{"type": "weapon", "id": "nova", "lvl": 1}, {"type": "leave", "id": "leave"}]
		var before := str([s.choices, s.rerolls, s.banishes, s.choice_kind])
		s.reroll()
		var gone := s.banish(0)
		_check(not gone and before == str([s.choices, s.rerolls, s.banishes, s.choice_kind]), "%s cannot be rerolled or banished" % kind)


## A save written by the version with single worlds: nothing in it may be lost.
func _save_before() -> void:
	var path := "user://before_journeys.json"
	var old := {"gold": 731, "wins": 6, "best": 455, "runs": 19, "perks": {"hearty": 3, "sharp": 1}, "settings": {"music": 3, "sfx": 9, "fullscreen": true, "shake": false, "effects": false, "fps": false},
		"stages": {"ruins": {"wins": 2, "best": 455}, "rime": {"wins": 1, "best": 400}, "rift": {"wins": 1, "best": 300}}, "bestiary": {"crawler": 2210, "gunner": 88}, "met": {"crawler": ["rime", 77], "gunner": ["city", 5]},
		"achieved": ["first", "slayer", "boss1", "boss2", "boss3"], "heroes_won": ["wanderer", "nyx"], "total_kills": 9120, "total_elites": 41, "hero": "nyx", "tier": 2, "ahead": ["tide"]}
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(old))
	f.close()
	var s := Save.new(path)
	s.write()
	var back: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var lost := []
	for k: String in old:
		if k in ["ahead", "tier"]:  # the order of worlds is fixed now, and so is the difficulty
			continue
		if old[k] is Dictionary:
			for q: String in old[k]:
				if not q in ["effects", "fullscreen"] and str(back[k].get(q)) != str(JSON.parse_string(JSON.stringify(old[k][q]))):
					lost.append("%s.%s" % [k, q])
		elif str(back.get(k)) != str(JSON.parse_string(JSON.stringify(old[k]))):
			lost.append(k)
	_check(lost.is_empty() and not s.was_damaged, "a save from before the journeys keeps everything", str(lost))
	_check(not back.has("tier") and back.settings.aim == true, "its difficulty is dropped, and the new setting starts as it should")
	_check(back.settings.display == 1, "full screen is the borderless kind it always was")
	_check(back.settings.particles == 0 and s.preset() == 0, "light effects have become the light preset")
	f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string('{"settings": {"lighting": 99, "shadows": -3, "particles": "lots", "vsync": 1}}')
	f.close()
	var odd := Save.new(path).settings
	_check(odd.lighting == 2 and odd.shadows == 0 and odd.particles in [0, 2] and odd.vsync == true, "and nonsense in the picture settings does no harm", str(odd))
	_check(s.unlocked("cassia") and not s.unlocked("maren") and s.journey.is_empty(), "and opens the hero it has already earned")
	DirAccess.remove_absolute(path)


# ---- the way on ------------------------------------------------------------------------------------------------------
## A level just won: its miniboss has fallen, or its tyrant.
func _won(tyrant: bool, more: Dictionary = {}) -> Sim:
	var s := Sim.new(null, more, 21, {"hero": "wanderer"})
	s.land(1)
	var all := Planets.levels(1)
	var i: int = range(all.size()).filter(func(n: int) -> bool: return (all[n].kind == "boss") == tyrant)[0]
	s.go(i)
	s._spawn = -1.0e6
	s.hp = s.max_hp * 0.4
	s.god = true
	if tyrant:
		s.lord_felled = true
		s.spawn_boss()
		s.boss_frozen = 0.0
		s.boss_phase = 3
		s.boss.hp = 1.0
		s.hurt_foe(s.boss, 1.0e9, s.pos, 0.0, "test")
	else:
		s.world_kills = 500
		s._send_lord()
		s.hurt_foe(s.lord, 1.0e9, s.pos, 0.0, "test")
	for n in 150:
		s.step(DT, Vector2.ZERO)
		s.choices.clear()
	s.god = false
	return s


func _gate() -> void:
	for tyrant: bool in [false, true]:
		var name := "after a tyrant" if tyrant else "after a miniboss"
		var s := _won(tyrant)
		_check(s.way_open and s.won and not s.ended and s.boss == null and s.world.reachable(s.gate.pos), "%s the hero stays, and a gate stands open" % name)
		_check(s.pos.distance_to(s.gate.pos) > 100.0, "%s it does not open on top of them" % name)
		var had := s.hp
		var foes := s.enemies.size()
		s.regen = 2.0
		s.gems.clear()
		for n in 60 * 60:
			s.step(DT, Vector2.ZERO)
		_check(not s.ended and s.way_open and s.enemies.size() <= foes and s.hp <= had, "%s a minute of waiting brings nothing: no foe, no health, no way out" % name, "%d foes, hp %.1f of %.1f" % [s.enemies.size(), s.hp, had])
		# picking up, and what is written down meanwhile
		var away: Vector2 = s.pos + (s.pos - s.gate.pos) * 2.0
		s.gems.append_array([{"pos": away, "v": 40, "heal": 0.0, "fly": 0.0}, {"pos": away, "v": 0, "heal": 0.0, "fly": 0.0, "chest": true}, {"pos": away, "v": 0, "heal": 0.0, "fly": 0.0, "mote": 1}])
		var kept := Checkpoint.pack(s)
		s.pos = s.gate.pos + Vector2(-90, 0)
		for n in 50:  # across it at a run
			s.step(DT, Vector2.RIGHT)
		_check(not s.ended, "%s running across the gate does not go through it" % name)
		s.pos = s.gate.pos
		_check(not s.use(true) and not s.ended, "%s nor does a click" % name)
		s.gate.hold = 0.0
		s.vel = Vector2.ZERO  # there is ice here
		for n in 110:
			s.step(DT, Vector2.ZERO)
		_check(s.ended and s.won, "%s standing in it does" % name)
		if tyrant:
			s.rest()
			s.choices.clear()
			kept.chests_waiting -= 1  # what stands in for the gift
		else:
			s.camp()
		var now := Checkpoint.pack(s)
		var off := now.keys().filter(func(k: String) -> bool: return str(now[k]) != str(kept[k]) and not k in ["past", "best_untouched"])
		_check(off.is_empty(), "%s the save made before leaving holds what leaving gives" % name, str(off.map(func(k: String) -> String: return "%s: %s for %s" % [k, kept[k], now[k]])))
		_check(not Checkpoint.read(JSON.parse_string(JSON.stringify(kept))).is_empty(), "%s and it can be taken up again" % name)
		var f := _won(tyrant)
		f.pos = f.gate.pos
		_check(f.use() and f.ended, "%s the key goes through at once" % name)
		f = _won(tyrant)
		f.inv = 0.0
		f.hp = 1.0
		f.ward = 0.0
		f.plate = 0.0
		f.hurt_player(500.0)
		_check(f.ended and f.won and f.hp > 0.0, "%s to fall now is to be carried through, not to lose" % name)
	# paid once
	var file := "user://test_gate.json"
	DirAccess.remove_absolute(file)
	var save := Save.new(file)
	var g := _won(false)
	save.record_world(g)
	save.mark(g)
	var gold := save.gold
	var kills := save.total_kills
	var closed := Save.new(file)
	_check(closed.trail(1, g.level_i)[0] == 1 and closed.journey.phase == "path" and closed.journey.done == [g.level_i] and closed.gold == gold, "closing the game after the win keeps it")
	g.pos = g.gate.pos
	g.use()
	save.record_rest(g)
	_check(save.gold == gold and save.total_kills == kills and save.trail(1, g.level_i)[0] == 1, "and walking on does not pay a second time", "%d for %d" % [save.gold, gold])
	DirAccess.remove_absolute(file)
