class_name UiHeroes
## The company: sixteen to choose from, and a stage for the one looked at.

## What stands for a hero's trait, dash and ultimate.
const SIGNS := {"wanderer": ["momentum", "fleet", "surge"], "aster": ["star", "gate", "clock"], "brann": ["bulwark", "might", "stone"], "nyx": ["seed", "stride", "storm"],
	"cassia": ["riposte", "haste", "bulwark"], "sable": ["moons", "leave", "cruelty"], "orin": ["focus", "knot", "hunger"], "maren": ["harvest", "reach", "legion"],
	"ilka": ["scythe", "swiftdash", "lash"],
	"dorn": ["stoneheart", "sunder", "meteor"],
	"vesna": ["kinship", "hornets", "swarmlord"],
	"ruun": ["farsight", "railbow", "horizon"],
	"thessaly": ["secondwind", "thorns", "wildwood"],
	"corvin": ["bell", "hourglass", "tempo"],
	"lior": ["mirror", "leave", "gallery"],
	"solenne": ["vigil", "moons", "eclipse"]}


static func draw(u: Ui) -> void:
	var save: Save = u.game.save
	var a := u.area()
	var keys := u.k == 1
	var hero: Dictionary = Data.CHARACTERS[u.looked]
	if keys:
		u.header("Choose your hero")
		u.t("%d of %d have joined" % [Data.CHARACTERS.keys().filter(save.unlocked).size(), Data.CHARACTERS.size()], Vector2(26, 34), Ui.DIM, 0, u.fine)
		_stage(u, u.looked, Rect2(16, 42, 200, 186))
		_words(u, u.looked, Rect2(228, 14, 396, 214))
	else:
		var r := Rect2(a.position + Vector2(272, 0), Vector2(a.size.x - 272.0, a.size.y - 52.0))
		u.panel(r, hero.color)
		_stage(u, u.looked, Rect2(r.position + Vector2(4, 2), Vector2(92, 92)))
		_words(u, u.looked, r.grow_individual(-8, -8, -8, -4))
	for id: String in Data.CHARACTERS:
		_tile(u, id)
	var line := "The first planet is gentle. Every one after it is harder."
	var about := "One journey crosses sixteen worlds, drawn anew each time. It is saved at every gate."
	if keys:
		u.t(line, Vector2(290, 326), Ui.BONE, 1, u.fine, 1)
		u.t(about, Vector2(290, 338), Ui.DIM, 1, u.fine)
	else:
		u.lines(about, Vector2(a.position.x, u.lines(line, Vector2(a.position.x, a.position.y + 188.0), 262.0, 2, Ui.BONE, 0, u.fine) + 4.0), 262.0, 3, Ui.DIM, 0, u.fine)
	u.draw_button("Back")
	u.draw_button("Begin", "-" if save.unlocked(u.looked) else "Not yet with you", 1)


static func _tile(u: Ui, id: String) -> void:
	var r := u.rect(id)
	var hero: Dictionary = Data.CHARACTERS[id]
	var free: bool = u.game.save.unlocked(id)
	var on := id == u.looked
	var c: Color = hero.color
	var keys := u.k == 1
	if on:
		Kit.halo(u, r, Color(c, 0.45), 9.0)
	Kit.fill(u, Kit.shape(r, 7.0), Color(c.darkened(0.45), 0.9) if on else Color(0.1, 0.15, 0.23, 0.88 if free else 0.5), Color(c.darkened(0.85), 0.95) if on else Color(0.03, 0.05, 0.09, 0.9 if free else 0.6))
	var at := Vector2(r.get_center().x, r.position.y + (14.0 if keys else 15.0))
	if free:
		Kit.glow(u, at + Vector2(0, 5), 18.0, Color(c, 0.4 if on else 0.16), 0.5)
	u.sprite(id, at, 2, u.stride() if on and free else 0, (Color.WHITE if on else Color(0.82, 0.86, 0.93)) if free else Color(0.07, 0.1, 0.16), 0.67, r.grow(-1.0))
	if not free:
		u.icon("lock", at - Vector2(6, 6), 12.0)
	var tint := Color.WHITE if on else (Ui.SOFT if free else Ui.DIM)
	u.draw_rect(Rect2(r.position.x, r.end.y - 14.0, r.size.x, 14.0), Color(0.02, 0.04, 0.08, 0.75))
	u.fit(hero.name.trim_prefix("The "), Vector2(r.get_center().x, r.end.y - 7.0 - u.fine * 0.35), r.size.x - 4.0, tint, 1, u.fine, 1)
	if id == u.game.save.hero:  # the one who sets out
		u.draw_rect(Rect2(r.position.x, r.end.y - 2, r.size.x, 2), Kit.soft(c))
		u.draw_colored_polygon(PackedVector2Array([Vector2(r.position.x + 5, r.position.y + 5), Vector2(r.position.x + 13, r.position.y + 5), Vector2(r.position.x + 9, r.position.y + 11)]), Kit.soft(Color.WHITE))
	var lit: float = u._heat.get(id, 0.0)
	if on or lit > 0.0:
		Kit.brackets(u, r.grow(2.5 + sin(u.opened * 5.0) * 0.5), Color(c.lightened(0.35), 1.0 if on else lit))


## How far along the requirement of a locked hero is, in words, or nothing when it cannot be counted.
static func progress(save: Save, id: String) -> String:
	match Data.CHARACTERS[id].get("unlock", ""):
		"boss3":
			return "%d of 3 so far" % mini(3, save.stages.values().filter(func(e: Dictionary) -> bool: return e.wins > 0).size())
		"depth5":
			return "Farthest so far: %s" % Data.STAGES[save.depth].name if save.runs > 0 or save.depth > 0 else ""
	return ""


## The hero in the light of their own colour, turning slowly.
static func _stage(u: Ui, id: String, r: Rect2) -> void:
	var c: Color = Data.CHARACTERS[id].color
	var free: bool = u.game.save.unlocked(id)
	var mid := r.get_center()
	var big := r.size.x > 120.0
	var reach := r.size.x * 0.5
	var foot := mid + Vector2(0, r.size.y * 0.2)
	Kit.glow(u, mid, reach * 1.35, Color(c, 0.42 if free else 0.16))
	for i in 3 if big else 2:  # rings of light on the floor
		var turn := u.opened * (0.5 - i * 0.35)
		var wide := reach * (0.92 - i * 0.2)
		var ring := PackedVector2Array()
		for q in 41:
			ring.append(foot + Vector2.from_angle(q * TAU / 40.0) * wide * Vector2(1.0, 0.42))
		u.draw_polyline(ring, Kit.soft(c, 0.3 if free else 0.12), 1.0, true)
		for q in 3:
			var part := PackedVector2Array()
			for e in 9:
				part.append(foot + Vector2.from_angle(turn + q * TAU / 3.0 + e * 0.07) * wide * Vector2(1.0, 0.42))
			u.draw_polyline(part, Kit.soft(c.lightened(0.3), 0.9 if free else 0.3), 1.5, true)
	Kit.glow(u, foot, reach * 0.7, Color(0, 0, 0, 0.55), 0.42)
	var turn := int(maxf(0.0, u.opened - 2.0) / 0.55) % 14  # faces you a while, then goes round once
	var dir := 2 if turn > 7 else (2 + turn) % 8
	u.sprite(id, mid - Vector2(0, 12 if big else 8), dir, u.stride() if free else 0, Color.WHITE if free else Color(0.05, 0.08, 0.13), 2.67 if big else 1.67)
	for i in 7 if big and free else 0:  # sparks rising
		var k := fposmod(u.opened * 0.22 + i * 0.37, 1.0)
		u.draw_rect(Rect2(mid + Vector2(sin(i * 4.7) * reach * 0.8, r.size.y * (0.4 - k * 0.85)), Vector2(1.5, 1.5)), Kit.soft(c.lightened(0.4), sin(k * PI) * 0.8))
	if not free:
		u.gem("lock", mid - Vector2(0, 6 if big else 0), 20.0 if big else 15.0, Ui.GOLD, 0.5)


static func _words(u: Ui, id: String, r: Rect2) -> void:
	var hero: Dictionary = Data.CHARACTERS[id]
	var free: bool = u.game.save.unlocked(id)
	var c: Color = hero.color
	var keys := u.k == 1
	var x := r.position.x + (0.0 if keys else 92.0)
	var wide := r.end.x - x
	var y := r.position.y
	u.t(hero.name, Vector2(x, y), Color.WHITE, 0, u.grand if keys else u.head + 1, 2)
	u.t(hero.title, Vector2(x + Kit.width(hero.name, u.grand if keys else u.head + 1, 2) + 10.0, y + (8.0 if keys else 1.0)), c, 0, u.lead if keys else u.fine, 1)
	y += 26.0 if keys else 19.0
	if free:
		u.lines(hero.blurb, Vector2(x, y), wide, 1 if keys else 3, Ui.SOFT, 0, u.lead if keys else u.fine)
	else:
		var far := progress(u.game.save, id)
		u.icon("lock", Vector2(x - 2, y - 5), 16.0)
		u.lines("%s%s" % [hero.unlock_line, ". " + far if far != "" else ""], Vector2(x + 17, y), wide - 17.0, 1 if keys else 3, Ui.GOLD, 0, u.lead if keys else u.fine, 1)
	y = r.position.y + (45.0 if keys else 66.0)
	var rows := [["Health", (hero.hp - 50.0) / 90.0], ["Speed", (hero.speed - 0.8) / 0.32], ["Dash", (3.6 - hero.dash_cd + (hero.dashes - 1) * 0.8) / 2.4]]
	for i in rows.size():  # against the other heroes
		var gap := wide / 3.0
		u.t(rows[i][0], Vector2(x + i * gap, y), Ui.SOFT, 0, u.fine)
		var open := 1.0 - pow(1.0 - clampf(u.opened * 2.5 - i * 0.2, 0.0, 1.0), 3.0) if Kit.log == null else 1.0
		if keys:
			u.bar(Rect2(x + i * gap + 34.0, y + 0.5, gap - 48.0, 5), rows[i][1] * open, c)
		else:
			u.bar(Rect2(x + i * gap, y + 12.0, gap - 8.0, 4), rows[i][1] * open, c)
	# the weapon
	y = r.position.y + (62.0 if keys else 92.0)
	var box := Rect2(r.position.x, y, r.size.x, 56.0 if keys else 46.0)
	u.plate(box, c, 1.5)
	var w: Dictionary = Data.WEAPONS[hero.weapon]
	u.gem(hero.weapon, Vector2(box.position.x + (30.0 if keys else 23.0), box.get_center().y), 22.0 if keys else 17.0, c, 0.6)
	var tx := box.position.x + (62.0 if keys else 48.0)
	var evolution: Dictionary = Data.EVOLUTIONS.filter(func(v: Dictionary) -> bool: return v.from == hero.weapon)[0]
	var room := box.size.x - (62.0 if keys else 48.0) - (124.0 if keys else 6.0)
	if keys:
		u.t("Starting weapon", Vector2(tx, y + 9), c.lightened(0.2), 0, u.fine, 1)
		u.t(w.name, Vector2(tx, y + 20), Color.WHITE, 0, u.head, 2)
		u.lines(w.levels[0], Vector2(tx, y + 37), room, 2, Ui.BONE)
		var ex := box.end.x - 116.0
		u.draw_rect(Rect2(ex - 8.0, y + 8.0, 1.0, box.size.y - 16.0), Kit.soft(Ui.VIOLET, 0.4))
		u.t("Evolves into", Vector2(ex, y + 9), Ui.VIOLET, 0, u.fine, 1)
		u.icon(evolution.to, Vector2(ex - 1.0, y + 19), 24.0)
		u.lines(Data.WEAPONS[evolution.to].name, Vector2(ex + 27, y + 21), 86.0, 2, Color("ffe7b0"), 0, u.body, 1)
		u.fit("with %s" % Data.PASSIVES[evolution.with].name, Vector2(ex, y + 45), 114.0, Ui.SOFT, 0, u.fine)
	else:
		u.fit(w.name, Vector2(tx, y + 6), room, Color.WHITE, 0, u.lead, 2)
		u.lines(w.levels[0], Vector2(tx, y + 20), room, 2, Ui.BONE, 0, u.fine)
	# what only this hero can do
	y = box.end.y + (7.0 if keys else 4.0)
	var parts := [["Trait", hero.trait_name, hero.trait_line], ["Dash", hero.dash_name, hero.dash_line], ["Ultimate", hero.ult_name, hero.ult_line]]
	for i in 3:
		var p: Array = parts[i]
		var tint: Color = [c, Ui.CYAN, Ui.GOLD][i]
		if keys:
			var gap := (r.size.x + 7.0) / 3.0
			var b := Rect2(r.position.x + i * gap, y, gap - 7.0, r.end.y - y)
			u.panel(b, tint, 0.9)
			u.gem(SIGNS[id][i], b.position + Vector2(21, 23), 14.0, tint, 0.4)
			u.t(p[0], b.position + Vector2(42, 11), tint, 0, u.fine, 1)
			u.fit(p[1], b.position + Vector2(42, 22), b.size.x - 48.0, Color.WHITE, 0, u.lead, 2)
			u.lines(p[2], b.position + Vector2(9, 45), b.size.x - 16.0, 4, Ui.BONE)
		else:
			var tall := minf(66.0, (r.end.y - y - 6.0) / 3.0)
			var in_y := maxf(6.0, tall * 0.5 - 17.0)
			var b := Rect2(r.position.x, y + i * (tall + 3.0), r.size.x, tall)
			u.plate(b, tint, 1.0)
			u.gem(SIGNS[id][i], Vector2(b.position.x + 23.0, b.get_center().y), 15.0, tint, 0.3)
			u.t(p[0], Vector2(b.end.x - 6, b.position.y + in_y), tint, 2, u.fine)
			u.fit(p[1], b.position + Vector2(48, in_y), b.size.x - 110.0, Color.WHITE, 0, u.lead, 2)
			u.lines(p[2], b.position + Vector2(48, in_y + 14.0), b.size.x - 54.0, 2, Ui.BONE, 0, u.fine)
