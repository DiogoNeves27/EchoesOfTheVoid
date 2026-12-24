class_name SimCast
extends SimRoster
## The eight who join from the far worlds: Ilka the dancer, Dorn the quarryman, Vesna the hive keeper, Ruun the gunner,
## Thessaly the gardener, Corvin the clockmaker, Lior the mirror thief and Solenne the priest of eclipses.

const C := {
	"spin": 34.0, "encore": 10, "encore_each": 0.035, "encore_time": 3.5, "carousel": 30.0,
	"slide": 44.0, "bedrock": 0.65, "quake": 26.0, "quake_every": 1.3, "rock": 78.0,
	"swarm": 17.0, "jelly": 18, "bees": 8, "queen": 21.0,
	"recoil": 80.0, "mark": 0.35, "broadside": 125.0,
	"thorn": 20.0, "seed": 5, "bloom": 46.0, "garden": 30.0,
	"rewind": 2.5, "mend": 18.0, "hour": 12.0, "chime": 38.0, "borrowed": 2.2,
	"double": 26.0, "glimmer": 7.0, "shards": 62.0, "faces": 36.0,
	"phase": 8.0, "night": 0.32, "day": 1.0, "umbral": 48.0, "totality": 24.0,
}

var encore := 0  # Ilka: falls close by, while the dance goes on
var encore_t := 0.0
var reign_t := 0.0  # how long an ultimate of theirs still lasts
var jelly := 0  # Vesna: falls toward the next bee
var bees := 0
var quarry: Foe = null  # Ruun: whoever is worth the most
var seeds: Array = []  # Thessaly: {pos, t}
var sown := 0
var hour := 0.0  # Corvin: time until the clock strikes
var glimmers := 0  # Lior: reflections that will take a blow
var glimmer_t := 0.0
var doubles: Array = []  # {pos, life, t}
var night := false  # Solenne
var phase_t := 0.0

var _beat := 0.0
var _hum := 0.0
var _was: Array = []  # Corvin: [place, health] ten times a second


func meter() -> float:
	match hero_id:
		"ilka":
			return float(encore) / C.encore
		"dorn":
			return clampf(still_t / 0.5, 0.0, 1.0)
		"vesna":
			return float(jelly) / C.jelly
		"ruun":
			return 1.0 if quarry != null and quarry.hp > 0.0 else 0.0
		"thessaly":
			return float(sown) / C.seed
		"corvin":
			return hour / C.hour
		"lior":
			return glimmer_t / C.glimmer
		"solenne":
			return phase_t / C.phase
	return super()


func dash_speed() -> float:
	return {"corvin": 0.0, "dorn": 700.0, "ilka": 940.0, "vesna": 960.0}.get(hero_id, super())


func _cast_reset() -> void:
	encore = 0
	encore_t = 0.0
	reign_t = 0.0
	jelly = 0
	bees = 0
	quarry = null
	seeds.clear()
	sown = 0
	hour = 0.0
	glimmers = 1
	glimmer_t = 0.0
	doubles.clear()
	night = false
	phase_t = 0.0
	_was.clear()


func _haste_more() -> float:
	return super() * (C.borrowed if hero_id == "corvin" and reign_t > 0.0 else 1.0)


func _worked(e: Foe, dmg: float, source: String) -> float:
	dmg = super(e, dmg, source)
	match hero_id:
		"ilka":
			dmg *= 1.0 + C.encore_each * encore
		"ruun":
			dmg *= 1.0 + (C.mark if e == quarry else 0.0)
		"solenne":
			dmg *= 1.0 + (C.night if night or reign_t > 0.0 else 0.0)
	return dmg


func hurt_player(dmg: float, source: String = "other") -> void:
	if hero_id == "lior" and glimmers > 0 and dash_t <= 0.0 and inv <= 0.0 and shield <= 0.0 and dmg > 0.0 and not ended and not god:
		glimmers -= 1
		inv = 0.7
		sounds.append("mirror")
		_blast(pos, 130.0 * area, C.shards * might(), 40.0, "ice", "trait")
		return
	if hero_id == "dorn" and still_t > 0.5:
		dmg *= C.bedrock
	super(dmg, source)


func _fallen(e: Foe) -> void:
	super(e)
	if e.ai == "none":
		return
	match hero_id:
		"ilka":
			if e.pos.distance_to(pos) < 170.0:
				encore = mini(C.encore, encore + 1)
				encore_t = C.encore_time
		"vesna":
			jelly += 1
			if jelly >= C.jelly:
				jelly = 0
				if bees < C.bees:
					bees += 1
					sounds.append("buzz")
		"ruun":
			if e == quarry:
				quarry = null
				dashes = dash_max()
				reso = minf(100.0, reso + 5.0)
				_ring(e.pos, 70.0, "amber", 0.4)
		"thessaly":
			sown += 1
			if sown >= C.seed:
				sown = 0
				if seeds.size() < 14:
					seeds.append({"pos": world.push_out(e.pos, 12.0), "t": 0.0})


func _hero_step(dt: float, moved: float) -> void:
	var fresh := _dash_fresh
	match hero_id:
		"ilka":
			_ilka(dt, fresh)
		"dorn":
			_dorn(dt, fresh)
		"vesna":
			_vesna(dt, fresh)
		"ruun":
			_ruun(dt, fresh)
		"thessaly":
			_thessaly(dt, fresh)
		"corvin":
			_corvin(dt, fresh)
		"lior":
			_lior(dt, fresh)
		"solenne":
			_solenne(dt, fresh)
	if ended:
		return
	reign_t = maxf(0.0, reign_t - dt)
	super(dt, moved)


## True once every so many seconds while an ultimate lasts.
func _struck_time(dt: float, every: float) -> bool:
	if reign_t <= 0.0:
		return false
	_beat -= dt
	if _beat > 0.0:
		return false
	_beat = every
	return true


## Everybody in a circle takes the ultimate's blow.
func _reign_hit(at: Vector2, r: float, dmg: float, knock: float) -> void:
	_ulting = true
	for e: Foe in foes_around(at, r):
		hurt_foe(e, dmg * might(), at, knock, "ultimate")
		if ended:
			break
	_ulting = false


func _ilka(dt: float, fresh: bool) -> void:
	encore_t -= dt
	if encore_t <= 0.0 and encore > 0:
		encore -= 1
		encore_t = 0.25
	if fresh:
		_blast(pos, 120.0 * area, C.spin * might(), 30.0, "cyan", "dash")
		if ended:
			return
	if dash_t > 0.0:
		for q: Dictionary in foe_shots:
			if q.pos.distance_to(pos) < 60.0:
				q.life = 0.0
	if _struck_time(dt, 0.3):
		_reign_hit(pos, 235.0 * area, C.carousel, 0.0)
		if ended:
			return
		for e: Foe in foes_around(pos, 235.0 * area):
			if e != boss and e.speed > 0.0:
				e.knock = (pos - e.pos) * 2.4
		sounds.append("crack")


func _dorn(dt: float, fresh: bool) -> void:
	if fresh:
		_hum = 0.0
	if dash_t > 0.0:
		_hum -= dt
		if _hum <= 0.0:  # every step of it breaks the ground
			_hum = 0.06
			fx.append({"type": "crack", "pos": pos, "a": dash_dir.angle(), "r": 62.0 * area, "t": 0.0, "life": 0.6})
			for e: Foe in foes_around(pos, 66.0 * area):
				if not _cut.has(e):
					_cut[e] = true
					hurt_foe(e, C.slide * might(), pos, 50.0, "dash")
					e.slow = maxf(e.slow, 1.2)
					if ended:
						return
	elif still_t > 0.5:
		_hum -= dt
		if _hum <= 0.0:
			_hum = C.quake_every
			_blast(pos, 135.0 * area, C.quake * might(), 18.0, "amber", "trait")
			sounds.append("quake")
			if ended:
				return
	if _struck_time(dt, 0.13):
		var near := foes_around(pos, 430.0).filter(func(e: Foe) -> bool: return e.ai != "none")
		var at: Vector2 = near[rng.randi() % near.size()].pos if not near.is_empty() else pos + Vector2.from_angle(rng.randf() * TAU) * 200.0
		fx.append({"type": "rock", "pos": at, "t": 0.0, "life": 0.45})
		_ulting = true
		_blast(at, 74.0 * area, C.rock * might(), 26.0, "amber", "ultimate")
		_ulting = false
		shake = maxf(shake, 4.0)
		sounds.append("slam")


func _sting(at: Vector2, a: float, dmg: float, source: String) -> void:
	_shoot("hornet", at, a, 350.0, 8.0, dmg * might(), 2, 1.8, source, "amber")


func _vesna(dt: float, fresh: bool) -> void:
	if fresh:
		for i in 7:
			_sting(pos, i * TAU / 7.0, C.swarm, "dash")
		sounds.append("buzz")
	if bees > 0:
		_hum -= dt
		if _hum <= 0.0 and nearest(pos, 380.0) != null:
			_hum = 1.7 / bees
			_sting(pos + Vector2.from_angle(t * 2.0 + bees) * 34.0, rng.randf() * TAU, C.swarm, "trait")
	if _struck_time(dt, 0.16):
		_ulting = true
		for i in 3:
			_sting(pos + Vector2.from_angle(rng.randf() * TAU) * 60.0, rng.randf() * TAU, C.queen, "ultimate")
		_ulting = false
		if rng.randf() < 0.3:
			sounds.append("buzz")


func _toughest() -> Foe:
	var seen := camera_rect()
	var best: Foe = null
	for e: Foe in enemies:
		if e.hp > 0.0 and e.ai != "none" and not e.under and not e.asleep and seen.has_point(e.pos) and (best == null or e.hp > best.hp):
			best = e
	return best


## A line of light through everybody on the way.
func _rail(from: Vector2, a: float, wide: float, dmg: float, source: String) -> void:
	fx.append({"type": "rail", "pos": from, "a": a, "r": 800.0, "w": wide, "t": 0.0, "life": 0.35})
	for e: Foe in _along(from, a, 800.0, wide):
		hurt_foe(e, dmg * might(), from, 30.0, source)
		if ended:
			return
	sounds.append("rail")


func _ruun(dt: float, fresh: bool) -> void:
	if fresh:
		var goal := nearest(pos, 520.0)
		_rail(pos, (aim_at - pos).angle() if manual else ((goal.pos - pos).angle() if goal != null else dash_dir.angle() + PI), 30.0 * area, C.recoil, "dash")
		if ended:
			return
	_hum -= dt
	if quarry != null and (quarry.hp <= 0.0 or quarry.pos.distance_to(pos) > 900.0):
		quarry = null
	if quarry == null and _hum <= 0.0:
		_hum = 0.5
		quarry = _toughest()
	if _struck_time(dt, 0.42):
		var goal := _toughest()
		if goal != null:
			_ulting = true
			_rail(pos, (goal.pos - pos).angle(), 60.0 * area, C.broadside, "ultimate")
			_ulting = false
			shake = maxf(shake, 7.0)


func _thessaly(dt: float, fresh: bool) -> void:
	if fresh:
		for i in 5:
			patches.append({"pos": pos + dash_dir * i * 34.0, "r": 42.0 * area, "dot": C.thorn * 0.5 * might(), "life": 3.0 * duration, "tick": 0.1 * i, "source": "dash", "root": true})
		sounds.append("vine")
	for a: Dictionary in patches:
		if a.has("root"):
			for e: Foe in foes_around(a.pos, a.r):
				e.slow = maxf(e.slow, 0.3)
	for s: Dictionary in seeds:
		s.t += dt
		if s.t > 0.5 and s.pos.distance_to(pos) < 46.0:
			s.t = 99.0
			hp = minf(max_hp, hp + 2.5 * mending())
			_blast(s.pos, 125.0 * area, C.bloom * might(), 24.0, "venom", "trait")
			sounds.append("spring")
			if ended:
				return
	seeds = seeds.filter(func(s: Dictionary) -> bool: return s.t < 24.0)
	if _struck_time(dt, 0.5):
		var before := kills
		_reign_hit(pos, 460.0, C.garden, 0.0)
		if ended:
			return
		for e: Foe in foes_around(pos, 460.0):
			e.slow = maxf(e.slow, 0.8)
		hp = minf(max_hp, hp + minf(6.0, (kills - before) * 0.8) * mending())
		sounds.append("vine")


func _corvin(dt: float, fresh: bool) -> void:
	if fresh:
		_blast(pos, 100.0 * area, C.chime * might(), 30.0, "amber", "dash")
		if ended:
			return
		if not _was.is_empty():
			var then: Array = _was[0]
			_ring(pos, 60.0, "amber", 0.4)
			pos = then[0]
			hp = clampf(minf(then[1], hp + C.mend), hp, max_hp)
			_was.clear()
			_ring(pos, 60.0, "cyan", 0.4)
	_hum -= dt
	if _hum <= 0.0:
		_hum = 0.1
		_was.append([pos, hp])
		if _was.size() > int(C.rewind * 10.0):
			_was.pop_front()
	hour += dt
	if hour >= C.hour and nearest(pos, 420.0) != null:  # the hour strikes: everything goes off at once
		hour = 0.0
		for w: Dictionary in weapons:
			w.t = minf(w.t, 0.0)
			if w.has("hold"):
				w.hold = 1.0
		_blast(pos, 170.0 * area, C.chime * might(), 20.0, "amber", "trait")
		sounds.append("bell")
		if ended:
			return
	if reign_t > 0.0:
		for e: Foe in enemies:
			e.slow = maxf(e.slow, 0.2)


func _lior(dt: float, fresh: bool) -> void:
	if fresh:
		doubles.append({"pos": pos, "life": 3.2 * duration, "t": 0.0, "dmg": C.double, "source": "dash"})
	if glimmers < 2:
		glimmer_t += dt
		if glimmer_t >= C.glimmer:
			glimmer_t = 0.0
			glimmers += 1
	for d: Dictionary in doubles:
		d.life -= dt
		d.t -= dt
		if d.t > 0.0:
			continue
		d.t = 0.3
		_ulting = d.source == "ultimate"
		if _ulting:
			var goal := nearest(d.pos, 300.0)
			if goal != null:
				d.pos = goal.pos + Vector2.from_angle(rng.randf() * TAU) * 30.0
		for e: Foe in foes_around(d.pos, 88.0 * area):
			hurt_foe(e, d.dmg * might(), d.pos, 6.0, d.source)
			if ended:
				break
		_ulting = false
		if ended:
			return
	doubles = doubles.filter(func(d: Dictionary) -> bool: return d.life > 0.0)


func _solenne(dt: float, fresh: bool) -> void:
	phase_t += dt
	if fresh or phase_t >= C.phase:
		phase_t = 0.0
		night = not night
		if fresh:
			_blast(pos, 140.0 * area, C.umbral * might(), 34.0, "void" if night else "amber", "dash")
			if ended:
				return
		_ring(pos, 90.0, "void" if night else "amber", 0.5)
	if not night:
		hp = minf(max_hp, hp + C.day * mending() * idle_mend() * dt)
	if reign_t > 0.0:
		foe_shots.clear()
	if _struck_time(dt, 0.4):
		_reign_hit(pos, 520.0, C.totality, 0.0)
		if ended:
			return
		for e: Foe in foes_around(pos, 520.0):
			e.slow = maxf(e.slow, 0.6)


func unleash() -> void:
	if ended or reso < 100.0 or not choices.is_empty():
		return
	super()
	var lasts: float = {"carousel": 5.0, "rockfall": 4.0, "queen": 6.0, "broadside": 3.4, "garden": 5.0, "borrowed": 6.0, "faces": 5.0, "totality": 6.0}.get(hero.ult, 0.0)
	if lasts == 0.0:
		return
	reign_t = lasts * duration
	_beat = 0.0
	_ring(pos, 360.0, "amber", 0.6)
	if hero.ult == "faces":
		for i in 7:
			doubles.append({"pos": pos + Vector2.from_angle(i * TAU / 7.0) * 90.0, "life": reign_t, "t": i * 0.04, "dmg": C.faces, "source": "ultimate"})
