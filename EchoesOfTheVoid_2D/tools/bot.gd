class_name Bot
extends RefCounted
## A simple player used by the tests and the screenshot tool: keeps its distance, leaves marked ground,
## collects fragments and takes evolutions first. It is not part of the game.


static func pick(sim: Sim) -> int:
	var best := 0
	var score := -1
	for i in sim.choices.size():
		var c: Dictionary = sim.choices[i]
		var s := 0
		match c.type:
			"evolve":
				s = 100
			"weapon":
				s = 90 if not sim.weapon(c.id).is_empty() else (80 if sim.weapons.size() < 4 else 45)
			"passive":
				s = 88 if Data.EVOLUTIONS.any(func(v: Dictionary) -> bool: return v.with == c.id and not sim.weapon(v.from).is_empty()) and c.lvl == 1 else 50
				if c.id in ["vitality", "bulwark"]:
					s += 15
			"augment":
				s = 45 if c.has("over") else 78
			"swap":
				s = 30
			"mend":
				s = 95 if sim.hp < sim.max_hp * 0.55 else 10
			"leave":
				s = 30
			"blood":
				s = 70 if sim.hp > sim.max_hp * 0.75 else 0
			"curse":
				s = 60 if sim.hp > sim.max_hp * 0.6 else 0
			"train", "artifact":
				s = 60
			_:
				s = 40
		if c.has("price") and c.price > sim.motes:
			s = -1
		if s > score:
			score = s
			best = i
	return best


## Dashes out of danger and spends the ultimate when it is worth it.
static func act(sim: Sim, dir: Vector2) -> void:
	if sim.reso >= 100.0 and (sim.boss != null or sim.enemies.size() > 25 or sim.hp < sim.max_hp * 0.4):
		sim.unleash()
	if dir == Vector2.ZERO or sim.dashes <= 0:
		return
	if sim.hero_id in ["wanderer", "brann"] and sim.boss == null and sim.hp > sim.max_hp * 0.5:  # their dashes are for attacking with
		var ahead := 0
		for e in sim.enemies:
			var rel := (e.pos - sim.pos).rotated(-sim.face)
			if rel.x > 0.0 and rel.x < 170.0 and absf(rel.y) < 40.0:
				ahead += 1
		if ahead >= 3:
			sim.dash()
			return
	for h: Dictionary in sim.hazards:
		if not h.done and h.spawn == "" and not h.friendly and h.t > h.warn - 0.2:
			var soon := h.duplicate()  # a ring is jumped before it arrives, not after
			soon.t += 0.09
			if Sim.inside_hazard(soon, sim.pos, 14.0):
				sim.dash()
				return
	for s: Dictionary in sim.foe_shots:
		if sim.pos.distance_to(s.pos + s.vel * 0.1) < 24.0:
			sim.dash()
			return


static var near := 125.0  # how close it goes to a miniboss
static var _seen_at := 0.0


## Aims by hand the way people do: a little late, a little off, and not always at the foe that matters.
static func aim(sim: Sim) -> void:
	sim.manual = true
	if sim.t - _seen_at < 0.3 and sim.t >= _seen_at:
		return
	_seen_at = sim.t
	var e := sim.nearest(sim.pos, 560.0)
	sim.trigger = e != null
	if e != null:
		sim.aim_at = sim.pos + (e.pos - sim.pos).rotated(sim.rng.randf_range(-0.12, 0.12))


static var _way := PackedInt32Array()  # steps to the goal from every cell
static var _to := Vector2i(-1, -1)
static var _on: World


## Steps to a place through the level, by the same cells the foes walk on. Kept until the place changes.
static func _steps(w: World, to: Vector2, from: Vector2) -> int:
	var c := w._cell(to)
	if _on != w or c != _to:
		_on = w
		_to = c
		_way.resize(w._cols * w._rows)
		_way.fill(-1)
		var line := PackedInt32Array([c.y * w._cols + c.x])
		_way[line[0]] = 0
		var head := 0
		while head < line.size():
			var i := line[head]
			head += 1
			for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var n := Vector2i(i % w._cols, i / w._cols) + d
				if n.x >= 0 and n.y >= 0 and n.x < w._cols and n.y < w._rows:
					var j := n.y * w._cols + n.x
					if _way[j] < 0 and w._open[j] == 1:
						_way[j] = _way[i] + 1
						line.append(j)
	var here := w._cell(from)
	return _way[here.y * w._cols + here.x]


## The point two cells on along the way to a place, or the place itself when it is that close.
static func _along(w: World, to: Vector2, from: Vector2) -> Vector2:
	if _steps(w, to, from) < 0:
		return to
	var c := w._cell(from)
	for i in 2:
		var here := _way[c.y * w._cols + c.x]
		for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n := c + d
			if n.x >= 0 and n.y >= 0 and n.x < w._cols and n.y < w._rows:
				var j := _way[n.y * w._cols + n.x]
				if j >= 0 and j < here:
					c = n
					break
	return to if _way[c.y * w._cols + c.x] == 0 else (Vector2(c) + Vector2(0.5, 0.5)) * World.CELL


static var _after: Array = []  # the errand it is on: it does not turn round halfway because another one has come closer


## What the level wants next: [where, how near is near enough], or nothing.
static func errand(sim: Sim) -> Array:
	if sim.task.is_empty():
		return []
	if sim.way_open:
		return [sim.gate.pos, 10.0]
	if sim.lord_fights():
		return [sim.lord.pos, near]
	var best := []
	var least := INF
	for g: Array in sim.goals():
		if g[0] in ["beacon", "nest", "cache"] or (g[0] == "hunt" and g[2] < -1.0):
			var d := sim.pos.distance_to(g[1])
			if _after.size() == 2 and _after[0] == sim.world and g[1].distance_to(_after[1]) < 1.0:
				d = 0.0
			if d < least:
				least = d
				best = [g[1], {"beacon": 10.0, "cache": 10.0, "nest": 130.0}.get(g[0], 170.0)]
	return best


static func move(sim: Sim) -> Vector2:
	var p := sim.pos
	var best := Vector2.ZERO
	var best_cost := INF
	var centre := sim.world.size * 0.5
	var job := errand(sim)
	_after = [] if job.is_empty() else [sim.world, job[0]]
	var place := not job.is_empty() and not sim.lord_fights()  # a place is walked to; round a miniboss, getting out of the way comes first
	var next := _along(sim.world, job[0], p) if place else Vector2.ZERO
	for i in 17:
		var dir := Vector2.ZERO if i == 16 else Vector2.from_angle(i * TAU / 16.0)
		var at := p + dir * 70.0
		if sim.world.blocked(at, 13.0):
			at = p + dir * 30.0  # a corner or a narrow way: a short step may still go
			if not place or sim.world.blocked(at, 13.0):
				continue
		var cost := 0.0
		for e in sim.enemies:
			var d := at.distance_to(e.pos) - e.r
			if d < 110.0:
				cost += (110.0 - d) * (110.0 - d) * 0.02
			if e.ai == "pend":  # the weight on its arm, now and in a moment
				for late: float in [0.0, 0.25, 0.5]:
					if at.distance_to(e.pos + Vector2.from_angle(e.aim + sin((sim.t + late) * 2.1 + e.phase * TAU) * 1.25) * 128.0) < 46.0:
						cost += 300.0
			if e.ai in ["stalker", "mauler", "diver"] and e.wind > 0.0:
				var rel: Vector2 = (at - e.pos).rotated(-e.aim)
				if rel.x > 0.0 and absf(rel.y) < 45.0:
					cost += 500.0
		for s: Dictionary in sim.foe_shots:
			for k in [0.15, 0.35, 0.6]:
				if at.distance_to(s.pos + s.vel * k) < 34.0:
					cost += 300.0
		for h: Dictionary in sim.hazards:
			if h.done or h.spawn != "" or h.friendly:
				continue
			# where it strikes now, and where a turning beam or a growing ring will be shortly
			var later := h.duplicate()
			later.t = maxf(h.t + 0.35, h.warn + 0.05)
			if Sim.inside_hazard(later, at, 16.0) or (h.t >= h.warn and Sim.inside_hazard(h, at, 16.0)):
				cost += 700.0 if Sim.inside_hazard(later, p + dir * 170.0, 16.0) else 420.0  # out this way, if not yet
		for pool: Dictionary in sim.pools:
			if at.distance_to(pool.pos) < pool.r + 14.0:
				cost += 250.0
		for z: Dictionary in sim.world.zones:
			if z.kind == "vent" and fposmod(sim.t + z.phase, 6.0) > 3.6 and at.distance_to(z.pos) < z.r + 14.0:
				cost += 300.0
			elif z.kind == "sink" and at.distance_to(z.pos) < z.r:
				cost += 20.0  # slow going, but it can be crossed
			elif z.kind == "well" and at.distance_to(z.pos) < z.r:
				cost += 20.0 + maxf(0.0, 90.0 - at.distance_to(z.pos)) * 8.0  # only its heart hurts
			elif z.kind in ["spore", "ink", "honey"] and at.distance_to(z.pos) < z.r:
				cost += 40.0
			elif z.kind == "rod" and SimWild.rod_beat(z, sim.t) > 3.0 and at.distance_to(z.pos) < z.r + 20.0:
				cost += 300.0
			elif z.kind == "focus" and (at.distance_to(SimWild.focus_at(z, sim.t)) < 76.0 or at.distance_to(SimWild.focus_at(z, sim.t + 0.5)) < 76.0):
				cost += 400.0
			elif z.kind == "hand" and at.distance_to(z.pos) < z.r + 20.0:
				for late: float in [0.0, 0.3, 0.6]:
					if Geometry2D.get_closest_point_to_segment(at, z.pos, z.pos + Vector2.from_angle(SimWild.hand_angle(z, sim.t + late)) * z.r).distance_to(at) < 34.0:
						cost += 300.0
		# fragments pull, and circling the court keeps room to run
		var gem := INF
		for g: Dictionary in sim.gems:
			gem = minf(gem, at.distance_to(g.pos))
		if gem < INF:
			cost += gem * 0.12
		var out := at - centre
		var orbit := centre + out.normalized() * 360.0 + out.normalized().orthogonal() * -200.0
		if job.is_empty():
			cost += at.distance_to(orbit) * 0.1
		elif not place:
			if at.distance_to(job[0]) > job[1]:
				var steps := _steps(sim.world, job[0], at)
				cost += (steps * 40.0 if steps >= 0 else 9000.0) * 0.55
		elif p.distance_to(job[0]) > job[1]:
			cost -= dir.dot((next - p).normalized()) * 40.0
		for e: Dictionary in sim.events:  # what is worth a detour
			if sim.t < sim.run_length and not sim.way_open and e.state == "wait" and e.kind != "titan" and SimEvents.FINDS[e.kind][2] < 50.0 and e.hold >= 0.0 and sim.boss == null and p.distance_to(e.pos) < 700.0 and not e.has("goal") and (e.kind != "spring" or sim.hp < sim.max_hp * 0.6):
				cost += at.distance_to(e.pos) * 0.35
			elif e.state == "on" and e.kind in ["star", "trial", "parcel", "race", "thaw", "strikes"]:
				cost += maxf(0.0, at.distance_to(e.pos) - (130.0 if e.kind in ["trial", "strikes"] else 60.0 if e.kind == "thaw" else 0.0)) * 0.6
		if sim.boss != null:
			cost += absf(at.distance_to(sim.boss.pos) - 190.0) * 1.2
		if cost < best_cost:
			best_cost = cost
			best = dir
	return best
