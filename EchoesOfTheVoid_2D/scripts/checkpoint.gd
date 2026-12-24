class_name Checkpoint
extends RefCounted
## A journey as it stood in space, on a planet's path or on arriving in a level, small enough for the save file. The level itself is drawn again from its seed.

const COUNTS := ["chapter", "leg", "run_seed", "level", "xp", "kills", "elite_kills", "shrines_claimed", "events_done", "motes", "gold", "rerolls", "banishes", "chests_waiting", "relics_waiting", "last_light"]
const AMOUNTS := ["hp", "past", "reso", "best_untouched"]


static func pack(sim: Sim) -> Dictionary:
	var out := {"hero": sim.hero_id, "passives": sim.passives.duplicate(), "mastery": sim.mastery.duplicate(), "artifacts": sim.artifacts.duplicate(),
		"banished": sim.banished.keys(), "bosses": sim.bosses_felled.duplicate(), "damage_by": sim.damage_by.duplicate(), "boons": {}}
	out.phase = sim.phase
	out.node = sim.level_i
	out.done = sim.done.duplicate()
	out.omen = sim.omen
	out.weapons = sim.weapons.map(func(w: Dictionary) -> Array: return [w.id, w.lvl, w.get("aug", []).duplicate()])
	for key: String in COUNTS + AMOUNTS:
		out[key] = sim.get(key)
	if sim.phase != "level":  # the level just finished counts
		out.past += sim.t
	if sim.phase == "level" and sim.way_open:
		_beyond(sim, out)
	for key: String in Data.BOONS:
		out.boons[key] = sim.perks.get("boon_" + key, 0.0)
	return out


## A level that is won but not left yet is kept as if the hero had walked through its gate: what camp() and rest() do, without doing it.
static func _beyond(sim: Sim, out: Dictionary) -> void:
	var whole := sim.planet_won()
	out.phase = "space" if whole else "path"
	out.done = [] if whole else sim.done + [sim.level_i]
	out.node = -1 if whole else sim.level_i
	out.past += sim.t
	out.hp = minf(sim.max_hp, sim.hp + sim.max_hp * (Data.TUNE.crossing_mend if whole else sim.camp_share()))
	out.motes += 6 if whole else sim.camp_motes()
	if whole:
		out.leg = mini(sim.bosses_felled.size(), Data.STAGES.size() - 1)
		out.chests_waiting += 1  # stands in for the gift
		for key: String in ["rerolls", "banishes"]:
			out[key] += sim.perks.get("fresh", 0)
	var taught := sim._learnt
	for g: Dictionary in sim.gems:
		if not g.has("gone"):
			taught += sim.lesson(g.v)
			out.motes += g.get("mote", 0)
			out.hp = minf(sim.max_hp, out.hp + sim.mend_of(g))
			out.chests_waiting += int(g.has("chest"))
			out.relics_waiting += int(g.has("relic"))
	out.xp += int(taught)


static func _num(v: Variant, low: float, high: float) -> float:
	if not (v is float or v is int) or is_nan(v) or is_inf(v):
		return low
	return clampf(v, low, high)


## What a save file holds, checked piece by piece. Empty when it is not a journey that can be taken up again.
static func read(raw: Variant) -> Dictionary:
	if not raw is Dictionary or not Data.CHARACTERS.has(raw.get("hero")) or not raw.get("weapons") is Array:
		return {}
	var out := {"hero": raw.hero, "weapons": [], "passives": {}, "mastery": {}, "artifacts": [], "banished": [], "bosses": [], "damage_by": {}, "boons": {}}
	for w: Variant in raw.weapons:
		if w is Array and w.size() in [2, 3] and Data.WEAPONS.has(w[0]) and out.weapons.size() < Data.WEAPON_SLOTS + 1 and not out.weapons.any(func(x: Array) -> bool: return x[0] == w[0]):
			var held := []
			if w.size() == 3 and w[2] is Array:
				for id: Variant in w[2]:
					if id is String and Deep.AUGMENTS.has(id) and not held.has(id) and held.size() < 2:
						held.append(id)
			out.weapons.append([w[0], int(_num(w[1], 1, Data.WEAPONS[w[0]].max)), held])
	if out.weapons.is_empty():
		return {}
	for key: String in COUNTS:
		out[key] = int(_num(raw.get(key), 0, 0xffffffff))
	for key: String in AMOUNTS:
		out[key] = _num(raw.get(key), 0.0, 1.0e7)
	if out.chapter >= Data.STAGES.size() or out.hp < 1.0 or out.level < 1:
		return {}
	var all := Planets.levels(out.chapter)
	out.done = []
	if raw.get("done") is Array:
		for v: Variant in raw.done:
			var i := int(_num(v, -1, 99))
			if i >= 0 and i < all.size() and not out.done.has(i):
				out.done.append(i)
	out.omen = raw.omen if raw.get("omen") is String and Planets.OMENS.has(raw.omen) else "calm"
	out.node = int(_num(raw.get("node"), -1, 99))
	out.phase = raw.phase if raw.get("phase") in ["space", "path", "level"] else "path"
	if not raw.has("leg"):  # a journey from before the planets had levels: it stood at the gates of a world, and still does
		out.leg = out.chapter
	out.leg = mini(out.leg, Data.STAGES.size() - 1)
	if out.phase == "level" and not Planets.open(out.chapter, out.done).has(out.node):
		out.phase = "path"
	for pair: Array in [["passives", Data.PASSIVES], ["mastery", Data.WEAPONS], ["damage_by", {}], ["boons", Data.BOONS]]:
		var from: Variant = raw.get(pair[0])
		if from is Dictionary:
			for id: Variant in from:
				if id is String and (pair[1].is_empty() or pair[1].has(id)):
					match pair[0]:
						"passives":
							if out.passives.size() < Data.PASSIVE_SLOTS + 1:
								out.passives[id] = int(_num(from[id], 1, Data.PASSIVES[id].max))
						"mastery":
							out.mastery[id] = int(_num(from[id], 0, 99))
						"damage_by":
							out.damage_by[id] = _num(from[id], 0.0, 1.0e12)
						_:
							out.boons[id] = _num(from[id], 0.0, 1000.0)
	for pair: Array in [["artifacts", Data.ARTIFACTS], ["banished", {}], ["bosses", Data.BOSSES]]:
		if raw.get(pair[0]) is Array:
			for id: Variant in raw[pair[0]]:
				if id is String and (pair[1].is_empty() or pair[1].has(id)) and not out[pair[0]].has(id):
					out[pair[0]].append(id)
	return out


## The journey again, where it stood.
static func restore(d: Dictionary, saved_perks: Dictionary) -> Sim:
	var perks := saved_perks.duplicate()
	for key: String in d.boons:
		perks["boon_" + key] = d.boons[key]
	var sim := Sim.new(null, perks, d.run_seed, {"hero": d.hero})
	for key: String in COUNTS + AMOUNTS:
		if key != "hp":
			sim.set(key, d[key])
	sim.weapons = d.weapons.map(func(w: Array) -> Dictionary: return {"id": w[0], "lvl": w[1], "t": 0.4, "aug": w[2].duplicate()})
	sim.passives = d.passives.duplicate()
	sim.mastery = d.mastery.duplicate()
	sim.artifacts.assign(d.artifacts)
	sim.bosses_felled.assign(d.bosses)
	sim.damage_by = d.damage_by.duplicate()
	for id: String in d.banished:
		sim.banished[id] = true
	sim.derive()
	sim.hp = minf(d.hp, sim.max_hp)
	sim.stage = Data.STAGES[d.chapter]
	sim.omen = d.omen
	sim.done = d.done.duplicate()
	sim.phase = d.phase
	if d.phase == "level":
		sim.go(d.node)
	return sim
