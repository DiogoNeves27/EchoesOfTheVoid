class_name SimArsenal
extends SimArms
## The later weapons: a shield that blocks, blades left behind, signs, servants, a star that rebounds and a poison that spreads.
## Also what the behaviour-changing disciplines, artifacts and bonds between weapons do.

const BLADES := 90
const VENOM_MOST := 6

var servants: Array = []  # {pos, kind, life, dmg, hit, look, goal, a, source, burst}: echoes of the fallen that fight for the hero
var momentum := 0.0  # 0..1, from moving without a pause
var _reaped := 0


## In what a pair of weapons does for each other, evolved or not.
func bonded(name: String) -> bool:
	return bonds.has(name)


func _pierce_more() -> int:
	return passives.get("piercing", 0)


func _shoot(kind: String, at: Vector2, a: float, v: float, r: float, dmg: float, pierce: int, life: float, source: String, tint: String, slow: float = 0.0) -> void:
	var more := _pierce_more()
	super(kind, at, a, v, r, dmg, pierce + more if pierce < 90 else pierce, life * (1.0 + 0.12 * more), source, tint, slow)


func _weapon_step(w: Dictionary, dt: float) -> void:
	var before: float = w.t
	match w.id:
		"rampart", "citadel":
			_rampart(w, dt)
		"wake", "comet":
			_wake(w, dt)
		"glyph", "seal":
			_glyph(w, dt)
		"legion", "host":
			w.t -= dt
			if w.t <= 0.0:  # even with nothing falling, one answers now and then
				w.t = 2.6 * cd_mul
				_raise(w, pos + Vector2.from_angle(rng.randf() * TAU) * 40.0, brood.waves[0][0])
		"rebound", "pinwheel":
			_rebound(w, dt)
		"blight", "plague":
			_blight(w, dt)
		_:
			if not _made(w, dt):
				super(w, dt)
	if ended:
		return
	if w.t > before and w.lvl >= 7 and not w.id in STEADY:
		w.t = maxf(w.get("on", 0.0), w.t / 1.15)
	if w.t > before and w.t > 0.15 and passives.has("overload") and rng.randf() < [0.0, 0.08, 0.14, 0.2, 0.25, 0.3][passives.overload]:
		w.t = 0.12  # Overload: again, almost at once
		_sparks(pos, 4, 60.0, 90.0, 0.3, "void")
	if w.t > before:
		match w.id:
			"nova", "singularity":
				if bonded("corona"):
					for o: Dictionary in weapons:
						if o.id in ["beam", "lattice"] and o.get("on", 0.0) <= 0.0:
							o.t = 0.0
			"lance", "starfall":
				if bonded("refraction"):
					for i in [-1.0, 1.0]:
						_shoot("bolt", pos, face if shots.is_empty() else shots[-1].a + i * 0.4, 560.0, 8.0, 24.0 * dmg_mul, 2, 1.0, w.id, "cyan")


## The layer above knows more weapons than this one.
func _made(_w: Dictionary, _dt: float) -> bool:
	return false


# ---- Rampart: a shield that turns to meet danger ---------------------------------------------------------------------
func rampart_stats(w: Dictionary) -> Dictionary:
	if w.id == "citadel":
		return {"dmg": 150.0, "cd": 0.6, "arc": 1.15, "n": 4, "back": 3, "reach": 118.0}
	var l := mini(w.lvl, 5)
	return {"dmg": [0, 42, 60, 66, 76, 92][l], "cd": 0.6 if l >= 5 else 0.85, "arc": 2.3 if l >= 4 else 1.6, "n": 1, "back": [0, 0, 0, 1, 1, 2][l], "reach": 96.0}


func _walls_face(w: Dictionary, s: Dictionary, a: float) -> bool:
	for i in s.n:
		if absf(angle_difference(w.get("a", face) + i * TAU / s.n, a)) < s.arc * 0.5:
			return true
	return false


func _rampart(w: Dictionary, dt: float) -> void:
	var s := rampart_stats(w)
	var edge: float = 58.0 * sqrt(area)
	if s.n == 1:
		var want: float = w.get("a", face)
		var near := 230.0
		for q: Dictionary in foe_shots:  # a shot in the air matters more than a foe on its way
			var d: float = q.pos.distance_to(pos)
			if d < near and q.vel.dot(pos - q.pos) > 0.0:
				near = d
				want = (q.pos - pos).angle()
		if manual:  # a shield is held where the player looks
			want = (aim_at - pos).angle()
		elif near == 230.0:
			var e := nearest(pos, 200.0)
			if e != null:
				want = (e.pos - pos).angle()
		w.a = rotate_toward(w.get("a", face), want, 9.0 * dt)
	else:
		w.a = w.get("a", 0.0) + 1.3 * dt
	for q: Dictionary in foe_shots:
		var d: Vector2 = q.pos - pos
		if q.life > 0.0 and d.length() < edge + 10.0 and _walls_face(w, s, d.angle()):
			q.life = 0.0
			blocked_shots += 1
			w.lit = 0.15
			_sparks(q.pos, 3, 40.0, 80.0, 0.2, "amber")
			sounds.append("block")
			for i in s.back:
				_shoot("bolt", q.pos, d.angle() + (i - (s.back - 1) * 0.5) * 0.3, 560.0, 8.0, s.dmg * 0.6 * dmg_mul, 2, 1.0, w.id, "amber")
			if bonded("guard"):
				for o: Dictionary in weapons:
					if o.id in ["arc", "glaive"]:
						o.t = minf(o.t, 0.02)
	w.lit = maxf(0.0, w.get("lit", 0.0) - dt)
	w.t -= dt
	if w.t > 0.0:
		return
	var any := false
	for e: Foe in foes_around(pos, s.reach * area):
		if _walls_face(w, s, (e.pos - pos).angle()):
			any = true
			hurt_foe(e, s.dmg * dmg_mul, pos, 34.0, w.id)
			if ended:
				return
	if any:
		w.t = s.cd * cd_mul
		w.bash = t
		w.aim = w.a
		sounds.append("bash")


# ---- Razor Wake: blades wherever the hero has been -------------------------------------------------------------------
func _wake(w: Dictionary, dt: float) -> void:
	var comet: bool = w.id == "comet"
	var l := mini(w.lvl, 5)
	if not w.has("blades"):
		w.blades = []
		w.last = pos
		w.run = 0.0
	var went: float = pos.distance_to(w.last)
	var gap := 24.0
	w.run = w.run + went if went < 130.0 else 0.0  # a gate or a blink is no path
	var way: Vector2 = pos - w.last
	while w.run >= gap and w.blades.size() < BLADES:
		w.run -= gap
		var at: Vector2 = pos - way.normalized() * w.run
		var rows: Array = [-1.0, 1.0] if comet or l >= 4 else [0.0]
		for side: float in rows:
			w.blades.append({"pos": at + way.normalized().orthogonal() * side * 15.0, "a": way.angle() + side * 0.5, "life": (1.7 if comet or l >= 2 else 1.1) * duration, "hits": {}})
		w.aim = way.angle()
		w.t = 0.0
	w.last = pos
	w.t -= dt
	var dmg: float = (66.0 if comet else [0, 24, 27, 40, 44, 62][l]) * dmg_mul * (1.3 if bonded("whirl") else 1.0)
	var again := 0.45 if comet or l >= 5 else 0.7
	w.turn = 1 - w.get("turn", 0)
	for i in w.blades.size():
		var b: Dictionary = w.blades[i]
		b.life -= dt
		if i % 2 != w.turn:
			continue
		for e: Foe in foes_around(b.pos, 15.0):
			if t - b.hits.get(e, -9.0) >= again and t - e.wake_at >= 0.12:
				b.hits[e] = t
				e.wake_at = t
				hurt_foe(e, dmg, b.pos, 3.0, w.id)
				if ended:
					return
		if comet and b.life <= 0.0 and i % 4 == w.turn:
			_blast(b.pos, 66.0 * area, 60.0 * dmg_mul, 8.0, "amber", w.id)
			if ended:
				return
	w.blades = w.blades.filter(func(b: Dictionary) -> bool: return b.life > 0.0)


# ---- Binding Glyph: a sign under the thickest of the crowd -----------------------------------------------------------
func _thickest(reach: float, wide: float) -> Vector2:
	var near := foes_around(pos, reach).filter(func(e: Foe) -> bool: return e.ai != "none")
	var best := Vector2.INF
	var most := 0
	for i in mini(7, near.size()):
		var e: Foe = near[rng.randi() % near.size()]
		var n := foes_around(e.pos, wide).size() + (6 if e == boss else 0)
		if n > most:
			most = n
			best = e.pos
	return best


func _glyph(w: Dictionary, dt: float) -> void:
	var seal: bool = w.id == "seal"
	var l := mini(w.lvl, 5)
	if not w.has("signs"):
		w.signs = []
	for g: Dictionary in w.signs:
		g.t -= dt
		for e: Foe in foes_around(g.pos, g.r):
			e.slow = maxf(e.slow, 0.25)
			if (seal or l >= 5) and e != boss and e.speed > 0.0:
				var d: Vector2 = g.pos - e.pos
				e.pos += d.normalized() * minf(d.length(), (150.0 if seal else 80.0) * dt)
		if g.t <= 0.0:
			var caught := foes_around(g.pos, g.r).size()
			var dmg: float = (92.0 if seal else [0, 36, 44, 50, 54, 66][l]) * dmg_mul
			if seal or l >= 3:
				dmg *= 1.0 + 0.05 * mini(caught, 16)
			_blast(g.pos, g.r, dmg, -10.0 if seal else 10.0, "void", w.id)
			if ended:
				return
			g.left -= 1
			g.t = 0.55
	w.signs = w.signs.filter(func(g: Dictionary) -> bool: return g.left > 0)
	w.t -= dt
	if w.t > 0.0 or (manual and not trigger):
		return
	var r: float = (178.0 if seal else [0, 84, 104, 104, 110, 122][l]) * area
	var any := false
	for i in (2 if l >= 4 and not seal else 1):
		var at := _spot(400.0) if manual and i == 0 else _thickest(400.0, r)
		if at != Vector2.INF:
			any = true
			w.signs.append({"pos": at, "r": r, "t": 1.15, "left": 3 if seal else 1})
			w.aim = (at - pos).angle()
	if any:
		w.t = (3.4 if seal else 2.9) * cd_mul
		sounds.append("glyph")


# ---- Legion: the fallen get up and fight for the hero ----------------------------------------------------------------
func _legion_stats(w: Dictionary) -> Dictionary:
	if w.id == "host":
		return {"most": 14, "dmg": 62.0, "life": 9.0, "chance": 0.4, "burst": 70.0}
	var l := mini(w.lvl, 5)
	return {"most": [0, 3, 4, 6, 7, 10][l], "dmg": [0, 20, 26, 28, 36, 42][l], "life": 6.0 if l < 3 else 8.0, "chance": 0.22, "burst": 0.0}


func _raise(w: Dictionary, at: Vector2, kind: String) -> void:
	var s := _legion_stats(w)
	if servants.filter(func(x: Dictionary) -> bool: return x.source == w.id).size() >= s.most:
		return
	_servant(at, kind, s.life * duration, s.dmg * (1.25 if bonded("command") else 1.0), w.id, s.burst)
	w.aim = (at - pos).angle()


func _servant(at: Vector2, kind: String, life: float, dmg: float, source: String, burst: float) -> void:
	if servants.size() >= 24 or kind == "urn":
		return
	servants.append({"pos": world.push_out(at, 10.0), "kind": kind, "life": life, "full": life, "dmg": dmg, "hit": 0.2, "look": 0.0, "goal": null, "a": 0.0, "source": source, "burst": burst})
	_sparks(at, 6, 30.0, 70.0, 0.4, "cyan")
	sounds.append("raise")


func _servants_step(dt: float) -> void:
	for s: Dictionary in servants:
		s.life -= dt
		s.hit -= dt
		s.look -= dt
		if s.goal == null or s.goal.hp <= 0.0 or s.look <= 0.0:
			s.look = 0.5
			s.goal = nearest(s.pos, 420.0) if s.pos.distance_to(pos) < 520.0 else null
		var to: Vector2 = s.goal.pos if s.goal != null else pos + Vector2.from_angle(s.full * 7.0) * 55.0
		var d: Vector2 = to - s.pos
		var stop: float = s.goal.r + 10.0 if s.goal != null else 12.0
		if d.length() > stop:
			s.a = d.angle()
			s.pos = world.push_out(s.pos + d.normalized() * minf(d.length() - stop, 215.0 * dt), 10.0)
		elif s.goal != null and s.hit <= 0.0:
			s.hit = 0.5
			s.struck = t
			hurt_foe(s.goal, s.dmg * dmg_mul, s.pos, 6.0, s.source)
			if ended:
				return
		if s.life <= 0.0:
			_sparks(s.pos, 5, 30.0, 70.0, 0.4, "cyan")
			if s.burst > 0.0:
				_blast(s.pos, s.burst * area, 60.0 * dmg_mul, 12.0, "cyan", s.source)
				if ended:
					return
	servants = servants.filter(func(s: Dictionary) -> bool: return s.life > 0.0)


# ---- Rebound: a star that comes back off walls and the edges of the screen -------------------------------------------
func _rebound(w: Dictionary, dt: float) -> void:
	w.t -= dt
	if w.t > 0.0:
		return
	var pin: bool = w.id == "pinwheel"
	var l := mini(w.lvl, 5)
	var way := _sight(520.0)
	if is_nan(way):
		return
	var n: int = 3 if pin else [0, 1, 1, 2, 2, 3][l]
	w.t = (1.9 if pin else 1.7) * cd_mul
	w.aim = way
	for i in n:
		_shoot("rebound", pos, w.aim + (i - (n - 1) * 0.5) * 0.5, 470.0, (15.0 if pin or l >= 4 else 11.0) * area, (34.0 if pin else [0, 15, 21, 22, 28, 34][l]) * dmg_mul, 99, 3.4 if pin or l >= 3 else 2.6, w.id, "ice")
	sounds.append("star")


func _bounce(s: Dictionary, dt: float) -> void:
	var seen := camera_rect().grow(-12.0)
	var next: Vector2 = s.pos + s.vel * dt
	var turned := false
	if (next.x < seen.position.x and s.vel.x < 0.0) or (next.x > seen.end.x and s.vel.x > 0.0) or world.in_wall(Vector2(next.x, s.pos.y)):
		s.vel.x = -s.vel.x
		turned = true
	if (next.y < seen.position.y and s.vel.y < 0.0) or (next.y > seen.end.y and s.vel.y > 0.0) or world.in_wall(Vector2(s.pos.x, next.y)):
		s.vel.y = -s.vel.y
		turned = true
	if bonded("tripwire"):
		for m: Dictionary in mines:
			if m.arm <= 0.0 and m.pos.distance_to(s.pos) < 30.0:
				m.life = 0.0
	if not turned or s.get("rest", 0.0) > t:
		return
	s.rest = t + 0.08
	s.a = s.vel.angle()
	s.hits.clear()
	s.bounced = s.get("bounced", 0) + 1
	s.dmg *= 1.25 if s.bounced <= 5 else 1.0
	_sparks(s.pos, 3, 40.0, 80.0, 0.25, "ice")
	sounds.append("bounce")
	if s.source == "pinwheel":
		for i in 2:
			_extra.append([s.pos, s.a + (i - 0.5) * 1.4, s.dmg * 0.45])


var _extra: Array = []  # stars thrown off in the middle of the shots loop, let go after it


func _loose() -> void:
	for x: Array in _extra:
		_shoot("star", x[0], x[1], 430.0, 9.0, x[2], 2, 1.2, "pinwheel", "ice")
	_extra.clear()


# ---- Blight: poison that adds up and passes on -----------------------------------------------------------------------
func _blight(w: Dictionary, dt: float) -> void:
	w.t -= dt
	if w.t > 0.0:
		return
	var near := foes_around(pos, 380.0).filter(func(e: Foe) -> bool: return e.ai != "none")
	if not trigger if manual else near.is_empty():
		return
	var plague: bool = w.id == "plague"
	var l := mini(w.lvl, 5)
	near.sort_custom(func(a: Foe, b: Foe) -> bool: return a.venom < b.venom)  # the clean ones first
	var n: int = 7 if plague else [0, 2, 3, 3, 4, 6][l]
	w.t = (0.8 if plague else 0.95) * cd_mul
	w.aim = _sight(0.0) if manual else (near[0].pos - pos).angle()
	for i in n:
		if manual:
			_shoot("needle", pos, w.aim + (i - (n - 1) * 0.5) * 0.15, 640.0, 7.0, 8.0 * dmg_mul, 1, 0.8, w.id, "venom")
			continue
		var e: Foe = near[i % near.size()]
		_shoot("needle", pos, (e.pos - pos).angle() + (0.0 if i < near.size() else rng.randf_range(-0.1, 0.1)), 640.0, 7.0, 8.0 * dmg_mul, 1, 0.8, w.id, "venom")
	sounds.append("needle")


func _venom_power() -> float:
	for w: Dictionary in weapons:
		if w.id == "plague":
			return 13.0
		if w.id == "blight":
			return [0.0, 4.5, 5.5, 6.5, 8.0, 10.0][mini(w.lvl, 5)]
	return 9.0


func _infect(e: Foe, stacks: int) -> void:
	e.venom = mini(VENOM_MOST, e.venom + stacks)
	e.venom_t = 4.0 * duration


## Poison works twice a second on whoever carries it.
func _venom_step(e: Foe, dt: float) -> void:
	var was := e.venom_t
	e.venom_t -= dt
	if int(was * 2.0) != int(e.venom_t * 2.0):
		var plague := not weapon("plague").is_empty()
		hurt_foe(e, _venom_power() * 0.5 * e.venom * dmg_mul, e.pos, 0.0, "plague" if plague else "blight", false)
	if e.venom_t <= 0.0:
		e.venom = 0


# ---- what happens when something falls, or lands a hit ----------------------------------------------------------------
func _fallen(e: Foe) -> void:
	if e.ai == "none":
		return
	if passives.has("harvest"):
		_reaped += 1
		if _reaped >= [0, 40, 30, 22, 18, 14][passives.harvest]:
			_reaped = 0
			hp = minf(max_hp, hp + 3.0)
			fx.append({"type": "spark", "pos": pos, "vel": Vector2(0, -60), "t": 0.0, "life": 0.5, "tint": "amber"})
	for w: Dictionary in weapons:
		if w.id in ["legion", "host"] and e != boss and rng.randf() < _legion_stats(w).chance:
			_raise(w, e.pos, e.kind)
	if e.venom > 0:
		var plague := not weapon("plague").is_empty()
		var blight := weapon("blight")
		if plague or (not blight.is_empty() and blight.lvl >= 3):
			for o: Foe in foes_around(e.pos, 110.0 if plague else 80.0):
				if o != e:
					_infect(o, 2 if plague else 1)
			_ring(e.pos, 90.0 if plague else 60.0, "venom", 0.3)


func _struck_back() -> void:
	if not passives.has("riposte"):
		return
	_riposte = true  # it lands on the next step, when the foes are sorted


var _riposte := false


func _arsenal_step(dt: float) -> void:
	momentum = minf(1.0, momentum + dt / 4.0) if moving else maxf(0.0, momentum - dt * 2.0)
	if _riposte:
		_riposte = false
		var l: int = passives.get("riposte", 1)
		if l >= 2:
			for q: Dictionary in foe_shots:
				if q.pos.distance_to(pos) < 170.0:
					q.life = 0.0
		_blast(pos, [0.0, 150.0, 150.0, 150.0, 170.0, 190.0][l] * area, [0.0, 45.0, 80.0, 125.0, 165.0, 210.0][l] * might(), 50.0, "amber", "riposte")
		if ended:
			return
	if artifacts.has("lantern"):
		for e: Foe in foes_around(pos, 130.0):
			e.slow = maxf(e.slow, 0.2)
	_servants_step(dt)


## Damage before it lands: disciplines and bonds that care whom it hits.
func _worked(e: Foe, dmg: float, source: String) -> float:
	if passives.has("cruelty") and (e.slow > 0.0 or e.venom > 0 or freeze_t > 0.0):
		dmg *= 1.0 + [0.0, 0.15, 0.28, 0.4, 0.52, 0.65][passives.cruelty]
	if momentum > 0.0 and passives.has("momentum"):
		dmg *= 1.0 + [0.0, 0.12, 0.2, 0.28, 0.36, 0.45][passives.momentum] * momentum
	if e.venom > 0 and source in ["chain", "tempest"] and bonded("conductor"):
		dmg *= 1.4
	if source in ["drone", "warden"] and bonded("command"):
		dmg *= 1.25
	return dmg


func _crit_leap(e: Foe, dmg: float) -> void:
	if not artifacts.has("seed") or t < _leap_at:
		return
	_leap_at = t + 0.12
	for o: Foe in foes_around(e.pos, 150.0):
		if o != e and o.ai != "none":
			fx.append({"type": "zap", "line": PackedVector2Array([e.pos, o.pos]), "t": 0.0, "life": 0.16})
			hurt_foe(o, dmg * 0.6, e.pos, 2.0, "artifact")
			return


var _leap_at := 0.0
