class_name SimStrange
extends SimEvents
## The stranger things to be found: errands, riddles, bargains and rings nobody has to step into. Some live on certain planets only.

const STAKE := 5
const STONES := 130.0  # how far the four stones stand from the middle

var fury_t := 0.0  # a borrowed blade


func _reveal(_at: Vector2, _cells: Vector2i) -> void:
	pass


func _lay_out() -> void:
	fury_t = 0.0
	super()
	for e: Dictionary in events:
		match e.kind:
			"vein":
				e.foe = spawn_foe("pod", e.pos)
				e.foe.hp *= 3.0
				e.foe.max_hp = e.foe.hp
				e.foe.ai = "vein"
				e.foe.dmg = 0.0
				e.state = "on"
				e.next = 0.75
			"oasis":
				e.pools = [e.pos]
				for i in 2:
					var at := world.push_out(e.pos + Vector2.from_angle(e.pos.x + i * 1.9) * 330.0, 46.0)
					e.pools.append(at if world.reachable(at) and at.distance_to(e.pos) > 150.0 else e.pos + Vector2(110 - i * 220, 60))
				e.real = int(e.pos.y) % 3
				e.state = "on"
			"pages":
				e.pages = [e.pos]
				for i in 60:
					var at := world.push_out(e.pos + Vector2.from_angle(i * 2.4 + e.pos.x) * (380.0 + i * 24.0), 24.0)
					if e.pages.size() < 5 and world.reachable(at) and e.pages.all(func(o: Vector2) -> bool: return o.distance_to(at) > 330.0):
						e.pages.append(at)
				e.all = e.pages.size()
				e.state = "on"


## A place some way off that can be walked to.
func _elsewhere(from: Vector2) -> Vector2:
	var far: Array = world.plan.sites.filter(func(at: Vector2) -> bool: return world.reachable(at) and at.distance_to(from) > 700.0 and at.distance_to(from) < 2200.0)
	return far[rng.randi() % far.size()] if not far.is_empty() else world.start


func _pays(e: Dictionary, n: int, extra: Array) -> void:
	_got(e)
	_drop_motes(pos + Vector2(0, 30), n)
	for i in extra.size():
		if extra[i] == "relic" and _artifacts_left().is_empty():
			extra[i] = "chest"
		_drop(pos + Vector2(40 + i * 34, 10), {extra[i]: true} if extra[i] in ["chest", "relic"] else {"power": extra[i]})
	_ring(pos, 200.0, "amber", 0.6)
	sounds.append("rise")


func _ambush(at: Vector2, n: int, champions: int) -> void:
	for i in n:
		var spot := world.push_out(at + Vector2.from_angle(i * TAU / n) * 300.0, 16.0)
		if world.reachable(spot):
			var h := {"type": "circle", "pos": spot, "r": 24.0, "warn": 1.1, "spawn": brood.waves[i % 2 if i < 2 else 0][0]}
			if i < champions:
				h.elite = Data.ELITES.keys()[rng.randi() % Data.ELITES.size()]
				if brood.foes[h.spawn].speed <= 0.0:
					h.spawn = brood.waves[0][0]
			_hazard(h)


func _loses(e: Dictionary, title: String, line: String) -> void:
	e.state = "done"
	say(title, line)
	sounds.append("deny")


func _open(e: Dictionary) -> void:
	if e.kind in ["wager", "forge"]:
		var cost: int = STAKE if e.kind == "wager" else e.get("cost", 6)
		if motes < cost:
			e.hold = -3.0
			sounds.append("deny")
			say("Not enough motes", "It asks for %d" % cost)
			return
		motes -= cost
	super(e)
	match e.kind:
		"parcel":
			e.state = "on"
			e.from = e.pos
			e.pos = _elsewhere(e.pos)
			e.left = 14.0 + e.from.distance_to(e.pos) / 90.0
			_formation_in = minf(_formation_in, 3.0)
			say("A sealed parcel", "Bring it to the mark before the time is up")
		"duel":
			e.state = "on"
			e.left = 60.0
			e.out = 0.0
			e.foe = spawn_foe(_titan_kind(), world.push_out(e.pos + Vector2.from_angle(face) * 130.0, 22.0), Data.ELITES.keys()[rng.randi() % Data.ELITES.size()])
			e.foe.hp *= 1.6
			e.foe.max_hp = e.foe.hp
			e.foe.owed = "nothing"
			say("A duel", "Nobody else may enter the ring. Do not leave it")
			sounds.append("trial")
		"wager":
			e.plays = e.get("plays", 0) + 1
			sounds.append("dice")
			if rng.randf() < 0.55:
				_drop_motes(e.pos, 11)
				say("The dice are kind", "Eleven motes")
				sounds.append("rise")
			else:
				_ambush(pos, 5, 1 + int(leg >= 5))
				say("The dice are not", "The house collects")
				sounds.append("omen")
			if e.plays >= 3:
				_got(e)
			else:
				feats.wager = true
		"captive":
			e.state = "on"
			e.left = 45.0
			e.next = 0.5
			e.ally = e.pos
			sounds.append("cage")
			say("Freed", "For a while they fight at your side")
		"chimes":
			e.state = "on"
			e.left = 40.0
			e.order = [0, 1, 2, 3]
			for i in range(3, 0, -1):
				var j := rng.randi() % (i + 1)
				var x: int = e.order[i]
				e.order[i] = e.order[j]
				e.order[j] = x
			e.n = 0
			e.show = 3.2
			e.slips = 0
			e.stones = range(4).map(func(i: int) -> Vector2: return world.push_out(e.pos + Vector2.from_angle(i * TAU / 4.0 + 0.78) * STONES, 14.0))
			say("Four stones sing", "Watch the order, then touch them the same way")
		"tear":
			e.state = "on"
			e.wave = 0
			e.left = 13.0
			e.next = 0.5
			e.out = 0.0
			sounds.append("tear")
			say("The tear opens", "Each wave pays more. Step out of the ring to close it")
			sounds.append("trial")
		"grave":
			_got(e)
			fury_t = 45.0
			_ambush(pos, 3, 1)
			say("A borrowed blade", "+35% damage for a while. Its owner wants it back")
			sounds.append("omen")
		"thaw":
			e.state = "on"
			e.warm = 0.0
			_formation_in = minf(_formation_in, 2.0)
			say("Somebody is in there", "Stay close until the ice gives")
		"terminal":
			_got(e)
			_reveal(e.pos, Vector2i(46, 34))
			_drop_motes(e.pos, 3)
			_formation_in = minf(_formation_in, 1.0)
			say("The city shows its streets", "It also knows where you are")
			sounds.append("rise")
		"flower":
			e.state = "on"
			e.fed = 0
			e.want = 16 + 2 * mini(leg, 8)
			say("It is hungry", "Whatever falls inside the ring feeds it")
		"forge":
			var best: Dictionary = weapons[0]
			for w: Dictionary in weapons:
				if damage_by.get(w.id, 0.0) > damage_by.get(best.id, 0.0):
					best = w
			mastery[best.id] = mastery.get(best.id, 0) + 1
			e.cost = e.get("cost", 6) * 2
			_sparks(e.pos, 24, 90.0, 70.0, 0.6, "amber")
			say("%s, tempered" % Data.WEAPONS[best.id].name, "+8% damage for this journey")
			sounds.append("buy")
			if e.cost > 12:
				_got(e)
			else:
				feats.forge = true
		"race":
			e.state = "on"
			e.gates = _course(e.pos)
			e.n = 0
			e.pos = e.gates[0]
			e.left = e.gates.size() * 2.6
			e.all = e.left
			sounds.append("gate")
			say("Run", "Through every gate before the wind drops")
		"strikes":
			e.state = "on"
			e.left = 13.0
			e.next = 1.0
			e.out = 0.0
			say("The sky is counting", "Stay in the ring and do not be where it strikes")
			sounds.append("trial")
		"bell":
			_got(e)
			for f: Foe in foes_around(pos, 1200.0):
				f.slow = maxf(f.slow, 9.0)
			_blast(pos, 420.0, 70.0 * might(), 60.0, "cyan", "power")
			_ring(pos, 900.0, "cyan", 1.0)
			_drop_motes(e.pos, 3)
			_formation_in = minf(_formation_in, 9.0)
			say("It rings under the water", "Everything near is slow for a while. Everything far has heard")
			sounds.append("gong")
		"honey":
			_got(e)
			perks["boon_life"] = perks.get("boon_life", 0.0) + 10.0
			derive()
			mired = 5.0
			_ambush(pos, 9, 0)
			say("Royal honey", "+10 maximum health for this journey. The hive objects")
			sounds.append("spring")


## Six gates in a row, each within reach of the one before.
func _course(from: Vector2) -> Array:
	var out := []
	var at := from
	var a := rng.randf() * TAU
	for i in 6:
		for k in 14:
			var to := at + Vector2.from_angle(a + (k / 2 + 1) * 0.42 * (1 if k % 2 else -1)) * 300.0
			if Rect2(Vector2.ZERO, world.size).grow(-160.0).has_point(to) and world.reachable(to) and world.clear_line(at, to, 14.0):
				a = (to - at).angle()
				at = to
				out.append(to)
				break
	return out if not out.is_empty() else [world.push_out(from + Vector2(90, 0), 14.0)]


func _strange_step(dt: float) -> void:
	fury_t = maxf(0.0, fury_t - dt)


func _finds_step(dt: float) -> void:
	_strange_step(dt)
	super(dt)


## Whether the hero is still inside a ring they must not leave.
func _inside(e: Dictionary, dt: float) -> bool:
	e.out = e.out + dt if pos.distance_to(e.pos) > RING else maxf(0.0, e.out - dt)
	return e.out <= 1.6


func _go_on(e: Dictionary, dt: float) -> void:
	super(e, dt)
	if e.state != "on":
		return
	match e.kind:
		"parcel":
			if pos.distance_to(e.pos) < REACH:
				_pays(e, 4, ["chest"])
				say("Delivered", "Nobody asks what was in it")
			elif e.left <= 0.0:
				_loses(e, "Too late", "Whoever waited has gone")
		"duel":
			for f: Foe in foes_around(e.pos, RING):
				if f != e.foe and f.speed > 0.0 and not _throned(f):
					f.pos = world.push_out(e.pos + (f.pos - e.pos).normalized() * (RING + 6.0), f.r)
			if e.foe.hp <= 0.0:
				_pays(e, 3, ["relic"])
				say("The duel is won", "")
			elif not _inside(e, dt) or e.left <= 0.0:
				_loses(e, "The duel is broken off", "It is still angry")
		"captive":
			var to := pos + Vector2.from_angle(t * 0.8) * 62.0
			e.ally += (to - e.ally) * minf(1.0, dt * 3.5)
			e.pos = e.ally
			e.next -= dt
			if e.next <= 0.0:
				var goal := nearest(e.ally, 380.0)
				if goal != null:
					e.next = 0.42
					e.aim = (goal.pos - e.ally).angle()
					_shoot("crescent", e.ally, e.aim, 460.0, 12.0, 24.0 * might(), 2, 0.9, "power", "amber")
			if e.left <= 0.0:
				_pays(e, 3, ["heal"])
				say("They go their own way", "And leave what they carried")
		"chimes":
			if e.show > 0.0:
				if int((3.2 - e.show) / 0.8) < 4 and fmod(3.2 - e.show, 0.8) < dt:  # each stone has its own note
					sounds.append("note%d" % e.order[int((3.2 - e.show) / 0.8)])
				e.show -= dt
				return
			for i in 4:
				if pos.distance_to(e.stones[i]) < 40.0 and not e.order.slice(0, e.n).has(i):
					if e.order[e.n] == i:
						e.n += 1
						_ring(e.stones[i], 60.0, "cyan", 0.4)
						sounds.append("note%d" % i)
						if e.n == 4:
							_pays(e, 4, ["chest"])
							say("The stones fall silent", "They have been heard")
							return
					elif not e.get("held", false):
						e.slips += 1
						e.n = 0
						e.held = true
						_ambush(e.pos, 4, 0)
						if e.slips >= 3:
							_loses(e, "The stones crack", "")
							return
						e.show = 3.2
						say("A wrong note", "Listen again")
					return
			e.held = false
			if e.left <= 0.0:
				_loses(e, "The song is over", "")
		"tear":
			if not _inside(e, dt):
				if e.wave > 0:
					_got(e)
					say("The tear closes", "You keep what it paid")
				else:
					_loses(e, "The tear closes", "It paid nothing")
				return
			e.next -= dt
			if e.next <= 0.0 and enemies.size() < Data.TUNE.enemy_cap:
				e.next = maxf(0.26, 0.8 - 0.14 * e.wave - 0.03 * late())
				var spot := world.push_out(e.pos + Vector2.from_angle(rng.randf() * TAU) * (RING + 120.0), 14.0)
				if world.reachable(spot):
					_hazard({"type": "circle", "pos": spot, "r": 20.0, "warn": 0.7, "spawn": brood.waves[rng.randi() % mini(3, brood.waves.size())][0]})
			if e.left <= 0.0:
				e.wave += 1
				e.left = 13.0
				match e.wave:
					1:
						_drop_motes(e.pos, 4)
						say("The first wave is over", "The next pays a chest")
					2:
						_drop(e.pos, {"chest": true})
						_ambush(e.pos, 2, 2)
						say("The second wave is over", "The last pays an artifact")
					_:
						_pays(e, 6, ["relic", "chest"])
						feats.tear = true
						say("The tear is sewn shut", "")
		"vein":
			if e.foe.hp <= 0.0:
				_got(e)
				_drop_motes(e.pos, 3)
				xp += int(need() * 0.5)
				_ring(e.pos, 160.0, "void", 0.6)
				say("The vein runs dry", "Half a level's worth of crystal")
			elif e.foe.hp < e.foe.max_hp * e.next:
				e.next -= 0.25
				for i in 4:
					_drop(e.pos + Vector2.from_angle(i * 1.6 + e.next) * 60.0, {"v": 3 + leg})
				_ambush(e.pos, 3, 0)
		"thaw":
			e.warm = clampf(e.warm + (dt if pos.distance_to(e.pos) < 110.0 else -0.4 * dt), 0.0, 9.0)
			if e.warm >= 9.0:
				_pays(e, 3, ["relic"] if rng.randf() < 0.45 else ["chest", "heal"])
				say("The ice gives", "They thank you, and leave a gift")
		"oasis":
			for i in e.pools.size():
				if pos.distance_to(e.pools[i]) < 50.0:
					if i == e.real:
						_got(e)
						e.pos = e.pools[i]
						hp = minf(max_hp, hp + max_hp * 0.45)
						_drop_motes(e.pos, 4)
						_ring(e.pos, 160.0, "cyan", 0.7)
						sounds.append("spring")
						say("Real water", "Nearly half your health returns")
					else:
						_ambush(e.pools[i], 4, 0)
						_sparks(e.pools[i], 14, 60.0, 60.0, 0.5, "amber")
						e.pools.remove_at(i)
						e.real -= int(i < e.real)
						sounds.append("deny")
						say("Only light on sand", "")
					return
			e.pos = e.pools[0]
		"flower":
			if e.fed >= e.want:
				_pays(e, 4, ["chest", "heal"])
				say("It blooms", "")
		"race":
			if pos.distance_to(e.pos) < 58.0:
				e.n += 1
				sounds.append("gate")
				_ring(e.pos, 70.0, "cyan", 0.4)
				if e.n >= e.gates.size():
					_pays(e, 4, ["overdrive"] + (["chest"] if e.left > e.all * 0.2 else []))
					say("Nobody runs like that", "")
				else:
					e.pos = e.gates[e.n]
			elif e.left <= 0.0:
				_loses(e, "The wind has dropped", "")
		"strikes":
			if not _inside(e, dt):
				_loses(e, "The storm moves on", "You left the ring")
				return
			e.next -= dt
			if e.next <= 0.0 and e.left > 1.0:
				e.next = maxf(0.75, 1.1 - 0.03 * late())
				_hazard({"type": "circle", "pos": pos, "r": 74.0, "warn": 0.95, "dmg": 14.0, "foe_dmg": 90.0})
				for i in 2:
					_hazard({"type": "circle", "pos": e.pos + Vector2.from_angle(rng.randf() * TAU) * rng.randf() * RING, "r": 60.0, "warn": 1.1, "dmg": 14.0, "foe_dmg": 90.0})
			if e.left <= 0.0:
				_pays(e, 4, ["overdrive"])
				reso = minf(100.0, reso + 60.0)
				say("The sky lost count", "Your ultimate has drunk its fill")
		"pages":
			for i in e.pages.size():
				if pos.distance_to(e.pages[i]) < 46.0:
					e.pages.remove_at(i)
					sounds.append("pick")
					if e.pages.is_empty():
						_pays(e, 4, ["relic"])
						say("The story is whole", "It ends better than you thought")
						return
					say("Page %d of %d" % [e.all - e.pages.size(), e.all], "The rest are not far")
					break
			var near: Vector2 = e.pages[0]
			for at: Vector2 in e.pages:
				if pos.distance_to(at) < pos.distance_to(near):
					near = at
			e.pos = near


func _fallen(e: Foe) -> void:
	super(e)
	for f: Dictionary in events:
		if f.kind == "flower" and f.state == "on" and e.pos.distance_to(f.pos) < RING:
			f.fed += 1


func _worked(e: Foe, dmg: float, source: String) -> float:
	return super(e, dmg, source) * (1.35 if fury_t > 0.0 else 1.0)
