class_name Planets
## The galaxy as data: where each planet lies, and the levels on it. Add a level or a sub-biome here and the game plays it.
##
## A level: id (kept in saves, never change it), name, kind, run (seconds), and any of
##   form      which of the planet's three layouts it is built on; rolled when left out
##   shape     what is cut into that layout, see AtlasTools.SHAPES
##   mix       who takes part in the hunt, see Brood.MIXES; rolled when left out
##   deep      a sub-biome from DEEPS; whole: all of the level lies in it, otherwise a part does
##   optional  off the main road: it may be skipped
##   count     how many champions, beacons, nests or vaults
##   light     the hour of the day: tints the ground

const KINDS := {
	"survive": {"gain": "2 motes", "name": "Onslaught", "icon": "might", "line": "Cut down the horde, then its leader."},
	"hunt": {"gain": "a chest, motes", "name": "Champion hunt", "icon": "skull", "line": "Fell the champions, then their master."},
	"beacons": {"gain": "5 motes", "name": "Beacons", "icon": "beacon", "line": "Light the beacons, then fell what comes."},
	"nests": {"gain": "5 motes", "name": "Nests", "icon": "nest", "line": "Break the nests, then fell their guard."},
	"storm": {"gain": "5 motes", "name": "Hazard", "icon": "storm", "line": "Brave the hazards. Fell what hunts there."},
	"lord": {"gain": "a relic, 7 motes", "name": "Stronghold", "icon": "lord", "line": "The miniboss is all there is. Fell it."},
	"vault": {"gain": "caches, and a merchant", "name": "Vault", "icon": "chest", "line": "Open the caches and fell their keeper."},
	"boss": {"gain": "a gift and a new route", "name": "Tyrant", "icon": "crown", "line": "Fell the guard, then the ruler of this planet."},
}

## at: place on the galaxy map, 0..1 of it. orbit: its star's colour, and the reach and turn of its path.
static var SKY := Far.with({
	"ruins": {"at": Vector2(0.10, 0.74), "star": Color("ffd890"), "orbit": Vector2(44, 0.4), "danger": 1, "sky": "Still water, no wind", "text": "Flooded halls under a dim sun. Whoever carved the gates left them open."},
	"rime": {"at": Vector2(0.33, 0.86), "star": Color("bfe6ff"), "orbit": Vector2(40, 2.2), "danger": 2, "sky": "Ice underfoot, icicles overhead", "text": "A white world with a black sea under it. One outpost still has its lights on."},
	"dunes": {"at": Vector2(0.26, 0.42), "star": Color("ffb060"), "orbit": Vector2(46, 5.4), "danger": 3, "sky": "Sinking sand, long winds", "text": "Two towns, one wreck, and something large moving under the sand."},
	"city": {"at": Vector2(0.52, 0.64), "star": Color("8ab4ff"), "orbit": Vector2(40, 1.1), "danger": 4, "sky": "Rain, and traffic that never stops", "text": "A city that covers its whole planet. The streets are lit. The windows are not."},
	"bloom": {"at": Vector2(0.48, 0.20), "star": Color("d8f0a0"), "orbit": Vector2(44, 3.6), "danger": 5, "sky": "Spores in the warm air", "text": "Forest from pole to pole. The rivers are the only straight way through."},
	"ember": {"at": Vector2(0.72, 0.38), "star": Color("ff8a50"), "orbit": Vector2(40, 0.2), "danger": 6, "sky": "Vents, belts and open lava", "text": "A refinery that outlived its crew and never stopped working."},
	"tide": {"at": Vector2(0.78, 0.82), "star": Color("7fe0e8"), "orbit": Vector2(44, 4.5), "danger": 7, "sky": "Lightning on every deck", "text": "No land at all. Platforms, bridges, and a storm that has lasted for years."},
	"rift": {"at": Vector2(0.92, 0.16), "star": Color("d6b0ff"), "orbit": Vector2(36, 2.8), "danger": 8, "sky": "Wells of gravity, gates across the void", "text": "A base cut into an asteroid at the edge of nothing. The last light on the map."},
}, Far.SKY)

static var LEVELS := Far.with({
	"ruins": [
		{"id": "steps", "name": "Flooded Steps", "kind": "survive", "run": 80.0, "form": 0, "shape": "gorge", "mix": "plain"},
		{"id": "gates", "name": "Court of Eight Gates", "kind": "survive", "run": 95.0, "form": 0, "shape": "", "light": "dusk"},
		{"id": "vault", "name": "Sealed Archive", "kind": "vault", "run": 80.0, "form": 2, "shape": "basin", "optional": true, "count": 4},
		{"id": "cloister", "name": "Sunken Cloister", "kind": "beacons", "run": 95.0, "form": 1, "shape": "", "count": 3},
		{"id": "crypt", "name": "Crypt of the Gatekeeper", "kind": "lord", "run": 90.0, "form": 1, "shape": "band", "deep": "crypt", "whole": true},
		{"id": "throne", "name": "The Hollow Throne", "kind": "boss", "run": 55.0, "form": 0, "shape": "plaza"},
	],
	"rime": [
		{"id": "outpost", "name": "Last Outpost", "kind": "survive", "run": 95.0, "form": 0, "shape": "twin"},
		{"id": "pass", "name": "The Long Pass", "kind": "hunt", "run": 90.0, "form": 1, "shape": "", "count": 3, "mix": "runners"},
		{"id": "furnace", "name": "Fire Under the Ice", "kind": "survive", "run": 95.0, "form": 0, "shape": "thicket", "deep": "magma", "whole": true},
		{"id": "whiteout", "name": "Whiteout Shelf", "kind": "storm", "run": 80.0, "form": 2, "shape": "", "optional": true, "light": "pale"},
		{"id": "rampart", "name": "The Ice Rampart", "kind": "lord", "run": 90.0, "form": 0, "shape": "basin", "light": "dusk"},
		{"id": "lake", "name": "The Matriarch's Lake", "kind": "boss", "run": 55.0, "form": 0, "shape": "plaza"},
	],
	"dunes": [
		{"id": "slots", "name": "The Slot Canyons", "kind": "survive", "run": 95.0, "form": 1, "shape": ""},
		{"id": "wreck", "name": "Wreck of the Long Hauler", "kind": "nests", "run": 90.0, "form": 0, "shape": "scar", "count": 3},
		{"id": "temple", "name": "Temple Under the Sand", "kind": "beacons", "run": 95.0, "form": 1, "shape": "chambers", "deep": "tomb", "whole": true, "count": 4},
		{"id": "cache", "name": "Smugglers' Hollow", "kind": "vault", "run": 80.0, "form": 0, "shape": "basin", "optional": true, "count": 4, "light": "night"},
		{"id": "shores", "name": "Two Dry Shores", "kind": "lord", "run": 90.0, "form": 2, "shape": "scar", "light": "dusk"},
		{"id": "maw", "name": "The Devourer's Sea", "kind": "boss", "run": 55.0, "form": 2, "shape": "plaza"},
	],
	"city": [
		{"id": "boulevard", "name": "Lantern Boulevard", "kind": "survive", "run": 95.0, "form": 1, "shape": ""},
		{"id": "curfew", "name": "Curfew", "kind": "hunt", "run": 95.0, "form": 0, "shape": "cross", "count": 4, "light": "night"},
		{"id": "market", "name": "Night Market", "kind": "vault", "run": 80.0, "form": 1, "shape": "basin", "optional": true, "count": 4},
		{"id": "overgrown", "name": "The Green Sector", "kind": "nests", "run": 95.0, "form": 0, "shape": "thicket", "deep": "overgrown", "whole": true, "count": 4},
		{"id": "interchange", "name": "The Interchange", "kind": "storm", "run": 80.0, "form": 2, "shape": "", "mix": "snipers"},
		{"id": "precinct", "name": "Black Precinct", "kind": "lord", "run": 90.0, "form": 0, "shape": "chambers", "light": "pale"},
		{"id": "court", "name": "The Magistrate's Court", "kind": "boss", "run": 55.0, "form": 0, "shape": "plaza"},
	],
	"bloom": [
		{"id": "fords", "name": "The Fords", "kind": "survive", "run": 95.0, "form": 0, "shape": ""},
		{"id": "canopy", "name": "Under the Canopy", "kind": "nests", "run": 95.0, "form": 1, "shape": "", "count": 4, "light": "dusk"},
		{"id": "crystal", "name": "The Singing Cavern", "kind": "beacons", "run": 95.0, "form": 1, "shape": "thicket", "deep": "crystal", "whole": true, "count": 4},
		{"id": "rot", "name": "Spore Season", "kind": "storm", "run": 80.0, "form": 0, "shape": "cross", "optional": true},
		{"id": "delta", "name": "The Drowned Delta", "kind": "lord", "run": 90.0, "form": 2, "shape": ""},
		{"id": "heart", "name": "Heart of the Bloom", "kind": "boss", "run": 55.0, "form": 2, "shape": "plaza"},
	],
	"ember": [
		{"id": "decks", "name": "The Loading Decks", "kind": "survive", "run": 95.0, "form": 2, "shape": ""},
		{"id": "river", "name": "Slag River", "kind": "hunt", "run": 95.0, "form": 0, "shape": "", "count": 5},
		{"id": "stores", "name": "Company Stores", "kind": "vault", "run": 80.0, "form": 2, "shape": "raft", "optional": true, "count": 4, "light": "night"},
		{"id": "reactor", "name": "The Breached Reactor", "kind": "beacons", "run": 95.0, "form": 1, "shape": "", "deep": "reactor", "whole": true, "count": 4},
		{"id": "purge", "name": "Purge Cycle", "kind": "storm", "run": 80.0, "form": 0, "shape": "cross", "mix": "crush"},
		{"id": "foreman", "name": "The Foreman's Floor", "kind": "lord", "run": 90.0, "form": 2, "shape": "plaza", "light": "dusk"},
		{"id": "crucible", "name": "The Crucible", "kind": "boss", "run": 55.0, "form": 1, "shape": ""},
	],
	"tide": [
		{"id": "harbour", "name": "The Old Harbour", "kind": "survive", "run": 95.0, "form": 1, "shape": ""},
		{"id": "spiral", "name": "The Spiral Piers", "kind": "nests", "run": 95.0, "form": 2, "shape": "", "count": 4, "light": "dusk"},
		{"id": "coral", "name": "Coral Nave", "kind": "survive", "run": 95.0, "form": 1, "shape": "band", "deep": "coral", "whole": true, "mix": "swarm"},
		{"id": "squall", "name": "Eye of the Squall", "kind": "storm", "run": 80.0, "form": 0, "shape": "raft", "optional": true, "light": "night"},
		{"id": "pump", "name": "Pump Station Nine", "kind": "lord", "run": 90.0, "form": 0, "shape": "", "light": "pale"},
		{"id": "below", "name": "What Lies Beneath", "kind": "boss", "run": 55.0, "form": 0, "shape": "plaza"},
	],
	"rift": [
		{"id": "ring", "name": "The Outer Ring", "kind": "survive", "run": 95.0, "form": 0, "shape": ""},
		{"id": "split", "name": "The Split Deck", "kind": "beacons", "run": 95.0, "form": 1, "shape": "", "count": 4},
		{"id": "garden", "name": "Garden Under Glass", "kind": "nests", "run": 95.0, "form": 0, "shape": "raft", "deep": "garden", "whole": true, "count": 4},
		{"id": "hold", "name": "The Quiet Hold", "kind": "vault", "run": 80.0, "form": 2, "shape": "raft", "optional": true, "count": 5, "light": "night"},
		{"id": "drift", "name": "Adrift", "kind": "hunt", "run": 95.0, "form": 2, "shape": "", "count": 6},
		{"id": "wells", "name": "Where Light Bends", "kind": "storm", "run": 80.0, "form": 1, "shape": "scar", "optional": true, "light": "dusk"},
		{"id": "sentry", "name": "The Last Sentry", "kind": "lord", "run": 90.0, "form": 1, "shape": "band"},
		{"id": "edge", "name": "The Edge of Nothing", "kind": "boss", "run": 55.0, "form": 0, "shape": "plaza"},
	],
}, Far.LEVELS)

## Places of another nature inside a planet. ground: picture; guests: the planet whose creatures wander in; props, zones, pools: what is laid out there;
## fall: what comes from its roof. The colours are for Ground.
static var DEEPS := Far.with({
	"crypt": {"name": "the crypt", "on": "ruins", "ground": "deep_crypt", "air": [Color("b090f0"), Vector2(3, -9), 0.0], "guests": "rift", "props": {"crystal": 7, "obelisk": 4, "ribs": 3, "rubble": 4}, "zones": {"spore": 3}, "pools": 5},
	"magma": {"name": "the fire below", "on": "rime", "ground": "deep_magma", "air": [Color("ffb070"), Vector2(6, -22), 0.0], "guests": "ember", "props": {"ribs": 3, "rubble": 6, "shard_stone": 5}, "zones": {"vent": 9}, "pools": 7},
	"tomb": {"name": "the buried temple", "on": "dunes", "ground": "deep_tomb", "air": [Color("e8c890"), Vector2(-2, 14), 0.0], "guests": "ruins", "props": {"pillar": 9, "obelisk": 5, "statue": 3, "shelf": 2}, "zones": {"sink": 4}, "pools": 4,
		"fall": {"n": 1, "r": 60.0, "every": 3.4, "dmg": 11.0}},
	"overgrown": {"name": "the green sector", "on": "city", "ground": "deep_overgrown", "air": [Color("c8f080"), Vector2(5, 6), 0.0], "guests": "bloom", "props": {"tree": 8, "bulb": 8, "planter": 4}, "zones": {"spore": 6}, "pools": 4},
	"crystal": {"name": "the singing cavern", "on": "bloom", "ground": "deep_crystal", "air": [Color("b8d8ff"), Vector2(-3, -7), 0.0], "guests": "rift", "props": {"crystal": 11, "shard_stone": 8, "monolith": 3}, "zones": {"well": 2}, "pools": 5,
		"fall": {"n": 2, "r": 46.0, "every": 3.0, "dmg": 11.0}},
	"reactor": {"name": "the reactor", "on": "ember", "ground": "deep_reactor", "air": [Color("98ffb0"), Vector2(4, -16), 0.0], "guests": "city", "props": {"coil": 8, "machine": 5, "crate": 3}, "zones": {"vent": 7, "well": 1}, "pools": 5},
	"coral": {"name": "the coral nave", "on": "tide", "ground": "deep_coral", "air": [Color("ffc0c8"), Vector2(-5, -8), 0.0], "guests": "bloom", "props": {"bulb": 9, "ribs": 5, "rubble": 3}, "zones": {"spore": 5}, "pools": 3},
	"garden": {"name": "the garden", "on": "rift", "ground": "deep_garden", "air": [Color("f0c0f0"), Vector2(9, 7), 0.0], "guests": "bloom", "props": {"tree": 9, "bulb": 6, "planter": 5}, "zones": {"spore": 5}, "pools": 3},
}, Far.DEEPS)

## What storm levels throw at the hero, where a planet's own sky is not enough.
static var STORMS := Far.with({
	"ruins": {"n": 2, "r": 56.0, "every": 2.6, "dmg": 10.0}, "rime": {"n": 5, "r": 48.0, "every": 1.9, "dmg": 11.0}, "dunes": {"n": 4, "r": 54.0, "every": 2.4, "dmg": 11.0},
	"city": {"n": 3, "r": 58.0, "every": 2.4, "dmg": 11.0}, "bloom": {"n": 4, "r": 58.0, "every": 2.3, "dmg": 9.0, "pool": "spore"}, "ember": {"n": 4, "r": 56.0, "every": 2.2, "dmg": 12.0, "pool": "fire"},
	"tide": {"n": 4, "r": 62.0, "every": 2.3, "dmg": 13.0}, "rift": {"n": 4, "r": 60.0, "every": 2.2, "dmg": 13.0},
}, Far.STORMS)

## What may be in the air on a planet whose tyrant has fallen before: never on the first visit. Numbers multiply.
const OMENS := {
	"calm": {"name": "Quiet", "line": "As you left it."},
	"restless": {"name": "Restless", "line": "Champions come far more often. Relics up by a third.", "elite": 0.5, "gold": 1.35},
	"swarming": {"name": "Swarming", "line": "A third more foes, a third more to learn.", "spawn": 1.35, "gold": 1.15},
	"generous": {"name": "Generous", "line": "More to be found in every level.", "finds": 2},
	"stormy": {"name": "Stormy", "line": "The sky joins every fight. Relics up by half.", "storm": true, "gold": 1.5},
	"strange": {"name": "Strange", "line": "Creatures of other planets, and places that were not here before.", "strays": true, "gold": 1.25},
}

const LIGHTS := {"": Color.WHITE, "dusk": Color(1.0, 0.86, 0.8), "night": Color(0.7, 0.78, 0.98), "pale": Color(0.94, 1.03, 1.06)}


static func index_of(id: String) -> int:
	for i in Data.STAGES.size():
		if Data.STAGES[i].id == id:
			return i
	return 0


static func levels(chapter: int) -> Array:
	return LEVELS[Data.STAGES[chapter].id]


static func main_road(chapter: int) -> Array:
	return levels(chapter).filter(func(l: Dictionary) -> bool: return not l.get("optional", false))


## Which levels can be entered now: everything up to and including the next one on the main road.
static func open(chapter: int, done: Array) -> Array:
	var out := []
	var from := 0
	var all := levels(chapter)
	for i in all.size():  # what lies before the last level finished has been passed by
		if done.has(i) and not all[i].get("optional", false):
			from = i + 1
	for i in range(from, all.size()):
		if done.has(i):
			continue
		out.append(i)
		if not all[i].get("optional", false):
			break
	return out


## How far through its planet a level begins, and how much of the way it is, in 0..1.
static func stretch(chapter: int, level: int) -> Vector2:
	var all := levels(chapter)
	var before := 0
	for i in level:
		before += 0 if all[i].get("optional", false) else 1
	var n := main_road(chapter).size()
	return Vector2(float(before) / n, 1.0 / n)


## Seconds the main road takes before the tyrant wakes: more than a single world used to, so what time gives is shared out over it.
static func pace(chapter: int) -> float:
	var sum: float = main_road(chapter).reduce(func(a: float, l: Dictionary) -> float: return a + l.run, 0.0)
	return clampf(Data.STAGES[chapter].run / sum, 0.3, 1.0)


## The world a level is played in. The planet's creatures come from its own seed, so every level is home to the same ones.
static func world(run_seed: int, chapter: int, level: int, omen: String = "calm") -> World:
	var home: int = Sim.place_of(run_seed, chapter)
	var spec: Dictionary = levels(chapter)[level].duplicate()
	spec.at = level
	spec.lord = lord_of(run_seed, chapter, level, omen)
	var place := hash([run_seed, chapter, level])
	if not spec.has("deep") and spec.kind in ["survive", "hunt", "nests", "beacons"]:
		var roll := RandomNumberGenerator.new()
		roll.seed = hash([place, "deep"])
		if roll.randf() < (0.6 if omen == "strange" else 0.12):  # now and then the ground opens on something else
			spec.deep = DEEPS.keys().filter(func(id: String) -> bool: return DEEPS[id].on == Data.STAGES[chapter].id)[0]
	return World.new(Data.STAGES[chapter].id, place, spec, home)


## Who holds a level. On a planet freed before, its minibosses have changed places, differently on every journey.
static func lord_of(run_seed: int, chapter: int, level: int, omen: String) -> String:
	var all := levels(chapter)
	var held := range(all.size()).filter(func(i: int) -> bool: return all[i].kind != "boss")
	if omen == "calm" or not held.has(level):
		return all[level].id
	return all[held[(held.find(level) + 1 + absi(hash([run_seed, chapter, "lords"])) % (held.size() - 1)) % held.size()]].id


static func omen_of(run_seed: int, chapter: int, freed: bool) -> String:
	return "calm" if not freed else OMENS.keys()[1 + absi(hash([run_seed, chapter, "omen"])) % (OMENS.size() - 1)]
