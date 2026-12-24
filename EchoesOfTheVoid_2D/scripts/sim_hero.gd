class_name SimHero
extends SimBoss
## What sets the four heroes apart: their dashes, traits and ultimates.

var _dash_fresh := false
var _cut := {}  # foes this dash has already met
var _quake_in := 0.0
var _storm_in := 0.0


func dash_cooldown() -> float:
	return (hero.dash_cd - 0.25 * perks.get("fleet", 0)) * (1.0 - 0.08 * passives.get("swiftdash", 0))


## Along the way the hero walks, or toward a point the player aimed at.
func dash(toward: Vector2 = Vector2.ZERO) -> void:
	if ended or dashes <= 0 or dash_t > 0.0 or not choices.is_empty():
		return
	dash_dir = toward.normalized() if toward != Vector2.ZERO else (vel.normalized() if vel.length() > 5.0 else Vector2.from_angle(face))
	dash_t = 0.24 if hero_id == "brann" else 0.18
	dashes -= 1
	if perks.get("slip", 0) > 0:
		inv = maxf(inv, dash_t + 0.1 * perks.slip)
	if dash_cd <= 0.0:
		dash_cd = dash_cooldown()
	_dash_fresh = true
	_dashed()
	_cut = {}
	if artifacts.has("spurs"):
		spur_t = 2.0
	if artifacts.has("boots"):
		for i in 5:
			patches.append({"pos": pos + dash_dir * i * 34.0, "r": 34.0, "dot": 16.0 * might(), "life": 2.2 * duration, "tick": 0.1 * i, "source": "artifact"})
	sounds.append({"brann": "rush", "cassia": "rush", "aster": "phase", "sable": "phase", "orin": "phase", "ilka": "crack", "dorn": "quake", "corvin": "phase", "lior": "phase", "solenne": "phase"}.get(hero_id, "dash"))


func dash_speed() -> float:
	return {"aster": 0.0, "brann": 760.0}.get(hero_id, 900.0) * (1.0 + 0.05 * passives.get("swiftdash", 0))


func _dash_step(dt: float) -> void:
	if jammed <= 0.0:
		dash_cd = maxf(0.0, dash_cd - dt)
	if dash_cd <= 0.0 and dashes < dash_max():
		dashes += 1
		if dashes < dash_max():
			dash_cd = dash_cooldown()


## The farthest open spot along a blink. Pits may be crossed, but never into a place with no way back.
func blink_spot() -> Vector2:
	var far: float = Data.HERO.blink
	while far > 20.0:
		var at := pos + dash_dir * far
		if not world.blocked(at, 13.0) and world.reachable(at) and not _walled(pos, at):
			return at
		far -= 12.0
	return pos


func _hero_step(dt: float, moved: float) -> void:
	match hero_id:
		"wanderer":
			flow_t -= dt
			if flow_t <= 0.0:
				flow = 0
			if dash_t > 0.0:
				for e: Foe in foes_around(pos, 26.0):
					if _cut.has(e) or e.ai == "none":
						continue
					_cut[e] = true
					flow = mini(Data.HERO.flow_max, flow + 1)
					flow_t = Data.HERO.flow_time
					if dash_cd > 0.0:
						dash_cd = maxf(0.4, dash_cd - Data.HERO.cut_refund)
					hurt_foe(e, Data.HERO.cut * might(), pos, 8.0, "dash")
					if ended:
						return
		"aster":
			if _dash_fresh:
				rifts.append({"pos": pos, "t": 0.0})
				_sparks(pos, 10, 40.0, 90.0, 0.35, "amber")
				pos = blink_spot()
				_sparks(pos, 10, 40.0, 90.0, 0.35, "cyan")
			if chart >= Data.HERO.chart:
				chart -= Data.HERO.chart
				for i in 6:
					_star(pos, i * TAU / 6.0, "trait")
				sounds.append("shard")
		"brann":
			if _dash_fresh:
				mines.append({"pos": pos, "r": 105.0 * area, "dmg": Data.HERO.ram_mine * might(), "arm": 0.3, "life": 9.0 * duration, "source": "dash"})
			if dash_t > 0.0:
				for e: Foe in foes_around(pos, 34.0):
					if not _cut.has(e):
						_cut[e] = true
						hurt_foe(e, Data.HERO.ram * might(), pos, 60.0, "dash")
						if ended:
							return
			if plate_broke:
				plate_broke = false
				shake = maxf(shake, 9.0)
				_blast(pos, 150.0 * area, Data.HERO.plate_blast * might(), 45.0, "amber", "trait")
				if ended:
					return
			plate_rest = maxf(0.0, plate_rest - dt)
			if plate_rest <= 0.0:
				plate = minf(plate_max(), plate + plate_max() * 0.4 * dt)
			if bastion_t > 0.0:
				_quake_in -= dt
				if _quake_in <= 0.0:
					_quake_in = 0.8
					_ulting = true
					_blast(pos, 200.0 * area, Data.HERO.quake * might(), 30.0, "amber", "ultimate")
					_ulting = false
					if ended:
						return
		"nyx":
			charge = minf(1.0, charge + moved / Data.HERO.static_run)
			if charge >= 1.0 and _strike(4, Data.HERO.static, "trait"):
				charge = 0.0
			if ended:
				return
			if storm_t > 0.0:
				storm_t -= dt
				_storm_in -= dt
				if _storm_in <= 0.0:
					_storm_in = 0.22
					_ulting = true
					var near := foes_around(pos, 330.0).filter(func(e: Foe) -> bool: return e.ai != "none")
					if not near.is_empty():
						var e: Foe = near[rng.randi() % near.size()]
						fx.append({"type": "zap", "line": PackedVector2Array([e.pos + Vector2(0, -240), e.pos]), "t": 0.0, "life": 0.2})
						_blast(e.pos, 46.0 * area, Data.HERO.storm_hit * might(), 6.0, "cyan", "ultimate")
						sounds.append("zap")
					_ulting = false
	_dash_fresh = false
	for r: Dictionary in rifts:
		r.t += dt
		for e: Foe in foes_around(r.pos, Data.HERO.rift_r * area):
			e.slow = maxf(e.slow, 0.3)
		if r.t >= Data.HERO.rift_life:
			_blast(r.pos, Data.HERO.rift_r * area, Data.HERO.rift * might(), -14.0, "amber", "dash")
			if ended:
				return
			for i in 8:
				_star(r.pos, i * TAU / 8.0, "dash")
	rifts = rifts.filter(func(r: Dictionary) -> bool: return r.t < Data.HERO.rift_life)
	if shatter and freeze_t <= 0.0:
		shatter = false
		_shatter()


## One of Aster's stars; it turns toward the nearest foe as it flies.
func _star(at: Vector2, a: float, source: String) -> void:
	_shoot("star", at, a, 430.0, 9.0, Data.HERO.chart_star * might(), 2, 1.3, source, "amber")


func _shatter() -> void:
	shake = maxf(shake, 12.0)
	sounds.append("ultimate")
	_ring(pos, 520.0, "ice", 0.5)
	_ulting = true
	var seen := camera_rect().grow(40.0)
	for e: Foe in enemies.duplicate():
		if e.hp > 0.0 and e.ai != "none" and seen.has_point(e.pos):
			_sparks(e.pos, 3, 60.0, 120.0, 0.35, "ice")
			hurt_foe(e, Data.HERO.shatter * might(), e.pos, 0.0, "ultimate")
			if ended:
				break
	_ulting = false


## Lightning from the hero through the nearest foes. False when nobody is in reach.
func _strike(links: int, dmg: float, source: String) -> bool:
	var e := nearest(pos, 260.0)
	if e == null:
		return false
	var hit := {}
	var line := PackedVector2Array([pos])
	for i in links:
		hit[e] = true
		line.append(e.pos)
		hurt_foe(e, dmg * might(), line[-2], 3.0, source)
		if ended:
			break
		var next: Foe = null
		var bd := 170.0
		for o: Foe in foes_around(e.pos, 170.0):
			if not hit.has(o) and o.ai != "none" and o.pos.distance_to(e.pos) < bd:
				next = o
				bd = o.pos.distance_to(e.pos)
		if next == null:
			break
		e = next
	fx.append({"type": "zap", "line": line, "t": 0.0, "life": 0.2})
	sounds.append("zap")
	return true


func unleash() -> void:
	if ended or reso < 100.0 or not choices.is_empty():
		return
	reso = 0.0
	shake = 14.0
	if artifacts.has("stone"):
		overdrive_t = maxf(overdrive_t, 3.0)
		for w: Dictionary in weapons:
			w.t = minf(w.t, 0.05)
	sounds.append(hero.ult)
	match hero.ult:
		"pulse":
			foe_shots.clear()
			_ring(pos, 460.0, "ice", 0.6)
			_ring(pos, 300.0, "cyan", 0.5)
			_rebuild_grid()
			_ulting = true
			for e: Foe in foes_around(pos, 460.0):
				hurt_foe(e, 90.0 * might(), pos, 40.0, "ultimate")
				if ended:
					break
			_ulting = false
			flow = Data.HERO.flow_max
			flow_t = Data.HERO.flow_time * 1.5
		"stasis":
			freeze_t = 3.5 * duration
			shatter = true
			foe_shots.clear()
			_ring(pos, 500.0, "ice", 0.8)
		"bastion":
			bastion_t = 5.0 * duration
			_quake_in = 0.0
			plate = plate_max()
			hp = minf(max_hp, hp + max_hp * 0.3)
		"storm":
			storm_t = Data.HERO.storm * duration
			_storm_in = 0.0
			dashes = dash_max()
