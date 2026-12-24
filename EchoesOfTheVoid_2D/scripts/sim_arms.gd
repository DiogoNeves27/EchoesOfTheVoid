class_name SimArms
extends SimCore
## Every weapon.

# ---- weapons ---------------------------------------------------------------------------------------------------------
func arc_stats(l: int) -> Dictionary:
	l = mini(l, 5)  # what comes after is in _temper
	return {"cd": 0.7 if l >= 5 else 0.85, "dmg": [0, 24, 34, 36, 42, 56][l], "range": 132.0 if l >= 4 else 104.0, "arc": 2.6 if l >= 4 else 2.2}


func shard_stats(w: Dictionary) -> Dictionary:
	if w.id == "constellation":
		return {"n": 8, "orbit": 118.0, "touch": 30.0, "bolt": 32.0, "fire": 0.16, "spin": 3.0}
	var l := mini(w.lvl, 5)
	return {"n": [0, 1, 2, 3, 3, 4][l], "orbit": 98.0 if l >= 3 else 74.0, "touch": 20.0 if l >= 4 else 14.0,
		"bolt": 24.0 if l >= 4 else 16.0, "fire": 0.45 if l >= 4 else 0.75, "spin": 4.0 if l >= 5 else 2.6}


func shard_pos(w: Dictionary, n: int, orbit: float, i: int) -> Vector2:
	return pos + Vector2.from_angle(w.get("a", 0.0) + float(i) / n * TAU) * orbit


## The way a weapon throws: to the pointer while the trigger is held, or at the nearest foe when it aims itself. NAN: it waits.
func _sight(reach: float) -> float:
	if manual:
		return (aim_at - pos).angle() if trigger else NAN
	var e := nearest(pos, reach)
	return (e.pos - pos).angle() if e != null else NAN


## Where a weapon puts something down when the player aims it.
func _spot(reach: float) -> Vector2:
	return pos + (aim_at - pos).limit_length(reach)


## The first foe a bolt meets when it is sent that way.
func _ahead(a: float, reach: float) -> Foe:
	var best: Foe = null
	var least := INF
	for e: Foe in foes_around(pos, reach):
		var off := absf(angle_difference((e.pos - pos).angle(), a))
		if e.ai != "none" and off < 0.4 and e.pos.distance_to(pos) * (1.0 + 2.0 * off) < least:
			least = e.pos.distance_to(pos) * (1.0 + 2.0 * off)
			best = e
	return best


func _shoot(kind: String, at: Vector2, a: float, v: float, r: float, dmg: float, pierce: int, life: float, source: String, tint: String, slow: float = 0.0) -> void:
	shots.append({"kind": kind, "pos": at, "vel": Vector2.from_angle(a) * v, "a": a, "r": r, "dmg": dmg, "pierce": pierce, "life": life,
		"source": source, "tint": tint, "slow": slow, "hits": {}})


func _sweep(a: float, r: float, arc: float, layers: int) -> void:
	fx.append({"type": "sweep", "a": a, "r": r, "arc": arc, "layers": layers, "t": 0.0, "life": 0.24})


func _ring(at: Vector2, r: float, tint: String, life: float = 0.4) -> void:
	fx.append({"type": "nova", "pos": at, "r": r, "tint": tint, "t": 0.0, "life": life})


func _blast(at: Vector2, r: float, dmg: float, push: float, tint: String, source: String) -> void:
	if artifacts.has("knot") and push > 0.0:
		push = -push * 0.6
	for e: Foe in foes_around(at, r):
		hurt_foe(e, dmg, at, push, source)
		if ended:
			return
	_ring(at, r, tint)
	shake = maxf(shake, 3.0)
	sounds.append("nova")


func _weapon_step(w: Dictionary, dt: float) -> void:
	w.t -= dt
	match w.id:
		"arc":
			if w.t > 0.0:
				return
			var s := arc_stats(w.lvl)
			var r: float = s.range * area
			var a := _sight(r + 90.0)
			if is_nan(a):
				if manual:
					return
				a = face
			w.t = s.cd * cd_mul
			w.aim = a
			w.swing_at = t
			for ang: float in ([a, a + PI] if w.lvl >= 3 else [a]):
				_sweep(ang, r, s.arc, mini(w.lvl, 5))
				for en: Foe in foes_around(pos, r):
					if absf(angle_difference((en.pos - pos).angle(), ang)) < s.arc / 2.0:
						hurt_foe(en, s.dmg * dmg_mul, pos, 14.0, "arc")
			sounds.append("arc")
		"glaive":
			if w.t > 0.0 or (manual and not trigger):
				return
			w.t = 0.95 * cd_mul
			w.spin = _sight(0.0) if manual else w.get("spin", 0.0) + 0.5
			w.aim = w.spin
			w.swing_at = t
			_sweep(w.spin, 140.0 * area, TAU, 5)
			for en: Foe in foes_around(pos, 140.0 * area):
				hurt_foe(en, 80.0 * dmg_mul, pos, 18.0, "glaive")
			for i in 4:
				_shoot("crescent", pos, w.spin + i * PI / 2.0, 420.0, 18.0, 50.0 * dmg_mul, 99, 0.9, "glaive", "cyan")
			sounds.append("arc")
		"shards", "constellation":
			var s := shard_stats(w)
			w.a = w.get("a", 0.0) + s.spin * dt
			for i in s.n:
				var q := shard_pos(w, s.n, s.orbit, i)
				for e: Foe in foes_around(q, 14.0):
					if t - e.shard_at > 0.4:
						e.shard_at = t
						hurt_foe(e, s.touch * dmg_mul, pos, 22.0, w.id)
			if w.t > 0.0:
				return
			w.k = (w.get("k", 0) + 1) % s.n
			var from := shard_pos(w, s.n, s.orbit, w.k)
			var target := aim_at
			if manual and (not trigger or aim_at.distance_to(from) < 1.0):
				return
			if not manual:
				var e := nearest(from, 460.0, true)
				if e == null:
					return
				target = e.pos
			w.t = s.fire * cd_mul
			_shoot("bolt", from, (target - from).angle(), 520.0, 8.0, s.bolt * dmg_mul, 1, 1.0, w.id, "cyan")
			sounds.append("shard")
		"nova":
			if w.t > 0.0:
				return
			var l := mini(w.lvl, 5)
			var r: float = [0, 110, 135, 140, 150, 185][l] * area
			if nearest(pos, r) == null:
				return
			w.t = (2.4 if l >= 3 else 3.0) * cd_mul
			if l >= 4:
				patches.append({"pos": pos, "r": r * 0.7, "dot": 12.0 * dmg_mul, "life": 2.2 * duration, "tick": 0.4, "source": "nova"})
			if l >= 3:
				_ring(pos, r * 0.42, "amber")
			if l >= 5:
				_ring(pos, r * 0.65, "ice", 0.5)
			_blast(pos, r, [0, 34, 42, 56, 64, 84][l] * dmg_mul, 26.0, "cyan", "nova")
		"singularity":
			if w.has("hole"):
				var h: Dictionary = w.hole
				for e: Foe in foes_around(h.pos, 230.0 * area):
					if e != boss:
						var d: Vector2 = h.pos - e.pos
						e.pos += d.normalized() * minf(d.length(), 240.0 * dt)
				h.t -= dt
				if h.t <= 0.0:
					w.erase("hole")
					_blast(h.pos, 190.0 * area, 95.0 * dmg_mul, 40.0, "void", "singularity")
				return
			if w.t > 0.0:
				return
			var near := foes_around(pos, 360.0)
			if not trigger if manual else near.is_empty():
				return
			w.hole = {"pos": _spot(360.0) if manual else near[rng.randi() % near.size()].pos, "t": 0.8}
			w.t = 2.6 * cd_mul
			sounds.append("charge")
		"drone", "warden":
			var warden: bool = w.id == "warden"
			var s := {"n": 2, "cd": 0.34, "bolts": 3, "dmg": 21.0, "pierce": 3, "slow": 1.1, "tint": "cyan"} if warden else {
				"n": 1, "cd": 0.42 if w.lvl >= 2 else 0.6, "bolts": 2 if w.lvl >= 3 else 1, "dmg": 19.0 if w.lvl >= 4 else 13.0,
				"pierce": 2 if w.lvl >= 4 else 1, "slow": 1.0 if w.lvl >= 5 else 0.0, "tint": "amber"}
			if warden:
				hp = minf(max_hp, hp + Data.TUNE.warden_mend * idle_mend() * dt)
			if not w.has("list"):
				w.list = []
			while w.list.size() < s.n:
				w.list.append({"pos": pos, "t": 0.3 * w.list.size(), "a": 0.0})
			for i in w.list.size():  # each drone trails behind its own shoulder
				var d: Dictionary = w.list[i]
				var home := pos + Vector2.from_angle(face + PI + (0.9 if i % 2 else -0.9)) * 50.0
				d.pos += (home - d.pos) * minf(1.0, 5.0 * dt)
				d.t -= dt
				if d.t > 0.0:
					continue
				var e := nearest(d.pos, 420.0, true)
				if e == null:
					continue
				d.t = s.cd * cd_mul
				d.a = (e.pos - d.pos).angle()
				for b in s.bolts:
					_shoot("bolt", d.pos, d.a + (b - (s.bolts - 1) / 2.0) * 0.14, 600.0, 7.0, s.dmg * dmg_mul, s.pierce, 0.8, w.id, s.tint, s.slow)
				sounds.append("drone")
		"lance":
			if w.t > 0.0:
				return
			var a := _sight(560.0)
			if is_nan(a):
				return
			var l := mini(w.lvl, 5)
			var n := 2 if l >= 4 else 1
			w.t = (0.95 if l >= 3 else 1.3) * cd_mul
			for i in n:
				_shoot("lance", pos, a + (i - (n - 1) / 2.0) * 0.2, 720.0, [0, 9, 12, 12, 13, 18][l] * area, [0, 30, 42, 44, 46, 64][l] * dmg_mul, 99, 0.85, "lance", "cyan")
			sounds.append("lance")
		"chain", "tempest":
			if w.t > 0.0:
				return
			var storm: bool = w.id == "tempest"
			var l := mini(w.lvl, 5)
			var way := _sight(420.0)
			if is_nan(way):
				return
			var first := _ahead(way, 420.0) if manual else nearest(pos, 420.0)
			w.t = (0.8 if storm else (1.1 if l >= 4 else 1.45)) * cd_mul
			w.aim = way
			if first == null:  # sent at nothing: it goes to ground
				fx.append({"type": "zap", "line": PackedVector2Array([pos, _spot(210.0)]), "t": 0.0, "life": 0.18})
			var jumps: int = 10 if storm else [0, 3, 4, 4, 5, 8][l]
			var dmg: float = (40.0 if storm else [0, 26, 28, 40, 42, 50][l]) * dmg_mul
			var starts: Array = [first] if first != null else []
			if storm:  # and bolts out of the sky across the screen
				var seen := camera_rect()
				for e in enemies:
					if starts.size() < 5 and e.ai != "none" and seen.has_point(e.pos) and rng.randf() < 0.25:
						starts.append(e)
			for start: Foe in starts:
				var hit := {}
				var line := PackedVector2Array([pos if start == first else start.pos + Vector2(0, -260)])
				var e: Foe = start
				for i in (jumps if start == first else 3):
					hit[e] = true
					line.append(e.pos)
					var at := e.pos
					hurt_foe(e, dmg, line[-2], 3.0, w.id)  # from the link before, so a shield knows its front
					if ended:
						return
					var next: Foe = null
					var bd := 170.0 * area
					for o: Foe in foes_around(at, 170.0 * area):
						if not hit.has(o) and o.ai != "none" and o.pos.distance_to(at) < bd:
							next = o
							bd = o.pos.distance_to(at)
					if next == null:
						break
					e = next
				fx.append({"type": "zap", "line": line, "t": 0.0, "life": 0.18})
			sounds.append("zap")
		"mines", "minefield":
			if w.t > 0.0:
				return
			var field: bool = w.id == "minefield"
			var l := mini(w.lvl, 5)
			w.t = (1.1 if field else (0.9 if l >= 3 else 1.3)) * cd_mul
			var r: float = (120.0 if field else [0, 76, 98, 98, 104, 112][l]) * area
			var dmg: float = (80.0 if field else [0, 46, 52, 56, 78, 84][l]) * dmg_mul
			var spots := [pos]
			if field:
				spots = []
				for i in 5:
					spots.append(pos + Vector2.from_angle(t + i * TAU / 5.0) * 110.0)
			elif l >= 5:
				spots = [pos + Vector2(26, 0), pos - Vector2(26, 0)]
			for at: Vector2 in spots:
				if mines.size() < 40:
					mines.append({"pos": world.push_out(at, 8.0), "r": r, "dmg": dmg, "arm": 0.5, "life": 9.0 * duration, "source": w.id})
		"chakram", "eclipse":
			if w.t > 0.0:
				return
			var wheel: bool = w.id == "eclipse"
			var l := mini(w.lvl, 5)
			var way := _sight(460.0)
			if is_nan(way):
				return
			w.t = (1.3 if wheel else 1.6) * cd_mul
			var n: int = 6 if wheel else [0, 1, 1, 2, 2, 3][l]
			var dmg: float = (46.0 if wheel else [0, 22, 32, 32, 36, 40][l]) * dmg_mul
			var reach: float = 1.0 if l < 4 and not wheel else 1.25
			for i in n:
				var a := way + i * TAU / n
				_shoot("chakram", pos, a, 620.0 * reach, (20.0 if wheel or l >= 5 else 13.0) * area, dmg, 99, 0.95 * reach, w.id, "amber")
				shots[-1]["again"] = 0.35
			sounds.append("lance")
		"meteor", "cataclysm":
			if w.t > 0.0:
				return
			var rain: bool = w.id == "cataclysm"
			var l := mini(w.lvl, 5)
			var seen := camera_rect()
			var there := enemies.filter(func(e: Foe) -> bool: return e.ai != "none" and seen.has_point(e.pos))
			if not trigger if manual else there.is_empty():
				return
			w.t = (1.7 if rain else 2.4) * cd_mul
			var n: int = 7 if rain else [0, 1, 2, 2, 3, 3][l]
			var r: float = (105.0 if rain or l >= 3 else 78.0) * area
			for i in n:
				var at: Vector2 = aim_at.clamp(seen.position, seen.end) + Vector2.from_angle(i * 2.4) * minf(i, 1.0) * r * 0.9 if manual else there[rng.randi() % there.size()].pos
				var h := {"type": "circle", "pos": _star_goal(at, i), "r": r, "warn": 0.55 + i * 0.09, "foe_dmg": (74.0 if rain else 46.0 + 7.0 * l) * dmg_mul, "friendly": true, "source": w.id}
				if rain or l >= 5:
					h["burn"] = 14.0 * dmg_mul
				_hazard(h)
			sounds.append("charge")
		"beam", "lattice":
			var four: bool = w.id == "lattice"
			var l := mini(w.lvl, 5)
			if four:
				w.a = w.get("a", 0.0) + 1.7 * dt
			if w.get("on", 0.0) > 0.0:
				w.on -= dt
				if manual and trigger and not four:  # it follows the pointer
					w.a = _sight(0.0)
				w.tick = w.get("tick", 0.0) - dt
				if w.tick <= 0.0:
					w.tick = 0.2
					var length := 440.0 if four else 470.0
					var width: float = (30.0 if four else (26.0 if l < 3 else 40.0)) * area
					var dmg: float = (26.0 if four else [0, 14, 15, 17, 18, 26][l]) * dmg_mul
					for a: float in beam_angles(w):
						var h := {"type": "line", "pos": pos, "a": a, "len": length, "w": width, "spin": 0.0, "t": 0.0, "warn": 0.0}
						for e: Foe in enemies.duplicate():
							if e.hp > 0.0 and inside_hazard(h, e.pos, e.r):
								hurt_foe(e, dmg, pos, 2.0, w.id, false)
								if ended:
									return
				return
			if w.t > 0.0:
				return
			if not four:
				var way := _sight(470.0)
				if is_nan(way):
					return
				w.a = way
			w.on = (3.0 if four else (0.6 if l < 2 else 0.95)) * duration
			w.t = w.on + (1.1 if four else 1.7) * cd_mul
			sounds.append("beam")
		"starfall":
			if w.t > 0.0:
				return
			var a := _sight(620.0)
			if is_nan(a):
				return
			w.t = 0.8 * cd_mul
			for off: float in [-0.24, 0.0, 0.24, PI]:
				_shoot("lance", pos, a + off, 800.0, 19.0 * area, 68.0 * dmg_mul, 99, 0.9, "starfall", "amber")
			sounds.append("lance")


## Falling Sign: the first stars come down where a sign holds the crowd.
func _star_goal(at: Vector2, i: int) -> Vector2:
	if i < 2 and bonds.has("sign"):
		for w: Dictionary in weapons:
			if not w.get("signs", []).is_empty():
				return w.signs[i % w.signs.size()].pos
	return at


## The directions a burning ray points, for the rules and the drawing alike.
func beam_angles(w: Dictionary) -> Array:
	var a: float = w.get("a", 0.0)
	if w.id == "lattice":
		return [a, a + PI / 2.0, a + PI, a + 3.0 * PI / 2.0]
	return [a, a + PI] if w.lvl >= 4 else [a]


func _mines_step(dt: float) -> void:
	for m: Dictionary in mines:
		m.arm -= dt
		m.life -= dt
		if m.arm <= 0.0 and (m.life <= 0.0 or not foes_around(m.pos, 34.0).is_empty()):
			m.life = -1.0
			m.arm = 1.0
			_blast(m.pos, m.r * (1.25 if bonds.has("tripwire") else 1.0), m.dmg, 24.0, "void", m.source)
			if ended:
				return
	mines = mines.filter(func(m: Dictionary) -> bool: return m.life > 0.0)
