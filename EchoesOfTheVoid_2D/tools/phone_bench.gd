# Measures speed on a real phone. Copy the project elsewhere without tools, docs and builds, put this file at its root as bench.gd,
# make a scene with this script the main scene, export Android and install. The results: adb logcat -s godot (lines with BENCH).
extends Node
const KITS := {"old": ["glaive", "constellation", "singularity", "starfall", "warden"], "new": ["citadel", "comet", "seal", "host", "pinwheel", "plague"]}
var g: Node
var gaps := PackedFloat32Array()
var last := 0
var on := false
func _process(_d: float) -> void:
	var now := Time.get_ticks_usec()
	if on: gaps.append((now - last) / 1000.0)
	last = now
func _ready() -> void:
	g = (load("res://main.tscn") as PackedScene).instantiate()
	g.save_path = "user://bench.json"
	add_child(g)
	await get_tree().create_timer(1.5).timeout
	g.sfx.set_levels(0, 0)
	print("BENCH screen %s picture %s refresh %.0f" % [get_window().size, Screen.size, DisplayServer.screen_get_refresh_rate()])
	for screen: String in ["galaxy", "planet"]:
		g._begin(Sim.new(null, {}, 5, {}))
		g.sim.choices = []
		g.sim.chests_waiting = 0
		if screen == "planet":
			g.sim.land(7)
		g.ui.spot = 0
		g.ui.open(screen)
		await _time(screen, 3000)
	var only := OS.get_cmdline_user_args()  # on a PC: planet numbers, to split the work
	for i in Data.STAGES.size():
		if not only.is_empty() and not only.has(str(i)):
			continue
		for l in Planets.levels(i).size():
			await _phase(i, l)
	print("BENCH done")
	DirAccess.remove_absolute("user://bench.json")
	get_tree().quit()
func _fill(s: Sim, n: int) -> void:
	while s.enemies.size() < n:
		var p: Vector2 = s.world.push_out(s.pos + Vector2.from_angle(s.rng.randf() * TAU) * (80.0 + s.rng.randf() * 340.0), 24.0)
		var e := s.spawn_foe(s.brood.waves[s.rng.randi() % s.brood.waves.size()][0], p)
		e.hp = 1e9
	s.choices = []
	s.xp = 0
func _phase(planet: int, level: int) -> void:
	g.save.settings.merge(Save.PRESETS[0], true)  # as phones start
	g._apply_settings()
	seed(5)  # the same fight every time
	var s := Sim.new(null, {}, 5, {})
	s.leg = planet
	s.land(planet)
	s.chests_waiting = 0
	var from := Time.get_ticks_msec()
	s.go(level)
	g._begin(s)
	await get_tree().process_frame
	await get_tree().process_frame
	print("BENCH entering took %d ms" % (Time.get_ticks_msec() - from))
	s.god = true
	s.run_length = 1.0e6  # nothing ends while it is measured
	s.weapons = KITS["new" if level % 2 == 0 else "old"].map(func(id: String) -> Dictionary: return {"id": id, "lvl": 1, "t": 0.3})
	var great: bool = s.task.kind in ["lord", "boss"]
	if s.task.kind == "boss":
		s.spawn_boss()
		s.boss.hp = 1e9
		s.boss.max_hp = 1e9
	elif s.task.kind == "lord":
		s._send_lord()
		s.lord.hp = 1e9
		s.lord.max_hp = 1e9
	await _time("%s/%s %s" % [s.stage.id, s.task.id, s.task.kind], 5000, 60 if great else 200)


func _time(what: String, ms: int, crowd: int = 0) -> void:
	var s: Sim = g.sim
	var phys := 0.0
	var ticks := 0
	var t0 := 0.0
	var w0 := 0
	var began := Time.get_ticks_msec()
	while Time.get_ticks_msec() - began < ms:
		if crowd > 0:
			_fill(s, crowd)
			if g.ui.screen != "play": g.ui.open("play")
		if not on and Time.get_ticks_msec() - began > 1800:
			gaps.clear(); on = true; t0 = s.t; w0 = Time.get_ticks_msec()
		if on:
			ticks += 1
			phys += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
		await get_tree().physics_frame
	on = false
	var sum := 0.0
	var over := 0
	for x in gaps:
		sum += x
		if x > 17.5: over += 1
	var srt := gaps.duplicate()
	srt.sort()
	print("BENCH %s, %d foes: %.1f fps, p95 %.1f, p99 %.1f, worst %.0f, late %.1f%%, step %.1f ms, speed %.0f%%, draws %d, video %.0f MB" % [what, s.enemies.size(), gaps.size() * 1000.0 / sum, srt[int(srt.size() * 0.95)], srt[int(srt.size() * 0.99)], srt[-1], over * 100.0 / gaps.size(), phys * 1000.0 / ticks, (s.t - t0) * 100000.0 / (Time.get_ticks_msec() - w0), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
