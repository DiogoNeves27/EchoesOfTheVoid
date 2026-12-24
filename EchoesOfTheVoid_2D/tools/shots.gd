extends SceneTree
## Stages situations in the real game and saves screenshots to docs/shots/.
##   godot --path . --script res://tools/shots.gd
## Staged: a bot plays and fast-forwards seeded runs. Weapon pictures use invulnerability, a set build and foes with
## 30x health at quarter speed; "surrounded" and the room tour use invulnerability; game over is unarmed at 1 hp.

var game: Node


func _initialize() -> void:
	_run()


func _frames(n: int) -> void:
	for i in n:
		await physics_frame


func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://docs/shots/%s.png" % name))
	print("shot ", name)


## Plays the run without drawing until a condition holds.
func _forward(until: Callable, limit: int = 60 * 700) -> void:
	var s: Sim = game.sim
	var act := Vector2.ZERO
	for i in limit:
		if until.call(s) or s.ended:
			return
		if not s.choices.is_empty():
			s.choose(Bot.pick(s))
			continue
		if i % 4 == 0:
			act = Bot.move(s)
		s.step(1.0 / 60.0, act)


func _show() -> void:
	game.view.reset(game.sim)
	game.ui.open("play")


## The seed picks the map and its creatures too, so the pictures of one world come from different places.
func _fresh(seed_value: int, stage: String = "ruins", hero: String = "wanderer") -> void:
	game.start_run(stage, seed_value)
	game.sim = Sim.new(game.world, {}, seed_value, {"hero": hero})
	game.view.reset(game.sim)


## Two places worth seeing on this map: its great floor marking and its hazard.
func _sights() -> Array:
	var plan: Atlas = game.world.plan
	var out: Array = plan.stamps.slice(0, 1).map(func(s: Array) -> Vector2: return s[1])
	for z: Dictionary in plan.zones:
		if z.kind != "shrine":
			out.append(z.rect.get_center() if z.has("rect") else z.pos)
			break
	while out.size() < 2:
		out.append(plan.decks[out.size()][0] if not plan.decks.is_empty() else plan.start)
	return out


func _god_to(until: Callable) -> void:
	game.sim.god = true
	_forward(until)


func _screen(name: String, file: String, wait: int = 40) -> void:
	game.show_screen(name)
	await _frames(wait)
	await _shot(file)


## A build from late in a journey.
func _rich(seed_value: int, stage: String, hero: String) -> Sim:
	_fresh(seed_value, stage, hero)
	var s: Sim = game.sim
	s.weapons = [{"id": "starfall", "lvl": 1, "t": 9.0}, {"id": "tempest", "lvl": 1, "t": 9.0}, {"id": "glaive", "lvl": 1, "t": 9.0}, {"id": "mines", "lvl": 4, "t": 9.0}, {"id": "nova", "lvl": 5, "t": 9.0}, {"id": "comet", "lvl": 2, "t": 9.0}]
	s.passives = {"focus": 3, "surge": 3, "stride": 2, "bulwark": 3, "hunger": 1, "echo": 2}
	s.artifacts.assign(Data.ARTIFACTS.keys().slice(0, 3))
	s.mastery = {"starfall": 3}
	s.damage_by = {"starfall": 98000.0, "tempest": 71000.0, "glaive": 55000.0, "mines": 9000.0}
	s.level = 34
	s.kills = 5820
	s.elite_kills = 31
	s.gold = 612
	s.motes = 23
	s.events_done = 9
	s.past = 1080.0
	s.derive()
	return s


## The screens outside a run, on one of the two interfaces.
func _menus(kind: String) -> void:
	await _screen("title", "%s-title" % kind)
	game.save.achieved.assign(["first", "boss1", "slayer", "boss3"])
	await _screen("heroes", "%s-heroes" % kind)
	game.ui.looked = "sable"
	game.ui.rebuild()
	await _frames(4)
	await _shot("%s-heroes-locked" % kind)
	game.save.bestiary = {"crawler": 812, "wisp": 40, "turret": 12, "diver": 3, "caster": 90, "leaper": 18}
	game.save.met = {"crawler": ["bloom", 3], "wisp": ["rime", 2], "turret": ["ember", 1], "diver": ["tide", 2], "caster": ["ruins", 4], "leaper": ["dunes", 4]}
	game.save.stages = {"ruins": {"wins": 3, "best": 200}, "rime": {"wins": 1, "best": 200}, "dunes": {"wins": 0, "best": 90}}
	for id: String in ["arc", "starfall", "chain", "glaive", "mines"]:
		game.save.seen.weapons.append(id)
	for id: String in Data.ARTIFACTS.keys().slice(0, 3):
		game.save.seen.artifacts.append(id)
	game.save.gold = 1400
	game.save.perks.hearty = 2
	for i in 4:
		game.show_screen("records")
		game.ui._turn(i, 0)
		await _frames(20)
		await _shot("%s-records-%d" % [kind, i])
	await _screen("sanctum", "%s-sanctum" % kind)
	await _screen("settings", "%s-settings" % kind)
	game.show_screen("title")
	game.erase()
	await _frames(20)
	await _shot("%s-confirm" % kind)


## And those inside one.
func _in_run(kind: String) -> void:
	_fresh(1)
	game.sim.weapons = [{"id": "arc", "lvl": 5, "t": 9.0}, {"id": "drone", "lvl": 1, "t": 9.0}]
	game.sim.passives = {"focus": 1}
	game.sim.derive()
	game.sim.choices = [{"type": "evolve", "id": "starfall", "from": "arc", "lvl": 1}, {"type": "weapon", "id": "glaive", "lvl": 1}, {"type": "passive", "id": "surge", "lvl": 1}]
	game.sim.choice_kind = "level"
	await _screen("levelup", "%s-cards" % kind)
	var s := _rich(2, "city", "brann")
	for what: String in ["merchant", "altar", "artifact", "boon"]:
		s.choices = []
		match what:
			"merchant": s.choices = s._wares()
			"altar": s.choices = [{"type": "blood", "id": "blood"}, {"type": "curse", "id": "curse"}, {"type": "leave", "id": "leave"}]
			"artifact": s.choices = [{"type": "artifact", "id": Data.ARTIFACTS.keys()[5]}, {"type": "artifact", "id": Data.ARTIFACTS.keys()[6]}]
			"boon": s.choices = Data.BOONS.keys().slice(0, 3).map(func(b: String) -> Dictionary: return {"type": "boon", "id": b, "lvl": 1})
		s.choice_kind = what
		await _screen("levelup", "%s-%s" % [kind, what])
	s.choices = []
	await _screen("pause", "%s-pause" % kind)
	s.overdrive_t = 5.0
	s.god = true
	s.t = 100.0
	game._earn(["reaper"])
	await _screen("play", "%s-play" % kind, 50)
	s.t = s.run_length
	await _frames(100)
	await _shot("%s-boss" % kind)
	s.won = true
	s.bosses_felled.assign(range(4).map(func(i: int) -> String: return Data.STAGES[i].boss))
	s.rest()
	await _screen("passage", "%s-passage" % kind, 70)
	s.choices = []
	await _atlas(kind)
	s = _rich(3, "city", "cassia")
	s.spawn_boss()
	s.bosses_felled.assign(range(3).map(func(i: int) -> String: return Data.STAGES[i].boss))
	s.ended = true
	game.fresh = ["boss3", "reaper", "slayer"]
	await _screen("over", "%s-over" % kind)
	s = _rich(3, "rift", "aster")
	s.bosses_felled.assign(Data.STAGES.map(func(d: Dictionary) -> String: return d.boss))
	s.chapter = 7
	s.won = true
	s.ended = true
	game.fresh = ["journey", "boss3", "reaper"]
	await _screen("victory", "%s-victory" % kind)


## The galaxy, a flight, a planet half explored and the door of a level.
func _atlas(kind: String) -> void:
	var s: Sim = game.sim
	game.save.depth = 4
	for i in 3:
		game.save.stages[Data.STAGES[i].id] = {"wins": 1, "best": 200}
		game.save.trails[Data.STAGES[i].id] = {}
		for l: Dictionary in Planets.levels(i).slice(0, 5 - i):
			game.save.trails[Data.STAGES[i].id][l.id] = [1, 3]
	game.ui.spot = 4
	await _screen("galaxy", "%s-galaxy" % kind)
	game.ui.look(2)
	await _frames(6)
	await _shot("%s-galaxy-done" % kind)
	game.way = {"to": 4, "levels": 6}
	await _screen("crossing", "%s-crossing" % kind, 70)
	for planet: int in [4, 7]:
		s.land(planet, planet == 4)
		s.done = [0, 1]
		game.ui.spot = 2
		await _screen("planet", "%s-planet-%d" % [kind, planet])
	game.ui.look(7)
	await _frames(6)
	await _shot("%s-planet-boss" % kind)
	game.way = {"level": 7}
	await _screen("crossing", "%s-landing" % kind, 30)


## One of everything that can lie on a map, side by side.
func _finds() -> void:
	for st: Array in [["ruins", 3], ["dunes", 4], ["city", 2]]:
		_fresh(st[1], st[0])
		var s: Sim = game.sim
		s.god = true
		s.weapons = []
		s.enemies.clear()
		s.banner = {}
		for i in s.events.size():
			s.events[i].pos = s.world.push_out(s.pos + Vector2.from_angle(i * TAU / s.events.size()) * Vector2(230, 130), 20.0)
		for i in 3:
			s.gems.append({"pos": s.pos + Vector2(-40 + i * 40, 60), "v": 0, "heal": 0.0, "fly": 0.0, "mote": 1})
		print(st[0], " ", s.events.map(func(e: Dictionary) -> String: return e.kind))
		_show()
		await _frames(30)
		await _shot("finds-%s" % st[0])


func _run() -> void:
	var only := ""
	for a in OS.get_cmdline_user_args():
		only = a.get_slice("=", 1) if a.begins_with("--only=") else only
	var save_path := "user://shots_save%s.json" % only  # its own file, so several can run at once
	DirAccess.remove_absolute(save_path)
	game = (load("res://main.tscn") as PackedScene).instantiate()
	game.save_path = save_path
	root.add_child(game)
	await _frames(20)
	game.sfx.set_levels(0, 0)
	for fingers in [false, true]:
		var kind := "touch" if fingers else "pc"
		root.size = Vector2i(1560, 720) if fingers else Vector2i(1920, 1080)  # a phone's shape, and a screen's
		await _frames(3)
		game._new_ui(fingers)
		if only == "" or only == kind + "-menus":
			await _menus(kind)
		if only == "" or only == kind + "-run":
			await _in_run(kind)
	game._new_ui(false)
	if only.begins_with("levels"):  # goals and warlords as they are played, and menus on other shapes of screen; levels0 to levels2
		var shape: Array = [["pc", Vector2i(1720, 720)], ["touch", Vector2i(1280, 720)], ["touch", Vector2i(1280, 960)]][only.right(1).to_int()]
		root.size = shape[1]
		await _frames(3)
		game._new_ui(shape[0] == "touch")
		for name: String in ["title", "heroes"]:
			await _screen(name, "%s-%s" % [only, name])
		for spot: Array in [["hunt", 3, 1], ["vault", 0, 2], ["lord", 2, 4]]:
			var s := Sim.new(null, {}, 5, {})
			s.leg = spot[1]
			s.land(spot[1])
			s.go(spot[2])
			game._begin(s)
			s.choices = []
			s.chests_waiting = 0
			s.xp = -100000
			s.god = true
			if spot[0] == "lord":
				s._send_lord()
				s.lord.hp *= 0.6
			await _screen("play", "%s-%s" % [only, spot[0]], 260)
		_rich(2, "city", "brann").choices = game.sim._draw_cards(false)
		game.sim.choice_kind = "level"
		await _screen("levelup", "%s-cards" % only)
		game.sim.land(4)
		game.ui.spot = 4
		await _screen("galaxy", "%s-galaxy" % only)
	if only.begins_with("map"):  # the minimap after a walk; map0 with keys, map1 with fingers
		game._new_ui(only == "map1")
		for spot: Array in [[0, 0], [1, 5], [2, 1], [3, 2], [4, 0], [5, 1], [6, 2], [7, 3]]:
			var s := Sim.new(null, {}, 5, {"hero": "nyx"})
			s.leg = spot[0]
			s.land(spot[0])
			s.go(spot[1])
			game._begin(s)
			s.choices = []
			s.chests_waiting = 0
			s.xp = -100000
			s.god = true
			for i in 60 * 70:
				if s.ended:
					break
				s.choices = []
				s.step(1.0 / 60.0, Bot.move(s))
			s.banner = {}
			await _screen("play", "%s-%d" % [only, spot[0]], 14)
	if only.begins_with("minis"):  # four minibosses at their blows; minis0 to minis12
		var from := only.trim_prefix("minis").to_int() * 4
		var all := []
		for c in Data.STAGES.size():
			for l in Planets.levels(c).size():
				all.append([c, l])
		for spot: Array in all.slice(from, from + 4):
			var s := Sim.new(null, {}, 5, {"hero": "maren"})
			s.leg = spot[0]
			s.land(spot[0])
			s.go(spot[1])
			game._begin(s)
			s.choices = []
			s.chests_waiting = 0
			s.xp = -100000
			s.god = true
			s._mini_reset()
			s.enemies = s.enemies.filter(func(e: Sim.Foe) -> bool: return e.ai != "lord")
			s._send_lord()
			s.lord.hp *= 0.6
			s.lord.cd = 0.4
			for i in 150:
				s.step(1.0 / 60.0, Vector2.ZERO)
			s.banner = {}
			await _screen("play", "mini-%d-%d" % spot, 14)
	if only == "atlas":
		for fingers in [false, true]:
			game._new_ui(fingers)
			_rich(2, "city", "brann").bosses_felled.assign(range(4).map(func(i: int) -> String: return Data.STAGES[i].boss))
			await _atlas("touch" if fingers else "pc")
	if only == "" or only == "finds":
		await _finds()
	if only == "" or only == "mixed":  # the two heroes nearest in colour to a chapter's ground
		for pair: Array in [["nyx", "bloom"], ["brann", "ember"]]:
			_fresh(2, pair[1], pair[0])
			_god_to(func(s: Sim) -> bool: return s.t > 200.0 and s.moving and s.enemies.size() > 25)
			_show()
			await _frames(8)
			await _shot("%s-in-%s" % pair)
	if only == "" or only.begins_with("heroes"):  # a bot plays each of them a minute and a half; heroes0 and heroes1 are halves
		for id: String in Data.CHARACTERS:
			if only.length() > 6 and Data.CHARACTERS.keys().find(id) / 4 != only.right(1).to_int():
				continue
			_fresh(2, "ruins", id)
			_god_to(func(s: Sim) -> bool: return s.t > 90.0 and s.moving and s.enemies.size() > 8)
			_show()
			await _frames(8)
			await _shot("hero-%s" % id)
			var s: Sim = game.sim  # then their dash, and their ultimate against a crowd of tough foes
			for part in ["dash", "ultimate"]:
				s.choices = []
				s.enemies.clear()
				s.hazards.clear()
				for i in 22:
					var e := s.spawn_foe("stalker" if i % 5 == 0 else "crawler", s.pos + Vector2.from_angle(i * TAU / 22.0) * (90.0 + (i % 3) * 60.0))
					e.hp = 1.0e5
					e.max_hp = e.hp
					e.speed *= 0.3
				s.face = 0.0
				s.dashes = s.hero.dashes
				s.dash_cd = 0.0
				s.reso = 100.0
				s.xp = 0
				game.ui.open("play")
				if part == "dash":
					s.dash()
				else:
					s.unleash()
				await _frames(9 if part == "dash" else 26)
				await _shot("hero-%s-%s" % [id, part])
	# every weapon, alone, against a ring of foes (staged: invulnerable, slow tough foes)
	if only == "" or only.begins_with("weapons"):  # weapons, or weapons0 to weapons3 for a quarter of them
		for id: String in Data.WEAPONS:
			if only.length() > 7 and Data.WEAPONS.keys().find(id) % 4 != only.right(1).to_int():
				continue
			_fresh(2)
			var s: Sim = game.sim
			s.god = true
			s.t = 120.0
			s.enemies.clear()
			s.weapons = [{"id": id, "lvl": Data.WEAPONS[id].max, "t": 0.4}]
			for i in 26:
				var kind: String = "sentinel" if i % 9 == 0 else ("stalker" if i % 7 == 0 else "crawler")
				var e := s.spawn_foe(kind, s.pos + Vector2.from_angle(i * TAU / 26.0) * (110.0 + (i % 3) * 50.0))
				e.hp *= 30.0
				e.max_hp = e.hp
				e.speed *= 0.25
			game.view.reset(s)
			var far: bool = id in ["mines", "minefield"]
			if far:  # out of reach, so the mines are still lying there to be seen
				for e in s.enemies:
					e.pos = s.pos + (e.pos - s.pos) * 2.0
			for i in 400:
				await physics_frame
				s.banner = {}
				game.touch.move = Vector2.from_angle(i * 0.03) if id in ["wake", "comet"] else Vector2.ZERO  # it needs walking
				var live: bool = s.fx.any(func(f: Dictionary) -> bool: return f.type == "zap" and f.t < 0.08) if id in ["chain", "tempest"] else (s.weapons[0].get("on", 0.0) > 0.0 if id in ["beam", "lattice"] else i > (115 if id in ["meteor", "cataclysm"] else 150))
				if live and i > 30:
					break
			await _shot("weapon-%s" % id)
	for st: Dictionary in Data.STAGES:
		if only != "" and only != st.id:
			continue
		_fresh(3, st.id)
		_god_to(func(s: Sim) -> bool: return s.t > s.run_length * 0.75 and s.enemies.size() > 30 and not s.hazards.is_empty())
		_show()
		await _frames(12)
		await _shot("%s-play" % st.id)
		# every foe of the chapter side by side, attacking
		_fresh(2, st.id)
		var s: Sim = game.sim
		s.god = true
		s.weapons = []
		s.enemies.clear()
		s.banner = {}
		var kinds: Array = s.brood.waves.map(func(w: Array) -> String: return w[0]) + ["urn"]
		for i in kinds.size():
			var e := s.spawn_foe(kinds[i], s.pos + Vector2.from_angle(i * TAU / kinds.size() - PI / 2.0) * 190.0, "swift" if i == 0 else "")
			e.cd = 0.4
			e.speed *= 0.2
		s.gems.append({"pos": s.pos + Vector2(60, 70), "v": 1, "heal": 0.0, "fly": 0.0, "chest": true})
		s.gems.append({"pos": s.pos + Vector2(-60, 70), "v": 1, "heal": 0.0, "fly": 0.0, "power": "bomb"})
		game.view.reset(s)
		await _frames(50)
		await _shot("%s-foes" % st.id)
		_fresh(1, st.id)
		game.sim.god = true
		game.sim.t = game.sim.run_length - 0.1
		game.sim.weapons = [{"id": "arc", "lvl": 3, "t": 0.0}]
		game.sim.xp = -100000  # no cards over the picture
		_forward(func(x: Sim) -> bool: return x.boss != null and x.boss_frozen <= 0.0 and not x.hazards.is_empty(), 60 * 30)
		_show()
		await _frames(30)
		await _shot("%s-boss" % st.id)
		game.sim.boss.hp = game.sim.boss.max_hp * 0.2
		_forward(func(x: Sim) -> bool: return x.boss_phase == 3 and x.boss_frozen <= 0.0 and x.hazards.size() + x.foe_shots.size() > 6, 60 * 40)
		_show()
		await _frames(30)
		await _shot("%s-boss3" % st.id)
		for i in 2:  # its landmarks
			_fresh(4, st.id)
			game.sim.weapons = []
			game.sim.enemies.clear()
			game.sim.god = true
			game.sim.banner = {}
			game.sim.pos = game.world.push_out(_sights()[i], 14.0)
			game.sim.t = 8.82 if st.id == "city" else 1.0
			game.view.reset(game.sim)
			await _frames(9 if st.id == "city" else 20)
			await _shot("%s-land-%d" % [st.id, i])
	DirAccess.remove_absolute(save_path)
	quit()
