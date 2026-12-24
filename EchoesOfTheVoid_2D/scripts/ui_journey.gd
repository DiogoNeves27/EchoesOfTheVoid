class_name UiJourney
## The planets of a journey, what the hero carries, and the screens after a tyrant and at the end.


## Eight stops on a line: planets freed, and the one the hero stands on. fell: they fell there.
static func road(u: Ui, r: Rect2, fell: bool = false) -> void:
	var sim: Sim = u.game.sim
	var y := r.position.y + 15.0
	var gap := r.size.x / Data.ARM
	var first := sim.chapter / Data.ARM * Data.ARM  # the arm the hero is in
	for q in Data.ARM - 1:
		var i := first + q
		var x := r.position.x + gap * (q + 0.5)
		var walked := (clampf((u.opened - 0.3) * 1.4, 0.0, 1.0) if i == sim.chapter and Kit.log == null else 1.0) if sim.silenced(i) else 0.0
		u.draw_rect(Rect2(x + 15, y - 1, gap - 30, 2), Kit.soft(Kit.EMPTY))
		if walked > 0.0:
			u.draw_rect(Rect2(x + 15, y - 1, (gap - 30) * walked, 2), Kit.soft(Ui.GOLD))
			if walked < 1.0:
				Kit.glow(u, Vector2(x + 15 + (gap - 30) * walked, y), 9.0, Ui.GOLD)
	for n in Data.ARM:
		var i := first + n
		var at := Vector2(floorf(r.position.x + gap * (n + 0.5)), y)
		var st: Dictionary = Data.STAGES[i]
		var done := sim.silenced(i)
		var here := i == sim.chapter and not done
		if here or done:
			Kit.glow(u, at, 26.0, Color(Ui.RED if here and fell else (Ui.GOLD if done else st.color), 0.45))
		UiGalaxy.small(u, i, at, 0.67, Color.WHITE if done or here else Color(0.22, 0.27, 0.36))
		if here:
			var beat := 17.0 + (sin(u.opened * 4.0) * 1.2 if not fell else 0.0)
			u.draw_arc(at, beat, 0.0, TAU, 32, Kit.soft(Ui.RED if fell else st.color), 1.5, true)
		if done:
			var tick := at + Vector2(10, -9)
			u.draw_circle(tick, 5.5, Kit.soft(Color("2a1c05")), true, -1.0, true)
			u.draw_circle(tick, 4.8, Kit.soft(Ui.GOLD), true, -1.0, true)
			u.draw_polyline(PackedVector2Array([tick + Vector2(-2.4, 0), tick + Vector2(-0.6, 1.9), tick + Vector2(2.6, -1.9)]), Kit.soft(Color("2a1c05")), 1.4, true)
		elif here and fell:
			for q: float in [-1.0, 1.0]:
				u.draw_line(at + Vector2(-6, -6 * q), at + Vector2(6, 6 * q), Kit.soft(Ui.RED), 2.5, true)
		var words: PackedStringArray = st.name.split(" ")
		for w in words.size():
			u.t(words[w], Vector2(at.x, y + 21 + w * u.fine * 1.15), Color.WHITE if here else (Ui.GOLD if done else Ui.DIM), 1, u.fine)


## Everything held, named: for the pause screen.
static func build(u: Ui, r: Rect2) -> void:
	var sim: Sim = u.game.sim
	var keys := u.k == 1
	u.panel(r, sim.hero.color)
	var half := floorf((r.size.x - 20.0) / 2.0)
	var x := r.position.x + 8.0
	var y := r.position.y + 10.0
	u.t("Weapons", Vector2(x + 2, y), Color.WHITE, 0, u.lead, 1)
	u.t("%d of %d" % [sim.weapons.size(), sim.weapon_slots()], Vector2(x + half - 4.0, y + 1), Ui.DIM, 2, u.fine)
	u.t("Disciplines", Vector2(x + half + 6, y), Color.WHITE, 0, u.lead, 1)
	u.t("%d of %d" % [sim.passives.size(), sim.passive_slots()], Vector2(r.end.x - 12.0, y + 1), Ui.DIM, 2, u.fine)
	y += u.lead + 4.0
	var tall := 26.0 if keys else 25.0
	var ids := sim.passives.keys()
	for side in 2:
		for i in [sim.weapon_slots(), sim.passive_slots()][side]:
			var slot := UiInfo.slot(u, side, i)
			if i >= [sim.weapons.size(), ids.size()][side]:
				u.plate(slot, Color(0.4, 0.5, 0.64), 0.35)
				continue
			var id: String = sim.weapons[i].id if side == 0 else ids[i]
			var d: Dictionary = Data.WEAPONS[id] if side == 0 else Data.PASSIVES[id]
			var evolved: bool = d.get("evolved", false)
			var lvl: int = sim.weapons[i].lvl if side == 0 else sim.passives[id]
			var extra: int = sim.mastery.get(id, 0)
			var c: Color = Ui.VIOLET if evolved else (Ui.CYAN if side == 0 else Data.TREES[d.tree].color)
			u.plate(slot, c, 1.5 if evolved else 1.0)
			u.icon(id, slot.position + Vector2(3, 0))
			var note := ("Evolved" if evolved else "") + (("  " if evolved else "") + "+%d" % extra if extra > 0 else "")
			var right := slot.end.x - 6.0
			for q: String in sim.weapons[i].get("aug", []) if side == 0 else []:
				right -= 17.0
				u.icon(q, Vector2(right, slot.get_center().y - 8.0), 16.0)
			right -= 3.0 if side == 0 and not sim.weapons[i].get("aug", []).is_empty() else 0.0
			if not evolved:
				Kit.pips(u, Vector2(right - d.max * 8.0 + 2.0, slot.get_center().y - 1.5), lvl, d.max, c)
				right -= d.max * 8.0 + 4.0
			if not keys and evolved and extra > 0:  # the gold name says the rest
				note = "+%d" % extra
			if note != "":
				u.t(note, Vector2(right, slot.get_center().y - u.fine * 0.35), Ui.GOLD, 2, u.fine, 1)
				right -= Kit.width(note, u.fine, 1) + 5.0
			u.fit(d.name, Vector2(slot.position.x + 31, slot.get_center().y - u.lead * 0.35), right - slot.position.x - 31.0, Color("ffe7b0") if evolved else Color.WHITE, 0, u.lead if keys else u.body, 1)
	y += maxi(sim.weapon_slots(), sim.passive_slots()) * tall + 6.0
	# the three paths, with what they have given and what comes next
	var gap := (r.size.x - 16.0) / 3.0
	var low := y
	var trees := Data.TREES.keys()
	for i in 3:
		var d: Dictionary = Data.TREES[trees[i]]
		var n := sim.tree_levels(trees[i])
		var at := Vector2(x + 2.0 + i * gap, y)
		u.t(d.name, at, d.color, 0, u.body, 1)
		u.t("%d of %d" % [n, Data.PATH[2]], at + Vector2(gap - 12.0, 0), Ui.SOFT, 2, u.fine)
		var line := Rect2(at + Vector2(0, u.body + 2.0), Vector2(gap - 12.0, 4))
		u.bar(line, minf(1.0, n / float(Data.PATH[2])), d.color)
		var ty := line.end.y + 7.0
		for k in 3:
			var step: int = Data.PATH[k]
			var has := step <= n
			u.draw_rect(Rect2(line.position.x + line.size.x * step / Data.PATH[2] - 1.5, line.position.y - 2.0, 1.5, 8.0), Kit.soft(Color.WHITE if has else Ui.LINE))
			if has or k == 0 or n >= Data.PATH[k - 1]:
				ty = u.lines(("" if has else "At %d: " % step) + UiCards._lower(d.at[k]), Vector2(at.x, ty), gap - 12.0, 3, Ui.BONE if has else Ui.DIM, 0, u.fine)
		low = maxf(low, ty)
	y = low + 4.0
	var foot := r.end.y - (32.0 if not sim.artifacts.is_empty() else 6.0)
	var bonds: Array = Data.BONDS.filter(func(b: Dictionary) -> bool: return b.id in sim.bonds)
	var step := u.fine * 1.35
	if not bonds.is_empty():
		if keys and y + bonds.size() * step <= foot:
			for b: Dictionary in bonds:
				u.t(b.name, Vector2(x + 2.0, y), Ui.GOLD, 0, u.fine, 1)
				u.t(UiCards._lower(b.line), Vector2(x + 8.0 + Kit.width(b.name, u.fine, 1), y), Ui.SOFT, 0, u.fine)
				y += step
		elif Kit.log != null and y + step > foot:
			Kit.log.append([null, "bonds"])
		else:
			u.fit("Bonds: " + ", ".join(PackedStringArray(bonds.map(func(b: Dictionary) -> String: return b.name))), Vector2(x + 2.0, y), r.size.x - 20.0, Ui.GOLD, 0, u.fine, 1)
	for i in sim.artifacts.size():
		var id: String = sim.artifacts[i]
		var few := sim.artifacts.size() <= 3
		var mid := Vector2(x + 14.0 + i * (gap if few else minf(33.0, (r.size.x - 16.0) / sim.artifacts.size())), r.end.y - 18.0)
		u.gem(id, mid, 12.0, Ui.VIOLET)
		if few:
			u.fit(Data.ARTIFACTS[id].name, mid + Vector2(18, -u.body * 0.35), gap - 36.0, Color.WHITE, 0, u.body, 1)


## Icons of everything held, in one row.
static func _carried(u: Ui, at: Vector2, most: float) -> void:
	var sim: Sim = u.game.sim
	var ids: Array = sim.weapons.map(func(w: Dictionary) -> String: return w.id)
	ids.append_array(sim.passives.keys())
	ids.append_array(sim.artifacts)
	var step := minf(28.0, floorf(most / maxi(1, ids.size())))
	for i in ids.size():
		u.icon(ids[i], at + Vector2(i * step, 0), 24.0 if step >= 22.0 else 16.0)


# ---- after a boss ----------------------------------------------------------------------------------------------------
static func passage(u: Ui) -> void:
	var sim: Sim = u.game.sim
	var a := u.area()
	var keys := u.k == 1
	var mid := floorf(a.get_center().x)
	var top := a.position.y
	var name := "%s falls" % Data.BOSSES[sim.boss_id].name
	Kit.shade(u, Rect2(mid - 260.0, top + (10.0 if keys else 0.0), 520.0, 30.0 if keys else 22.0), Color(0.55, 0.36, 0.08, 0.5), 0)
	u.heading(name, top + (16.0 if keys else 3.0), Color("ffe7b0"), u.grand if keys else u.head + 2)
	if keys:
		u.t("%s is free. You are hardier for it (+%d health), and the next route is open." % [sim.stage.name, Data.TUNE.tyrant_health], Vector2(mid, 48), Ui.BONE, 1, u.lead)
	road(u, Rect2(a.position.x + (16.0 if keys else 0.0), top + (64.0 if keys else 24.0), a.size.x - (32.0 if keys else 0.0), 50))
	var first := u.rect("gift0")
	u.t("Choose what to carry on with", Vector2(mid, first.position.y - (15.0 if keys else 16.0)), Ui.CYAN, 1, u.lead, 1)
	for i in sim.choices.size():
		var r := u.rect("gift%d" % i)
		var come := 1.0 - pow(1.0 - clampf((u.opened - 0.15 - i * 0.08) / 0.25, 0.0, 1.0), 3.0) if Kit.log == null else 1.0
		var was := Kit.fade
		Kit.fade = was * come
		r.position.y += roundf(20.0 * (1.0 - come))
		_gift(u, r, UiCards.describe(sim, sim.choices[i]), u._heat.get("gift%d" % i, 0.0))
		Kit.fade = was
	var low := first.end.y + (10.0 if keys else 8.0)
	_carried(u, Vector2(a.position.x + (16.0 if keys else 4.0), low), a.size.x - 32.0)
	var facts := [["Health", "%d/%d" % [ceili(sim.hp), roundi(sim.max_hp)]], ["Level", str(sim.level)], ["Felled", Ui.thousands(sim.kills)], ["Time", Ui.clock_text(sim.total())], ["Relics", str(sim.gold)], ["Motes", str(sim.motes)]]
	var gap := floorf((a.size.x - 32.0) / facts.size())
	for i in facts.size():
		var x := a.position.x + (16 if keys else 4) + i * gap
		u.t(facts[i][0], Vector2(x, low + 31), Ui.DIM, 0, u.fine)
		u.t(facts[i][1], Vector2(x, low + 31 + u.fine + 2.0), Ui.GOLD if i > 3 else Color.WHITE, 0, u.lead, 1)
	if keys:
		u.t("Esc leaves the journey here, to be taken up later", Vector2(mid, 344), Ui.DIM, 1, u.fine)


static func _gift(u: Ui, r: Rect2, d: Dictionary, lit: float) -> void:
	u.surface(r, d.color, lit)
	u.gem(d.icon, r.position + Vector2(29, 30), 20.0, d.color, 0.5 + 0.5 * lit)
	u.fit(d.name, r.position + Vector2(58, 19), r.size.x - 64.0, Color.WHITE, 0, u.lead + 2, 2)
	u.t(d.kind, r.position + Vector2(58, 36), (d.color as Color).lightened(0.25), 0, u.fine, 1)
	var y := u.lines(d.text, r.position + Vector2(12, 62), r.size.x - 22.0, 3, Ui.BONE, 0, u.lead if u.k == 1 else u.body)
	for n: Array in d.notes:
		u.t(n[0], Vector2(r.position.x + 12, maxf(y + 3.0, r.end.y - u.fine - 5.0)), n[1], 0, u.fine)


# ---- the end ---------------------------------------------------------------------------------------------------------
static func end(u: Ui) -> void:
	var sim: Sim = u.game.sim
	var a := u.area()
	var keys := u.k == 1
	var won: bool = sim.journey_won()
	var mid := floorf(a.get_center().x)
	var top := a.position.y
	Kit.shade(u, Rect2(mid - 260.0, top + (8.0 if keys else 0.0), 520.0, 32.0 if keys else 22.0), Color(0.55, 0.36, 0.08, 0.55) if won else Color(0.27, 0.12, 0.5, 0.6), 0)
	u.heading("The void is silent" if won else "The void claims you", top + (15.0 if keys else 3.0), Color("ffe7b0") if won else Color("e4d2ff"), u.grand + 3 if keys else u.head + 2)
	var line := "Every tyrant is broken, and %s walks home." % sim.hero.name if won else ("%s still reigns over %s." % [Data.BOSSES[sim.boss_id].name, sim.stage.name] if sim.boss != null else "%s keeps you." % sim.stage.name)
	if keys:
		u.t(line, Vector2(mid, 46), Ui.BONE, 1, u.lead)
	road(u, Rect2(a.position.x + (16.0 if keys else 0.0), top + (60.0 if keys else 24.0), a.size.x - (32.0 if keys else 0.0), 50), not won)
	var y := top + (118.0 if keys else 88.0)
	var side := 16.0 if keys else 0.0
	var half := floorf((a.size.x - side * 2.0 - 8.0) / 2.0)
	var tall := 170.0 if keys else 168.0
	var left := Rect2(a.position.x + side, y, half, tall)
	var right := Rect2(left.end.x + 8, y, half, tall)
	var accent: Color = Ui.GOLD if won else Ui.VIOLET
	u.panel(left, accent)
	u.panel(right, accent)
	var stand := left.position + Vector2(38, 34)
	Kit.glow(u, stand, 44.0, Color(sim.hero.color, 0.45 if won else 0.2), 0.8)
	u.sprite(sim.hero_id, stand, 2, u.stride() if won else 0, Color.WHITE if won else Color(0.62, 0.62, 0.76))
	u.fit(sim.hero.name, left.position + Vector2(76, 16), half - 82.0, Color.WHITE, 0, u.head, 2)
	u.t("Level %d" % sim.level, left.position + Vector2(76, 35), sim.hero.color, 0, u.body, 1)
	var rows := [["Time", Ui.clock_text(sim.total())], ["Foes felled", Ui.thousands(sim.kills)], ["Champions", str(sim.elite_kills)], ["Bosses broken", "%d of %d" % [sim.bosses_felled.size(), Data.STAGES.size()]], ["Things found", str(sim.events_done)], ["Relics earned", str(sim.gold)], ["Relics held", Ui.thousands(u.game.save.gold)]]
	var cols := 2 if keys else 3
	var step := (tall - 66.0) / ceilf(rows.size() / float(cols))
	for i in rows.size():
		var at := left.position + Vector2(12.0 + (i % cols) * (half - 16.0) / cols, 66.0 + (i / cols) * step)
		var gold: bool = rows[i][0].begins_with("Relics")
		u.t(rows[i][0], at, Ui.DIM, 0, u.fine)
		u.t(rows[i][1], at + Vector2(0, u.fine + 0.5), Ui.GOLD if gold else Color.WHITE, 0, u.lead, 2 if gold else 1)
	# what did the work
	var share: Array = sim.damage_by.keys().filter(func(id: String) -> bool: return Data.WEAPONS.has(id))
	share.sort_custom(func(p: String, q: String) -> bool: return sim.damage_by[p] > sim.damage_by[q])
	var most: float = sim.damage_by[share[0]] if not share.is_empty() else 1.0
	u.t("What did the work", right.position + Vector2(12, 10), Color.WHITE, 0, u.body, 1)
	for i in mini(4, share.size()) if keys else mini(3, share.size()):
		var at := right.position + Vector2(8, 23 + i * (25.0 if keys else 30.0))
		var part: float = sim.damage_by[share[i]] / most * (clampf(u.opened * 2.0 - i * 0.2, 0.0, 1.0) if Kit.log == null else 1.0)
		var evolved: bool = Data.WEAPONS[share[i]].get("evolved", false)
		u.icon(share[i], at)
		u.t(Data.WEAPONS[share[i]].name, at + Vector2(30, 4), Color("ffe7b0") if evolved else Ui.BONE, 0, u.body, 1)
		u.bar(Rect2(at + Vector2(31, 15.0 if keys else 18.0), Vector2(half - 60.0, 5)), part, Ui.CYAN if i > 0 else Ui.GOLD)
	u.t("Carried", right.position + Vector2(12, tall - 40.0), Ui.DIM, 0, u.fine)
	_carried(u, right.position + Vector2(9, tall - 28.0), half - 18.0)
	_earned(u, y + tall + (6.0 if keys else 5.0), a)
	u.draw_button("Play again", "-", 1)
	u.draw_button("Sanctum")
	u.draw_button("Title")
	if u.game.save.failed:
		u.t("Saving failed. This progress will be lost on closing.", Vector2(mid, top + 3.0), Ui.RED, 1, u.fine, 1)


## Heroes who joined and achievements earned on the way.
static func _earned(u: Ui, y: float, a: Rect2) -> void:
	var names: Array = u.game.fresh.map(func(id: String) -> String: return Data.ACHIEVEMENTS[id].name)
	var joined: Array = Data.CHARACTERS.keys().filter(func(id: String) -> bool: return Data.CHARACTERS[id].get("unlock", "") in u.game.fresh)
	if names.is_empty():
		return
	var side := 16.0 if u.k == 1 else 0.0
	var r := Rect2(a.position.x + side, y, a.size.x - side * 2.0, 26.0 if u.k == 1 else 34.0)
	Kit.fill(u, Kit.shape(r, 5.0), Kit.GLASS, Kit.GLASS)
	u.plate(r, Ui.GOLD, 1.8)
	var x := r.position.x + 8.0
	for id: String in joined:
		u.sprite(id, Vector2(x + 14, r.get_center().y - 1.0), 2, 0, Color.WHITE, 0.67, Rect2(x, r.position.y + 1.0, 28.0, r.size.y - 2.0))
		x += 28.0
	if joined.is_empty():
		u.icon("crown", Vector2(x, r.get_center().y - 8.0), 16.0)
		x += 22.0
	var text := ""
	if not joined.is_empty():
		text = "%s joined you. " % " and ".join(PackedStringArray(joined.map(func(id: String) -> String: return Data.CHARACTERS[id].name)))
	text += "Earned: %s." % ", ".join(PackedStringArray(names))
	var rows := Kit.wrap(text, r.end.x - x - 10.0, u.fine, 1)
	if rows.size() > 2:  # more than there is room for: say how many, the records have the names
		text = text.get_slice("Earned:", 0) + "%d achievements earned, among them %s." % [names.size(), names[0]]
		rows = Kit.wrap(text, r.end.x - x - 10.0, u.fine, 1)
	for i in rows.size():
		u.t(rows[i], Vector2(x + 2, r.get_center().y - rows.size() * u.fine * 0.6 + i * u.fine * 1.25 + 1.0), Ui.GOLD, 0, u.fine, 1)
