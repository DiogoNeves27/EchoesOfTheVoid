extends SceneTree
## The redrawn planets: every sheet is there and fits the game's grid, and the landmark stands where people can walk round it.
## godot --headless --path . -s tools/test_art.gd -- --part=0 (of 4)

var bad := 0


func _check(ok: bool, what: String) -> void:
	if not ok:
		bad += 1
		print("FAIL ", what)


func _init() -> void:
	var part := 0
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--part="):
			part = int(a.get_slice("=", 1))
	if part == 0:
		_sheets()
	var built := 0
	var least := [1.0, 1.0]
	for planet: String in Art.DONE:
		var levels: Array = Planets.LEVELS[planet]
		for i in levels.size():
			for seed_ in 12:
				if (i * 12 + seed_) % 4 != part:
					continue
				var w := World.new(planet, 1000 + seed_ * 77, levels[i])
				var at := w.plan.landmark
				_check(not w.fell_back, "%s %d.%d has a map" % [planet, i, seed_])
				_check(at != Vector2.INF and w.blocked(at + _middle(planet), 4.0), "%s %d.%d has its landmark" % [planet, i, seed_])
				var round_ := 0
				for k in 16:
					round_ += int(w.plan._seen[w.plan._cell_at(at + Vector2.from_angle(k * TAU / 16.0) * Vector2(400, 260))])
				_check(round_ >= 7, "%s %d.%d can be walked round: %d of 16" % [planet, i, seed_, round_])
				for q: Array in w.props:
					_check(not w.plan.bulk.any(func(r: Rect2) -> bool: return r.intersects(q[1])), "%s %d.%d nothing stands in it" % [planet, i, seed_])
				least = [minf(least[0], w.plan.share), minf(least[1], w.plan.roomy)]
				built += 1
	print("ART part=%d maps=%d least share %.2f roomy %.2f bad=%d" % [part, built, least[0], least[1], bad])
	quit(1 if bad else 0)


## Somewhere solid in a landmark: some of them have a gap in the middle.
func _middle(planet: String) -> Vector2:
	var most := Rect2()
	for q: Array in Marks.SLABS[planet]:
		var r := Rect2(q[0], q[2], q[1] - q[0], q[3] - q[2])
		if r.size.x > most.size.x:
			most = r
	return most.get_center()


func _sheets() -> void:
	for planet: String in Art.DONE:
		var names := [Art.tyrant(Art.DONE[planet])]
		for id: String in Minibosses.ALL:
			if id.begins_with(planet + "/"):
				names.append(id.replace("/", "_"))
		for n: String in names:
			_grid(n, 7)
			_grid(n + "_x", 12)
		var place := Art.DONE.keys().find(planet)
		var sim := Sim.new(null, {}, 5, {"hero": "wanderer"})
		sim.land(place)
		sim.go(0)
		for kind: String in sim.brood.foes:  # also those that only a boss calls
			var id: String = sim.brood.foes[kind].get("id", "")
			if not id.begins_with(planet + " "):
				continue
			var name := Art.of({"id": id})
			_check(name != "", id + " is redrawn")
			if name != "":
				_grid(name, 12)
				_grid(name + "_big", 12)
		_grid(Art.tyrant(Art.DONE[planet]) + "_card", 4)
		_check(ResourceLoader.exists("res://assets/art/%s_bits.png" % planet), planet + " has its pieces")
		_check(ResourceLoader.exists("res://assets/art/set_mark_%s.png" % planet), planet + " has its landmark")
	_grid("worn", Art.WORN.size())
	_grid("worn_big", Art.WORN.size())
	for mark: String in Data.ELITES.keys() + Brood.STRAINS.keys():
		_check(Art.WORN.has(mark), mark + " has something to wear")
	for id: String in View.SHEETS.slice(0, 16):
		_grid("new_" + id, 17)
	_check(Art.of({"id": "urn"}) == "" and Art.tyrant("wanderer") == "", "the rest keep their look")


func _grid(name: String, columns: int) -> void:
	var path := "res://assets/art/%s.png" % name
	_check(ResourceLoader.exists(path), name + " exists")
	if ResourceLoader.exists(path):
		var t: Texture2D = load(path)
		_check(t.get_height() % 8 == 0 and t.get_width() == t.get_height() / 8 * columns, "%s is %d frames wide" % [name, columns])
