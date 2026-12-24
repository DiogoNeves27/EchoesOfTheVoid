class_name Save
extends RefCounted
## Relics, permanent upgrades and settings in one JSON file. A missing or damaged file starts fresh.

var path: String
var gold := 0
var wins := 0
var best := 0
var runs := 0
var perks := {}
var stages := {}  # id -> {"wins": n, "best": seconds}
var trails := {}  # planet -> {level: [times cleared, marks]}: the marks are Data.MARKS, added up
var bestiary := {}  # family of foes -> felled
var met := {}  # family -> [world, seed] of the last one felled, enough to draw it again
var achieved: Array = []
var heroes_won: Array = []
var total_kills := 0
var total_elites := 0
var hero := "wanderer"
var journeys := 0  # eight tyrants in one go: a whole arm of the galaxy
var grand := 0  # and all sixteen
var depth := 0  # the farthest world reached, 0..7
var seen := {"weapons": [], "artifacts": []}  # carried at least once
var arms := {}  # weapon -> levels won with it
## How the world is painted: as phones start, as PCs start, and with real light.
const PRESETS := [{"lighting": 0, "shadows": 1, "particles": 0, "weather": true, "after": true}, {"lighting": 0, "shadows": 1, "particles": 2, "weather": true, "after": true},
	{"lighting": 2, "shadows": 2, "particles": 2, "weather": true, "after": true}]
const SIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1080), Vector2i(2560, 1440), Vector2i(3440, 1440), Vector2i(3840, 2160)]  # of the window
const PACES := [60, 75, 90]  # steps of the fight in a second: as made, a quarter faster, half as fast again
const STEPS := {"speed": 2, "lighting": 2, "shadows": 2, "particles": 2, "limit": 3, "display": 2, "size": 7}  # the highest each goes; limit: 60, 120, 144, none
var crafts := {}  # hero -> levels won
var charts := {}  # planet -> {level: percent seen}
var paid: Array = []  # what is rewarded once and has been
var notices: Array = []  # to be told, not saved
var journey := {}  # a Checkpoint, when a journey is waiting to go on
var settings := {"music": 6, "sfx": 8, "speed": 0, "display": 0, "size": 0, "shake": true, "fps": false, "aim": true, "limit": 3, "vsync": true}.merged(PRESETS[0 if OS.has_feature("mobile") else 1])
var failed := false  # shown on screen so progress is never silently lost
var was_damaged := false


func _init(file: String = "user://save.json") -> void:
	path = file
	for p: Dictionary in Data.PERKS:
		perks[p.id] = 0
	if not FileAccess.file_exists(path):
		return
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK or not (parser.data is Dictionary):
		was_damaged = true
		DirAccess.copy_absolute(path, path + ".damaged")  # kept, in case it can be repaired by hand
		return
	var raw: Dictionary = parser.data
	gold = _whole(raw.get("gold"), 1000000000)
	wins = _whole(raw.get("wins"), 1000000000)
	best = _whole(raw.get("best"), 1000000000)
	runs = _whole(raw.get("runs"), 1000000000)
	var rp: Variant = raw.get("perks")
	for p: Dictionary in Data.PERKS:
		perks[p.id] = _whole(rp.get(p.id) if rp is Dictionary else null, p.max)
	var st: Variant = raw.get("stages")
	var bs: Variant = raw.get("bestiary")
	for info: Dictionary in Data.STAGES:
		if st is Dictionary and st.get(info.id) is Dictionary:
			stages[info.id] = {"wins": _whole(st[info.id].get("wins"), 1000000), "best": _whole(st[info.id].get("best"), 1000000)}
	if bs is Dictionary:
		for kind: String in Data.FOES.keys() + Data.OLD_FOES.keys():
			if bs.has(kind):
				var family: String = Data.OLD_FOES.get(kind, kind)
				bestiary[family] = bestiary.get(family, 0) + _whole(bs[kind], 1000000000)
	var tr: Variant = raw.get("trails")
	for i in Data.STAGES.size():
		var id: String = Data.STAGES[i].id
		if tr is Dictionary and tr.get(id) is Dictionary:
			for l: Dictionary in Planets.levels(i):
				var v: Variant = tr[id].get(l.id)
				if v is Array and v.size() == 2:
					trails.get_or_add(id, {})[l.id] = [_whole(v[0], 1000000), _whole(v[1], 31)]
	var mt: Variant = raw.get("met")
	if mt is Dictionary:
		for family: String in Data.FOES:
			var m: Variant = mt.get(family)
			if m is Array and m.size() == 2 and Brood.THEMES.has(m[0]):
				met[family] = [m[0], _whole(m[1], 0xffffffff)]
	for pair: Array in [["achieved", achieved, Data.ACHIEVEMENTS], ["heroes_won", heroes_won, Data.CHARACTERS]]:
		if raw.get(pair[0]) is Array:
			for id: Variant in raw[pair[0]]:
				if id is String and pair[2].has(id) and not pair[1].has(id):
					pair[1].append(id)
	var sn: Variant = raw.get("seen")
	for pair: Array in [["weapons", Data.WEAPONS], ["artifacts", Data.ARTIFACTS]]:
		if sn is Dictionary and sn.get(pair[0]) is Array:
			for id: Variant in sn[pair[0]]:
				if id is String and pair[1].has(id) and not seen[pair[0]].has(id):
					seen[pair[0]].append(id)
	Legacy.read(self, raw)
	total_kills = _whole(raw.get("total_kills"), 1000000000)
	total_elites = _whole(raw.get("total_elites"), 1000000000)
	if raw.get("hero") is String and unlocked(raw.hero):
		hero = raw.hero
	journeys = _whole(raw.get("journeys"), 1000000000)
	grand = _whole(raw.get("grand"), 1000000000)
	depth = _whole(raw.get("depth"), Data.STAGES.size() - 1)
	journey = Checkpoint.read(raw.get("journey"))
	var rs: Variant = raw.get("settings")
	if rs is Dictionary:
		for k: String in ["music", "sfx"]:
			if rs.get(k) is float or rs.get(k) is int:
				settings[k] = _whole(rs[k], 10)
		if rs.get("effects") is bool:  # what older saves had in place of the picture settings
			settings.particles = 2 if rs.effects else 0
		if rs.get("fullscreen") is bool:  # there was one kind, without borders
			settings.display = int(rs.fullscreen)
		for k: String in STEPS:
			if rs.get(k) is float or rs.get(k) is int:
				settings[k] = _whole(rs[k], STEPS[k])
		for k: String in ["shake", "fps", "aim", "weather", "after", "vsync"]:
			if rs.get(k) is bool:
				settings[k] = rs[k]


## Which preset the picture settings add up to, or -1.
func preset() -> int:
	for i in PRESETS.size():
		if PRESETS[i].keys().all(func(k: String) -> bool: return settings[k] == PRESETS[i][k]):
			return i
	return -1


static func _whole(v: Variant, top: int) -> int:
	if not (v is float or v is int) or is_nan(v) or is_inf(v):
		return 0
	return clampi(int(v), 0, top)


func write() -> void:
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null:
		failed = true
		return
	f.store_string(JSON.stringify({"gold": gold, "wins": wins, "best": best, "runs": runs, "perks": perks, "settings": settings,
		"stages": stages, "trails": trails, "bestiary": bestiary, "met": met, "achieved": achieved, "heroes_won": heroes_won,
		"total_kills": total_kills, "total_elites": total_elites, "hero": hero, "journeys": journeys, "grand": grand, "depth": depth, "seen": seen, "arms": arms, "crafts": crafts, "charts": charts, "paid": paid, "journey": journey}))
	f.close()
	failed = DirAccess.rename_absolute(path + ".tmp", path) != OK


func has_progress() -> bool:
	return runs > 0 or gold > 0 or wins > 0 or perks.values().any(func(v: int) -> bool: return v > 0)


## Whether a planet can be flown to: the first, and every one up to the planet after the last tyrant broken.
func reached(planet: int) -> bool:
	return planet <= depth or (planet > 0 and freed(planet - 1))


func freed(planet: int) -> bool:
	return stages.get(Data.STAGES[planet].id, {"wins": 0}).wins > 0


func visited(planet: int) -> bool:
	return stages.has(Data.STAGES[planet].id)


## [times cleared, marks] of one level.
func trail(planet: int, level: int) -> Array:
	return trails.get(Data.STAGES[planet].id, {}).get(Planets.levels(planet)[level].id, [0, 0])


## The third mark is a miniboss felled without a scratch (16; 8 is one felled at all). Files from when difficulty was chosen may hold 4 there, for Nightmare: it still counts.
static func marked(m: int, q: int) -> bool:
	return m & [1, 2, 20][q] != 0


## Different minibosses felled, out of one for every level.
func minibosses() -> int:
	var n := 0
	for levels: Dictionary in trails.values():
		n += levels.values().filter(func(t: Array) -> bool: return t[1] & 8 != 0).size()
	return n


## Marks earned on a planet, and how many there are to earn.
func marks(planet: int) -> Vector2i:
	var got := 0
	var all := Planets.levels(planet)
	for i in all.size():
		var m: int = trail(planet, i)[1]
		got += [0, 1, 2].filter(func(q: int) -> bool: return marked(m, q)).size()
	return Vector2i(got, all.size() * 3)


func levels_cleared(planet: int) -> int:
	return range(Planets.levels(planet).size()).filter(func(i: int) -> bool: return trail(planet, i)[0] > 0).size()


## Books what one level gave, as soon as it is over, so nothing is lost if the game closes later.
## Returns the achievements it earned.
func record_world(sim: Sim) -> Array:
	_tally(sim)
	depth = maxi(depth, sim.chapter)
	best = maxi(best, int(sim.total()))
	var entry: Dictionary = stages.get(sim.stage.id, {"wins": 0, "best": 0})
	entry.best = maxi(entry.best, int(sim.t))
	if sim.won and not sim.task.is_empty():
		var t: Dictionary = trails.get_or_add(sim.stage.id, {})
		var was: Array = t.get(sim.task.id, [0, 0])
		t[sim.task.id] = [was[0] + 1, was[1] | 1 | (2 if sim.lowest >= 0.6 else 0) | (8 if sim.lord_felled else 0) | (16 if sim.lord_clean else 0)]
	if sim.planet_won():
		depth = maxi(depth, mini(sim.chapter + 1, Data.STAGES.size() - 1))
		wins += 1
		entry.wins += 1
		if not heroes_won.has(sim.hero_id):
			heroes_won.append(sim.hero_id)
		if sim.arm_won():
			journeys += 1
		if sim.journey_won():
			grand += 1
	stages[sim.stage.id] = entry
	if not sim.won or sim.journey_won():
		runs += 1
		journey = {}
	var fresh := _award(sim, true)
	if sim.way_open:  # what comes after the win is counted on its own
		sim.world_kills = 0
		sim.world_elites = 0
		sim.world_felled = {}
	write()
	return fresh


func _tally(sim: Sim) -> void:
	gold += sim.world_gold
	total_kills += sim.world_kills
	total_elites += sim.world_elites
	for kind: String in sim.world_felled:
		bestiary[kind] = bestiary.get(kind, 0) + sim.world_felled[kind]
		met[kind] = sim.world_met.get(kind, [sim.stage.id, sim.world.home])


## What the hero did in a level after it was won and booked.
func record_rest(sim: Sim) -> Array:
	_tally(sim)
	Legacy.survey(self, sim)
	return _award(sim)


## Whether a hero may be played.
func unlocked(id: String) -> bool:
	return Data.CHARACTERS.has(id) and (not Data.CHARACTERS[id].has("unlock") or achieved.has(Data.CHARACTERS[id].unlock))


## Notes what the hero carries and pays out whatever has been earned by now.
func _award(sim: Sim, level_over := false) -> Array:
	for w: Dictionary in sim.weapons:
		var from := Data.EVOLUTIONS.filter(func(v: Dictionary) -> bool: return v.to == w.id)
		for id: String in [w.id] + from.map(func(v: Dictionary) -> String: return v.from):
			if not seen.weapons.has(id):
				seen.weapons.append(id)
	for id: String in sim.artifacts:
		if not seen.artifacts.has(id):
			seen.artifacts.append(id)
	var fresh := []
	var beaten: int = stages.values().filter(func(e: Dictionary) -> bool: return e.wins > 0).size()
	var is_evolved := func(id: String) -> bool: return Data.WEAPONS[id].get("evolved", false)
	var evolved: int = sim.weapons.filter(func(w: Dictionary) -> bool: return is_evolved.call(w.id)).size()
	var forms: int = seen.weapons.filter(is_evolved).size()
	var tyrant: bool = sim.planet_won()
	var boss_time: float = sim.t - sim.boss_at if tyrant else INF
	var earned := {"first": runs > 0, "slayer": total_kills >= 1500, "reaper": total_kills >= 20000, "boss1": beaten >= 1, "boss2": beaten >= 2, "boss3": beaten >= 3, "boss5": beaten >= 5, "boss8": beaten >= 8,
		"evolve": forms >= 1, "evolve3": evolved >= 3, "evolve8": forms >= 8, "weapons16": seen.weapons.size() - forms >= 16, "elite": total_elites >= 10, "shrine": sim.shrines_claimed > 0, "level30": sim.level >= 30,
		"untouched": sim.best_untouched >= 120.0, "nightmare": minibosses() >= 20, "roster": heroes_won.size() >= 2, "crew": heroes_won.size() >= 8,
		"depth5": depth >= 4 and visited(4) or sim.chapter == 4, "journey": journeys > 0, "journey3": minibosses() >= 52, "bond": not sim.bonds.is_empty(),
		"artifact": not seen.artifacts.is_empty(), "artifact12": seen.artifacts.size() >= 12, "close": tyrant and sim.hp <= sim.max_hp * 0.1, "swift": boss_time <= 20.0}
	var road := range(Data.STAGES.size())
	var seen_n := road.filter(visited).size()
	earned.merge({"mapped": seen_n >= 8, "mapped16": seen_n >= 16, "grand": grand > 0, "lords30": minibosses() >= 30, "boss12": beaten >= 12, "boss16": beaten >= 16,
		"crew16": heroes_won.size() >= 16, "weapons32": seen.weapons.size() - forms >= 32, "evolve16": forms >= 16, "artifact32": seen.artifacts.size() >= 32}, true)
	for i: int in road:
		earned["free_" + Data.STAGES[i].id] = freed(i)
	earned["levels25"] = road.reduce(func(a: int, i: int) -> int: return a + levels_cleared(i), 0) >= 25
	earned["thorough"] = road.any(func(i: int) -> bool: return levels_cleared(i) == Planets.levels(i).size())
	earned["marks60"] = road.reduce(func(a: int, i: int) -> int: return a + marks(i).x, 0) >= 60
	earned["detour"] = sim.won and sim.task.get("optional", false)
	for id: String in ["trial", "hunt", "titan", "star", "trade", "lord", "stray"]:
		earned[id] = sim.feats.has(id)
	Legacy.book(self, sim, level_over)
	var crests: int = road.filter(func(i: int) -> bool: return Legacy.crest(self, i)).size()
	var sets: int = range(Legacy.SETS.size()).filter(func(i: int) -> bool: return Legacy.whole(self, i)).size()
	earned.merge({"scholar": paid.filter(func(k: String) -> bool: return k.begins_with("study:")).size() >= 8, "adept": crafts.values().any(func(n: int) -> bool: return n >= Legacy.HEROES[2]),
		"armsmaster": arms.values().any(func(n: int) -> bool: return n >= Legacy.ARMS[4]), "crest1": crests >= 1, "crest8": crests >= 8, "crest16": crests >= 16,
		"survey10": Legacy.surveyed(self) >= 10, "survey40": Legacy.surveyed(self) >= 40, "set1": sets >= 1, "set8": sets >= Legacy.SETS.size(),
		"devout": perks.values().reduce(func(a: int, n: int) -> int: return a + n, 0) >= 25,
		"onearm": tyrant and sim.weapons.size() == 1, "glasswalk": tyrant and sim.artifacts.has("glass"), "flood": sim.world_kills >= 600,
		"ghost": sim.won and not sim.task.is_empty() and sim.wounds == 0, "miser": sim.motes >= 40, "hoard": sim.artifacts.size() >= 8,
		"surveyall": sim.ended and sim.seen_share() >= 0.97, "brink": sim.won and sim.hp < 5.0}, true)
	for id: String in Data.ACHIEVEMENTS:
		if id in ["heroes8", "heroes16"]:  # asked after every hero's own condition
			earned[id] = Data.CHARACTERS.keys().filter(func(h: String) -> bool: return Data.CHARACTERS[h].has("unlock") and achieved.has(Data.CHARACTERS[h].unlock)).size() >= (4 if id == "heroes8" else 12)
		if earned.get(id, false) and not achieved.has(id):
			achieved.append(id)
			gold += Data.ACHIEVEMENTS[id].relics
			fresh.append(id)
	return fresh


## Marks the place a journey can be taken up from: in space, on a planet's path, or where the hero came into a level.
## Returns the achievements getting there has earned.
func mark(sim: Sim) -> Array:
	journey = Checkpoint.pack(sim)
	if not sim.choices.is_empty():
		journey["relics_waiting" if sim.choice_kind == "artifact" else "chests_waiting"] += 1  # stands in for the gift or the cards not chosen yet
	if sim.phase != "space":
		depth = maxi(depth, journey.chapter)
	var fresh := _award(sim)
	write()
	return fresh


## Forgets relics, upgrades, heroes and records; settings stay.
func reset_progress() -> void:
	gold = 0
	wins = 0
	best = 0
	runs = 0
	stages = {}
	trails = {}
	bestiary = {}
	met = {}
	achieved.clear()
	heroes_won.clear()
	total_kills = 0
	total_elites = 0
	hero = "wanderer"
	journeys = 0
	grand = 0
	depth = 0
	journey = {}
	seen = {"weapons": [], "artifacts": []}
	arms = {}
	crafts = {}
	charts = {}
	paid = []
	for k: String in perks:
		perks[k] = 0
	write()


## Whether what an upgrade builds on has been bought.
func open_to(p: Dictionary) -> bool:
	return not p.has("needs") or perks[p.needs[0]] >= p.needs[1]


static func perk_cost(p: Dictionary, lvl: int) -> int:
	return p.cost * (lvl + 1) * (lvl + 2) / 2  # 1, 3, 6, 10, 15 times: a taste is cheap, the whole Sanctum is a long road


func buy(id: String) -> bool:
	for p: Dictionary in Data.PERKS:
		if p.id == id:
			var lvl: int = perks[id]
			if lvl >= p.max or not open_to(p) or gold < perk_cost(p, lvl):
				return false
			gold -= perk_cost(p, lvl)
			perks[id] = lvl + 1
			write()
			return true
	return false
