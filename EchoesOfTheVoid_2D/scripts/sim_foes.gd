class_name SimFoes
extends SimDeep
## How each kind of foe moves and attacks. brood.foes[kind].ai picks the behaviour.


func _chase(e: Foe, dt: float, speed: float) -> void:
	var to := (pos - e.pos).normalized()
	if leg > 0 and e.sees and speed > 0.0 and e.phase > 0.75 and e.pos.distance_squared_to(pos) > 19600.0:  # a quarter of them cut the way off instead of trailing behind
		to = (pos + vel * minf(0.8, e.pos.distance_to(pos) / 400.0) - e.pos).normalized()
	if not e.sees and speed > 0.0:
		var along := world.flow_dir(e.pos)
		if along != Vector2.ZERO:
			to = along
	e.dir = to
	e.pos += to * speed * (0.55 if e.slow > 0.0 else 1.0) * (1.4 if e.hasty > 0.0 else 1.0) * dt


## Holds a distance band from the Wanderer, circling inside it.
func _keep(e: Foe, dt: float, near: float, far: float) -> void:
	var dist := e.pos.distance_to(pos)
	if dist > far or not e.sees:
		_chase(e, dt, e.speed)
	elif dist < near:
		_chase(e, dt, -e.speed * 0.6)
		e.dir = -e.dir
	else:
		e.dir = (pos - e.pos).normalized()
		e.pos += e.dir.orthogonal() * (1.0 if e.phase < 0.5 else -1.0) * e.speed * 0.7 * dt


func _wind(e: Foe, seconds: float) -> void:
	e.wind = seconds * Data.TUNE.warn_scale * (1.0 - 0.025 * late())  # later creatures strike sooner
	e.wind_max = e.wind
	e.aim = (pos - e.pos).angle()
	e.mark = pos
	sounds.append("charge")


## Runs the straight dash of lungers; true while it lasts.
func _dashing(e: Foe, dt: float, speed: float) -> bool:
	if e.dash <= 0.0:
		return false
	e.dash -= dt
	var next := e.pos + Vector2.from_angle(e.aim) * speed * dt
	if world.blocked(next, e.r):
		e.dash = 0.0
	else:
		e.pos = next
	return true


func _wild_step(_e: Foe, _dt: float, _dist: float) -> void:
	pass


func _elite_step(_e: Foe, _dt: float, _dist: float) -> void:
	pass


## The behaviours written out here. A look into this is quicker than trying each name in turn: the far worlds have thirty more.
const HERE := {"none": 1, "chase": 1, "weave": 1, "caster": 1, "wisp": 1, "gunner": 1, "stalker": 1, "mauler": 1, "diver": 1, "sentinel": 1, "cinder": 1, "turret": 1, "hound": 1, "spitter": 1, "pod": 1, "leaper": 1, "blinker": 1, "warder": 1}


func _foe_step(e: Foe, dt: float) -> void:
	e.look_in -= dt
	if e.look_in <= 0.0:
		e.look_in = 0.2 + e.phase * 0.1
		e.sees = world.clear_line(e.pos, pos, minf(e.r, 14.0))
	var dist := e.pos.distance_to(pos)
	if e.elite == "rallying":
		for o: Foe in foes_around(e.pos, 140.0):
			if o != e and o != boss:
				o.pos += o.dir * o.speed * 0.45 * dt
	if e.elite != "":
		_elite_step(e, dt, dist)
	if not HERE.has(e.ai):
		_wild_step(e, dt, dist)
		return
	match e.ai:
		"none":
			pass
		"chase":
			_chase(e, dt, e.speed)
		"weave":
			_chase(e, dt, e.speed)
			e.pos += e.dir.orthogonal() * sin(t * 7.0 + e.phase * 6.0) * 46.0 * dt
		"caster", "wisp", "gunner":
			var cold: bool = e.ai == "wisp"
			var gun: bool = e.ai == "gunner"
			if gun and e.dash > 0.0:  # the rest of the burst, along the line it took aim on
				if int(e.dash / 0.13) != int((e.dash - dt) / 0.13):
					_foe_shot(e.pos, e.aim, 270.0, 6.0, false)
					e.strike = 0.12
				e.dash -= dt
				return
			if e.wind > 0.0:
				e.wind -= dt
				e.dir = Vector2.from_angle(e.aim)
				if e.wind <= 0.0:
					var n: int = 1 if gun else brood.foes[e.kind].shots + (2 if leg >= 4 else 0)  # wider fans on the later planets
					for i in n:
						_foe_shot(e.pos, e.aim + (i - (n - 1) / 2.0) * 0.28, 170.0 if cold else (270.0 if gun else 190.0), 7.0 if cold else (6.0 if gun else 9.0), false, cold)
					e.dash = 0.13 * brood.foes[e.kind].shots - 0.11 if gun else 0.0
					e.cd = 3.2 + rng.randf()
					e.strike = 0.25
					sounds.append("fire")
				return
			e.cd -= dt
			_keep(e, dt, 190.0, 300.0)
			if e.cd <= 0.0 and dist < 420.0 and e.sees:
				_wind(e, 0.8)
		"stalker", "mauler", "diver":
			var mauler: bool = e.ai == "mauler"
			var diver: bool = e.ai == "diver"
			if _dashing(e, dt, 620.0 if diver else (400.0 if mauler else 520.0)):
				return
			if e.wind > 0.0:
				e.wind -= dt
				e.dir = Vector2.from_angle(e.aim)
				if e.wind <= 0.0:
					e.dash = 0.7 if diver else 0.5
					e.cd = (2.6 if diver else 3.5) + rng.randf() * 1.5
					sounds.append("lunge")
				return
			e.cd -= dt
			if diver:
				_keep(e, dt, 210.0, 280.0)
			else:
				_chase(e, dt, e.speed * (0.55 + 0.45 * absf(sin(t * 2.0 + e.phase * 6.0))))
			if e.cd <= 0.0 and dist < (330.0 if diver else (230.0 if mauler else 260.0)) and e.sees:
				_wind(e, 1.0 if mauler else 0.75)
		"sentinel":
			if e.wind > 0.0:
				e.wind -= dt
				if e.wind <= 0.0:
					e.strike = 0.3
				return
			e.cd -= dt
			_chase(e, dt, e.speed)
			if e.cd <= 0.0 and dist < 130.0:
				_wind(e, 1.1)
				e.cd = 4.5
				_hazard({"type": "circle", "pos": e.pos, "r": 105.0, "warn": e.wind, "dmg": 16.0, "owner": e})
		"cinder":
			if e.wind > 0.0:
				e.wind -= dt
				if e.wind <= 0.0:
					e.hp = 0.0  # spent: its blast was marked when the fuse was lit
					if e.elite != "":
						_kill(e)  # a champion still owes its chest
					else:
						dying.append({"kind": e.kind, "pos": e.pos, "dir": e.dir, "t": 0.0})
				return
			_chase(e, dt, e.speed)
			if dist < 75.0:
				_wind(e, 0.75)
				_hazard({"type": "circle", "pos": e.pos, "r": 88.0, "warn": e.wind, "dmg": 14.0, "foe_dmg": 60.0, "owner": e})
		"turret":
			e.dir = (pos - e.pos).normalized()
			if e.wind > 0.0:
				e.wind -= dt
				if e.wind <= 0.0:
					e.strike = 0.3
				return
			e.cd -= dt
			if e.cd <= 0.0 and dist < 560.0:
				_wind(e, 1.1)
				e.cd = 3.6
				_hazard({"type": "line", "pos": e.pos, "a": e.aim, "len": 560.0, "w": 22.0, "warn": e.wind, "dmg": 13.0, "owner": e})
		"hound":
			_chase(e, dt, e.speed)
			e.cd -= dt
			if e.cd <= 0.0:
				e.cd = 0.45
				pools.append({"kind": "fire", "pos": e.pos, "r": 20.0, "life": 2.2, "tick": 0.0})
		"spitter":
			if e.wind > 0.0:
				e.wind -= dt
				if e.wind <= 0.0:
					e.strike = 0.25
					sounds.append("fire")
				return
			e.cd -= dt
			_keep(e, dt, 220.0, 330.0)
			if e.cd <= 0.0 and dist < 430.0:
				_wind(e, 1.0)
				e.cd = 4.4 + rng.randf() * 1.6
				_hazard({"type": "circle", "pos": pos, "r": 62.0, "warn": e.wind, "dmg": 9.0, "pool": "spore"})
		"pod":
			e.cd -= dt
			if e.cd <= 0.0 and enemies.size() < Data.TUNE.enemy_cap and dist < 700.0:
				e.cd = 4.5
				e.strike = 0.4
				for i in 2:
					spawn_foe(brood.waves[0][0], world.push_out(e.pos + Vector2.from_angle(t + i * PI) * 30.0, 9.0))
		"leaper":
			if e.wind > 0.0:
				e.wind -= dt
				e.dir = (e.mark - e.pos).normalized()
				if e.wind <= 0.0:
					_sparks(e.pos, 6, 40.0, 60.0, 0.3, "void")
					e.pos = e.mark
					e.strike = 0.3
				return
			e.cd -= dt
			_chase(e, dt, e.speed)
			if e.cd <= 0.0 and dist < 320.0:
				_wind(e, 0.85)
				e.cd = 3.6 + rng.randf()
				e.mark = world.push_out(pos, e.r)
				_hazard({"type": "circle", "pos": e.mark, "r": 58.0, "warn": e.wind, "dmg": 13.0, "owner": e})
		"blinker":
			if e.wind > 0.0:
				e.wind -= dt
				e.dir = Vector2.from_angle(e.aim)
				if e.wind <= 0.0:
					_foe_shot(e.pos, e.aim, 260.0, 10.0, false)
					e.strike = 0.25
					sounds.append("spit")
				return
			e.cd -= dt
			_chase(e, dt, e.speed)
			if e.cd <= 0.0 and dist < 600.0:
				var to := e.pos  # stays put if every try lands in a wall or the abyss
				for attempt in 8:
					var spot := pos + Vector2.from_angle(rng.randf() * TAU) * 190.0
					if not world.blocked(spot, e.r):
						to = spot
						break
				_sparks(e.pos, 8, 50.0, 80.0, 0.35, "void")
				e.pos = to
				_sparks(to, 8, 50.0, 80.0, 0.35, "cyan")
				e.cd = 3.4 + rng.randf()
				_wind(e, 0.7)
		"warder":
			_keep(e, dt, 180.0, 260.0)
			if fmod(t + e.phase, 0.1) < dt:  # the field outlasts the wait for the next one
				for o: Foe in foes_around(e.pos, 130.0):
					if o != e and o.ai != "warder" and o != boss:
						o.warded = 0.15
