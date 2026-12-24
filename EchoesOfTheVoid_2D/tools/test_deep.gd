extends SceneTree
## What turns up farther out: that each weapon, discipline and augment does what its line says, when it can be found, and that a save keeps it.
## godot --headless --path . --script res://tools/test_deep.gd

var _world: World
var _passes := 0
var _fails := 0
var _odd_tints := {}  # colours the picture does not know: it would stop drawing every shot


func _check(ok: bool, what: String, more: String = "") -> void:
	_passes += int(ok)
	_fails += int(not ok)
	print("%s  %s  %s" % ["ok  " if ok else "FAIL", what, more if not ok else ""])


## An empty field. has: weapons {id: level}, aug {id: [augments]}, passives.
func _calm(has: Dictionary = {}) -> Sim:
	var s := Sim.new(_world, {}, 5)
	s.enemies.clear()
	s.events = []
	s.weapons = []
	s._formation_in = 1.0e6
	s._spawn = -1.0e6
	s._elite_in = 1.0e6
	s._urn_in = 1.0e6
	s._weather_in = 1.0e6
	s.inv = 0.0
	s.passives = has.get("passives", {}).duplicate()
	for id: String in has.get("weapons", {}):
		s.weapons.append({"id": id, "lvl": has.weapons[id], "t": 0.1, "aug": has.get("aug", {}).get(id, [])})
	s.derive()
	s.hp = s.max_hp
	return s


func _foe(s: Sim, off: Vector2, hp: float = 1.0e6, speed: float = 0.0) -> SimCore.Foe:
	var e := s.spawn_foe(s.brood.waves[0][0], s.world.push_out(s.pos + off, 13.0))
	e.hp = hp
	e.max_hp = hp
	e.dmg = 0.0
	e.speed = speed
	return e


func _run(s: Sim, seconds: float) -> void:
	for i in int(seconds * 60.0):
		s.step(1.0 / 60.0, Vector2.ZERO)
		for q: Dictionary in s.shots + s.fx:
			if q.has("tint") and not View.TINT.has(q.tint):
				_odd_tints[q.tint] = true


## What a weapon deals to three foes in ten seconds.
func _dealt(id: String, lvl: int, aug: Array = [], passives: Dictionary = {}) -> float:
	var s := _calm({"weapons": {id: lvl}, "aug": {id: aug}, "passives": passives})
	for off: Vector2 in [Vector2(90, 0), Vector2(120, 30), Vector2(150, -20)]:
		_foe(s, off)
	_run(s, 10.0)
	return s.damage_by.get(id, 0.0)


func _initialize() -> void:
	_world = World.new()
	_tables()
	_weapons()
	_disciplines()
	_augments()
	_cards()
	_saved()
	_worth()
	_shown()
	_after_the_win()
	_steady()
	for id: String in Data.WEAPONS:
		_dealt(id, 5)
	_check(_odd_tints.is_empty(), "every shot and spark has a colour the picture knows", str(_odd_tints.keys()))
	print("RESULT  passed=%d failed=%d" % [_passes, _fails])
	quit(0 if _fails == 0 else 1)


func _tables() -> void:
	var odd := []
	for id: String in Deep.AUGMENTS:
		var d: Dictionary = Deep.AUGMENTS[id]
		if not id in View.ICONS or d.line == "" or d.opens < 1 or d.opens > 15:
			odd.append(id)
		for w: String in d.get("not", []):
			if not Data.WEAPONS.has(w):
				odd.append("%s: %s" % [id, w])
	_check(odd.is_empty() and Deep.AUGMENTS.size() == 16, "16 augments, each with a picture and a line", str(odd))
	var split := Data.EVOLUTIONS.filter(func(v: Dictionary) -> bool: return Deep.AUGMENTS.values().any(func(d: Dictionary) -> bool: return (v.from in d.get("not", [])) != (v.to in d.get("not", []))))
	_check(split.is_empty(), "an augment that fits a weapon still fits it once it has evolved", str(split))
	var dry := range(1, 9).filter(func(leg: int) -> bool: return Deep.opened(leg).is_empty())
	_check(dry.is_empty() and Deep.opened(0).is_empty(), "each of the planets 2 to 9 brings something new", str(dry))


func _weapons() -> void:
	for id: String in Deep.WEAPONS:
		var most: int = Data.WEAPONS[id].max
		if id in ["posts", "cradle"]:
			continue
		var low := _dealt(id, 1)
		_check(low > 50.0 and (most == 1 or _dealt(id, 8) > low * 1.8), "%s hurts, and more at its last level" % id, str(low))
	# Breaker: carries, and breaks on a wall
	var s := _calm({"weapons": {"breaker": 1}})
	var e := _foe(s, Vector2(110, 0), 1.0e6, 1.0)
	var from := e.pos.distance_to(s.pos)
	_run(s, 1.2)
	_check(e.pos.distance_to(s.pos) > from + 90.0, "the wave carries a foe along", str(e.pos.distance_to(s.pos) - from))
	# Ward Line: planted by walking, burns whoever stands between
	s = _calm({"weapons": {"posts": 5}})
	var w: Dictionary = s.weapons[0]
	w.posts = []
	w.t = 1.0e6
	for off: Vector2 in [Vector2(-100, 100), Vector2(100, 100), Vector2(100, 220)]:
		w.posts.append({"pos": s.pos + off, "life": 30.0, "born": 0.0})
	w.beat = 0.0
	e = _foe(s, Vector2(0, 100))
	var out := _foe(s, Vector2(0, -160))
	_run(s, 1.0)
	_check(e.hp < 1.0e6 and e.slow > 0.0 and out.hp == 1.0e6, "the line burns and slows whoever is on it, nobody else")
	_check(s.strings(w).size() == 3, "at level 5 the ends join", str(s.strings(w).size()))
	w.lvl = 1
	_check(s.strings(w).size() == 2, "before that they do not")
	w.t = 0.0
	var had: int = w.posts.size()
	s.pos += Vector2(0, -140)
	_run(s, 0.1)
	_check(w.posts.size() >= mini(3, had) and w.posts[-1].pos.distance_to(s.pos) < 20.0, "a new post stands where the hero walks")
	# Stampede: answers the dash
	s = _calm({"weapons": {"stampede": 5}})
	s.step(1.0 / 60.0, Vector2.ZERO)
	s.dash(Vector2.RIGHT)
	_check(s.weapons[0].herd.size() == 7, "a dash sends out seven beasts at level 5", str(s.weapons[0].herd.size()))
	# Red Debt
	s = _calm({"weapons": {"debt": 1}})
	e = _foe(s, Vector2(150, 0))
	_run(s, 4.0)
	var owed: float = s.weapons[0].get("owed", 0.0)
	_check(owed > 0.0 and absf(s.max_hp - s.hp - owed) < 0.01 and s.wounds == 0, "a shot borrows health and says how much", "%s %s" % [owed, s.max_hp - s.hp])
	e.hp = 1.0
	_run(s, 1.5)
	_check(s.weapons[0].owed < owed + s.max_hp * 0.021 - s.max_hp * 0.014, "what it fells pays back", str(s.weapons[0].owed))
	s.hp = s.max_hp * 0.25
	_foe(s, Vector2(150, 0))
	_run(s, 3.0)
	_check(s.hp >= s.max_hp * 0.25, "it never borrows below 30% health")
	s = _calm({"weapons": {"bloodmoon": 1}})
	_foe(s, Vector2(150, 0))
	_run(s, 3.0)
	_check(s.hp == s.max_hp, "Blood Moon costs nothing")


func _hit(s: Sim, e: SimCore.Foe, source: String = "arc", push: float = 0.0) -> float:
	var was := e.hp
	s.hurt_foe(e, 100.0, s.pos, push, source)
	return was - e.hp


func _near(a: float, b: float) -> bool:
	return absf(a - b) < 0.02 * maxf(1.0, absf(b))


func _disciplines() -> void:
	var s := _calm({"weapons": {"arc": 1}, "passives": {"offbalance": 5}})
	var e := _foe(s, Vector2(100, 0))
	var still := _hit(s, e)
	e.reel = s.t
	_check(_near(_hit(s, e), still * 1.5), "Off Balance: 50% more to who was just pushed")
	s = _calm({"weapons": {"arc": 1}, "passives": {"runup": 5}})
	e = _foe(s, Vector2(100, 0))
	still = _hit(s, e)
	s.dash(Vector2.LEFT)
	_check(_near(_hit(s, e), still * 1.4) and _near(s._guarded(10.0), 7.0), "Running Start: 40% harder and 30% softer after a dash")
	s = _calm({"weapons": {"arc": 1}, "passives": {"homestead": 5}})
	_run(s, 0.5)
	var plain := s._haste_more()
	var full := s._guarded(10.0)
	s.patches.append({"pos": s.pos, "r": 10.0, "dot": 0.0, "life": 20.0, "tick": 0.0, "source": "artifact"})
	_run(s, 0.5)
	_check(_near(s._haste_more(), plain * 1.2) and _near(s._guarded(10.0), full * 0.7), "Home Ground: 20% faster and 30% softer near your own things")
	s = _calm({"passives": {"stillwater": 5}})
	_run(s, 3.5)
	_check(s.skin == 0.0, "Still Water waits four seconds")
	_run(s, 6.0)
	_check(_near(s.skin, s.max_hp * 0.32), "then builds up to 32% of health", str(s.skin / s.max_hp))
	var hp := s.hp
	s.hurt_player(6.0)
	_check(s.hp == hp and s.skin < s.max_hp * 0.32 and s.wounds == 0, "the barrier takes the blow before health does")


func _augments() -> void:
	var with := func(id: String, more: Dictionary = {}) -> Sim: return _calm({"weapons": {"arc": 1, "nova": 1}.merged(more), "aug": {"arc": [id]}})
	var plain_s: Sim = with.call("splinter")
	var plain := _hit(plain_s, _foe(plain_s, Vector2(100, 0)))
	for id: String in Deep.AUGMENTS:
		var s: Sim = with.call(id)
		for w: Dictionary in s.weapons:
			w.t = 1.0e6
		var e := _foe(s, Vector2(110, 0), 1.0e6, 1.0)
		var ok := false
		match id:
			"splinter":
				_run(s, 0.5)
				e.hp = 1.0
				_hit(s, e)
				_run(s, 0.1)
				ok = s.shots.size() == 5
			"warding":
				for i in 20:
					_hit(s, e)
				ok = _near(s.skin, s.max_hp * 0.04)
				for i in 200:
					_hit(s, e)
				ok = ok and _near(s.skin, s.max_hp * 0.12)
			"barbed":
				ok = _near(_hit(s, e, "arc", 20.0), plain * 1.25) and e.knock.dot(s.pos - e.pos) > 0.0
			"slowhand":
				ok = _near(_hit(s, e), plain * 2.3)
				var slow := _calm({"weapons": {"nova": 1}, "aug": {"nova": ["slowhand"]}})
				var usual := _calm({"weapons": {"nova": 1}})
				for q: Sim in [slow, usual]:
					_foe(q, Vector2(60, 0))
					q.weapons[0].t = 0.0
					q.step(1.0 / 60.0, Vector2.ZERO)
				ok = ok and _near(slow.weapons[0].t, usual.weapons[0].t * 2.0)
			"brand":
				ok = _near(_hit(s, e), plain * 0.85)
				ok = ok and _near(_hit(s, e, "nova"), plain * 1.2) and _near(_hit(s, e), plain * 0.85)
				e.branded = -1.0
				ok = ok and _near(_hit(s, e, "nova"), plain)
			"thirst":
				s.hp = 50.0
				e.hp = 1.0
				_hit(s, e)
				ok = _near(s.hp, 50.0 + s.max_hp * 0.005)
				var o := _foe(s, Vector2(100, 0), 1.0)
				_hit(s, o)
				ok = ok and _near(s.hp, 50.0 + s.max_hp * 0.005)
			"livewire":
				var o := _foe(s, Vector2(150, 0))
				s._rebuild_grid()
				for i in 5:
					_hit(s, e)
				ok = o.hp == 1.0e6
				_hit(s, e)
				ok = ok and o.hp < 1.0e6
			"shotbreaker":
				s._rebuild_grid()
				s.foe_shots.append({"pos": e.pos + Vector2(40, 0), "vel": Vector2.ZERO, "life": 5.0, "r": 5.0, "dmg": 1.0})
				s.foe_shots.append({"pos": e.pos + Vector2(200, 0), "vel": Vector2.ZERO, "life": 5.0, "r": 5.0, "dmg": 1.0})
				_hit(s, e)
				ok = s.foe_shots[0].life == 0.0 and s.foe_shots[1].life > 0.0
			"scorch", "gleaning", "tailwind":
				for i in {"scorch": 5, "gleaning": 80, "tailwind": 9}[id]:
					var o := _foe(s, Vector2(100, 0), 1.0)
					_hit(s, o)
				ok = {"scorch": s.patches.size() == 1, "tailwind": _near(s.tailwind(), 1.24),
					"gleaning": s.gems.filter(func(g: Dictionary) -> bool: return g.has("mote")).size() == 2}[id]
				if id == "tailwind":
					_run(s, 3.2)
					ok = ok and s.tailwind() == 1.0
			"lastword":
				ok = _near(_hit(s, e), plain * 0.85)
				s.hp = 0.001
				ok = ok and _near(_hit(s, e), plain * 1.7)
			"relay":
				var o := _calm({"weapons": {"nova": 1, "meteor": 1}, "aug": {"nova": ["relay"]}})
				_foe(o, Vector2(60, 0))
				o.weapons[0].t = 0.0
				o.weapons[1].t = 5.0
				o.step(1.0 / 60.0, Vector2.ZERO)
				ok = o.weapons[1].t < 4.95
			"kingslayer":
				ok = _near(_hit(s, e), plain * 0.8)
				e.elite = "swift"
				ok = ok and _near(_hit(s, e), plain * 1.45)
			"aftershock":
				s._rebuild_grid()
				var o := _foe(s, Vector2(-60, 0), 1.0e6, 1.0)
				s._rebuild_grid()
				_hit(s, e)
				ok = o.hp < 1.0e6 and o.knock.length() > 50.0
			"twoedged":
				ok = _near(_hit(s, e), plain * 1.6) and _near(s._guarded(10.0), 11.2)
		_check(ok, "%s: %s" % [Deep.AUGMENTS[id].name, Deep.AUGMENTS[id].line])


func _cards() -> void:
	var early := Sim.new(_world, {}, 9)
	_check(early.options().all(func(o: Dictionary) -> bool: return Deep.opens(o.id) == 0), "the first planet offers only what it always did")
	var seen := {}
	var bad := []
	for leg in [0, 3, 6, 12]:
		for n in 60:
			var s := Sim.new(_world, {}, 100 + n)
			s.leg = leg
			for i in 45 + leg * 12:
				if i % 3 == 0:
					s.open_chest()
				else:
					s.level_up()
				for c: Dictionary in s.choices:
					var d := UiCards.describe(s, c)
					if d.name == "" or d.text == "" or not d.icon in View.ICONS:
						bad.append("%s %s" % [c.type, c.id])
					if c.type == "augment":
						seen[c.id] = true
						if not s.open_to(c.id) or c.weapon in Deep.AUGMENTS[c.id].get("not", []):
							bad.append("%s on %s at %d" % [c.id, c.weapon, leg])
				s.choose(s.rng.randi() % s.choices.size())
			var held: Array = []
			for w: Dictionary in s.weapons:
				held.append_array(w.get("aug", []))
			if held.size() > s.augment_room() or s.weapons.size() > s.weapon_slots() or s.passives.size() > s.passive_slots() or held.any(func(id: String) -> bool: return held.count(id) > 1):
				bad.append("leg %d holds %s" % [leg, held])
			var ids: Array = s.weapons.map(func(w: Dictionary) -> String: return w.id)
			if ids.any(func(id: String) -> bool: return ids.count(id) > 1):
				bad.append("twice the same %s" % [ids])
	_check(bad.is_empty(), "every card can be read, fits its weapon and keeps to the limits", str(bad.slice(0, 6)))
	_check(seen.size() == 16, "every augment is dealt sooner or later", str(Deep.AUGMENTS.keys().filter(func(id: String) -> bool: return not seen.has(id))))
	var s := _calm({"weapons": {"arc": 5, "nova": 2}, "aug": {"arc": ["brand"]}, "passives": {"focus": 1}})
	s.choices = [{"type": "evolve", "id": "glaive", "from": "arc", "lvl": 1}]
	s.choose(0)
	_check(s.augments("glaive") == ["brand"], "an evolution keeps the augment", str(s.weapons))
	s.mastery = {"nova": 3}
	s.choices = [{"type": "swap", "id": "breaker", "over": "nova", "kind": "weapon", "lvl": 2}]
	s.choose(0)
	_check(s.weapon("nova").is_empty() and s.weapon("breaker").lvl == 2 and s.mastery == {"breaker": 3}, "an exchange keeps the level and the mastery", "%s %s" % [s.weapons, s.mastery])


func _saved() -> void:
	var s := Sim.new(null, {}, 7, {"hero": "wanderer"})
	s.land(0)
	s.weapons = [{"id": "arc", "lvl": 4, "t": 0.0, "aug": ["brand", "relay"]}, {"id": "breaker", "lvl": 2, "t": 0.0}]
	s.passives = {"stillwater": 2}
	s.derive()
	var raw: Variant = JSON.parse_string(JSON.stringify(Checkpoint.pack(s)))
	var back := Checkpoint.restore(Checkpoint.read(raw), {})
	_check(back.augments("arc") == ["brand", "relay"] and back.weapon("breaker").lvl == 2 and back.passives == {"stillwater": 2}, "a save keeps augments and the new things", str(back.weapons))
	raw.weapons = [["arc", 4.0], ["nova", 2.0, ["nonsense", "brand", "brand", 5]]]
	back = Checkpoint.restore(Checkpoint.read(raw), {})
	_check(back.weapon("arc").lvl == 4 and back.augments("arc").is_empty() and back.augments("nova") == ["brand"], "an older save loads, and what makes no sense is dropped", str(back.weapons))


## The numbers on the cards of the pause screen are those of the fight.
func _shown() -> void:
	var off := []
	var kit := {"passives": {"focus": 3, "tempo": 2}}
	for id: String in Data.WEAPONS:
		var s := _calm({"weapons": {id: Data.WEAPONS[id].max}, "aug": {id: ["twoedged"]}, "passives": kit.passives})
		Proof.weapon(s, id)
		while Proof.weapon(s, id).is_empty():
			Proof.work(s, 50.0)
		var got := Proof.weapon(s, id)
		if got.blow <= 0.0 or got.second <= 0.0:
			off.append("%s shows nothing" % id)
	_check(off.is_empty(), "every weapon can be measured, each at its last level", str(off))
	# one that always deals the same: by hand
	var s := _calm({"weapons": {"lance": 6}, "passives": {"focus": 3}})
	while Proof.weapon(s, "lance").is_empty():
		Proof.work(s, 50.0)
	var e := _foe(s, Vector2(150, 0))
	var blow := 0.0
	for i in 300:
		s.crit = 0.0
		s.numbers.clear()
		s.step(1.0 / 60.0, Vector2.ZERO)
		for n: Dictionary in s.numbers:
			blow = n.v
	_check(blow == Proof.weapon(s, "lance").blow, "the damage shown is the damage dealt", "%s %s" % [blow, Proof.weapon(s, "lance")])
	_check(Proof.passive(s, "focus").has(["Damage", "100%", "136%"]), "and a discipline shows what it adds up to", str(Proof.passive(s, "focus")))


## Each of the things that protect must buy more blows, also far out where every blow is heavy.
func _worth() -> void:
	var blows := func(passives: Dictionary) -> int:
		var s := _calm({"weapons": {"lance": 1}, "passives": passives})
		s.leg = 9
		for i in 9:
			s.bosses_felled.append(Data.STAGES[i].boss)
		s.derive()
		s.hp = s.max_hp
		s.god = false
		for n in range(1, 40):
			s.inv = 0.0
			s.hurt_player(20.0)
			if s.hp <= 0.0 or s.ended:
				return n
		return 40
	var bare: int = blows.call({})
	_check(bare in [4, 5], "far out four or five heavy blows fell a hero with nothing to protect them", str(bare))
	_check(blows.call({"vitality": 5}) >= bare + 2, "five levels of health take two more", str(blows.call({"vitality": 5})))
	_check(blows.call({"stoneheart": 5}) >= bare + 1, "and so does a skin of stone, one more", str(blows.call({"stoneheart": 5})))


## A tyrant that has just fallen on this planet, with a champion long overdue.
func _won(planet: int, seed_value: int) -> Sim:
	var s := Sim.new(null, {}, seed_value, {})
	s.leg = planet
	s.land(planet)
	s.go(Planets.levels(planet).size() - 1)
	s.god = true
	s.chests_waiting = 0
	s.spawn_boss()
	s._elite_in = -1.0
	s._kill(s.boss)
	return s


func _after_the_win() -> void:
	var late := 0
	for i in 3:
		var s := _won(5, i + 1)
		for k in 120:
			s.step(1.0 / 60.0, Vector2.ZERO)
			s.choices = []
			late += s.enemies.filter(func(e: SimCore.Foe) -> bool: return e.elite != "").size()
	_check(late == 0, "no champion comes once the tyrant has fallen", str(late))
	var s := _won(5, 1)
	s.step(1.0 / 60.0, Vector2.ZERO)
	s.level_up()
	s.gate.hold = SimGoals.PASSING
	s._gate_step(1.0 / 60.0)
	_check(not s.ended and not s.choices.is_empty(), "the gate waits while there are cards to choose from")
	s.walk_on()  # as a blow does that would have felled the hero
	_check(s.ended and s.chests_waiting == 1, "cards nobody could choose from are dealt again", str(s.chests_waiting))


## The conductor keeps its distance, so walls get between it and the hero all the time.
func _steady() -> void:
	var s := Sim.new(null, {}, 5, {})
	s.leg = 10
	s.land(10)
	s.go(Planets.levels(10).size() - 1)
	s.god = true
	s.weapons = []
	s.lord_felled = true
	s.spawn_boss()
	var turns := 0
	var way := Vector2.ZERO
	var move := Vector2.ZERO
	for i in 60 * 40:
		s._spawn = -1.0e6
		s.choices = []
		var from := s.boss.pos
		if i % 6 == 0:
			move = Bot.move(s)
		s.step(1.0 / 60.0, move)
		var d := s.boss.pos - from
		if d.length() > 0.3 and d.length() < 60.0:
			turns += int(way != Vector2.ZERO and absf(way.angle_to(d)) > 1.6)
			way = d
	_check(turns < 20, "a tyrant does not shake at the corner of a wall", "%d turns in 40 seconds" % turns)
