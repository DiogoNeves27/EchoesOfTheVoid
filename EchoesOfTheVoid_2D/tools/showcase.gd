extends SceneTree
## One picture of the game as it is played: the real rules and the real interface, with the scene set by hand.
##   godot --path . --resolution 1920x1080 -s tools/showcase.gd -- out.png [planet] [level] [hero] [seconds] [seed]
var game: Node


func _initialize() -> void:
	_run()


func _run() -> void:
	var a := OS.get_cmdline_user_args()
	var planet := int(a[1]) if a.size() > 1 else 14
	var hero: String = a[3] if a.size() > 3 else "solenne"
	var secs := float(a[4]) if a.size() > 4 else 9.0
	var place := int(a[5]) if a.size() > 5 else 5
	seed(place)
	root.size = Vector2i(1920, 1080)
	game = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	game.save_path = "user://showcase.json"
	root.add_child(game)
	for i in 4:
		await physics_frame
	game.set_physics_process(false)
	var s := Sim.new(null, {}, place, {"hero": hero})
	s.leg = planet
	s.level = 46
	s.kills = 1874
	s.gold = 312
	s.motes = 14
	for i in planet:
		s.bosses_felled.append(Data.STAGES[i].boss)
	s.derive()
	s.hp = s.max_hp
	s.land(planet)
	s.go(int(a[2]) if a.size() > 2 else 1)
	game.sim = s
	s.god = true
	var home := s.pos
	for site: Vector2 in s.world.plan.sites:  # some of the map is known by now
		if site.distance_to(home) < 2600.0:
			s.pos = site
			s._look_round()
	s.pos = home
	s.weapons = []
	for w: Array in [["reckoning", 1, 1], ["railbow", 7, 0], ["riptide", 1, 0], ["hornets", 8, 0], ["scythe", 6, 0], ["wildwood", 1, 0], ["dice", 5, 0]]:
		s.weapons.append({"id": w[0], "lvl": w[1], "t": 0.0})
	var act := Vector2.ZERO
	for i in int(secs * 60):
		if not s.choices.is_empty():
			s.choose(0)
		if i % 50 == 1 and s.enemies.size() < 34:
			for w: Array in s.brood.waves:
				var at := s.world.push_out(s.pos + Vector2.from_angle(randf() * TAU) * randf_range(230, 480), 16.0)
				if s.world.reachable(at) and s.enemies.size() < 24:
					s.spawn_foe(w[0], at)
		if i == int(secs * 60) - 210 and s.lord == null:
			s._send_lord()
		for e: Sim.Foe in s.enemies:  # nobody falls too soon
			e.hp = maxf(e.hp, e.max_hp * 0.5) if i < secs * 60 - 60 else e.hp
		if i % 6 == 0:
			act = Bot.move(s)
		s.step(1.0 / 60.0, act)
	s.hp = s.max_hp * 0.72
	s.reso = 84.0
	s.banner = {}
	s.t += 184.0
	print("hero ", s.pos, " lord ", s.lord.pos - s.pos if s.lord != null else Vector2.INF, " foes in sight ", s.enemies.filter(func(e: Sim.Foe) -> bool: return absf(e.pos.x - s.pos.x) < 560.0 and absf(e.pos.y - s.pos.y) < 320.0).map(func(e: Sim.Foe) -> String: return e.kind))
	s.sounds.clear()
	game.view.reset(s)
	game.ui.open("play")
	for i in 40:
		game.view.update(1.0 / 60.0)
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(a[0])
	DirAccess.remove_absolute("user://showcase.json")
	quit()
