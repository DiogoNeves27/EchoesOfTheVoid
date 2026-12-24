extends SceneTree
## Rule checks and whole runs, no window.  godot --headless --path . --script res://tools/test_sim.gd [-- --seeds=1,2,3]

var _fails := 0
var _passes := 0
var _world: World


func _check(ok: bool, what: String, detail: String = "") -> void:
	if ok:
		_passes += 1
	else:
		_fails += 1
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


## Part of the checks, so that several can run side by side: --slice=0/4 is the first of four.
func _share(jobs: Array) -> void:
	var at := 0
	var of := 1
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--slice="):
			at = a.get_slice("=", 1).get_slice("/", 0).to_int()
			of = a.get_slice("/", 1).to_int()
	for i in jobs.size():
		if i % of == at:
			jobs[i].call()


func _sim(perks: Dictionary = {}) -> Sim:
	var s := Sim.new(_world, perks, 5)
	s.enemies.clear()
	s.events = []
	s._formation_in = 1.0e6
	s.inv = 0.0
	return s


var by_hand := false  # --aim: the bot aims like a hand on a mouse


func _initialize() -> void:
	_world = World.new()
	var from := 0
	var to := 7
	var rules := true
	var part := ""  # "bosses" or "rest", to run the rule checks side by side
	var seeds := [1, 2, 3, 4, 5]
	var hero := "wanderer"
	var bought := 0.0  # how much of the Sanctum the bot has behind it
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--seeds="):
			seeds = Array(a.get_slice("=", 1).split(",")).map(func(x: String) -> int: return x.to_int())
		elif a.begins_with("--from="):
			from = a.get_slice("=", 1).to_int()
		elif a.begins_with("--to="):
			to = a.get_slice("=", 1).to_int()
		elif a.begins_with("--hero="):
			hero = a.get_slice("=", 1)
		elif a.begins_with("--sanctum="):
			bought = a.get_slice("=", 1).to_float()
		elif a == "--aim":
			by_hand = true
		elif a == "--runs":
			rules = false
		elif a == "--rules":
			seeds = []
		elif a.begins_with("--part="):
			seeds = []
			part = a.get_slice("=", 1)
	if not rules:
		for p: Dictionary in Data.PERKS:
			_perks[p.id] = floori(p.max * bought + 0.5) if bought > 0.0 else 0
		_runs(seeds, {"hero": hero}, from, to)
		return
	var jobs: Array = []
	if part != "rest":
		jobs.append_array(Data.STAGES.map(func(st: Dictionary) -> Callable: return _bosses.bind(st)))
	if part != "bosses":
		jobs.append_array(Data.STAGES.map(func(st: Dictionary) -> Callable: return _creatures.bind(st)))
		jobs.append_array(Data.STAGES.map(func(st: Dictionary) -> Callable: return _stage_maps.bind(st)))
		jobs.append_array([_content, _weapons, _foes, _support, _shards_on_boss, _builds, _mechanics, _map, _heroes, _review_fixes, _bomb_victory, _ground, _saves])
	_share(jobs)
	_runs(seeds, {"hero": hero}, from, to)


## Whole journeys by the bot. --from=N starts in world N (0..7) with the build of someone who got that far, so worlds can be tried side by side.
func _runs(seeds: Array, opts: Dictionary, from: int, to: int) -> void:
	for s: int in seeds:
		_journey(s, opts, from, to)
	print("RESULT  passed=%d failed=%d" % [_passes, _fails])
	quit(0 if _fails == 0 else 1)


var _perks := {}
const ARRIVES := [1, 12, 20, 24, 29, 34, 38, 42, 45, 48, 51, 54, 57, 60, 63, 66]  # the level a journey usually has on reaching each world
const CARDS := [0, 6, 16, 28, 44, 60, 80, 105, 122, 138, 154, 170, 186, 202, 218, 234]  # and the cards from chests, merchants and gifts


func _journey(seed_value: int, opts: Dictionary, from: int, to: int) -> void:
	var began := Time.get_ticks_msec()
	var sim := Sim.new(null, _perks, seed_value, opts)
	while sim.level < ARRIVES[from]:
		sim.xp = sim.need()
		sim.level_up()
		sim.choose(Bot.pick(sim))
	for i: int in CARDS[from]:
		sim.open_chest()
		sim.choose(Bot.pick(sim))
	for i in from:
		sim.bosses_felled.append(Data.STAGES[i].boss)
	sim.derive()
	sim.hp = sim.max_hp * (1.0 if from == 0 else 0.8)
	sim.leg = from
	for planet in range(from, to + 1):
		sim.land(planet)
		sim.hurt_by = {}
		sim.damage_by = {}
		while sim.phase == "path":
			while sim.settle():
				sim.choose(Bot.pick(sim))
			if sim.hp < sim.max_hp * 0.65:
				sim.sleep_over()
			var open := Planets.open(planet, sim.done)
			sim.go(open[0] if sim.hp > sim.max_hp * 0.45 else open[-1])  # a side road only in good health
			var came := "level %d hp %d/%d" % [sim.level, sim.hp, sim.max_hp]
			var info := _play(sim, 400.0, false)
			if not sim.ended:
				print("  STUCK at %s, goal %s, lord %s, errand %s" % [sim.pos, sim.goal_line(), [sim.lord.pos, sim.lord.hp, sim.lord.max_hp, sim.lord.asleep] if sim.lord != null else [], Bot.errand(sim)], " open ", sim.goals())
			print("  %d.%d %s (%s) seed %d: %s in %d s%s, came %s, left level %d hp %d/%d, %d kills, crowd %d, stuck %d, lowest %d%%" % [planet + 1, sim.level_i + 1, sim.task.id, sim.task.kind, seed_value,
				"cleared" if sim.won else ("FELL" if sim.ended else "TIMEOUT"), sim.t, ", boss %d s" % (sim.t - sim.boss_at) if sim.boss_at >= 0.0 else "", came, sim.level, sim.hp, sim.max_hp, sim.world_kills, info.peak, info.stuck, 100.0 * sim.lowest])
			if not sim.won:
				break
			if sim.planet_won() and not sim.journey_won():
				sim.rest()
				sim.choose(Bot.pick(sim))
			elif not sim.planet_won():
				sim.camp()
		var causes: Array = sim.hurt_by.keys()
		causes.sort_custom(func(p: String, q: String) -> bool: return sim.hurt_by[p] > sim.hurt_by[q])
		print("PLANET %d %s seed %d %s: %s at %s, level %d, hurt by %s" % [planet + 1, sim.stage.id, seed_value, sim.hero_id, "freed" if sim.silenced(planet) else "LOST", Ui.clock_text(sim.total()), sim.level, str(causes.slice(0, 5).map(func(c: String) -> String: return "%s %d" % [c, sim.hurt_by[c]]))])
		if not sim.silenced(planet):
			break
	print("JOURNEY seed %d %s: %d tyrants at %s, level %d, %d kills, relics %d, %s %s (%.0f s real)" % [seed_value, sim.hero_id, sim.bosses_felled.size() - from, Ui.clock_text(sim.total()),
		sim.level, sim.kills, sim.gold, str(sim.weapons.map(func(w: Dictionary) -> String: return "%s%d" % [w.id, w.lvl + sim.mastery.get(w.id, 0)])), str(sim.passives), (Time.get_ticks_msec() - began) / 1000.0])
	_check(sim.ended or sim.phase != "level", "journey %d finishes" % seed_value)


func _content() -> void:
	_check(Data.WEAPONS.size() == 72 and Data.EVOLUTIONS.size() == 36, "36 weapons and 36 evolutions")
	_check(Data.PASSIVES.size() == 36 and Data.STAGES.size() == 16 and Data.BOSSES.size() == 16 and Data.CHARACTERS.size() == 16, "36 disciplines, sixteen worlds, sixteen bosses, sixteen heroes")


func _creatures(st: Dictionary) -> void:
	var odd: Array = []
	var looks := {}
	for place in range(1, 61):
		var b := Brood.new(st, place)
		var same := Brood.new(st, place)
		if str(b.foes) != str(same.foes) or str(b.waves) != str(same.waves):
			odd.append("%d differs from itself" % place)
		var kinds := {}
		for w: Array in b.waves:
			kinds[w[0]] = true
			looks[str(b.foes[w[0]].look)] = true
		if kinds.size() != 5 or b.waves[0][1] != 0.0 or b.foes[b.waves[0][0]].get("heavy", false):
			odd.append("%d has waves %s" % [place, b.waves])
		for family: String in Data.FOES:
			if family == "urn" or not b.foes.has(family):
				continue
			var f: Dictionary = b.foes[family]
			for part: String in f.look.layers:
				if not ResourceLoader.exists("res://assets/art/part_%s_%s.png" % [part, f.look.size]):
					odd.append("%d lacks %s" % [place, part])
			var base: Dictionary = Data.FOES[family]
			if family != b.waves[0][0] and (f.hp * f.speed > base.hp * base.speed * (1.32 if f.get("strain", "") == "stoneskin" else 1.1) or f.hp < base.hp * 0.79 or f.hp > base.hp * 1.46):
				odd.append("%d has an unfair %s" % [place, family])
	_check(odd.is_empty(), "%s rolls sound creatures from 60 seeds" % st.id, str(odd.slice(0, 3)))
	_check(looks.size() > 150, "and they rarely repeat", "%d looks" % looks.size())


func _weapons() -> void:
	for id: String in Data.WEAPONS:
		if id in ["wake", "comet", "legion", "host", "posts", "cradle"]:  # these need a hero who moves, or time for servants: see test_journey.gd
			continue
		var sim := _sim()
		sim.god = true
		sim.weapons = [{"id": id, "lvl": Data.WEAPONS[id].max, "t": 0.0}]
		var target := sim.spawn_foe("sentinel", sim.pos + Vector2(90, 0))
		target.hp = 100000.0
		target.speed = 0.0
		target.cd = 1.0e9
		for i in 360:
			sim.t += 1.0 / 60.0
			sim._rebuild_grid()
			sim._weapon_step(sim.weapons[0], 1.0 / 60.0)
			for sh: Dictionary in sim.shots:
				sh.pos += sh.vel / 60.0
				sh.life -= 1.0 / 60.0
				for e: Sim.Foe in sim.foes_around(sh.pos, sh.r):
					if not sh.hits.has(e):
						sh.hits[e] = true
						sh.pierce -= 1
						sim.hurt_foe(e, sh.dmg, sh.pos, 0.0, sh.source)
			sim.shots = sim.shots.filter(func(x: Dictionary) -> bool: return x.life > 0.0 and x.pierce > 0)
			target.pos = sim.pos + Vector2(90, 0) if sim.mines.is_empty() else sim.mines[0].pos
			for p: Dictionary in sim.patches:
				p.life -= 1.0 / 60.0
			sim._mines_step(1.0 / 60.0)
			sim._hazards_step(1.0 / 60.0)
		_check(sim.damage_by.get(id, 0.0) > 0.0, "%s does damage" % Data.WEAPONS[id].name, "%.0f in 4 s" % sim.damage_by.get(id, 0.0))


func _run_for(sim: Sim, seconds: float) -> void:
	for i in int(seconds * 60.0):
		sim.step(1.0 / 60.0, Vector2.ZERO)


func _foes() -> void:
	for kind: String in Data.FOES:
		if Data.FOES[kind].ai in ["none", "warder"] or Brood.FAMILIES[kind].has("native"):  # the warder only shields others, checked below; the natives have test_wild.gd
			continue
		var sim := _sim()
		sim.weapons = []
		sim.t = 1.0
		var e := sim.spawn_foe(kind, sim.pos + Vector2(100 if kind in ["sentinel", "turret", "pod", "warder"] else 230, 0))
		e.cd = 0.0
		var charged := false
		var start := e.pos.distance_to(sim.pos)
		for i in 600:
			sim._spawn = 0.0
			sim.step(1.0 / 60.0, Vector2.ZERO)
			charged = charged or e.wind > 0.0 or e.dash > 0.0
		_check(sim.hp < sim.max_hp, "%s can hurt the Wanderer" % Data.FOES[kind].name, "hp %.0f, started %.0f away" % [sim.hp, start])
		if not Data.FOES[kind].ai in ["chase", "weave", "hound", "pod"]:
			_check(charged, "%s warns before attacking" % Data.FOES[kind].name)


func _support() -> void:
	var sim := _sim()
	sim.weapons = []
	sim.god = true
	sim.spawn_foe("warder", sim.pos + Vector2(220, 0))
	var ward := sim.spawn_foe("crawler", sim.pos + Vector2(230, 40))
	_run_for(sim, 0.2)
	_check(ward.warded > 0.0, "a warder shields those beside it")


func _bosses(st: Dictionary) -> void:
	var world := World.new(st.id)
	var sim := Sim.new(world, {}, 5)
	sim.enemies.clear()
	sim.weapons = []
	sim.god = true
	sim.t = sim.run_length
	sim.spawn_boss()
	var seen := {}
	var named := {}
	var hurt := {}
	for phase in [1, 2, 3]:
		sim.boss.hp = sim.boss.max_hp * [1.0, 0.6, 0.2][phase - 1]
		for i in 60 * 40:
			sim.step(1.0 / 60.0, Vector2.ZERO)
			if not sim.choices.is_empty():
				sim.choose(0)
			sim.weapons = []
			if sim.boss_attack != "":
				seen[sim.boss_attack] = true
		_check(sim.boss_phase == phase, "%s reaches phase %d" % [Data.BOSSES[st.boss].name, phase])
	for n: int in sim.boss_plan:
		_check(sim.boss_plan[n][0] == Data.BOSSES[st.boss].phases[n][0], "%s opens phase %d with its signature" % [Data.BOSSES[st.boss].name, n])
		for a: String in sim.boss_plan[n]:
			named[a] = true
	_check(named.keys().all(func(a: String) -> bool: return seen.has(a)), "%s uses every attack of its plan" % Data.BOSSES[st.boss].name, str(seen.keys()))
	sim.god = false
	sim.hurt_by = {}
	for i in 60 * 30:
		if not sim.choices.is_empty():
			sim.choose(0)
		sim.hp = sim.max_hp  # a level-up rebuilds the health bar, so keep topping it up
		sim.weapons = []
		sim.boss.hp = sim.boss.max_hp * 0.2
		sim.step(1.0 / 60.0, Vector2.ZERO)
	var taken: float = sim.hurt_by.values().reduce(func(a: float, b: float) -> float: return a + b, 0.0)
	_check(taken > 0.0, "%s can hurt someone who stands still" % Data.BOSSES[st.boss].name, "%.0f damage in 30 s" % taken)
	sim.boss.pos = sim.pos + Vector2(100, 0)
	sim.hurt_foe(sim.boss, 1.0e9, sim.pos, 0.0, "test")
	_check(sim.ended and sim.won and sim.gold >= 20, "felling %s wins and pays relics" % Data.BOSSES[st.boss].name, "gold %d" % sim.gold)


func _mechanics() -> void:
	var sim := _sim()
	sim.weapons = []
	sim.hurt_player(10.0)
	var full := sim.hp
	sim.inv = 0.0
	sim.dash()
	sim.hurt_player(10.0)
	_check(sim.hp == full and sim.dash_cd > 0.0, "the dash passes through harm")
	var from := sim.pos
	_run_for(sim, 0.18)
	_check(sim.pos.distance_to(from) > 100.0, "the dash covers ground", "%.0f" % sim.pos.distance_to(from))
	for id: String in Data.CHARACTERS:
		var h := Sim.new(_world, {}, 5, {"hero": id})
		h.reso = 100.0
		h.unleash()
		_check(h.reso == 0.0 and h.weapon(Data.CHARACTERS[id].weapon).lvl == 1, "%s starts armed and uses an ultimate" % Data.CHARACTERS[id].name)
	for id: String in Data.POWERS:
		var h := _sim()
		h.weapons = []
		h.hp = 10.0
		var foe := h.spawn_foe("sentinel", h.pos + Vector2(200, 0))
		foe.hp = 100000.0
		h.gems.append({"pos": h.pos + Vector2(900, 0), "v": 1, "heal": 0.0, "fly": 0.0})
		h.power(id)
		var ok: bool = {"magnet": h.gems[0].fly > 0.0, "bomb": foe.hp < 100000.0, "freeze": h.freeze_t > 0.0, "overdrive": h.overdrive_t > 0.0, "heal": h.hp > 10.0}[id]
		_check(ok, "%s power works" % id)
	for affix: String in Data.ELITES:
		var h := _sim()
		h.weapons = []
		h.god = true
		var e := h.spawn_foe("stalker", h.pos + Vector2(200, 0), affix)
		h.hurt_foe(e, 1.0e9, h.pos, 0.0, "test")
		_check(h.elite_kills == 1 and h.gems.any(func(g: Dictionary) -> bool: return g.has("chest")), "%s champion leaves a chest" % affix)
	var c := _sim()
	c.weapons = [{"id": "arc", "lvl": 1, "t": 0.0}]
	c.open_chest()
	_check(c.choice_kind == "chest" and not c.choices.is_empty(), "a chest offers upgrades")
	c.choose(0)
	var r := _sim()
	r.xp = r.need()
	r.level_up()
	var rerolls := r.rerolls
	r.reroll()
	_check(r.rerolls == rerolls - 1 and r.choices.size() == 3, "reroll redraws")
	var gone: String = r.choices[0].id
	_check(r.banish(0) and not r.options().any(func(o: Dictionary) -> bool: return o.id == gone), "banish removes a card for the run", gone)
	var sh := _sim()
	sh.weapons = []
	sh.god = true
	sh.pos = sh.shrines[0].pos
	for i in 60 * 7:
		sh.enemies.clear()
		sh.step(1.0 / 60.0, Vector2.ZERO)
		if not sh.choices.is_empty():
			break
	_check(sh.choice_kind == "boon" and sh.shrines_claimed == 1, "holding a shrine grants a boon")
	var dmg := sh.dmg_mul
	sh.choose(0)
	_check(sh.dmg_mul > dmg, "the boon lasts", "%.2f" % sh.dmg_mul)


func _hero(id: String, world: World = _world) -> Sim:
	var s := Sim.new(world, {}, 5, {"hero": id})
	s.enemies.clear()
	s.events = []
	s._formation_in = 1.0e6
	s.inv = 0.0
	s.weapons = []
	s._spawn = -1000.0
	return s


func _tough(s: Sim, kind: String, at: Vector2) -> SimCore.Foe:
	var e := s.spawn_foe(kind, at)
	e.hp = 1.0e6
	e.max_hp = e.hp
	e.speed = 0.0
	return e


func _heroes() -> void:
	for id: String in Data.CHARACTERS:  # each strikes a pose with the weapon they came with
		var h := _hero(id)
		h.weapons = [{"id": Data.CHARACTERS[id].weapon, "lvl": 1, "t": 0.1}]
		h.god = true
		_tough(h, "sentinel", h.pos + Vector2(70, 0))
		for i in 180:
			h.step(1.0 / 60.0, Vector2.from_angle(i * 0.05) if id == "sable" else Vector2.ZERO)
		_check(h.pose_at > 0.0, "%s strikes with their own weapon" % id)
	# the Wanderer cuts and flows
	var w := _hero("wanderer")
	w.face = 0.0
	var a := _tough(w, "crawler", w.pos + Vector2(60, 0))
	var b := _tough(w, "crawler", w.pos + Vector2(110, 10))
	var clear := _tough(w, "crawler", w.pos + Vector2(60, 160))
	w.god = true
	w.dash()
	var full := w.dash_cd
	_run_for(w, 0.2)
	_check(a.hp < a.max_hp and b.hp < b.max_hp and clear.hp == clear.max_hp, "the Wanderer cuts only what the dash passes through")
	_check(absf(a.max_hp - a.hp - Data.HERO.cut) < 0.1, "and cuts each foe once", "%.0f" % (a.max_hp - a.hp))
	_check(w.flow == 2 and w.dash_cd < full - 0.2 - Data.HERO.cut_refund, "each cut builds Flow and hastens the dash", "%d, %.2f" % [w.flow, w.dash_cd])
	_run_for(w, 4.2)
	_check(w.flow == 0 and w.dashes == 1, "Flow fades and the dash returns")
	# Aster blinks
	var s := _hero("aster")
	s.face = 0.0
	var from := s.pos
	var held := _tough(s, "crawler", s.pos + Vector2(20, 30))
	s.dash()
	s.step(1.0 / 60.0, Vector2.ZERO)
	_check(s.pos.distance_to(from) > 150.0 and s.rifts.size() == 1, "Aster blinks and leaves a rift", "%.0f" % s.pos.distance_to(from))
	_check(held.slow > 0.0, "the rift slows")
	_run_for(s, 1.3)
	_check(held.hp < held.max_hp and s.rifts.is_empty(), "then bursts")
	var bad := 0
	for id: String in ["ruins", "ember", "rift", "bloom", "city", "tide", "dunes"]:
		var land := World.new(id, 7)
		var rnd := RandomNumberGenerator.new()
		rnd.seed = 9
		for i in 60:
			var at := Vector2(rnd.randf() * land.size.x, rnd.randf() * land.size.y)
			var x := _hero("aster", land)
			if land.blocked(at, 12.0) or not land.reachable(at):
				continue
			x.pos = at
			x.dash_dir = Vector2.from_angle(rnd.randf() * TAU)
			var to := x.blink_spot()
			if land.blocked(to, 11.9) or not land.reachable(to):
				bad += 1
	_check(bad == 0, "a blink never lands in a wall, a pit or a dead end", str(bad))
	s.chart = Data.HERO.chart
	s.shots.clear()
	s.step(1.0 / 60.0, Vector2.ZERO)
	_check(s.shots.filter(func(x: Dictionary) -> bool: return x.kind == "star").size() == 6 and s.chart == 0, "enough fragments release six stars")
	s.shots.clear()
	held.hp = held.max_hp
	s.reso = 100.0
	s.unleash()
	_run_for(s, 3.0)
	_check(held.hp == held.max_hp and s.freeze_t > 0.0, "Stasis holds first")
	_run_for(s, 0.8)
	_check(held.max_hp - held.hp >= Data.HERO.shatter, "and shatters at the end", "%.0f" % (held.max_hp - held.hp))
	# Brann
	var r := _hero("brann")
	r.face = 0.0
	var near := _tough(r, "crawler", r.pos + Vector2(70, 0))
	near.speed = 1.0
	r.dash()
	_run_for(r, 0.25)
	_check(near.hp < near.max_hp and r.mines.size() == 1, "Brann rams and leaves a mine")
	r = _hero("brann")
	near = _tough(r, "crawler", r.pos + Vector2(110, 0))
	var plate := r.plate
	r.hurt_player(1.0)
	_check(r.hp == r.max_hp and r.plate < plate, "plating takes the hit first")
	r.inv = 0.0
	r.hurt_player(40.0)
	_check(r.plate == 0.0 and r.hp < r.max_hp, "what it cannot hold gets through")
	r.step(1.0 / 60.0, Vector2.ZERO)
	_check(near.hp < near.max_hp, "breaking plate blasts")
	_run_for(r, Data.HERO.plate_rest + 3.0)
	_check(absf(r.plate - r.plate_max()) < 0.1, "and mends when left alone")
	near.hp = near.max_hp
	r.reso = 100.0
	r.unleash()
	var health := r.hp
	_run_for(r, 2.0)
	r.inv = 0.0
	r.hurt_player(50.0)
	_check(r.hp >= health and near.max_hp - near.hp > Data.HERO.quake * 2.5, "Bastion shrugs off harm and shakes the ground")
	# Nyx
	var n := _hero("nyx")
	near = _tough(n, "crawler", n.pos + Vector2(120, 0))
	_run_for(n, 3.0)
	_check(near.hp == near.max_hp and n.charge == 0.0, "standing still, Nyx builds nothing")
	n.dash()
	_run_for(n, 0.2)
	n.dash()
	_check(n.dashes == 0, "Nyx has two dashes in a row")
	n.dash()
	_check(n.dash_t <= 0.18 and n.dashes == 0, "but not three")
	_run_for(n, 4.2)
	_check(n.dashes == 2, "both come back")
	n.charge = 1.0
	near.pos = n.pos + Vector2(100, 0)
	n.step(1.0 / 60.0, Vector2.RIGHT)
	_check(near.hp < near.max_hp and n.charge < 0.1, "static leaps to the nearest foe")
	near.hp = near.max_hp
	n.god = true
	n.reso = 100.0
	n.unleash()
	_run_for(n, 2.0)
	_check(near.max_hp - near.hp > Data.HERO.storm_hit * 5.0 and n.reso < 1.0, "Stormfront strikes again and again")


func _review_fixes() -> void:
	var world := World.new("ember")
	var sim := Sim.new(world, {}, 5)
	sim.enemies.clear()
	sim.weapons = []
	sim.god = true
	sim.spawn_boss()
	sim.boss_frozen = 0.0
	sim.boss_attack = "sweep"
	sim.boss_phase = 2
	sim.boss.hp = sim.boss.max_hp * 0.5
	sim._boss_attack(sim.boss)
	for i in 30:
		sim.step(1.0 / 60.0, Vector2.ZERO)
	var beams := sim.hazards.filter(func(h: Dictionary) -> bool: return h.type == "beam")
	_check(not beams.is_empty() and beams.all(func(h: Dictionary) -> bool: return h.t < h.warn and h.pos.distance_to(sim.boss.pos) < 2.0), "a beam's warning stays on the boss that will fire it")
	var over := _sim()
	over.shrines[0].charge = 5.99
	over.pos = over.shrines[0].pos
	over.hp = 1.0
	over.weapons = []
	var foe := over.spawn_foe("crawler", over.pos)
	foe.dmg = 50.0
	over.step(1.0 / 60.0, Vector2.ZERO)
	_check(over.ended and over.choices.is_empty(), "dying as a shrine answers opens no cards", "ended %s cards %d" % [over.ended, over.choices.size()])
	var taken := []
	for facing: float in [0.0, PI]:
		var s := _sim()
		s.weapons = [{"id": "chain", "lvl": 1, "t": 0.0}]
		var m := s.spawn_foe("mauler", s.pos + Vector2(100, 0))
		m.dir = Vector2.from_angle(facing)
		s._rebuild_grid()
		s._weapon_step(s.weapons[0], 0.01)
		taken.append(m.max_hp - m.hp)
	_check(taken[0] > taken[1] * 2.0, "the mauler's shield stops lightning only from the front", str(taken))
	var c := _sim()
	c.weapons = []
	c.god = true
	var fuse := c.spawn_foe("cinder", c.pos + Vector2(40, 0), "swift")
	_run_for(c, 1.5)
	_check(fuse.hp <= 0.0 and (c.chests_waiting > 0 or c.choice_kind == "chest" or c.gems.any(func(g: Dictionary) -> bool: return g.has("chest"))), "a champion that bursts itself still leaves its chest")
	var burnt := _sim()
	burnt.weapons = []
	burnt.enemies.clear()
	var m := burnt.spawn_foe("mauler", burnt.pos + Vector2(150, 0))
	m.speed = 0.0
	burnt.freeze_t = 9.0
	m.dir = Vector2.RIGHT
	burnt._rebuild_grid()
	burnt.patches.append({"pos": m.pos, "r": 60.0, "dot": 10.0, "life": 1.0, "tick": 0.0, "source": "nova"})
	burnt.step(1.0 / 60.0, Vector2.ZERO)
	_check(absf(m.max_hp - m.hp - 10.0) < 0.01 and m.flash == 0.0, "burning ground passes a shield and does not flash its victim", "took %.1f, flash %.2f" % [m.max_hp - m.hp, m.flash])
	var full := _sim()
	full.gems = []
	for i in 350:
		full.gems.append({"pos": full.pos, "v": 1, "heal": 0.0, "fly": 0.0, "loot": true})
	full.gems[0].gone = true
	full._drop_gem(full.pos, 5)
	_check(full.gems[0].v == 1 and full.gems[1].v == 6, "a merged fragment never joins one already collected")
	for n in ["music_run", "music_boss"]:
		var stream := Sfx.looped(n)
		_check(absf(stream.loop_end / float(stream.mix_rate) - stream.get_length()) < 0.05, "%s plays to its end before looping" % n, "%.1f of %.1f s" % [stream.loop_end / float(stream.mix_rate), stream.get_length()])


func _bomb_victory() -> void:
	var sim := _sim()
	sim.weapons = []
	sim.spawn_boss()
	sim.boss_frozen = 0.0
	sim.boss.pos = sim.pos + Vector2(200, 0)
	sim.boss.hp = 1.0
	sim.boss_phase = 3  # or the phase change would shield it for a moment
	sim.xp = sim.need()
	sim.gems.append({"pos": sim.pos, "v": 0, "heal": 0.0, "fly": 1.0, "power": "bomb"})
	sim.step(1.0 / 60.0, Vector2.ZERO)
	_check(sim.won and sim.choices.is_empty(), "a bomb that fells the boss opens no upgrade cards", "won %s, cards %d" % [sim.won, sim.choices.size()])


func _ground() -> void:
	var land := World.new("city")
	var lane: Dictionary = land.zones.filter(func(z: Dictionary) -> bool: return z.kind == "lane" and z.rect.size.y > z.rect.size.x)[0]
	var hit := {}
	for spot: String in ["road", "kerb"]:
		var sim := Sim.new(land, {}, 5)
		sim.enemies.clear()
		sim.weapons = []
		sim.t = 7.4 - lane.phase
		sim.pos = Vector2(lane.rect.get_center().x if spot == "road" else lane.rect.position.x - 60.0, 1200.0)
		var warned := false
		for i in 150:
			sim._spawn = 0.0
			sim.enemies.clear()
			sim.step(1.0 / 60.0, Vector2.ZERO)
			warned = warned or (sim.hp == sim.max_hp and not sim.hazards.is_empty())
		hit[spot] = sim.hp < sim.max_hp
		_check(warned, "traffic is marked before it comes (%s)" % spot)
	_check(hit.road and not hit.kerb, "traffic hits the road and spares the kerb", str(hit))
	var sand := World.new("dunes")
	var sink: Dictionary = sand.zones.filter(func(z: Dictionary) -> bool: return z.kind == "sink")[0]
	var run := {}
	for spot: String in ["sand", "firm"]:
		var sim := Sim.new(sand, {}, 5)
		sim.enemies.clear()
		sim.weapons = []
		sim.pos = sink.pos + Vector2(0, -60) if spot == "sand" else sand.start
		var from := sim.pos
		for i in 20:
			sim._spawn = 0.0
			sim.step(1.0 / 60.0, Vector2.UP)
		run[spot] = from.distance_to(sim.pos)
	_check(run.sand < run.firm * 0.6 and run.sand > 0.0, "sinking sand drags, but can be walked out of", str(run))
	for id: String in ["rime", "tide"]:
		var sim := Sim.new(World.new(id), {}, 5)
		sim.god = true
		sim.weapons = []  # no kills, so no level-up card stops the clock
		_run_for(sim, 11.0)
		_check(sim._weather_in < Data.STAGES.filter(func(x: Dictionary) -> bool: return x.id == id)[0].fall.every, "the sky of %s falls" % id)
	var sea := Sim.new(World.new("tide"), {}, 5)
	sea.enemies.clear()
	sea.weapons = []
	sea.god = true
	sea.spawn_boss()
	sea.boss_frozen = 0.0
	sea.boss.cd = 99.0
	for i in Atlas.NX * Atlas.NY:  # open water, some way off
		var at := Vector2(i % Atlas.NX + 0.5, i / Atlas.NX + 0.5) * Atlas.CELL
		if sea.world.plan.low[i] == 1 and absf(at.distance_to(sea.pos) - 700.0) < 60.0:
			sea.boss.pos = at
			break
	var was: float = sea.boss.pos.distance_to(sea.pos)
	_run_for(sea, 3.0)
	_check(sea.boss.pos.distance_to(sea.pos) < was - 90.0, "the Storm Beneath swims where nobody can walk")


func _stage_maps(st: Dictionary) -> void:
	_check(Atlas.new(st.id, 1).sound(), "%s has a sound map to fall back on" % st.id)
	var wrong: Array = []
	var plans := {}
	for place in range(1, 25):
		var w := World.new(st.id, place)
		plans[str(w.plan.low) + str(w.plan.high) + str(w.props)] = true
		if str(World.new(st.id, place).props) != str(w.props):
			wrong.append("%d is not the same twice" % place)
		w.flow_to(w.start)
		if w.blocked(w.start, 30.0):
			wrong.append("%d starts in a wall" % place)
		if w.zones.filter(func(z: Dictionary) -> bool: return z.kind == "shrine").size() != 2:
			wrong.append("%d lacks a shrine" % place)
		for z: Dictionary in w.zones:  # whoever steps through a gate or walks to a shrine must fit there
			if z.kind in ["shrine", "portal"] and (w.blocked(z.pos, 14.0) or not w.reachable(z.pos)):
				wrong.append("%d hides a %s at %s" % [place, z.kind, z.pos])
			if z.kind == "portal" and (w.blocked(z.to, 14.0) or not w.reachable(z.to)):
				wrong.append("%d has a gate into a wall" % place)
		for y in range(80, int(w.size.y) - 60, 60):
			for x in range(80, int(w.size.x) - 60, 60):
				var at := Vector2(x, y)
				if not w.blocked(at, 30.0) and not [Vector2.ZERO, Vector2(40, 0), Vector2(-40, 0), Vector2(0, 40), Vector2(0, -40)].any(func(o: Vector2) -> bool: return w.reachable(at + o)):
					wrong.append("%d cuts off %s" % [place, at])
	_check(wrong.is_empty(), "%s draws sound maps from 24 seeds" % st.id, str(wrong.slice(0, 4)))
	_check(plans.size() == 24, "%s never draws the same map" % st.id, str(plans.size()))


## The free place nearest to a corner of the map.
func _corner(w: World, to: Vector2) -> Vector2:
	w.flow_to(w.start)
	var best := w.start
	for y in range(60, int(w.size.y) - 40, 20):
		for x in range(60, int(w.size.x) - 40, 20):
			var at := Vector2(x, y)
			if at.distance_to(to) < best.distance_to(to) and not w.blocked(at, 30.0) and w.reachable(at):
				best = at
	return best


func _shards_on_boss() -> void:
	var sim := _sim()
	sim.god = true
	sim.spawn_boss()
	sim.boss_frozen = 0.0
	sim.weapons = [{"id": "shards", "lvl": 1, "t": 1.0e9}]
	for i in 60 * 6:
		sim.boss_frozen = 0.0
		sim.boss.pos = sim.pos + Vector2(74, 0)
		sim.enemies = [sim.boss] as Array[Sim.Foe]
		if i % 20 == 0:
			sim.hurt_foe(sim.boss, 1.0, sim.pos, 0.0, "other")
		sim.step(1.0 / 60.0, Vector2.ZERO)
	var touched: float = sim.damage_by.get("shards", 0.0)
	_check(touched >= 11.0 * 4, "orbiting shards keep hitting the Sovereign while other weapons do too", "%.0f damage in 6 s" % touched)


func _builds() -> void:
	var sim := _sim()
	for tree: Array in [["bulwark", "vitality"], ["focus", "stride", "tempo"], ["surge", "hunger"]]:
		sim.passives = {}
		for id: String in tree:
			sim.passives[id] = Data.PASSIVES[id].max
		sim.derive()
		_check(sim.tree_levels(Data.PASSIVES[tree[0]].tree) >= Data.PATH[1], "%s path reaches its second bonus" % Data.PASSIVES[tree[0]].tree)
	_check(sim.detonate and sim.area > 1.4, "Voidborn bonuses apply")
	sim.passives = {"bulwark": 4, "vitality": 4}
	sim.derive()
	_check(is_equal_approx(sim.ward, Data.TUNE.ward[4] * 0.7) and sim.max_hp == sim.hero.hp + 60.0 + Data.TUNE.guardian_health, "Guardian bonuses apply", "ward %.1f hp %.0f" % [sim.ward, sim.max_hp])
	sim.hurt_player(10.0)
	_check(sim.hp == sim.max_hp and sim.shield > 0.0, "the ward absorbs a hit")
	var perked := _sim({"hearty": 5, "sharp": 5, "quick": 3, "reach": 3})
	_check(perked.max_hp == perked.hero.hp + 50.0 and is_equal_approx(perked.dmg_mul, 1.3) and is_equal_approx(perked.spd_mul, 1.12) and perked.pull > 144.0, "permanent upgrades apply")
	var first := _sim()
	first.xp = first.need()
	first.level_up()
	_check(first.choices.size() == 3 and first.choices.all(func(c: Dictionary) -> bool: return c.type == "weapon"), "the first pick is always a weapon")
	for v: Dictionary in Data.EVOLUTIONS:
		var e := _sim()
		e.weapons = [{"id": v.from, "lvl": Data.WEAPONS[v.from].max, "t": 0.0}]
		e.passives = {v.with: 1}
		e.xp = e.need()
		e.level_up()
		_check(e.choices[0].type == "evolve" and e.choices[0].id == v.to, "%s evolves" % Data.WEAPONS[v.from].name)
		e.choose(0)
		_check(not e.weapon(v.to).is_empty() and e.weapon(v.from).is_empty(), "%s replaces it" % Data.WEAPONS[v.to].name)


func _map() -> void:
	# a foe in one corner must walk to the Wanderer in the opposite one
	for kind: String in ["crawler", "sentinel"]:
		var sim := _sim()
		sim.weapons = []
		sim.god = true
		sim.pos = _corner(sim.world, sim.world.size - Vector2(200, 200))
		var e := sim.spawn_foe(kind, _corner(sim.world, Vector2(150, 150)))
		var steps := 0
		while e.pos.distance_to(sim.pos) > 140.0 and steps < 60 * 260:
			sim._spawn = 0.0
			sim.t += 1.0 / 60.0  # those that weave go by the clock
			if steps % 15 == 0:
				sim.world.flow_to(sim.pos)
			sim._foe_step(e, 1.0 / 60.0)
			e.pos = sim.world.push_out(e.pos, minf(e.r, SimCore.SLIM))
			steps += 1
		_check(e.pos.distance_to(sim.pos) <= 140.0, "%s walks across the map" % kind, "%.0f s, from there to %s, hero %s" % [steps / 60.0, e.pos, sim.pos])
	var sim := _sim()
	var bad := 0
	for i in 200:
		sim.pos = Vector2(sim.rng.randf() * 3200.0, sim.rng.randf() * 2400.0)
		while _world.blocked(sim.pos, 12.0):  # only places he can actually stand
			sim.pos = Vector2(sim.rng.randf() * 3200.0, sim.rng.randf() * 2400.0)
		_world.flow_to(sim.pos)
		var p := sim.spawn_point(24.0)
		if p == Vector2.INF or sim.camera_rect().has_point(p) or _world.blocked(p, 20.0):
			bad += 1
			print("  no spawn with the Wanderer at ", sim.pos, " got ", p)
	_check(bad == 0, "foes always find an off-screen spawn", "%d of 200 failed" % bad)


func _saves() -> void:
	var path := "user://test_save.json"
	var v1 := FileAccess.open(path, FileAccess.WRITE)
	v1.store_string('{"gold": 210, "wins": 2, "best": 480, "runs": 5, "perks": {"hearty": 2}, "settings": {"music": 4}}')
	v1.close()
	var old := Save.new(path)
	_check(old.gold == 210 and old.perks.hearty == 2 and old.perks.fleet == 0 and old.settings.music == 4, "a version 1 save still loads")
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string("{not json")
	f.close()
	var s := Save.new(path)
	_check(s.was_damaged and s.gold == 0, "a damaged save starts fresh")
	s.gold = 500
	s.settings.music = 3
	_check(s.buy("hearty") and s.gold == 470, "buying an upgrade costs relics")
	var again := Save.new(path)
	_check(again.gold == 470 and again.perks.hearty == 1 and again.settings.music == 3, "the save reloads")
	f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string('{"gold": -5, "perks": {"hearty": 99}, "settings": {"sfx": "loud"}}')
	f.close()
	var bad := Save.new(path)
	_check(bad.gold == 0 and bad.perks.hearty == 5 and bad.settings.sfx == 8, "out-of-range values are cleaned")
	f = FileAccess.open(path, FileAccess.WRITE)
	f.store_string('{"bestiary": {"grub": 5, "crawler": 2, "eel": 4, "nonsense": 9}, "met": {"diver": ["tide", 77], "crawler": ["nowhere", 1], "pod": 3}, "hero": "sable", "seen": {"weapons": ["arc", "arc", "spoon"], "artifacts": 4}, "journey": {"hero": "nyx", "weapons": "none"}}')
	f.close()
	var elder := Save.new(path)
	_check(elder.bestiary == {"crawler": 7, "diver": 4}, "creatures of old saves count for their family", str(elder.bestiary))
	_check(elder.met == {"diver": ["tide", 77]} and elder.seen == {"weapons": ["arc"], "artifacts": []} and elder.journey.is_empty(), "and what makes no sense is dropped", "%s %s" % [elder.met, elder.seen])
	_check(elder.hero == "wanderer", "a hero who is still locked cannot be loaded")
	bad.reset_progress()
	_check(not bad.has_progress(), "erasing clears progress")
	for extra in ["", ".damaged"]:
		DirAccess.remove_absolute(path + extra)


func _play(sim: Sim, limit: float, idle: bool) -> Dictionary:
	var dt := 1.0 / 30.0
	var peak := 0
	var act := Vector2.ZERO
	var i := 0
	var attacks := {}
	var stuck := 0
	while not sim.ended and sim.t < limit:
		if not sim.choices.is_empty():
			sim.choose(Bot.pick(sim))
			continue
		if not idle and i % 3 == 0:
			act = Bot.move(sim)
			if by_hand:
				Bot.aim(sim)
		if not idle:
			Bot.act(sim, act)
		i += 1
		sim.step(dt, act)
		peak = maxi(peak, sim.enemies.size())
		if sim.boss_attack != "":
			attacks["%d:%s" % [sim.boss_phase, sim.boss_attack]] = true
		if sim.world.blocked(sim.pos, 8.0) or (sim.boss != null and sim.boss_id != "kraken" and sim.world.blocked(sim.boss.pos, 8.0)) or (i % 30 == 0 and sim.enemies.any(func(e: Sim.Foe) -> bool: return sim.world.blocked(e.pos, 2.0))):
			stuck += 1
			if stuck < 3:
				var who := "player %s" % sim.pos if sim.world.blocked(sim.pos, 8.0) else ("boss" if sim.boss != null and sim.world.blocked(sim.boss.pos, 8.0) else str(sim.enemies.filter(func(e: Sim.Foe) -> bool: return sim.world.blocked(e.pos, 2.0)).map(func(e: Sim.Foe) -> String: return "%s %s" % [e.kind, e.pos])))
				print("  stuck at %.0f s: %s" % [sim.t, who])
	return {"peak": peak, "attacks": attacks.keys(), "stuck": stuck}


func _defeat_run(world: World, opts: Dictionary) -> void:
	var sim := Sim.new(world, {}, 9, opts)
	_play(sim, 900.0, true)
	_check(sim.ended and not sim.won, "%s: standing still loses the run" % world.stage_id, "at %.0f s" % sim.t)
