extends SceneTree
## Speed with 200 of a planet's own creatures and seven evolved weapons, one planet after the other. Needs a window and an idle computer.
##   godot --path . -s tools/crowd_far.gd
var game: Node


func _initialize() -> void:
	_run()


func _run() -> void:
	game = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	game.save_path = "user://crowd_far.json"
	root.add_child(game)
	for i in 4:
		await physics_frame
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var bad := 0
	for c in Data.STAGES.size():
		game.start_run(Data.STAGES[c].id, 3)
		var s: Sim = game.sim
		s.god = true
		s.t = 200.0
		var half := c % 2
		s.weapons = [["riptide", "moonfall", "barrage", "winter", "webwork", "pyre", "bastille"], ["reckoning", "swarmlord", "faultline", "gallery", "wildwood", "maelstrom", "harvester"]][half].map(func(id: String) -> Dictionary: return {"id": id, "lvl": 1, "t": 0.3})
		var worst := 0.0
		var start := 0
		var drawn := 0
		for i in 300:
			while s.enemies.size() < 200:
				var e := s.spawn_foe(s.brood.waves[s.rng.randi() % s.brood.waves.size()][0], s.world.push_out(s.pos + Vector2.from_angle(s.rng.randf() * TAU) * s.rng.randf_range(80, 420), 24.0))
				e.hp = 1.0e9
			if not s.choices.is_empty():
				s.choose(0)
				game.ui.open("play")
			await physics_frame
			if i == 60:
				start = Time.get_ticks_usec()
				drawn = Engine.get_frames_drawn()
				worst = 0.0
			if i == 150:  # the monitor speaks of the second before: past this, the loading of the level is out of it
				worst = 0.0
			worst = maxf(worst, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS))
		var secs := (Time.get_ticks_usec() - start) / 1.0e6
		var fps := (Engine.get_frames_drawn() - drawn) / secs
		var ok := fps > 55.0 and secs < 4.4 and worst < 0.05
		bad += int(not ok)
		print("%s  %-9s %4.0f fps, worst rule step %.1f ms, 4.0 s took %.1f" % ["PASS" if ok else "FAIL", s.stage.id, fps, worst * 1000.0, secs])
	DirAccess.remove_absolute("user://crowd_far.json")
	print("RESULT  passed=%d failed=%d" % [Data.STAGES.size() - bad, bad])
	quit(bad)
