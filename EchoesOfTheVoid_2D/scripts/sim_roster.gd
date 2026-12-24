class_name SimRoster
extends SimHero
## The four who join later: Cassia the shield, Sable the wraith, Orin the arcanist, Maren the reclaimer.

var resolve := 0.0  # Cassia: from shots stopped and blows taken
var phalanx_t := 0.0
var veil := 0.0  # Sable: time spent unhurt
var veil_t := 0.0
var cuts_left := 0
var attune := 0.0  # Orin: room to think
var converge := {}  # his great well {pos, t}
var salvage := 0  # Maren: what the fallen left

var _marked: Array = []  # {foe, t}: met by Sable's dash, struck a moment later
var _cut_in := 0.0
var _blocked_seen := 0
var _well_in := 0.0
var _phalanx_in := 0.0


## How full the hero's own meter is, 0..1.
func meter() -> float:
	match hero_id:
		"wanderer":
			return float(flow) / Data.HERO.flow_max
		"aster":
			return minf(1.0, float(chart) / Data.HERO.chart)
		"brann":
			return plate / plate_max()
		"nyx":
			return charge
		"cassia":
			return minf(1.0, resolve)
		"sable":
			return 1.0 if veil_t > 0.0 else veil
		"orin":
			return attune
	return minf(1.0, float(salvage) / Data.HERO.salvage)


func dash_speed() -> float:
	return {"cassia": 780.0, "sable": 1050.0}.get(hero_id, super())


func _worked(e: Foe, dmg: float, source: String) -> float:
	return super(e, dmg, source) * (1.0 + Data.HERO.attune * attune)


func _hero_step(dt: float, moved: float) -> void:
	var fresh := _dash_fresh
	match hero_id:
		"cassia":
			resolve += Data.HERO.resolve_shot * (blocked_shots - _blocked_seen)
			_blocked_seen = blocked_shots
			if dash_t > 0.0:
				for q: Dictionary in foe_shots:
					if q.life > 0.0 and q.pos.distance_to(pos) < 75.0:
						q.life = 0.0
						blocked_shots += 1
						_sparks(q.pos, 2, 40.0, 80.0, 0.2, "amber")
				for e: Foe in foes_around(pos, 42.0):
					if not _cut.has(e):
						_cut[e] = true
						hurt_foe(e, Data.HERO.rush * might(), pos, 70.0, "dash")
						if ended:
							return
			if resolve >= 1.0:
				resolve = 0.0
				hp = minf(max_hp, hp + 5.0)
				sounds.append("bash")
				_blast(pos, 185.0 * area, Data.HERO.counter * might(), 60.0, "amber", "trait")
				if ended:
					return
			if phalanx_t > 0.0:
				_phalanx(dt)
				if ended:
					return
		"sable":
			if dash_t > 0.0:
				for e: Foe in foes_around(pos, 34.0):
					if not _cut.has(e) and e.ai != "none":
						_cut[e] = true
						_marked.append({"foe": e, "t": 0.4})
			for m: Dictionary in _marked:
				m.t -= dt
				if m.t <= 0.0 and m.foe.hp > 0.0:
					fx.append({"type": "slash", "pos": m.foe.pos, "a": rng.randf() * TAU, "t": 0.0, "life": 0.22})
					hurt_foe(m.foe, Data.HERO.mark * might(), pos, 4.0, "dash")
					if ended:
						return
			_marked = _marked.filter(func(m: Dictionary) -> bool: return m.t > 0.0)
			if veil_t > 0.0:
				veil_t -= dt
				sure_crit = veil_t > 0.0
			else:
				veil = minf(1.0, veil + dt / Data.HERO.veil_time)
				if veil >= 1.0 and nearest(pos, 330.0) != null:
					veil = 0.0
					veil_t = Data.HERO.veil_lasts * duration
					sure_crit = true
					sounds.append("phase")
			if cuts_left > 0:
				_thousand(dt)
				if ended:
					return
		"orin":
			if fresh:
				_blast(pos, 135.0 * area, Data.HERO.displace * might(), 90.0, "void", "dash")
				if ended:
					return
				for e: Foe in foes_around(pos, 150.0 * area):
					e.slow = maxf(e.slow, 2.0)
			var close := nearest(pos, 115.0)
			attune = clampf(attune + (dt / 3.0 if close == null else -dt / 1.2), 0.0, 1.0)
			if not converge.is_empty():
				_converging(dt)
				if ended:
					return
		"maren":
			if fresh:
				for g: Dictionary in gems:
					if g.pos.distance_to(pos) < 480.0:
						g.fly = maxf(g.fly, 420.0)
				_servant(pos, "drone", 6.0 * duration, Data.HERO.scrap * might() / dmg_mul, "dash", 60.0)
			if salvage >= Data.HERO.salvage:
				salvage -= Data.HERO.salvage
				_salvage()
	super(dt, moved)


func _fallen(e: Foe) -> void:
	super(e)
	if hero_id == "maren" and e.ai != "none":
		salvage += 4 if e.elite != "" else 1


## A pack of parts: health when it is needed, else experience, and now and then a power.
func _salvage() -> void:
	var at := world.push_out(pos + Vector2.from_angle(rng.randf() * TAU) * 60.0, 12.0)
	if rng.randf() < 0.14:
		gems.append({"pos": at, "v": 0, "heal": 0.0, "fly": 0.0, "loot": true, "power": ["magnet", "bomb", "freeze", "overdrive"][rng.randi() % 4]})
	elif hp < max_hp * 0.95:
		gems.append({"pos": at, "v": 0, "heal": 6.0, "fly": 0.0, "loot": true})
	else:
		gems.append({"pos": at, "v": 5 + leg * 2, "heal": 0.0, "fly": 0.0, "loot": true})
	_sparks(at, 5, 30.0, 70.0, 0.4, "amber")


func hurt_player(dmg: float, source: String = "other") -> void:
	var was := hp
	super(dmg * (Data.HERO.phalanx_soak if phalanx_t > 0.0 else 1.0), source)
	if hp < was:
		veil = 0.0
		if hero_id == "cassia":
			resolve += Data.HERO.resolve_hit


# ---- ultimates --------------------------------------------------------------------------------------------------------
func _phalanx(dt: float) -> void:
	phalanx_t -= dt
	var r := 105.0 * area
	for q: Dictionary in foe_shots:
		if q.life > 0.0 and q.pos.distance_to(pos) < r + 8.0:
			q.life = 0.0
			blocked_shots += 1
			_shoot("bolt", q.pos, (q.pos - pos).angle(), 620.0, 9.0, 40.0 * might(), 3, 1.0, "ultimate", "amber")
			sounds.append("block")
	_phalanx_in -= dt
	if _phalanx_in <= 0.0:
		_phalanx_in = 0.35
		_ulting = true
		for e: Foe in foes_around(pos, r):
			hurt_foe(e, Data.HERO.phalanx * might(), pos, 55.0, "ultimate")
			if ended:
				break
		_ulting = false


## One foe after another, the toughest in sight first.
func _thousand(dt: float) -> void:
	inv = maxf(inv, 0.2)
	_cut_in -= dt
	if _cut_in > 0.0:
		return
	_cut_in = 0.09
	cuts_left -= 1
	var seen := camera_rect()
	var best: Foe = null
	for e: Foe in enemies:
		if e.ai != "none" and seen.has_point(e.pos) and (best == null or e.hp > best.hp) and not (e == boss and boss_frozen > 0.0):
			best = e
	if best == null:
		return
	fx.append({"type": "slash", "pos": best.pos, "a": rng.randf() * TAU, "t": 0.0, "life": 0.25})
	_ulting = true
	for e: Foe in foes_around(best.pos, 52.0 * area):
		hurt_foe(e, Data.HERO.cuts * might() * (1.0 if e == best else 0.6), best.pos, 2.0, "ultimate")
		if ended:
			break
	_ulting = false


func _converging(dt: float) -> void:
	converge.t -= dt
	var r := 320.0 * area
	for e: Foe in foes_around(converge.pos, r):
		if e != boss and e.speed > 0.0:
			var d: Vector2 = converge.pos - e.pos
			e.pos += d.normalized() * minf(d.length(), 210.0 * dt)
	_well_in -= dt
	_ulting = true
	if _well_in <= 0.0:
		_well_in = 0.4
		for e: Foe in foes_around(converge.pos, 150.0 * area):
			hurt_foe(e, Data.HERO.converge * might(), converge.pos, 0.0, "ultimate")
			if ended:
				break
	if not ended and converge.t <= 0.0:
		var at: Vector2 = converge.pos
		converge = {}
		_blast(at, 230.0 * area, Data.HERO.converge_end * might(), 40.0, "void", "ultimate")
	_ulting = false


func unleash() -> void:
	if ended or reso < 100.0 or not choices.is_empty():
		return
	super()
	match hero.ult:
		"phalanx":
			phalanx_t = 5.5 * duration
			_phalanx_in = 0.0
			resolve = 0.0
		"cuts":
			cuts_left = int(18 * duration)
			_cut_in = 0.0
		"converge":
			var at := _thickest(420.0, 200.0)
			converge = {"pos": at if at != Vector2.INF else pos, "t": 3.6 * duration}
			_well_in = 0.0
		"reclaim":
			foe_shots.clear()
			_ring(pos, 480.0, "cyan", 0.7)
			var seen := camera_rect().grow(20.0)
			var got := 0.0
			_ulting = true
			for e: Foe in enemies.duplicate():
				if e.hp <= 0.0 or e.ai == "none" or not seen.has_point(e.pos):
					continue
				var weak: bool = e != boss and e.elite == "" and e.hp < e.max_hp * 0.4
				hurt_foe(e, e.hp * 3.0 if weak else Data.HERO.reclaim * might(), pos, 8.0, "ultimate")
				if ended:
					break
				if e.hp <= 0.0:
					got += 1.0
			_ulting = false
			if not ended:
				hp = minf(max_hp, hp + minf(max_hp * 0.35, got * 1.2))
				for i in 6:
					_servant(pos + Vector2.from_angle(i * TAU / 6.0) * 50.0, brood.waves[0][0], 9.0 * duration, 34.0 * might() / dmg_mul, "ultimate", 60.0)
