class_name Sim
extends SimGoals
## One run, with no drawing. step() takes the input; choose() answers a level-up, chest or shrine.

var _spawn := 0.0
var _next_kind := ""
var _flow_in := 0.0
var _urn_in := 6.0
var _weather_in := 8.0
var _landed := -1  # the planet the timers and greetings below belong to


## The seed of a planet on a journey: the same journey always finds the same eight planets.
static func place_of(seed_value: int, the_chapter: int) -> int:
	return hash([seed_value, the_chapter])


## opts: hero (id). Without a world the journey begins in space; with one, in the middle of it, as tests and tools do.
func _init(the_world: World, saved_perks: Dictionary, seed_value: int, opts: Dictionary = {}) -> void:
	perks = saved_perks.duplicate()
	run_seed = seed_value
	hero_id = opts.get("hero", "wanderer")
	hero = Data.CHARACTERS[hero_id]
	rerolls = 2 + perks.get("fate", 0)
	banishes = 2 + perks.get("fate", 0)
	max_hp = 0.0
	hp = 0.0
	weapons = [{"id": hero.weapon, "lvl": 1 + perks.get("nature", 0), "t": 0.4}]
	derive()
	hp = max_hp
	motes = 4 * perks.get("purse", 0) + perks.get("sets", 0)
	chests_waiting = perks.get("prelude", 0)
	relics_waiting = perks.get("heirloom", 0)
	rng.seed = hash([run_seed, "space"])
	if the_world == null:
		phase = "space"
	else:
		leg = Planets.index_of(the_world.stage_id)
		enter(the_world)


## Comes down on a planet. freed: its tyrant fell on an earlier journey, so something about it may have changed.
func land(planet: int, freed: bool = false) -> void:
	chapter = planet
	stage = Data.STAGES[planet]
	omen = Planets.omen_of(run_seed, planet, freed)
	done = []
	level_i = -1
	phase = "path"
	if bosses_felled.is_empty() and planet > 1:  # a journey that begins far out is given something to begin with
		chests_waiting += planet / 2


## Into one of the planet's levels.
func go(level: int) -> void:
	past += t
	t = 0.0
	enter(Planets.world(run_seed, chapter, level, omen))


## Arrives in a level with everything the hero carries and nothing of the place before.
func enter(the_world: World) -> void:
	world = the_world
	phase = "level"
	chapter = Planets.index_of(world.stage_id)
	stage = Data.STAGES[chapter]
	task = world.level
	level_i = task.get("at", -1)
	over = Vector2(0.0, 1.0) if task.is_empty() else Planets.stretch(chapter, level_i)
	pace = 1.0 if task.is_empty() else Planets.pace(chapter)
	rng.seed = hash([run_seed, chapter, "hunt"] if task.is_empty() else [run_seed, chapter, "hunt", level_i])
	run_length = task.get("run", stage.run)
	brood = Brood.new(stage, world.home)
	if not task.is_empty():
		brood.muster(world, omen)
	ended = false
	won = false
	way_open = false
	_opening = false
	gate = {}
	t = 0.0
	pos = world.start
	vel = Vector2.ZERO
	boss = null
	_mini_reset()
	_forget()
	boss_id = stage.boss
	boss_at = -1.0
	boss_attack = ""
	spiral = 0.0
	for list: Array in [enemies, shots, foe_shots, hazards, pools, patches, mines, shrines, gems, bursts, fx, dying, numbers, marks, rifts, choices, servants]:
		list.clear()
	for w: Dictionary in weapons:  # whatever a weapon had out stayed behind
		for key: String in w.keys():
			if not key in ["id", "lvl", "aug"]:
				w.erase(key)
		w.t = 0.4
	dash_t = 0.0
	dash_cd = 0.0
	dashes = dash_max()
	momentum = 0.0
	_riposte = false
	_extra.clear()
	_leap_at = 0.0
	pose_at = -9.0
	servants.clear()
	_marked.clear()
	trail.clear()
	fallen.clear()
	_shove = Vector2.ZERO
	_reel = {}
	cuts_left = 0
	veil_t = 0.0
	sure_crit = false
	phalanx_t = 0.0
	converge = {}
	for key: String in ["inv", "hurt", "shield", "chill", "freeze_t", "overdrive_t", "bastion_t", "storm_t", "portal_cd", "shake", "flow_t", "jammed", "inked", "mired"]:
		set(key, 0.0)
	inv = 1.5
	_forge_enter()
	reso = maxf(reso, 12.0 * perks.get("kindled", 0))
	_cast_reset()
	shatter = false
	plate_broke = false
	plate = plate_max()
	world_kills = 0
	world_elites = 0
	paying = 0
	world_felled = {}
	world_met = {}
	world_gold = 0
	lowest = 1.0
	_spawn = 0.0
	_seen = {}
	_next_kind = ""
	_flow_in = 0.0
	_urn_in = 6.0
	_weather_in = 4.0 if task.get("kind", "") == "storm" else 8.0
	if _landed != chapter or task.is_empty():
		_landed = chapter
		_elite_in = 45.0
		_greeted = {}
		saved_life = false
	else:
		_elite_in = maxf(_elite_in, 10.0)
	world.flow_to(pos)
	for z: Dictionary in world.zones:
		if z.kind == "shrine":
			shrines.append({"pos": z.pos, "charge": 0.0, "used": false})
	_lay_out()
	if task.is_empty():
		say(stage.name, stage.blurb)
	else:
		say(task.name, Planets.KINDS[task.kind].line)
		_mini_plan()
	var first: String = brood.waves[0][0]
	for i in 6:  # the first foes, close enough to meet in the first seconds
		spawn_foe(first, world.push_out(pos + Vector2.from_angle(i * 1.05) * (170.0 + i * 35.0), 13.0))


## Gathers in everything left on the ground.
func _gather() -> void:
	for e: Dictionary in events:
		if e.state == "opening":
			_open(e)
	for g: Dictionary in gems:
		if g.has("gone"):
			continue
		learn(g.v)
		chests_waiting += chest_worth() if g.has("chest") else 0
		relics_waiting += 1 if g.has("relic") else 0
		motes += g.get("mote", 0)
		hp = minf(max_hp, hp + mend_of(g))
	gems.clear()


## Health on its way to the hero when they leave is theirs all the same.
func mend_of(g: Dictionary) -> float:
	return 0.0 if not g.has("home") else g.heal * mending() + (30.0 if g.get("power", "") == "heal" else 0.0)


## After a level: a breath, and what was earned. No more than that: health has to last a planet.
func camp() -> void:
	way_open = false
	done.append(level_i)
	phase = "path"
	hp = minf(max_hp, hp + max_hp * camp_share())
	_gather()
	motes += camp_motes()


func camp_share() -> float:
	return Data.TUNE.camp_mend + 0.03 * perks.get("medic", 0)


func camp_motes() -> int:
	return {"beacons": 5, "storm": 5, "nests": 5}.get(task.kind, 2)


## Hands out what is still owed, one hand of cards at a time. False when there is nothing left.
func settle() -> bool:
	if relics_waiting > 0:
		relics_waiting -= 1
		_offer_artifacts()
	elif chests_waiting > 0:
		chests_waiting -= 1
		open_chest()
	elif xp >= need():
		level_up()
	return not choices.is_empty()


## What a night at the camp costs, in motes.
func bed_price() -> int:
	return price("bed")


func sleep_over() -> bool:
	if motes < bed_price() or hp >= max_hp:
		return false
	motes -= bed_price()
	hp = minf(max_hp, hp + max_hp * Data.TUNE.bed_mend)
	return true


## After a tyrant: some health back, everything left on the ground gathered in, and a gift to choose.
func rest() -> void:
	way_open = false
	phase = "space"
	done = []
	level_i = -1
	leg = mini(bosses_felled.size(), Data.STAGES.size() - 1)
	hp = minf(max_hp, hp + max_hp * Data.TUNE.crossing_mend)
	_gather()
	motes += 6
	rerolls += perks.get("fresh", 0)
	banishes += perks.get("fresh", 0)
	choice_kind = "crossing"
	choices = [{"type": "mend", "id": "mend", "lvl": 1}, {"type": "train", "id": "train", "lvl": 1}, {"type": "boon", "id": ["might", "haste", "life"][rng.randi() % 3], "lvl": 1}]
	var left := Data.ARTIFACTS.keys().filter(func(id: String) -> bool: return not artifacts.has(id))
	if not left.is_empty():
		choices[2] = {"type": "artifact", "id": left[rng.randi() % left.size()], "lvl": 1}


## Whether this planet's tyrant still stands on this journey.
func silenced(planet: int) -> bool:
	return bosses_felled.has(Data.STAGES[planet].boss)


## swept: it came by itself after the boss fell, so a magnet leaves alone what the finds paid.
func power(id: String, swept := false) -> void:
	banner = {"title": Data.POWERS[id].name, "sub": Data.POWERS[id].line, "t": 0.0, "small": true}
	sounds.append("power")
	match id:
		"magnet":
			for g: Dictionary in gems:
				if not swept or g.has("loot"):
					g.fly = maxf(g.fly, 500.0)
		"bomb":
			_ring(pos, 700.0, "amber", 0.6)
			shake = 16.0
			var seen := camera_rect().grow(60.0)
			for e: Foe in enemies.duplicate():
				if seen.has_point(e.pos) and e.ai != "none":
					hurt_foe(e, 160.0 * threat(), pos, 30.0, "power")
					if ended:
						return
		"freeze":
			freeze_t = 4.0 * duration
		"overdrive":
			overdrive_t = 8.0 * duration
		"heal":
			hp = minf(max_hp, hp + 30.0)


func _zones_step(dt: float) -> void:
	for z: Dictionary in world.zones:
		match z.kind:
			"vent":  # on a beat: marked, then it erupts on whoever is there
				var beat := fmod(t + z.phase, 6.0)
				if beat >= 4.8 and beat - dt < 4.8 and z.pos.distance_to(pos) < 900.0:
					_hazard({"type": "circle", "pos": z.pos, "r": z.r, "warn": 1.2, "dmg": 13.0, "foe_dmg": 30.0 * threat()})
			"spore":
				if pos.distance_to(z.pos) < z.r:
					hurt_player(4.0, "vent or spore")
				if fmod(t, 0.5) < dt:
					for e: Foe in foes_around(z.pos, z.r):
						hurt_foe(e, 7.0, e.pos, 0.0, "hazard", false)
			"lane":  # traffic: marked, then it goes through whoever is on the road
				var beat := fmod(t + z.phase, 9.0)
				var r: Rect2 = z.rect
				if beat >= 7.5 and beat - dt < 7.5 and r.grow(700.0).has_point(pos):
					var tall := r.size.y > r.size.x
					_hazard({"type": "line", "pos": Vector2(r.get_center().x, r.position.y) if tall else Vector2(r.position.x, r.get_center().y), "a": PI / 2.0 if tall else 0.0,
						"len": maxf(r.size.x, r.size.y), "w": minf(r.size.x, r.size.y) - 14.0, "warn": 1.5, "dmg": 16.0, "foe_dmg": 45.0 * threat()})
			"well", "sink":
				var d: Vector2 = z.pos - pos
				if d.length() < z.r and not (z.kind == "sink" and dash_t > 0.0):
					pos = world.push_out(pos + d.normalized() * (85.0 if z.kind == "well" else 40.0) * dt, 12.0)
					if d.length() < 34.0:
						hurt_player(9.0, "zone")
				for e: Foe in foes_around(z.pos, z.r):
					if e != boss and e.speed > 0.0:
						e.pos += (z.pos - e.pos).normalized() * 70.0 * dt
						if e.pos.distance_to(z.pos) < 34.0:
							hurt_foe(e, 60.0 * dt, e.pos, 0.0, "hazard", false)
			"portal":
				if portal_cd <= 0.0 and pos.distance_to(z.pos) < 30.0:
					pos = world.push_out(z.to, 14.0)
					portal_cd = 2.0
					sounds.append("portal")
					_flow_in = 0.0
			"belt":
				var r: Rect2 = z.rect
				if r.has_point(pos) and dash_t <= 0.0:
					pos = world.push_out(pos + z.dir * 80.0 * dt, 12.0)
				for e in enemies:
					if e != boss and e.speed > 0.0 and r.has_point(e.pos):
						e.pos += z.dir * 80.0 * dt
			_:
				_wild_zone(z, dt)
	var fall := weather()
	if not fall.is_empty() and boss == null and not way_open:
		_weather_in -= dt
		if _weather_in <= 0.0:
			_weather_in = fall.every
			for i in int(fall.n):
				_hazard({"type": "circle", "pos": pos + Vector2(rng.randf_range(-420, 420), rng.randf_range(-240, 240)), "r": fall.r, "warn": 1.3, "dmg": fall.dmg, "foe_dmg": 50.0, "pool": fall.get("pool", "")})


## What comes down here: the roof of a sub-biome, the storm of a hazard level, or the planet's own sky.
func weather() -> Dictionary:
	if world.in_deep(pos):
		return Planets.DEEPS[task.deep].get("fall", {})
	if task.get("kind", "") == "storm" or Planets.OMENS[omen].has("storm"):
		return Planets.STORMS[stage.id]
	return stage.get("fall", {})


func on_ground(kind: String) -> bool:  # ice or sinking sand underfoot
	for z: Dictionary in world.zones:
		if z.kind == kind and ((pos - z.pos) / Vector2(z.get("rx", z.get("r", 1.0)), z.get("ry", z.get("r", 1.0)))).length_squared() < 1.0:
			return true
	return false


func _move_player(dt: float, move: Vector2) -> void:
	if move != Vector2.ZERO:
		move = move.normalized()
	moving = move != Vector2.ZERO
	var target: Vector2 = move * Data.TUNE.player_speed * spd_mul * (1.35 if wind_t > 0.0 else 1.0) * tailwind() * (0.6 if chill > 0.0 else 1.0) * (1.25 if storm_t > 0.0 else 1.0) * (0.52 if mired > 0.0 else 1.0) * (0.85 if inked > 0.0 else 1.0)
	if on_ground("sink"):
		target *= 0.6
	if on_ground("ice"):
		vel = vel.lerp(target * 1.15, minf(1.0, 2.6 * dt))
	else:
		vel = target
	if dash_t > 0.0:
		dash_t -= dt
		pos = world.push_out(pos + dash_dir * dash_speed() * dt, 12.0)
		_sparks(pos, 1, 10.0, 30.0, 0.25, "cyan")
	else:
		pos = world.push_out(pos + vel * dt, 12.0)
	if moving:
		face = move.angle()


func _pools_step(dt: float) -> void:
	for p: Dictionary in pools:
		p.life -= dt
		p.tick -= dt
		if p.kind == "frost":
			if pos.distance_to(p.pos) < p.r:
				chill = maxf(chill, 0.3)
		elif p.kind == "honey":
			if pos.distance_to(p.pos) < p.r:
				mired = 0.15
		elif p.kind == "ink":
			if pos.distance_to(p.pos) < p.r:
				inked = 0.3
		elif pos.distance_to(p.pos) < p.r:
			hurt_player(6.0, "pool")
		if p.tick <= 0.0:
			p.tick = 0.5
			if p.kind == "spore":
				for e: Foe in foes_around(p.pos, p.r):
					if e.ai != "spitter" and e != boss:
						hurt_foe(e, 6.0, e.pos, 0.0, "hazard", false)
	pools = pools.filter(func(p: Dictionary) -> bool: return p.life > 0.0)


func _events_step(dt: float) -> void:
	var k := t / run_length
	if leg == 0 and past == 0.0 and t >= 5.0 and t - dt < 5.0:
		say(hero.name, "Space: %s. Q: %s, when the gold bar is full." % [hero.dash_name, hero.ult_name])
	if leg > 0 and done.is_empty() and t >= 5.0 and t - dt < 5.0 and not Deep.opened(leg).is_empty():
		say("New out here", "Cards may now hold " + ", ".join(Deep.opened(leg)))
	if not way_open:
		_elite_in -= dt
		_urn_in -= dt
	if _elite_in <= 0.0 and not way_open and boss == null and not lord_fights() and task.get("kind", "") != "hunt":
		_elite_in = (48.0 - 3.0 * late()) / pace * (0.7 if artifacts.has("bell") else 1.0) * Planets.OMENS[omen].get("elite", 1.0)
		var pool: Array = brood.waves.filter(func(w: Array) -> bool: return k >= w[1] and brood.foes[w[0]].speed > 0.0)
		var kind: String = pool[rng.randi() % pool.size()][0]
		var at := spawn_point(30.0)
		if at != Vector2.INF:
			var affix: String = Data.ELITES.keys()[rng.randi() % Data.ELITES.size()]
			spawn_foe(kind, at, affix)
			if leg >= 3 and rng.randf() < 0.14 * late() - 0.2:  # later, champions hunt in pairs
				var keys := Data.ELITES.keys().filter(func(a: String) -> bool: return a != affix)
				spawn_foe(brood.waves[0][0], world.push_out(at + Vector2(50, 30), 18.0), keys[rng.randi() % keys.size()])
			say("%s champion" % Data.ELITES[affix].name, "Break it for what it carries")
			sounds.append("roar")
	if _urn_in <= 0.0:
		_urn_in = 11.0 / pace
		if enemies.filter(func(e: Foe) -> bool: return e.ai == "none").size() < 4:
			for attempt in 12:
				var at := pos + Vector2.from_angle(rng.randf() * TAU) * (200.0 + rng.randf() * 320.0)
				if not world.blocked(at, 16.0) and world.reachable(at):
					spawn_foe("urn", at)
					break
	for s: Dictionary in shrines:
		if s.used:
			continue
		if pos.distance_to(s.pos) < 90.0:
			s.charge += dt
			if int(s.charge * 0.8) != int((s.charge - dt) * 0.8):  # the shrine is loud: things come looking
				for i in mini(5, 2 + int(t / 40.0 + late())):  # fewer in the first minutes, when there is little to meet them with
					var at := spawn_point(13.0)
					if at != Vector2.INF:
						spawn_foe(brood.waves[0][0], at)
			if s.charge >= 6.0 and choices.is_empty():
				s.used = true
				shrines_claimed += 1
				choice_kind = "boon"
				choices = [{"type": "boon", "id": "might", "lvl": 1}, {"type": "boon", "id": "haste", "lvl": 1}, {"type": "boon", "id": "life", "lvl": 1}]
				sounds.append("chest")
		else:
			s.charge = maxf(0.0, s.charge - dt)


var _ticks := 0
var _about := 0  # foes near the hero, counted twice a second
var _look_in := 0.0


var _tiles := {}  # square -> the foes that cover any of it


## Every foe goes into each square it covers, so a foe has to look into one square only.
func _sort_crowd() -> void:
	_tiles.clear()
	for e in enemies:
		if e == boss:
			continue
		var reach := e.r + 7.0  # they move a little before the last of them has looked
		for i in range(floori((e.pos.x - reach) / TILE), floori((e.pos.x + reach) / TILE) + 1):
			for j in range(floori((e.pos.y - reach) / TILE), floori((e.pos.y + reach) / TILE) + 1):
				var key := Vector2i(i, j)
				if _tiles.has(key):
					_tiles[key].append(e)
				else:
					_tiles[key] = [e]


## Keeps a crowd from standing in one spot: pushes a foe off those it stands on.
func _spread(e: Foe) -> void:
	var at := e.pos
	var push := Vector2.ZERO
	for o: Foe in _tiles.get(Vector2i(floori(at.x / TILE), floori(at.y / TILE)), []):
		var away := at - o.pos
		if absf(away.x) >= o.r or absf(away.y) >= o.r or o == e or o.hp <= 0.0:
			continue
		var d := away.length()
		if d < o.r and d > 0.0:
			push += away * ((e.r + o.r - d) * 0.28 / d)
	e.pos += push


func step(dt: float, move: Vector2) -> void:
	sounds.clear()
	if ended:
		tick_effects(dt)
		if won and not way_open:  # the journey's last tyrant leaves nowhere to go, but what lies there still comes
			_pickups_step(dt)
		return
	if not choices.is_empty():
		return
	t += dt
	var from := pos
	_move_player(dt, move)
	var moved := pos.distance_to(from)
	_dash_step(dt)
	_wild_begin(dt)
	_gale_step(dt)
	_look_round()
	chill = maxf(0.0, chill - dt * (1.0 + 0.25 * perks.get("footing", 0)))
	freeze_t = maxf(0.0, freeze_t - dt)
	overdrive_t = maxf(0.0, overdrive_t - dt)
	bastion_t = maxf(0.0, bastion_t - dt)
	portal_cd = maxf(0.0, portal_cd - dt)
	inv = maxf(0.0, inv - dt)
	hurt = maxf(0.0, hurt - dt)
	shield = maxf(0.0, shield - dt)
	hp = minf(max_hp, hp + regen * mending() * idle_mend() * dt)
	untouched += dt
	best_untouched = maxf(best_untouched, untouched)
	_flow_in -= dt
	if _flow_in <= 0.0 and world.flowed():
		_flow_in = 0.25
		world.flow_from(pos)
	world.flow_work(ceili(world.cells() * dt / 0.24))  # the whole map before the next one is due, at any step rate

	_spawn_step(dt)
	_events_step(dt)
	_formation_step(dt)
	_rebuild_grid()
	_finds_step(dt)
	_goal_step(dt)
	if ended:
		return
	_zones_step(dt)
	_hero_step(dt, moved)
	if ended:
		return
	_arsenal_step(dt)
	if ended:
		return
	var haste := (2.0 if overdrive_t > 0.0 else 1.0) * (1.0 + Data.HERO.flow_each * flow) * (1.3 if artifacts.has("ledger") and hp < max_hp * 0.5 else 1.0) * _haste_more() * (0.65 if inked > 0.0 else 1.0)
	for w: Dictionary in weapons:
		var before: float = w.t
		_weapon_step(w, dt * haste)
		if w.t > before and w.id in hero.signature and t - pose_at > 0.4:  # the hero strikes a pose with their own weapon
			var target := nearest(pos, 420.0)
			pose_at = t
			pose_aim = (aim_at - pos).angle() if manual else w.get("aim", (target.pos - pos).angle() if target != null else face)
		if ended:
			return
	_mines_step(dt)
	if ended:
		return

	_ticks += 1
	if _ticks % 2 == 1:  # half of them look at it now, the other half in the next step
		_sort_crowd()
	var turn := 0
	var back_left := 4
	for e: Foe in enemies.duplicate():
		if e.hp <= 0.0:
			continue
		e.flash = maxf(0.0, e.flash - dt)
		e.slow = maxf(0.0, e.slow - dt)
		e.strike = maxf(0.0, e.strike - dt)
		e.warded = maxf(0.0, e.warded - dt)
		e.hasty = maxf(0.0, e.hasty - dt)
		e.lit = maxf(0.0, e.lit - dt)
		if e.venom > 0:
			_venom_step(e, dt)
			if ended:
				return
			if e.hp <= 0.0:
				continue
		var frozen := freeze_t > 0.0 and e != boss
		if e == boss:
			_boss_step(e, dt)
			if boss_attack == "maw" and e.wind > 0.0 and dash_t <= 0.0:
				pos = world.push_out(pos + (e.pos - pos).normalized() * 120.0 * dt, 12.0)
		elif e.asleep:
			if e.pos.distance_to(pos) < 120.0 and e != lord:
				e.asleep = false
				sounds.append("roar")
			continue
		elif not frozen:
			_foe_step(e, dt)
			if e.strain != "":
				_strain_step(e, dt)
		e.pos += e.knock * dt
		e.knock *= maxf(0.0, 1.0 - 10.0 * dt)
		if e != boss:
			if e.speed > 0.0:
				if turn % 2 == _ticks % 2:  # half the crowd each step, twice as hard
					_spread(e)
				turn += 1
			e.pos = e.pos.clamp(Vector2(40, 40), world.size - Vector2(40, 40)) if e.over else world.push_out(e.pos, minf(e.r, SLIM))  # rooted things too: belts and blows can shift them
			if absf(e.pos.x - pos.x) > 1250.0 or absf(e.pos.y - pos.y) > 950.0:
				if e.goal and e.speed == 0.0:
					continue  # it waits to be found
				if e.ai == "none" or (e.speed == 0.0 and e.elite == ""):
					e.hp = 0.0  # rooted things left far behind are simply gone
					continue
				if back_left <= 0:
					continue
				back_left -= 1
				var back := spawn_point(e.r)  # stragglers rejoin the fight, a few each step
				if back != Vector2.INF:
					e.pos = back
					e.dash = 0.0
					e.wind = 0.0
		else:  # huge, but its heart never sinks into a wall or a pit
			e.pos = (e.pos if boss_id == "kraken" else world.push_out(e.pos, 24.0)).clamp(Vector2(60, 60), world.size - Vector2(60, 60))
		if e.dmg > 0.0 and not e.meek and not frozen and (e != lord or lord_lift == 0.0) and e.pos.distance_to(pos) < e.r + 10.0:
			var whole := hp
			hurt_player(e.dmg, e.kind)
			if e == lord:
				lord_shy = 1.1
			if hp < whole and brood.foes.get(e.kind, {}).get("strain", "") == "chilling":
				chill = maxf(chill, 1.4)
		if ended:
			return

	for s: Dictionary in shots:
		s.pos += s.vel * dt
		s.life -= dt
		if s.kind == "chakram":  # out, then home
			s.vel += (pos - s.pos).normalized() * 1500.0 * dt
			s.again -= dt
			if s.again <= 0.0:
				s.again = 0.35
				s.hits.clear()
		if s.kind == "rebound":
			_bounce(s, dt)
		if s.kind == "star" or s.kind == "hornet":
			var goal := nearest(s.pos, 260.0)
			if goal != null:
				s.a = rotate_toward(s.a, (goal.pos - s.pos).angle(), 7.0 * dt)
				s.vel = Vector2.from_angle(s.a) * (430.0 if s.kind == "star" else 350.0)
		if s.pierce < 90 and world.in_wall(s.pos):
			s.life = 0.0
			_sparks(s.pos, 3, 30.0, 60.0, 0.2, "cyan")
			continue
		for e: Foe in foes_around(s.pos, s.r):
			if s.pierce <= 0:
				break
			if s.hits.has(e):
				continue
			s.hits[e] = true
			s.pierce -= 1
			if s.slow > 0.0:
				e.slow = s.slow
			if s.kind == "needle":
				_infect(e, 1)
			_sparks(s.pos, 3, 40.0, 80.0, 0.18, s.tint)
			hurt_foe(e, s.dmg, s.pos - s.vel * 0.05, 4.0 if s.kind == "bolt" else 10.0, s.source)
			if ended:
				return
	shots = shots.filter(func(s: Dictionary) -> bool: return s.life > 0.0 and s.pierce > 0)

	_loose()
	while not bursts.is_empty():
		_blast(bursts.pop_back(), 80.0 * area, 40.0 * dmg_mul, 20.0, "void", "voidborn")
		if ended:
			return
	for a: Dictionary in patches:
		a.life -= dt
		a.tick -= dt
		if a.tick <= 0.0:
			a.tick = 0.4
			for e: Foe in foes_around(a.pos, a.r):
				hurt_foe(e, a.dot, e.pos, 0.0, a.source, false)  # from underfoot, so no shield stops it
				if ended:
					return
	patches = patches.filter(func(a: Dictionary) -> bool: return a.life > 0.0)

	for s: Dictionary in foe_shots:
		if freeze_t > 0.0 and not s.boss:
			continue
		if s.has("curl"):
			s.vel = s.vel.rotated(s.curl * dt)
			s.curl *= 1.0 - 0.6 * dt
		elif s.has("back"):
			s.vel -= s.back * dt
		if s.has("round"):
			s.a += s.turn * dt * 60.0 / maxf(60.0, s.far * 0.5)
			s.far += s.grow * dt
			s.pos = s.round + Vector2.from_angle(s.a) * s.far
		s.pos += s.vel * dt
		s.life -= dt
		if world.in_wall(s.pos) and not s.boss:
			s.life = 0.0
		if s.pos.distance_to(pos) < 16.0:
			s.life = 0.0
			if s.chill and dash_t <= 0.0:
				chill = 1.6
			hurt_player(s.dmg, "boss shot" if boss != null else "shot")
			if ended:
				return
	foe_shots = foe_shots.filter(func(s: Dictionary) -> bool: return s.life > 0.0)

	_pools_step(dt)
	if ended:
		return
	_hazards_step(dt)
	if ended:
		return
	enemies = enemies.filter(func(e: Foe) -> bool: return e.hp > 0.0)
	_pickups_step(dt)
	tick_effects(dt)
	if choices.is_empty() and not ended:  # a bomb can fell the boss among the pickups
		settle()


func _hazards_step(dt: float) -> void:
	for h: Dictionary in hazards:
		if h.owner != null and h.owner.hp <= 0.0 and not (h.owner.ai == "cinder" and h.owner.wind <= 0.0):
			h.gone = true  # killing the one who makes it cancels it
		if freeze_t > 0.0 and h.owner != null and h.owner != boss:
			continue
		h.t += dt
		if h.type == "beam" and h.owner != null:  # the warning walks with it too
			h.pos = h.owner.pos
		if h.gone or h.done or h.t < h.warn:
			continue
		if h.has("vel"):
			_glide(h, dt)
		var live: bool = h.dur > 0.0
		if live:
			if h.t > h.warn + h.dur:
				h.done = true
				continue
		else:
			h.done = true
			sounds.append("slam")
		if h.spawn != "":
			if pos.distance_to(h.pos) > 60.0 and not world.blocked(h.pos, 13.0):
				spawn_foe(h.spawn, h.pos, h.get("elite", ""))
		elif not h.friendly and inside_hazard(h, pos, 6.0):
			hurt_player(h.dmg, "%s %s" % [h.owner.kind if h.owner != null else "ground", h.type])
			if ended:
				return
		if h.foe_dmg > 0.0 and not live:
			for e: Foe in enemies.duplicate():
				if e.hp > 0.0 and e != h.owner and (e != boss or h.friendly) and inside_hazard(h, e.pos, e.r):
					hurt_foe(e, h.foe_dmg, h.pos, 8.0, h.get("source", "hazard"))
					if ended:
						return
		if h.pool != "":
			pools.append({"kind": h.pool, "pos": h.pos, "r": h.r * 0.75, "life": 3.5, "tick": 0.0})
		if h.has("burn"):
			patches.append({"pos": h.pos, "r": h.r * 0.8, "dot": h.burn, "life": 2.0 * duration, "tick": 0.4, "source": h.source})
	hazards = hazards.filter(func(h: Dictionary) -> bool: return not h.gone and h.t < h.warn + h.dur + 0.3)


func _pickups_step(dt: float) -> void:
	var got := false
	for g: Dictionary in gems:
		var d: Vector2 = pos - g.pos
		var dist := d.length()
		var object: bool = g.has("chest") or g.has("power") or g.has("relic")
		if object and not g.has("laid"):  # a champion can fall over water or inside a rock: its chest must not stay there
			g.laid = true
			if g.fly == 0.0:
				g.pos = world.landing(g.pos)
			d = pos - g.pos
			dist = d.length()
		if g.fly == 0.0 and dist < (OBJECT_REACH if object else pull):
			g.fly = 180.0
		if g.fly > 0.0:
			g.fly += 900.0 * dt
			# from far off it comes fast and slows down in sight, so that it is seen to arrive
			g.pos += d.normalized() * minf(dist, (minf(g.fly, 900.0 + 2.0 * dist) if g.has("home") else g.fly) * dt)
		if dist < 18.0:
			g.gone = true
			got = true
			if g.has("chest"):
				chests_waiting += chest_worth()
			elif g.has("power"):
				power(g.power, g.has("home"))
			elif g.has("relic"):
				relics_waiting += 1
			elif g.has("mote"):
				motes += g.mote
				sounds.append("frag")
			elif g.heal > 0.0:
				hp = minf(max_hp, hp + g.heal * mending())
				sounds.append("heal")
			else:
				learn(g.v)
				chart += 1 if hero_id == "aster" and chart < Data.HERO.chart * 2 else 0
				sounds.append("frag")
	if got:
		gems = gems.filter(func(g: Dictionary) -> bool: return not g.has("gone"))


func _spawn_step(dt: float) -> void:
	if way_open:  # only what an unfinished find calls for
		if events.any(func(e: Dictionary) -> bool: return e.kind == "flower" and e.state == "on"):
			_spawn += 0.9 * dt
			if _spawn >= 1.0 and enemies.size() < 30:
				_spawn = 0.0
				var at := spawn_point(14.0)
				if at != Vector2.INF:
					spawn_foe(brood.waves[0][0], at)
		return
	var k: float = t / run_length
	_tyrant_in = maxf(0.0, _tyrant_in - dt) if _tyrant_in > 0.0 else _tyrant_in
	if boss == null and (k >= 1.0 if task.is_empty() else task.kind == "boss" and _tyrant_in == 0.0):  # its guard has to fall first
		spawn_boss()
		return
	for w: Array in brood.waves:
		if w[1] > 0.0 and not _seen.has(w[0]) and k >= w[1]:
			_seen[w[0]] = true
			if not _greeted.has(brood.foes[w[0]].name):
				_greeted[brood.foes[w[0]].name] = true
				say("%s joins the hunt" % brood.foes[w[0]].name, brood.foes[w[0]].desc)
			_spawn += 1.0
			_next_kind = w[0]
	var far := over.x + over.y * minf(1.0, k)  # the hunt grows over a planet, not over each level
	var rate: float = lerpf(press().spawn[0], press().spawn[1], pow(far, 1.35)) * brood.rate
	if not task.is_empty():
		rate *= (0.7 + 0.5 * minf(1.0, k * 1.6)) * Planets.OMENS[omen].get("spawn", 1.0)
		# a level that drags on empties out: no farming it, and a way through for whoever is stuck. Not while it is foes that are asked for: then more come
		rate *= (maxf(1.0, 0.5 + 0.5 * k) if counting() else clampf(2.0 - k, 0.15, 1.0)) * (0.75 if task.kind == "vault" else 1.0)
	rate *= _pressure(k) * (1.0 + 0.05 * _hour())
	_look_in -= dt
	if _look_in <= 0.0:
		_look_in = 0.5
		_about = enemies.filter(func(e: Foe) -> bool: return e.speed > 0.0 and not e.asleep and e.pos.distance_to(pos) < 720.0).size()
	if not task.is_empty() and t > 5.0 and (leg > 0 or counting()) and (k < 1.6 or counting()) and _about < 4.0 + 1.2 * _hour() + maxf(0.0, leg - 7.0):  # nobody stands about waiting for something to happen. The first planet stays gentle
		rate = maxf(rate, 3.0 + 1.0 * _hour() + maxf(0.0, leg - 7.0))
	if boss != null:
		rate = 0.6
	elif lord_fights():
		rate *= 0.55
	_spawn += rate * dt
	while _spawn >= 1.0:
		_spawn -= 1.0
		if enemies.size() >= Data.TUNE.enemy_cap:
			continue
		var pool: Array = brood.waves.filter(func(w: Array) -> bool: return k >= w[1] and (boss == null or w[1] == 0.0))
		pool = pool.map(func(w: Array) -> Array: return [w[0], w[1], w[2] * (1.0 + 0.09 * _hour() if w[0] != brood.waves[0][0] else 1.0)])  # ever fewer of the plain ones
		var total := 0.0
		for w: Array in pool:
			total += w[2]
		var roll := rng.randf() * total
		var kind: String = pool[0][0]
		for w: Array in pool:
			roll -= w[2]
			if roll <= 0.0:
				kind = w[0]
				break
		if _next_kind != "":
			kind = _next_kind
			_next_kind = ""
		var at := spawn_point(brood.foes[kind].r)
		if at != Vector2.INF:
			spawn_foe(kind, at)
