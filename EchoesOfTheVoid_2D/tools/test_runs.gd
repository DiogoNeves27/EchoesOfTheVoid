extends SceneTree
## Whole journeys, measured: what a level asks, how long it lasts, how many foes are about, what the hero loses and what brings it back.
## godot --headless --path . --script res://tools/test_runs.gd -- --hero=nyx --seed=3 --style=damage --from=0 --to=15 [--quick]
## style: plain, damage (nothing that only protects) or safe (what protects comes first). The player reacts in a quarter of a second, or at once with --quick.
## One line for each level:  L planet level kind | seconds, when the boss was called | felled, near on average, quiet seconds | lost, healed, lowest (in % of full health), wounds

const DT := 1.0 / 30.0
const Runs := preload("res://tools/test_sim.gd")
const SAFE := ["bulwark", "vitality", "riposte", "harvest", "thorns", "stoneheart", "vigil", "secondwind", "closeness", "frostbite", "wall", "leech", "anchor"]

var style := "plain"
var beat := 8  # steps between two decisions


func _pick(s: Sim) -> int:
	if style == "plain":
		return Bot.pick(s)
	var best := Bot.pick(s)
	if s.choices[best].type == "evolve":
		return best
	var most := -INF
	for i in s.choices.size():
		var c: Dictionary = s.choices[i]
		if c.has("price") and c.price > s.motes:
			continue
		var v := 1.0 if i == best else 0.0
		var guards: bool = (c.type == "passive" and c.id in SAFE) or c.type in ["mend", "plate"] or c.id == "life"
		if guards:
			v += 3.0 if style == "safe" else -3.0
			if c.type == "mend":
				v = 5.0 if s.hp < s.max_hp * 0.5 else -2.0
		if c.type == "weapon" and (not s.weapon(c.id).is_empty() or s.weapons.size() < 3):
			v += 2.0
		if v > most:
			most = v
			best = i
	return best


func _initialize() -> void:
	var o := {"hero": "wanderer", "seed": "1", "from": "0", "to": "15", "sanctum": "0"}
	for a in OS.get_cmdline_user_args():
		if a == "--quick":
			beat = 2
		elif "=" in a:
			o[a.get_slice("=", 0).trim_prefix("--")] = a.get_slice("=", 1)
	style = o.get("style", "plain")
	var from: int = o.from.to_int()
	var perks := {}
	for p: Dictionary in Data.PERKS:
		perks[p.id] = floori(p.max * o.sanctum.to_float() + 0.5) if o.sanctum.to_float() > 0.0 else 0
	var s := Sim.new(null, perks, o.seed.to_int(), {"hero": o.hero})
	while s.level < Runs.ARRIVES[from]:
		s.xp = s.need()
		s.level_up()
		s.choose(_pick(s))
	for i: int in Runs.CARDS[from]:
		s.open_chest()
		s.choose(_pick(s))
	for i in from:
		s.bosses_felled.append(Data.STAGES[i].boss)
	s.derive()
	s.hp = s.max_hp * (1.0 if from == 0 else 0.8)
	s.leg = from
	var who := "%s/%s/%s" % [o.hero, style, o.seed]
	for planet in range(from, o.to.to_int() + 1):
		s.land(planet)
		var tally := [0.0, 0.0, 0]
		s.hurt_by = {}
		while s.phase == "path":
			while s.settle():
				s.choose(_pick(s))
			if s.hp < s.max_hp * 0.65:
				s.sleep_over()
			var open := Planets.open(planet, s.done)
			s.go(open[0] if s.hp > s.max_hp * 0.45 else open[-1])
			_level(s, tally, who)
			if not s.won:
				break
			if s.planet_won():
				if s.journey_won():
					break
				s.rest()
				s.choose(_pick(s))
			else:
				s.camp()
		var by: Array = s.hurt_by.keys()
		by.sort_custom(func(p: String, q: String) -> bool: return s.hurt_by[p] > s.hurt_by[q])
		print("P %s %d %s | %s at %s level %d | lost %d%% healed %d%% wounds %d | %s" % [who, planet + 1, s.stage.id, "freed" if s.silenced(planet) else "LOST", Ui.clock_text(s.total()), s.level, 100.0 * tally[0], 100.0 * tally[1], tally[2],
			", ".join(by.slice(0, 4).map(func(c: String) -> String: return "%s %d%%" % [c, 100.0 * s.hurt_by[c] / s.max_hp]))])
		if not s.silenced(planet):
			break
	var kit := " ".join(s.weapons.map(func(w: Dictionary) -> String: return "%s%d" % [w.id, w.lvl + s.mastery.get(w.id, 0)]))
	print("J %s | %d planets, level %d, %s | %s | %s | %s" % [who, s.bosses_felled.size() - from, s.level, Ui.clock_text(s.total()), kit, " ".join(s.passives.keys().map(func(p: String) -> String: return "%s%d" % [p, s.passives[p]])), " ".join(s.artifacts)])
	quit(0)


func _level(s: Sim, tally: Array, who: String) -> void:
	var lost := 0.0
	var healed := 0.0
	var near := 0.0
	var quiet := 0.0
	var n := 0
	var called := -1.0
	var way := Vector2.ZERO
	while not s.ended and s.t < 420.0:
		if not s.choices.is_empty():
			s.choose(_pick(s))
			continue
		if n % beat == 0:
			way = Bot.move(s)
			if beat <= 2 or n % (beat * 2) == 0:  # and it does not see every blow coming
				Bot.act(s, way)
		n += 1
		var had := s.hp
		s.step(DT, way)
		var change := (s.hp - had) / s.max_hp
		lost += maxf(0.0, -change)
		healed += maxf(0.0, change)
		if called < 0.0 and (s.lord_fights() or s.lord_felled):
			called = s.t
		if n % 15 == 0 and called < 0.0:
			var about := s.enemies.filter(func(e: SimCore.Foe) -> bool: return e.ai != "none" and not e.asleep and e.pos.distance_to(s.pos) < 620.0).size()
			near += about
			quiet += 0.5 if about < 3 else 0.0
	tally[0] += lost
	tally[1] += healed
	tally[2] += s.wounds
	print("L %s %d.%d %s | %d s, called %d s, run %d | %d felled, near %.1f, quiet %d s | lost %d%% healed %d%% lowest %d%% wounds %d%s" % [who, s.chapter + 1, s.level_i + 1, s.task.kind, s.t, called, s.run_length, s.world_kills,
		near / maxf(1.0, (called if called > 0.0 else s.t) * 2.0), quiet, 100.0 * lost, 100.0 * healed, 100.0 * s.lowest, s.wounds, "" if s.won else "  FELL" if s.ended else "  STUCK " + s.goal_line()])
