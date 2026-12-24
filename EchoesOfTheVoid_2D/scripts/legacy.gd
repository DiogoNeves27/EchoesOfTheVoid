class_name Legacy
## What outlasts a journey besides relics: how well a hero and a weapon are known, what was learnt of every creature,
## how much of each level was seen, the crests of planets finished to the last level, and collections of artifacts.

const WINGS := ["Arms", "Body", "Stride", "Fortune", "Rift"]
const ARMS := [3, 10, 25, 50, 100]  # levels won with a weapon, a tyrant counting three, for each rank
const HEROES := [5, 15, 40, 80, 150]
const STUDY := [25, 150, 600]  # creatures of a family felled
const RANKS := ["New", "Known", "Practised", "Trusted", "Renowned", "Legend"]
const CHARTED := 80  # percent of a level seen that counts as surveyed

const SETS := [
	{"name": "The Regalia", "of": ["glass", "ring", "chalice", "stone"]},
	{"name": "Wayfarer's Kit", "of": ["compass", "atlas", "boots", "sandal"]},
	{"name": "Gambler's Pocket", "of": ["toss", "key", "scale", "bell"]},
	{"name": "Keeper of Lights", "of": ["lantern", "wick", "candle", "moons"]},
	{"name": "The Night Watch", "of": ["hourglass", "oath", "ledger", "mask"]},
	{"name": "Hunter's Belt", "of": ["tooth", "hook", "spurs", "seed"]},
	{"name": "The Quiet Shelf", "of": ["hermit", "salve", "thimble", "ash"]},
	{"name": "Odds and Ends", "of": ["drum", "feather", "lens", "knot"]},
]


static func rank(points: int, steps: Array) -> int:
	return steps.filter(func(n: int) -> bool: return points >= n).size()


## The weapon an evolution grew from: both are known as one.
static func base(id: String) -> String:
	for v: Dictionary in Data.EVOLUTIONS:
		if v.to == id:
			return v.from
	return id


static func crest(save: Save, planet: int) -> bool:
	return save.paid.has("crest:" + Data.STAGES[planet].id)


static func whole(save: Save, i: int) -> bool:
	return SETS[i].of.all(func(id: String) -> bool: return save.seen.artifacts.has(id))


## Everything a journey starts with: the Sanctum, and what the hero, the weapons and the creatures have taught.
static func gifts(save: Save) -> Dictionary:
	var out := save.perks.duplicate()
	out.arms = {}
	for id: String in save.arms:
		var n := rank(save.arms[id], ARMS)
		out.arms[id] = n
		for v: Dictionary in Data.EVOLUTIONS:
			if v.from == id:
				out.arms[v.to] = n
	out.heroes = {}
	for id: String in save.crafts:
		out.heroes[id] = rank(save.crafts[id], HEROES)
	out.study = {}
	for id: String in save.bestiary:
		out.study[id] = rank(save.bestiary[id], STUDY)
	out.crests = range(Data.STAGES.size()).filter(func(i: int) -> bool: return crest(save, i)).size()
	out.sets = range(SETS.size()).filter(func(i: int) -> bool: return whole(save, i)).size()
	return out


## Pays once for a thing, and says so.
static func _pay(save: Save, key: String, relics: int, title: String, line: String) -> void:
	if save.paid.has(key):
		return
	save.paid.append(key)
	save.gold += relics
	save.notices.append({"title": title, "line": "%s. %d relics" % [line, relics]})


static func _tell(save: Save, key: String, title: String, line: String) -> void:
	if not save.paid.has(key):
		save.paid.append(key)
		save.notices.append({"title": title, "line": line})


## After a level, and again at every halt.
static func book(save: Save, sim: Sim, level_over: bool) -> void:
	if level_over and sim.won:
		var n := 3 if sim.planet_won() else 1
		var was := rank(save.crafts.get(sim.hero_id, 0), HEROES)
		save.crafts[sim.hero_id] = save.crafts.get(sim.hero_id, 0) + n
		var now := rank(save.crafts[sim.hero_id], HEROES)
		if now > was:
			save.notices.append({"title": "%s: %s" % [Data.CHARACTERS[sim.hero_id].name, RANKS[now]], "line": "+3 maximum health and +1% damage with this hero", "hero": sim.hero_id})
		for id: String in sim.weapons.map(func(w: Dictionary) -> String: return base(w.id)):
			was = rank(save.arms.get(id, 0), ARMS)
			save.arms[id] = save.arms.get(id, 0) + n
			now = rank(save.arms[id], ARMS)
			if now > was:
				save.notices.append({"title": "%s: %s" % [Data.WEAPONS[id].name, RANKS[now]], "line": "This weapon hits 2% harder for good"})
	if level_over:
		survey(save, sim)
	for id: String in save.bestiary:
		if Data.FOES.has(id) and save.bestiary[id] >= STUDY[2]:
			_pay(save, "study:" + id, 15, "Fully studied: " + Data.FOES[id].name, "You hit them 8% harder")
	for i in SETS.size():
		if whole(save, i):
			_pay(save, "set:%d" % i, 60, SETS[i].name, "Collection complete. Every journey starts with one more mote")
	for i in Data.STAGES.size():
		var all := Planets.levels(i)
		if save.freed(i) and save.levels_cleared(i) == all.size() and range(all.size()).all(func(l: int) -> bool: return all[l].kind == "boss" or save.trail(i, l)[1] & 8 != 0):
			_pay(save, "crest:" + Data.STAGES[i].id, 100 + 10 * i, "Crest of " + Data.STAGES[i].name, "Every level and miniboss beaten. +2 maximum health for good")


## How much of this level has been seen, and what that pays.
static func survey(save: Save, sim: Sim) -> void:
	if sim.task.is_empty():
		return
	var seen := roundi(sim.seen_share() * 100.0)
	var charts: Dictionary = save.charts.get_or_add(sim.stage.id, {})
	charts[sim.task.id] = maxi(charts.get(sim.task.id, 0), seen)
	var past := Lore.told(save, sim.chapter)
	if past > 0:
		_tell(save, "past:%s/%d" % [sim.stage.id, past], sim.stage.name, "You learn more of its past. Read it in Records, Worlds")
	if charts[sim.task.id] >= CHARTED:
		_pay(save, "chart:%s/%s" % [sim.stage.id, sim.task.id], 4 + sim.chapter, "Level surveyed", "%d%% of %s seen" % [charts[sim.task.id], sim.task.name])


## What of an old or meddled file can be believed.
static func read(save: Save, raw: Dictionary) -> void:
	for pair: Array in [["arms", save.arms, Data.WEAPONS], ["crafts", save.crafts, Data.CHARACTERS]]:
		var from: Variant = raw.get(pair[0])
		if from is Dictionary:
			for id: Variant in from:
				if id is String and pair[2].has(id):
					pair[1][id] = Save._whole(from[id], 1000000)
	var c: Variant = raw.get("charts")
	for i in Data.STAGES.size():
		var id: String = Data.STAGES[i].id
		if c is Dictionary and c.get(id) is Dictionary:
			for l: Dictionary in Planets.levels(i):
				if c[id].has(l.id):
					save.charts.get_or_add(id, {})[l.id] = Save._whole(c[id][l.id], 100)
	if raw.get("paid") is Array:
		for key: Variant in raw.paid:
			if key is String and key.length() < 60 and not save.paid.has(key):
				save.paid.append(key)


static func charted(save: Save, planet: int) -> int:
	var all := Planets.levels(planet)
	var got: Dictionary = save.charts.get(Data.STAGES[planet].id, {})
	return all.reduce(func(a: int, l: Dictionary) -> int: return a + got.get(l.id, 0), 0) / all.size()


static func surveyed(save: Save) -> int:
	return save.paid.filter(func(k: String) -> bool: return k.begins_with("chart:")).size()
