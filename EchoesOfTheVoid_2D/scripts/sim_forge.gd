class_name SimForge
extends SimArsenal
## The weapons of the second half of the forge, and what the disciplines, bonds and artifacts that came with them do.

const ALIVE := ["drone", "warden", "legion", "host", "outpost", "bastille", "mirror", "gallery"]  # what fights beside the hero
const TICK := 0.1

var still_t := 0.0  # seconds without a step
var wind_t := 0.0  # Second Wind: quicker for a moment
var spur_t := 0.0
var feast: Array = []  # when each of the last falls was
var spared := 0  # blows the Paper Mask has taken in this level
var _wind_in := 0.0
var _bramble_in := 0.0
var _feet: Array = []  # where the hero was, ten times a second, for the doubles
var _feet_in := 0.0
var _sharing := false
var _chests := 0
var _split := 0


func _rank(id: String) -> int:
	return passives.get(id, 0)


# ---- the weapons ------------------------------------------------------------------------------------------------------
func _made(w: Dictionary, dt: float) -> bool:
	match w.id:
		"lash", "riptide":
			_lash(w, dt)
		"anvil", "moonfall":
			_anvil(w, dt)
		"mortar", "barrage":
			_mortar(w, dt)
		"rimefan", "winter":
			_rimefan(w, dt)
		"tether", "webwork":
			_tether(w, dt)
		"cinder", "pyre":
			_cinder(w, dt)
		"outpost", "bastille":
			_outpost(w, dt)
		"gong", "reckoning":
			_gong(w, dt)
		"hornets", "swarmlord":
			_hornets(w, dt)
		"sunder", "faultline":
			_sunder(w, dt)
		"mirror", "gallery":
			_mirror(w, dt)
		"railbow", "horizon":
			_railbow(w, dt)
		"briar", "wildwood":
			_briar(w, dt)
		"dice", "jackpot":
			_dice(w, dt)
		"orb", "maelstrom":
			_storm_orb(w, dt)
		"scythe", "harvester":
			_scythe(w, dt)
		_:
			return false
	return true


## Everybody a straight line of this width touches.
func _along(from: Vector2, a: float, reach: float, wide: float) -> Array:
	var way := Vector2.from_angle(a)
	return foes_around(from + way * reach * 0.5, reach * 0.5 + wide).filter(func(e: Foe) -> bool:
		var d := (e.pos - from).rotated(-a)
		return d.x > -e.r and d.x < reach + e.r and absf(d.y) < wide * 0.5 + e.r)


## A whip: the farther out it catches somebody, the harder it bites.
func _lash(w: Dictionary, dt: float) -> void:
	w.t -= dt
	if w.t > 0.0:
		return
	var tide: bool = w.id == "riptide"
	var l := mini(w.lvl, 5)
	var reach: float = (300.0 if tide else [0, 190, 210, 215, 240, 265][l]) * sqrt(area)
	var way := _sight(reach + 20.0)
	if is_nan(way):
		return
	w.t = (0.75 if tide else 1.0 if l >= 3 else 1.25) * cd_mul
	w.aim = way
	var turns: Array = [-0.42, 0.0, 0.42] if tide else ([0.0, PI] if l >= 5 else [0.0])
	for turn: float in turns:
		fx.append({"type": "lash", "a": way + turn, "r": reach, "side": 1.0 if rng.randf() < 0.5 else -1.0, "tide": tide, "t": 0.0, "life": 0.26})
		for e: Foe in _along(pos, way + turn, reach, 30.0 * area):
			var tip := e.pos.distance_to(pos) > reach * 0.62
			hurt_foe(e, (54.0 if tide else [0, 26, 31, 38, 42, 50][l]) * (2.0 if tip else 1.0) * dmg_mul, pos, 0.0 if tide else 16.0, w.id)
			if ended:
				return
			if tide and e != boss and e.speed > 0.0:
				e.knock = (pos - e.pos) * 3.2
	sounds.append("crack")


## A weight on a chain, swung once round.
func _anvil(w: Dictionary, dt: float) -> void:
	var moon: bool = w.id == "moonfall"
	var l := mini(w.lvl, 5)
	var reach: float = (185.0 if moon else [0, 122, 122, 146, 146, 160][l]) * sqrt(area)
	var n := 2 if moon or l >= 5 else 1
	if not w.has("left"):
		w.left = 0.0
		w.a = face
		w.hits = {}
		w.balls = []
	if w.left <= 0.0:
		w.balls = []
		w.t -= dt
		if w.t > 0.0 or nearest(pos, reach + 70.0) == null:
			return
		w.left = TAU
		w.hits = {}
		w.t = (0.05 if moon else 1.15 if l >= 4 else 1.45) * cd_mul
		sounds.append("rush")
	var turn := (5.6 if moon else 6.4) * dt
	w.left -= turn
	w.a += turn
	w.aim = w.a
	w.balls = []
	for i in n:
		var at := pos + Vector2.from_angle(w.a + i * TAU / n) * reach
		w.balls.append(at)
		var caught := foes_around(at, (34.0 if moon else 28.0) * area)
		caught.append_array(_along(pos, w.a + i * TAU / n, reach, 18.0))  # and whoever the chain meets
		for e: Foe in caught:
			if t - w.hits.get(e, -9.0) < 0.5:
				continue
			w.hits[e] = t
			var tied: bool = bonded("anchorage") and _tied(e)
			hurt_foe(e, (135.0 if moon else [0, 60, 78, 88, 98, 118][l]) * (1.35 if tied else 1.0) * dmg_mul, pos, 60.0, w.id)
			if ended:
				return
			if moon:
				e.slow = maxf(e.slow, 1.4)
			sounds.append("bash")


## Shells that climb, fall and fly to pieces.
func _mortar(w: Dictionary, dt: float) -> void:
	var many: bool = w.id == "barrage"
	var l := mini(w.lvl, 5)
	if not w.has("shells"):
		w.shells = []
	var r: float = (96.0 if many else [0, 66, 74, 82, 82, 92][l]) * area
	for s: Dictionary in w.shells:
		s.t += dt
		if s.t < s.life:
			continue
		_blast(s.to, r, (64.0 if many else [0, 40, 48, 54, 58, 68][l]) * dmg_mul, 24.0, "amber", w.id)
		if ended:
			return
		for i in (7 if many else 5 if l >= 3 else 3):
			_shoot("bolt", s.to, rng.randf() * TAU, 430.0, 7.0, (20.0 if many else 13.0) * dmg_mul, 1, 0.4, w.id, "amber")
		if many or bonded("firestorm"):
			patches.append({"pos": s.to, "r": r * 0.62, "dot": 11.0 * dmg_mul, "life": 2.0 * duration, "tick": 0.3, "source": w.id})
		sounds.append("burst")
	w.shells = w.shells.filter(func(s: Dictionary) -> bool: return s.t < s.life)
	w.t -= dt
	if w.t > 0.0 or (manual and not trigger):
		return
	var at := _spot(430.0) if manual else _thickest(430.0, r)
	if at == Vector2.INF:
		return
	w.t = (1.5 if many else 1.7) * cd_mul
	w.aim = (at - pos).angle()
	var n: int = 5 if many else [0, 1, 1, 2, 2, 3][l]
	for i in n:
		w.shells.append({"from": pos, "to": at + (Vector2.from_angle(i * 2.4 + t) * r * 0.85 if i > 0 else Vector2.ZERO), "t": -0.09 * i, "life": 0.62})
	sounds.append("mortar")


## Breath of the deep cold. Whoever takes it three times is frozen through, and cracks.
func _rimefan(w: Dictionary, dt: float) -> void:
	w.t -= dt
	if w.t > 0.0:
		return
	var deep: bool = w.id == "winter"
	var l := mini(w.lvl, 5)
	var reach: float = (215.0 if deep else [0, 150, 172, 176, 190, 210][l]) * area
	var way := _sight(reach)
	if is_nan(way):
		return
	w.t = (1.0 if deep else 1.05 if l >= 3 else 1.35) * cd_mul
	w.aim = way
	var arc: float = TAU if deep else 1.5 if l >= 4 else 1.1
	fx.append({"type": "frost", "a": way, "r": reach, "arc": arc, "t": 0.0, "life": 0.4})
	for e: Foe in foes_around(pos, reach):
		if arc < TAU and absf(angle_difference((e.pos - pos).angle(), way)) > arc * 0.5:
			continue
		e.slow = maxf(e.slow, 1.1 * duration)
		e.cold += 1
		var cracks: bool = e.cold >= (2 if deep else 3)
		var dmg: float = (72.0 if deep else [0, 28, 36, 42, 50, 60][l]) * dmg_mul
		hurt_foe(e, dmg * (2.4 if cracks else 1.0), pos, 4.0, w.id)
		if ended:
			return
		if cracks:
			e.cold = 0
			e.slow = maxf(e.slow, 2.2 * duration)
			_sparks(e.pos, 6, 60.0, 90.0, 0.4, "ice")
	sounds.append("frost")


func _tied(e: Foe) -> bool:
	for w: Dictionary in weapons:
		if w.id in ["tether", "webwork"] and w.get("ties", []).has(e):
			return true
	return false


## Threads between foes: what one suffers, the others feel.
func _tether(w: Dictionary, dt: float) -> void:
	var web: bool = w.id == "webwork"
	var l := mini(w.lvl, 5)
	if not w.has("ties"):
		w.ties = []
		w.left = 0.0
		w.beat = 0.0
	w.ties = w.ties.filter(func(e: Foe) -> bool: return e.hp > 0.0 and e.pos.distance_to(pos) < 700.0)
	w.left -= dt
	w.t -= dt
	if w.left <= 0.0:
		w.ties = []
	if not w.ties.is_empty():
		w.beat -= dt
		var middle := Vector2.ZERO
		for e: Foe in w.ties:
			middle += e.pos / w.ties.size()
		if web:
			for e: Foe in w.ties:
				if e != boss and e.speed > 0.0:
					e.pos = e.pos.move_toward(middle, 90.0 * dt)
		if w.beat <= 0.0:
			w.beat = 0.5
			for e: Foe in w.ties.duplicate():
				if e.hp > 0.0:
					_sharing = true  # the thread's own pull is not passed on
					hurt_foe(e, (28.0 if web else [0, 13, 16, 18, 20, 24][l]) * dmg_mul, middle, 0.0, w.id, false)
					_sharing = false
				if ended:
					return
	if w.t > 0.0:
		return
	var way := _sight(380.0)
	if is_nan(way):
		return
	var e := _ahead(way, 380.0) if manual else nearest(pos, 380.0)
	if e == null:
		return
	w.t = (3.0 if web else 3.6) * cd_mul
	w.left = (3.4 if web or l >= 3 else 2.6) * duration
	w.beat = 0.1
	w.aim = way
	w.ties = [e]
	var most: int = 11 if web else [0, 3, 4, 5, 6, 8][l]
	while w.ties.size() < most:
		var next: Foe = null
		var near := 190.0 * area
		for o: Foe in foes_around(w.ties[-1].pos, near):
			if not w.ties.has(o) and o.ai != "none" and o.pos.distance_to(w.ties[-1].pos) < near:
				near = o.pos.distance_to(w.ties[-1].pos)
				next = o
		if next == null:
			break
		w.ties.append(next)
	sounds.append("thread")


## A steady stream of fire. What it touches goes on burning.
func _cinder(w: Dictionary, dt: float) -> void:
	var pyre: bool = w.id == "pyre"
	var l := mini(w.lvl, 5)
	var reach: float = (245.0 if pyre else [0, 150, 168, 172, 190, 206][l]) * sqrt(area)
	w.t -= dt
	if w.t > 0.0:
		return
	var way := _sight(reach + 10.0)
	w.on = not is_nan(way)
	if not w.on:
		return
	w.t = TICK
	w.aim = way if manual or not w.has("aim") else rotate_toward(w.aim, way, 0.7)
	w.reach = reach
	w.arc = 0.86 if pyre else 0.62 if l >= 4 else 0.46
	w.k = w.get("k", 0) + 1
	for e: Foe in foes_around(pos, reach):
		if absf(angle_difference((e.pos - pos).angle(), w.aim)) < w.arc * 0.5 + e.r / maxf(20.0, e.pos.distance_to(pos)):
			_ignite(e, (15.0 if pyre else [0, 5, 6, 8, 9, 11][l]) * dmg_mul, w.id)
			hurt_foe(e, (9.5 if pyre else [0, 4.4, 5.4, 6.2, 7.2, 8.8][l]) * dmg_mul, pos, 1.5, w.id, w.k % 3 == 0)
			if ended:
				return
	if pyre and w.k % 5 == 0:
		patches.append({"pos": pos + Vector2.from_angle(w.aim) * reach * 0.75, "r": 44.0 * area, "dot": 9.0 * dmg_mul, "life": 1.8 * duration, "tick": 0.2, "source": w.id})
	if w.k % 4 == 0:
		sounds.append("flame")


## Burning: so much a second for three seconds. The hotter fire counts, they do not add up.
func _ignite(e: Foe, dps: float, source: String) -> void:
	e.burn_t = 3.0 * duration * (2.0 if artifacts.has("wick") else 1.0)
	if dps >= e.burn:
		e.burn = dps
		e.burn_by = source


## A gun on three legs that stays where it is put.
func _outpost(w: Dictionary, dt: float) -> void:
	var fort: bool = w.id == "bastille"
	var l := mini(w.lvl, 5)
	if not w.has("guns"):
		w.guns = []
	var quick := 1.25 if bonded("garrison") else 1.0
	for g: Dictionary in w.guns:
		g.life -= dt
		g.t -= dt * quick
		if fort:
			for q: Dictionary in foe_shots:
				if q.life > 0.0 and q.pos.distance_to(g.pos) < 58.0:
					q.life = 0.0
					blocked_shots += 1
					_sparks(q.pos, 3, 40.0, 70.0, 0.2, "amber")
		if g.t > 0.0:
			continue
		var e := nearest(g.pos, 390.0, true)
		if e == null:
			continue
		g.t = (0.34 if fort or l >= 4 else 0.44) * cd_mul
		g.a = (e.pos - g.pos).angle()
		g.shot = t
		for i in (3 if fort else 1):
			_shoot("bolt", g.pos, g.a + (i - 1.0 if fort else 0.0) * 0.16, 620.0, 8.0, (21.0 if fort else [0, 15, 19, 20, 24, 29][l]) * dmg_mul, 2, 0.72, w.id, "amber")
		sounds.append("drone")
	w.guns = w.guns.filter(func(g: Dictionary) -> bool: return g.life > 0.0 and g.pos.distance_to(pos) < 900.0)
	w.t -= dt
	if w.t > 0.0 or nearest(pos, 520.0) == null:
		return
	var most: int = (4 if fort else [0, 1, 2, 2, 3, 3][l])
	w.t = (2.0 if fort else 3.0) * cd_mul
	if w.guns.size() >= most:
		var far: Dictionary = w.guns[0]
		for g: Dictionary in w.guns:
			far = g if g.pos.distance_to(pos) > far.pos.distance_to(pos) else far
		if far.pos.distance_to(pos) < 330.0:
			return
		w.guns.erase(far)
	w.guns.append({"pos": world.push_out(pos + Vector2.from_angle(face + 2.2 * w.guns.size()) * 30.0, 14.0), "life": 14.0 * duration, "t": 0.35, "a": face, "shot": -9.0})
	sounds.append("build")


## It listens to every blow you land, then gives a share of them back to the whole room.
func _gong(w: Dictionary, dt: float) -> void:
	w.t -= dt
	if w.t > 0.0:
		return
	var great: bool = w.id == "reckoning"
	var l := mini(w.lvl, 5)
	var r: float = (300.0 if great else [0, 160, 175, 195, 205, 235][l]) * area
	if nearest(pos, r) == null:
		return
	w.t = (2.2 if great else 2.5 if l >= 4 else 3.0) * cd_mul
	var own: float = (80.0 if great else [0, 30, 36, 44, 50, 62][l]) * dmg_mul
	var held: float = w.get("held", 0.0) * (0.12 if great else [0.0, 0.05, 0.05, 0.07, 0.07, 0.09][l])
	w.held = 0.0
	w.rung = t
	_sharing = true  # what it gives back does not count again
	_blast(pos, r, own + minf(held, own * (5.0 if great else 3.0)), 30.0, "amber", w.id)
	_sharing = false
	if ended:
		return
	_ring(pos, r * 0.6, "ice", 0.5)
	if great:
		for q: Dictionary in foe_shots:
			if q.pos.distance_to(pos) < r:
				q.life = 0.0
	sounds.append("gong")


func _hornets(w: Dictionary, dt: float) -> void:
	w.t -= dt
	if w.t > 0.0:
		return
	var lordly: bool = w.id == "swarmlord"
	var l := mini(w.lvl, 5)
	var way := _sight(460.0)
	if is_nan(way):
		return
	w.t = (0.95 if lordly else 1.15 if l >= 3 else 1.4) * cd_mul
	w.aim = way
	var n: int = 9 if lordly else [0, 3, 4, 4, 6, 7][l]
	for i in n:
		_shoot("hornet", pos, way + (i - (n - 1) * 0.5) * 0.34, 350.0, 8.0, (27.0 if lordly else [0, 13, 15, 18, 19, 23][l]) * dmg_mul, 3 if lordly else 1, 2.0, w.id, "amber")
	sounds.append("buzz")


## The ground opens along a line, a step at a time.
func _sunder(w: Dictionary, dt: float) -> void:
	var fault: bool = w.id == "faultline"
	var l := mini(w.lvl, 5)
	if not w.has("cracks"):
		w.cracks = []
	for c: Dictionary in w.cracks.duplicate():
		c.t -= dt
		if c.t > 0.0:
			continue
		c.t = 0.055
		c.left -= 1
		c.pos += Vector2.from_angle(c.a) * 36.0
		c.a += (rng.randf() - 0.5) * 0.22
		if world.in_wall(c.pos):
			c.left = 0
			continue
		var r: float = (52.0 if fault else [0, 36, 40, 42, 46, 52][l]) * area
		fx.append({"type": "crack", "pos": c.pos, "a": c.a, "r": r, "t": 0.0, "life": 0.55})
		for e: Foe in foes_around(c.pos, r):
			if c.hits.has(e):
				continue
			c.hits[e] = true
			var more := 1.5 if bonded("fracture") and e.slow > 0.0 else 1.0
			hurt_foe(e, (92.0 if fault else [0, 42, 50, 60, 66, 84][l]) * more * dmg_mul, c.pos, 14.0, w.id)
			if ended:
				return
		if fault and c.left == 0 and c.get("forks", 1) > 0:
			for s: float in [-0.55, 0.55]:
				w.cracks.append({"pos": c.pos, "a": c.a + s, "left": 6, "t": 0.0, "hits": c.hits.duplicate(), "forks": 0})
	w.cracks = w.cracks.filter(func(c: Dictionary) -> bool: return c.left > 0)
	w.t -= dt
	if w.t > 0.0:
		return
	var way := _sight(430.0)
	if is_nan(way):
		return
	w.t = (1.45 if fault else 1.5 if l >= 3 else 1.85) * cd_mul
	w.aim = way
	var turns: Array = [-0.3, 0.0, 0.3] if fault else ([-0.16, 0.16] if l >= 4 else [0.0])
	for turn: float in turns:
		w.cracks.append({"pos": pos, "a": way + turn, "left": 9 if fault else [0, 8, 9, 10, 10, 12][l], "t": 0.0, "hits": {}})
	sounds.append("quake")


## Somebody who looks like you does what you did a moment ago.
func _mirror(w: Dictionary, dt: float) -> void:
	var hall: bool = w.id == "gallery"
	var l := mini(w.lvl, 5)
	var n := 3 if hall else 2 if l >= 5 else 1
	w.selves = []
	for i in n:
		var back := 9 * (i + 1)
		w.selves.append(_feet[maxi(0, _feet.size() - back)] if not _feet.is_empty() else pos)
	w.t -= dt * (1.25 if bonded("garrison") else 1.0)
	if w.t > 0.0:
		return
	var r: float = (118.0 if hall else [0, 82, 92, 96, 104, 110][l]) * area
	var way := _sight(460.0)
	if is_nan(way):
		return
	w.t = (0.62 if hall else 0.75 if l >= 3 else 0.95) * cd_mul
	w.aim = way
	w.cut = t
	for at: Vector2 in w.selves:
		for e: Foe in foes_around(at, r):
			hurt_foe(e, (44.0 if hall else [0, 25, 30, 33, 36, 43][l]) * dmg_mul, at, 12.0, w.id)
			if ended:
				return
		if hall or l >= 4:
			var goal := nearest(at, 420.0)
			_shoot("crescent", at, way if manual or goal == null else (goal.pos - at).angle(), 440.0, 13.0, (32.0 if hall else 20.0) * dmg_mul, 5, 0.8, w.id, "ice")
	sounds.append("mirror")


## Drawn slowly, loosed all at once, through everything in the way.
func _railbow(w: Dictionary, dt: float) -> void:
	var far: bool = w.id == "horizon"
	var l := mini(w.lvl, 5)
	w.hold = minf(1.0, w.get("hold", 0.0) + dt / ((1.5 if far else 1.7 if l >= 3 else 2.1) * cd_mul))
	w.t = 0.0
	if w.hold < 1.0:
		return
	var way := _sight(760.0)
	if is_nan(way):
		return
	w.hold = 0.0
	w.t = 0.2  # it has struck
	w.aim = way
	var wide: float = (64.0 if far else [0, 20, 22, 26, 30, 36][l]) * area
	var reach := 900.0
	fx.append({"type": "rail", "pos": pos, "a": way, "r": reach, "w": wide, "t": 0.0, "life": 0.35})
	shake = maxf(shake, 3.0)
	for e: Foe in _along(pos, way, reach, wide):
		var d := e.pos.distance_to(pos)
		hurt_foe(e, (230.0 if far else [0, 90, 114, 126, 146, 186][l]) * (1.0 + 0.5 * clampf(d / 500.0, 0.0, 1.0)) * dmg_mul, pos, 30.0, w.id)
		if ended:
			return
	if far:
		for i in range(1, 8):
			patches.append({"pos": pos + Vector2.from_angle(way) * i * 95.0, "r": 46.0 * area, "dot": 15.0 * dmg_mul, "life": 1.6 * duration, "tick": 0.1, "source": w.id})
	sounds.append("rail")


## Roots that hold one foe and, when it falls, look for the next.
func _briar(w: Dictionary, dt: float) -> void:
	var wood: bool = w.id == "wildwood"
	var l := mini(w.lvl, 5)
	if not w.has("vines"):
		w.vines = []
	var most: int = 14 if wood else [0, 2, 3, 5, 6, 8][l]
	for v: Dictionary in w.vines.duplicate():
		var e: Foe = v.foe
		if e.hp <= 0.0 or v.left <= 0.0:
			v.gone = true
			var room: int = 2 if wood or l >= 3 else 1
			for o: Foe in foes_around(e.pos, 150.0 * area):
				if room > 0 and v.hops > 0 and w.vines.size() < most and _root(w, o, e.pos, v.hops - 1):
					room -= 1
			continue
		v.left -= dt
		v.t -= dt
		if e != boss:
			e.slow = maxf(e.slow, 0.25)
			if e.speed > 0.0 and e.elite == "" and e.ai != "lord":
				e.pos = v.at.lerp(e.pos, 0.4) if e.pos.distance_to(v.at) > 14.0 else e.pos
		if v.t <= 0.0:
			v.t = 0.4
			hurt_foe(e, (34.0 if wood else [0, 15, 18, 21, 24, 29][l]) * dmg_mul, e.pos, 0.0, w.id, false)
			if ended:
				return
	w.vines = w.vines.filter(func(v: Dictionary) -> bool: return not v.has("gone"))
	w.t -= dt
	if w.t > 0.0:
		return
	var way := _sight(400.0)
	if is_nan(way):
		return
	w.t = (1.3 if wood else 1.7) * cd_mul
	w.aim = way
	var first := _ahead(way, 400.0) if manual else nearest(pos, 400.0)
	if first != null and w.vines.size() < most and _root(w, first, pos, 3):
		sounds.append("vine")


func _root(w: Dictionary, e: Foe, from: Vector2, hops: int) -> bool:
	if e.ai == "none" or e.hp <= 0.0 or w.vines.any(func(v: Dictionary) -> bool: return v.foe == e):
		return false
	w.vines.append({"foe": e, "at": e.pos, "from": from, "left": (3.2 if w.id == "wildwood" else 2.4) * duration * (2.0 if artifacts.has("wick") else 1.0), "t": 0.0, "hops": hops, "born": t})
	return true


## Two dice. What they show is what falls; a pair falls much harder.
func _dice(w: Dictionary, dt: float) -> void:
	w.t -= dt
	if w.t > 0.0 or (manual and not trigger):
		return
	var pot: bool = w.id == "jackpot"
	var l := mini(w.lvl, 5)
	var at := _spot(400.0) if manual else _thickest(400.0, 80.0)
	if at == Vector2.INF:
		return
	w.t = (1.0 if pot else 1.1 if l >= 3 else 1.35) * cd_mul
	w.aim = (at - pos).angle()
	var faces := []
	for i in (3 if pot else 2):
		faces.append(rng.randi_range(2 if l >= 4 or pot else 1, 6))
	var sum: int = faces.reduce(func(a: int, b: int) -> int: return a + b, 0)
	var pair: bool = faces[0] == faces[1] or (pot and (faces[2] in [faces[0], faces[1]]))
	var three: bool = pot and faces[0] == faces[1] and faces[1] == faces[2]
	var r: float = (72.0 + 5.0 * sum) * (1.6 if pair else 1.0) * area
	fx.append({"type": "dice", "pos": at, "faces": faces, "pair": pair, "t": 0.0, "life": 0.8})
	_blast(at, r, sum * (8.5 if pot else [0, 3.6, 4.8, 6.0, 6.8, 8.8][l]) * (2.2 if pair else 1.0) * dmg_mul, 22.0, "amber" if pair else "ice", w.id)
	if ended:
		return
	if three:  # the house pays
		gems.append({"pos": at, "v": 0, "heal": 0.0, "fly": 0.0, "loot": true, "power": ["magnet", "bomb", "freeze", "overdrive", "heal"][rng.randi() % 5]})
	if pair and bonded("longshot"):
		for o: Dictionary in weapons:
			if o.id in ["railbow", "horizon"]:
				o.hold = 1.0
	sounds.append("dice")


## A slow star that grinds whatever it rolls over and throws sparks at the rest.
func _storm_orb(w: Dictionary, dt: float) -> void:
	var storm: bool = w.id == "maelstrom"
	var l := mini(w.lvl, 5)
	if not w.has("orbs"):
		w.orbs = []
	var r: float = (54.0 if storm else [0, 28, 32, 34, 38, 44][l]) * area
	for o: Dictionary in w.orbs:
		o.life -= dt
		o.t -= dt
		if manual and o.life > 0.4:  # it leans toward where the player points
			o.a = rotate_toward(o.a, (aim_at - o.pos).angle(), 1.3 * dt)
		var next: Vector2 = o.pos + Vector2.from_angle(o.a) * (80.0 if storm else 105.0) * dt
		if world.in_wall(next):
			o.a += PI * 0.5
		else:
			o.pos = next
		if storm:
			for e: Foe in foes_around(o.pos, 190.0 * area):
				if e != boss and e.speed > 0.0:
					e.pos = e.pos.move_toward(o.pos, 95.0 * dt)
		if o.t > 0.0:
			continue
		o.t = 0.25
		var near := foes_around(o.pos, 165.0 * area)
		var arcs: int = 3 if storm else 1 if l < 4 else 2
		for e: Foe in near:
			var under := e.pos.distance_to(o.pos) < r + e.r
			if not under and (arcs <= 0 or e.ai == "none"):
				continue
			if not under:
				arcs -= 1
				fx.append({"type": "zap", "line": PackedVector2Array([o.pos, e.pos]), "t": 0.0, "life": 0.12})
			hurt_foe(e, (25.0 if storm else [0, 11, 13, 14, 16, 20][l]) * dmg_mul, o.pos, 0.0, w.id, false)
			if ended:
				return
	w.orbs = w.orbs.filter(func(o: Dictionary) -> bool: return o.life > 0.0)
	w.t -= dt
	if w.t > 0.0:
		return
	var way := _sight(480.0)
	if is_nan(way):
		return
	w.t = (2.6 if storm else 2.7) * cd_mul
	w.aim = way
	for i in (2 if storm or l >= 3 else 1):
		w.orbs.append({"pos": pos, "a": way + (i * 0.7 - 0.35 if storm or l >= 3 else 0.0), "life": (4.6 if storm else 3.8) * duration, "t": 0.1})
	sounds.append("orb")


## A blade that goes out, stands there turning, and takes whoever is nearly gone.
func _scythe(w: Dictionary, dt: float) -> void:
	var reap: bool = w.id == "harvester"
	var l := mini(w.lvl, 5)
	if not w.has("blades"):
		w.blades = []
	var r: float = (92.0 if reap else [0, 56, 62, 66, 74, 80][l]) * area
	var share := (0.24 if reap else 0.12) + (0.13 if bonded("reaping") else 0.0)
	for b: Dictionary in w.blades:
		b.life -= dt
		b.t -= dt
		b.pos = b.pos.move_toward(b.to if b.life > 0.0 else pos, 620.0 * dt)
		if b.t > 0.0:
			continue
		b.t = 0.24
		for e: Foe in foes_around(b.pos, r):
			var weak: bool = e != boss and e.elite == "" and not brood.foes[e.kind].get("heavy", false) and e.ai != "lord" and e.hp < e.max_hp * share
			hurt_foe(e, e.hp + 1.0 if weak else (31.0 if reap else [0, 11, 14, 18, 20, 25][l]) * dmg_mul, b.pos, 3.0, w.id, false)
			if ended:
				return
			if weak:
				_sparks(e.pos, 5, 60.0, 80.0, 0.35, "void")
				if reap:
					hp = minf(max_hp, hp + 0.35 * mending())
	w.blades = w.blades.filter(func(b: Dictionary) -> bool: return b.life > 0.0 or b.pos.distance_to(pos) > 24.0)
	w.t -= dt
	if w.t > 0.0 or (manual and not trigger):
		return
	var at := _spot(340.0) if manual else _thickest(340.0, r)
	if at == Vector2.INF:
		return
	w.t = (1.9 if reap else 2.0 if l >= 3 else 2.4) * cd_mul
	w.aim = (at - pos).angle()
	for i in (2 if reap or l >= 5 else 1):
		w.blades.append({"pos": pos, "to": at + (Vector2.from_angle(w.aim + PI * 0.5) * r * 1.2 if i else Vector2.ZERO), "life": 1.7 * duration, "t": 0.1})
	sounds.append("scythe")


# ---- disciplines, bonds and artifacts ----------------------------------------------------------------------------------
func mending() -> float:
	return (1.0 + 0.2 * _rank("bounty") + 0.12 * perks.get("balm", 0)) * (2.0 if artifacts.has("salve") else 1.0)


func _haste_more() -> float:
	return (1.3 if spur_t > 0.0 else 1.0)


func _shoot(kind: String, at: Vector2, a: float, v: float, r: float, dmg: float, pierce: int, life: float, source: String, tint: String, slow: float = 0.0) -> void:
	super(kind, at, a, v, r, dmg, pierce, life, source, tint, slow)
	if artifacts.has("lens") and kind != "chakram" and kind != "rebound":
		_split += 1
		if _split % 3 == 0:
			super(kind, at, a + (0.24 if _split % 2 else -0.24), v, r, dmg * 0.6, pierce, life, source, tint, slow)


func _worked(e: Foe, dmg: float, source: String) -> float:
	dmg = super(e, dmg, source)
	if source == "hazard":
		return dmg
	var d := e.pos.distance_to(pos)
	if _rank("closeness") > 0 and d < 120.0 + e.r:
		dmg *= 1.0 + 0.08 * _rank("closeness")
	if _rank("farsight") > 0:
		dmg *= 1.0 + 0.09 * _rank("farsight") * clampf((d - 120.0) / 230.0, 0.0, 1.0)
	if _rank("quickdraw") > 0 and e.hp > e.max_hp * 0.9:
		dmg *= 1.0 + 0.16 * _rank("quickdraw")
	if _rank("kinship") > 0 and source in ALIVE:
		dmg *= 1.0 + 0.14 * _rank("kinship")
	if _rank("wrath") > 0 and source == "ultimate":
		dmg *= 1.0 + 0.15 * _rank("wrath")
	if not feast.is_empty():
		dmg *= 1.0 + minf(0.012 * feast.size(), 0.06 * _rank("gluttony"))
	if artifacts.has("tooth") and (e == boss or e.ai == "lord"):
		dmg *= 1.25
	if artifacts.has("candle") and not weapons.is_empty() and weapons[0].id == source:
		dmg *= 1.4
	if artifacts.has("ring"):
		dmg *= 1.0 + 0.04 * artifacts.size()
	if artifacts.has("drum") and _near_n > 0:
		dmg *= 1.0 + 0.02 * mini(10, _near_n)
	if bonded("nectar") and source in ["hornets", "swarmlord"] and e.slow > 0.0:
		dmg *= 1.4
	return dmg


var _near_n := 0


## After a blow has landed.
func _struck(e: Foe, dmg: float, source: String) -> void:
	if _sharing or source == "hazard":
		return
	for w: Dictionary in weapons:
		if w.id in ["gong", "reckoning"] and source != w.id:
			w.held = w.get("held", 0.0) + dmg * (2.0 if bonded("overtone") and source in ["orb", "maelstrom"] else 1.0)
		elif w.id in ["tether", "webwork"] and w.get("ties", []).has(e):
			_sharing = true
			for o: Foe in w.ties.duplicate():
				if o != e and o.hp > 0.0 and not ended:
					hurt_foe(o, dmg * (0.5 if w.id == "webwork" else 0.22 + 0.03 * mini(w.lvl, 5)), o.pos, 0.0, w.id, false)
			_sharing = false
	if ended or e.hp <= 0.0 or source == "burning":
		return
	if _rank("frostbite") > 0 and rng.randf() < 0.03 + 0.03 * _rank("frostbite"):
		e.slow = maxf(e.slow, 1.4 * duration)
		_sparks(e.pos, 2, 30.0, 50.0, 0.3, "ice")
	if _rank("kindling") > 0 and rng.randf() < 0.04 + 0.03 * _rank("kindling"):
		_ignite(e, (4.0 + 4.0 * _rank("kindling")) * dmg_mul, "burning")


## What is left of a blow aimed at the hero.
func _guarded(taken: float) -> float:
	taken *= 1.0 - 0.06 * _rank("stoneheart")
	if _rank("vigil") > 0 and still_t > 0.6:
		taken *= 1.0 - 0.08 * _rank("vigil")
	if artifacts.has("hermit") and still_t > 0.6:
		taken *= 0.5
	if artifacts.has("thimble"):
		taken = maxf(1.0, taken - 4.0)
	if artifacts.has("mask") and spared < 3:
		spared += 1
		say("Paper Mask", "%d of 3 blows taken" % spared)
		return 0.0
	return taken


func _struck_back() -> void:
	super()
	if _rank("secondwind") > 0 and _wind_in <= 0.0:
		_wind_in = [0.0, 12.0, 10.0, 8.0, 6.5, 5.0][_rank("secondwind")]
		wind_t = 1.8
		dashes = maxi(dashes, 1)
		_sparks(pos, 6, 60.0, 80.0, 0.4, "ice")


func _fallen(e: Foe) -> void:
	super(e)
	if _rank("gluttony") > 0 and e.ai != "none":
		feast.append(t)


func _arsenal_step(dt: float) -> void:
	super(dt)
	if ended:
		return
	still_t = 0.0 if moving else still_t + dt
	wind_t = maxf(0.0, wind_t - dt)
	spur_t = maxf(0.0, spur_t - dt)
	_wind_in = maxf(0.0, _wind_in - dt)
	if _rank("vigil") > 0 and still_t > 0.6:
		hp = minf(max_hp, hp + 0.6 * _rank("vigil") * mending() * idle_mend() * dt)
	if artifacts.has("chalice") and hp < max_hp * 0.35:
		hp = minf(max_hp, hp + 2.0 * mending() * idle_mend() * dt)
	if artifacts.has("feather"):
		mired = 0.0
		inked = 0.0
		jammed = 0.0
		chill = 0.0
	while not feast.is_empty() and t - feast[0] > 5.0:
		feast.pop_front()
	_near_n = foes_around(pos, 170.0).size() if artifacts.has("drum") else 0
	_feet_in -= dt
	if _feet_in <= 0.0:
		_feet_in = 0.1
		_feet.append(pos)
		if _feet.size() > 40:
			_feet.pop_front()
	_bramble_in -= dt
	if _rank("thorns") > 0 and _bramble_in <= 0.0:
		_bramble_in = 0.5
		for e: Foe in foes_around(pos, 34.0):
			hurt_foe(e, 14.0 * _rank("thorns") * might() * 0.5, pos, 30.0, "thorns")
			if ended:
				return
	for e: Foe in enemies.duplicate():
		if e.burn_t <= 0.0 or e.hp <= 0.0:
			continue
		var was := e.burn_t
		e.burn_t -= dt
		if int(was * 2.0) != int(e.burn_t * 2.0):
			hurt_foe(e, e.burn * 0.5, e.pos, 0.0, e.burn_by, false)
			if ended:
				return
		if e.burn_t <= 0.0:
			e.burn = 0.0


## What a level begins with, for those who carry something that says so.
func _forge_enter() -> void:
	spared = 0
	_feet.clear()
	feast.clear()
	still_t = 0.0
	wind_t = 0.0
	spur_t = 0.0
	if artifacts.has("oath"):
		reso = 100.0


## A chest, opened once or, every third time with the key, twice.
func chest_worth() -> int:
	_chests += 1
	return 2 if artifacts.has("key") and _chests % 3 == 0 else 1
