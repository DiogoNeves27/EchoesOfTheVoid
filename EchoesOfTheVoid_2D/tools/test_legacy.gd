extends SceneTree
## What outlasts a journey: the Sanctum, mastery, research, surveys, crests, collections, and the files they are kept in.
##   godot --headless --path . -s tools/test_legacy.gd

const DT := 1.0 / 60.0
const FILE := "user://test_legacy.json"
var _world: World
var _fails := 0
var _passes := 0


func _check(ok: bool, what: String, detail: String = "") -> void:
	print("%s  %s%s" % ["PASS" if ok else "FAIL", what, "" if detail == "" else "  (" + detail + ")"])
	_passes += int(ok)
	_fails += int(not ok)


func _calm(perks: Dictionary = {}, hero: String = "wanderer") -> Sim:
	seed(3)
	var s := Sim.new(_world, perks, 5, {"hero": hero})
	s.enemies.clear()
	s.gems.clear()
	s._formation_in = 1.0e6
	s._spawn = -1.0e6
	s._elite_in = 1.0e6
	s._urn_in = 1.0e6
	s._weather_in = 1.0e6
	s.inv = 0.0
	return s


func _tough(s: Sim, off: Vector2) -> SimCore.Foe:
	var e := s.spawn_foe(s.brood.waves[0][0], s.pos + off)
	e.hp = 1.0e6
	e.max_hp = 1.0e6
	e.dmg = 0.0
	e.speed = 0.0
	return e


## One number for what an upgrade changes, taken from the rules themselves.
func _worth(id: String, lvl: int) -> float:
	var s := _calm({id: lvl} if lvl > 0 else {})
	match id:
		"hearty": return s.max_hp
		"sharp": return s.dmg_mul
		"quick": return s.spd_mul
		"reach": return s.pull
		"fleet": return -s.dash_cooldown()
		"fate": return s.rerolls + s.banishes
		"cadence": return -s.cd_mul
		"edge": return s.crit
		"breadth": return s.area
		"nature": return s.weapons[0].lvl
		"sinew": return s.regen
		"purse": return s.motes
		"prelude": return s.chests_waiting
		"heirloom": return s.relics_waiting
		"kindled": return s.reso
		"friends": return -s.price("artifact")
		"balm": return s.mending()
		"bane":
			var e := _tough(s, Vector2(200, 0))
			e.elite = "swift"
			s.crit = 0.0
			s.hurt_foe(e, 1000.0, s.pos, 0.0, "test")
			return e.max_hp - e.hp
		"layers":
			s.hurt_player(10.0)
			return s.hp
		"medic":
			s.hp = 10.0
			s.task = {"id": "x", "name": "x", "kind": "hunt", "count": 1}
			s.camp()
			return s.hp
		"lastlight":
			s.hp = 1.0
			s.hurt_player(20.0)
			return s.hp
		"slip":
			s.dash(Vector2.UP)
			return s.inv
		"footing":
			s.chill = 2.0
			s.jammed = 2.0
			for i in 60:
				s.step(DT, Vector2.ZERO)
			return -s.chill - s.jammed
		"wellspring":
			for i in 10:
				s.hurt_foe(s.spawn_foe(s.brood.waves[0][0], s.pos + Vector2(200, 0)), 1.0e9, s.pos, 0.0, "test")
			return s.reso
		"sense":
			s.world_kills = 3000
			s.end_run(false)
			return s.world_gold
		"eye":
			s._forget()
			return s.explored_n
		"student":
			s._learnt = 0.0
			s.xp = 0
			s.learn(1000.0)
			return s.xp
		"beacon2":
			var n := 0
			for i in 6:
				n += Sim.new(World.new("ruins", 20 + i, Planets.levels(0)[1]), {id: lvl}, 5).events.size()
			return n
		"bounties":
			var e := _tough(s, Vector2(300, 0))
			e.elite = "swift"
			e.hp = 1.0
			s.gems.clear()
			s.hurt_foe(e, 1.0e9, s.pos, 0.0, "test")
			return s.gems.filter(func(g: Dictionary) -> bool: return g.has("mote")).size()
		"fresh":
			s.rest()
			return s.rerolls + s.banishes
	return NAN


func _initialize() -> void:
	_world = World.new()
	_sanctum()
	_shop()
	_mastery()
	_records()
	_files()
	DirAccess.remove_absolute(FILE)
	print("RESULT  passed=%d failed=%d" % [_passes, _fails])
	quit(0 if _fails == 0 else 1)


func _sanctum() -> void:
	_check(Data.PERKS.size() == 30 and range(5).all(func(w: int) -> bool: return Data.PERKS.filter(func(p: Dictionary) -> bool: return p.wing == w).size() == 6), "30 upgrades on five pages of six")
	for p: Dictionary in Data.PERKS:
		var steps := []
		for l in p.max + 1:
			steps.append(_worth(p.id, l))
		var grows := range(p.max).all(func(l: int) -> bool: return steps[l + 1] > steps[l])
		_check(grows and p.id in View.ICONS and p.desc.length() < 60, "%s: every level counts" % p.name, str(steps))
	var full := {}
	for p: Dictionary in Data.PERKS:
		full[p.id] = p.max
	var a := _calm()
	var b := _calm(full)
	var hit := b.dmg_mul * (1.0 + b.crit) / b.cd_mul / (a.dmg_mul * (1.0 + a.crit) / a.cd_mul)
	_check(hit < 1.75 and b.max_hp < a.max_hp * 1.8, "all of it together does not end the difficulty", "strikes %.2f times as hard, health %.0f to %.0f" % [hit, a.max_hp, b.max_hp])


func _shop() -> void:
	DirAccess.remove_absolute(FILE)
	var save := Save.new(FILE)
	save.gold = 1000000
	_check(not save.buy("edge") and save.gold == 1000000, "a locked upgrade cannot be bought, whatever the purse")
	save.buy("sharp")
	save.buy("sharp")
	_check(save.buy("edge") and Save.new(FILE).perks.edge == 1, "it opens once what it builds on is there, and is kept")
	for turn in 40:
		for p: Dictionary in Data.PERKS:
			save.buy(p.id)
	_check(Data.PERKS.all(func(p: Dictionary) -> bool: return save.perks[p.id] == p.max), "every upgrade can be reached in the end", "%d relics for all of it" % (1000000 - save.gold))
	save.gold = 0
	save.perks.hearty = 0
	_check(not save.buy("hearty") and save.gold == 0, "nothing without relics")


func _won(save: Save, s: Sim, task: Dictionary, boss: bool) -> Array:
	s.task = task
	if boss:
		s.spawn_boss()
	else:
		s.lord_felled = true
	s.end_run(true)
	return save.record_world(s)


func _mastery() -> void:
	DirAccess.remove_absolute(FILE)
	var save := Save.new(FILE)
	for i in 5:
		var s := _calm()
		_won(save, s, Planets.levels(0)[0], false)
		s.camp()
		for halt in 3:  # what the game does between levels, as often as it likes
			save.mark(s)
	_check(save.crafts.wanderer == 5 and save.arms.arc == 5 and Legacy.gifts(save).heroes.wanderer == 1 and Legacy.gifts(save).arms.arc == 1 and Legacy.gifts(save).arms.glaive == 1, "a hero and a weapon grow with every level won, and the evolution with its weapon", str(save.arms))
	_check(save.notices.any(func(n: Dictionary) -> bool: return n.title.contains("Known")), "and it is said")
	var plain := _calm()
	var known := _calm(Legacy.gifts(save))
	_check(known.max_hp == plain.max_hp + 3.0 and known.dmg_mul > plain.dmg_mul, "a known hero is a little stronger")
	var family: String = plain.brood.foes[plain.brood.waves[0][0]].get("family", plain.brood.waves[0][0])
	var hits := []
	for seen: int in [0, 150, 600]:
		save.bestiary[family] = seen
		var s := _calm(Legacy.gifts(save))
		s.crit = 0.0
		var e := _tough(s, Vector2(200, 0))
		s.hurt_foe(e, 1000.0, s.pos, 0.0, "test")
		hits.append(e.max_hp - e.hp)
	_check(absf(hits[1] / hits[0] - 1.04) < 0.005 and absf(hits[2] / hits[0] - 1.08) < 0.005, "studied creatures are hit harder", str(hits))
	save._award(plain)
	var gold := save.gold
	save._award(plain)
	_check(save.paid.has("study:" + family) and save.gold == gold, "full study pays once")


func _records() -> void:
	DirAccess.remove_absolute(FILE)
	var save := Save.new(FILE)
	var s := _calm()
	s.explored.fill(1)
	_won(save, s, Planets.levels(0)[0], false)
	_check(save.charts.ruins[Planets.levels(0)[0].id] == 100 and Legacy.surveyed(save) == 1 and save.achieved.has("surveyall") and Legacy.charted(save, 0) > 0, "a level seen whole is surveyed, paid and remembered")
	s = _calm()
	_check(s.seen_share() < 0.2, "a level just entered is not", "%.2f" % s.seen_share())
	for l: Dictionary in Planets.levels(0):
		_check(not Legacy.crest(save, 0), "no crest before %s" % l.name)
		_won(save, _calm(), l, l.kind == "boss")
	_check(Legacy.crest(save, 0) and save.achieved.has("crest1") and Legacy.gifts(save).crests == 1, "a planet cleared to the last level gives its crest")
	_check(_calm(Legacy.gifts(save)).max_hp >= _calm().max_hp + 2.0, "and the crest two points of health")
	var all := []
	for set_: Dictionary in Legacy.SETS:
		all.append_array(set_.of)
	all.sort()
	var ids := Data.ARTIFACTS.keys()
	ids.sort()
	_check(all == ids, "every artifact belongs to one collection")
	s = _calm()
	s.artifacts.assign(Legacy.SETS[0].of)
	save._award(s)
	_check(save.achieved.has("set1") and Legacy.gifts(save).sets == 1 and _calm(Legacy.gifts(save)).motes == 1, "a whole collection starts a journey with a mote")
	for id: String in ["scholar", "onearm", "glasswalk", "flood", "ghost", "miser", "hoard", "brink"]:
		_check(Data.ACHIEVEMENTS.has(id), "there is a %s" % id)
	s = _calm()
	s.world_kills = 600
	s.motes = 40
	s.artifacts.assign(Data.ARTIFACTS.keys().slice(0, 8))
	s.wounds = 0
	s.hp = 3.0
	_won(save, s, Planets.levels(0)[0], false)
	_check(["flood", "miser", "hoard", "ghost", "brink"].all(save.achieved.has), "hidden challenges are noticed")
	s = _calm()
	s.artifacts.assign(["glass"])
	_won(save, s, Planets.levels(0)[-1], true)
	_check(save.achieved.has("onearm") and save.achieved.has("glasswalk"), "those before a throne too")


func _files() -> void:
	var f := FileAccess.open(FILE, FileAccess.WRITE)
	f.store_string('{"gold": 731, "wins": 9, "perks": {"hearty": 5, "sharp": 2, "fate": 1}, "stages": {"ruins": {"wins": 2, "best": 400}}, "bestiary": {"husk": 40}, "achieved": ["first"]}')
	f.close()
	var old := Save.new(FILE)
	_check(old.gold == 731 and old.perks.hearty == 5 and old.perks.edge == 0 and old.arms.is_empty() and old.freed(0) and old.unlocked("wanderer"), "a file from before all this keeps everything")
	old.write()
	_check(Save.new(FILE).gold == 731, "and is written anew without loss")
	f = FileAccess.open(FILE, FileAccess.WRITE)
	f.store_string('{"gold": 5, "arms": {"arc": -4, "nonsense": 3, "nova": "x"}, "crafts": [1], "charts": {"ruins": {"%s": 900, "x": 3}}, "paid": [3, "crest:ruins", "crest:ruins"]}' % Planets.levels(0)[0].id)
	f.close()
	var bad := Save.new(FILE)
	_check(bad.arms == {"arc": 0, "nova": 0} and bad.crafts.is_empty() and bad.charts.ruins == {Planets.levels(0)[0].id: 100} and bad.paid == ["crest:ruins"], "nonsense in it is cleaned", str([bad.arms, bad.charts, bad.paid]))
	bad.reset_progress()
	_check(Save.new(FILE).paid.is_empty() and Save.new(FILE).arms.is_empty(), "erasing the progress erases this too")
	var s := _calm({"purse": 3, "lastlight": 1})
	s.phase = "path"
	s.last_light = 1
	s.motes = 2
	var r := Checkpoint.restore(Checkpoint.read(JSON.parse_string(JSON.stringify(Checkpoint.pack(s)))), {"purse": 3, "lastlight": 1, "prelude": 2})
	_check(r.motes == 2 and r.last_light == 1 and r.chests_waiting == 0, "a journey taken up again is not given its first gifts twice")
