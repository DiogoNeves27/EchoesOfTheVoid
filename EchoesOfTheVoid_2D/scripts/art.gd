class_name Art
extends RefCounted
## The redrawn planets. Their sheets have eight directions down and twelve frames across: walk 0-3, gathering 4-5, striking 6, falling apart 7-11.
## Champions have a larger sheet, _big; bosses one for when they are wounded, _x, and their whole one ends at 6.

const DONE := {"ruins": "sovereign", "rime": "matriarch", "dunes": "devourer", "city": "magistrate", "bloom": "mother", "ember": "tyrant", "tide": "kraken", "rift": "unmade",
	"steppe": "stag", "hive": "regent", "thunder": "conductor", "marrow": "king", "orrery": "horologe", "archive": "redactor", "glass": "window", "nadir": "eclipse"}  # planet -> its tyrant; a planet taken out of here goes back to its old look
const WORN := ["frenzied", "weaving", "stoneskin", "spined", "chilling", "mending", "swift", "armored", "volatile", "rallying", "warping", "siphoning", "freezing", "anchored"]
const LARGE := ["sentinel", "mauler", "raiser", "gnasher", "hound", "splitter", "turret", "pod", "warder", "tollkeeper", "jammer", "welder", "waxer", "thunderhead", "pendulum", "refractor", "anchorite", "trampler"]  # what they wear is larger too


## The sheet of a creature, from its id: "marrow 3 crawler" or "mini marrow/ribs". Empty when it still has its old look.
static func of(foe: Dictionary) -> String:
	var id: String = foe.get("id", "")
	var bits := id.trim_prefix("mini ").replace("/", " ").split(" ")
	if bits.size() < 2 or not DONE.has(bits[0]):
		return ""
	var name := "%s_%s" % [bits[0], bits[-1]]
	return name if ResourceLoader.exists("res://assets/art/%s.png" % name) else ""  # not every kind a boss calls has been redrawn


static func tyrant(id: String) -> String:
	var planet: Variant = DONE.find_key(id)
	return "" if planet == null else "%s_%s" % [planet, id]


## Whether this is the sheet of a boss, which has a wounded one beside it.
static func boss(name: String) -> bool:
	return ResourceLoader.exists("res://assets/art/%s_x.png" % name)
