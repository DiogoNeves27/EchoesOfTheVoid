class_name SimFar
extends SimWild
## The attacks of the far arm. Its tyrants and its minibosses draw on the same figures, each in its own way.
## Every one is on the ground before it strikes, and leaves a way out on foot.

var gale := {}  # {dir, left, force}: a wind over the whole field
var _queue: Array = []  # [seconds from now, what, where]: the later beats of an attack
var _of_lord := false  # whose marks these are: a miniboss takes its own with it when it falls


func _lay(h: Dictionary) -> void:
	if _of_lord:
		h.mini = true
	_hazard(h)


func _dab(at: Vector2, r: float, warn: float, dmg := 14.0, pool := "") -> void:
	_lay({"type": "circle", "pos": at, "r": r, "warn": warn, "dmg": dmg, "foe_dmg": 30.0, "pool": pool})


## A strip through a point, both ways.
func _across(at: Vector2, a: float, half: float, w: float, warn: float, dmg := 14.0) -> void:
	_lay({"type": "line", "pos": at - Vector2.from_angle(a) * half, "a": a, "len": half * 2.0, "w": w, "warn": warn, "dmg": dmg})


func _wedge(at: Vector2, a: float, arc: float, r: float, warn: float, dmg := 14.0) -> void:
	_lay({"type": "cone", "pos": at, "a": a, "arc": arc, "r": r, "warn": warn, "dmg": dmg})


func _hoop(at: Vector2, from: float, to: float, warn: float, dur: float, gap: float, gap_w: float) -> void:
	_lay({"type": "ring", "pos": at, "r0": from, "r1": to, "thick": 26.0, "warn": warn, "dur": dur, "dmg": 13.0, "gap": gap, "gap_w": gap_w})


func _gale_step(dt: float) -> void:
	if gale.is_empty():
		return
	gale.left -= dt
	if gale.left <= 0.0:
		gale = {}
	elif gale.left < gale.lasts and dash_t <= 0.0:
		pos = world.push_out(pos + gale.dir * gale.force * dt, 12.0)


## Marks that move once they are live: they come off walls, or lean after the hero.
func _glide(h: Dictionary, dt: float) -> void:
	if h.has("home"):
		h.vel = h.vel.lerp((pos - h.pos).normalized() * h.home, minf(1.0, 1.6 * dt))
	elif world.in_wall(h.pos + h.vel * 0.1):
		h.vel = h.vel.rotated(PI * 0.5 + rng.randf() * PI)
	h.pos += h.vel * dt


# ---- the figures -----------------------------------------------------------------------------------------------------
## Lays one out and gives back how long it takes, or a negative number if there is no such figure here.
## from: who strikes. toward: the way to the hero. w: how long warnings are, against the usual. m: what this one changes.
func _figure(what: String, from: Vector2, toward: float, w: float, m: Dictionary = {}) -> float:
	var f := Vector2.from_angle(toward)
	var turn := 1.0 if rng.randf() < 0.5 else -1.0
	match what:
		# ---- wind
		"gale":  # it blows across the hero's way while feathers come down it
			var side := f if m.get("away", true) else f.rotated(turn * PI * 0.5)
			var lasts: float = m.get("secs", 2.2)
			gale = {"dir": side, "left": lasts + 0.8 * w, "lasts": lasts, "force": m.get("force", 95.0)}
			for i in m.get("n", 5):
				_across(pos + side.orthogonal() * (i - (m.get("n", 5) - 1) * 0.5) * 128.0 + side.orthogonal() * rng.randf_range(-24.0, 24.0), side.angle(), 520.0, 40.0, (1.3 + 0.24 * (i * 2 % int(m.get("n", 5)))) * w, 12.0)
			return lasts + 0.6
		"stampede":  # lanes: most of them are run through
			var lanes: int = m.get("n", 6)
			var free := rng.randi_range(1, lanes - 2)
			var side := f.orthogonal()
			for turn_ in m.get("times", 1):
				for i in lanes:
					if i != free:
						_across(pos + side * (i - (lanes - 1) * 0.5) * 94.0, toward, 620.0, 88.0, (1.1 + absf(i - free) * 0.09 + turn_ * 1.05) * w, 15.0)
				free = clampi(free + (2 if free < lanes / 2 else -2), 0, lanes - 1)
			return (0.9 + 1.05 * m.get("times", 1)) * w
		"antlers":  # a stroke that branches, and branches again
			for s: float in [-1.0, 1.0]:
				var a: float = toward + s * 0.3
				var at := from
				for i in 3:
					_lay({"type": "line", "pos": at, "a": a, "len": 190.0, "w": 38.0, "warn": (0.85 + i * 0.22) * w, "dmg": 14.0})
					at += Vector2.from_angle(a) * 180.0
					_lay({"type": "line", "pos": at, "a": a + s * 0.85, "len": 210.0, "w": 28.0, "warn": (1.05 + i * 0.22) * w, "dmg": 12.0})
					a -= s * 0.2
			return 1.6 * w
		"whirls":  # columns of wind that wander
			for i in m.get("n", 3 + boss_phase):
				var a: float = toward + (i + 0.5) * TAU / m.get("n", 3 + boss_phase)
				_lay({"type": "circle", "pos": from + Vector2.from_angle(a) * 120.0, "r": 40.0, "warn": 0.9 * w, "dur": 5.0, "dmg": 12.0, "vel": Vector2.from_angle(a) * 150.0, "home": 105.0 + 10.0 * i, "look": "whirl"})
			return 2.4
		"crosswind":
			_figure("gale", from, toward + turn * PI * 0.5, w, {"n": 0, "secs": 3.0, "force": 80.0})
			for i in 9:
				_dab(pos + f.orthogonal() * (i - 4) * 105.0 + f * (90.0 if i % 2 else -90.0), 62.0, (1.2 + (i % 3) * 0.5) * w)
			return 2.8
		# ---- wax
		"comb":  # the floor in cells: first some, then the rest
			var size: float = m.get("size", 78.0)
			for q in range(-3, 4):
				for r in range(maxi(-3, -q - 3), mini(3, -q + 3) + 1):
					var wave := posmod(q - r, 3)
					if wave < 2 or m.get("full", false):
						_lay({"type": "circle", "pos": pos + Vector2(sqrt(3.0) * (q + r * 0.5), 1.5 * r) * size * 0.62, "r": size * 0.52, "warn": (1.0 + wave * 0.85) * w, "dmg": 13.0, "look": "cell"})
			return (1.7 if not m.get("full", false) else 2.6) * w
		"stings":  # lances thrown from round the hero, one breath apart
			var n: int = m.get("n", 5 + boss_phase)
			for i in n:
				var a: float = toward + turn * i * 2.4
				_across(pos + vel * 0.12 * i, a, 430.0, 26.0, (0.85 + i * 0.27) * w, 13.0)
			return (0.7 + n * 0.27) * w
		"honeyfall":
			for i in m.get("n", 6):
				_dab(pos + Vector2.from_angle(rng.randf() * TAU) * (0.0 if i == 0 else rng.randf_range(90.0, 270.0)), 74.0, (1.0 + i * 0.14) * w, 12.0, "honey")
			return 1.5 * w
		"broodcall":
			var kind: String = m.get("kind", "egg" if brood.foes.has("egg") else brood.waves[0][0])
			for i in m.get("n", 4):
				_lay({"type": "circle", "pos": world.push_out(from + Vector2.from_angle(toward + PI * 0.5 + i * TAU / m.get("n", 4)) * 130.0, 16.0), "r": 26.0, "warn": 0.9 * w, "spawn": kind})
			_dab(pos, 70.0, 1.0 * w, 12.0)
			return 0.6
		"hexclose":  # walls that close in, each with a door in another place
			var a: float = toward
			for i in m.get("n", 3):
				a += turn * rng.randf_range(0.7, 1.3)
				_hoop(pos, 430.0, 4.0, (0.9 + i * 0.85) * w, 1.7, a, 1.05)
			return (0.9 + m.get("n", 3) * 0.85) * w + 0.9
		# ---- lightning
		"chords":  # three lines at a time, turned with each beat
			var n: int = m.get("n", 2 + boss_phase)
			var a: float = toward
			for i in n:
				for k in [-1, 0, 1]:
					_across(pos + Vector2.from_angle(a + PI * 0.5) * k * 118.0, a, 560.0, 30.0, (1.0 + i * 0.62) * w)
				a += PI / 3.0 * turn
			return (0.8 + n * 0.62) * w
		"rods":  # they strike in the order they came down
			var n: int = m.get("n", 6)
			for i in n:
				var at: Vector2 = pos + Vector2.from_angle(toward + i * 2.4 * turn) * (40.0 + 34.0 * i)
				_lay({"type": "circle", "pos": at, "r": 88.0, "warn": (1.0 + i * 0.3) * w, "dmg": 14.0, "foe_dmg": 30.0, "bolt": true})
			return (0.9 + n * 0.3) * w
		"downbeat":
			_dab(from, 135.0, 0.8 * w, 17.0)
			for i in m.get("n", 2):
				_hoop(from, 60.0, 620.0, (0.8 + i * 0.6) * w, 2.2, toward + turn * (0.5 + i * 0.9), 1.15)
			return (1.2 + 0.6 * m.get("n", 2)) * w
		"scherzo":  # the floor as a board: dark squares, then light
			var beats: int = m.get("n", 3)
			var at := pos.snapped(Vector2(110, 110))
			for i in beats:
				for x in range(-3, 4):
					for y in range(-2, 3):
						if posmod(x + y + i, 2) == 0:
							_lay({"type": "circle", "pos": at + Vector2(x, y) * 110.0, "r": 53.0, "warn": (1.15 + i * 0.85) * w, "dmg": 12.0, "look": "square"})
			return (0.8 + beats * 0.85) * w
		"finale":
			for i in 4:
				_lay({"type": "beam", "pos": from, "a": toward + PI / 4.0 + i * TAU / 4.0, "len": 640.0, "w": 34.0, "spin": 0.5 * turn, "warn": 1.1 * w, "dur": 3.4, "dmg": 13.0, "owner": boss if boss != null else null})
			for i in 5:
				_queue.append([(1.4 + i * 0.6) * w, "bolt", 0.0])
			return 1.1 * w + 3.2
		# ---- bone
		"ribcage":  # pairs of ribs shut toward the spine, from the far end up
			var n: int = m.get("n", 7)
			var spine: float = rng.randf_range(70.0, 105.0) * turn
			for i in n:
				var at := pos + f * (i - (n - 1) * 0.5) * 96.0
				var gap := spine + sin(i * 0.9) * 40.0
				for s: float in [-1.0, 1.0]:
					var inner := at + f.orthogonal() * (gap + s * 54.0)
					_lay({"type": "line", "pos": inner + f.orthogonal() * s * 400.0, "a": (f.orthogonal() * -s).angle(), "len": 400.0, "w": 66.0, "warn": (1.05 + i * 0.13) * w, "dmg": 15.0, "look": "bone"})
			return (0.9 + n * 0.13) * w
		"spears":  # they come up in files, toward the hero and past
			for k in m.get("files", 3):
				var a: float = toward + (k - (m.get("files", 3) - 1) * 0.5) * 0.42
				for i in 8:
					_lay({"type": "circle", "pos": from + Vector2.from_angle(a) * (90.0 + i * 66.0), "r": 34.0, "warn": (0.8 + i * 0.09) * w, "dmg": 14.0, "foe_dmg": 30.0, "look": "bone"})
			return 1.3 * w
		"heartbeat":
			for i in m.get("n", 1 + boss_phase):
				_hoop(from, 40.0, 560.0, (1.0 + i * 0.9) * w, 1.6, toward + rng.randf_range(-1.0, 1.0), 1.4)
			_dab(from, 118.0, 0.9 * w, 16.0)
			return (1.2 + m.get("n", 1 + boss_phase) * 0.9) * w
		"raise":
			var up := 0
			for q: Array in fallen.duplicate():
				if up < 4 and brood.foes.has(q[0]) and q[1].distance_to(pos) > 90.0 and enemies.size() < Data.TUNE.enemy_cap:
					fallen.erase(q)
					_lay({"type": "circle", "pos": world.push_out(q[1], 14.0), "r": 24.0, "warn": 1.0 * w, "spawn": q[0]})
					up += 1
			return _figure("spears", from, toward, w) if up < 2 else 0.7
		"marrowrain":
			for i in 9:
				_dab(pos + Vector2.from_angle(i * 2.4) * (30.0 + i * 32.0), 58.0, (0.9 + i * 0.16) * w, 13.0, "spore" if i % 3 == 0 else "")
			return 2.2 * w
		# ---- clockwork
		"hands":  # a long hand and a short one, not at the same speed
			var who: Foe = boss if boss != null else null
			_lay({"type": "beam", "pos": from, "a": toward + 1.6 * turn, "len": 620.0, "w": 30.0, "spin": -0.85 * turn, "warn": 1.0 * w, "dur": 3.6, "dmg": 13.0, "owner": who})
			_lay({"type": "beam", "pos": from, "a": toward - 2.2 * turn, "len": 330.0, "w": 50.0, "spin": 0.42 * turn, "warn": 1.0 * w, "dur": 3.6, "dmg": 15.0, "owner": who})
			return 1.0 * w + 3.4
		"hours":  # twelve strokes round the dial, starting beside the hero
			var n: int = m.get("n", 11)
			for i in n:
				_wedge(from, toward + turn * (i + 1.0 - n * 0.25) * TAU / 12.0, TAU / 12.0, 520.0, (0.95 + i * 0.17) * w)
			return (0.7 + n * 0.17) * w
		"gears":
			for i in m.get("n", 2 + boss_phase):
				var a: float = toward + (i - int(m.get("n", 2 + boss_phase)) / 2) * 0.7
				_lay({"type": "circle", "pos": from + Vector2.from_angle(a) * 70.0, "r": 38.0, "warn": 0.8 * w, "dur": 4.6, "dmg": 14.0, "vel": Vector2.from_angle(a) * 285.0, "look": "gear"})
			return 1.8
		"rewind":  # the hero's own steps, last one first
			var n := mini(9, trail.size() / 4)
			for i in n:
				_dab(trail[trail.size() - 1 - i * 4], 54.0, (0.9 + i * 0.17) * w)
			return (0.8 + n * 0.17) * w
		"midnight":  # every hour at once but one
			var safe := rng.randi_range(2, 4) * int(turn)
			for i in 12:
				if posmod(i - safe, 12) > 0:
					_wedge(from, toward + i * TAU / 12.0, TAU / 12.0, 640.0, 1.75 * w, 19.0)
			return 2.0 * w
		# ---- ink
		"strike":  # lines struck through where the hero is, one way and then the other
			var n: int = m.get("n", 3 + boss_phase)
			for i in n:
				_across(pos + vel * 0.2 * i + Vector2(0, (i % 3 - 1) * 105.0).rotated(PI * 0.5 * (i % 2)), PI * 0.5 * (i % 2), 560.0, 62.0, (0.95 + i * 0.3) * w, 15.0)
			return (0.8 + n * 0.3) * w
		"blots":
			for i in m.get("n", 5):
				_dab(pos + vel * 0.4 + Vector2.from_angle(toward + i * 2.4) * i * 62.0, 82.0 - i * 5.0, (1.0 + i * 0.13) * w, 13.0, "ink")
			return 1.5 * w
		"pages":  # sheets of them blown in from one side, with a hole in each
			for i in m.get("n", 3):
				_queue.append([(0.7 + i * 0.7) * w, "page", toward + turn * PI * 0.5 * float(i % 2)])
			return (0.6 + 0.7 * m.get("n", 3)) * w
		"sentence":  # written out line by line; the full stop is the worst of it
			var rows: int = m.get("rows", 3)
			for row in rows:
				for i in 9:
					if (i * 7 + row * 3) % 5 != 2:
						_dab(pos + Vector2((i - 4) * 84.0, (row - (rows - 1) * 0.5) * 118.0), 41.0, (0.9 + (row * 9 + i) * 0.075) * w, 12.0)
			_dab(pos + Vector2(4.6 * 84.0, (rows - 1) * 59.0), 88.0, (1.1 + rows * 0.68) * w, 17.0)
			return (0.9 + rows * 0.68) * w
		"erase":  # everything round it but the margin
			_lay({"type": "circle", "pos": from, "r": 335.0, "warn": 2.3 * w, "dmg": 21.0, "look": "void"})
			for i in 6:
				_queue.append([(2.4 + i * 0.12) * w, "stub", i * TAU / 6.0])
			return 2.5 * w
		# ---- glass
		"refract":  # one ray in, three out
			var at := from + f * minf(260.0, from.distance_to(pos) * 0.7)
			_lay({"type": "line", "pos": from, "a": toward, "len": from.distance_to(at), "w": 30.0, "warn": 0.8 * w, "dmg": 13.0, "look": "ray"})
			for i in m.get("n", 4):
				var a: float = toward + (i - (m.get("n", 4) - 1) * 0.5) * 0.42
				_lay({"type": "line", "pos": at, "a": a, "len": 520.0, "w": 26.0, "warn": (1.05 + 0.1 * i) * w, "dmg": 14.0, "look": "ray"})
			return 1.3 * w
		"mosaic":  # half the panes, then the other half
			var n: int = m.get("n", 10)
			for turn_ in m.get("times", 2):
				for i in n / 2:
					_wedge(from, toward + (i * 2 + turn_ % 2) * TAU / n, TAU / n, 560.0, (1.05 + turn_ * 0.9) * w)
			return (0.6 + 0.9 * m.get("times", 2)) * w
		"shards":
			for i in m.get("n", 3):
				_queue.append([(0.6 + i * 0.5) * w, "shards", 0.0])
			return (0.5 + 0.5 * m.get("n", 3)) * w
		"images":  # it stands in four places, and all of them strike
			for i in 4:
				var at := pos + Vector2.from_angle(toward + PI + (i + 0.5) * PI * 0.5) * 300.0
				_sparks(at, 12, 40.0, 90.0, 0.4, "cyan")
				_lay({"type": "line", "pos": at, "a": (pos - at).angle() + 0.13 * turn, "len": 620.0, "w": 34.0, "warn": (1.0 + i * 0.34) * w, "dmg": 14.0, "look": "ray"})
			return 2.2 * w
		"rosace":  # one petal of eight stays dark, and it moves one on
			var dark := rng.randi() % 8
			for turn_ in 3:
				for i in 8:
					if i != posmod(dark + turn_ * int(turn), 8):
						_wedge(from, toward + i * TAU / 8.0, TAU / 8.0, 580.0, (1.5 + turn_ * 0.95) * w, 15.0)
			return 3.4 * w
		# ---- the dark
		"totality", "nightfall":  # only what is lit is safe
			for turn_ in 2 if what == "nightfall" else 1:
				var lit := []
				for i in m.get("n", 3):
					var at := pos
					for attempt in 20:
						at = pos + Vector2.from_angle(toward + PI * 0.5 + i * TAU / m.get("n", 3) + rng.randf() * 1.2) * rng.randf_range(120.0, 235.0)
						if world.reachable(at) and not world.blocked(at, 20.0):
							break
					lit.append(world.landing(at))
				_lay({"type": "dark", "pos": pos, "r": 760.0, "safe": lit, "safe_r": 78.0, "warn": (2.0 + turn_ * 1.9) * w, "dmg": 20.0})
			return 2.2 * w if what == "totality" else 4.2 * w
		"crescents":
			for i in m.get("n", 2 + boss_phase):
				_queue.append([(0.6 + i * 0.55) * w, "crescent", 1.0 if i % 2 else -1.0])
			return (0.6 + 0.55 * m.get("n", 2 + boss_phase)) * w
		"umbra":  # its shadow comes after the hero by itself
			for i in m.get("n", 1 + int(boss_phase == 3)):
				_lay({"type": "circle", "pos": from + f.orthogonal() * (90.0 if i else -90.0), "r": 66.0, "warn": 1.0 * w, "dur": 3.8, "dmg": 14.0, "vel": f * 60.0, "home": 100.0, "look": "shadow"})
			return 1.8
		"corona":
			var a: float = toward
			for i in m.get("n", 4):
				a += turn * 0.75
				_hoop(from, 50.0, 640.0, (0.9 + i * 0.5) * w, 2.3, a, 1.15)
			return (1.0 + 0.5 * m.get("n", 4)) * w
	return -1.0


## The later beats of a figure.
func _far_beat(b: Foe, what: String, a: float) -> void:
	var toward := (pos - b.pos).angle()
	match what:
		"bolt":
			_lay({"type": "circle", "pos": pos + vel * 0.2, "r": 64.0, "warn": 0.9 * Data.TUNE.warn_scale, "dmg": 13.0, "bolt": true})
		"page":
			var f := Vector2.from_angle(a)
			var hole := rng.randi_range(2, 8)
			for i in 11:
				if absi(i - hole) > 1:
					_foe_shot(pos - f * 430.0 + f.orthogonal() * (i - 5) * 62.0, a, 185.0, 9.0, true)
					foe_shots[-1].page = true
		"stub":
			for i in 3:
				_foe_shot(b.pos, a + i * 0.12, 210.0, 9.0, true)
		"shards":
			for i in 9:
				_foe_shot(b.pos, toward + (i - 4) * 0.22, 150.0 + 22.0 * (i % 3), 9.0, true)
			b.strike = 0.25
		"crescent":
			for i in 8:
				_foe_shot(b.pos, toward + a * (0.25 + i * 0.13), 200.0 - i * 7.0, 9.0, true)
				foe_shots[-1].curl = -a * 0.75
			b.strike = 0.25
