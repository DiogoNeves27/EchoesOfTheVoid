extends SceneTree
## The promise of the game's contents, counted: sixteen of this, thirty-two of that, and nothing without a name, a line, a picture and a sound.
##   godot --headless --path . -s tools/test_content.gd

var _fails := 0
var _passes := 0


func _check(ok: bool, what: String, detail: String = "") -> void:
	print("%s  %s%s" % ["PASS" if ok else "FAIL", what, "" if detail == "" else "  (" + detail + ")"])
	_passes += int(ok)
	_fails += int(not ok)


func _art(name: String) -> bool:
	return ResourceLoader.exists("res://assets/art/%s.png" % name)


func _none(what: String, bad: Array) -> void:
	_check(bad.is_empty(), what, str(bad.slice(0, 6)) if not bad.is_empty() else "")


func _words(table: Dictionary, line: String) -> Array:
	return table.keys().filter(func(id: String) -> bool: return String(table[id].get("name", "")).length() < 2 or String(table[id].get(line, "")).length() < 5)


func _initialize() -> void:
	var evolved := Data.WEAPONS.keys().filter(func(id: String) -> bool: return Data.WEAPONS[id].get("evolved", false))
	var stock := {"planets": [Data.STAGES.size(), 16], "tyrants": [Data.BOSSES.size(), 16], "heroes": [Data.CHARACTERS.size(), 16], "weapons": [Data.WEAPONS.size() - evolved.size(), 36], "evolutions": [evolved.size(), 36],
		"disciplines": [Data.PASSIVES.size(), 36], "bonds": [Data.BONDS.size(), 16], "artifacts": [Data.ARTIFACTS.size(), 32], "upgrades": [Data.PERKS.size(), 30], "new encounters": [Strange.KINDS.size(), 18]}
	for what: String in stock:
		_check(stock[what][0] == stock[what][1], "%d %s" % [stock[what][1], what], str(stock[what][0]))
	var fresh := Data.FOES.keys().filter(func(id: String) -> bool: return Far.FAMILIES.has(id))
	_check(fresh.size() >= 32, "at least 32 new families of creatures", "%d new of %d" % [fresh.size(), Data.FOES.size()])
	var ais := {}
	for id: String in fresh:
		ais[Data.FOES[id].ai] = true
	_check(ais.size() == fresh.size(), "and no two of them behave by the same rules", "%d ways" % ais.size())
	_check(Data.ELITES.size() >= 8, "champions of many kinds", str(Data.ELITES.size()))

	_none("every weapon, discipline, artifact, hero, achievement, creature and tyrant has its words", Data.WEAPONS.keys().filter(func(id: String) -> bool: return Data.WEAPONS[id].levels.size() < 1 or Data.WEAPONS[id].levels.any(func(q: String) -> bool: return q.length() < 4)) + Data.PASSIVES.keys().filter(func(id: String) -> bool: return Data.PASSIVES[id].levels.size() != Data.PASSIVES[id].max)
		+ _words(Data.ARTIFACTS, "line") + _words(Data.ACHIEVEMENTS, "desc") + _words(Data.FOES, "desc").filter(func(q: String) -> bool: return q != "urn"))
	_none("no two things of a kind share a name", _twins(Data.WEAPONS) + _twins(Data.PASSIVES) + _twins(Data.ARTIFACTS) + _twins(Data.ACHIEVEMENTS) + _twins(Data.CHARACTERS) + _twins(Data.FOES) + _twins(Data.BOSSES))
	_none("each has its own icon", (Data.WEAPONS.keys() + Data.PASSIVES.keys() + Data.ARTIFACTS.keys() + Data.PERKS.map(func(p: Dictionary) -> String: return p.id)).filter(func(id: String) -> bool: return not id in View.ICONS))
	_none("heroes and tyrants have their sheets", (Data.CHARACTERS.keys() + Data.BOSSES.keys()).filter(func(id: String) -> bool: return not _art(id)))
	_none("every sound that is named exists", Sfx.NAMES.filter(func(n: String) -> bool: return not ResourceLoader.exists("res://assets/audio/%s.wav" % n)))
	var files := {}
	for n: String in Sfx.NAMES:
		files.get_or_add(FileAccess.get_md5("res://assets/audio/%s.wav" % n), []).append(n)
	_none("and no two are the same", files.values().filter(func(a: Array) -> bool: return a.size() > 1))

	_none("every planet has its past, in three parts", Data.STAGES.filter(func(st: Dictionary) -> bool: return Lore.PAST.get(st.id, []).size() != 3).map(func(st: Dictionary) -> String: return st.id))
	var homes := {}
	for kind: String in Strange.KINDS:
		for id: String in Strange.KINDS[kind][3]:
			homes[id] = true
	_check(homes.size() == 16 and homes.keys().all(func(id: String) -> bool: return Data.STAGES.any(func(st: Dictionary) -> bool: return st.id == id)), "every planet has an encounter of its own", str(homes.keys()))
	var lords := {}
	var holes := []
	var levels := 0
	var forms := {}
	for i in Data.STAGES.size():
		var st: Dictionary = Data.STAGES[i]
		var all := Planets.levels(i)
		levels += all.size()
		forms[st.id] = {}
		for l: Dictionary in all:
			forms[st.id][l.get("form", 0)] = true
			if l.kind == "boss":
				if l != all[-1] or not Data.BOSSES.has(st.boss):
					holes.append("%s: tyrant out of place" % st.id)
			else:
				var m := Minibosses.of(st.id, l.id)
				if m.is_empty() or m.moves.size() < 2:
					holes.append("%s/%s" % [st.id, l.id])
				else:
					lords[m.name] = [m.layers, m.tones]
		if all[-1].kind != "boss":
			holes.append("%s has no tyrant" % st.id)
	_none("every level has its miniboss, every last one its tyrant", holes)
	_check(lords.size() == levels - 16, "all minibosses are different", "%d in %d levels" % [lords.size(), levels])
	var looks := {}
	for n: String in lords:
		looks[str(lords[n])] = n
	_check(looks.size() == lords.size(), "and none is another in new colours", "%d looks" % looks.size())
	_none("every planet has at least three kinds of ground plan", forms.keys().filter(func(id: String) -> bool: return forms[id].size() < 3))
	var changed := 0
	for i in Data.STAGES.size():
		var all := Planets.levels(i)
		var got := range(all.size()).filter(func(l: int) -> bool: return all[l].kind != "boss").map(func(l: int) -> String: return Planets.lord_of(77, i, l, "strange"))
		var own := all.filter(func(l: Dictionary) -> bool: return l.kind != "boss").map(func(l: Dictionary) -> String: return l.id)
		var sorted := got.duplicate()
		var plain := own.duplicate()
		sorted.sort()
		plain.sort()
		changed += int(sorted == plain and range(own.size()).all(func(k: int) -> bool: return own[k] != got[k]) and Planets.lord_of(77, i, 0, "calm") == all[0].id)
	_check(changed == 16, "on a planet freed before, every miniboss has moved", str(changed))
	_none("every way to a hero can be earned", Data.CHARACTERS.keys().filter(func(id: String) -> bool: return Data.CHARACTERS[id].has("unlock") and not Data.ACHIEVEMENTS.has(Data.CHARACTERS[id].unlock)))
	print("RESULT  passed=%d failed=%d" % [_passes, _fails])
	quit(0 if _fails == 0 else 1)


func _twins(table: Dictionary) -> Array:
	var names := {}
	return table.keys().filter(func(id: String) -> bool:
		var n: String = table[id].name
		var twice := names.has(n)
		names[n] = true
		return twice)
