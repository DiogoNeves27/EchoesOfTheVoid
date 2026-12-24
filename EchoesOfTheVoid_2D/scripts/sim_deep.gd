class_name SimDeep
extends SimForge
## The weapons, disciplines and augments that turn up farther out (deep.gd).

const AUGMENT_PAIR := 8  # from this many tyrants on, a weapon can carry two
const NEAR_HOME := 150.0

var skin := 0.0  # a barrier: it takes blows before health does
var at_home := false  # near something the hero has set down
var run_t := 0.0  # Running Start: seconds left
var tail: Array = []  # Tailwind: when each of the last falls was
var _augs := {}  # weapon -> its augments
var _home_in := 0.0
var _thirst_in := 0.0
var _shake_in := 0.0
var _splinters := 0.0  # how many bursts of splinters may still happen now
var _leaping := false


func augments(source: String) -> Array:
	return _augs.get(source, [])


## Called whenever the build changes.
func _know_augments() -> void:
	_augs = {}
	for w: Dictionary in weapons:
		if w.has("aug") and not w.aug.is_empty():
			_augs[w.id] = w.aug


func _two_edges() -> int:
	return weapons.filter(func(w: Dictionary) -> bool: return "twoedged" in w.get("aug", [])).size()


func _made(w: Dictionary, dt: float) -> bool:
	match w.id:
		"breaker", "deluge":
			_breaker(w, dt)
		"posts", "cradle":
			_posts(w, dt)
		"stampede", "wildhunt":
			_stampede(w, dt)
		"debt", "bloodmoon":
			_debt(w, dt)
		_:
			return super(w, dt)
	return true


func _weapon_step(w: Dictionary, dt: float) -> void:
	var before: float = w.t
	super(w, dt)
	if ended or w.t <= before:
		return
	var held := augments(w.id)
	if held.is_empty():
		return
	if "slowhand" in held and w.t > 0.15:
		w.t *= 2.0
	if "relay" in held:
		for o: Dictionary in weapons:
			if o != w:
				o.t -= 0.1


# ---- the weapons ------------------------------------------------------------------------------------------------------
## A wave as wide as it is said to be. It takes along whoever it meets, and a wall in the way is where that ends.
func _breaker(w: Dictionary, dt: float) -> void:
	var flood: bool = w.id == "deluge"
	var l := mini(w.lvl, 5)
	var wide: float = (150.0 if flood else [0, 78, 98, 98, 104, 116][l]) * area
	if not w.has("waves"):
		w.waves = []
	for q: Dictionary in w.waves:
		q.t += dt
		var back: bool = flood and q.t > q.life * 0.5
		if back and not q.turned:
			q.turned = true
			q.hits = {}
		if back:
			q.a = lerp_angle(q.a, (q.pos - pos).angle(), minf(1.0, dt * 6.0))  # it faces out while it is drawn home
		var way := Vector2.from_angle(q.a) * (-1.0 if back else 1.0)
		q.pos += way * 340.0 * dt
		if not back and world.in_wall(q.pos):
			q.t = maxf(q.t, q.life * 0.5 if flood else q.life)
			continue
		var side := Vector2.from_angle(q.a).orthogonal()
		for e: Foe in foes_around(q.pos, wide):
			var off: Vector2 = e.pos - q.pos
			if absf(off.dot(way)) > 26.0 + e.r or absf(off.dot(side)) > wide:
				continue
			if not q.hits.has(e):
				q.hits[e] = 0
				hurt_foe(e, (88.0 if flood else [0, 34, 42, 50, 54, 66][l]) * dmg_mul, e.pos, 0.0, w.id)
				if ended:
					return
			if e.hp <= 0.0 or e == boss or e.speed <= 0.0 or e.ai in ["none", "lord"] or e.asleep:
				continue
			e.reel = t
			var heavy: bool = brood.foes[e.kind].get("heavy", false) or e.elite != ""
			var to: Vector2 = e.pos + way * (120.0 if heavy else 330.0) * dt
			if world.blocked(to, minf(e.r, 14.0)):
				if q.hits[e] == 0:  # broken against it
					q.hits[e] = 1
					_sparks(e.pos, 5, 60.0, 110.0, 0.35, "ice")
					sounds.append("bash")
					hurt_foe(e, (120.0 if flood else [0, 46, 56, 78, 84, 104][l]) * dmg_mul, e.pos, 0.0, w.id)
					if ended:
						return
			else:
				e.pos = to
		if flood or l >= 5:
			for s: Dictionary in foe_shots:
				var off: Vector2 = s.pos - q.pos
				if s.life > 0.0 and absf(off.dot(way)) < 24.0 and absf(off.dot(side)) < wide:
					s.life = 0.0
					blocked_shots += 1
	w.waves = w.waves.filter(func(q: Dictionary) -> bool: return q.t < q.life)
	w.t -= dt
	if w.t > 0.0:
		return
	var way := _sight(420.0)
	if is_nan(way):
		return
	w.t = (2.3 if flood else 1.75 if l >= 4 else 2.2) * cd_mul
	w.aim = way
	for turn: float in ([0.0, PI] if flood else [0.0]):
		w.waves.append({"pos": pos + Vector2.from_angle(way + turn) * 20.0, "a": way + turn, "t": 0.0, "life": 1.9 if flood else 1.25 if l >= 3 else 0.95, "hits": {}, "turned": false, "wide": wide})
	sounds.append("quake")


## The pairs of posts that have light between them.
func strings(w: Dictionary) -> Array:
	var out := []
	var all: Array = w.get("posts", [])
	for i in all.size():
		for j in range(i + 1, all.size()):
			if w.id == "cradle" or j == i + 1 or (w.lvl >= 5 and i == 0 and j == all.size() - 1 and j > 1):
				if all[i].pos.distance_to(all[j].pos) < 420.0:
					out.append([all[i].pos, all[j].pos])
	return out


func _posts(w: Dictionary, dt: float) -> void:
	var web: bool = w.id == "cradle"
	var l := mini(w.lvl, 5)
	if not w.has("posts"):
		w.posts = []
		w.beat = 0.0
	for q: Dictionary in w.posts:
		q.life -= dt
	w.posts = w.posts.filter(func(q: Dictionary) -> bool: return q.life > 0.0 and q.pos.distance_to(pos) < 800.0)
	w.beat -= dt
	if w.beat <= 0.0 and w.posts.size() > 1:
		w.beat = 0.25
		var lines := strings(w)
		var burnt := {}
		for line: Array in lines:
			var a: Vector2 = line[0]
			var b: Vector2 = line[1]
			for e: Foe in foes_around((a + b) * 0.5, a.distance_to(b) * 0.5 + 6.0):
				if not burnt.has(e) and Geometry2D.get_closest_point_to_segment(e.pos, a, b).distance_to(e.pos) < e.r + 8.0:
					burnt[e] = true
					e.slow = maxf(e.slow, 0.5)
		for e: Foe in burnt:
			hurt_foe(e, (22.0 if web else [0, 13, 14, 18, 20, 24][l]) * dmg_mul, e.pos, 0.0, w.id, false)
			if ended:
				return
	w.t -= dt
	if w.t > 0.0 or (nearest(pos, 560.0) == null and w.posts.size() > 1):
		return
	if not w.posts.is_empty() and w.posts[-1].pos.distance_to(pos) < 90.0:
		return
	w.t = (0.9 if web else 1.1 if l >= 4 else 1.5) * cd_mul
	w.posts.append({"pos": pos, "life": 11.0 * duration, "born": t})
	if w.posts.size() > (7 if web else [0, 3, 4, 4, 5, 6][l]):
		w.posts.pop_front()
	sounds.append("build")


func _herd(w: Dictionary, way: float, n: int) -> void:
	for i in n:
		var side := (i - (n - 1) * 0.5)
		w.herd.append({"pos": pos + Vector2.from_angle(way).orthogonal() * side * 30.0 - Vector2.from_angle(way) * absf(side) * 16.0, "a": way, "t": 0.0, "hits": {}, "turned": false})
	w.aim = way
	sounds.append("rush")


func _stampede(w: Dictionary, dt: float) -> void:
	var hunt: bool = w.id == "wildhunt"
	var l := mini(w.lvl, 5)
	if not w.has("herd"):
		w.herd = []
	var life := 1.7 if hunt else 0.95
	var r: float = (34.0 if hunt else 25.0) * area
	for q: Dictionary in w.herd:
		q.t += dt
		if hunt and not q.turned and q.t > life * 0.5:
			q.turned = true
			q.hits = {}
			q.a = (pos - q.pos).angle()
		q.pos += Vector2.from_angle(q.a) * 560.0 * dt
		for e: Foe in foes_around(q.pos, r):
			if q.hits.has(e) or e.ai == "none":
				continue
			q.hits[e] = true
			hurt_foe(e, (58.0 if hunt else [0, 26, 34, 36, 40, 46][l]) * dmg_mul, q.pos - Vector2.from_angle(q.a) * 20.0, 26.0, w.id)
			if ended:
				return
			if (hunt or l >= 4) and dash_cd > 0.0:
				dash_cd = maxf(0.3, dash_cd - 0.03)
	w.herd = w.herd.filter(func(q: Dictionary) -> bool: return q.t < life)
	w.t -= dt
	if w.t > 0.0:
		return
	var way := _sight(480.0)
	if is_nan(way):
		return
	w.t = (1.5 if hunt else 1.9) * cd_mul
	_herd(w, way, 2 if hunt else 1)


## The hero has begun a dash.
func _dashed() -> void:
	if _rank("runup") > 0:
		run_t = 2.0
	for w: Dictionary in weapons:
		if w.id in ["stampede", "wildhunt"] and w.has("herd") and w.herd.size() < 27:
			_herd(w, dash_dir.angle(), 9 if w.id == "wildhunt" else [0, 3, 3, 5, 5, 7][mini(w.lvl, 5)])


## Paid for in health. What a shot fells gives back what is owed, never more.
func _debt(w: Dictionary, dt: float) -> void:
	w.t -= dt
	if w.t > 0.0:
		return
	var moon: bool = w.id == "bloodmoon"
	var l := mini(w.lvl, 5)
	var way := _sight(520.0)
	if is_nan(way):
		return
	w.t = (0.8 if moon else 0.85 if l >= 4 else 1.05) * cd_mul
	w.aim = way
	var dmg: float = (92.0 if moon else [0, 62, 80, 86, 92, 96][l]) * dmg_mul
	if moon:
		dmg *= 2.0 - hp / max_hp
	elif hp > max_hp * 0.3:
		hp -= max_hp * 0.01
		w.owed = w.get("owed", 0.0) + max_hp * 0.01
	else:
		dmg *= 0.6  # nothing left to borrow
	var n := 3 if moon else 2 if l >= 5 else 1
	for i in n:
		_shoot("blood", pos, way + (i - (n - 1) * 0.5) * 0.2, 640.0, 12.0, dmg, 4 if moon or l >= 3 else 2, 0.9, w.id, "amber")
	sounds.append("rail")


# ---- what the disciplines and the augments do --------------------------------------------------------------------------
func _haste_more() -> float:
	return super() * (1.0 + 0.04 * _rank("homestead") if at_home else 1.0)


## How much faster the hero walks for now.
func tailwind() -> float:
	return 1.0 + minf(0.24, 0.04 * tail.size())


func _worked(e: Foe, dmg: float, source: String) -> float:
	dmg = super(e, dmg, source)
	if source == "hazard":
		return dmg
	if _rank("offbalance") > 0 and (t - e.reel < 1.5 or e.knock.length() > 40.0):
		dmg *= 1.0 + 0.1 * _rank("offbalance")
	if run_t > 0.0:
		dmg *= 1.0 + 0.08 * _rank("runup")
	if t < e.branded and e.brand_by != source:
		dmg *= 1.2
	for id: String in augments(source):
		dmg *= Deep.AUGMENTS[id].get("mul", 1.0)
		match id:
			"lastword":
				dmg *= lerpf(1.7, 0.85, hp / max_hp)
			"kingslayer":
				dmg *= 1.45 if e == boss or e.ai == "lord" or e.elite != "" else 0.8
	return dmg


func _struck(e: Foe, dmg: float, source: String) -> void:
	super(e, dmg, source)
	e.by = source
	if ended or _leaping:
		return
	var held := augments(source)
	if held.is_empty() or e.ai == "none":
		return
	var w := weapon(source)
	if w.is_empty():
		return
	w.count = w.get("count", 0) + 1
	for id: String in held:
		match id:
			"warding":
				if w.count % 20 == 0:
					skin = maxf(skin, minf(max_hp * 0.12, skin + max_hp * 0.04))
			"barbed":
				if e != boss and e.speed > 0.0 and e.ai != "lord" and e.pos.distance_to(pos) > 70.0:
					e.knock = (pos - e.pos).normalized() * (70.0 if e.elite != "" or brood.foes[e.kind].get("heavy", false) else 190.0)
					e.reel = t
			"brand":
				e.branded = t + 3.0
				e.brand_by = source
			"livewire":
				if w.count % 6 == 0:
					_leaping = true
					var left := 3
					for o: Foe in foes_around(e.pos, 190.0):
						if o != e and o.ai != "none" and left > 0:
							left -= 1
							fx.append({"type": "zap", "line": PackedVector2Array([e.pos, o.pos]), "t": 0.0, "life": 0.14})
							hurt_foe(o, minf(dmg, 60.0 * might()) * 0.6, e.pos, 0.0, source, false)
							if ended:
								break
					_leaping = false
			"shotbreaker":
				if t > w.get("broke", -1.0) + 0.1:
					w.broke = t
					for q: Dictionary in foe_shots:
						if q.life > 0.0 and q.pos.distance_to(e.pos) < 85.0:
							q.life = 0.0
							blocked_shots += 1
							_sparks(q.pos, 2, 40.0, 60.0, 0.2, "cyan")
			"aftershock":
				if _shake_in <= 0.0:
					_shake_in = 2.0
					_leaping = true
					_blast(pos, 135.0, 20.0 * dmg_mul, 46.0, "ice", source)
					_leaping = false
		if ended:
			return


func _fallen(e: Foe) -> void:
	super(e)
	if e.ai == "none" or e.risen:
		return
	var w := weapon(e.by)
	if w.is_empty():
		return
	if w.id == "debt" and w.get("owed", 0.0) > 0.0:
		var back := minf(w.owed, max_hp * 0.015)
		w.owed -= back
		hp = minf(max_hp, hp + back)
	elif w.id == "bloodmoon" and _thirst_in <= 0.0:
		_thirst_in = 1.0
		hp = minf(max_hp, hp + max_hp * 0.006 * mending())
	var held := augments(e.by)
	if held.is_empty():
		return
	w.falls = w.get("falls", 0) + 1
	for id: String in held:
		match id:
			"splinter":
				if _splinters >= 1.0:
					_splinters -= 1.0
					for i in 5:
						_shoot("bolt", e.pos, e.phase * TAU + i * TAU / 5.0, 430.0, 7.0, 9.0 * might(), 1, 0.4, "splinters", "void")
			"thirst":
				if _thirst_in <= 0.0:
					_thirst_in = 1.0
					hp = minf(max_hp, hp + max_hp * 0.005 * mending())
			"scorch":
				if w.falls % 5 == 0:
					patches.append({"pos": e.pos, "r": 62.0 * area, "dot": 9.0 * might(), "life": 2.6 * duration, "tick": 0.2, "source": "scorch"})
			"tailwind":
				tail.append(t)
			"gleaning":
				if w.falls % 40 == 0:
					gems.append({"pos": e.pos, "v": 0, "heal": 0.0, "fly": 0.0, "mote": 1})
				if w.falls % 80 == 0:
					gems.append({"pos": e.pos + Vector2(12, 0), "v": 0, "heal": 20.0, "fly": 0.0})


func _guarded(taken: float) -> float:
	taken = super(taken)
	if at_home:
		taken *= 1.0 - 0.06 * _rank("homestead")
	if run_t > 0.0:
		taken *= 1.0 - 0.06 * _rank("runup")
	return taken * (1.0 + 0.12 * _two_edges())


## What the barrier leaves of a blow.
func _skinned(taken: float) -> float:
	var held := minf(skin, taken)
	skin -= held
	return taken - held


func skin_most() -> float:
	return max_hp * [0.0, 0.08, 0.14, 0.2, 0.26, 0.32][_rank("stillwater")]


func _arsenal_step(dt: float) -> void:
	super(dt)
	if ended:
		return
	run_t = maxf(0.0, run_t - dt)
	_thirst_in = maxf(0.0, _thirst_in - dt)
	_shake_in = maxf(0.0, _shake_in - dt)
	_splinters = minf(5.0, _splinters + dt * 9.0)
	while not tail.is_empty() and t - tail[0] > 3.0:
		tail.pop_front()
	if untouched > 4.0 and skin < skin_most():
		skin = minf(skin_most(), skin + skin_most() * dt / 3.0)
	_home_in -= dt
	if _home_in <= 0.0:
		_home_in = 0.25
		at_home = _rank("homestead") > 0 and _near_own()


## Whether something the hero has set down stands close by.
func _near_own() -> bool:
	var close := func(q: Dictionary) -> bool: return q.pos.distance_to(pos) < NEAR_HOME
	if mines.any(close) or patches.any(close):
		return true
	for w: Dictionary in weapons:
		for key: String in ["posts", "guns", "signs"]:
			if w.has(key) and w[key].any(close):
				return true
	return false


func _forge_enter() -> void:
	super()
	skin = 0.0
	run_t = 0.0
	at_home = false
	tail.clear()


# ---- the cards ----------------------------------------------------------------------------------------------------------
func open_to(id: String) -> bool:
	return leg >= Deep.opens(id)


func options() -> Array:
	return super().filter(func(o: Dictionary) -> bool: return o.lvl > 1 or open_to(o.id))


func _card_weight(o: Dictionary) -> float:
	var v := super(o)
	return maxf(v, 2.4 if Deep.opens(o.id) == leg else 1.6) if o.lvl == 1 and Deep.OPENS.has(o.id) else v


## How many augments a journey can carry by now: one more for each tyrant broken.
func augment_room() -> int:
	return 0 if leg == 0 else mini(leg + 1, weapons.size() * (2 if leg >= AUGMENT_PAIR else 1))


## An augment for a weapon that is held. With nothing left to add, one that takes the place of another. Empty if there is none to give.
func _augment_card() -> Dictionary:
	var used := []
	var n := 0
	for w: Dictionary in weapons:
		used.append_array(w.get("aug", []))
	n = used.size()
	var full := n >= augment_room()
	var pairs := []
	for id: String in Deep.AUGMENTS:
		if used.has(id) or banished.has(id) or not open_to(id):
			continue
		for w: Dictionary in weapons:
			if w.id in Deep.AUGMENTS[id].get("not", []):
				continue
			var held: int = w.get("aug", []).size()
			if (held > 0) if full else (held < (2 if leg >= AUGMENT_PAIR else 1)):
				pairs.append([id, w])
	if leg == 0 or pairs.is_empty():
		return {}
	var fresh := pairs.filter(func(q: Array) -> bool: return Deep.opens(q[0]) == leg)
	var from: Array = fresh if not fresh.is_empty() and rng.randf() < 0.5 else pairs
	var pick: Array = from[rng.randi() % from.size()]
	var card := {"type": "augment", "id": pick[0], "weapon": pick[1].id, "lvl": 1}
	if full:
		card.over = pick[1].aug[0]
	return card


## With every place taken: something new, for the least of what is held, at the level that one had.
func _swap_card() -> Dictionary:
	var arms := rng.randf() < 0.5
	var held: Array = weapons.filter(func(w: Dictionary) -> bool: return not Data.WEAPONS[w.id].get("evolved", false)).map(func(w: Dictionary) -> Array: return [w.id, w.lvl]) if arms \
		else passives.keys().filter(func(id: String) -> bool: return not Data.EVOLUTIONS.any(func(v: Dictionary) -> bool: return v.with == id and not weapon(v.from).is_empty())).map(func(id: String) -> Array: return [id, passives[id]])
	if held.is_empty() or (weapons.size() < weapon_slots() if arms else passives.size() < passive_slots()):
		return {}
	var least: Array = held.reduce(func(a: Array, b: Array) -> Array: return b if b[1] < a[1] else a)
	var table: Dictionary = Data.WEAPONS if arms else Data.PASSIVES
	var left := table.keys().filter(func(id: String) -> bool:
		return not table[id].get("evolved", false) and not banished.has(id) and open_to(id) and (weapon(id).is_empty() and not Data.EVOLUTIONS.any(func(v: Dictionary) -> bool: return v.from == id and not weapon(v.to).is_empty()) if arms else not passives.has(id)))
	if left.is_empty():
		return {}
	var fresh := left.filter(func(id: String) -> bool: return Deep.OPENS.has(id))
	var from: Array = fresh if not fresh.is_empty() and rng.randf() < 0.5 else left
	var id: String = from[rng.randi() % from.size()]
	return {"type": "swap", "id": id, "over": least[0], "kind": "weapon" if arms else "passive", "lvl": mini(least[1], table[id].max)}


## A hand of three. Farther out one of them may change a weapon instead of raising it, and a finished build is offered other ways to go.
func _draw_cards(first_is_weapon: bool) -> Array:
	var picks := super(first_is_weapon)
	if leg == 0 or first_is_weapon:
		return picks
	var n := 0
	for w: Dictionary in weapons:
		n += w.get("aug", []).size()
	var plain := func(c: Dictionary) -> bool: return c.type == "master"
	var done := picks.any(plain)
	if n < augment_room() and (choice_kind == "chest" or done or rng.randf() < 0.35) or done and rng.randf() < 0.3:
		_deal(picks, _augment_card())
	if (weapons.size() >= weapon_slots() or passives.size() >= passive_slots()) and rng.randf() < (0.4 if done else 0.15):
		_deal(picks, _swap_card())
	return picks


## Takes the place of a mastery card if there is one, or else of the last that is not an evolution.
func _deal(picks: Array, card: Dictionary) -> void:
	if card.is_empty():
		return
	for want: Array in [["master"], ["weapon", "passive"]]:
		for i in range(picks.size() - 1, -1, -1):
			if picks[i].type in want:
				picks[i] = card
				return


func choose(i: int) -> void:
	if i >= 0 and i < choices.size():
		var c: Dictionary = choices[i]
		if c.type == "augment":
			var w := weapon(c.weapon)
			w.aug = w.get("aug", []).filter(func(id: String) -> bool: return id != c.get("over", "")) + [c.id]
		elif c.type == "swap" and c.kind == "weapon":
			var w := weapon(c.over)
			for key: String in w.keys():
				if not key in ["aug"]:
					w.erase(key)
			w.merge({"id": c.id, "lvl": c.lvl, "t": 0.2}, true)
			if w.has("aug"):  # what does nothing for the new one is lost
				w.aug = w.aug.filter(func(id: String) -> bool: return not c.id in Deep.AUGMENTS[id].get("not", []))
			if mastery.has(c.over):
				mastery[c.id] = maxi(mastery.get(c.id, 0), mastery[c.over])
				mastery.erase(c.over)
		elif c.type == "swap":
			passives.erase(c.over)
			passives[c.id] = c.lvl
	super(i)
