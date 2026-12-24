class_name Deep
## What only turns up farther out: weapons, disciplines and the augments that change how a weapon already held behaves.
## Same tables as Data, which takes the first three in after its own.

## How many tyrants have to fall on a journey before each of these can be found.
const OPENS := {"breaker": 1, "offbalance": 1, "posts": 2, "homestead": 2, "stampede": 3, "runup": 3, "debt": 4, "stillwater": 4}

const WEAPONS := {
	"breaker": {"name": "Breaker", "max": 8, "levels": ["A rolling wave that carries foes along and breaks them against walls", "A wider wave", "Rolls farther, breaks harder", "Rolls more often", "The wave washes shots away", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"posts": {"name": "Ward Line", "max": 8, "levels": ["Plants three posts as you walk. The light between them burns and slows whoever crosses", "A fourth post", "Burns hotter", "Five posts, planted sooner", "Six posts, and the line closes into a ring", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"stampede": {"name": "Stampede", "max": 8, "levels": ["Your dash sends three spirit beasts ahead. One also runs on its own now and then", "Heavier hooves", "Five beasts", "Every foe trampled brings your dash back sooner", "Seven beasts", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"debt": {"name": "Red Debt", "max": 8, "levels": ["Each heavy shot borrows 1% of your health. Foes it fells pay it back", "A heavier shot", "Goes through two more foes", "Shoots more often", "Two shots for the price of one", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"deluge": {"name": "Deluge", "max": 1, "evolved": true, "levels": ["Two great waves roll out, turn, and drag everything back to you"]},
	"cradle": {"name": "Cat's Cradle", "max": 1, "evolved": true, "levels": ["Seven posts, each strung to all the others"]},
	"wildhunt": {"name": "Wild Hunt", "max": 1, "evolved": true, "levels": ["Nine great beasts that turn at the end of their run and come back through the crowd"]},
	"bloodmoon": {"name": "Blood Moon", "max": 1, "evolved": true, "levels": ["Three shots that cost nothing, strike up to twice as hard when you are hurt, and mend you as foes fall"]},
}
const PASSIVES := {
	"offbalance": {"name": "Off Balance", "tree": "voidborn", "max": 5, "levels": ["+10% damage to foes just pushed, pulled or carried", "+20% to them", "+30% to them", "+40% to them", "+50% to them"]},
	"homestead": {"name": "Home Ground", "tree": "guardian", "max": 5, "levels": ["Near what you have set down, blows are 6% weaker and weapons 4% faster", "12% weaker, 8% faster", "18% weaker, 12% faster", "24% weaker, 16% faster", "30% weaker, 20% faster"]},
	"runup": {"name": "Running Start", "tree": "seeker", "max": 5, "levels": ["For 2 seconds after a dash: +8% damage, and blows on you are 6% weaker", "+16% damage, 12% weaker", "+24% damage, 18% weaker", "+32% damage, 24% weaker", "+40% damage, 30% weaker"]},
	"stillwater": {"name": "Still Water", "tree": "guardian", "max": 5, "levels": ["After 4 seconds without a wound, a barrier builds up to 8% of your health", "Up to 14%", "Up to 20%", "Up to 26%", "Up to 32%"]},
}
const EVOLUTIONS := [
	{"from": "breaker", "with": "offbalance", "to": "deluge"},
	{"from": "posts", "with": "homestead", "to": "cradle"},
	{"from": "stampede", "with": "runup", "to": "wildhunt"},
	{"from": "debt", "with": "stillwater", "to": "bloodmoon"},
]

## Each changes one weapon for the rest of the journey. opens: how many tyrants have to fall first. mul: what it does to the weapon's blows.
## not: weapons it would do nothing for.
const AUGMENTS := {
	"splinter": {"name": "Splinters", "opens": 1, "line": "What it fells bursts into five shards"},
	"warding": {"name": "Warding", "opens": 1, "line": "Every 20 hits raise a barrier of 4% of your health, up to 12%"},
	"barbed": {"name": "Barbs", "opens": 2, "mul": 1.25, "line": "Drags foes toward you instead of pushing them, and strikes 25% harder"},
	"slowhand": {"name": "Slow Hand", "opens": 2, "mul": 2.3, "line": "Works half as often, strikes 2.3 times as hard",
		"not": ["wake", "drone", "legion", "cinder", "outpost", "railbow", "comet", "warden", "host", "pyre", "bastille", "horizon", "rampart", "citadel", "shards", "constellation", "beam", "lattice", "mines", "minefield", "anvil", "moonfall",
			"posts", "cradle", "stampede", "wildhunt", "briar", "wildwood", "blight", "plague"]},  # what lies, runs or lingers does not slow down with the hand
	"brand": {"name": "Brand", "opens": 3, "mul": 0.85, "line": "Foes it hits take 20% more from your other weapons for 3 seconds. Strikes 15% softer"},
	"thirst": {"name": "Thirst", "opens": 3, "mul": 0.85, "line": "What it fells mends 0.5% of your health, once a second at most. Strikes 15% softer"},
	"livewire": {"name": "Live Wire", "opens": 4, "line": "Every sixth hit leaps on to three more foes"},
	"shotbreaker": {"name": "Shotbreaker", "opens": 4, "line": "Its hits break enemy shots near the foe"},
	"scorch": {"name": "Scorched Earth", "opens": 5, "line": "Every fifth foe it fells leaves burning ground"},
	"tailwind": {"name": "Tailwind", "opens": 5, "line": "Each foe it fells makes you 4% faster for 3 seconds, up to 24%"},
	"gleaning": {"name": "Gleaning", "opens": 6, "mul": 0.9, "line": "One in 40 it fells drops a mote, and one in 80 mending. Strikes 10% softer"},
	"lastword": {"name": "Last Word", "opens": 7, "line": "Strikes 15% softer at full health and up to 70% harder near death"},
	"relay": {"name": "Relay", "opens": 8, "line": "Each time it works, your other weapons are a tenth of a second closer to theirs",
		"not": ["wake", "drone", "legion", "cinder", "outpost", "comet", "warden", "host", "pyre", "bastille", "shards", "constellation"]},
	"kingslayer": {"name": "Kingslayer", "opens": 9, "line": "Strikes champions, minibosses and tyrants 45% harder, the rest 20% softer"},
	"aftershock": {"name": "Aftershock", "opens": 10, "line": "Its hits shake the ground around you every 2 seconds and throw close foes back"},
	"twoedged": {"name": "Two-Edged", "opens": 12, "mul": 1.6, "line": "Strikes 60% harder, but every blow on you is 12% heavier"},
}


static func opens(id: String) -> int:
	return AUGMENTS[id].opens if AUGMENTS.has(id) else OPENS.get(id, 0)


## What the fall of the last tyrant opened, by name.
static func opened(leg: int) -> Array:
	var out := []
	for table: Dictionary in [WEAPONS, PASSIVES, AUGMENTS]:
		for id: String in table:
			if not table[id].get("evolved", false) and opens(id) == leg:
				out.append(table[id].name)
	return out
