class_name Strange
## The stranger finds: how often, from which world on, where, and what the prompt says.

## kind -> [weight, first world, seconds to stand there, the planets it belongs to (empty: anywhere)]
const KINDS := {
	"parcel": [1.6, 0, 0.8, []], "duel": [1.4, 1, 99.0, []], "wager": [1.3, 0, 99.0, []], "captive": [1.5, 0, 0.9, []],
	"chimes": [1.4, 0, 0.8, []], "tear": [1.2, 2, 99.0, []], "grave": [1.3, 0, 99.0, []], "vein": [1.4, 0, 0.0, []],
	"thaw": [4.0, 0, 0.6, ["rime", "nadir"]], "oasis": [4.0, 0, 0.0, ["dunes", "glass"]], "terminal": [4.0, 0, 3.0, ["city", "rift"]],
	"flower": [4.0, 0, 0.6, ["bloom", "marrow"]], "forge": [4.0, 0, 99.0, ["ember", "orrery"]], "race": [4.0, 0, 0.8, ["steppe", "tide"]],
	"strikes": [4.0, 0, 0.8, ["thunder", "glass"]], "pages": [4.0, 0, 0.0, ["archive", "ruins"]], "bell": [4.0, 0, 99.0, ["ruins", "tide"]],
	"honey": [4.0, 0, 99.0, ["hive", "bloom"]]}
const USES := {"parcel": "Take the parcel", "duel": "Accept the duel", "wager": "Stake 5 motes", "captive": "Break the cage", "chimes": "Listen to the stones",
	"tear": "Open the tear", "grave": "Take up the blade", "thaw": "Warm the ice", "terminal": "Read the city's map", "flower": "Feed the flower",
	"forge": "Temper a weapon", "race": "Run with the wind", "strikes": "Stand under the storm", "bell": "Ring the bell", "honey": "Eat the honey"}


static func bound(kind: String, planet: String) -> bool:
	return KINDS[kind][3].is_empty() or KINDS[kind][3].has(planet)


const NAMES := {"merchant": "Merchant", "altar": "Altar", "trial": "Trial ring", "titan": "Sleeping giant", "spring": "Spring", "cache": "Buried cache", "beacon": "Beacon", "nest": "Nest",
	"star": "Fallen star", "hunt": "Bounty", "parcel": "Sealed parcel", "duel": "Duelling stone", "wager": "Gambler's cloth", "captive": "Caged traveller", "chimes": "Singing stones", "tear": "Tear",
	"grave": "Traveller's cairn", "vein": "Crystal vein", "thaw": "Figure in the ice", "oasis": "Oases", "terminal": "City terminal", "flower": "Hungry flower", "forge": "Old forge",
	"race": "Wind run", "strikes": "Storm mast", "pages": "Lost pages", "bell": "Sunken bell", "honey": "Royal honey", "lord": "Miniboss", "crown": "Tyrant", "shrine": "Shrine", "chest": "On the ground"}
## What the clock over the fight says while one of them runs.
const CLOCKS := {"trial": "Stay inside the ring: %d", "star": "The star goes cold in %d", "hunt": "Bounty: %d seconds left", "parcel": "Deliver the parcel: %d", "duel": "Win the duel: %d",
	"captive": "They stay for %d more", "chimes": "The stones sing for %d", "tear": "This wave ends in %d", "race": "Next gate, %d seconds left", "strikes": "Stay under the storm: %d"}
