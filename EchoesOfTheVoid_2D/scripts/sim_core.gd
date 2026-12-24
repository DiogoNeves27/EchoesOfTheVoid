class_name SimCore
extends RefCounted
## State of one run and the rules every part shares: the build, damage, hazards, pickups, powers and levels.

class Foe extends RefCounted:
	var kind: String
	var ai := "chase"
	var strain := ""
	var pos := Vector2.ZERO
	var r := 13.0
	var hp := 1.0
	var max_hp := 1.0
	var speed := 0.0
	var dmg := 0.0
	var cd := 2.0
	var wind := 0.0
	var wind_max := 1.0
	var dash := 0.0
	var aim := 0.0
	var flash := 0.0
	var flash_at := -9.0  # when it last flashed
	var slow := 0.0
	var knock := Vector2.ZERO
	var phase := 0.0  # a per-foe number in 0..1 that keeps them out of step
	var shard_at := -9.0
	var strike := 0.0  # seconds left of the attack pose
	var dir := Vector2.RIGHT
	var sees := true
	var look_in := 0.0
	var elite := ""  # affix of a champion, "" for the rest
	var mark := Vector2.ZERO  # where a leap or lunge is aimed
	var warded := 0.0  # seconds left under a warder's field
	var venom := 0  # doses of poison
	var venom_t := 0.0
	var wake_at := -9.0
	var cold := 0  # breaths of rime taken
	var burn := 0.0  # what fire does to it in a second, for how long, and whose fire it is
	var burn_t := 0.0
	var burn_by := ""
	var asleep := false
	var goal := false  # what this level is about: it is never lost from sight
	var n := 0  # where a creature is in a cycle of its own
	var under := false  # below ground: nothing reaches it
	var over := false  # above it: no wall stops it
	var reel := -9.0  # when it was last pushed, pulled or carried
	var by := ""  # whose blow it took last
	var branded := -9.0  # until when other weapons hit it harder, and which one saw to that
	var brand_by := ""
	var meek := false  # touching it does no harm
	var hasty := 0.0  # seconds left of being driven on
	var lit := 0.0  # seconds left of standing in lamplight
	var risen := false  # stood up again after a fall: worth nothing the second time
	var owed := ""  # what falls with it besides its due

const GRID := 64.0
const SLIM := 17.0  # no foe is wider than this to a wall, or the largest would hang in gaps the rest walk through
const TILE := 32.0  # the squares a crowd is sorted into, to keep foes off each other
const VIEW := Vector2(1280, 720)  # what weapons that look for a target can see, the same on every device
const WIDEST := Vector2(1720, 1040)  # the most any screen shows (Screen.MOST): foes appear outside it

var world: World
var rng := RandomNumberGenerator.new()
var perks := {}
var stage: Dictionary = Data.STAGES[0]
var hero: Dictionary = Data.CHARACTERS.wanderer
var hero_id := "wanderer"
var run_length := 480.0
var chapter := 0  # which planet this is
var leg := 0  # tyrants felled on this journey: with depth(), how hard everything presses, whichever planet it is
var phase := "level"  # or "path", choosing the next level, or "space", choosing the next planet
var task := {}  # the level being played, one of Planets.LEVELS; empty for a planet in a single piece
var level_i := -1  # which one that is
var done: Array = []  # the levels of this planet finished on this journey
var omen := "calm"  # one of Planets.OMENS
var pace := 1.0  # planets differ in how long they take: what foes teach and pay is shared out over it
var over := Vector2(0.0, 1.0)  # where on its planet this level begins, and how much of the way it is
var run_seed := 0
var _learnt := 0.0  # the part of a point still to be counted
var past := 0.0  # seconds spent in the worlds before this one
var bosses_felled: Array[String] = []
const STEADY := ["wake", "drone", "legion", "cinder", "outpost", "railbow"]  # they have no moment of striking to bring forward

var mastery := {}  # weapon -> levels beyond its last
var artifacts: Array[String] = []
var motes := 0  # what merchants take
var bonds := {}  # names of the bonds between the weapons held
var saved_life := false  # the Guardian's last stand, once on a planet
var blocked_shots := 0
var sure_crit := false  # every strike lands where it hurts
var events_done := 0
var feats := {}  # what has been done on this journey that an achievement asks for
# what this world alone has given: booked when it is over
var world_kills := 0
var _tyrant_in := -1.0  # a breath between the fall of its guard and the tyrant
var wounds := 0  # blows taken in this level
var world_elites := 0
var paying := 0  # champions felled in this level that carry something; the leaders of formations do not
var world_felled := {}
var world_gold := 0
var world_met := {}  # strays that fell here: family -> [planet, seed] they came from
var god := false  # tools only
var way_open := false  # the level is won and paid for, and the hero may stay in it until they walk through the gate
var gate := {}  # {pos, t: how long it has stood, hold: how long the hero has stood in it}
var _opening := false  # the tyrant fell in this step: the next one opens the way

var t := 0.0  # seconds in this world
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var face := 0.0
var moving := false
var inv := 0.0
var hurt := 0.0
var hp := 100.0
var max_hp := 100.0
var shield := 0.0
var dmg_mul := 1.0
var spd_mul := 1.0
var cd_mul := 1.0
var area := 1.0
var pull := 100.0
var regen := 0.0
var ward := 0.0
var detonate := 0  # one fall in this many bursts, 0 for none
var crit := 0.0
var crit_mul := 2.0
var duration := 1.0

var dash_t := 0.0  # seconds left of the dash
var dash_cd := 0.0
var dash_dir := Vector2.RIGHT
var dashes := 1  # charges in hand
var pose_at := -9.0  # when the hero last struck with their own weapon, and where
var pose_aim := 0.0
var flow := 0  # the Wanderer's cuts
var flow_t := 0.0
var chart := 0  # Aster's fragments
var rifts: Array = []  # {pos, t}: left by a blink
var shatter := false  # the frost ends by breaking what it holds
var plate := 0.0  # Brann's plating
var plate_rest := 0.0  # seconds until it mends
var plate_broke := false  # it blasts on the next step, when the foes are sorted
var charge := 0.0  # Nyx's static, 0..1
var storm_t := 0.0
var _ulting := false
var hurt_by := {}  # health lost, by cause
var boss_at := -1.0  # when the boss woke
var reso := 0.0  # 0..100, fills from kills and powers the hero's ultimate
var chill := 0.0
var freeze_t := 0.0
var overdrive_t := 0.0
var bastion_t := 0.0
var portal_cd := 0.0
var jammed := 0.0  # seconds left in which the dash does not come back
var inked := 0.0  # in which weapons work slower
var mired := 0.0  # in which steps are heavy
var rerolls := 2
var banishes := 2
var banished := {}

var enemies: Array[Foe] = []
var boss: Foe = null
var boss_id := "sovereign"
var boss_phase := 1
var boss_frozen := 0.0
var boss_plan := {}  # phase -> its attacks, in this run's order
var manual := false  # the player aims: with the mouse, or the right stick of a pad. If not, weapons find their own way
var aim_at := Vector2.ZERO  # where to, in the world
var trigger := false  # and whether they shoot
var boss_attack := ""
var boss_gap := 0.0
var boss_n := 0
var spiral := 0.0
var spiral_a := 0.0
var spiral_emit := 0.0
var shots: Array = []
var foe_shots: Array = []
var hazards: Array = []
var pools: Array = []  # lingering ground: {kind "fire"/"spore"/"frost", pos, r, life, tick}
var patches: Array = []
var mines: Array = []
var shrines: Array = []  # {pos, charge, used}
var gems: Array = []
var bursts: Array = []
var fx: Array = []
var dying: Array = []
var numbers: Array = []
var marks: Array = []  # [position, big]
var sounds: Array = []
var weapons: Array = []  # {id, lvl, t, ...}
var passives := {}
var xp := 0
var level := 1
var choices: Array = []
var choice_kind := "level"  # "level", "chest" or "boon"
var chests_waiting := 0
var last_light := 0  # whether it has been spent on this journey
var relics_waiting := 0  # artifacts picked up and not yet chosen
var lowest := 1.0  # the least health this world left the hero, as a share
var kills := 0
var elite_kills := 0
var shrines_claimed := 0
var brood: Brood  # the creatures of this place
var untouched := 0.0  # seconds since health was last lost
var best_untouched := 0.0
var ended := false
var won := false
var gold := 0
var shake := 0.0
var banner := {}
var damage_by := {}  # weapon id -> damage dealt, for the tests and the end screen


# ---- build -----------------------------------------------------------------------------------------------------------
func tree_levels(tree: String) -> int:
	var n := 0
	for id: String in passives:
		if Data.PASSIVES[id].tree == tree:
			n += passives[id]
	return n


## What a discipline adds: so much for each of its first three levels, and so much for each after.
func _steps(id: String, first: float, late: float) -> float:
	var l: int = passives.get(id, 0)
	return first * mini(l, 3) + late * maxi(0, l - 3)


func derive() -> void:
	var g := tree_levels("guardian")
	var s := tree_levels("seeker")
	var v := tree_levels("voidborn")
	_know_augments()
	bonds = {}
	for b: Dictionary in Data.BONDS:
		if b.pair.all(func(ids: Array) -> bool: return ids.any(func(id: String) -> bool: return not weapon(id).is_empty())):
			bonds[b.id] = true
	dmg_mul = 1.0 + 0.12 * passives.get("focus", 0) + 0.05 * passives.get("hunger", 0) + 0.06 * perks.get("sharp", 0) + 0.01 * _craft() + perks.get("boon_might", 0.0) + (0.3 if artifacts.has("glass") else 0.0)
	spd_mul = hero.speed * (1.0 + _steps("stride", 0.08, 0.05) + 0.04 * perks.get("quick", 0) + (0.1 if s >= Data.PATH[0] else 0.0) + perks.get("boon_haste", 0.0) + (0.12 if artifacts.has("feather") else 0.0))
	pull = Data.TUNE.pickup_radius * (1.0 + 0.4 * passives.get("hunger", 0) + 0.15 * perks.get("reach", 0)) * (2.4 if artifacts.has("hook") else 1.0)
	cd_mul = 1.0 - 0.03 * perks.get("cadence", 0) - hero.cd - _steps("tempo", 0.08, 0.05) - (0.1 if s >= Data.PATH[1] else 0.0)
	area = 1.0 + 0.05 * perks.get("breadth", 0) + _steps("surge", 0.12, 0.08) + (0.1 if v >= Data.PATH[0] else 0.0)
	detonate = 5 if v >= Data.PATH[2] else (10 if v >= Data.PATH[1] else 0)
	if artifacts.has("knot"):
		area += 0.15
	regen = Data.TUNE.heartstone_regen * passives.get("vitality", 0) + 0.2 * perks.get("sinew", 0)
	crit = hero.crit + 0.03 * perks.get("edge", 0) + _steps("prism", 0.08, 0.06) + 0.04 * mini(3, passives.get("ember", 0)) + 0.02 * passives.get("fortune", 0) + (0.18 if artifacts.has("toss") else 0.0)
	crit_mul = 2.0 + 0.3 * passives.get("ember", 0)
	duration = (1.0 + 0.2 * passives.get("echo", 0)) * (1.4 if artifacts.has("hourglass") else 1.0)
	var b: int = passives.get("bulwark", 0)
	ward = Data.TUNE.ward[b] * (0.7 if g >= Data.PATH[1] else 1.0) if b > 0 else 0.0
	var new_max: float = hero.hp + Data.TUNE.tyrant_health * bosses_felled.size() + 10.0 * perks.get("hearty", 0) + 3.0 * _craft() + 2.0 * perks.get("crests", 0) + 15.0 * passives.get("vitality", 0) + (Data.TUNE.guardian_health if g >= Data.PATH[0] else 0.0) + perks.get("boon_life", 0.0)
	if artifacts.has("glass"):
		new_max = roundf(new_max * 0.75)
	hp = maxf(1.0, hp + new_max - max_hp)
	max_hp = new_max


## The health this hero would have without any that was chosen.
func bare_health() -> float:
	return hero.hp + Data.TUNE.tyrant_health * bosses_felled.size()


## How well this hero is known from earlier journeys, 0..5.
func _craft() -> int:
	return perks.get("heroes", {}).get(hero_id, 0)


## What earlier journeys taught about a weapon and a family of foes.
func _lore(e: Foe, source: String) -> float:
	return 1.0 + 0.02 * perks.get("arms", {}).get(source, 0) + [0.0, 0.0, 0.04, 0.08][perks.get("study", {}).get(brood.foes.get(e.kind, {}).get("family", e.kind), 0)] + (0.06 * perks.get("bane", 0) if e.elite != "" or _throned(e) else 0.0)


func _throned(e: Foe) -> bool:
	return e == boss


func dash_max() -> int:
	return hero.dashes + int(artifacts.has("sandal")) + (1 if tree_levels("seeker") >= Data.PATH[2] else 0)


## What a hero's own moves hit for, as a multiplier: it keeps pace with the horde.
func might() -> float:
	return dmg_mul * (1.0 + 0.09 * (level - 1))


func plate_max() -> float:
	return Data.HERO.plate + Data.HERO.plate_level * level if hero_id == "brann" else 0.0


func need() -> int:
	return Data.TUNE.xp_base + int(Data.TUNE.xp_step * (level - 1) + Data.TUNE.xp_curve * (level - 1) * (level - 1))


## How much harder a weapon strikes for its levels past the fifth. An evolution keeps what they gave.
func _temper(source: String) -> float:
	var w := weapon(source)
	if w.is_empty() or not Data.WEAPONS.has(source):
		return 1.0
	if Data.WEAPONS[source].get("evolved", false):
		return 1.6
	if w.lvl <= 5:
		return 1.0
	return ([1.2, 1.38, 1.7] if source in STEADY else [1.2, 1.2, 1.5])[w.lvl - 6]


## Experience, with a little more for a hero who has fallen behind the road: one thin map must not sink a journey.
func learn(v: float) -> void:
	_learnt += lesson(v)
	xp += int(_learnt)
	_learnt -= int(_learnt)


## What a crystal of this worth teaches this hero, here and now.
func lesson(v: float) -> float:
	var par := 1.0 + 13.5 * pow(depth(), 0.55)
	return v * (1.0 + 0.06 * passives.get("wisdom", 0) + 0.04 * perks.get("student", 0)) * pace * (1.0 + clampf((par - level - 1.0) * 0.2, 0.0, 1.0))


## How far along the journey this moment is, 0..8 and a little more for whoever skipped planets to get here: one number behind the health of every foe and everything that must keep up with it.
func depth() -> float:
	return heat(leg + over.x + over.y * minf(1.0, t / run_length)) + 0.12 * maxf(0.0, heat(chapter) - heat(leg))


## How far the pressure of the road has risen after so many tyrants. The near arm rises a full step with each; past the rift a hero is
## nearly complete, so the far arm climbs less with each planet and brings harder company instead.
static func heat(n: float) -> float:
	return n if n <= 7.0 else 7.0 + (n - 7.0) * 0.4


## The same for whatever only looks at how many have fallen.
func late() -> float:
	return heat(leg)


## A build gains strength faster than the road does: from its first evolutions on, everything would fall in seconds. This gives foes the staying power
## to be fought at all, and leaves how hard they strike alone.
func staying(from: int, each: float) -> float:
	return pow(1.0 + each, maxf(0.0, leg - from))


func threat() -> float:
	var x := depth()
	return 1.0 + Data.TUNE.threat * x + Data.TUNE.threat_curve * x * x + Data.TUNE.threat_late * maxf(0.0, x - 3.0) ** 2


## The whole journey so far, in seconds.
func total() -> float:
	return past + t


## The eighth tyrant of a journey: the near arm is silent, and the hero has room for one more weapon and one more discipline.
func arm_won() -> bool:
	return planet_won() and bosses_felled.size() == Data.ARM


func weapon_slots() -> int:
	return Data.WEAPON_SLOTS + int(bosses_felled.size() >= Data.ARM)


func passive_slots() -> int:
	return Data.PASSIVE_SLOTS + int(bosses_felled.size() >= Data.ARM)


func journey_won() -> bool:
	return planet_won() and bosses_felled.size() == Data.STAGES.size()


## The tyrant of this planet has fallen, and not merely a level been cleared.
func planet_won() -> bool:
	return won and (task.is_empty() or task.kind == "boss")


## The numbers of the planet that usually comes at this point of a journey.
func press() -> Dictionary:
	return Data.STAGES[mini(leg, Data.STAGES.size() - 1)]


func weapon(id: String) -> Dictionary:
	for w: Dictionary in weapons:
		if w.id == id:
			return w
	return {}


func ready_evolutions() -> Array:
	return Data.EVOLUTIONS.filter(func(v: Dictionary) -> bool:
		var w := weapon(v.from)
		return not w.is_empty() and w.lvl >= Data.WEAPONS[v.from].max and passives.has(v.with))


func options() -> Array:
	var out := []
	for id: String in Data.WEAPONS:
		if Data.WEAPONS[id].get("evolved", false) or banished.has(id):
			continue
		if Data.EVOLUTIONS.any(func(v: Dictionary) -> bool: return v.from == id and not weapon(v.to).is_empty()):
			continue
		var w := weapon(id)
		if (w.lvl < Data.WEAPONS[id].max) if not w.is_empty() else weapons.size() < weapon_slots():
			out.append({"type": "weapon", "id": id, "lvl": (w.lvl if not w.is_empty() else 0) + 1})
	for id: String in Data.PASSIVES:
		var l: int = passives.get(id, 0)
		if not banished.has(id) and l < Data.PASSIVES[id].max and (l > 0 or passives.size() < passive_slots()):
			out.append({"type": "passive", "id": id, "lvl": l + 1})
	return out


func _draw_cards(first_is_weapon: bool) -> Array:
	var pool := options().filter(func(o: Dictionary) -> bool: return not first_is_weapon or o.type == "weapon")
	var weights := pool.map(_card_weight)
	var picks := []
	for v: Dictionary in ready_evolutions().slice(0, 3):
		picks.append({"type": "evolve", "id": v.to, "from": v.from, "lvl": 1})
	while picks.size() < 3 and not pool.is_empty():
		var total_weight: float = weights.reduce(func(a: float, b: float) -> float: return a + b, 0.0)
		var roll := rng.randf() * total_weight
		var i := 0
		while i < pool.size() - 1 and roll > weights[i]:
			roll -= weights[i]
			i += 1
		var card: Dictionary = pool.pop_at(i)
		weights.remove_at(i)
		picks.append(card)
		if card.type == "passive":  # no hand of three from one path
			for j in pool.size():
				if pool[j].type == "passive" and Data.PASSIVES[pool[j].id].tree == Data.PASSIVES[card.id].tree:
					weights[j] *= 0.25
	if picks.size() < 3:  # a finished build goes on growing, one weapon at a time
		var held := weapons.map(func(w: Dictionary) -> String: return w.id)
		while picks.size() < 3 and not held.is_empty():
			var id: String = held.pop_at(rng.randi() % held.size())
			picks.append({"type": "master", "id": id, "lvl": mastery.get(id, 0) + 1})
	return picks


## What the hand is likelier to hold: things already begun, and the other half of an evolution.
func _card_weight(o: Dictionary) -> float:
	if o.type == "weapon":
		if o.lvl > 1:
			return 2.0
		return 1.8 if Data.EVOLUTIONS.any(func(v: Dictionary) -> bool: return v.from == o.id and passives.has(v.with)) else 0.8
	var partner: bool = Data.EVOLUTIONS.any(func(v: Dictionary) -> bool: return v.with == o.id and not weapon(v.from).is_empty())
	if o.lvl > 1:
		return 1.5
	return 2.2 if partner else 0.7


func level_up() -> void:
	xp -= need()
	level += 1
	choice_kind = "level"
	choices = _draw_cards(level <= 2)  # the first pick is always a weapon
	sounds.append("level")


func open_chest() -> void:
	choice_kind = "chest"
	choices = _draw_cards(false)
	sounds.append("chest")


## Whether these cards came from the deck, and can be drawn again or banished.
func dealt() -> bool:
	return choice_kind in ["level", "chest"]


func can_reroll() -> bool:
	return rerolls > 0 and dealt() and not choices.is_empty()


func reroll() -> void:
	if not can_reroll():
		return
	rerolls -= 1
	choices = _draw_cards(choice_kind == "level" and level <= 2)


## Removes a card's weapon or discipline from this run and draws again.
func banish(i: int) -> bool:
	if banishes <= 0 or not dealt() or i < 0 or i >= choices.size() or not choices[i].type in ["weapon", "passive"]:
		return false
	banishes -= 1
	banished[choices[i].id] = true
	choices = _draw_cards(choice_kind == "level" and level <= 2)
	return true


func choose(i: int) -> void:
	if i < 0 or i >= choices.size():
		return
	var c: Dictionary = choices[i]
	match c.type:
		"weapon":
			var w := weapon(c.id)
			if w.is_empty():
				weapons.append({"id": c.id, "lvl": 1, "t": 0.2})
			else:
				w.lvl += 1
		"passive":
			passives[c.id] = c.lvl
		"master":
			mastery[c.id] = c.lvl
		"mend":
			hp = minf(max_hp, hp + max_hp * Data.TUNE.mend)
		"train":
			chests_waiting += 1
		"artifact":
			artifacts.append(c.id)
		"evolve":
			var from := weapon(c.from)
			if mastery.has(c.from):
				mastery[c.id] = mastery[c.from]
			from.id = c.id
			from.lvl = 1
			from.t = 0.0
			from.erase("list")
			sounds.append("evolve")
		"boon":
			match c.id:
				"might":
					perks["boon_might"] = perks.get("boon_might", 0.0) + 0.08
				"haste":
					perks["boon_haste"] = perks.get("boon_haste", 0.0) + 0.05
				"life":
					perks["boon_life"] = perks.get("boon_life", 0.0) + 20.0
		"augment", "swap":  # the layer that deals them has done it
			pass
		_:
			hp = minf(max_hp, hp + 30.0)
	choices = []
	derive()
	sounds.append("pick")


# ---- foes and damage -------------------------------------------------------------------------------------------------
func say(title: String, sub: String) -> void:
	banner = {"title": title, "sub": sub, "t": 0.0}


func spawn_foe(kind: String, at: Vector2, elite: String = "") -> Foe:
	var d: Dictionary = brood.foes[kind]
	var e := Foe.new()
	e.kind = kind
	e.ai = d.ai
	e.strain = d.get("strain", "")
	e.pos = at
	e.r = d.r
	e.hp = d.hp * threat() * staying(3, 0.08)
	e.speed = d.speed * (0.9 + rng.randf() * 0.2) * (1.0 + 0.03 * late())
	e.dmg = d.dmg
	if elite != "":
		e.elite = elite
		e.hp *= 9.0
		e.r *= 1.35
		e.speed *= 1.45 if elite == "swift" else 1.0
	e.max_hp = e.hp
	e.cd = 1.5 + rng.randf() * 2.0
	e.phase = rng.randf()
	e.dir = (pos - at).normalized()
	enemies.append(e)
	_counts.clear()
	return e


func camera_rect() -> Rect2:
	return Rect2((pos - VIEW * 0.5).clamp(Vector2.ZERO, world.size - VIEW), VIEW)


## A free spot just off screen that can walk to the Wanderer, or Vector2.INF.
func spawn_point(radius: float) -> Vector2:
	var seen := Rect2((pos - WIDEST * 0.5).clamp(Vector2.ZERO, world.size - WIDEST), WIDEST).grow(30.0)
	for attempt in 24:
		var a := rng.randf() * TAU
		var reach := 1.0 if attempt < 12 else 1.5
		var p := pos + Vector2(cos(a) * 920.0, sin(a) * 580.0 / maxf(0.6, absf(sin(a)))) * reach
		if not seen.has_point(p) and not world.blocked(p, radius) and world.reachable(p):
			return p
	# against the map edge the ring can fall outside: take any free off-screen spot instead
	for attempt in 200:
		var p := Vector2(rng.randf() * world.size.x, rng.randf() * world.size.y)
		if not seen.has_point(p) and p.distance_to(pos) < 1600.0 and not world.blocked(p, radius) and world.reachable(p):
			return p
	return Vector2.INF


func foes_around(at: Vector2, radius: float) -> Array:
	var out := []
	var reach := radius + 72.0
	for i in range(floori((at.x - reach) / GRID), floori((at.x + reach) / GRID) + 1):
		for j in range(floori((at.y - reach) / GRID), floori((at.y + reach) / GRID) + 1):
			for e: Foe in _grid.get(Vector2i(i, j), []):
				if e.hp > 0.0 and e.pos.distance_to(at) < radius + e.r:
					out.append(e)
	return out


var _grid := {}


func nearest(at: Vector2, radius: float, visible_only: bool = false) -> Foe:
	var best: Foe = null
	var bd := radius
	for e in enemies:
		var d := e.pos.distance_to(at) - e.r
		if e.goal and d < radius:
			d *= 0.4  # weapons that aim themselves go for what the level asks for, not only for the crowd before it
		if e.hp > 0.0 and d < bd and e.ai != "none" and e.ai != "still" and not e.under and not e.asleep and not (visible_only and _walled(at, e.pos)):
			best = e
			bd = d
	return best


func _walled(a: Vector2, b: Vector2) -> bool:
	for i in range(1, 8):
		if world.in_wall(a.lerp(b, i / 8.0)):
			return true
	return false


var _counts := {}  # how many of a kind there are, once they have been counted in this step


func _rebuild_grid() -> void:
	_grid = {}
	_counts.clear()
	for e in enemies:
		var k := Vector2i(floori(e.pos.x / GRID), floori(e.pos.y / GRID))
		if not _grid.has(k):
			_grid[k] = []
		_grid[k].append(e)


## flash is off for damage that ticks (burning ground, rays, spores): otherwise a crowd turns into a white blot.
func hurt_foe(e: Foe, dmg: float, from: Vector2, push: float, source: String, flash: bool = true) -> void:
	if ended or e.hp <= 0.0 or (e == boss and boss_frozen > 0.0):
		return
	dmg = _worked(e, _soaked(e, dmg, from), source)
	if dmg <= 0.0:
		return
	var big := false
	dmg *= _temper(source) * _lore(e, source)
	if artifacts.has("toss"):  # two-headed: the rest strike a little softer
		dmg *= 0.92
	if mastery.has(source):
		dmg *= 1.0 + Data.TUNE.mastery * mastery[source]
	if (sure_crit or crit > 0.0) and source != "hazard" and (sure_crit or rng.randf() < crit):
		dmg *= crit_mul
		big = true
	if e.warded > 0.0:
		dmg *= 0.5
	if e.asleep:
		if pos.distance_to(e.pos) > 260.0:
			return  # stray fire does not wake it; whoever wants the fight walks up
		e.asleep = false
		sounds.append("roar")
	if e.elite == "armored":
		dmg *= 0.55
	if e.ai == "mauler" and from != e.pos and absf(angle_difference(e.dir.angle(), (from - e.pos).angle())) < 1.05:
		dmg *= 0.3  # the shield
	damage_by[source] = damage_by.get(source, 0.0) + minf(dmg, e.hp)
	e.hp -= dmg
	_struck(e, dmg, source)
	if ended:
		return
	if big and source != "artifact":
		_crit_leap(e, dmg)
		if ended:
			return
	if flash and t - e.flash_at > (0.25 if e == boss else 0.2):
		e.flash_at = t
		e.flash = 0.05 if e == boss else 0.08
	if e != boss:
		if push > 8.0:
			e.reel = t
		var k := push * (0.3 if brood.foes[e.kind].get("heavy", false) or e.elite != "" else 1.0)
		if e.speed > 0.0:
			e.knock += (e.pos - from).normalized() * k * 9.0
	if numbers.size() < 60:
		numbers.append({"pos": e.pos + Vector2((rng.randf() - 0.5) * 16.0, -e.r), "v": roundi(dmg), "t": 0.0, "big": big})
	sounds.append("hit")
	if e.hp <= 0.0:
		_kill(e)


func _kill(e: Foe) -> void:
	if e == boss:
		if task.is_empty() or bosses_felled.size() >= Data.STAGES.size() - 1:  # past the last tyrant there is nowhere to go on to
			end_run(true)
		else:
			_opening = true
		return
	dying.append({"kind": e.kind, "pos": e.pos, "dir": e.dir, "t": 0.0})
	if e.ai == "none":  # an urn
		var roll := rng.randf()
		var power: String = "heal" if roll < 0.34 else ["magnet", "bomb", "freeze", "overdrive"][rng.randi() % 4]
		gems.append({"pos": e.pos, "v": 0, "heal": 0.0, "fly": 0.0, "power": power})
		if rng.randf() < 0.5:
			gems.append({"pos": e.pos + Vector2(0, 22), "v": 0, "heal": 0.0, "fly": 0.0, "mote": 1})
		sounds.append("die")
		return
	if e.ai == "still" or (e.ai == "mirage" and e.n == 2):  # wax, or a trick of the light: nobody fell
		_sparks(e.pos, 5, 40.0, 70.0, 0.3, "amber" if e.ai == "still" else "cyan")
		return
	kills += 1
	world_kills += 1
	var kin: String = brood.foes[e.kind].get("family", e.kind)
	world_felled[kin] = world_felled.get(kin, 0) + 1
	if brood.foes[e.kind].has("from"):
		world_met[kin] = brood.foes[e.kind].from
	if not _ulting:  # an ultimate does not pay for the next one
		reso = minf(100.0, reso + (8.0 if e.elite != "" else 0.32) * (1.5 if artifacts.has("moons") else 1.0) * (1.0 + 0.12 * passives.get("wrath", 0) + 0.06 * perks.get("wellspring", 0)))
	if not e.risen:
		_drop_gem(e.pos, brood.foes[e.kind].xp)
	_wild_fall(e)
	_fallen(e)
	if e.elite != "":
		elite_kills += 1
		world_elites += 1
		paying += int(e.owed != "nothing")
		if e.owed != "nothing" and (paying == 1 or (e.goal and paying % 3 == 1)):  # the first of a level carries a chest, and in a hunt every third
			gems.append({"pos": e.pos + Vector2(0, 8), "v": 0, "heal": 0.0, "fly": 0.0, "chest": true})
		for i in perks.get("bounties", 0) if e.owed != "nothing" else 0:
			gems.append({"pos": e.pos + Vector2(-14 - i * 12, 6), "v": 0, "heal": 0.0, "fly": 0.0, "mote": 1})
		if e.elite == "volatile":
			_hazard({"type": "circle", "pos": e.pos, "r": 120.0, "warn": 0.9, "dmg": 18.0, "foe_dmg": 120.0})
	_strain_fall(e)
	var quirk: String = brood.foes[e.kind].get("quirk", "")
	if quirk == "spite":
		_hazard({"type": "circle", "pos": e.pos, "r": 62.0, "warn": 0.9, "dmg": 9.0, "foe_dmg": 30.0})
	elif quirk == "taint":
		pools.append({"kind": "spore", "pos": e.pos, "r": 46.0, "life": 4.0, "tick": 0.0})
	var pieces := 3 if brood.foes[e.kind].has("split") else 2 if quirk == "splits" else 0
	if pieces > 0:
		for i in pieces:
			spawn_foe("shardling", world.push_out(e.pos + Vector2.from_angle(i * TAU / 3.0 + e.phase) * 22.0, 9.0))
	if detonate > 0 and kills % detonate == 0:
		bursts.append(e.pos)
	if rng.randf() < Data.TUNE.heal_chance:
		gems.append({"pos": e.pos + Vector2(14, 0), "v": 0, "heal": 20.0, "fly": 0.0})
	_sparks(e.pos, 6, 60.0, 130.0, 0.45, "void")
	sounds.append("die")


func _sparks(at: Vector2, n: int, v_min: float, v_span: float, life: float, tint: String) -> void:
	for i in n:
		if fx.size() >= 260:
			return
		fx.append({"type": "spark", "pos": at, "vel": Vector2.from_angle(rng.randf() * TAU) * (v_min + rng.randf() * v_span), "t": 0.0, "life": life, "tint": tint})


func _drop_gem(at: Vector2, v: int) -> void:
	if gems.size() >= 350:  # past the cap they merge, so nothing is lost
		for g: Dictionary in gems:
			if g.v > 0 and g.has("loot") and not g.has("gone"):
				g.v += v
				return
	gems.append({"pos": at, "v": v, "heal": 0.0, "fly": 0.0})


## The boss has fallen: what the fallen left on the ground flies to the hero from wherever it lies. What the finds pay stays where it is.
func _call_home() -> void:
	for g: Dictionary in gems:
		if g.has("loot"):
			g.home = true
			g.fly = maxf(g.fly, 60.0)


func hurt_player(dmg: float, source: String = "other") -> void:
	if inv > 0.0 or dash_t > 0.0 or bastion_t > 0.0 or ended or god or _opening:
		return
	if ward > 0.0 and shield <= 0.0:
		shield = ward
		inv = Data.TUNE.iframes
		sounds.append("shield")
		_struck_back()
		return
	var taken: float = dmg * Data.TUNE.enemy_damage * (Data.TUNE.damage_first + Data.TUNE.damage_climb * depth()) * press().dmg
	# However far out, nobody falls from full health to one mistake. What softens blows and what adds health count on top of that, or
	# late in a journey neither would be worth a card.
	taken = minf(taken, minf(max_hp, bare_health()) * Data.TUNE.worst_blow)
	taken = _guarded(taken) * (1.0 - 0.04 * perks.get("layers", 0))
	if taken <= 0.0:
		inv = Data.TUNE.iframes
		sounds.append("shield")
		return
	taken = _skinned(taken)
	if taken <= 0.0:
		untouched = 0.0
		inv = Data.TUNE.iframes
		shake = maxf(shake, 4.0)
		sounds.append("shield")
		return
	if plate > 0.0:
		var held := minf(plate, taken)
		plate -= held
		taken -= held
		plate_rest = Data.HERO.plate_rest
		if plate <= 0.0:
			plate_broke = true
		if taken <= 0.0:
			inv = Data.TUNE.iframes
			shake = maxf(shake, 4.0)
			sounds.append("shield")
			return
	plate_rest = Data.HERO.plate_rest
	hurt_by[source] = hurt_by.get(source, 0.0) + taken
	hp -= taken
	wounds += 1
	lowest = minf(lowest, maxf(0.0, hp / max_hp))
	untouched = 0.0
	_struck_back()
	inv = Data.TUNE.iframes
	hurt = 0.35
	shake = 9.0
	sounds.append("ouch")
	if hp <= 0.0 and way_open:  # what is won stays won: the hero gets through the gate, only just
		hp = max_hp * 0.1
		walk_on()
	elif hp <= 0.0 and artifacts.has("ash"):
		artifacts.erase("ash")
		_rise(0.5, "Phoenix Ash", "You rise from it once")
	elif hp <= 0.0 and not saved_life and tree_levels("guardian") >= Data.PATH[2]:
		saved_life = true
		_rise(0.3, "Last stand", "The Guardian path holds you up, once on each planet")
	elif hp <= 0.0 and perks.get("lastlight", 0) > 0 and last_light == 0:
		last_light = 1
		_rise(0.3, "Last Light", "The Sanctum holds you up, once a journey")
	if hp <= 0.0:
		hp = 0.0
		end_run(false)


func _rise(share: float, title: String, line: String) -> void:
	hp = max_hp * share
	inv = 2.5
	foe_shots.clear()
	_ring(pos, 300.0, "amber", 0.7)
	say(title, line)
	sounds.append("rise")


## Health that comes with time stops once a level is won, or waiting would heal every wound for nothing.
func idle_mend() -> float:
	return 0.0 if way_open else 1.0


# ---- filled in by the layers above ------------------------------------------------------------------------------------
func walk_on() -> void:
	pass


func _worked(_e: Foe, dmg: float, _source: String) -> float:
	return dmg


func _struck(_e: Foe, _dmg: float, _source: String) -> void:
	pass


func _know_augments() -> void:
	pass


func _skinned(taken: float) -> float:
	return taken


func _guarded(taken: float) -> float:
	return taken


func _crit_leap(_e: Foe, _dmg: float) -> void:
	pass


func _fallen(_e: Foe) -> void:
	pass


func _strain_fall(_e: Foe) -> void:
	pass


func _soaked(_e: Foe, dmg: float, _from: Vector2) -> float:
	return dmg


func _wild_fall(_e: Foe) -> void:
	pass


func _struck_back() -> void:
	pass


func _ring(_at: Vector2, _r: float, _tint: String, _life: float = 0.4) -> void:
	pass


func end_run(victory: bool) -> void:
	if ended:
		return
	ended = true
	choices = []  # nothing left to choose, even if a shrine answered in the same step
	won = victory
	_pay_out()
	if victory:
		_scatter([])
		_call_home()
	sounds.append("defeat" if not victory else "victory" if planet_won() else "rise")


## What a level gives, as soon as it is won or lost.
func _pay_out() -> void:
	if planet_won() and not bosses_felled.has(boss_id):
		bosses_felled.append(boss_id)
		derive()  # each tyrant leaves the hero hardier for the rest of the journey
	var prize := 0
	if planet_won():
		prize = 20 + 10 * leg + (150 if arm_won() else 0) + (400 if journey_won() else 0)
	elif won:
		prize = 2 + leg + (4 + leg if task.get("optional", false) else 0)
	_pay(prize, world_kills)


func _pay(prize: int, felled: int) -> void:
	world_gold = int((felled * pace / 15.0 + prize) * Planets.OMENS[omen].get("gold", 1.0) * (1.0 + 0.1 * passives.get("fortune", 0) + 0.05 * perks.get("sense", 0)))
	gold += world_gold


## Everything hostile falls with its master, except those named.
func _scatter(but: Array) -> void:
	for e in enemies:
		if e != boss and not e in but:
			dying.append({"kind": e.kind, "pos": e.pos, "dir": e.dir, "t": 0.0})
	if boss != null:
		dying.append({"kind": boss_id, "pos": boss.pos, "dir": boss.dir, "t": 0.0, "boss": true})
		for i in 4:
			_sparks(boss.pos, 30, 60.0 + i * 60.0, 120.0, 0.8 + i * 0.3, ["void", "cyan", "amber", "void"][i])
		for i in 24:
			dying.append({"kind": "burst", "pos": boss.pos + Vector2((rng.randf() - 0.5) * 260.0, (rng.randf() - 0.5) * 180.0), "dir": Vector2.RIGHT, "t": -rng.randf() * 1.6})
		shake = 18.0
	enemies = enemies.filter(func(e: Foe) -> bool: return e in but)
	boss = null
	hazards.clear()
	foe_shots.clear()
	shots.clear()
	pools.clear()


func _foe_shot(at: Vector2, a: float, v: float, dmg: float, from_boss: bool, chills: bool = false) -> void:
	foe_shots.append({"pos": at, "vel": Vector2.from_angle(a) * v, "dmg": dmg, "life": 5.0, "boss": from_boss, "chill": chills})


## Warned ground. type "circle"(pos,r) / "line"(pos,a,len,w) / "cone"(pos,a,arc,r) / "ring"(pos,r0,r1,thick,dur,gap,gap_w)
## / "beam"(pos,a,len,w,spin,dur). warn = seconds before it strikes; ring and beam then stay live for dur.
func _hazard(h: Dictionary) -> void:
	var full := {"t": 0.0, "done": false, "gone": false, "owner": null, "spawn": "", "dmg": 0.0, "foe_dmg": 0.0,
		"friendly": false, "pool": "", "dur": 0.0, "spin": 0.0, "gap": 0.0, "gap_w": 0.0}
	full.merge(h, true)
	hazards.append(full)


## Where a ring is now, or a beam points.
static func ring_radius(h: Dictionary) -> float:
	return lerpf(h.r0, h.r1, clampf((h.t - h.warn) / maxf(h.dur, 0.01), 0.0, 1.0))


static func beam_angle(h: Dictionary) -> float:
	return h.a + h.spin * maxf(0.0, h.t - h.warn)


## Is a body of this radius at p inside the hazard's striking area right now?
static func inside_hazard(h: Dictionary, p: Vector2, radius: float) -> bool:
	match h.type:
		"circle":
			return p.distance_to(h.pos) < h.r + radius
		"cone":
			var d: Vector2 = p - h.pos
			return d.length() < h.r + radius and absf(angle_difference(h.a, d.angle())) < h.arc / 2.0
		"dark":
			return p.distance_to(h.pos) < h.r and not h.safe.any(func(q: Vector2) -> bool: return p.distance_to(q) < h.safe_r)
		"ring":
			var d: Vector2 = p - h.pos
			if h.gap_w > 0.0 and absf(angle_difference(h.gap, d.angle())) < h.gap_w / 2.0:
				return false
			return absf(d.length() - ring_radius(h)) < h.thick / 2.0 + radius
		_:  # line and beam
			var d: Vector2 = (p - h.pos).rotated(-beam_angle(h))
			return d.x > 0.0 and d.x < h.len and absf(d.y) < h.w / 2.0 + radius


func tick_effects(dt: float) -> void:
	for d: Dictionary in dying:
		d.t += dt
		if d.t >= (2.4 if d.has("boss") else 0.4):
			d.done = true
			if d.kind != "urn" and d.kind != "burst":
				marks.append([d.pos, d.has("boss") or brood.foes[d.kind].get("heavy", false)])
				if marks.size() > 500:
					marks.pop_front()
	dying = dying.filter(func(d: Dictionary) -> bool: return not d.has("done"))
	for f: Dictionary in fx:
		f.t += dt
		if f.type == "spark":
			f.pos += f.vel * dt
			f.vel *= maxf(0.0, 1.0 - 4.0 * dt)
	fx = fx.filter(func(f: Dictionary) -> bool: return f.t < f.life)
	for n: Dictionary in numbers:
		n.t += dt
	numbers = numbers.filter(func(n: Dictionary) -> bool: return n.t < 0.6)
	shake = maxf(0.0, shake - 30.0 * dt)
	if not banner.is_empty():
		banner.t += dt
		if banner.t > 3.5:
			banner = {}
