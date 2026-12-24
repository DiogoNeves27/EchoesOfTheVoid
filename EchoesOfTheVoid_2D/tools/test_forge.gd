extends SceneTree
## Every weapon, discipline, bond and artifact of the second half does something that can be measured, and has its picture and sound.
##   godot --headless --path . -s tools/test_forge.gd [-- --part=arms|rest]

const DT := 1.0 / 60.0
var _world: World
var _fails := 0
var _passes := 0


func _check(ok: bool, what: String, detail: String = "") -> void:
	print("%s  %s%s" % ["PASS" if ok else "FAIL", what, "" if detail == "" else "  (" + detail + ")"])
	_passes += int(ok)
	_fails += int(not ok)


func _calm(has: Dictionary = {}) -> Sim:
	seed(7)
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
	s.artifacts.assign(has.get("artifacts", []))
	for id: String in has.get("weapons", {}):
		s.weapons.append({"id": id, "lvl": has.weapons[id], "t": 0.1})
	s.derive()
	return s


func _tough(s: Sim, at: Vector2, walks: bool = false) -> SimCore.Foe:
	var e := s.spawn_foe(s.brood.waves[0][0], s.world.push_out(at, 13.0))
	e.hp = 1.0e6
	e.max_hp = 1.0e6
	e.dmg = 0.0
	if not walks:
		e.speed = 0.0
	return e


func _initialize() -> void:
	_world = World.new()
	var part := "all"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--part="):
			part = a.trim_prefix("--part=")
	if part in ["all", "arms"]:
		_tables()
		_arms()
	if part in ["all", "rest"]:
		_disciplines()
		_bonds()
		_artifacts()
	print("RESULT  passed=%d failed=%d" % [_passes, _fails])
	quit(0 if _fails == 0 else 1)


func _tables() -> void:
	_check(Data.WEAPONS.size() == 72 and Data.EVOLUTIONS.size() == 36 and Data.PASSIVES.size() == 36 and Data.BONDS.size() == 16 and Data.ARTIFACTS.size() == 32,
		"36 weapons, 36 evolutions, 36 disciplines, 16 bonds, 32 artifacts")
	var odd := []
	for id: String in Data.WEAPONS.keys() + Data.PASSIVES.keys() + Data.ARTIFACTS.keys():
		if not id in View.ICONS:
			odd.append("%s has no icon" % id)
	for table: Dictionary in [Data.WEAPONS, Data.PASSIVES]:
		for id: String in table:
			if table[id].levels.size() != table[id].max or table[id].levels.has(""):
				odd.append("%s has %d lines" % [id, table[id].levels.size()])
	var from := {}
	var with := {}
	for e: Dictionary in Data.EVOLUTIONS:
		from[e.from] = true
		with[e.with] = true
		if Data.WEAPONS[e.from].get("evolved", false) or not Data.WEAPONS[e.to].get("evolved", false):
			odd.append(str(e))
	for b: Dictionary in Data.BONDS:
		for side: Array in b.pair:
			for id: String in side:
				if not Data.WEAPONS.has(id):
					odd.append("%s names %s" % [b.id, id])
	var names := {}
	for table: Dictionary in [Data.WEAPONS, Data.PASSIVES, Data.ARTIFACTS]:
		for id: String in table:
			if names.has(table[id].name):
				odd.append("two things are called %s" % table[id].name)
			names[table[id].name] = true
	_check(odd.is_empty() and from.size() == 36 and with.size() == 36, "each has a picture, a name of its own and a line for every level; each weapon has a partner of its own", str(odd.slice(0, 5)))
	var icons := Image.load_from_file("res://assets/art/icons.png")
	_check(icons.get_width() == View.ICONS.size() * 24, "as many icons as names")
	_check(Sfx.NAMES.all(func(n: String) -> bool: return ResourceLoader.exists("res://assets/audio/%s.wav" % n)), "every sound is there")


func _arms() -> void:
	for id: String in More.WEAPONS:
		var most: int = Data.WEAPONS[id].max
		var last := 0.0
		var grows := true
		var heard := {}
		for lvl: int in [1, 3, 5, 8] if most > 1 else [1]:
			var s := _calm({"weapons": {id: lvl}})
			s.god = true
			for i in 12:
				_tough(s, s.pos + Vector2.from_angle(i * 0.7) * (55.0 + i * 16.0), true)
			for i in 60 * 10:
				s.step(DT, Vector2.from_angle(i * 0.05))
				for n: String in s.sounds:
					heard[n] = true
			var sum: float = s.damage_by.get(id, 0.0)
			grows = grows and sum > last * 0.95
			last = sum
		_check(last > 0.0 and grows, "%s fights, and better with each level" % Data.WEAPONS[id].name, "%.0f in 10 s at its best" % last)
		_check(["crack", "rush", "bash", "mortar", "burst", "frost", "thread", "flame", "build", "gong", "buzz", "quake", "mirror", "rail", "vine", "dice", "orb", "scythe"].any(func(n: String) -> bool: return heard.has(n)),
			"and it is heard")
	# leaving a level with everything lying about
	var s := _calm()
	for id: String in More.WEAPONS:
		s.weapons.append({"id": id, "lvl": 1, "t": 0.0})
	s.god = true
	for i in 12:
		_tough(s, s.pos + Vector2.from_angle(i * 0.7) * 120.0)
	for i in 240:
		s.step(DT, Vector2.RIGHT)
	s.enter(_world)
	_check(s.weapons.all(func(w: Dictionary) -> bool: return w.size() == 3), "what weapons left lying about stays behind")
	for i in 60:
		s.step(DT, Vector2.RIGHT)


## Damage dealt in some seconds by a common set of weapons.
func _sum(has: Dictionary, moves: bool, far: float, secs: float = 8.0, prepare: Callable = Callable()) -> float:
	if not has.has("weapons"):
		has.weapons = {"lance": 3, "arc": 5, "drone": 3}
	var s := _calm(has)
	s.god = true
	for i in 6:
		_tough(s, s.pos + Vector2.from_angle(i * 1.05) * far)
	if prepare.is_valid():
		prepare.call(s)
	for i in int(secs * 60):
		s.gems.clear()
		s.choices = []
		s.step(DT, Vector2.from_angle(i * 0.12) if moves else Vector2.ZERO)
	var out := 0.0
	for id: String in s.damage_by:
		if id != "test":
			out += s.damage_by[id]
	return out


func _blow(has: Dictionary, dmg: float, still: float = 0.0) -> float:
	var s := _calm(has)
	s.still_t = still
	s.hp = s.max_hp
	s.hurt_player(dmg)
	return s.max_hp - s.hp


func _more(id: String, a: float, b: float, by: float = 1.02) -> void:
	_check(b > a * by, "%s does what it says" % (Data.PASSIVES[id].name if Data.PASSIVES.has(id) else Data.ARTIFACTS[id].name), "%.2f against %.2f" % [b, a])


func _disciplines() -> void:
	for id: String in ["thorns", "kinship", "closeness"]:
		_more(id, _sum({}, false, 40.0), _sum({"passives": {id: 3}}, false, 40.0))
	_more("farsight", _sum({"weapons": {"lance": 3}}, false, 300.0), _sum({"weapons": {"lance": 3}, "passives": {"farsight": 3}}, false, 300.0), 1.1)
	for id: String in ["quickdraw", "kindling"]:
		_more(id, _sum({}, true, 90.0), _sum({"passives": {id: 3}}, true, 90.0))
	_more("stoneheart", _blow({"passives": {"stoneheart": 5}}, 20.0), _blow({}, 20.0), 1.3)
	_more("vigil", _blow({"passives": {"vigil": 5}}, 20.0, 1.0), _blow({}, 20.0, 1.0), 1.3)
	var got := []
	for lvl in [0, 3]:
		var s := _calm({"passives": {"wisdom": lvl, "fortune": lvl, "swiftdash": lvl, "wrath": lvl, "bounty": lvl, "secondwind": lvl, "gluttony": lvl, "frostbite": lvl}})
		s.hp = 20.0
		s.gems = [{"pos": s.pos, "v": 0, "heal": 20.0, "fly": 0.0}]
		s.step(DT, Vector2.ZERO)
		var healed := s.hp
		s.dashes = 0
		s.hurt_player(3.0)
		var dashes := s.dashes
		for i in 10:
			s.hurt_foe(s.spawn_foe(s.brood.waves[0][0], s.pos + Vector2(700, 0)), 1.0e9, s.pos, 0.0, "test")
		var e := _tough(s, s.pos + Vector2(400, 0))
		var full := s.reso
		s.hurt_foe(e, 100.0, s.pos, 0.0, "ultimate")
		var ult := e.max_hp - e.hp
		var slowed := false
		for i in 200:
			s.hurt_foe(e, 1.0, s.pos, 0.0, "test")
			slowed = slowed or e.slow > 0.0
		var learnt := s._learnt
		s.learn(100) if s.has_method("learn") else null
		got.append({"bounty": healed, "secondwind": float(dashes), "wrath": ult, "reso": full, "frostbite": float(slowed), "swiftdash": 10.0 - s.dash_cooldown(), "fortune": s.crit, "feast": float(s.feast.size()), "learnt": s._learnt - learnt})
	for id: String in ["bounty", "secondwind", "wrath", "frostbite", "swiftdash", "fortune"]:
		_more(id, got[0][id], got[1][id])
	_check(got[1].reso > got[0].reso, "Deep Wrath fills the ultimate faster")
	_more("gluttony", got[0].feast, got[1].feast)
	var feast := func(s: Sim) -> void:
		for i in 30:
			s.feast.append(s.t + 8.0)
	_more("gluttony", _sum({}, true, 90.0), _sum({"passives": {"gluttony": 5}}, true, 90.0, 8.0, feast), 1.1)
	var xp := []
	for lvl in [0, 5]:
		var s := _calm({"passives": {"wisdom": lvl}})
		s.level = 30
		for i in 20:
			s.gems.append({"pos": s.pos, "v": 5, "heal": 0.0, "fly": 0.0})
		s.step(DT, Vector2.ZERO)
		xp.append(float(s.xp))
	_more("wisdom", xp[0], xp[1])


func _bonds() -> void:
	for b: Dictionary in More.BONDS:
		if b.id == "longshot":  # pairs are rare, so what they add drowns in the luck of the dice: look at the bow itself
			var drawn := []
			for joined in [false, true]:
				var s := _calm({"weapons": {"dice": 5, "railbow": 5}})
				if not joined:
					s.bonds.clear()
				s.god = true
				_tough(s, s.pos + Vector2(120, 0))
				s.step(DT, Vector2.ZERO)  # so the foe is known to be there
				var bow: Dictionary = s.weapon("railbow")
				var got := [0, 0]  # pairs, and those that drew the bow
				for i in 200:
					bow.hold = 0.0
					s.fx.clear()
					s.weapon("dice").t = 0.0
					s._dice(s.weapon("dice"), DT)
					if s.fx.any(func(x: Dictionary) -> bool: return x.type == "dice" and x.pair):
						got[0] += 1
						got[1] += int(bow.hold == 1.0)
				drawn.append(got)
			_check(drawn[0][0] > 10 and drawn[0][1] == 0 and drawn[1][0] > 10 and drawn[1][1] == drawn[1][0], "%s: a pair draws the railbow at once" % b.name, str(drawn))
			continue
		var sums := []
		for joined in [false, true]:
			var s := _calm({"weapons": {b.pair[0][0]: 5, b.pair[1][0]: 5}})
			if joined and not s.bonds.has(b.id):
				sums = [1.0, 0.0]
				break
			if not joined:
				s.bonds.clear()
			s.god = true
			for i in 10:
				var e := _tough(s, s.pos + Vector2.from_angle(i * 0.66) * (70.0 + i * 12.0), true)
				if b.id == "reaping":
					e.hp = e.max_hp * 0.2
			var gone := 0.0
			for i in 60 * 14:
				s.step(DT, Vector2.from_angle(i * 0.05))
			for e: SimCore.Foe in s.enemies:
				gone += e.max_hp - e.hp
			sums.append(s.damage_by.values().reduce(func(x: float, y: float) -> float: return x + y, 0.0))
		_check(sums[1] > sums[0] * 1.02, "%s joins two weapons and shows" % b.name, "%.0f against %.0f" % [sums[1], sums[0]])


func _artifacts() -> void:
	for id: String in ["candle", "drum", "ring", "lens"]:
		_more(id, _sum({}, false, 60.0), _sum({"artifacts": [id]}, false, 60.0))
	var dashing := func(s: Sim) -> void: s.spur_t = 8.0 if s.artifacts.has("spurs") else 0.0
	_more("spurs", _sum({}, false, 60.0), _sum({"artifacts": ["spurs"]}, false, 60.0, 8.0, dashing), 1.1)
	var burnt := []
	for has: Array in [[], ["wick"]]:
		var s := _calm({"artifacts": has})
		var e := _tough(s, s.pos + Vector2(200, 0))
		s._ignite(e, 10.0, "burning")
		for i in 60 * 8:
			s.step(DT, Vector2.ZERO)
		burnt.append(e.max_hp - e.hp)
	_more("wick", burnt[0], burnt[1], 1.7)
	_more("thimble", _blow({"artifacts": ["thimble"]}, 20.0), _blow({}, 20.0))
	_more("hermit", _blow({"artifacts": ["hermit"]}, 20.0, 1.0), _blow({}, 20.0, 1.0))
	_check(_blow({"artifacts": ["mask"]}, 20.0) == 0.0, "Paper Mask takes the first blow")
	var masked := _calm({"artifacts": ["mask"]})
	for i in 4:
		masked.inv = 0.0
		masked.hurt_player(10.0)
	_check(masked.hp < masked.max_hp and masked.hp > masked.max_hp - 12.0, "and only three of them")
	var plain := _calm()
	var one := func(id: String) -> Sim: return _calm({"artifacts": [id]})
	_check(one.call("hook").pull > plain.pull * 2.0, "Angler's Hook pulls from afar")
	_check(one.call("toss").crit > plain.crit, "Two-Headed Coin finds more openings")
	_check(one.call("feather").spd_mul > plain.spd_mul, "Grey Feather quickens")
	_check(one.call("sandal").dash_max() == plain.dash_max() + 1, "Spare Sandal gives a dash")
	var healed := []
	for id: String in ["chalice", "salve"]:
		var s: Sim = one.call(id)
		s.hp = 10.0
		s.gems = [{"pos": s.pos, "v": 0, "heal": 10.0, "fly": 0.0}] if id == "salve" else []
		for i in 120:
			s.step(DT, Vector2.ZERO)
		healed.append(s.hp)
	_check(healed[0] > 13.0 and healed[1] > 29.0, "Cracked Chalice and Bitter Salve mend", str(healed))
	var key: Sim = one.call("key")
	_check([key.chest_worth(), key.chest_worth(), key.chest_worth()] == [1, 1, 2] and plain.chest_worth() == 1, "Skeleton Key opens every third chest twice")
	var oath: Sim = one.call("oath")
	oath.reso = 0.0
	oath.enter(_world)
	_check(oath.reso == 100.0, "Broken Oath starts each level ready")
	var dealt := []
	for id: String in ["", "tooth"]:
		var s := _calm({"artifacts": [id] if id != "" else []})
		var e := _tough(s, s.pos + Vector2(200, 0))
		e.ai = "lord"
		s.crit = 0.0
		s.hurt_foe(e, 100.0, s.pos, 0.0, "lance")
		dealt.append(e.max_hp - e.hp)
	_more("tooth", dealt[0], dealt[1], 1.2)
	var seen := []
	for id: String in ["", "atlas", "compass"]:
		var s := _calm({"artifacts": [id] if id != "" else []})
		s.enter(_world)
		seen.append(s.explored_n)
	_check(seen[1] > seen[0] * 2, "Torn Atlas uncovers twice as far", str(seen))
	_check(one.call("compass").charted(Vector2(6000, 4600)) and not plain.charted(Vector2(6000, 4600)), "Bent Compass knows the way")
