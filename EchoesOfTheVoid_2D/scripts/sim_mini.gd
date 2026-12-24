class_name SimMini
extends SimStrange
## The miniboss of a level: when it comes, how it moves, its patterns, what it leaves. Minibosses holds one for every level.
## Every pattern is drawn on the ground or gathered in plain sight before it strikes, and leaves a way out on foot.

const NOTICE := 430.0  # how near a sleeping one lets the hero come
const RUSH := 720.0  # units a second

var lord: Foe = null  # the miniboss, once it is here
var lord_felled := false
var lord_clean := false  # felled without a scratch
var _wounds_at := 0
var lord_lift := 0.0  # how high it is in a leap, 0..1; below 0 it is under the ground
var lord_tell := {}  # what it gathers itself for: {what, a, k}

var _lord_at := -1.0  # when it comes, or stops sleeping, whichever way
var _beats: Array = []  # [seconds from now, what, table]: what is still to come of an attack
var _streams: Array = []  # what goes on for a while
var _leap := {}
var _busy := 0.0  # until the attack is over
var lord_shy := 0.0  # after a touch it steps back, so one mistake is one blow
var _move := {}
var _pass_to := Vector2.INF


## Alive, awake and after the hero.
func lord_fights() -> bool:
	return lord != null and lord.hp > 0.0 and not lord.asleep


func lord_near() -> bool:
	return lord_fights()


func _mini_reset() -> void:
	lord = null
	lord_felled = false
	lord_clean = false
	wounds = 0
	_tyrant_in = -1.0
	_lord_at = -1.0
	_still()


func _still() -> void:
	_beats.clear()
	_streams.clear()
	_leap = {}
	_busy = 0.0
	lord_shy = 0.0
	_move = {}
	_pass_to = Vector2.INF
	lord_lift = 0.0
	lord_tell = {}
	spiral = 0.0
	_queue.clear()
	gale = {}


## A level is over when its miniboss has fallen, and what the level asks for brings it out. The keeper of a vault is there from the
## start, asleep; where the miniboss is all there is, or stands before a tyrant, it comes by itself.
func _lord_table() -> Dictionary:
	return Minibosses.of(stage.id, task.get("lord", task.get("id", "")))


func _mini_plan() -> void:
	var m := _lord_table()
	if task.kind in ["lord", "boss"]:
		_lord_at = maxf(7.0, run_length * m.get("comes", 0.2))
	elif task.kind == "vault":
		var at := world.plan.arena
		if at != Vector2.INF and world.reachable(at) and not world.blocked(at, 30.0) and at.distance_to(pos) > 600.0:
			_send_lord(at)
			lord.asleep = true
			banner = {}


func _mini_watch(called: bool) -> void:
	if boss != null or lord_felled:
		return
	if lord == null:
		if called or (_lord_at >= 0.0 and t >= _lord_at):
			_send_lord()
	elif lord.asleep and (called or lord.hp < lord.max_hp or lord.pos.distance_to(pos) < NOTICE):
		if lord.pos.distance_to(pos) > 700.0:  # called from the far end of the level
			var at := _before_hero()
			lord.pos = at if at != Vector2.INF else lord.pos
		lord.asleep = false
		lord.cd = 1.4
		_wounds_at = wounds
		_lord_says()


## In sight, but never on top of the hero.
func _before_hero() -> Vector2:
	for way: float in [0.0, PI, PI * 0.5, -PI * 0.5]:
		var to := world.push_out(pos + Vector2.from_angle(way) * 320.0, 34.0)
		if to.distance_to(pos) > 200.0 and world.reachable(to) and not world.blocked(to, 26.0):
			return to
	return spawn_point(34.0)


func _send_lord(at: Vector2 = Vector2.INF) -> void:
	if at == Vector2.INF:
		at = _before_hero()
	if at == Vector2.INF:
		return
	var m := _lord_table()
	lord = spawn_foe("lord", at)
	lord.hp = tyrant_hp() * minf((0.28 + 0.01 * late()) * m.get("tough", 1.0), 0.48)
	lord.max_hp = lord.hp
	lord.goal = task.kind == "lord"
	lord.owed = "lord"
	lord.cd = 1.7
	lord.dir = (pos - at).normalized()
	boss_phase = 1
	boss_n = 0
	boss_attack = ""
	_wounds_at = wounds
	_still()
	_lord_says()


func _lord_says() -> void:
	say(brood.foes.lord.name, brood.foes.lord.line)
	shake = maxf(shake, 9.0)
	for i in 2:
		_sparks(lord.pos, 26, 70.0 + 80.0 * i, 130.0, 0.7, ["void", "amber"][i])
	sounds.append("roar")
	sounds.append("omen")


func _clear_lord() -> void:
	_still()
	hazards = hazards.filter(func(h: Dictionary) -> bool: return h.friendly or (h.owner == null and not h.has("mini")))
	foe_shots = foe_shots.filter(func(s: Dictionary) -> bool: return not s.boss)


func _lord_falls(e: Foe) -> void:
	_clear_lord()
	lord_felled = true
	lord_clean = wounds == _wounds_at
	_tyrant_in = 3.0
	feats.lord = true
	var from := gems.size()
	var gift: String = _lord_table().get("gift", "chest")
	_drop(e.pos + Vector2(28, 0), {"relic": true} if gift == "relic" and not _artifacts_left().is_empty() else {"chest": true})
	_drop_motes(e.pos, 14 if gift == "motes" else 5)
	_drop(e.pos + Vector2(0, -26), {"power": "heal"})
	for g: Dictionary in gems.slice(from):  # it cannot be left lying behind, whatever happens next
		g.fly = 120.0
	for i in 3:
		_sparks(e.pos, 26, 60.0 + i * 60.0, 120.0, 0.7 + i * 0.2, ["amber", "void", "amber"][i])
	say("%s has fallen" % brood.foes.lord.name, "")
	shake = 14.0
	sounds.append("rise")


# ---- its turn --------------------------------------------------------------------------------------------------------
func _mini_step(e: Foe, dt: float) -> void:
	e.look_in -= dt
	if e.look_in <= 0.0:
		e.look_in = 0.2
		e.sees = world.clear_line(e.pos, pos, 14.0)
	if boss_phase == 1 and e.hp < e.max_hp * 0.5:
		boss_phase = 2
		boss_n = 0
		say("%s is wounded" % brood.foes.lord.name, "")
		_sparks(e.pos, 30, 80.0, 180.0, 0.6, "void")
		sounds.append("roar")
	if not _leap.is_empty():
		_leap_step(e, dt)
		return
	if e.dash > 0.0:
		e.dash -= dt
		var before := e.pos
		e.pos = world.push_out(e.pos + Vector2.from_angle(e.aim) * (RUSH if boss_attack == "" else 640.0) * dt, 24.0)
		if _move.get("pool", "") != "" and int(e.dash * 9.0) != int((e.dash + dt) * 9.0):
			pools.append({"kind": _move.pool, "pos": before, "r": 34.0, "life": 3.5, "tick": 0.0})
		if e.dash <= 0.0 and _move.get("ring", false):
			_shock(e.pos, 0.35)
		return
	_beats_step(e, dt)
	_streams_step(e, dt)
	_queue_step(e, dt)
	if not _leap.is_empty() or e.dash > 0.0:
		return
	if spiral > 0.0:
		spiral = 0.0
	if e.wind > 0.0:
		e.wind -= dt
		lord_tell.k = clampf(1.0 - e.wind / e.wind_max, 0.0, 1.0)
		if e.wind <= 0.0:
			lord_tell = {}
			if boss_attack != "":
				_boss_release(e)
			else:
				_release(e)
	_busy -= dt
	_mini_walk(e, dt, 0.35 if e.wind > 0.0 or _busy > 0.0 else 1.0)
	if e.wind > 0.0 or _busy > 0.0:
		return
	e.cd -= dt
	if e.cd > 0.0 or (not e.sees and e.pos.distance_to(pos) > 520.0):  # nothing is thrown from behind a wall far off
		return
	var list: Array = brood.foes.lord.moves
	var next: Variant = list[boss_n % list.size()]
	boss_n += 1
	if next is String:
		_move = {}
		boss_attack = next
		_boss_attack(e)
		if e.wind > 0.0:
			e.wind_max = e.wind
			_busy = e.wind
	else:
		boss_attack = ""
		_move = next.duplicate()
		if boss_phase == 2:
			_move.merge(next.get("more", {}), true)
		_attack(e, _move)
		e.cd = (1.7 if boss_phase == 1 else 1.25) * (1.0 - 0.04 * late())
	e.strike = maxf(e.strike, 0.3)
	sounds.append("charge")


func _mini_walk(e: Foe, dt: float, k: float) -> void:
	var speed := e.speed * k * (1.2 if boss_phase == 2 else 1.0)
	var to := pos - e.pos
	var d := to.length()
	if d < 1.0:
		return
	var walk: String = brood.foes.lord.walk
	if not e.sees and walk != "pass":  # round whatever is in the way
		_chase(e, dt, maxf(speed, 80.0 * k))
		return
	var way := to / d
	var side := way.orthogonal()
	var step_ := Vector2.ZERO
	match walk:
		"stalk":
			step_ = way * speed if d > 60.0 else Vector2.ZERO
		"keep":
			step_ = way * speed * clampf((d - 270.0) / 60.0, -0.8, 1.0) + side * speed * 0.6 * (1.0 if e.phase < 0.5 else -1.0)
		"circle":
			step_ = side * speed + way * (d - 230.0) * 1.2
		"ahead":  # where the hero is going
			var goal_ := pos + vel * 0.9 - e.pos
			step_ = goal_.normalized() * speed if goal_.length() > 70.0 else Vector2.ZERO
		"flank":
			var goal_ := pos - Vector2.from_angle(face) * 170.0 - e.pos
			step_ = goal_.normalized() * speed if goal_.length() > 20.0 else Vector2.ZERO
		"lunge":
			step_ = way * speed * (2.3 if fmod(t, 1.7) < 0.5 else 0.3)
		"side":
			step_ = side * speed * sin(t * 1.7) + way * speed * (0.5 if d > 150.0 else -0.3)
		"anchor":
			step_ = way * speed if d > 330.0 else Vector2.ZERO
		"pass":  # straight through and out the other side
			if _pass_to == Vector2.INF or e.pos.distance_to(_pass_to) < 40.0 or e.pos.distance_to(e.mark) < 1.0:
				_pass_to = world.push_out(pos + way.rotated(rng.randf_range(-0.35, 0.35)) * 300.0, 30.0)
			e.mark = e.pos
			step_ = (_pass_to - e.pos).normalized() * speed
		"drift":  # no ground under it: it swings past and has to come back
			e.mark = (e.mark if e.mark.length() < 400.0 else Vector2.ZERO) + way * speed * 1.6 * dt
			e.mark = e.mark.limit_length(speed * 1.5)
			step_ = e.mark
		"warp":
			step_ = way * speed * 0.6
			if fmod(t, 4.6) + dt >= 4.6 and k == 1.0:
				_warp(e, 250.0)
	lord_shy = maxf(0.0, lord_shy - dt)
	if lord_shy > 0.0:
		step_ = -way * maxf(speed, 90.0)
	e.pos += step_ * (0.55 if e.slow > 0.0 else 1.0) * dt
	e.dir = way if walk != "pass" else step_.normalized()


func _warp(e: Foe, far: float) -> void:
	_sparks(e.pos, 20, 80.0, 150.0, 0.5, "void")
	for i in 8:
		var at := world.push_out(pos + Vector2.from_angle(rng.randf() * TAU) * far, 34.0)
		if at.distance_to(pos) > 150.0 and world.reachable(at) and not world.blocked(at, 26.0):
			e.pos = at
			break
	_sparks(e.pos, 20, 80.0, 150.0, 0.5, "cyan")


# ---- patterns --------------------------------------------------------------------------------------------------------
func _pace() -> float:
	return Data.TUNE.warn_scale * (0.9 if boss_phase == 2 else 1.0) * (1.0 - 0.018 * late())


func _mark(h: Dictionary) -> void:
	h.mini = true
	_hazard(h)


func _blow(at: Vector2, r: float, warn: float, dmg: float = 14.0, pool: String = "") -> void:
	_mark({"type": "circle", "pos": at, "r": r, "warn": warn, "dmg": dmg, "foe_dmg": 30.0, "pool": pool})


func _strip(at: Vector2, a: float, length: float, w: float, warn: float) -> void:
	_mark({"type": "line", "pos": at, "a": a, "len": length, "w": w, "warn": warn, "dmg": 14.0})


func _shock(at: Vector2, warn: float) -> void:
	_mark({"type": "ring", "pos": at, "r0": 50.0, "r1": 460.0, "thick": 26.0, "warn": warn, "dur": 1.7, "dmg": 13.0, "gap": (pos - at).angle() + rng.randf_range(-1.0, 1.0), "gap_w": 1.1})


func _orb(at: Vector2, a: float, m: Dictionary, speed: float) -> void:
	_foe_shot(at, a, speed, 9.0, true)
	var s: Dictionary = foe_shots[-1]
	if m.get("curl", 0.0) != 0.0:
		s.curl = m.curl
	if m.get("back", 0.0) != 0.0:  # slows, turns and comes home
		s.back = Vector2.from_angle(a) * m.back
		s.life = 2.0 * speed / m.back + 0.6


## Begins a pattern: lays its marks out, or gathers itself for what cannot be drawn on the ground.
func _attack(e: Foe, m: Dictionary) -> void:
	var w := _pace()
	var toward := (pos - e.pos).angle()
	e.aim = toward
	match m.do:
		"walls":  # strips rolling over the hero one after the other
			var d := toward
			if m.face == "side":
				d += PI * 0.5 * (1.0 if rng.randf() < 0.5 else -1.0)
			elif m.face == "x":
				d = 0.0 if e.pos.x < pos.x else PI
			elif m.face == "y":
				d = PI * 0.5 if e.pos.y < pos.y else -PI * 0.5
			var f := Vector2.from_angle(d)
			var s := f.orthogonal()
			var hole := rng.randf_range(-120.0, 120.0)
			var turns := 2 if m.get("back", false) else 1
			for turn in turns:
				for i in m.n:
					var at: Vector2 = pos + f * (i - m.n / 2) * m.gap * (1.0 if turn == 0 else -1.0)
					var warn: float = (0.95 + i * m.step + turn * (m.n * m.step + 0.7)) * w
					if m.hole > 0.0:
						hole = clampf(hole + rng.randf_range(-80.0, 80.0), -240.0, 240.0)
						_strip(at - s * 520.0, s.angle(), 520.0 + hole - m.hole * 0.5, m.w, warn)
						_strip(at + s * (hole + m.hole * 0.5), s.angle(), 520.0 - hole - m.hole * 0.5, m.w, warn)
					else:
						_strip(at - s * 520.0, s.angle(), 1040.0, m.w, warn)
			_busy = (0.6 + turns * m.n * m.step) * w
		"beams":
			for i in m.k:
				_hazard({"type": "beam", "pos": e.pos, "a": toward + PI / m.k + i * TAU / m.k, "len": m.len, "w": m.w, "spin": m.spin, "warn": 1.1 * w, "dur": m.dur, "dmg": 13.0, "owner": e})
			if m.has("flip"):
				_beats.append([1.1 * w + m.flip, "flip", m])
			_busy = 1.1 * w + m.dur
		"scissors":  # two rays that close, but never quite
			for turn in 2 if m.get("twice", false) else 1:
				for s: float in [-1.0, 1.0]:
					_hazard({"type": "beam", "pos": e.pos, "a": toward + s * m.open + turn * PI, "len": 620.0, "w": m.w, "spin": -s * (m.open - 0.26) / m.dur, "warn": 1.0 * w, "dur": m.dur, "dmg": 14.0, "owner": e})
			_busy = 1.0 * w + m.dur
		"rings":
			for i in m.n:
				var inward: bool = m.get("inward", false)
				_mark({"type": "ring", "pos": pos if inward else e.pos, "r0": 440.0 if inward else 50.0, "r1": minf(m.r1, 4.0) if inward else m.r1, "thick": 27.0, "warn": (0.9 + i * m.every) * w, "dur": m.dur, "dmg": 13.0,
					"gap": toward + (PI if inward else 0.0) + rng.randf_range(-1.1, 1.1), "gap_w": maxf(m.gap_w, 0.8)})
			if m.get("slam", false):
				_blow(e.pos, 120.0, 0.9 * w, 16.0)
			_busy = (0.9 + (m.n - 1) * m.every) * w + m.dur * 0.6
		"hop":
			_hop(e, m, m.n)
		"drop":
			for i in m.n:
				_beats.append([i * m.every, "drop", m])
			_busy = m.n * m.every + 0.8
		"pattern":
			for turn in 2 if m.get("twice", false) else 1:
				var spots := _shape(m, e.pos, toward)
				if turn == 1:
					spots.reverse()
				for i in spots.size():
					_blow(spots[i][0], m.size * spots[i][2], (0.9 + spots[i][1] * m.step + turn * (spots.size() * m.step + 0.5)) * w, 13.0, m.get("pool", ""))
				_busy = (0.8 + (turn + 1) * spots[-1][1] * m.step) * w
		"rush":
			_aim_rush(e, m, m.n)
		"rain":
			_streams.append({"what": "rain", "left": m.secs, "in": 0.0, "every": m.every, "m": m, "i": 0})
			_busy = m.secs
		"call":
			for i in m.n:
				var at := world.push_out(e.pos + Vector2.from_angle(toward + PI * 0.5 + i * TAU / m.n) * 110.0, 14.0)
				if at.distance_to(pos) > 90.0:
					_mark({"type": "circle", "pos": at, "r": 25.0, "warn": 1.0 * w, "spawn": brood.waves[0][0]})
			_busy = 0.5
		"net":
			var a: float = m.tilt + (0.0 if rng.randf() < 0.5 else 0.2)
			for turn in 2 if m.get("twice", false) else 1:
				for flat in 2:
					var f := Vector2.from_angle(a + flat * PI * 0.5)
					var off: float = m.gap * (0.5 * turn + rng.randf_range(0.2, 0.45))
					for i in m.n:
						_strip(pos + f.orthogonal() * ((i - m.n * 0.5) * m.gap + off) - f * 480.0, f.angle(), 960.0, m.w, (1.1 + turn * 0.9) * w)
			_busy = 1.2 * w
		"breath":
			for i in m.n:
				var a: float = toward + m.get("turn", 0.0) * (i - (m.n - 1) * 0.5) * (1.0 if boss_n % 2 else -1.0)
				if m.has("turn") and m.turn == 0.0:  # it takes aim again each time
					_beats.append([i * m.every, "cone", m])
				else:
					_cone(e, m, a, (0.9 + i * m.get("every", 0.0)) * w)
			_busy = (0.7 + m.n * m.get("every", 0.0)) * w
		"bombs":
			for i in m.n:
				var at: Vector2 = pos + vel * 0.4 if i == 0 else pos + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(0.45, 1.0) * m.spread
				var warn: float = (1.0 + i * m.get("chain", 0.0)) * w
				_blow(at, m.r, warn, 14.0, m.get("pool", ""))
				for again in m.get("times", 1):
					_beats.append([warn + again * 0.55, "split", {"at": at, "a": rng.randf() * TAU, "m": m}])
			_busy = (0.8 + m.n * m.get("chain", 0.0)) * w
		"trail":
			for i in m.n:
				_beats.append([i * m.every, "step", m])
			_busy = m.n * m.every
		"snare":
			var way := rng.randf() * TAU
			for i in m.n:
				var a: float = i * TAU / m.n
				if range(m.ways).any(func(q: int) -> bool: return absf(angle_difference(a, way + q * TAU / m.ways)) < 0.48):
					continue
				_blow(pos + Vector2.from_angle(a) * m.r, m.size, 0.8 * w)
			_blow(pos, m.r - 52.0, 2.1 * w, 17.0)
			_busy = 1.7 * w
		"hands":  # strokes going round like the hands of a clock
			var turn: float = m.turn * (1.0 if rng.randf() < 0.5 else -1.0)
			for i in m.n:
				for k in m.arms:
					_strip(e.pos, toward + (i - int(m.n) / 2) * turn + k * TAU / m.arms, 600.0, m.w, (0.95 + i * m.every) * w)
			_busy = (0.7 + m.n * m.every) * w
		"pull":
			e.wind = (0.4 + m.secs) * w
			_mark({"type": "circle", "pos": e.pos, "r": m.r, "warn": e.wind, "dmg": 18.0, "foe_dmg": 40.0})
			for i in m.get("lines", 0):
				_strip(e.pos, toward + (i + 0.5) * TAU / m.lines, 520.0, 34.0, e.wind + 0.45)
			_streams.append({"what": "pull", "left": e.wind, "in": 0.0, "every": 0.0, "m": m, "i": 0})
			if m.has("rain"):
				_streams.append({"what": "rain", "left": e.wind, "in": 0.5, "every": m.rain, "m": {"r": 46.0, "spread": 260.0}, "i": 1})
			e.wind_max = e.wind
			lord_tell = {"what": "pull", "a": toward, "k": 0.0, "r": m.r}
			_busy = e.wind
		"blink":
			for i in m.times:
				_beats.append([0.3 + i * m.get("every", 1.0), "warp", m])
			_busy = 0.5 + m.times * m.get("every", 1.0)
		"figure":  # one of those the tyrants of the far arm draw too
			_of_lord = true
			_busy = _figure(m.what, e.pos, toward, w * m.get("quick", 1.0), m)
		_:  # fan, burst, spin, orbit: it gathers itself first
			e.wind = 0.8 * w
			e.wind_max = e.wind
			lord_tell = {"what": m.do, "a": toward, "k": 0.0, "arc": m.get("spread", 0.0) * m.get("n", 1)}


func _release(e: Foe) -> void:
	e.strike = 0.4
	match _move.get("do", ""):
		"fan", "burst":
			var start := rng.randf() * TAU
			for i in _move.times:
				_beats.append([i * _move.every, _move.do, {"m": _move, "i": i, "a": start}])
			_busy = _move.times * _move.every
		"spin":
			_streams.append({"what": "spin", "left": _move.secs, "in": 0.0, "every": _move.rate, "m": _move, "i": 0, "a": rng.randf() * TAU})
			_busy = _move.secs
		"orbit":
			for i in _move.n:
				_foe_shot(e.pos, 0.0, 0.0, 9.0, true)
				foe_shots[-1].merge({"round": e.pos, "a": i * TAU / _move.n + (0.35 if i % 2 else 0.0), "far": 40.0 if i % 2 else 80.0, "grow": _move.grow, "turn": 1.3 if i % 2 else -1.3, "life": _move.secs}, true)
			_busy = 1.6
		"pull":
			if _move.has("shards"):
				for i in _move.shards:
					_orb(e.pos, i * TAU / _move.shards, {}, 150.0)
	sounds.append("spit")


func _beats_step(e: Foe, dt: float) -> void:
	var due := []
	for q: Array in _beats:
		q[0] -= dt
		if q[0] <= 0.0:
			due.append(q)
	if due.is_empty():
		return
	_beats = _beats.filter(func(q: Array) -> bool: return q[0] > 0.0)
	var w := _pace()
	for q: Array in due:
		var m: Dictionary = q[2]
		match q[1]:
			"fan":
				var a: float = (pos - e.pos).angle() + m.m.get("swing", 0.0) * (m.i - (m.m.times - 1) * 0.5)
				for i in m.m.n:
					_orb(e.pos, a + (i - (m.m.n - 1) * 0.5) * m.m.spread, m.m, m.m.speed)
				e.strike = 0.22
				sounds.append("spit")
			"burst":
				var f: Dictionary = m.m
				if f.get("flip", false) and m.i % 2 == 1:
					f = f.duplicate()
					f.curl = -f.curl
				var hole: float = (pos - e.pos).angle() + rng.randf_range(0.4, 0.9) * (1.0 if rng.randf() < 0.5 else -1.0)  # a step away
				for i in f.n:
					var a: float = m.a + m.i * f.get("twist", 0.0) + i * TAU / f.n
					if absf(angle_difference(a, hole)) > f.get("hole", 0.0):
						_orb(e.pos, a, f, f.speed)
				e.strike = 0.22
				sounds.append("spit")
			"split":
				for i in m.m.shards:
					_orb(m.at, m.a + i * TAU / m.m.shards, {}, m.m.speed)
				_sparks(m.at, 10, 60.0, 80.0, 0.4, "amber")
			"step":
				_blow(pos + vel * 0.15, m.r, 0.85 * w)
			"drop":
				var at := pos + vel * 0.45
				_blow(at, m.r, 0.95 * w, 16.0)
				_beats.append([0.95 * w, "split", {"at": at, "a": rng.randf() * TAU, "m": {"shards": 6, "speed": 130.0}}])
			"cone":
				var a := (pos - e.pos).angle()
				for k in m.get("wheel", 1):
					_cone(e, m, a + k * TAU / m.get("wheel", 1), 0.85 * w)
			"flip":
				for h: Dictionary in hazards:
					if h.owner == e and h.type == "beam" and not h.gone:
						h.a = beam_angle(h) + h.spin * (h.t - h.warn)
						h.spin = -h.spin
			"warp":
				if m.has("drop"):
					_blow(e.pos, m.drop, 0.8 * w)
				_warp(e, 235.0)
				_beats.append([0.34 * w, "fan", {"m": {"n": m.n, "times": 1, "spread": 0.26, "speed": m.get("speed", 190.0)}, "i": 0}])
			"rush":
				e.aim = m.a
				e.dash = m.len / RUSH
				sounds.append("lunge")
				if m.left > 1:
					_beats.append([0.22, "aim", m])
			"aim":
				_aim_rush(e, m.m, m.left - 1)
			"hop":
				_hop(e, m.m, m.left)


func _streams_step(e: Foe, dt: float) -> void:
	for s: Dictionary in _streams:
		s.left -= dt
		if s.what == "pull":
			if dash_t <= 0.0:
				pos = world.push_out(pos + (e.pos - pos).limit_length(1.0) * s.m.force * dt, 12.0)
			continue
		s.in -= dt
		if s.in > 0.0:
			continue
		s.in += s.every
		s.i += 1
		if s.what == "spin":
			s.a += s.m.turn * s.every
			for k in s.m.arms:
				_orb(e.pos, s.a + k * TAU / s.m.arms, s.m, s.m.speed)
		else:
			var at: Vector2 = pos + vel * s.m.get("lead", 0.3) if s.i % 3 == 0 else pos + Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * s.m.spread
			_blow(at, s.m.r, 0.95 * _pace(), 12.0, s.m.get("pool", ""))
	_streams = _streams.filter(func(s: Dictionary) -> bool: return s.left > 0.0)


func _cone(e: Foe, m: Dictionary, a: float, warn: float) -> void:
	_mark({"type": "cone", "pos": e.pos, "a": a, "arc": m.arc, "r": m.r, "warn": warn, "dmg": 15.0})
	if m.get("pool", "") != "":
		_blow(e.pos + Vector2.from_angle(a) * m.r * 0.62, 44.0, warn, 0.0, m.pool)


func _aim_rush(e: Foe, m: Dictionary, left: int) -> void:
	var a := (pos + vel * 0.25 - e.pos).angle()
	var warn: float = 0.72 * m.get("quick", 1.0) * _pace()
	_strip(e.pos, a, m.len, (e.r + 10.0) * 2.0, warn)  # as wide as it is
	_beats.append([warn, "rush", {"a": a, "len": m.len, "left": left, "m": m}])
	e.aim = a
	_busy = warn + 0.1


func _hop(e: Foe, m: Dictionary, left: int) -> void:
	var to := world.push_out(pos + vel * 0.3, 34.0)
	var air: float = m.air * _pace()
	_blow(to, m.r, air, 17.0)
	_leap = {"from": e.pos, "to": to, "t": 0.0, "air": air, "left": left, "m": m}
	e.strike = 0.2


func _leap_step(e: Foe, dt: float) -> void:
	_leap.t += dt
	var k := minf(1.0, _leap.t / _leap.air)
	e.pos = _leap.from.lerp(_leap.to, smoothstep(0.0, 1.0, k))
	e.dir = (pos - e.pos).normalized()
	lord_lift = sin(k * PI) * (-1.0 if _leap.m.get("under", false) else 1.0)
	if k < 1.0:
		return
	var m: Dictionary = _leap.m
	var left: int = _leap.left
	_leap = {}
	lord_lift = 0.0
	e.strike = 0.35
	shake = maxf(shake, 8.0)
	_sparks(e.pos, 24, 90.0, 160.0, 0.5, "amber")
	if m.get("ring", false):
		_shock(e.pos, 0.15)
	for i in m.get("shards", 0):
		_orb(e.pos, i * TAU / m.shards, {}, 150.0)
	if left > 1:
		_beats.append([0.4, "hop", {"m": m, "left": left - 1}])
		_busy = 0.5


## Where the blows of a pattern fall: [place, its turn, size].
func _shape(m: Dictionary, from: Vector2, toward: float) -> Array:
	var c: Vector2 = pos if m.at == "hero" else from
	var f := Vector2.from_angle(toward)
	var out := []
	if m.get("core", false):  # and it shuts in the middle
		out.append([c, m.n + 2, 1.7])
	match m.shape:
		"ring":
			for i in m.n:
				out.append([c + Vector2.from_angle(toward + i * TAU / m.n) * m.r, i, 1.0])
		"loop":  # round the hero, and shut in the middle
			for i in m.n:
				out.append([c + Vector2.from_angle(toward + i * TAU / m.n) * m.r, i, 1.0])
			out.append([c, m.n + 3, 2.1])
		"star", "rays":
			var arms := 5 if m.shape == "star" else 6
			for i in m.n:
				out.append([c + Vector2.from_angle(toward + (i % arms) * TAU / arms) * (1 + i / arms) * m.r, i / arms if m.shape == "rays" else i, 1.0])
		"grid":
			var side := int(sqrt(m.n))
			for i in m.n:
				out.append([c + Vector2(i % side - side / 2, i / side - side / 2).rotated(toward) * m.r, i % side + i / side, 1.0])
		"line":
			for i in m.n:
				out.append([c + f * (i + 1) * m.r, i, 1.0])
		"zigzag":
			for i in m.n:
				out.append([c + f * (i + 1.5) * m.r * 0.75 + f.orthogonal() * m.r * (0.62 if i % 2 else -0.62), i, 1.0])
		"spiral":
			for i in m.n:
				out.append([c + Vector2.from_angle(toward + i * 0.62) * (70.0 + i * m.r * 0.72), i, 1.0])
		"bolts":  # three crooked paths out from it
			for path in 3:
				var at := from
				var a := toward + (path - 1) * 0.55
				for i in m.n / 3:
					at += Vector2.from_angle(a + rng.randf_range(-0.7, 0.7)) * m.r * 0.8
					out.append([at, i, 1.0])
	return out


func _throned(e: Foe) -> bool:
	return e == lord or super(e)
