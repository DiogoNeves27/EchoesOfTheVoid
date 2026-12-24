extends SceneTree
## Starts on a planet with a hero as strong as one who travelled there, and a save of its own.
## godot --path . -s tools/try_planet.gd -- 12 (the planet) [1 to 8 (straight into that level)]

const Runs := preload("res://tools/test_sim.gd")


func _initialize() -> void:
	_start()


func _start() -> void:
	var a := OS.get_cmdline_user_args()
	var planet := clampi(int(a[0]) if a.size() > 0 else 12, 1, Data.STAGES.size()) - 1
	var count := Planets.levels(planet).size()
	var level := clampi(int(a[1]) if a.size() > 1 else 0, 0, count) - 1
	var game: Node = (load("res://main.tscn") as PackedScene).instantiate()
	game.save_path = "user://try_planet.json"
	root.add_child(game)
	await process_frame
	var sim := Sim.new(null, {}, randi(), {"hero": "wanderer"})
	while sim.level < Runs.ARRIVES[planet]:
		sim.xp = sim.need()
		sim.level_up()
		sim.choose(Bot.pick(sim))
	for i: int in Runs.CARDS[planet]:
		sim.open_chest()
		sim.choose(Bot.pick(sim))
	for i in planet:
		sim.bosses_felled.append(Data.STAGES[i].boss)
	sim.leg = planet
	sim.derive()
	sim.land(planet)
	while level >= 0 and not Planets.open(planet, sim.done).has(level):
		sim.done.append(Planets.open(planet, sim.done)[0])
	sim.hp = sim.max_hp
	if level >= 0:
		sim.go(level)
	game._begin(sim)
