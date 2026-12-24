class_name Brood
extends RefCounted
## What lives in a world: rolled from the same seed as its map. Every family gets a creature with its own body, colours, name and numbers;
## the waves then pick who takes part in the hunt.

## What each world is made of. palettes: hide, second hide, horn, light.
static var THEMES := _joined({
	"ruins": {"words": ["Drowned", "Hollow", "Gilded", "Sunken", "Silent", "Buried", "Votive", "Mossbound"],
		"palettes": [["8a66b8", "4e3a78", "d8c8a4", "ee60f4"], ["9aa8b2", "586478", "c8a050", "ffc04c"], ["5c8a7c", "34505c", "dccca8", "c8f070"]],
		"legs": ["spider", "paws", "shroud", "boots"], "body": ["shell", "ribs", "robe", "plate", "crust"], "back": ["blades", "crystals", "horns"], "head": ["fangs", "skull", "cowl", "helm", "horned"],
		"ranged": ["caster", "blinker", "wisp"], "striker": ["stalker", "splitter", "leaper"], "heavy": ["sentinel", "warder", "mauler"]},
	"rime": {"words": ["Rime", "Pale", "Frostbitten", "Glacial", "Snowblind", "Hoar", "Winter", "Bleak"],
		"palettes": [["8cb8dc", "4a74a4", "eef8ff", "7ff4ff"], ["dce6ee", "6484a4", "a8d8f4", "7ff4ff"], ["8c94d8", "4c5494", "e4ecff", "c0f4ff"]],
		"legs": ["spider", "paws", "shroud"], "body": ["shell", "bulk", "crust", "ribs"], "back": ["blades", "crystals", "horns"], "head": ["skull", "horned", "fangs", "beak"],
		"ranged": ["wisp", "caster"], "striker": ["splitter", "stalker", "leaper"], "heavy": ["mauler", "sentinel", "warder"]},
	"dunes": {"words": ["Dune", "Sunbleached", "Scoured", "Parched", "Ochre", "Glasswind", "Buried", "Saltborn"],
		"palettes": [["c88850", "84502c", "f4e4c0", "ffd060"], ["b8a078", "6c5a48", "fff0d0", "7ff0e0"], ["d4845c", "84483c", "ecd09c", "ffe070"]],
		"legs": ["spider", "paws", "tail"], "body": ["shell", "ribs", "bulk"], "back": ["spines", "blades", "horns"], "head": ["fangs", "maw", "skull", "beak"],
		"ranged": ["spitter", "gunner"], "striker": ["leaper", "stalker", "hound", "diver"], "heavy": ["sentinel", "mauler", "pod"]},
	"city": {"words": ["Vanta", "Neon", "Backstreet", "Black Badge", "Curfew", "Undercity", "Chrome", "Nightshift"],
		"palettes": [["6c789c", "3c4460", "c8d0e4", "ff78cc"], ["8c8494", "484050", "e0dce8", "58e8f0"], ["5c8490", "30444c", "c4dce0", "ffc04c"]],
		"legs": ["boots", "spider"], "body": ["plate", "hull"], "back": ["pack", "blades"], "head": ["helm", "lens"],
		"ranged": ["gunner", "blinker"], "striker": ["hound", "cinder", "stalker"], "heavy": ["turret", "sentinel", "warder"]},
	"bloom": {"words": ["Rot", "Thorn", "Sporeblind", "Mire", "Creeping", "Wild", "Undergrowth", "Bramble"],
		"palettes": [["c0c858", "74843c", "f0e4c0", "f0ff98"], ["e08cc0", "84487a", "f0dcb8", "d0f070"], ["90c058", "a07850", "f4e8cc", "ffb8e0"]],
		"legs": ["spider", "paws", "tail"], "body": ["sac", "shell", "bulk"], "back": ["spines", "horns", "blades"], "head": ["maw", "fangs", "beak"],
		"ranged": ["spitter", "caster"], "striker": ["leaper", "cinder", "splitter", "stalker"], "heavy": ["pod", "mauler", "sentinel"]},
	"ember": {"words": ["Slag", "Cinder", "Smelter", "Furnace", "Molten", "Scorched", "Clinker", "Scrapyard"],
		"palettes": [["8c8088", "544a54", "d8a850", "ffb84c"], ["b07038", "644034", "e4c088", "ffe08c"], ["9c9088", "5c4038", "ecdcc4", "ff9c3c"]],
		"legs": ["spider", "paws", "boots"], "body": ["hull", "plate", "crust"], "back": ["pack", "horns", "blades"], "head": ["lens", "helm", "skull"],
		"ranged": ["gunner", "spitter"], "striker": ["cinder", "hound", "stalker"], "heavy": ["turret", "sentinel", "mauler"]},
	"tide": {"words": ["Brine", "Storm", "Abyssal", "Undertow", "Deepwater", "Reef", "Squall", "Drowned"],
		"palettes": [["70c0cc", "346c80", "e4f0e0", "a8fff0"], ["94b0e0", "465c90", "f0ecd8", "ffe48c"], ["68b49c", "30645c", "f4ecd4", "c8ffff"]],
		"legs": ["spider", "tail", "paws"], "body": ["shell", "ribs", "bulk"], "back": ["spines", "blades", "crystals"], "head": ["beak", "fangs", "maw"],
		"ranged": ["wisp", "gunner", "spitter"], "striker": ["diver", "leaper", "splitter"], "heavy": ["warder", "mauler", "pod"]},
	"rift": {"words": ["Null", "Starless", "Umbral", "Eclipsed", "Orbiting", "Voidlit", "Forsaken", "Silent"],
		"palettes": [["8c84e0", "4c4490", "d8d0ff", "ff84b8"], ["b4a8e8", "5c4c94", "fff0ff", "8cf0ff"], ["7890d0", "3c4884", "e0e8ff", "ffd488"]],
		"legs": ["shroud", "wings", "spider"], "body": ["robe", "crust", "hull"], "back": ["crystals", "blades", "horns"], "head": ["lens", "cowl", "beak"],
		"ranged": ["blinker", "caster", "gunner"], "striker": ["diver", "splitter", "stalker"], "heavy": ["warder", "sentinel", "turret"]},
}, Far.THEMES)
## How each family is built: drawing size, the arms that show what it does, legs it must have, and the nouns it goes by.
static var FAMILIES := Far.with({
	"crawler": {"size": "s", "arms": ["scythes", "shears", "pincers", "claws"], "nouns": ["Skitter", "Mite", "Creeper", "Scuttler", "Gnawer"]},
	"enforcer": {"size": "s", "arms": ["baton", "claws", "shears"], "nouns": ["Marauder", "Thrall", "Brawler", "Reaver"]},
	"caster": {"size": "s", "arms": ["orb"], "nouns": ["Caster", "Oracle", "Chanter", "Seer"]},
	"wisp": {"size": "s", "arms": ["orb"], "legs": ["shroud"], "nouns": ["Wisp", "Wraith", "Shade"]},
	"gunner": {"size": "s", "arms": ["rifle"], "nouns": ["Gunner", "Marksman", "Rifler"]},
	"spitter": {"size": "m", "arms": [], "head": ["maw"], "nouns": ["Spitter", "Retcher", "Spewer"]},
	"blinker": {"size": "s", "arms": ["edges"], "legs": ["shroud", "boots"], "nouns": ["Phantom", "Flicker", "Blinkblade"]},
	"stalker": {"size": "m", "arms": ["claws", "scythes"], "legs": ["paws"], "nouns": ["Stalker", "Prowler", "Hunter"]},
	"diver": {"size": "m", "arms": ["tusks", "shears"], "legs": ["wings", "tail"], "nouns": ["Diver", "Ray", "Lancer"]},
	"leaper": {"size": "m", "arms": ["scythes", "claws"], "nouns": ["Leaper", "Pouncer", "Ambusher"]},
	"hound": {"size": "m", "arms": ["flames"], "legs": ["paws"], "nouns": ["Hound", "Runner", "Courser"]},
	"cinder": {"size": "s", "arms": ["fuse"], "legs": ["spider", "boots"], "nouns": ["Fuse", "Burster", "Martyr"]},
	"splitter": {"size": "l", "arms": ["pincers", "claws"], "legs": ["spider"], "body": ["crust", "shell"], "nouns": ["Husk", "Shell", "Carapace"]},
	"shardling": {"size": "y", "arms": ["shears"], "legs": ["spider"], "nouns": ["Splinter", "Hatchling", "Fragment"]},
	"sentinel": {"size": "l", "arms": ["fists"], "legs": ["boots", "stand"], "nouns": ["Sentinel", "Colossus", "Crusher"]},
	"mauler": {"size": "l", "arms": ["shield"], "legs": ["paws", "boots"], "nouns": ["Mauler", "Bulwark", "Ram"]},
	"turret": {"size": "l", "arms": ["barrels"], "legs": ["stand"], "nouns": ["Eye", "Emplacement", "Battery"]},
	"pod": {"size": "l", "arms": ["petals"], "legs": ["roots"], "head": ["maw"], "nouns": ["Brood", "Nest", "Spawner"]},
	"warder": {"size": "l", "arms": ["wards"], "legs": ["shroud", "stand"], "head": ["lens"], "nouns": ["Warder", "Keeper", "Shroudbearer"]},
}, Far.FAMILIES)
## Something extra a creature may do when it falls.
const QUIRKS := {"splits": "Breaks into two when it falls.", "spite": "Bursts a moment after it falls.", "taint": "Leaves foul ground where it falls."}

## What a creature of one world may have over its family elsewhere. back: the part that gives it away; word: what it is called.
const STRAINS := {
	"frenzied": {"back": "blades", "word": "Frenzied", "desc": "Half dead, it only runs faster."},
	"weaving": {"back": "horns", "word": "Weaving", "desc": "Never comes straight at you."},
	"stoneskin": {"back": "horns", "word": "Stonehide", "desc": "Cannot be shoved, and takes more to fell."},
	"spined": {"back": "spines", "word": "Spined", "desc": "Throws its spines when it falls."},
	"chilling": {"back": "crystals", "word": "Chillblood", "desc": "Its touch slows you."},
	"mending": {"back": "crystals", "word": "Mending", "desc": "Heals unless you finish it. Poison stops that."},
}

## The near planets with the creatures of their own added to who may hunt there.
static func _joined(near: Dictionary, far: Dictionary) -> Dictionary:
	var out := near.duplicate(true)
	for id: String in Far.JOIN:
		out[id][Far.JOIN[id][0]].append(Far.JOIN[id][1])
	return out.merged(far)


## Whether a creature that belongs to one planet has no business on this one.
## A planet where this creature can be met.
static func home(family: String) -> String:
	for id: String in THEMES:
		if not _foreign(family, THEMES[id]):
			return id
	return Data.STAGES[0].id


static func _foreign(family: String, theme: Dictionary) -> bool:
	var maker: String = {"waxwall": "waxer", "egg": "nurse"}.get(family, family)
	return FAMILIES[family].has("native") and not maker in theme.ranged + theme.striker + theme.heavy


var foes := {}  # family -> its numbers, name and look; the same fields as Data.FOES
var waves: Array = []  # [family, share of the run when it joins, weight]
var rate := 1.0  # how many come, against the usual

## Who takes part in a level's hunt: how many come, how much of the common foe, then what kind joins, when, and in what numbers.
const MIXES := {
	"plain": [1.0, 10.0, [["any", 0.12, 1.7], ["other", 0.5, 1.2]]],
	"mixed": [1.0, 10.0, [["any", 0.06, 1.7], ["other", 0.28, 1.7], ["heavy", 0.45, 0.7], ["late", 0.66, 1.1]]],
	"swarm": [1.4, 10.0, [["striker", 0.2, 0.7], ["late", 0.55, 0.8]]],
	"runners": [0.95, 7.0, [["striker", 0.04, 2.3], ["striker", 0.34, 1.7], ["heavy", 0.7, 0.4]]],
	"snipers": [0.95, 9.0, [["ranged", 0.04, 2.0], ["ranged", 0.34, 1.7], ["heavy", 0.6, 0.6]]],
	"crush": [0.85, 9.0, [["heavy", 0.08, 1.0], ["striker", 0.3, 1.2], ["heavy", 0.45, 0.9]]],
}


func _init(stage: Dictionary, place: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([place, "brood", stage.id])
	var theme: Dictionary = THEMES[stage.id]
	var chapter := Data.STAGES.find(stage)
	var used := {}  # what has been handed out, so creatures of one world do not look alike
	var pick := func(of: Array, key: String) -> String:
		var fresh := of.filter(func(x: String) -> bool: return not used.has(key + x))
		if fresh.is_empty():
			for x: String in of:
				used.erase(key + x)
			fresh = of
		var got: String = fresh[rng.randi() % fresh.size()]
		used[key + got] = true
		return got

	var swarm: String = ["crawler", "enforcer"][rng.randi() % 2] if stage.id != "city" else "enforcer"
	var ranged: String = pick.call(theme.ranged, "f")
	var striker: String = pick.call(theme.striker, "f")
	var heavy: String = pick.call(theme.heavy, "f")
	var late: String = pick.call(theme.ranged + theme.striker, "f")
	var second := [ranged, striker] if rng.randf() < 0.5 else [striker, ranged]
	# who comes in what numbers, and when: no two worlds press the same way
	var lean := rng.randf_range(0.8, 1.3)
	var hunters: float = stage.get("hunters", 1.7)
	waves = [[swarm, 0.0, 10.0], [second[0], rng.randf_range(0.1, 0.18), hunters * lean], [second[1], rng.randf_range(0.27, 0.36), hunters * (2.1 - lean)],
		[heavy, rng.randf_range(0.42, 0.54), rng.randf_range(0.5, 0.85)], [late, rng.randf_range(0.62, 0.72), rng.randf_range(0.9, 1.4)]]

	var hides: Array = theme.palettes.duplicate()
	for i in range(hides.size() - 1, 0, -1):
		var j := rng.randi() % (i + 1)
		var swap: Array = hides[i]
		hides[i] = hides[j]
		hides[j] = swap
	# those of the hunt choose first; the rest are rolled too, since bosses may call on them
	var order: Array = waves.map(func(w: Array) -> String: return w[0])
	for family: String in FAMILIES:
		if not order.has(family) and not _foreign(family, theme):
			order.append(family)
	for i in order.size():
		var family: String = order[i]
		var kin: Dictionary = FAMILIES[family]
		var d: Dictionary = Data.FOES[family].duplicate()
		if family == swarm:
			d.merge({"hp": stage.horde[0], "speed": stage.horde[1], "dmg": stage.horde[2]}, true)
		var bulk := rng.randf_range(-1.0, 1.0) * (0.4 if family == swarm else 1.0)  # tough and slow, or frail and quick; the opening stays even
		d.hp *= 1.0 + bulk * 0.2
		d.speed *= 1.0 - bulk * 0.12
		d.r *= 1.0 + bulk * 0.05
		var tones: Array = hides[(i + int(i > 2)) % hides.size()]
		if kin.has("fixed"):  # built, not born: always the same shape
			d.look = {"size": kin.size, "tones": tones, "layers": kin.fixed}
			d.id = "%s %d %s" % [stage.id, place, family]
			d.name = kin.nouns[rng.randi() % kin.nouns.size()] if kin.has("made") else "%s %s" % [pick.call(theme.words, "w"), kin.nouns[rng.randi() % kin.nouns.size()]]
			foes[family] = d
			continue
		if family == "shardling":
			tones = foes.splitter.look.tones if foes.has("splitter") else tones
		var arms: Array = kin.arms
		d.look = {"size": kin.size, "tones": tones, "layers": [
			"legs_" + pick.call(kin.get("legs", theme.legs), "l"), "arms_" + pick.call(arms, "a") if not arms.is_empty() else "",
			"body_" + pick.call(kin.get("body", theme.body), "b"), "back_" + pick.call(theme.back, "k"), "head_" + pick.call(kin.get("head", theme.head), "h")].filter(func(x: String) -> bool: return x != "")}
		if family in ["cinder", "gunner", "pod"]:  # worn over the body, or it would be hidden
			d.look.layers.append(d.look.layers.pop_at(1))
			d.look.layers.append(d.look.layers.pop_at(3))
		var strain := ""
		if family != "shardling" and rng.randf() < (0.3 if family == swarm else 0.55) * (0.5 + 0.1 * mini(chapter, 8)):
			strain = STRAINS.keys()[rng.randi() % STRAINS.size()]
			if d.speed == 0.0 and strain in ["frenzied", "weaving"]:
				strain = "stoneskin"
			if family == swarm and strain in ["spined", "mending", "stoneskin"]:  # a whole horde of these would be no fun
				strain = "frenzied"
			d.strain = strain
			d.desc += " " + STRAINS[strain].desc
			d.look.layers = d.look.layers.map(func(x: String) -> String: return "back_" + STRAINS[strain].back if x.begins_with("back_") else x)
			if strain == "stoneskin":
				d.heavy = true
				d.hp *= 1.2
		d.id = "%s %d %s" % [stage.id, place, family]
		d.name = "%s %s" % [STRAINS[strain].word if strain != "" else pick.call(theme.words, "w"), kin.nouns[rng.randi() % kin.nouns.size()]]
		match family:
			"caster":
				d.shots = 1 + 2 * (rng.randi() % 2)  # an odd fan: one is always aimed true
			"wisp":
				d.shots = 3 + 2 * (rng.randi() % 2)
			"gunner":
				d.shots = 2 + rng.randi() % 3
		if family in theme.striker + theme.ranged and not family in ["cinder", "splitter"] and rng.randf() < 0.4:
			d.quirk = QUIRKS.keys()[rng.randi() % QUIRKS.size()]
			d.desc += " " + QUIRKS[d.quirk]
		foes[family] = d
	foes.urn = Data.FOES.urn


## Picks who hunts in one level, out of the creatures of the planet, with guests where another nature breaks in.
func muster(world: World, omen: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([world.place, "mix"])
	var level := world.level
	var theme: Dictionary = THEMES[world.stage_id]
	var bag := {"ranged": theme.ranged.duplicate(), "striker": theme.striker.duplicate(), "heavy": theme.heavy.duplicate()}
	var kinds := MIXES.keys().slice(1)
	var mix: Array = MIXES[level.get("mix", kinds[rng.randi() % kinds.size()])]
	var hunters: float = Data.STAGES[Planets.index_of(world.stage_id)].get("hunters", 1.7) / 1.7
	rate = mix[0]
	waves = [[waves[0][0], 0.0, mix[1]]]
	var first := "ranged" if rng.randf() < 0.5 else "striker"
	for part: Array in mix[2]:
		var from: String = {"any": first, "other": "striker" if first == "ranged" else "ranged", "late": "ranged" if rng.randf() < 0.5 else "striker"}.get(part[0], part[0])
		if bag[from].is_empty():
			from = "striker" if from == "ranged" else "ranged"
		if bag[from].is_empty():
			continue
		waves.append([bag[from].pop_at(rng.randi() % bag[from].size()), part[1] * rng.randf_range(0.8, 1.2), part[2] * rng.randf_range(0.85, 1.2) * (1.0 if from == "heavy" else hunters)])
	var mini_ := Minibosses.of(world.stage_id, level.get("lord", level.get("id", "")))
	if not mini_.is_empty():
		foes.lord = {"name": mini_.name, "line": mini_.line, "ai": "lord", "walk": mini_.walk, "moves": mini_.moves, "hp": 1.0, "r": 34.0, "speed": mini_.speed, "dmg": 12.0, "heavy": true, "xp": 30,
			"family": "sentinel", "desc": mini_.line, "id": "mini %s/%s" % [world.stage_id, level.get("lord", level.id)], "look": {"size": "g", "tones": mini_.tones, "layers": mini_.layers}}
	if level.has("deep"):
		var guest := _guests(Planets.DEEPS[level.deep].guests, world.home)
		var pool: Array = guest.waves.slice(1).filter(func(w: Array) -> bool: return guest.foes[w[0]].speed > 0.0)
		for i in mini(2, pool.size()):
			_invite("guest%d" % i, guest, pool[i][0], Planets.DEEPS[level.deep].guests, world.home)
			waves.append(["guest%d" % i, 0.05 + 0.3 * i, 1.8 - 0.6 * i])
	if omen == "strange" or not level.kind in ["boss", "lord", "vault"]:
		var others := Data.STAGES.filter(func(s: Dictionary) -> bool: return s.id != world.stage_id)
		var away: String = others[rng.randi() % others.size()].id
		var guest := _guests(away, world.home)
		var able: Array = guest.waves.slice(1).filter(func(w: Array) -> bool: return guest.foes[w[0]].speed > 0.0 and guest.foes[w[0]].ai != "cinder")
		_invite("stray", guest, able[rng.randi() % able.size()][0], away, world.home)


static func _guests(from: String, seed_value: int) -> Brood:
	return Brood.new(Data.STAGES[Planets.index_of(from)], seed_value)


func _invite(as_: String, guest: Brood, family: String, from: String, seed_value: int) -> void:
	var d: Dictionary = guest.foes[family].duplicate(true)
	d.family = family
	d.from = [from, seed_value]
	d.home = Data.STAGES[Planets.index_of(from)].name
	foes[as_] = d


## A fight of its own: each phase opens with the boss's signature, the rest comes in any order, with one more of its attacks thrown in.
static func boss_plan(id: String, rng: RandomNumberGenerator) -> Dictionary:
	var phases: Dictionary = Data.BOSSES[id].phases
	var plan := {}
	for n: int in phases:
		var rest: Array = phases[n].slice(1)
		var other: Array = phases[1 + rng.randi() % n]
		rest.append(other[rng.randi() % other.size()])
		var more: Array = Data.BOSSES[id].more
		for i in 1 + int(n > 1):  # and one or two that not every one of its kind has learned
			rest.append(more[(rng.randi() % more.size())])
		for i in range(rest.size() - 1, 0, -1):
			var j := rng.randi() % (i + 1)
			var swap: String = rest[i]
			rest[i] = rest[j]
			rest[j] = swap
		plan[n] = [phases[n][0]] + rest
	return plan
