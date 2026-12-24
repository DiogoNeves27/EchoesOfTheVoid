extends SceneTree
## What only the eight later heroes can do: every dash, trait and ultimate, and how each joins.
##   godot --headless --path . -s tools/test_cast.gd

const DT := 1.0 / 60.0
var _world: World
var _fails := 0
var _passes := 0


func _check(ok: bool, what: String, detail: String = "") -> void:
	print("%s  %s%s" % ["PASS" if ok else "FAIL", what, "" if detail == "" else "  (" + detail + ")"])
	_passes += int(ok)
	_fails += int(not ok)


func _calm(hero: String) -> Sim:
	seed(7)
	var s := Sim.new(_world, {}, 5, {"hero": hero})
	s.enemies.clear()
	s.events = []
	s.weapons = []
	s._formation_in = 1.0e6
	s._spawn = -1.0e6
	s._elite_in = 1.0e6
	s._urn_in = 1.0e6
	s._weather_in = 1.0e6
	s.inv = 0.0
	s.crit = 0.0
	return s


func _tough(s: Sim, off: Vector2) -> SimCore.Foe:
	var e := s.spawn_foe(s.brood.waves[0][0], s.pos + off)
	e.hp = 1.0e6
	e.max_hp = 1.0e6
	e.dmg = 0.0
	e.speed = 0.0
	return e


func _run(s: Sim, secs: float, way: Vector2 = Vector2.ZERO) -> void:
	for i in int(secs / DT):
		s.choices = []
		s.step(DT, way)


func _lost(e: SimCore.Foe) -> float:
	return e.max_hp - e.hp


func _fell(s: Sim, off: Vector2, n: int = 1) -> void:
	for i in n:
		s.hurt_foe(s.spawn_foe(s.brood.waves[0][0], s.pos + off), 1.0e9, s.pos, 0.0, "test")


func _initialize() -> void:
	_world = World.new()
	for id: String in More.CHARACTERS:
		_ultimate(id)
		_joins(id)
	_ilka()
	_dorn()
	_vesna()
	_ruun()
	_thessaly()
	_corvin()
	_lior()
	_solenne()
	print("RESULT  passed=%d failed=%d" % [_passes, _fails])
	quit(0 if _fails == 0 else 1)


func _ultimate(id: String) -> void:
	var s := _calm(id)
	s.god = true
	var foes := []
	for i in 6:
		foes.append(_tough(s, Vector2.from_angle(i * 1.05) * 110.0))
	s.reso = 100.0
	s.unleash()
	var h: Dictionary = s.hero
	var reigns: bool = s.reign_t > 0.0 and s.reso == 0.0
	if id == "corvin":
		s.weapons = [{"id": "lance", "lvl": 3, "t": 0.0}]
		var plain := _calm(id)
		plain.god = true
		plain.weapons = [{"id": "lance", "lvl": 3, "t": 0.0}]
		_tough(plain, Vector2(110, 0))
		_run(s, 5.0)
		_run(plain, 5.0)
		_check(reigns and s.damage_by.lance > plain.damage_by.lance * 1.5 and foes[0].slow > 0.0, h.ult_name + " hurries the weapons and slows the foes")
	else:
		_run(s, 7.5)
		var sum: float = foes.reduce(func(a: float, e: SimCore.Foe) -> float: return a + _lost(e), 0.0)
		_check(reigns and sum > 900.0 and sum < 9000.0 and s.reign_t == 0.0, "%s does its work and ends" % h.ult_name, "%.0f" % sum)
	_check(h.ult in Sfx.NAMES and id in View.SHEETS and ResourceLoader.exists("res://assets/art/%s.png" % id) and UiHeroes.SIGNS[id].all(func(n: String) -> bool: return n in View.ICONS), "%s has a picture, signs and a sound" % h.name)


func _joins(id: String) -> void:
	var file := "user://test_cast.json"
	DirAccess.remove_absolute(file)
	var save := Save.new(file)
	var need: String = Data.CHARACTERS[id].unlock
	var before := save.unlocked(id)
	var s := _calm("wanderer")
	if need.begins_with("free_"):
		save.stages[need.trim_prefix("free_")] = {"wins": 1, "best": 10}
	elif need == "boss12":
		for i in 12:
			save.stages[Data.STAGES[i].id] = {"wins": 1, "best": 10}
	else:
		var n := 0
		for i in 16:
			for l: Dictionary in Planets.levels(i):
				if n < 30:
					save.trails.get_or_add(Data.STAGES[i].id, {})[l.id] = [1, 9]
					n += 1
	save._award(s)
	save.hero = id
	save.write()
	_check(not before and save.unlocked(id) and Save.new(file).hero == id, "%s joins: %s" % [Data.CHARACTERS[id].name, Data.CHARACTERS[id].unlock_line])
	DirAccess.remove_absolute(file)


func _ilka() -> void:
	var s := _calm("ilka")
	var e := _tough(s, Vector2(60, 0))
	s.dash(Vector2.UP)
	_run(s, 0.1)
	_check(_lost(e) > 20.0 and s.dashes == 1, "Pirouette cuts whoever is near")
	_fell(s, Vector2(80, 0), 4)
	var danced := s.encore
	_fell(s, Vector2(500, 0), 2)
	_check(danced == 4 and s.encore == 4 and s._worked(e, 100.0, "lash") > 113.0, "Encore counts only what falls close by")
	_run(s, 6.0)
	_check(s.encore == 0, "and fades")


func _dorn() -> void:
	var s := _calm("dorn")
	var e := _tough(s, Vector2(90, 0))
	_run(s, 2.4)
	_check(_lost(e) > 20.0, "the ground shakes where Dorn stands")
	var hp := s.hp
	s.hurt_player(20.0)
	var still := hp - s.hp
	s = _calm("dorn")
	hp = s.hp
	s.hurt_player(20.0)
	_check(still < (hp - s.hp) * 0.7, "and blows do less", "%.1f" % still)
	e = _tough(s, Vector2(70, 0))
	s.dash(Vector2.RIGHT)
	_run(s, 0.3, Vector2.RIGHT)
	_check(_lost(e) > 40.0 and e.slow > 0.0, "Landslide breaks the ground")


func _vesna() -> void:
	var s := _calm("vesna")
	s.dash(Vector2.UP)
	s.step(DT, Vector2.ZERO)
	_check(s.shots.filter(func(q: Dictionary) -> bool: return q.kind == "hornet").size() == 7, "Scatter lets seven hornets go")
	_fell(s, Vector2(600, 0), 36)
	s.shots.clear()
	var e := _tough(s, Vector2(150, 0))
	_run(s, 5.0)
	_check(s.bees == 2 and _lost(e) > 20.0, "two bees join after 36 falls, and sting", "%.0f" % _lost(e))


func _ruun() -> void:
	var s := _calm("ruun")
	var small := _tough(s, Vector2(100, 0))
	small.hp = 500.0
	var big := _tough(s, Vector2(200, 0))
	_run(s, 0.6)
	_check(s.quarry == big and s._worked(big, 100.0, "lance") > 130.0 and s._worked(small, 100.0, "lance") < 110.0, "Ruun marks the toughest foe")
	s.dash(Vector2.LEFT)
	_run(s, 0.1)
	_check(_lost(big) > 80.0 and 500.0 - small.hp > 70.0, "Recoil goes through everyone in line")
	s.dashes = 0
	s.hurt_foe(big, 1.0e9, s.pos, 0.0, "test")
	_check(s.dashes == 1, "and a fallen quarry gives the dash back")


func _thessaly() -> void:
	var s := _calm("thessaly")
	_fell(s, Vector2(120, 0), 5)
	_check(s.seeds.size() == 1, "five falls leave a seed")
	var e := _tough(s, Vector2(150, 40))
	s.hp = 50.0
	s.regen = 0.0
	s.gems.clear()
	_run(s, 0.6)
	s.pos = s.seeds[0].pos
	_run(s, 0.05)
	_check(s.hp > 52.0 and _lost(e) > 40.0 and s.seeds.is_empty(), "it blooms, mends and bursts", "%.1f" % s.hp)
	e = _tough(s, Vector2(60, 0))
	s.dash(Vector2.RIGHT)
	_run(s, 0.6)
	_check(_lost(e) > 5.0 and e.slow > 0.0, "Seedfall holds and hurts")


func _corvin() -> void:
	var s := _calm("corvin")
	_run(s, 2.6)
	var then := s._was[0][0] as Vector2
	_run(s, 1.0, Vector2.RIGHT)
	var gone := s.pos.distance_to(then)
	s.hp = 40.0
	s.dash()
	_run(s, 0.05)
	_check(gone > 100.0 and s.pos.distance_to(then) < 20.0 and absf(s.hp - 58.0) < 1.0, "Rewind takes him back, and mends", "%.0f away, health %.0f" % [gone, s.hp])
	s.weapons = [{"id": "railbow", "lvl": 1, "t": 0.0, "hold": 0.0}]
	var e := _tough(s, Vector2(150, 0))
	s.hour = s.C.hour - 0.05
	_run(s, 0.15)
	_check(_lost(e) > 80.0 and s.hour < 1.0, "The Hour sets every weapon off")


func _lior() -> void:
	var s := _calm("lior")
	var hp := s.hp
	var e := _tough(s, Vector2(80, 0))
	_run(s, 0.05)
	hp = s.hp
	s.hurt_player(20.0)
	_check(s.hp == hp and s.glimmers == 0 and _lost(e) > 30.0, "a reflection takes the blow and shatters")
	s.inv = 0.0
	s.hurt_player(20.0)
	_check(s.hp < hp, "the next one lands")
	_run(s, 7.2)
	_check(s.glimmers == 1, "and another returns after seven seconds")
	var was := _lost(e)
	s.dash(Vector2.LEFT)
	_run(s, 1.0, Vector2.LEFT)
	_check(_lost(e) > was + 40.0, "Sleight leaves a double that cuts")


func _solenne() -> void:
	var s := _calm("solenne")
	s.regen = 0.0
	s.hp = 50.0
	var e := _tough(s, Vector2(100, 0))
	_run(s, 2.0)
	_check(s.hp > 51.5 and not s.night, "day mends")
	s.dash(Vector2.UP)
	_run(s, 0.1)
	_check(s.night and _lost(e) > 40.0 and s._worked(e, 100.0, "gong") > 130.0, "Umbral Step brings the night, and the night strikes harder")
	_run(s, 8.2)
	_check(not s.night, "which ends by itself")
