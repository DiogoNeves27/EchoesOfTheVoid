class_name SimBoss
extends SimFar
## The eight bosses: a shared frame of three phases, each with its own way of moving and its own attacks.

var _round_for := 0.0  # seconds a tyrant still walks round a wall


func spawn_boss() -> void:
	_round_for = 0.0
	boss_at = t
	boss_id = stage.boss
	var d: Dictionary = Data.BOSSES[boss_id]
	var at := world.push_out(pos + Vector2(0, -250), 40.0)
	if at.distance_to(pos) < 150.0:
		at = world.push_out(pos + Vector2(0, 250), 40.0)
	var e := Foe.new()
	e.kind = boss_id
	e.ai = "boss"
	e.pos = at
	e.r = d.r
	e.hp = tyrant_hp()
	e.max_hp = e.hp
	e.speed = d.speed
	e.dmg = 18.0
	e.cd = 2.5
	e.dir = (pos - at).normalized()
	enemies.append(e)
	boss = e
	boss_phase = 1
	boss_plan = Brood.boss_plan(boss_id, rng)
	boss_frozen = 1.5
	_queue.clear()
	boss_n = 0
	spiral = 0.0
	say(d.name, "Watch the ground: red shows where it strikes")
	shake = 10.0
	sounds.append("roar")
	sounds.append("omen")


## A tyrant is as tough as the point of the journey asks for, on whichever planet it sits.
func tyrant_hp() -> float:
	return Data.BOSSES[press().boss].hp * (1.0 + Data.TUNE.boss_late * late()) * staying(2, 0.12)


func _boss_move(b: Foe, dt: float) -> void:
	var rush := 1.5 if boss_phase == 3 else 1.0
	b.sees = boss_id == "kraken" or world.clear_line(b.pos, pos, 24.0)
	_round_for = 0.5 if not b.sees else maxf(0.0, _round_for - dt)
	if _round_for > 0.0 and boss_id != "unmade":  # what cannot see you walks round, and a little farther, or it would shake at the corner; that one steps through space
		_chase(b, dt, b.speed * 1.5 * rush)
		return
	match boss_id:
		"matriarch":  # glides in wide circles around the Wanderer
			var want := pos + Vector2.from_angle(t * 0.55 * rush) * 250.0
			b.pos = b.pos.move_toward(want, b.speed * 1.6 * rush * dt)
			b.dir = (pos - b.pos).normalized()
		"unmade":  # drifts, and steps through space every so often
			b.look_in -= dt
			if b.look_in <= 0.0 and not hazards.any(func(h: Dictionary) -> bool: return h.owner == b):  # never while its rays are out
				b.look_in = 6.0 / rush
				_sparks(b.pos, 24, 80.0, 160.0, 0.5, "void")
				b.pos = world.push_out(pos + Vector2.from_angle(rng.randf() * TAU) * 280.0, 40.0)
				_sparks(b.pos, 24, 80.0, 160.0, 0.5, "cyan")
			_chase(b, dt, b.speed * rush)
		"stag":  # runs a ring round the hero and turns in on them
			var want := pos + Vector2.from_angle(t * 0.8 * rush) * Vector2(290, 220)
			b.dir = (want - b.pos).normalized()
			b.pos = b.pos.move_toward(want, b.speed * 2.1 * rush * dt)
		"conductor":  # keeps its distance, in half circles
			var way := (b.pos - pos).normalized()
			b.pos += (way * (240.0 - b.pos.distance_to(pos)) * 0.9 + way.orthogonal() * sin(t * 0.7) * b.speed * 1.8) * rush * dt
			b.dir = -way
		"redactor":  # only ever along the lines of the page
			var to := pos - b.pos
			if to.length() > 90.0:
				var axis := Vector2(signf(to.x), 0) if fmod(t, 3.0) < 1.5 and absf(to.x) > 40.0 else Vector2(0, signf(to.y))
				b.pos += axis * b.speed * 1.35 * rush * dt
			b.dir = to.normalized()
		"window":  # turns in place as it goes, a petal at a time
			var way := (pos - b.pos).normalized()
			b.pos += (way.rotated(0.9 * sin(t * 0.5)) * b.speed * clampf((b.pos.distance_to(pos) - 130.0) / 80.0, -0.6, 1.0)) * rush * dt
			b.dir = way
		"eclipse":  # passes slowly over the hero, and out the other side
			var want := pos + Vector2(sin(t * 0.42), cos(t * 0.31) * 0.6) * 260.0
			b.pos = b.pos.move_toward(want, b.speed * 1.5 * rush * dt)
			b.dir = (pos - b.pos).normalized()
		_:
			_chase(b, dt, b.speed * rush)


func _boss_step(b: Foe, dt: float) -> void:
	if boss_frozen > 0.0:
		boss_frozen -= dt
		return
	var d: Dictionary = Data.BOSSES[boss_id]
	var want := 1 if b.hp > b.max_hp * 0.66 else (2 if b.hp > b.max_hp * 0.33 else 3)
	if want > boss_phase:
		boss_phase = want
		boss_frozen = 1.6
		b.cd = 0.8
		boss_n = 0
		spiral = 0.0
		_queue.clear()
		b.wind = 0.0
		b.dash = 0.0
		hazards.clear()  # a clean breath between phases
		foe_shots.clear()
		pools.clear()
		say(d.lines[want - 2][0], d.lines[want - 2][1])
		shake = 14.0
		_sparks(b.pos, 40, 80.0, 220.0, 0.8, "void")
		sounds.append("roar")
		sounds.append("phase_up")
		return
	_fight(b, dt, boss_plan[boss_phase])


## One attack after another from this list, and moving in between. The tyrants fight this way.
func _fight(b: Foe, dt: float, list: Array) -> void:
	if b.dash > 0.0:  # a charge in progress
		b.dash -= dt
		b.pos = (b.pos + Vector2.from_angle(b.aim) * 640.0 * dt).clamp(Vector2(60, 60), world.size - Vector2(60, 60))
		b.look_in -= dt
		if int(b.dash * 14.0) != int((b.dash + dt) * 14.0):
			pools.append({"kind": "frost" if stage.id == "rime" else "fire", "pos": b.pos, "r": 34.0, "life": 4.0, "tick": 0.0})
		return
	if b == boss:
		_boss_move(b, dt)
	else:
		_chase(b, dt, b.speed * (0.4 if b.wind > 0.0 else 1.0))
	_queue_step(b, dt)
	if spiral > 0.0:  # two turning arms of orbs
		spiral -= dt
		spiral_a += 1.5 * dt
		spiral_emit -= dt
		if spiral_emit <= 0.0:
			spiral_emit = 0.17
			for off: float in [0.0, PI]:
				_foe_shot(b.pos, spiral_a + off, 165.0, 9.0, true)
		return
	if b.wind > 0.0:
		b.wind -= dt
		if b.wind <= 0.0:
			_boss_release(b)
		return
	b.cd -= dt
	if b.cd > 0.0:
		return
	boss_attack = list[boss_n % list.size()]
	boss_n += 1
	_boss_attack(b)
	b.wind_max = maxf(b.wind, 0.01)
	sounds.append({"sweep": "sweep", "cross": "sweep", "lash": "sweep", "rakes": "sweep", "brood": "summon", "seeds": "summon", "guard": "summon", "quake": "burst", "eruption": "burst", "bloom": "burst"}.get(boss_attack, "charge"))


func _queue_step(b: Foe, dt: float) -> void:
	for q: Array in _queue:
		q[0] -= dt
		if q[0] > 0.0:
			continue
		match q[1]:
			"fan":
				var a := (pos - b.pos).angle()
				var n := 3 + boss_phase
				for i in n:
					_foe_shot(b.pos, a + (i - (n - 1) * 0.5) * 0.24, 205.0, 9.0, true)
				b.strike = 0.25
			"step":  # where the hero is now, not where they were
				_hazard({"type": "circle", "pos": pos, "r": 62.0, "warn": 0.95 * Data.TUNE.warn_scale, "dmg": 14.0})
			"bolt", "page", "stub", "shards", "crescent":
				_of_lord = b != boss
				_far_beat(b, q[1], q[2])
			"petals":
				var n := 12 + boss_phase * 2
				for i in n:
					_foe_shot(b.pos, q[2] + i * TAU / n, 135.0, 9.0, true)
				b.strike = 0.2
	_queue = _queue.filter(func(q: Array) -> bool: return q[0] > 0.0)


func _boss_attack(b: Foe) -> void:
	var warn: float = Data.TUNE.warn_scale * (0.85 if boss_phase == 3 else 1.0) * (1.0 - 0.02 * late())
	b.cd = (1.5 if boss_phase == 3 else 2.1) * (1.0 - 0.06 * minf(8.0, late()))  # the later the world, the less it rests
	if leg >= 4 and boss_phase >= 2 and not boss_attack in ["fans", "petals", "spiral", "ring", "flurry"]:
		_queue.append([1.5 * warn, "fan", 0.0])  # and it no longer waits for one blow to land before the next
	var toward := (pos - b.pos).angle()
	b.aim = toward
	b.strike = 0.3
	_of_lord = b != boss
	var secs := _figure(boss_attack, b.pos, toward, warn)
	if secs >= 0.0:
		b.cd += secs
		return
	match boss_attack:
		"cage":  # a ring of blows with two ways out, then the middle
			var way := rng.randf() * TAU
			for i in 11:
				var a := i * TAU / 11.0
				if absf(angle_difference(a, way)) > 0.5 and absf(angle_difference(a, way + PI)) > 0.5:
					_hazard({"type": "circle", "pos": pos + Vector2.from_angle(a) * 165.0, "r": 46.0, "warn": 0.85 * warn, "dmg": 13.0})
			_hazard({"type": "circle", "pos": pos, "r": 118.0, "warn": 2.0 * warn, "dmg": 19.0})
			b.cd += 2.0 * warn
		"fans":  # aimed volleys, one beat apart
			for i in 3:
				_queue.append([(0.7 + i * 0.6) * warn, "fan", 0.0])
			b.cd += 2.1 * warn
		"trail":  # blows that follow the hero's steps
			for i in 4 + boss_phase:
				_queue.append([0.05 + i * 0.42, "step", 0.0])
			b.cd += 2.6 * warn
		"rakes":  # claws drawn across the ground, one after the next
			var along := toward + PI * 0.5
			var way := Vector2.from_angle(toward) * (1.0 if rng.randf() < 0.5 else -1.0)
			for i in 6:
				_hazard({"type": "line", "pos": pos + way * (i - 2.5) * 88.0 - Vector2.from_angle(along) * 420.0, "a": along, "len": 840.0, "w": 48.0, "warn": (0.95 + i * 0.26) * warn, "dmg": 14.0})
			b.cd += 2.2 * warn
		"petals":  # slow rings of orbs, each turned half a step from the last
			var a := rng.randf() * TAU
			for i in 1 + boss_phase:
				_queue.append([(0.7 + i * 0.75) * warn, "petals", a + i * PI / (12.0 + boss_phase * 2.0)])
			b.cd += (1.0 + boss_phase * 0.7) * warn
		"bloom":  # blows opening outward from it like a flower
			for ring in 3:
				var n := 5 + ring * 3
				for i in n:
					_hazard({"type": "circle", "pos": b.pos + Vector2.from_angle(toward + (i + ring * 0.5) * TAU / n) * (110.0 + ring * 115.0), "r": 52.0, "warn": (0.9 + ring * 0.5) * warn, "dmg": 14.0, "foe_dmg": 30.0})
			b.cd += 2.0 * warn
		"guard":  # calls the hunters of this world to its side
			var pool: Array = brood.waves.filter(func(w: Array) -> bool: return brood.foes[w[0]].speed > 0.0)
			var kind: String = pool[rng.randi() % pool.size()][0]
			for i in 3 + int(boss_phase == 3):
				_hazard({"type": "circle", "pos": world.push_out(b.pos + Vector2.from_angle(toward + PI * 0.5 + i * TAU / 4.0) * 120.0, 16.0), "r": 26.0, "warn": 1.0 * warn, "spawn": kind})
			b.cd += 0.6
		"tears":
			for s: float in ([-0.5, -0.25, 0.0, 0.25, 0.5] if boss_phase == 3 else [-0.42, 0.0, 0.42]):
				_hazard({"type": "line", "pos": b.pos, "a": toward + s, "len": 620.0, "w": 34.0, "warn": 1.0 * warn, "dmg": 16.0})
			b.cd += 1.0 * warn
		"collapse":
			_hazard({"type": "circle", "pos": pos, "r": 105.0, "warn": 1.05 * warn, "dmg": 20.0})
			b.cd += 1.0 * warn
		"collapse3":  # three in turn, where the Wanderer is heading
			for i in 3:
				_hazard({"type": "circle", "pos": pos + vel * i * 0.45, "r": 88.0, "warn": (0.9 + i * 0.4) * warn, "dmg": 16.0})
			b.cd += 1.7 * warn
		"ring":
			b.wind = 0.95 * warn
			boss_gap = toward + (0.6 if rng.randf() < 0.5 else -0.6)  # the gap is near, not on the Wanderer
		"spiral", "flurry", "glide", "charge", "mirror":
			b.wind = 0.9 * warn
		"brood":
			var kind: String = "cinder" if boss_id == "tyrant" else brood.waves[0][0]
			for i in 8:
				var at := b.pos + Vector2.from_angle(i * 0.785) * 110.0
				if at.distance_to(pos) > 90.0:
					_hazard({"type": "circle", "pos": at, "r": 24.0, "warn": 0.9 * warn, "spawn": kind})
		"icicles":
			for i in 9 + boss_phase * 3:
				var at := pos + Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * 320.0 if i > 1 else pos + vel * i * 0.5
				_hazard({"type": "circle", "pos": at, "r": 50.0, "warn": (0.9 + rng.randf() * 0.9) * warn, "dmg": 13.0, "foe_dmg": 40.0})
			b.cd += 1.4 * warn
		"shardwall":  # parallel walls of ice with one lane left open
			var along := 0.0 if rng.randf() < 0.5 else PI / 2.0
			var side := Vector2.from_angle(along + PI / 2.0)
			var open := rng.randi_range(-1, 1)
			for i in range(-3, 4):
				if i != open:
					_hazard({"type": "line", "pos": pos + side * i * 95.0 - Vector2.from_angle(along) * 500.0, "a": along, "len": 1000.0, "w": 66.0, "warn": 1.5 * warn, "dmg": 16.0})
			b.cd += 1.6 * warn
		"closing":  # a ring that closes on the Wanderer, with one way out
			_hazard({"type": "ring", "pos": pos, "r0": 430.0, "r1": 20.0, "thick": 30.0, "warn": 0.9 * warn, "dur": 2.6, "dmg": 16.0,
				"gap": rng.randf() * TAU, "gap_w": 1.0})
			b.cd += 2.8
		"quake":  # shockwaves to dash through
			for i in 1 + boss_phase:
				_hazard({"type": "ring", "pos": b.pos, "r0": 60.0, "r1": 620.0, "thick": 26.0, "warn": (0.9 + i * 0.65) * warn, "dur": 2.0, "dmg": 15.0, "foe_dmg": 30.0,
					"gap": (pos - b.pos).angle() + rng.randf_range(-0.9, 0.9), "gap_w": 1.1 if b.ai == "lord" else 0.0})  # one dash is not enough for three; a miniboss leaves an opening
			b.cd += 2.6
		"eruption":  # a checkerboard of vents
			var shift := rng.randi() % 2
			for i in range(-3, 4):
				for j in range(-2, 3):
					if (i + j + shift + 10) % 2 == 0:
						_hazard({"type": "circle", "pos": pos + Vector2(i, j) * 118.0, "r": 58.0, "warn": 1.25 * warn, "dmg": 15.0, "foe_dmg": 50.0})
			b.cd += 1.5 * warn
		"sweep":  # one burning arm, turning
			var way := 1.0 if rng.randf() < 0.5 else -1.0
			for i in boss_phase - 1:
				_hazard({"type": "beam", "pos": b.pos, "a": toward - way * 1.0 + i * PI, "len": 560.0, "w": 34.0, "spin": way * 0.85, "warn": 1.1 * warn, "dur": 3.4, "dmg": 14.0, "owner": b})
			b.cd += 4.4
		"cross":  # four rays turning together
			var way := 1.0 if rng.randf() < 0.5 else -1.0
			for i in 4:
				_hazard({"type": "beam", "pos": b.pos, "a": toward + PI / 4.0 + i * PI / 2.0, "len": 560.0, "w": 26.0, "spin": way * 0.55, "warn": 1.2 * warn, "dur": 3.2, "dmg": 13.0, "owner": b})
			b.cd += 4.2
		"sectors":  # alternate wedges collapse, then the others
			for i in 8:
				_hazard({"type": "cone", "pos": b.pos, "a": toward + i * TAU / 8.0, "arc": TAU / 8.0, "r": 520.0, "warn": (1.2 if i % 2 == 0 else 2.2) * warn, "dmg": 15.0})
			b.cd += 2.4 * warn
		"roots":  # lanes of root from her, then a second set between them
			for wave in 2:
				for i in 6:
					_hazard({"type": "line", "pos": b.pos, "a": toward + i * TAU / 6.0 + wave * TAU / 12.0, "len": 600.0, "w": 40.0, "warn": (1.1 + wave * 0.8) * warn, "dmg": 14.0})
			b.cd += 1.9 * warn
		"seeds":
			for i in 3 + boss_phase:
				var at := world.push_out(pos + Vector2.from_angle(rng.randf() * TAU) * (110.0 + rng.randf() * 160.0), 20.0)
				_hazard({"type": "circle", "pos": at, "r": 34.0, "warn": 1.3 * warn, "dmg": 10.0, "spawn": "leaper" if i % 2 == 0 else "spitter"})
			b.cd += 1.0 * warn
		"spores":
			for i in 3 + boss_phase:
				var at := pos + vel * 0.4 if i == 0 else pos + Vector2.from_angle(rng.randf() * TAU) * (90.0 + rng.randf() * 180.0)
				_hazard({"type": "circle", "pos": at, "r": 66.0, "warn": 1.1 * warn, "dmg": 9.0, "pool": "spore"})
			b.cd += 1.2 * warn
		"burrow":  # goes under, and comes up beneath the one it hunts
			b.wind = 1.35 * warn
			b.mark = world.push_out(pos + vel * 0.35, b.r)
			_hazard({"type": "circle", "pos": b.mark, "r": 125.0, "warn": b.wind, "dmg": 20.0, "foe_dmg": 40.0})
			_sparks(b.pos, 30, 90.0, 180.0, 0.6, "amber")
		"barrage":  # three files of shells walking from the boss through its target
			var f := Vector2.from_angle(toward)
			for i in 7:
				for j in [-1, 0, 1]:
					_hazard({"type": "circle", "pos": b.pos + f * (110.0 + i * 88.0) + f.orthogonal() * j * (150.0 if i % 2 else 95.0), "r": 42.0,
						"warn": (0.85 + i * 0.17) * warn, "dmg": 14.0, "foe_dmg": 40.0})
			b.cd += 2.0 * warn
		"lash":  # arms come down one after another, each across the way ahead
			for i in 2 + boss_phase:
				var a := rng.randf() * PI
				_hazard({"type": "line", "pos": pos + vel * i * 0.4 - Vector2.from_angle(a) * 450.0, "a": a, "len": 900.0, "w": 46.0, "warn": (1.0 + i * 0.42) * warn, "dmg": 15.0})
			b.cd += (1.0 + boss_phase * 0.42) * warn
		"maw":  # draws the Wanderer in, then bites
			b.wind = 2.0 * warn
			_hazard({"type": "circle", "pos": b.pos, "r": 190.0, "warn": b.wind, "dmg": 22.0})


func _boss_release(b: Foe) -> void:
	b.strike = 0.4
	match boss_attack:
		"burrow":
			b.pos = b.mark
			shake = 12.0
			_sparks(b.pos, 40, 100.0, 240.0, 0.7, "amber")
		"ring":
			for i in 30:
				var a := i / 30.0 * TAU
				if absf(angle_difference(boss_gap, a)) > 0.42:
					_foe_shot(b.pos, a, 175.0, 10.0, true)
		"spiral":
			spiral = 3.0
			spiral_a = rng.randf() * TAU
			spiral_emit = 0.0
		"flurry":
			var toward := (pos - b.pos).angle()
			for i in range(-4, 5):
				_foe_shot(b.pos, toward + i * 0.14, 200.0 - absf(i) * 8.0, 9.0, true, true)
		"glide", "charge":
			b.dash = 0.85
			sounds.append("lunge")
			return
		"mirror":  # fans of bolts from three sides, where your weapons would reach
			var n := 3 + weapons.size()
			for k in 3:
				var from := pos + Vector2.from_angle(b.aim + k * TAU / 3.0 + PI) * 330.0
				for i in n:
					_foe_shot(from, (pos - from).angle() + (i - (n - 1) / 2.0) * 0.16, 150.0, 9.0, true)
				_sparks(from, 14, 40.0, 90.0, 0.4, "void")
	sounds.append("spit")
