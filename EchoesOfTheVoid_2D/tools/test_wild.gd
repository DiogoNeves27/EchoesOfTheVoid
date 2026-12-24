extends SceneTree
## What only one planet has: that every creature of its own does the thing it is there for, and the ground of the far planets too.
## godot --headless --path . --script res://tools/test_wild.gd

const DT := 1.0 / 60.0

var _fails := 0
var _passes := 0


func _check(ok: bool, what: String, detail: String = "") -> void:
	_passes += int(ok)
	_fails += int(not ok)
	print("%s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _initialize() -> void:
	_creatures()
	_ground()
	_champions()
	print("RESULT  passed=%d failed=%d" % [_passes, _fails])
	quit(0 if _fails == 0 else 1)


func _field(stage: String) -> Sim:
	var s := Sim.new(null, {}, 11, {})
	for c in Data.STAGES.size():
		if Data.STAGES[c].id == stage:
			s.land(c)
	s.go(0)
	s._mini_reset()
	s.weapons = []
	s.enemies.clear()
	s.world.zones.clear()
	return s


## Runs it with nobody but the ones put there and what they make. every: called each step, true to stop.
func _run(s: Sim, seconds: float, every: Callable, move := Vector2.ZERO) -> bool:
	var ours := s.enemies.map(func(e: Sim.Foe) -> String: return e.kind)
	for i in int(seconds / DT):
		s.enemies = s.enemies.filter(func(e: Sim.Foe) -> bool: return e.kind in ours or e.kind in ["egg", "waxwall"] or e.risen)
		s.chests_waiting = 0
		s.choices = []
		s.hp = s.max_hp if s.hp < 30.0 else s.hp
		s.step(DT, move)
		if every.call():
			return true
	return false


func _put(s: Sim, kind: String, far: float, n := 1) -> Sim.Foe:
	var last: Sim.Foe
	for i in n:
		for k in 24:
			var at := s.pos + Vector2.from_angle(i * 0.5 + k * TAU / 24.0) * far
			if not s.world.blocked(at, 17.0) and s.world.clear_line(at, s.pos, 14.0):
				last = s.spawn_foe(kind, at)
				last.cd = 0.4
				last.hp = 1e6
				last.max_hp = 1e6
				break
	return last


func _home(kind: String) -> String:
	for id: String in Brood.THEMES:
		var th: Dictionary = Brood.THEMES[id]
		if kind in th.ranged + th.striker + th.heavy:
			return id
	return ""


func _creatures() -> void:
	var tells := {
		"tollkeeper": func(s: Sim, e: Sim.Foe) -> bool: return s.enemies.any(func(o: Sim.Foe) -> bool: return o != e and o.hasty > 3.0),
		"skater": func(s: Sim, _e: Sim.Foe) -> bool: return s.pools.any(func(p: Dictionary) -> bool: return p.kind == "frost"),
		"burrower": func(s: Sim, e: Sim.Foe) -> bool:
			if e.under:
				e.owed = "under"
				var was := e.hp
				s.hurt_foe(e, 50.0, s.pos, 0.0, "x")
				if e.hp < was:
					e.owed = ""
			return e.owed == "under" and not e.under,
		"jammer": func(s: Sim, _e: Sim.Foe) -> bool:
			if s.jammed > 0.0 and s.dash_cd == 0.0:
				s.dashes = 0
				s.dash_cd = 1.0
			return s.t > 6.0 and s.dashes == 0 and s.dash_cd > 0.9,
		"puffer": func(s: Sim, e: Sim.Foe) -> bool:
			s.hurt_foe(e, 5.0, s.pos, 0.0, "x")
			return s.foe_shots.size() >= 7 and s.pools.any(func(p: Dictionary) -> bool: return p.kind == "spore" and p.r > 60.0),
		"welder": func(s: Sim, e: Sim.Foe) -> bool:
			for o in s.enemies:
				if o.kind != e.kind and o.hp > 9e5:
					o.hp = 1e5
				elif o.kind != e.kind and o.hp > 1.5e5:
					return true
			return false,
		"angler": func(s: Sim, _e: Sim.Foe) -> bool: return not s._reel.is_empty(),
		"echoer": func(s: Sim, e: Sim.Foe) -> bool: return s.t > 4.0 and s.trail.size() > 16 and e.pos.distance_to(s.trail[s.trail.size() - 15]) < 30.0,
		"kiter": func(_s: Sim, e: Sim.Foe) -> bool: return e.dash > 0.0,
		"trampler": func(_s: Sim, e: Sim.Foe) -> bool: return e.dash > 0.0,
		"piper": func(s: Sim, _e: Sim.Foe) -> bool: return s._shove.length() > 300.0,
		"swarmer": func(s: Sim, _e: Sim.Foe) -> bool: return s.hurt_by.has("swarmer"),
		"waxer": func(s: Sim, _e: Sim.Foe) -> bool: return s._count("still") >= 2,
		"nurse": func(s: Sim, _e: Sim.Foe) -> bool: return s._count("egg") >= 2,
		"rodman": func(s: Sim, _e: Sim.Foe) -> bool: return s.hazards.filter(func(h: Dictionary) -> bool: return h.has("bolt")).size() == 3,
		"arcer": func(s: Sim, _e: Sim.Foe) -> bool:
			var pair := s.enemies.filter(func(o: Sim.Foe) -> bool: return o.n == 2)
			if pair.size() >= 2:
				s.pos = (pair[0].pos + pair[0].mark) / 2.0
			return s.hurt_by.has("arcer"),
		"thunderhead": func(s: Sim, e: Sim.Foe) -> bool: return e.over and s.hazards.any(func(h: Dictionary) -> bool: return h.has("bolt")),
		"gnasher": func(s: Sim, _e: Sim.Foe) -> bool: return s.hazards.any(func(h: Dictionary) -> bool: return h.has("teeth") and h.t > h.warn),
		"leech": func(s: Sim, e: Sim.Foe) -> bool:
			if s.hurt_by.get("leech", 0.0) > 2.0 and e.n == 1:
				s.dash_t = 0.2
				e.owed = "shaken"
			return e.owed == "shaken" and e.n == 0,
		"raiser": func(s: Sim, _e: Sim.Foe) -> bool:
			if s.fallen.is_empty():
				s.fallen.append([s.brood.waves[0][0], s.pos + Vector2(90, 0), s.t])
			return s.enemies.any(func(o: Sim.Foe) -> bool: return o.risen),
		"cog": func(_s: Sim, e: Sim.Foe) -> bool: return e.n == 1,
		"ticker": func(s: Sim, _e: Sim.Foe) -> bool: return s.hazards.any(func(h: Dictionary) -> bool: return h.type == "circle" and h.r > 100.0),
		"pendulum": func(s: Sim, e: Sim.Foe) -> bool: return e.mark.distance_to(e.pos) > 100.0 and s.hurt_by.has("pendulum"),
		"inker": func(s: Sim, _e: Sim.Foe) -> bool: return s.inked > 0.0,
		"folder": func(s: Sim, e: Sim.Foe) -> bool: return e.n == 1 and s.foe_shots.size() >= 9,
		"scribe": func(s: Sim, _e: Sim.Foe) -> bool: return s.hazards.size() >= 8,
		"refractor": func(s: Sim, e: Sim.Foe) -> bool:
			var was := e.hp
			s.hurt_foe(e, 100.0, e.pos + Vector2.from_angle(e.aim) * 50.0, 0.0, "x")
			var front := was - e.hp
			was = e.hp
			s.hurt_foe(e, 100.0, e.pos - Vector2.from_angle(e.aim) * 50.0, 0.0, "x")
			return front < 20.0 and was - e.hp > 90.0 and not s.foe_shots.is_empty(),
		"shatterer": func(s: Sim, _e: Sim.Foe) -> bool: return s.pools.filter(func(p: Dictionary) -> bool: return p.kind == "shard").size() >= 4,
		"mirage": func(s: Sim, _e: Sim.Foe) -> bool: return s.enemies.filter(func(o: Sim.Foe) -> bool: return o.n == 2 and o.meek).size() == 2 and s.foe_shots.size() == 3,
		"shade": func(_s: Sim, e: Sim.Foe) -> bool: return e.dash > 0.0,
		"lampeater": func(s: Sim, _e: Sim.Foe) -> bool:
			if s.reso == 0.0:
				s.reso = 60.0
			return s.reso < 55.0,
		"anchorite": func(s: Sim, e: Sim.Foe) -> bool:
			if e.dash > 1.2 and e.owed == "":
				e.mark = s.pos
				e.owed = "dropped"
			return e.owed == "dropped" and e.dash < 0.2 and s.pos.distance_to(e.mark) > 60.0,
	}
	var missing := Far.FAMILIES.keys().filter(func(q: String) -> bool: return not tells.has(q) and not Far.FAMILIES[q].has("made"))
	_check(missing.is_empty() and tells.size() == 32, "32 creatures of one planet each, all looked at here", str(missing))
	var homes := {}
	for kind: String in tells:
		var home := _home(kind)
		homes[home] = homes.get(home, 0) + 1
		var s := _field(home)
		var e := _put(s, kind, 200.0, 2 if kind == "arcer" else 1)
		if kind in ["tollkeeper", "welder"]:
			var o := _put(s, s.brood.waves[0][0], 170.0)
			o.speed = 0.01
		var move := Vector2.RIGHT if kind == "echoer" else Vector2.ZERO
		var tell: Callable = tells[kind]
		_check(_run(s, 14.0, func() -> bool: return tell.call(s, e), move), "%s on %s: %s" % [kind, home, Data.FOES[kind].desc], "t=%.1f" % s.t)
	_check(homes.size() == 16, "every planet has creatures no other planet has", str(homes))
	var out := []
	for c in Data.STAGES.size():
		for seed_ in 6:
			var b := Brood.new(Data.STAGES[c], seed_)
			for kind: String in b.foes:
				if Far.FAMILIES.has(kind) and not Far.FAMILIES[kind].has("made") and _home(kind) != Data.STAGES[c].id and not b.foes[kind].has("from"):
					out.append([Data.STAGES[c].id, kind])
	_check(out.is_empty(), "they stay on their own planets", str(out))


func _ground() -> void:
	for kind: String in ["gust", "honey", "rod", "heart", "hand", "ink", "focus", "lamp"]:
		var s := _field("steppe")
		var z := {"kind": kind, "pos": s.pos, "r": 200.0, "dir": Vector2.RIGHT, "turn": 1.0, "phase": 0.0}
		s.world.zones.append(z)
		s.pos += Vector2(70, 20)
		var from := s.pos
		var e := _put(s, s.brood.waves[0][0], 60.0)
		e.speed = 0.01
		var whole := e.hp
		var tell: Callable = {
			"gust": func() -> bool: return s.pos.distance_to(from) > 100.0,
			"honey": func() -> bool: return s.mired > 0.0 and e.slow > 0.0,
			"rod": func() -> bool: return s.hurt_by.has("ground circle") and e.hp < whole,
			"heart": func() -> bool: return s.pos.distance_to(from) > 50.0 and e.hasty > 0.0,
			"hand": func() -> bool: return s.hurt_by.has("zone"),
			"ink": func() -> bool: return s.inked > 0.0 and e.hp < whole,
			"focus": func() -> bool:
				s.pos = Sim.focus_at(z, s.t)
				return s.hurt_by.has("zone"),
			"lamp": func() -> bool: return e.lit > 0.0 and e.slow > 0.0,
		}[kind]
		_check(_run(s, 14.0, tell), "the ground: %s" % kind, "t=%.1f" % s.t)
	var quick := _field("steppe")
	var slow := _field("steppe")
	slow.world.zones.append({"kind": "honey", "pos": slow.pos, "r": 900.0, "dir": Vector2.RIGHT, "turn": 1.0, "phase": 0.0})
	var a := quick.pos
	_run(quick, 0.6, func() -> bool: return false, Vector2.DOWN)
	_run(slow, 0.6, func() -> bool: return false, Vector2.DOWN)
	_check(slow.pos.distance_to(a) < quick.pos.distance_to(a) * 0.7, "honey holds the hero back", "%.0f of %.0f" % [slow.pos.distance_to(a), quick.pos.distance_to(a)])


func _champions() -> void:
	for affix: String in More.ELITES:
		var s := _field("steppe")
		var e := s.spawn_foe(s.brood.waves[0][0], s.world.push_out(s.pos + Vector2(140, 0), 14.0), affix)
		e.speed = maxf(e.speed, 1.0) * 0.01
		e.hp = 1e5
		e.max_hp = 2e5
		e.meek = true
		var from := e.pos
		var here := s.pos
		var tell: Callable = {
			"warping": func() -> bool: return e.pos.distance_to(from) > 100.0,
			"siphoning": func() -> bool: return s.hurt_by.has("champion") and e.hp > 1.01e5,
			"freezing": func() -> bool: return s.chill > 0.0,
			"anchored": func() -> bool: return s.pos.distance_to(here) > 40.0,
		}[affix]
		_check(_run(s, 8.0, tell), "a %s champion" % affix)
