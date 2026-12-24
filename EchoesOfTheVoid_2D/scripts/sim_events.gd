class_name SimEvents
extends SimCast
## What a world holds besides its hunt: things to find, trials to take and crowds that arrive in formation.
## All of it is rolled from the seed of the level. Nothing here ever has to be done.

const REACH := 66.0  # how near the hero must stand for something to begin by itself
const USE := 104.0  # and how near to use it with the key, the pad, a click or a tap
const GATE := 58.0  # the ring of the way out: standing in it for a moment, or the key, goes through
const OBJECT_REACH := 52.0  # a chest on the ground comes to the hero from here
static var USES: Dictionary = {"merchant": "Trade", "altar": "Approach the altar", "trial": "Begin the trial", "spring": "Drink", "cache": "Open the cache"}.merged(Strange.USES)
const RING := 215.0  # of a trial
## kind -> [weight, first world it can appear in, seconds to stand there]. A cache needs no standing: coming near starts its
## lid, and these are the seconds that takes. A hero in a fight never stands still.
static var FINDS: Dictionary = {"merchant": [3.0, 0, 0.7], "altar": [2.0, 1, 0.9], "trial": [2.2, 0, 1.0], "titan": [1.8, 1, 0.0], "spring": [2.2, 0, 2.2], "cache": [2.4, 0, 0.7], "beacon": [0.0, 99, 5.0]}.merged(Strange.KINDS)
const RHYTHMS := {"steady": [45.0, 8.0, 0.45, 1.0], "tides": [32.0, 10.0, 0.25, 1.22], "storm": [70.0, 6.0, 0.4, 1.06]}  # period, lull, how quiet the lull is, how loud the rest
const FORMATIONS := ["ring", "column", "wall", "pincer", "escort", "battery"]

var events: Array = []  # {kind, pos, hold, state: "wait", "on" or "done", ...}
var rhythm := "steady"

var _seen := {}  # families that have joined the hunt here
var _greeted := {}  # and those already announced on this planet
var _formation_in := 0.0
var _formations: Array = []
var _strain_wave := 0


## Rolls what waits in this world. Called on arriving.
func _lay_out() -> void:
	events = []
	var roll := RandomNumberGenerator.new()
	roll.seed = hash([world.place, "finds"])
	rhythm = RHYTHMS.keys()[roll.randi() % RHYTHMS.size()]
	_formations = FORMATIONS.duplicate()
	for i in range(_formations.size() - 1, 0, -1):
		var j := roll.randi() % (i + 1)
		var x: String = _formations[i]
		_formations[i] = _formations[j]
		_formations[j] = x
	_formation_in = 50.0 if depth() < 0.2 else (24.0 if task.is_empty() else 14.0 + 8.0 * roll.randf())  # a new hero first gets a weapon or two
	_strain_wave = 0
	var sites := world.plan.sites.filter(func(at: Vector2) -> bool: return world.reachable(at))
	sites = _claim(sites, roll)
	var kinds := FINDS.keys().filter(func(k: String) -> bool: return leg >= FINDS[k][1] and (not Strange.KINDS.has(k) or Strange.bound(k, stage.id)))
	var n := mini(sites.size(), 3 + roll.randi() % 2 + int(leg >= 3))
	if not task.is_empty():  # a planet's finds are spread over its levels
		n = mini(sites.size(), 5 + roll.randi() % 3 + Planets.OMENS[omen].get("finds", 0) + perks.get("beacon2", 0) if not task.kind in ["boss", "vault"] else 1)
	for i in n:
		var total := 0.0
		for k: String in kinds:
			total += FINDS[k][0]
		var pick := roll.randf() * total
		var kind: String = kinds[-1]
		for k: String in kinds:
			pick -= FINDS[k][0]
			if pick <= 0.0:
				kind = k
				break
		if kind != "cache":  # a second cache is welcome, a second merchant is not
			kinds.erase(kind)
		var at: Vector2 = sites.pop_at(roll.randi() % sites.size())
		events.append({"kind": kind, "pos": at, "hold": 0.0, "state": "wait"})
		if kind == "titan":
			var big := _titan_kind()
			var e := spawn_foe(big, at, Data.ELITES.keys()[roll.randi() % Data.ELITES.size()])
			e.hp *= 2.0
			e.max_hp = e.hp
			e.asleep = true
			e.owed = "titan"
			events[-1].foe = e
	if not sites.is_empty() and (task.is_empty() or n > 0) and roll.randf() < (0.55 if task.is_empty() else 0.16):
		events.append({"kind": "star", "pos": sites[roll.randi() % sites.size()], "hold": 0.0, "state": "due", "at": run_length * roll.randf_range(0.25, 0.65)})
	if leg >= 1 and (task.is_empty() or n > 0) and roll.randf() < (0.55 if task.is_empty() else 0.16):
		events.append({"kind": "hunt", "pos": Vector2.ZERO, "hold": 0.0, "state": "due", "at": run_length * roll.randf_range(0.3, 0.7)})


## A level takes the places it needs before anything else is laid out. Returns what is left.
func _claim(sites: Array, _roll: RandomNumberGenerator) -> Array:
	return sites


## The heaviest of this world's hunters that can walk.
func _titan_kind() -> String:
	var best: String = brood.waves[0][0]
	for w: Array in brood.waves:
		if brood.foes[w[0]].speed > 0.0 and brood.foes[w[0]].ai != "cinder" and brood.foes[w[0]].hp > brood.foes[best].hp:
			best = w[0]
	return best


func _drop(at: Vector2, extra: Dictionary) -> void:
	var g := {"pos": world.push_out(at, 10.0), "v": 0, "heal": 0.0, "fly": 0.0}
	g.merge(extra, true)
	gems.append(g)


func _drop_motes(at: Vector2, n: int) -> void:
	for i in n * (2 if artifacts.has("scale") else 1):
		_drop(at + Vector2.from_angle(i * 2.4) * (12.0 + i * 3.0), {"mote": 1})


func _got(e: Dictionary) -> void:
	e.state = "done"
	events_done += 1
	feats[e.kind] = true


func _finds_step(dt: float) -> void:
	for e: Dictionary in events:
		match e.state:
			"due":
				if t >= e.at and boss == null and not way_open:
					_begin(e)
			"wait":
				if e.kind == "titan":
					if e.foe.hp <= 0.0:
						_got(e)
					elif not e.foe.asleep:
						e.state = "on"
					continue
				var near: bool = pos.distance_to(e.pos) < REACH
				if e.kind == "cache":
					if near:
						e.state = "opening"
						e.hold = 0.0
						sounds.append("event")
				elif near:
					e.hold += dt
					if e.hold >= FINDS[e.kind][2] and choices.is_empty():
						_open(e)
				elif not e.has("goal"):  # what a level asks for keeps the progress made
					e.hold = maxf(0.0, e.hold - dt * 0.6)  # one step aside in a fight does not cost all of it
			"opening":  # nothing stops it now, wherever the hero goes
				e.hold += dt
				if e.hold >= FINDS[e.kind][2]:
					_open(e)
			"on":
				_go_on(e, dt)
				if ended:
					return


## What the hero could use from here: {pos, line, find or gem}, or nothing.
func offer() -> Dictionary:
	var best := {}
	var near := USE
	for e: Dictionary in events:
		if e.state != "wait" or not USES.has(e.kind):
			continue
		var d := pos.distance_to(e.pos)
		if d < near:
			near = d
			best = {"pos": e.pos, "line": USES[e.kind], "find": e}
	for g: Dictionary in gems:
		if g.fly > 0.0 or not (g.has("chest") or g.has("relic")):
			continue
		var d := pos.distance_to(g.pos)
		if d < near:
			near = d
			best = {"pos": g.pos, "line": "Open the chest" if g.has("chest") else "Take the artifact", "gem": g}
	if best.is_empty() and way_open and pos.distance_to(gate.pos) < GATE:
		best = {"pos": gate.pos, "line": "Travel on", "gate": true}
	return best


## The key, the pad button, a click or a tap: uses what is offered at once. Says whether there was anything.
## clicked: the mouse button lies under a hand that fights, so it never leaves a level.
func use(clicked := false) -> bool:
	if ended or not choices.is_empty():
		return false
	var it := offer()
	if it.is_empty() or (clicked and it.has("gate")):
		return false
	if it.has("gate"):
		walk_on()
	elif it.has("gem"):
		it.gem.fly = 180.0
	elif it.find.kind == "cache":
		it.find.state = "opening"
		it.find.hold = 0.0
		sounds.append("event")
	else:
		_open(it.find)
	return true


## Something that starts by itself.
func _begin(e: Dictionary) -> void:
	e.state = "on"
	sounds.append("event")
	if e.kind == "star":
		e.left = 32.0
		say("A star has fallen", "Reach it before it goes cold")
		shake = maxf(shake, 6.0)
		return
	var at := spawn_point(30.0)
	if at == Vector2.INF:
		e.state = "done"
		return
	e.left = 48.0
	var beast := spawn_foe(_titan_kind(), at, Data.ELITES.keys()[rng.randi() % Data.ELITES.size()])
	beast.owed = "hunt"
	e.foe = beast
	e.pos = at
	for i in 6:
		spawn_foe(brood.waves[0][0], world.push_out(at + Vector2.from_angle(i * TAU / 6.0) * 60.0, 12.0))
	say("Bounty: %s" % brood.foes[beast.kind].name, "Bring it down in time and it pays double")


## The hero has stood here long enough.
func _open(e: Dictionary) -> void:
	e.hold = -3.0  # time to step away before it asks again
	sounds.append("event")
	match e.kind:
		"merchant":
			if not e.has("wares"):
				e.wares = _wares()
			choice_kind = "merchant"
			choices = e.wares + [{"type": "leave", "id": "leave", "lvl": 1}]
			if not e.has("met"):
				e.met = true
				events_done += 1
		"altar":
			choice_kind = "altar"
			choices = [{"type": "blood", "id": "blood", "lvl": 1}, {"type": "curse", "id": "curse", "lvl": 1}, {"type": "leave", "id": "leave", "lvl": 1}]
			_altar = e
		"trial":
			e.state = "on"
			e.left = 20.0 + leg
			e.out = 0.0
			e.next = 0.4
			say("The trial begins", "Stay inside the ring until it ends")
			sounds.append("trial")
		"spring":
			_got(e)
			hp = minf(max_hp, hp + max_hp * 0.35)
			_ring(e.pos, 160.0, "cyan", 0.7)
			sounds.append("spring")
			say("Clear water", "A third of your health returns")
		"cache":
			_got(e)
			var roll := rng.randf()
			var from := gems.size()
			_drop_motes(e.pos, 3 + rng.randi() % 3)
			if roll < 0.15 and not _artifacts_left().is_empty():
				_drop(e.pos, {"relic": true})
			elif roll < 0.4:
				_drop(e.pos, {"chest": true})
			else:
				_drop(e.pos, {"power": ["magnet", "bomb", "freeze", "overdrive", "heal"][rng.randi() % 5]})
			for g: Dictionary in gems.slice(from):  # all of it flies to the hero: nothing to pick up a second time
				g.fly = 180.0
			_sparks(e.pos, 22, 90.0, 60.0, 0.6, "amber")
			_ring(e.pos, 90.0, "amber", 0.5)
			say("Buried cache", "Somebody meant to come back for it")
			sounds.append("chest")


var _altar := {}


## Whether a miniboss has the hero's attention: SimMini knows.
func lord_near() -> bool:
	return false


func _artifacts_left() -> Array:
	return Data.ARTIFACTS.keys().filter(func(id: String) -> bool: return not artifacts.has(id))


func price(of: String) -> int:
	return maxi(1, int(Data.PRICES[of] * (1.0 + 0.12 * late()) * (0.67 if artifacts.has("scale") else 1.0) * (1.0 - 0.06 * perks.get("friends", 0))))


func _wares() -> Array:
	var out := []
	var left := _artifacts_left()
	if not left.is_empty():
		out.append({"type": "artifact", "id": left[rng.randi() % left.size()], "lvl": 1, "price": price("artifact")})
	out.append({"type": "mend", "id": "mend", "lvl": 1, "price": price("mend")})
	out.append({"type": "train", "id": "train", "lvl": 1, "price": price("train")})
	return out


func choose(i: int) -> void:
	if i < 0 or i >= choices.size():
		return
	var c: Dictionary = choices[i]
	if c.has("price"):
		if motes < c.price:
			sounds.append("deny")
			return
		motes -= c.price
		var rest := choices.duplicate()
		rest.remove_at(i)
		for e: Dictionary in events:
			if e.kind == "merchant" and e.has("wares"):
				e.wares.erase(c)
				if c.type == "train":  # there is always another lesson, at twice the price
					e.wares.append({"type": "train", "id": "train", "lvl": 1, "price": c.price * 2})
				if e.wares.is_empty():
					e.state = "done"
		super(i)
		feats.trade = true
		sounds.append("buy")
		if rest.size() > 1 and c.type != "train":  # a trained weapon wants its own cards first
			choice_kind = "merchant"
			choices = rest
		return
	super(i)
	match c.type:
		"blood":
			_got(_altar)
			hp = maxf(1.0, hp - max_hp * 0.35)
			hurt = 0.35
			_offer_artifacts()
		"curse":
			_got(_altar)
			chests_waiting += 1
			_drop_motes(_altar.pos, 5)
			for k in 2 + int(leg >= 4):
				var kind: String = brood.waves[k % 3][0]
				if brood.foes[kind].speed <= 0.0:
					kind = brood.waves[0][0]
				var at := world.push_out(pos + Vector2.from_angle(k * TAU / 3.0) * 330.0, 20.0)
				_hazard({"type": "circle", "pos": at, "r": 34.0, "warn": 1.4, "spawn": kind, "elite": Data.ELITES.keys()[rng.randi() % Data.ELITES.size()]})
			sounds.append("omen")


## Two to choose from, whatever they were earned by.
func _offer_artifacts() -> void:
	sounds.append("chest")
	var left := _artifacts_left()
	choices = []
	choice_kind = "artifact"
	for i in mini(2, left.size()):
		choices.append({"type": "artifact", "id": left.pop_at(rng.randi() % left.size()), "lvl": 1})
	if choices.is_empty():
		choices.append({"type": "train", "id": "train", "lvl": 1})


func _go_on(e: Dictionary, dt: float) -> void:
	if e.has("left"):
		e.left -= dt
	match e.kind:
		"star":
			if pos.distance_to(e.pos) < REACH:
				_got(e)
				xp += int(need() * 0.8)
				_drop_motes(e.pos, 3)
				_drop(e.pos + Vector2(0, 26), {"power": "overdrive"})
				_ring(e.pos, 220.0, "amber", 0.6)
				sounds.append("rise")
			elif e.left <= 0.0:
				e.state = "done"
				say("The star has gone cold", "")
		"trial":
			if pos.distance_to(e.pos) > RING:
				e.out += dt
				if e.out > 1.6:
					e.state = "done"
					say("The trial is lost", "You left the ring")
					sounds.append("deny")
				return
			e.out = maxf(0.0, e.out - dt)
			e.next -= dt
			if e.next <= 0.0 and enemies.size() < Data.TUNE.enemy_cap:
				e.next = maxf(0.28, 0.7 - 0.04 * late())
				var striker: bool = rng.randf() < 0.16 and _seen.size() > 0
				var kind: String = _seen.keys()[rng.randi() % _seen.size()] if striker else brood.waves[0][0]
				var at := world.push_out(e.pos + Vector2.from_angle(rng.randf() * TAU) * (RING + 210.0), 14.0)
				if world.reachable(at) and at.distance_to(pos) > 170.0:
					_hazard({"type": "circle", "pos": at, "r": 20.0, "warn": 0.7, "spawn": kind})
			if e.left <= 0.0:
				_got(e)
				_drop(e.pos, {"chest": true})
				_drop_motes(e.pos, 5)
				_blast(e.pos, RING * 1.2, 60.0 * might(), 40.0, "amber", "power")
				say("The trial is won", "Take what it guarded")
				sounds.append("rise")
		"titan":
			if e.foe.hp <= 0.0:
				_got(e)
		"hunt":
			e.pos = e.foe.pos
			if e.foe.hp <= 0.0:
				_got(e)
			elif e.left <= 0.0:
				e.state = "done"
				e.foe.owed = ""
				say("The trail is lost", "It is still out there")


## What a marked foe pays when it falls.
func _fallen(e: Foe) -> void:
	super(e)
	if e.elite != "":
		_drop_motes(e.pos, 2)
		if world_elites % 3 == 2:
			_drop(e.pos, {"power": ["magnet", "bomb", "freeze", "overdrive"][rng.randi() % 4]})
		if artifacts.has("bell") and paying == 0 and e.owed != "nothing":  # counted only after this
			_drop(e.pos + Vector2(26, 0), {"chest": true})
	match e.owed:
		"titan":
			if not _artifacts_left().is_empty():
				_drop(e.pos + Vector2(0, 30), {"relic": true})
			_drop_motes(e.pos, 4)
		"hunt":
			_drop(e.pos + Vector2(-26, 0), {"chest": true})
			_drop_motes(e.pos, 5)
			say("Bounty claimed", "")
			sounds.append("rise")


## What the hero might want to know the way to: [kind, place, seconds left or -1].
func goals() -> Array:
	var out := []
	for e: Dictionary in events:
		if e.has("goal"):
			continue  # SimGoals speaks for these
		if e.state == "on" and e.kind != "titan":
			if e.has("left"):
				out.append([e.kind, e.pos, e.left])
			elif pos.distance_to(e.pos) < 900.0:
				out.append([e.kind, e.pos, -1.0])
		elif e.state == "wait" and e.kind != "cache" and pos.distance_to(e.pos) < 900.0:
			out.append([e.kind, e.pos, -1.0])
	return out


# ---- the crowd -------------------------------------------------------------------------------------------------------
## How hard the hunt presses right now, as a share of the stage's rate.
func _pressure(k: float) -> float:
	var r: Array = RHYTHMS[rhythm]
	if k > 0.2 and fmod(t, r[0]) > r[0] - r[1]:
		return r[2]
	return r[3] * (1.3 if rhythm == "storm" and k > 0.7 else 1.0)


## How hard a place is, beyond the health of its foes: planets behind you and how far into this one.
func _hour() -> float:
	return late() + over.x


func _formation_step(dt: float) -> void:
	_formation_in -= dt
	if way_open or _formation_in > 0.0 or boss != null or lord_near() or (t > run_length - 12.0 and task.is_empty()) or _tyrant_in >= 0.0 or t > run_length * 2.5:
		return
	_formation_in = maxf(13.0, 32.0 - 2.3 * _hour()) + rng.randf() * 8.0
	_form(_formations[_strain_wave % _formations.size()])
	_strain_wave += 1
	if _hour() > 1.5 and rng.randf() < 0.12 * _hour():  # later, two at once, from two sides
		_form(_formations[(_strain_wave + 2) % _formations.size()])


const STRIKERS := ["stalker", "mauler", "diver", "hound", "cinder", "leaper"]


func _form(shape: String) -> void:
	var swarm: String = brood.waves[0][0]
	var met := _seen.keys().filter(func(k: String) -> bool: return brood.foes[k].speed > 0.0)
	var strikers := met.filter(func(k: String) -> bool: return brood.foes[k].ai in STRIKERS)
	# later the ranks hold something that leaps out of them, so walking away from the slow ones is no longer enough
	var rank := func(i: int) -> String: return strikers[i % strikers.size()] if _hour() >= 3.0 and i % 4 == 1 and not strikers.is_empty() else swarm
	var n := 8 + int(_hour() * 2.0)
	var from := Vector2.from_angle((rng.randi() % 4) * PI * 0.5).round()
	var edge: float = (WIDEST * 0.5 * from).length() + 60.0  # just outside what any screen shows
	match shape:
		"ring":
			for i in n + 4:
				_enter(rank.call(i), pos + Vector2.from_angle(i * TAU / (n + 4)) * 1060.0)
		"column":
			for i in n + 2:
				_enter(rank.call(i), pos + from * (edge + (i / 2) * 42.0) + from.orthogonal() * (22.0 if i % 2 else -22.0))
		"wall":
			for i in n:
				_enter(rank.call(i), pos + from * edge + from.orthogonal() * (i - n * 0.5) * 48.0)
		"pincer":
			for s: float in [-1.0, 1.0]:
				for i in n / 2 + 1:
					_enter(rank.call(i), pos + from * s * (edge + (i % 3) * 40.0) + from.orthogonal() * (i / 3 - 1) * 44.0)
		"escort":
			var chief: String = _titan_kind() if met.has(_titan_kind()) else swarm
			if _hour() > 4.0:  # by now a champion leads them
				var at := spawn_point(brood.foes[chief].r)
				if at != Vector2.INF:
					spawn_foe(chief, at, Data.ELITES.keys()[rng.randi() % Data.ELITES.size()]).owed = "nothing"  # it leads, it carries no chest
			_enter(chief, pos + from * (edge + 60.0))
			for i in n - 2:
				_enter(rank.call(i), pos + from * (edge + 60.0) + Vector2.from_angle(i * TAU / (n - 2)) * 74.0)
		_:  # a battery: shooters behind a screen
			var shooters := met.filter(func(k: String) -> bool: return brood.foes[k].ai in ["caster", "wisp", "gunner", "spitter", "blinker"])
			for i in 3 + int(_hour() * 0.5):
				_enter(shooters[0] if not shooters.is_empty() else swarm, pos + from * (edge + 90.0) + from.orthogonal() * (i - 1.5) * 60.0)
			for i in n - 3:
				_enter(rank.call(i), pos + from * edge + from.orthogonal() * (i - n * 0.4) * 44.0)


## Comes in off screen, on ground that leads to the hero, or not at all.
func _enter(kind: String, at: Vector2) -> void:
	if enemies.size() >= Data.TUNE.enemy_cap - 20:
		return
	at = world.push_out(at.clamp(Vector2(60, 60), world.size - Vector2(60, 60)), brood.foes[kind].r)
	if Rect2((pos - WIDEST * 0.5).clamp(Vector2.ZERO, world.size - WIDEST), WIDEST).has_point(at) or at.distance_to(pos) > 1400.0 or not world.reachable(at) or world.blocked(at, 12.0):
		at = spawn_point(brood.foes[kind].r)
	if at != Vector2.INF:
		spawn_foe(kind, at)


# ---- strains ---------------------------------------------------------------------------------------------------------
## The one thing that sets a creature of this world apart from its family elsewhere.
func _strain_step(e: Foe, dt: float) -> void:
	match e.strain:
		"frenzied":
			if e.hp < e.max_hp * 0.5 and e.speed > 0.0 and e.wind <= 0.0:
				e.pos += e.dir * e.speed * 0.6 * dt
		"weaving":
			if e.wind <= 0.0 and e.dash <= 0.0:
				e.pos += e.dir.orthogonal() * sin(t * 5.0 + e.phase * TAU) * 95.0 * dt
		"mending":
			if e.venom == 0 and e.elite == "":
				e.hp = minf(e.max_hp, e.hp + e.max_hp * 0.035 * dt)


func _strain_fall(e: Foe) -> void:
	if brood.foes[e.kind].get("strain", "") == "spined":
		for i in 5:
			_foe_shot(e.pos, e.phase * TAU + i * TAU / 5.0, 125.0, 6.0, false)
