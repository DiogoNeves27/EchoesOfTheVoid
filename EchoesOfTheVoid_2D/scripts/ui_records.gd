class_name UiRecords
## What has been done and met: achievements, creatures, tyrants, and everything ever carried.

static var _broods := {}  # [world, seed] -> Brood, for the creatures


static func _kinds() -> Array:
	return Data.FOES.keys().filter(func(q: String) -> bool: return q != "urn")


static func _per_page(u: Ui) -> int:
	return [16 if u.k == 1 else 8, 12 if u.k == 1 else 8, 8, 1, 1][u.tab]


static func pages(u: Ui) -> int:
	return ceili([Data.ACHIEVEMENTS.size(), _kinds().size(), Data.STAGES.size() * 3, _arms() + ceili(Data.ARTIFACTS.size() / 12.0), 4][u.tab] / float(_per_page(u)))


## Pages of weapons, sixteen to a page; the artifacts follow.
static func _arms() -> int:
	return ceili(Data.EVOLUTIONS.size() / 16.0)


static func draw(u: Ui) -> void:
	var a := u.area()
	if u.k == 1:
		u.header("Records")
	for i in Ui.TABS.size():
		u.chip(Ui.TABS[i], i == u.tab)
	var top := u.rect(Ui.TABS[0]).end.y + 7.0
	var side := 16.0 if u.k == 1 else 0.0
	var room := Rect2(a.position.x + side, top, a.size.x - side * 2.0, u.rect("Back").position.y - 6.0 - top)
	match u.tab:
		0: _achievements(u, room)
		1: _creatures(u, room)
		2:
			if u.page < 2:
				_worlds(u, room)
			else:
				_past(u, room)
		4: _mastery(u, room)
		_:
			if u.page < _arms():
				_weapons(u, room)
			else:
				_artifacts(u, room)
	for label: String in ["<", ">", "Back"]:
		u.draw_button(label)
	if pages(u) > 1:
		u.t("%d of %d" % [u.page + 1, pages(u)], Vector2((u.rect("<").end.x + u.rect(">").position.x) * 0.5, u.rect("<").get_center().y - u.lead * 0.35), Ui.BONE, 1, u.lead, 1)
	var sum: String = ["%d of %d earned" % [u.game.save.achieved.size(), Data.ACHIEVEMENTS.size()], "%d of %d met" % [_kinds().filter(func(q: String) -> bool: return u.game.save.bestiary.get(q, 0) > 0).size(), _kinds().size()],
		"%d of %d broken" % [range(Data.STAGES.size()).filter(func(i: int) -> bool: return u.game.save.freed(i)).size(), Data.STAGES.size()],
		"%d of %d weapons, %d of %d artifacts" % [u.game.save.seen.weapons.size(), Data.WEAPONS.size(), u.game.save.seen.artifacts.size(), Data.ARTIFACTS.size()],
		"%d of %d crests, %d levels surveyed" % [range(Data.STAGES.size()).filter(func(i: int) -> bool: return Legacy.crest(u.game.save, i)).size(), Data.STAGES.size(), Legacy.surveyed(u.game.save)]][u.tab]
	if u.k == 1:
		u.t(sum, Vector2(624, 334), Ui.GOLD, 2, u.lead, 1)
	else:
		u.lines(sum, Vector2(u.rect("Back").end.x + 12.0, u.rect("Back").get_center().y - (4.0 if Kit.width(sum, u.fine, 1) < u.rect("<").position.x - u.rect("Back").end.x - 18.0 else 10.0)), u.rect("<").position.x - u.rect("Back").end.x - 18.0, 2, Ui.GOLD, 0, u.fine, 1)


## The place of the i-th thing on this page, in so many columns and rows.
static func _cell(room: Rect2, i: int, cols: int, rows: int) -> Rect2:
	var size := Vector2(floorf((room.size.x - (cols - 1) * 6.0) / cols), floorf((room.size.y - (rows - 1) * 4.0) / rows))
	return Rect2(room.position + Vector2(i % cols, i / cols) * (size + Vector2(6, 4)), size)


## The surface of one entry: lit in its colour once it is known.
static func _entry(u: Ui, r: Rect2, known: bool, c: Color) -> void:
	Kit.fill(u, Kit.shape(r, 5.0), Kit.GLASS, Kit.GLASS)
	u.plate(r, c if known else Color(0.4, 0.5, 0.64), 1.5 if known else 0.7)
	if known:
		u.draw_rect(Rect2(r.position, Vector2(2, r.size.y - 5.0)), Kit.soft(c))


static func _achievements(u: Ui, room: Rect2) -> void:
	var save: Save = u.game.save
	var n := _per_page(u)
	var keys := u.k == 1
	var ids := Data.ACHIEVEMENTS.keys().slice(u.page * n, u.page * n + n)
	for i in ids.size():
		var d: Dictionary = Data.ACHIEVEMENTS[ids[i]]
		var got: bool = save.achieved.has(ids[i])
		var r := _cell(room, i, 2, n / 2)
		_entry(u, r, got, Ui.GOLD)
		var mid := Vector2(r.position.x + (17.0 if keys else 23.0), r.get_center().y)
		u.gem("crown" if got else "lock", mid, 11.0 if keys else 15.0, Ui.GOLD if got else Ui.LINE, 0.4 if got else 0.0, Color.WHITE if got else Color(0.55, 0.6, 0.7))
		var joins: Array = Data.CHARACTERS.keys().filter(func(h: String) -> bool: return Data.CHARACTERS[h].get("unlock", "") == ids[i])
		var x := r.position.x + (34.0 if keys else 46.0)
		var prize := str(d.relics)
		var room_right := Kit.width(prize, u.body, 1) + 28.0
		var line: String = (d.desc if got or not d.has("hint") else "Hidden. " + d.hint) + (". Brings %s" % Data.CHARACTERS[joins[0]].name if not joins.is_empty() else "")
		var y := r.get_center().y - u.lead * 0.95
		u.fit(d.name, Vector2(x, y), r.end.x - x - room_right, Color.WHITE if got else Ui.SOFT, 0, u.lead if keys else u.body, 1)
		if keys:
			u.fit(line, Vector2(x, y + 12.5), r.end.x - x - room_right, Ui.SOFT if got else Ui.DIM, 0, u.fine)
		else:
			u.lines(line, Vector2(x, y + 12.0), r.end.x - x - room_right, 2, Ui.SOFT if got else Ui.DIM, 0, u.fine)
		u.t(prize, Vector2(r.end.x - 8, r.get_center().y - u.body * 0.35), Ui.GOLD if got else Ui.DIM, 2, u.body, 1)
		u.icon("relic", Vector2(r.end.x - 25.0 - Kit.width(prize, u.body, 1), r.get_center().y - 8.0), 16.0, Color.WHITE if got else Color(0.5, 0.55, 0.65))


static func last_met(save: Save, family: String) -> Dictionary:
	var m: Array = save.met.get(family, [Brood.home(family), 1])
	if not _broods.has(m):
		_broods[m] = Brood.new(Data.STAGES.filter(func(s: Dictionary) -> bool: return s.id == m[0])[0], m[1])
	if not _broods[m].foes.has(family):  # met as a stray, somewhere it does not live
		m = [Brood.home(family), 1]
		if not _broods.has(m):
			_broods[m] = Brood.new(Data.STAGES.filter(func(s: Dictionary) -> bool: return s.id == m[0])[0], 1)
	return _broods[m].foes[family]


static func _creatures(u: Ui, room: Rect2) -> void:
	var save: Save = u.game.save
	var n := _per_page(u)
	var keys := u.k == 1
	var kinds := _kinds().slice(u.page * n, u.page * n + n)
	for i in kinds.size():
		var family: Dictionary = Data.FOES[kinds[i]]
		var seen: int = save.bestiary.get(kinds[i], 0)
		var r := _cell(room, i, 3 if keys else 2, 4)
		_entry(u, r, seen > 0, Ui.VIOLET)
		var mid := Vector2(r.position.x + 31.0, r.get_center().y)
		if seen == 0:
			u.t("?", mid - Vector2(0, 6), Ui.LINE, 1, 18, 2)
			u.t("Not met yet", Vector2(r.position.x + 62, mid.y - u.body * 0.35), Ui.DIM)
			continue
		Kit.glow(u, mid, 32.0, Color(Ui.VIOLET, 0.3))
		var foe := last_met(save, kinds[i])  # the last one felled, put together again from its seed
		var step := int(u.game.view.clock * 5.0 + i) % 4
		var size := Ui.crisp(0.67 if foe.look.size == "l" else 1.0, 1.0)
		var name := Art.of(foe)
		if name != "":
			u.game.view._cell(u, u.game.view.card(name), mid, 2, step, false, Kit.soft(Color.WHITE), size)
		else:
			u.game.view.creature(u, foe, mid, 2, step, false, Kit.soft(Color.WHITE), size)
		var x := r.position.x + 62.0
		var wide := r.end.x - x - 6.0
		var y := r.position.y + (8.0 if keys else 7.0)
		var count := Ui.thousands(seen)
		u.fit(family.name, Vector2(x, y), wide - Kit.width(count, u.fine, 1) - 6.0, Color.WHITE, 0, u.lead, 1)
		u.t(count, Vector2(r.end.x - 7, y + 1), Ui.GOLD, 2, u.fine, 1)
		Kit.pips(u, Vector2(r.position.x + 18.0, r.end.y - 7.0), Legacy.rank(seen, Legacy.STUDY), 3, Ui.GOLD, Vector2(8, 3))
		u.lines(family.desc, Vector2(x, y + u.lead * 1.25), wide, 2, Ui.SOFT, 0, u.fine)
		if keys:
			var tier := Legacy.rank(seen, Legacy.STUDY)
			u.fit(["%d more to study" % (Legacy.STUDY[0] - seen), "Last: %s" % foe.name, "Studied: +4% damage", "Fully studied: +8% damage"][tier], Vector2(x, r.end.y - 11), wide, Ui.VIOLET if tier < 2 else Ui.GOLD, 0, u.fine)


static func _worlds(u: Ui, room: Rect2) -> void:
	var save: Save = u.game.save
	for n in mini(8, Data.STAGES.size() - u.page * 8):
		var i := u.page * 8 + n
		var st: Dictionary = Data.STAGES[i]
		var entry: Dictionary = save.stages.get(st.id, {"wins": 0, "best": 0})
		var r := _cell(room, n, 2, 4)
		var met: bool = entry.best > 0 or entry.wins > 0
		var won: bool = entry.wins > 0
		_entry(u, r, won, st.color)
		var mid := Vector2(r.position.x + 38.0, r.get_center().y)
		if won:
			Kit.glow(u, mid, 42.0, Color(st.color, 0.4), 0.75)
		u.sprite(st.boss, mid, 2, int(u.game.view.clock * 3.0) % 4 if won else 0, Color.WHITE if won else Color(0.09, 0.12, 0.19), 0.34)
		if not won:
			u.icon("lock", mid - Vector2(8, 8), 16.0)
		var x := r.position.x + 76.0
		var y := r.get_center().y - u.lead * 1.5
		u.fit(Data.BOSSES[st.boss].name if won else "Unbroken", Vector2(x, y), r.end.x - x - 8.0, Color.WHITE if won else Ui.SOFT, 0, u.lead, 2)
		u.t("World %d, %s" % [i + 1, st.name if met else "not reached"], Vector2(x, y + u.lead * 1.3), Ui.SOFT if met else Ui.DIM, 0, u.fine)
		if met:
			var line := "Levels %d of %d, seen %d%%" % [save.levels_cleared(i), Planets.levels(i).size(), Legacy.charted(save, i)]
			u.fit(line, Vector2(x, y + u.lead * 1.3 + u.fine * 1.4), r.end.x - x - 8.0, Ui.GOLD if Legacy.crest(save, i) else Ui.SOFT, 0, u.fine)
		if Legacy.crest(save, i):
			u.icon("crown", Vector2(r.end.x - 20.0, r.end.y - 20.0), 14.0)


## What the planets were before, four to a page: it comes to light as they are explored.
static func _past(u: Ui, room: Rect2) -> void:
	for n in 4:
		var i := (u.page - 2) * 4 + n
		var st: Dictionary = Data.STAGES[i]
		var told := Lore.told(u.game.save, i)
		var r := _cell(room, n, 2, 2)
		_entry(u, r, told > 0, st.color)
		var x := r.position.x + 10.0
		var y := r.position.y + 7.0
		u.fit(st.name if u.game.save.visited(i) else "World %d" % (i + 1), Vector2(x, y), r.size.x - 70.0, Color.WHITE if told > 0 else Ui.SOFT, 0, u.lead, 2)
		u.t("%d of 3" % told, Vector2(r.end.x - 9.0, y), Ui.GOLD if told == 3 else Ui.DIM, 2, u.fine)
		y += u.lead * 1.5
		for k in told:
			y = u.lines(Lore.PAST[st.id][k], Vector2(x, y), r.size.x - 20.0, 3, Ui.BONE, 0, u.body) + 3.0
		if told < 3:
			u.t("See %d%% of this world to learn more" % Lore.OPENS[told], Vector2(x, y), Ui.DIM, 0, u.body)


## Every weapon beside what it becomes.
static func _weapons(u: Ui, room: Rect2) -> void:
	var seen: Dictionary = u.game.save.seen
	var all := Data.EVOLUTIONS.slice(u.page * 16, u.page * 16 + 16)
	for i in all.size():
		var v: Dictionary = all[i]
		var r := _cell(room, i, 4, 4)
		var both: bool = seen.weapons.has(v.to)
		var one: bool = seen.weapons.has(v.from)
		_entry(u, r, one or both, Ui.VIOLET if both else Ui.CYAN)
		for side in 2:
			var known: bool = one if side == 0 else both
			var mid := Vector2(r.position.x + 18.0, r.position.y + r.size.y * (0.27 + side * 0.47))
			u.gem(v.from if side == 0 else v.to, mid, 12.0, (Ui.CYAN if side == 0 else Ui.GOLD) if known else Ui.LINE, 0.0, Color.WHITE if known else Color(0.05, 0.07, 0.11))
			var name: String = Data.WEAPONS[v.from if side == 0 else v.to].name if known else ("Unknown" if side == 0 or not one else "with %s" % Data.PASSIVES[v.with].name)
			u.fit(name, Vector2(r.position.x + 36.0, mid.y - u.body * 0.35), r.size.x - 40.0, (Color.WHITE if side == 0 else Color("ffe7b0")) if known else Ui.DIM, 0, u.body, 1 if known else 0)


static func _artifacts(u: Ui, room: Rect2) -> void:
	var from := (u.page - _arms()) * 12
	var ids := Data.ARTIFACTS.keys().slice(from, from + 12)
	for i in ids.size():
		var known: bool = u.game.save.seen.artifacts.has(ids[i])
		var r := _cell(room, i, 3, 4)
		_entry(u, r, known, Ui.VIOLET)
		var mid := Vector2(r.position.x + 27.0, r.get_center().y)
		u.gem(ids[i], mid, 18.0, Ui.VIOLET if known else Ui.LINE, 0.5 if known else 0.0, Color.WHITE if known else Color(0.05, 0.07, 0.11))
		var x := r.position.x + 53.0
		var d: Dictionary = Data.ARTIFACTS[ids[i]]
		if not known:
			u.t("Unknown", Vector2(x, mid.y - u.lead * 0.35), Ui.DIM, 0, u.lead)
			continue
		var tall := u.lead * 1.35 + Kit.wrap(d.line, r.end.x - x - 6.0, u.fine).size() * u.fine * 1.25
		u.fit(d.name, Vector2(x, mid.y - tall * 0.5), r.end.x - x - 6.0, Color.WHITE, 0, u.lead, 1)
		u.lines(d.line, Vector2(x, mid.y - tall * 0.5 + u.lead * 1.35), r.end.x - x - 6.0, 3, Ui.SOFT, 0, u.fine)


## How well heroes and weapons are known, and the collections: heroes, two pages of weapons, sets.
static func _mastery(u: Ui, room: Rect2) -> void:
	var save: Save = u.game.save
	if u.page == 3:
		_sets(u, room)
		return
	var heroes := u.page == 0
	var ids := Data.CHARACTERS.keys() if heroes else Data.EVOLUTIONS.slice((u.page - 1) * 16, u.page * 16).map(func(v: Dictionary) -> String: return v.from)
	var steps: Array = Legacy.HEROES if heroes else Legacy.ARMS
	for i in ids.size():
		var id: String = ids[i]
		var r := _cell(room, i, 4, 4)
		var n: int = (save.crafts if heroes else save.arms).get(id, 0)
		var rank := Legacy.rank(n, steps)
		var known: bool = save.unlocked(id) if heroes else save.seen.weapons.has(id)
		_entry(u, r, known, Ui.GOLD if rank == 5 else Ui.CYAN)
		var mid := Vector2(r.position.x + 20.0, r.get_center().y)
		if heroes:
			u.sprite(id, mid, 2, 0, Color.WHITE if known else Color(0.07, 0.1, 0.16), 1.0, Rect2(r.position, Vector2(40.0, r.size.y)).grow(-1.0))
		else:
			u.gem(id, mid, 14.0, Ui.GOLD if rank == 5 else Ui.CYAN, 0.2 * rank, Color.WHITE if known else Color(0.05, 0.07, 0.11))
		var x := r.position.x + 41.0
		var wide := r.end.x - x - 5.0
		var name: String = Data.CHARACTERS[id].name.trim_prefix("The ") if heroes else Data.WEAPONS[id].name
		u.fit(name if known else "Unknown", Vector2(x, mid.y - u.body * 1.7), wide, Color.WHITE if known else Ui.DIM, 0, u.body, 1)
		u.fit("%s, %d of %d" % [Legacy.RANKS[rank], n, steps[rank]] if rank < 5 else Legacy.RANKS[5], Vector2(x, mid.y - u.body * 0.3), wide, Ui.SOFT if known else Ui.DIM, 0, u.fine)
		Kit.pips(u, Vector2(x, mid.y + u.body * 1.1), rank, 5, Ui.GOLD if rank == 5 else Ui.CYAN, Vector2(9, 3))


static func _sets(u: Ui, room: Rect2) -> void:
	for i in Legacy.SETS.size():
		var r := _cell(room, i, 2, 4)
		var whole := Legacy.whole(u.game.save, i)
		_entry(u, r, whole, Ui.GOLD)
		u.fit(Legacy.SETS[i].name, r.position + Vector2(10, 6), r.size.x * 0.6, Color.WHITE if whole else Ui.SOFT, 0, u.lead, 1)
		u.t("+1 mote at the start", Vector2(r.end.x - 8, r.position.y + 7), Ui.GOLD if whole else Ui.DIM, 2, u.fine)
		var w := (r.size.x - 12.0) / 4.0
		for j in 4:
			var id: String = Legacy.SETS[i].of[j]
			var known: bool = u.game.save.seen.artifacts.has(id)
			var up := 0.0 if u.k == 1 else u.fine * 0.9  # room for a second line where the text is larger
			var mid := Vector2(r.position.x + 6.0 + w * (j + 0.5), r.end.y - 25.0 - up)
			u.gem(id, mid, 10.0, Ui.VIOLET if known else Ui.LINE, 0.4 if known else 0.0, Color.WHITE if known else Color(0.05, 0.07, 0.11))
			u.lines(Data.ARTIFACTS[id].name if known else "Unknown", Vector2(mid.x, r.end.y - 11.0 - up), w - 3.0, 1 if u.k == 1 else 2, Ui.SOFT if known else Ui.DIM, 1, u.fine)
