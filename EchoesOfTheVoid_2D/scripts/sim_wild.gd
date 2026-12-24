class_name SimWild
extends SimFoes
## The creatures that belong to one planet, and what the ground of the far planets does.
## A creature keeps its place in its own cycle in e.n, and a clock for it in e.dash.

const WALLS := 24  # the most walls or eggs that stand at once

var trail: Array[Vector2] = []  # where the hero has walked, a point every tenth of a second
var fallen: Array = []  # [kind, pos, when]: who may be stood up again
var _shove := Vector2.ZERO  # a push on the hero that dies away
var _reel := {}  # {pos, t}: on a hook


# ---- what the hero feels ---------------------------------------------------------------------------------------------
func shove(v: Vector2) -> void:
	if dash_t <= 0.0 and bastion_t <= 0.0:
		_shove = v


func _wild_begin(dt: float) -> void:
	var sure: float = dt * (1.0 + 0.25 * perks.get("footing", 0))
	jammed = maxf(0.0, jammed - sure)
	inked = maxf(0.0, inked - sure)
	mired = maxf(0.0, mired - sure)
	if trail.is_empty() or int(t * 10.0) != int((t - dt) * 10.0):
		trail.append(pos)
		if trail.size() > 40:
			trail.pop_front()
	if dash_t > 0.0:
		_shove = Vector2.ZERO
		_reel = {}
	if _shove.length() > 20.0:
		pos = world.push_out(pos + _shove * dt, 12.0)
		_shove *= maxf(0.0, 1.0 - 4.5 * dt)
	if not _reel.is_empty():
		_reel.t -= dt
		if _reel.t <= 0.0 or pos.distance_to(_reel.pos) < 40.0:
			_reel = {}
		else:
			pos = world.push_out(pos + (_reel.pos - pos).normalized() * 330.0 * dt, 12.0)


## Health that is drunk rather than struck away: no shield stops it, and it never takes the last of it.
func _sip(amount: float, source: String) -> void:
	if god or ended or bastion_t > 0.0:
		return
	var taken := minf(amount, hp - 1.0)
	if taken > 0.0:
		hp -= taken
		hurt_by[source] = hurt_by.get(source, 0.0) + taken
		lowest = minf(lowest, hp / max_hp)
		untouched = 0.0


# ---- the ground ------------------------------------------------------------------------------------------------------
## How far through its beat a place is, in seconds.
static func gust_beat(z: Dictionary, now: float) -> float:
	return fmod(now + z.phase, 6.5)


static func rod_beat(z: Dictionary, now: float) -> float:
	return fmod(now + z.phase, 5.2)


static func heart_beat(z: Dictionary, now: float) -> float:
	return fmod(now + z.phase, 3.6)


static func hand_angle(z: Dictionary, now: float) -> float:
	return z.phase + now * 0.62 * z.turn


static func focus_at(z: Dictionary, now: float) -> Vector2:
	var a: float = z.phase + now * 0.8 * z.turn
	return z.pos + Vector2(cos(a), sin(a * 2.0) * 0.6) * z.r * 0.62


func _wild_zone(z: Dictionary, dt: float) -> void:
	if not (z.has("pos") and z.has("r")) or z.pos.distance_squared_to(pos) > 1.7e6:
		return
	var inside: bool = pos.distance_to(z.pos) < z.r
	var often := fmod(t, 0.5) < dt
	match z.kind:
		"gust":
			if gust_beat(z, t) > 5.0:
				if inside and dash_t <= 0.0:
					pos = world.push_out(pos + z.dir * 235.0 * dt, 12.0)
				for e: Foe in foes_around(z.pos, z.r):
					if e != boss and e.speed > 0.0:
						e.pos += z.dir * 235.0 * dt
		"honey":
			if inside:
				mired = 0.15
			if often:
				for e: Foe in foes_around(z.pos, z.r):
					if e != boss:
						e.slow = maxf(e.slow, 0.7)
		"rod":
			var beat := rod_beat(z, t)
			if beat >= 4.0 and beat - dt < 4.0:
				_hazard({"type": "circle", "pos": z.pos, "r": z.r, "warn": 1.2, "dmg": 14.0, "foe_dmg": 45.0 * threat(), "bolt": true})
		"heart":
			var beat := heart_beat(z, t)
			if beat < dt:
				if inside:
					shove((pos - z.pos).normalized() * 460.0)
				for e: Foe in foes_around(z.pos, z.r):
					e.hasty = maxf(e.hasty, 1.3)
				sounds.append("beat")
		"hand":
			var tip: Vector2 = z.pos + Vector2.from_angle(hand_angle(z, t)) * z.r
			if inside and Geometry2D.get_closest_point_to_segment(pos, z.pos, tip).distance_to(pos) < 19.0:
				hurt_player(12.0, "zone")
			if fmod(t, 0.25) < dt:
				for e: Foe in foes_around(z.pos, z.r):
					if e != boss and Geometry2D.get_closest_point_to_segment(e.pos, z.pos, tip).distance_to(e.pos) < e.r + 14.0:
						hurt_foe(e, 16.0 * threat(), e.pos, 0.0, "hazard", false)
		"ink":
			if inside:
				inked = 0.4
			if often:
				for e: Foe in foes_around(z.pos, z.r):
					hurt_foe(e, 5.0 * threat(), e.pos, 0.0, "hazard", false)
		"focus":
			var spot := focus_at(z, t)
			if pos.distance_to(spot) < 46.0:
				hurt_player(10.0, "zone")
			if fmod(t, 0.25) < dt:
				for e: Foe in foes_around(spot, 40.0):
					if e != boss:
						hurt_foe(e, 14.0 * threat(), e.pos, 0.0, "hazard", false)
		"lamp":
			if often:
				for e: Foe in foes_around(z.pos, z.r):
					e.lit = 0.7
					if e != boss:
						e.slow = maxf(e.slow, 0.7)


# ---- blows that do not land as usual ---------------------------------------------------------------------------------
func _soaked(e: Foe, dmg: float, from: Vector2) -> float:
	if e.under:
		return 0.0
	if e.lit > 0.0:
		dmg *= 1.2
	match e.ai:
		"fold":
			dmg *= 0.35 if e.n == 0 else 1.35
		"puff":
			if e.n < 6:
				e.n += 1
				e.r = brood.foes[e.kind].r * (1.0 + 0.1 * e.n)
		"refract":
			if from != e.pos and absf(angle_difference(e.aim, (from - e.pos).angle())) < 1.0:
				if t - e.shard_at > 0.4:
					e.shard_at = t
					_foe_shot(e.pos, e.aim, 200.0, 7.0, false)
				dmg *= 0.12
		"mirage":
			if e.n == 1 and e.cd < 3.0 and rng.randf() < 0.3:  # struck, it changes places with one of the two that are light
				for o: Foe in enemies:
					if o.ai == "mirage" and o.n == 2 and o.hp > 0.0 and o.pos.distance_to(e.pos) < 420.0:
						var there := o.pos
						o.pos = e.pos
						e.pos = there
						e.cd = 4.0
						break
	return dmg


func _wild_fall(e: Foe) -> void:
	match e.ai:
		"puff":
			pools.append({"kind": "spore", "pos": e.pos, "r": 34.0 + 9.0 * e.n, "life": 4.0, "tick": 0.0})
		"lampeat":
			reso = minf(100.0, reso + 5.0)
	if not e.risen and e.elite == "" and brood.foes[e.kind].xp > 0 and not e.ai in ["raise", "mirage", "egg"]:
		fallen.append([e.kind, e.pos, t])
		if fallen.size() > 12:
			fallen.pop_front()


func _count(ai: String) -> int:
	if not _counts.has(ai):
		_counts[ai] = enemies.reduce(func(n: int, e: Foe) -> int: return n + int(e.ai == ai and e.hp > 0.0), 0)
	return _counts[ai]


## Runs the wait before a blow; true in the step it ends.
func _winding(e: Foe, dt: float) -> bool:
	e.wind -= dt
	if e.wind > 0.0:
		return false
	e.strike = 0.3
	return true


## Slides straight on and comes off walls at the angle it met them.
func _roll(e: Foe, dt: float, speed: float) -> bool:
	var v := Vector2.from_angle(e.aim) * speed * dt
	var hit := false
	if world.blocked(e.pos + Vector2(v.x, 0), minf(e.r, SLIM)):
		v.x = -v.x
		hit = true
	if world.blocked(e.pos + Vector2(0, v.y), minf(e.r, SLIM)):
		v.y = -v.y
		hit = true
	e.aim = v.angle()
	e.dir = Vector2.from_angle(e.aim)
	if not hit:
		e.pos += v
	return hit


# ---- the creatures ---------------------------------------------------------------------------------------------------
func _wild_step(e: Foe, dt: float, dist: float) -> void:
	match e.ai:
		"still":  # a wall somebody raised
			e.dash += dt
			if e.dash > 13.0:
				e.hp = 0.0
		"egg":
			e.dash += dt
			e.wind = maxf(0.0, 5.0 - e.dash)
			e.wind_max = 5.0
			if e.dash > 5.0:
				e.hp = 0.0
				for i in 2:
					spawn_foe(brood.waves[0][0], world.push_out(e.pos + Vector2.from_angle(e.phase * TAU + i * PI) * 18.0, 9.0))
				_sparks(e.pos, 6, 40.0, 70.0, 0.3, "amber")
		"toll":
			if e.wind > 0.0:
				if _winding(e, dt):
					for o: Foe in foes_around(e.pos, 270.0):
						if o != e and o != boss:
							o.hasty = 4.0
					_ring(e.pos, 270.0, "amber", 0.6)
					sounds.append("bell")
				return
			e.cd -= dt
			_keep(e, dt, 180.0, 300.0)
			if e.cd <= 0.0 and dist < 560.0:
				_wind(e, 1.0)
				e.cd = 5.5
		"skate":
			if e.wind > 0.0:
				e.dir = Vector2.from_angle(e.aim)
				if _winding(e, dt):
					e.dash = 2.4
				return
			if e.dash > 0.0:
				if int(e.dash * 3.0) != int((e.dash - dt) * 3.0) and pools.size() < 60:
					pools.append({"kind": "frost", "pos": e.pos, "r": 22.0, "life": 2.6, "tick": 0.0})
				e.dash -= dt
				_roll(e, dt, e.speed * 1.4)
				return
			if e.sees and dist < 460.0:
				_wind(e, 0.5)
			else:
				_chase(e, dt, e.speed * 0.6)
		"burrow":
			if e.wind > 0.0:
				if _winding(e, dt):
					e.under = false
					e.meek = false
					e.dash = 2.8
					_sparks(e.pos, 8, 60.0, 90.0, 0.4, "amber")
				return
			if e.dash > 0.0:
				e.dash -= dt
				_chase(e, dt, e.speed * 0.6)
				if e.dash <= 0.0:
					_sparks(e.pos, 6, 40.0, 60.0, 0.3, "amber")
				return
			e.under = true
			e.meek = true
			_chase(e, dt, e.speed * 1.45)
			if dist < 60.0:
				_wind(e, 0.8)
				_hazard({"type": "circle", "pos": e.pos, "r": 62.0, "warn": e.wind, "dmg": 13.0, "owner": e})
		"jam":
			_keep(e, dt, 90.0, 170.0)
			if dist < 205.0:
				jammed = 0.2
		"puff":
			if e.wind > 0.0:
				if _winding(e, dt):
					for i in 7:
						_foe_shot(e.pos, e.phase * TAU + i * TAU / 7.0, 130.0, 6.0, false)
					e.hp = 0.0
					_kill(e)
				return
			_chase(e, dt, e.speed)
			if e.n >= 3 and dist < 80.0:
				_wind(e, 0.7)
		"weld":
			_keep(e, dt, 230.0, 340.0)
			e.cd -= dt
			if e.cd <= 0.0:
				e.cd = 0.5
				var worst: Foe = null
				for o: Foe in foes_around(e.pos, 230.0):
					if o != e and o != boss and o.elite == "" and o.ai != "weld" and o.speed > 0.0 and o.hp < o.max_hp and (worst == null or o.hp / o.max_hp < worst.hp / worst.max_hp):
						worst = o
				e.n = int(worst != null)
				if worst != null:
					worst.hp = minf(worst.max_hp, worst.hp + worst.max_hp * 0.07)
					e.mark = worst.pos
					e.strike = 0.5
		"angle":
			if e.wind > 0.0:
				e.dir = Vector2.from_angle(e.aim)
				if _winding(e, dt):
					var to := (pos - e.pos).rotated(-e.aim)
					if to.x > 0.0 and to.x < 380.0 and absf(to.y) < 17.0 and dash_t <= 0.0 and inv <= 0.0 and not _walled(e.pos, pos):
						_reel = {"pos": e.pos, "t": 0.75}
						sounds.append("lunge")
				return
			e.cd -= dt
			_keep(e, dt, 190.0, 300.0)
			if e.cd <= 0.0 and dist < 340.0 and e.sees:
				_wind(e, 0.85)
				e.cd = 4.2 + rng.randf()
				_hazard({"type": "line", "pos": e.pos, "a": e.aim, "len": 380.0, "w": 20.0, "warn": e.wind + 0.02, "dmg": 6.0, "owner": e})
		"echo":
			var then: Vector2 = trail[maxi(0, trail.size() - 15)]
			if e.pos.distance_to(then) > 170.0 and dist > 90.0:
				_chase(e, dt, e.speed)
			elif e.pos.distance_to(then) > 4.0:
				e.dir = (then - e.pos).normalized()
				e.pos = e.pos.move_toward(then, e.speed * 1.35 * dt)
		"kite":
			if _dashing(e, dt, 500.0):
				if dist < 60.0:
					shove(Vector2.from_angle(e.aim) * 260.0)
				return
			if e.wind > 0.0:
				e.dir = Vector2.from_angle(e.aim)
				if _winding(e, dt):
					e.dash = 0.95
					e.cd = 3.0 + rng.randf()
					sounds.append("lunge")
				return
			e.cd -= dt
			_keep(e, dt, 230.0, 300.0)
			if dist < 320.0:  # it never hangs still
				e.pos += e.dir.orthogonal() * (1.0 if e.phase < 0.5 else -1.0) * e.speed * 0.8 * dt
			if e.cd <= 0.0 and dist < 340.0 and e.sees:
				_wind(e, 0.6)
		"trample":
			if e.dash > 0.0:
				e.dash -= dt
				if _roll(e, dt, e.speed * 2.1):
					e.dash = 0.0
				return
			if e.wind > 0.0:
				e.dir = Vector2.from_angle(e.aim)
				if _winding(e, dt):
					e.dash = 1.35
				return
			if e.sees and dist < 480.0:
				_wind(e, 0.9)
				e.aim += (e.phase - 0.5) * 0.25  # a herd spreads
			else:
				_chase(e, dt, e.speed * 0.7)
		"pipe":
			if e.wind > 0.0:
				if _winding(e, dt) and dist < 240.0 and absf(angle_difference(e.aim, (pos - e.pos).angle())) < 0.5:
					shove(Vector2.from_angle(e.aim) * 560.0)
				return
			e.cd -= dt
			_keep(e, dt, 150.0, 215.0)
			if e.cd <= 0.0 and dist < 225.0 and e.sees:
				_wind(e, 0.8)
				e.cd = 3.6 + rng.randf()
				_hazard({"type": "cone", "pos": e.pos, "a": e.aim, "arc": 0.95, "r": 240.0, "warn": e.wind, "dmg": 5.0, "owner": e})
		"swarm":
			if _dashing(e, dt, 430.0):
				return
			if e.wind > 0.0:
				e.dir = Vector2.from_angle(e.aim)
				if _winding(e, dt):
					e.dash = 0.42
				return
			if dist > 210.0:
				_chase(e, dt, e.speed)
				return
			var a := (e.pos - pos).angle() + (1.6 if e.phase < 0.5 else -1.6) * dt
			var spot := pos + Vector2.from_angle(a) * (112.0 + 34.0 * sin(t * 2.6 + e.phase * 19.0))
			e.dir = (pos - e.pos).normalized()
			e.pos = e.pos.move_toward(spot, e.speed * 1.5 * dt)
			e.cd -= dt
			if e.cd <= 0.0:
				_wind(e, 0.42)
				e.cd = 2.4 + rng.randf() * 2.6
		"wax":
			if e.wind > 0.0:
				if _winding(e, dt):
					for i in 3:
						var at := e.pos + Vector2.from_angle(e.aim + (i - 1) * 0.62) * 74.0
						if not world.blocked(at, 16.0) and at.distance_to(pos) > 34.0:
							spawn_foe("waxwall", at)
				return
			e.cd -= dt
			_chase(e, dt, e.speed)
			if e.cd <= 0.0 and dist < 420.0 and _count("still") < WALLS:
				_wind(e, 0.9)
				e.cd = 6.0
		"nurse":
			e.cd -= dt
			_keep(e, dt, 240.0, 360.0)
			if e.cd <= 0.0 and dist < 700.0 and enemies.size() < Data.TUNE.enemy_cap and _count("egg") < WALLS:
				e.cd = 4.0
				e.strike = 0.4
				spawn_foe("egg", world.push_out(e.pos - e.dir * 20.0, 12.0)).dash = 0.0
		"rod":
			if e.wind > 0.0:
				if _winding(e, dt):
					for i in 3:
						_hazard({"type": "circle", "pos": e.mark, "r": 56.0, "warn": 0.7 + 0.8 * i, "dmg": 11.0, "owner": e, "bolt": true})
				return
			e.cd -= dt
			_keep(e, dt, 200.0, 320.0)
			if e.cd <= 0.0 and dist < 420.0 and e.sees:
				_wind(e, 0.6)
				e.cd = 4.6 + rng.randf()
		"arc":
			_keep(e, dt, 130.0, 260.0)
			var mate: Foe = null
			var near := 340.0
			for o in enemies:
				if o.ai == "arc" and o != e and o.hp > 0.0 and o.pos.distance_to(e.pos) < near:
					mate = o
					near = o.pos.distance_to(e.pos)
			e.n = 0
			if mate != null:
				var beat := fmod(t, 3.4)
				e.mark = mate.pos
				e.n = 2 if beat > 1.8 else (1 if beat > 0.9 else 0)
				if e.n == 2 and Geometry2D.get_closest_point_to_segment(pos, e.pos, mate.pos).distance_to(pos) < 13.0:
					hurt_player(e.dmg, e.kind)
			else:
				e.cd -= dt
				if e.cd <= 0.0 and e.sees and dist < 380.0:
					e.cd = 3.0
					e.strike = 0.25
					_foe_shot(e.pos, (pos - e.pos).angle(), 210.0, 7.0, false)
		"cloud":
			e.over = true
			e.dir = (pos - e.pos).normalized()
			e.pos += e.dir * e.speed * (0.55 if e.slow > 0.0 else 1.0) * dt
			e.cd -= dt
			if e.cd <= 0.0 and dist < 300.0:
				e.cd = 2.2
				e.strike = 0.4
				var to := pos if e.phase < 0.5 else e.pos
				_hazard({"type": "circle", "pos": to, "r": 54.0, "warn": 1.0, "dmg": 11.0, "owner": e, "bolt": true})
		"gnash":
			if e.wind > 0.0:
				if _winding(e, dt):
					_hazard({"type": "ring", "pos": e.mark, "r0": 150.0, "r1": 16.0, "thick": 20.0, "warn": 0.45, "dur": 0.75, "dmg": 13.0, "gap": rng.randf() * TAU, "gap_w": 1.35, "owner": e, "teeth": true})
				return
			e.cd -= dt
			_chase(e, dt, e.speed)
			if e.cd <= 0.0 and dist < 270.0 and e.sees:
				_wind(e, 0.5)
				e.cd = 4.2 + rng.randf()
		"leech":
			if e.n == 1:
				if dash_t > 0.0 or freeze_t > 0.0:
					e.n = 0
					e.meek = false
					e.cd = 2.2
					e.knock = Vector2.from_angle(e.aim) * 520.0
					return
				e.pos = pos + Vector2.from_angle(e.aim) * 15.0
				e.dir = -Vector2.from_angle(e.aim)
				_sip(max_hp * 0.022 * dt, e.kind)
				return
			e.cd -= dt
			_chase(e, dt, e.speed if e.cd < 1.0 else -e.speed * 0.3)
			if e.cd <= 0.0 and dist < e.r + 12.0 and dash_t <= 0.0:
				var held := 0
				for o in enemies:
					held += int(o.ai == "leech" and o.n == 1 and o.hp > 0.0)
				if held < 3:
					e.n = 1
					e.meek = true
					e.aim = (e.pos - pos).angle()
					sounds.append("lunge")
		"raise":
			if e.wind > 0.0:
				if _winding(e, dt):
					var up := 0
					for f: Array in fallen.duplicate():
						if up < 2 and t - f[2] < 9.0 and f[1].distance_to(e.pos) < 420.0 and f[1].distance_to(pos) > 60.0 and brood.foes.has(f[0]) and enemies.size() < Data.TUNE.enemy_cap:
							fallen.erase(f)
							var back := spawn_foe(f[0], world.push_out(f[1], 14.0))
							back.hp *= 0.5
							back.risen = true
							_ring(back.pos, 40.0, "cyan", 0.5)
							up += 1
				return
			e.cd -= dt
			_keep(e, dt, 220.0, 340.0)
			if e.cd <= 0.0 and dist < 520.0 and fallen.any(func(f: Array) -> bool: return t - f[2] < 7.0 and f[1].distance_to(e.pos) < 420.0):
				_wind(e, 1.1)
				e.cd = 4.5
		"cog":
			if e.n == 0:
				e.n = 1
				e.aim = (pos - e.pos).angle()
			if _roll(e, dt, e.speed * (0.55 if e.slow > 0.0 else 1.0)):
				sounds.append("clank")
				if dist < 620.0:
					var to := (pos - e.pos).angle()
					e.aim = to if not world.blocked(e.pos + Vector2.from_angle(to) * 24.0, 14.0) else e.aim
			elif dist > 620.0:
				_chase(e, dt, e.speed * 0.9)
				e.aim = e.dir.angle()
		"tick":
			if e.n == 0:
				_chase(e, dt, e.speed)
				if dist < 240.0 and e.sees:
					e.n = 1
					_wind(e, 3.0)
				return
			e.wind -= dt
			if e.wind > 0.8:
				_chase(e, dt, e.speed * 0.8)
				if int(e.wind * 2.0) != int((e.wind + dt) * 2.0):
					sounds.append("tick")
			elif e.n == 1:
				e.n = 2
				_hazard({"type": "circle", "pos": e.pos, "r": 112.0, "warn": 0.78, "dmg": 17.0, "foe_dmg": 40.0 * threat(), "owner": e})
			if e.wind <= 0.0:
				e.hp = 0.0
				if e.elite != "":
					_kill(e)
				else:
					dying.append({"kind": e.kind, "pos": e.pos, "dir": e.dir, "t": 0.0})
		"pend":
			_chase(e, dt, e.speed)
			e.aim = rotate_toward(e.aim, (pos - e.pos).angle(), 0.7 * dt)
			e.mark = e.pos + Vector2.from_angle(e.aim + sin(t * 2.1 + e.phase * TAU) * 1.25) * 128.0
			if pos.distance_to(e.mark) < 27.0:
				hurt_player(e.dmg, e.kind)
				shove((pos - e.pos).normalized().orthogonal() * signf(cos(t * 2.1 + e.phase * TAU)) * 300.0)
		"ink":
			if e.wind > 0.0:
				_winding(e, dt)
				return
			e.cd -= dt
			_keep(e, dt, 210.0, 320.0)
			if e.cd <= 0.0 and dist < 420.0:
				_wind(e, 0.9)
				e.cd = 4.4 + rng.randf()
				_hazard({"type": "circle", "pos": pos, "r": 72.0, "warn": e.wind, "dmg": 6.0, "pool": "ink"})
		"fold":
			if e.n == 0:
				_chase(e, dt, e.speed * 1.35)
				e.cd -= dt
				if e.cd <= 0.0 and dist < 230.0:
					e.n = 1
					_wind(e, 0.55)
				return
			if e.wind > 0.0:
				if _winding(e, dt):
					for i in 9:
						_foe_shot(e.pos, e.aim + i * TAU / 9.0, 175.0, 7.0, false)
					e.dash = 1.9
				return
			e.dash -= dt
			if e.dash <= 0.0:
				e.n = 0
				e.cd = 2.6 + rng.randf()
		"scribe":
			if e.wind > 0.0:
				_winding(e, dt)
				return
			e.cd -= dt
			_keep(e, dt, 200.0, 310.0)
			if e.cd <= 0.0 and dist < 420.0 and e.sees:
				_wind(e, 0.7)
				e.cd = 4.0 + rng.randf()
				var along := Vector2.from_angle(e.aim + (0.5 if e.phase < 0.5 else -0.5) + PI / 2.0)
				for i in 8:
					_hazard({"type": "circle", "pos": pos + along * (i - 3.5) * 54.0, "r": 33.0, "warn": e.wind + 0.1 + i * 0.11, "dmg": 11.0, "owner": e})
		"refract":
			_chase(e, dt, e.speed)
			e.aim = rotate_toward(e.aim, (pos - e.pos).angle(), 1.15 * dt)
			e.dir = Vector2.from_angle(e.aim)
		"shatter":
			if e.dash > 0.0:
				if int(e.dash * 11.0) != int((e.dash - dt) * 11.0) and pools.size() < 70:
					pools.append({"kind": "shard", "pos": e.pos, "r": 17.0, "life": 5.0, "tick": 0.0})
				_dashing(e, dt, 560.0)
				return
			if e.wind > 0.0:
				e.dir = Vector2.from_angle(e.aim)
				if _winding(e, dt):
					e.dash = 0.55
					e.cd = 3.2 + rng.randf()
					sounds.append("lunge")
				return
			e.cd -= dt
			_chase(e, dt, e.speed)
			if e.cd <= 0.0 and dist < 250.0 and e.sees:
				_wind(e, 0.65)
				e.aim += 0.32 if e.phase < 0.5 else -0.32  # past, not through
		"mirage":
			if e.n == 0:
				e.n = 1
				for i in 2:
					var o := spawn_foe(e.kind, world.push_out(e.pos + Vector2.from_angle(e.phase * TAU + (i + 1) * TAU / 3.0) * 70.0, 12.0))
					o.n = 2
					o.meek = true
					o.hp = 1.0
					o.cd = e.cd
					o.phase = fmod(e.phase + 0.33 * (i + 1), 1.0)
			if e.wind > 0.0:
				e.dir = Vector2.from_angle(e.aim)
				if _winding(e, dt) and e.n == 1:
					for i in 3:
						_foe_shot(e.pos, e.aim + (i - 1) * 0.2, 200.0, 8.0, false)
				return
			e.cd -= dt
			_keep(e, dt, 180.0, 280.0)
			if e.cd <= 0.0 and dist < 400.0 and e.sees:
				_wind(e, 0.8)
				e.cd = 3.4
		"shade":
			if _dashing(e, dt, 470.0):
				return
			if e.wind > 0.0:
				e.dir = Vector2.from_angle(e.aim)
				if _winding(e, dt):
					e.dash = 0.42
					e.cd = 2.6 + rng.randf()
				return
			e.cd -= dt
			_chase(e, dt, e.speed)
			if e.cd <= 0.0 and dist < 150.0 and e.sees:
				_wind(e, 0.55)
		"lampeat":
			_keep(e, dt, 130.0, 220.0)
			e.n = int(dist < 250.0 and e.sees and reso > 0.0)
			if e.n == 1:
				reso = maxf(0.0, reso - 2.6 * dt)
		"anchor":
			if e.dash > 0.0:
				e.dash -= dt
				if dist < 300.0 and dist > 40.0 and dash_t <= 0.0:
					pos = world.push_out(pos + (e.pos - pos).normalized() * 105.0 * dt, 12.0)
				return
			if e.wind > 0.0:
				if _winding(e, dt):
					e.dash = 2.6
					sounds.append("slam")
					_hazard({"type": "circle", "pos": e.pos, "r": 96.0, "warn": 2.4, "dmg": 16.0, "owner": e})
				return
			e.cd -= dt
			_chase(e, dt, e.speed)
			if e.cd <= 0.0 and dist < 270.0:
				_wind(e, 0.9)
				e.cd = 5.5


# ---- champions of the new kinds --------------------------------------------------------------------------------------
func _elite_step(e: Foe, dt: float, dist: float) -> void:
	match e.elite:
		"warping":
			if fmod(t + e.phase * 4.0, 4.0) < dt and dist < 700.0 and e.speed > 0.0 and e.wind <= 0.0 and e.dash <= 0.0:
				for attempt in 8:
					var spot := pos + Vector2.from_angle(rng.randf() * TAU) * 170.0
					if not world.blocked(spot, minf(e.r, SLIM)) and world.reachable(spot):
						_sparks(e.pos, 8, 50.0, 80.0, 0.35, "void")
						e.pos = spot
						_sparks(spot, 8, 50.0, 80.0, 0.35, "cyan")
						break
		"siphoning":
			if dist < 210.0:
				_sip(max_hp * 0.012 * dt, "champion")
				e.hp = minf(e.max_hp, e.hp + e.max_hp * 0.015 * dt)
		"freezing":
			if dist < 150.0:
				chill = maxf(chill, 0.25)
		"anchored":
			if dist < 270.0 and dist > 50.0 and dash_t <= 0.0:
				pos = world.push_out(pos + (e.pos - pos).normalized() * 58.0 * dt, 12.0)
