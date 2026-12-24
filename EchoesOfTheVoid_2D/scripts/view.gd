class_name View
extends Node2D
## Draws the world from straight above at the size Screen gives. Reads the run, never changes it.

const S := 0.5
const SHEETS := ["wanderer", "aster", "brann", "nyx", "cassia", "sable", "orin", "maren", "ilka", "dorn", "vesna", "ruun", "thessaly", "corvin", "lior", "solenne", "drone", "warden", "shard", "urn",
	"sovereign", "matriarch", "tyrant", "mother", "unmade", "devourer", "magistrate", "kraken",
	"stag", "regent", "conductor", "king", "horologe", "redactor", "window", "eclipse"]
const POOLS := {"fire": Color(1.0, 0.45, 0.15), "spore": Color(0.6, 0.85, 0.25), "frost": Color(0.7, 0.9, 1.0),
	"ink": Color(0.34, 0.32, 0.66), "honey": Color(1.0, 0.72, 0.22), "shard": Color(1.0, 0.55, 0.75)}
const ITEMS := ["gem", "gem_big", "heal", "chest", "mine", "mine_lit", "shrine", "shrine_used", "star", "power",
	"merchant", "altar", "altar_used", "spring", "spring_used", "cache", "fallen", "coin", "post", "beacon", "beacon_lit", "cache_open",
	"parcel", "duel", "wager", "captive", "ally", "chime", "chime_lit", "tear", "grave", "thaw", "oasis", "terminal", "flower", "forge", "race", "gate", "strikes", "page", "bell", "honey"]
const BLASTS := [14, 20, 28, 40, 56, 80]  # the sizes in blasts.png, a row each
const SMEAR := [Color("4c6470"), Color("8cb4bc"), Color("d4f0ec"), Color.WHITE]
const FINDS := ["gem", "gem_big", "heal", "chest", "mine", "mine_lit", "star", "coin", "relic", "magnet", "bomb", "freeze", "overdrive"]  # redrawn, in a sheet of their own
const DANGER := Color("d8433f")
const DANGER_EDGE := Color("ff5c58")
const TINT := {"cyan": Color("7fe6f0"), "amber": Color("ffc46a"), "void": Color("c58ae8"), "ice": Color("e6f6fa"), "venom": Color("a8e05a")}
const EMITTERS := {"crystal": ["glow_violet", 96], "pillar": ["glow_amber", 56], "machine": ["glow_cyan", 64], "obelisk": ["glow_cyan", 56],
	"icespire": ["glow_cyan", 72], "furnace": ["glow_amber", 110], "bulb": ["glow_violet", 80], "monolith": ["glow_violet", 80], "shard_stone": ["glow_violet", 64],
	"kiosk": ["glow_cyan", 80], "coil": ["glow_cyan", 90], "mast": ["glow_amber", 60], "speeder": ["glow_amber", 60], "planter": ["glow_cyan", 60], "dish": ["glow_amber", 50],
	"cocoon": ["glow_amber", 56], "waxspire": ["glow_amber", 44], "rodmast": ["glow_cyan", 64], "capacitor": ["glow_cyan", 80], "vertebra": ["glow_cyan", 40], "astrolabe": ["glow_cyan", 70],
	"lectern": ["glow_amber", 60], "prism": ["glow_cyan", 64], "pane": ["glow_violet", 70], "glassflower": ["glow_violet", 60], "lamppost": ["glow_amber", 110]}
const ICONS := ["arc", "glaive", "shards", "constellation", "nova", "singularity", "drone", "warden", "lance", "starfall",
	"bulwark", "vitality", "focus", "stride", "tempo", "surge", "hunger", "mote", "hearty", "sharp", "quick", "reach",
	"chain", "tempest", "mines", "minefield", "chakram", "eclipse", "meteor", "cataclysm", "beam", "lattice",
	"prism", "ember", "echo", "might", "haste", "life", "fleet", "fate",
	"rampart", "wake", "glyph", "legion", "rebound", "blight", "citadel", "comet", "seal", "host", "pinwheel", "plague", "riposte", "momentum", "overload", "harvest", "piercing", "cruelty", "glass", "ledger", "moons", "boots", "seed", "bell", "lantern", "ash", "hourglass", "knot", "scale", "stone", "mend", "train", "lock", "skull", "clock", "relic", "coin", "gate", "blood", "curse", "leave", "star",
	"beacon", "nest", "storm", "lord", "chest", "crown",
	"lash", "anvil", "mortar", "rimefan", "tether", "cinder", "outpost", "gong", "hornets", "sunder", "mirror", "railbow", "briar", "dice", "orb", "scythe",
	"riptide", "moonfall", "barrage", "winter", "webwork", "pyre", "bastille", "reckoning", "swarmlord", "faultline", "gallery", "horizon", "wildwood", "jackpot", "maelstrom", "harvester",
	"thorns", "stoneheart", "vigil", "kinship", "secondwind", "bounty", "quickdraw", "farsight", "wisdom", "fortune", "swiftdash", "wrath", "frostbite", "kindling", "gluttony", "closeness",
	"compass", "mask", "hook", "chalice", "wick", "toss", "spurs", "thimble", "feather", "atlas", "tooth", "candle", "salve", "drum", "key", "hermit",
	"lens", "ring", "sandal", "oath",
	"cadence", "edge", "breadth", "bane", "nature", "sinew", "layers", "medic", "balm", "lastlight", "slip", "footing", "wellspring", "purse", "sense", "eye", "student", "friends", "beacon2", "kindled", "bounties", "prelude", "heirloom", "fresh",
	"breaker", "posts", "stampede", "debt", "deluge", "cradle", "wildhunt", "bloodmoon", "offbalance", "homestead", "runup", "stillwater", "splinter", "warding", "barbed", "slowhand", "brand", "thirst", "livewire", "shotbreaker", "scorch", "tailwind", "gleaning", "lastword", "relay", "kingslayer", "aftershock", "twoedged"]

var sim: Sim
var world: World
var shake_on := true
var lighting := 0  # 0 soft glows, 1 lamps, 2 shots and blasts too
var shadows := 1  # 0 none, 1 a dark shape under each body, 2 cast by what stands there
var particles := 2  # 0 few, 1 half, 2 all: lights, sparks and drifting specks
var weather := true
var after := true  # darker edges, and the colour of the place
var bodies: Variant = null  # what was drawn of the foes, when the light asks for it: [sheet, where, which part, height]
var end_t := 0.0
var clock := 0.0
var demo := false  # behind the menus: nothing of the run is drawn
var _cam := Vector2.ZERO
var _sheets := {}  # every hand-drawn sheet by name, null until it is needed
var _white := {}  # the same in plain white, for the flash of a hit
var _flesh := {}  # creatures put together so far: id -> Flesh
var _new := {}  # sheets of the redrawn planets by name
var _known := {}  # creature or tyrant -> the name of its redrawn sheet, or nothing
var _tex := {}
var _glow: Node2D
var _ground: Ground
var _fog: Array = []
var _stale := true
var drew := false  # painted anew for this picture of the screen
var _pools := {}  # radius -> picture
var _arrows := {}  # half its width -> picture
var _rims := {}  # radius -> [middle, colour] of the thin rings asked for so far
var _late := {}  # picture -> [place, turn, where, colour] of what is still to be drawn with it
var _hoops := {}
var _bows := {}


func _ready() -> void:
	for n in ["icons", "items", "arms_new", "glow_cyan", "glow_violet", "glow_amber", "glow_white", "vignette"]:
		_tex[n] = load("res://assets/art/%s.png" % n)
	_tex.finds = load("res://assets/art/finds.png")
	_tex.blasts = load("res://assets/art/blasts.png")
	var disc := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for i in 128 * 128:
		if Vector2(i % 128 - 63.5, i / 128 - 63.5).length() < 64.0:
			disc.set_pixel(i % 128, i / 128, Color.WHITE)
	_tex.disc = ImageTexture.create_from_image(disc)
	var field := Image.create(132, 132, false, Image.FORMAT_RGBA8)  # a faint disc with a rim that is open on one side
	for i in 132 * 132:
		var at := Vector2(i % 132 - 65.5, i / 132 - 65.5)
		if at.length() < 65.6:
			field.set_pixel(i % 132, i / 132, Color(1.0, 0.65, 0.82, 0.5) if at.length() > 64.4 and fposmod(at.angle(), TAU) < 5.5 else Color(0.85, 0.4, 0.65, 0.05))
	_tex.field = ImageTexture.create_from_image(field)
	var flame := Image.create(8, 11, false, Image.FORMAT_RGBA8)
	for i in 8 * 11:
		var y := i / 8 + 0.5 - 8.0
		if absf(i % 8 - 3.5) < 4.0 * (1.0 + y / 8.0 if y < 0.0 else 1.0 - y / 3.0):
			flame.set_pixel(i % 8, i / 8, Color.WHITE)
	_tex.flame = ImageTexture.create_from_image(flame)
	var shot := Image.create(24, 12, false, Image.FORMAT_RGBA8)  # enemy fire, then the same with a cold heart
	for i in 24 * 12:
		var at := Vector2(i % 12 - 5.5, i / 24 - 5.5)
		var heart := Color("d8fbff") if i % 24 > 11 else Color("ffd0b0")
		if at.length() < 5.0:
			shot.set_pixel(i % 24, i / 24, heart if at.length() < 1.0 else (DANGER if at.length() < 4.0 else Color("3a0a0c")))
	_tex.shot = ImageTexture.create_from_image(shot)
	var tip := arrow_of(4).get_image()
	var haste := Image.create(18, 12, false, Image.FORMAT_RGBA8)  # two arrows, one behind the other
	for i in 2:
		haste.blend_rect(tip, Rect2i(0, 0, 12, 12), Vector2i(i * 6, 0))
	_tex.haste = ImageTexture.create_from_image(haste)
	var weight := Image.create(28, 28, false, Image.FORMAT_RGBA8)  # what hangs from a pendulum, with its red rim
	for i in 28 * 28:
		var at := Vector2(i % 28 - 13.5, i / 28 - 13.5)
		if at.length() < 14.0:
			weight.set_pixel(i % 28, i / 28, DANGER_EDGE if at.length() > 13.0 else (Color("2a2010") if at.length() > 11.0 else (Color("ffe6a0") if (at + Vector2(3, 3)).length() < 4.0 else Color("c89c4c"))))
	_tex.weight = ImageTexture.create_from_image(weight)
	var rod := Image.create(1, 3, false, Image.FORMAT_RGBA8)
	rod.fill(Color("3a2a14"))
	rod.set_pixel(0, 1, Color("c89c4c"))
	_tex.rod = ImageTexture.create_from_image(rod)
	_ground = Ground.new()
	add_child(_ground)
	_tex.floor = _ground.floor_tex
	_tex.walls = _ground.walls_tex
	set_world(world)
	_glow = Node2D.new()
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = mat
	_glow.draw.connect(_draw_glows)
	add_child(_glow)
	var top := Node2D.new()
	top.draw.connect(func() -> void:
		if after:
			top.draw_texture_rect(_tex.vignette, Rect2(Vector2.ZERO, Screen.size), false)
		if sim != null and not demo:
			if sim.hurt > 0.0:
				top.draw_rect(Rect2(Vector2.ZERO, Screen.size), Color(0.75, 0.1, 0.1, sim.hurt * 0.6), false, 10.0)
			if sim.freeze_t > 0.0:
				top.draw_rect(Rect2(Vector2.ZERO, Screen.size), Color(0.7, 0.9, 1.0, 0.09))
			if sim.chill > 0.0:
				top.draw_rect(Rect2(Vector2.ZERO, Screen.size), Color(0.6, 0.85, 1.0, 0.35), false, 6.0))
	add_child(top)
	var rnd := RandomNumberGenerator.new()
	rnd.seed = 5
	for i in 60:
		_fog.append(Vector3(rnd.randf() * 920.0, rnd.randf() * 580.0, rnd.randf()))


## Eight bosses at once are too much for a phone, so a world keeps only the sheets it draws.
func _sheet(n: String, white: bool) -> Texture2D:
	if _sheets[n] == null:
		_sheets[n] = load("res://assets/art/%s.png" % (("new_" + n) if ResourceLoader.exists("res://assets/art/new_%s.png" % n) else n))
	if not white:
		return _sheets[n]
	if not _white.has(n):
		var img: Image = _sheets[n].get_image()
		img.convert(Image.FORMAT_RGBA8)
		var all := Rect2i(Vector2i.ZERO, img.get_size())
		var paper := Image.create(all.size.x, all.size.y, false, Image.FORMAT_RGBA8)
		paper.fill(Color.WHITE)
		var flash := Image.create(all.size.x, all.size.y, false, Image.FORMAT_RGBA8)
		flash.blit_rect_mask(paper, img, all, Vector2i.ZERO)
		_white[n] = ImageTexture.create_from_image(flash)
	return _white[n]


func set_world(w: World) -> void:
	world = w
	for n: String in SHEETS:
		_sheets[n] = null
	_white.clear()
	_new.clear()
	_ground.paint(world)
	_tex.prop_speeder = load("res://assets/art/prop_speeder.png")
	for pr: Array in world.props:
		if not _tex.has(pr[0]):
			_tex[pr[0]] = load("res://assets/art/prop_%s.png" % pr[0])


func reset(the_sim: Sim) -> void:
	sim = the_sim
	end_t = 0.0
	if sim != null:
		demo = false
		if sim.world != world:
			set_world(sim.world)
		for key: String in _flesh:
			_flesh[key].queue_free()
		_flesh.clear()
		for id: String in sim.brood.waves.map(func(w: Array) -> String: return w[0]) + ["shardling", "lord", "stray", "pod"]:  # now, not in the middle of the fight
			if sim.brood.foes.has(id):
				var name := redrawn(id)
				if name == "":
					flesh(sim.brood.foes[id])
				else:
					_ready_sheets(name)
		var tyrant := Art.tyrant(sim.boss_id)
		if tyrant != "":
			_ready_sheets(tyrant)
		for n: String in [sim.hero_id, "urn"] + ([sim.boss_id] if tyrant == "" else []):
			_sheet(n, true)
		_cam = _target()


func _target() -> Vector2:
	var at := sim.pos
	if sim.lord_fights() and sim.boss == null:  # leans to the miniboss, so its bar does not cover it
		at += (sim.lord.pos - sim.pos).limit_length(260.0) * 0.32
	return (at * S - Screen.size * 0.5).clamp(Vector2.ZERO, world.size * S - Screen.size)


func update(dt: float) -> void:
	clock += dt
	if demo:
		_cam = world.size * S * 0.5 - Screen.size * 0.5 + Vector2(sin(clock * 0.11) * 250.0, cos(clock * 0.08) * 150.0)
	elif sim != null:
		_cam = _cam.lerp(_target(), 1.0 - exp(-10.0 * dt))
		if _cam.distance_to(_target()) > 200.0:  # a gate: cut, do not sweep
			_cam = _target()
		if sim.ended:
			end_t += dt
	_stale = true


## Once for each picture: a slow phone runs several steps between two, and drawing after each would slow it further.
func _process(_dt: float) -> void:
	drew = _stale
	if not _stale:
		return
	_stale = false
	if visible:  # the picture stays as it is until the next step: a fast screen shows it twice, and it is painted once
		(get_viewport() as SubViewport).render_target_update_mode = SubViewport.UPDATE_ONCE
	queue_redraw()
	for c in get_children():
		if c is CanvasItem:
			c.queue_redraw()


func _offset() -> Vector2:
	var shake := Vector2.ZERO
	if shake_on and sim != null and not demo and sim.shake > 0.0:
		shake = Vector2(sin(clock * 83.0), cos(clock * 67.0)) * sim.shake * 0.25
	return -(_cam + shake).round()


## The place in the world under a point of the screen.
func under(at: Vector2) -> Vector2:
	return (at + _cam) / S


## Where the hero stands on the screen.
func hero_at() -> Vector2:
	return sim.pos * S - _cam


static func p(v: Vector2) -> Vector2:
	return (v * S).round()


static func row(angle: float) -> int:
	return wrapi(roundi(angle / (PI / 4.0)), 0, 8)


func icon(c: CanvasItem, id: String, at: Vector2, size: float = 24.0) -> void:
	c.draw_texture_rect_region(_tex.icons, Rect2(at.round(), Vector2(size, size)), Rect2(ICONS.find(id) * 24, 0, 24, 24))


## The same creature small enough for a card in the menus, if it needs to be drawn smaller for that.
func card(name: String) -> Texture2D:
	return new_sheet(name + "_card" if ResourceLoader.exists("res://assets/art/%s_card.png" % name) else name)


func _sprite(c: CanvasItem, sheet: String, at: Vector2, dir: int, col: int, white: bool = false, tint: Color = Color.WHITE, scale: float = 1.0) -> void:
	var name := Art.tyrant(sheet)
	if name != "":
		_cell(c, new_sheet(name, col > 6), at, dir, col, white, tint, scale)
		return
	if not _sheets.has(sheet):
		creature(c, sim.brood.foes[sheet], at, dir, col, white, tint, scale)
		return
	var tex := _sheet(sheet, white)
	var n := tex.get_height() / 8  # one row for each direction
	var size := Vector2(n, n) * scale
	c.draw_texture_rect_region(tex, Rect2((at - size * 0.5).round(), size), Rect2(col * n, dir * n, n, n), tint)


## Draws a foe of any brood; its sheet is put together the first time it is needed.
func creature(c: CanvasItem, foe: Dictionary, at: Vector2, dir: int, col: int, white: bool = false, tint: Color = Color.WHITE, scale: float = 1.0) -> void:
	var name := _name_of(foe)
	if name != "":
		_cell(c, new_sheet(name, col > 6 and Art.boss(name)), at, dir, col, white, tint, scale)
		return
	var tex := flesh(foe).get_texture()
	var n := tex.get_height() / 8
	var size := Vector2(n, n) * scale
	c.draw_texture_rect_region(tex, Rect2((at - size * 0.5).round(), size), Rect2((col + (Flesh.FRAMES if white else 0)) * n, dir * n, n, n), tint)


func _cell(c: CanvasItem, tex: Texture2D, at: Vector2, dir: int, col: int, white: bool, tint: Color, scale: float = 1.0) -> void:
	var n := tex.get_height() / 8
	var size := Vector2(n, n) * scale
	c.draw_texture_rect_region(tex, Rect2((at - size * 0.5).round(), size), Rect2(col * n, dir * n, n, n), Color(tint.r * 9.0, tint.g * 9.0, tint.b * 9.0, tint.a) if white else tint)  # so bright that all of it is white


func _name_of(foe: Dictionary) -> String:
	if not _known.has(foe.id):
		_known[foe.id] = Art.of(foe)
	return _known[foe.id]


## The redrawn sheet of whoever goes by this name in the fight, or nothing.
func redrawn(kind: String) -> String:
	return Art.tyrant(kind) if _sheets.has(kind) else _name_of(sim.brood.foes[kind])


func new_sheet(name: String, wounded: bool = false, champion: bool = false) -> Texture2D:
	name += "_x" if wounded else ("_big" if champion else "")
	if not _new.has(name):
		_new[name] = load("res://assets/art/%s.png" % name)
	return _new[name]


func _ready_sheets(name: String) -> void:
	new_sheet(name)
	new_sheet(name, Art.boss(name), true)
	for n: String in ["worn", "worn_big", name.get_slice("_", 0) + "_bits"]:
		new_sheet(n)


## Pictures painted once are asked for again: a phone may drop them while the game is in the background.
func repaint() -> void:
	_ground.repaint()
	for id: String in _flesh:
		_flesh[id].render_target_update_mode = SubViewport.UPDATE_ONCE


func flesh(foe: Dictionary) -> Flesh:
	if not _flesh.has(foe.id):
		_flesh[foe.id] = Flesh.new(foe.look)
		add_child(_flesh[foe.id])
	return _flesh[foe.id]


func _item(id: String, at: Vector2, tint: Color = Color.WHITE) -> void:
	item(self, id, Rect2(at.round() - Vector2(24, 24), Vector2(48, 48)), tint)


func item(c: CanvasItem, id: String, into: Rect2, tint: Color = Color.WHITE) -> void:
	var redone := FINDS.find(id)
	c.draw_texture_rect_region(_tex.finds if redone >= 0 else _tex.items, into, Rect2((redone if redone >= 0 else ITEMS.find(id)) * 48, 0, 48, 48), tint)


func _shadow(at: Vector2, r: float) -> void:
	if shadows == 1:
		draw_texture_rect(_tex.disc, Rect2(at + Vector2(3 - r, 4 - r), Vector2(r, r) * 2.0), false, Color(0, 0, 0, 0.35))


func _draw() -> void:
	var off := _offset()
	draw_set_transform(off)
	var seen := Rect2(-off, Screen.size)
	draw_texture_rect_region(_tex.floor, seen, seen)
	_draw_zones(seen.grow(120.0))
	if sim != null and not demo:
		_draw_marks(seen.grow(20.0))
		_draw_ground(seen)
		ViewFinds.ground(self, seen)
	draw_texture_rect_region(_tex.walls, seen, seen)
	for pr: Array in world.props:
		var r: Rect2 = pr[1]
		if seen.intersects(Rect2(r.position * S, r.size * S).grow(16.0)):
			draw_texture(_tex[pr[0]], (r.position * S - Vector2(8, 8)).round())
	if sim != null and not demo:
		_draw_actors(seen.grow(70.0))
	draw_set_transform(Vector2.ZERO)
	var air: Array = Planets.DEEPS[world.level.deep].air if world.level.get("whole", false) else Data.STAGES[Planets.index_of(world.stage_id)].air
	var wind: Vector2 = air[1]
	for i in (120 if air[2] > 0.0 else 60) / (3 - particles) if weather else 0:  # what hangs in this world's air: dust, snow, embers, rain
		var f: Vector3 = _fog[i % 60] + (Vector3(331, 177, 0) if i > 59 else Vector3.ZERO)
		var at := Vector2(fposmod(f.x + clock * wind.x * (0.4 + f.z) - _cam.x * 0.2, Screen.size.x + 60.0) - 30.0, fposmod(f.y + clock * wind.y * (0.4 + f.z) + sin(clock * 0.4 + f.z * 6.0) * 6.0 - _cam.y * 0.2, Screen.size.y + 60.0) - 30.0)
		if air[2] > 0.0:
			draw_line(at, at + wind.normalized() * air[2] * (0.6 + f.z), Color(air[0], 0.1 + f.z * 0.2), 1.0)
		else:
			draw_rect(Rect2(at.round(), Vector2.ONE * (2.0 if f.z > 0.8 else 1.0)), Color(air[0], 0.18 + f.z * 0.3))


func _draw_zones(seen: Rect2) -> void:
	for z: Dictionary in world.zones:
		if z.kind == "belt":
			var r := Rect2(z.rect.position * S, z.rect.size * S)
			if not seen.intersects(r):
				continue
			var d: Vector2 = z.dir
			var along := r.size.x if d.x != 0.0 else r.size.y
			for i in int(along / 24.0):
				var k := fposmod(i * 24.0 + clock * 40.0, along)
				if d.x + d.y < 0.0:
					k = along - k
				var at := r.get_center()
				if d.x != 0.0:
					at.x = r.position.x + k
				else:
					at.y = r.position.y + k
				if not seen.has_point(at):  # a belt runs across the whole map
					continue
				_arrow(at, d, 9, Color(0.95, 0.72, 0.4, 0.55))
			draw_set_transform(_offset())
			continue
		if z.kind == "lane":
			_draw_lane(z, seen)
			continue
		if not z.has("pos") or not seen.has_point(z.pos * S):
			continue
		var at := p(z.pos)
		match z.kind:
			"well":
				var r: float = z.r * S
				draw_circle(at, r, Color(0.3, 0.2, 0.55, 0.16))
				for i in 4:
					var k := fposmod(1.0 - clock * 0.45 + i * 0.25, 1.0)
					draw_arc(at, r * k, clock * 2.0 + i * 1.7, clock * 2.0 + i * 1.7 + 4.0, 32, Color(0.72, 0.6, 1.0, 0.6 * (1.0 - k) + 0.1), 1.0)
				draw_circle(at, 14.0, Color("05040a"))
				draw_arc(at, 15.0, 0.0, TAU, 24, Color(0.85, 0.75, 1.0, 0.8), 1.0)
			"sink":  # rings running down to the throat
				var r: float = z.r * S
				for i in 5:
					var k := fposmod(1.0 - clock * 0.16 + i * 0.2, 1.0)
					draw_arc(at, r * k, clock * 0.7 + i * 1.3, clock * 0.7 + i * 1.3 + 3.6, 32, Color(0.98, 0.82, 0.55, 0.28 * (1.0 - k) + 0.05), 1.0)
				draw_arc(at, r, 0.0, TAU, 48, Color(1.0, 0.8, 0.45, 0.35), 1.0)
				draw_circle(at, 13.0, Color("0c0705"))
			"portal":
				for i in 3:
					draw_arc(at, 9.0 + i * 5.0, clock * (3.0 - i) * (1.0 if i % 2 == 0 else -1.0), clock * (3.0 - i) * (1.0 if i % 2 == 0 else -1.0) + 4.4, 24, Color(0.55, 0.92, 1.0, 0.85 - i * 0.2), 2.0)
			"spore":
				for i in 10:
					var a := i * 2.4
					var q: Vector2 = at + Vector2.from_angle(a) * (z.r * S) * fposmod(i * 0.37, 1.0) + Vector2(0, -fposmod(clock * 9.0 + i * 5.0, 14.0))
					draw_rect(Rect2(q.round(), Vector2(2, 2)), Color(0.75, 0.95, 0.35, 0.55))
				draw_arc(at, z.r * S, 0.0, TAU, 48, Color(0.75, 0.95, 0.35, 0.22), 1.0)
			"shrine":
				var used := false
				var charge := 0.0
				if sim != null and not demo:
					for s: Dictionary in sim.shrines:
						if s.pos == z.pos:
							used = s.used
							charge = s.charge / 6.0
				var c := Color(0.4, 0.45, 0.5, 0.5) if used else Color("ffd089")
				draw_arc(at, 45.0, 0.0, TAU, 40, Color(c, 0.35), 1.0)
				if charge > 0.0 and not used:
					draw_arc(at, 45.0, -PI / 2.0, -PI / 2.0 + TAU * charge, 40, c, 3.0)
				_item("shrine_used" if used else "shrine", at)
			_:
				ViewWild.zone(self, z, at)


## A road or belt marking. A picture, since a street has seventy of them and each drawn line costs a phone a draw call.
## Leaves the transform turned: the caller puts it back.
func arrow_of(half: int) -> Texture2D:
	if not _arrows.has(half):
		var img := Image.create(12, half * 2 + 4, false, Image.FORMAT_RGBA8)
		var tip := Vector2(10, half + 2)
		for i in img.get_width() * img.get_height():
			var q := Vector2(i % 12 + 0.5, i / 12 + 0.5)
			for side: float in [-1.0, 1.0]:
				if q.distance_to(Geometry2D.get_closest_point_to_segment(q, tip, tip + Vector2(-8, half * side))) < 1.0:
					img.set_pixel(i % 12, i / 12, Color.WHITE)
		_arrows[half] = ImageTexture.create_from_image(img)
	return _arrows[half]


func _arrow(at: Vector2, dir: Vector2, half: int, color: Color) -> void:
	draw_set_transform(_offset() + at.round(), dir.angle())
	draw_texture(arrow_of(half), Vector2(-6, -half - 2), color)


func _disc(at: Vector2, r: float, color: Color) -> void:
	draw_texture_rect(_tex.disc, Rect2(at - Vector2(r, r), Vector2(r, r) * 2.0), false, color)


func _draw_lane(z: Dictionary, seen: Rect2) -> void:
	var r := Rect2(z.rect.position * S, z.rect.size * S)
	if not seen.intersects(r):
		return
	var along := Vector2.DOWN if r.size.y > r.size.x else Vector2.RIGHT
	var length := maxf(r.size.x, r.size.y)
	var from := r.get_center() - along * length * 0.5
	var beat := fmod((sim.t if sim != null and not demo else clock) + z.phase, 9.0)
	var lit := beat > 6.0  # the studs blink before anything comes
	for i in int(length / 48.0):
		var at := from + along * (i * 48.0 + 24.0)
		if seen.has_point(at):
			var on := lit and fposmod(clock * 3.0 - i * 0.25, 1.0) < 0.5
			_arrow(at, along, 7, Color(1.0, 0.74, 0.35, 0.8 if on else 0.22))
	draw_set_transform(_offset())
	var run := beat - 8.6 if beat > 8.0 else beat + 0.4  # three skiffs, nose to tail, crossing as it strikes
	if run < 0.0 or run > 1.3:
		return
	for i in 3:
		var at := from + along * (run * 2600.0 - 300.0 - i * 170.0)
		if not r.has_point(at) or not seen.has_point(at):
			continue
		for side in [-1.0, 1.0]:
			draw_line(at + along.orthogonal() * side * 9.0, at + along.orthogonal() * side * 9.0 - along * 120.0, Color(1.0, 0.72, 0.35, 0.4), 3.0)
		draw_set_transform(_offset() + at, along.angle())
		draw_texture(_tex.prop_speeder, -_tex.prop_speeder.get_size() * 0.5)
		draw_set_transform(_offset())


func _draw_marks(seen: Rect2) -> void:
	for m: Array in sim.marks:
		var at := p(m[0])
		if not seen.has_point(at):
			continue
		var big: bool = m[1]
		var h := hash(at)
		for i in (6 if big else 2):
			var o := Vector2((h >> (i * 3)) % 9 - 4, (h >> (i * 2)) % 7 - 3) * (2 if big else 1)
			draw_rect(Rect2(at + o, Vector2(1, 3 if i % 2 else 2)), Color(0.25, 0.42, 0.46, 0.4))
			draw_rect(Rect2(at + o, Vector2.ONE), Color(0.45, 0.66, 0.7, 0.45))


func _light_ring(at: Vector2, r: float, c: Color) -> void:
	draw_arc(at, r, 0.0, TAU, 56, c, 3.0)


func _warn_circle(at: Vector2, r: float, k: float, c: Color = DANGER, edge: Color = DANGER_EDGE) -> void:
	_disc(at, r, Color(c, 0.13 + 0.08 * k))
	var left := r * (1.0 - 0.7 * k)  # the shadow of what is coming closes in
	_disc(at, left, Color(0.02, 0.0, 0.03, 0.26))
	ring(at, left, Color(1.0, 0.7, 0.63, 0.75))
	ring(at, r, edge)


## A thin ring, drawn with all others of its size: a crowd can ask for a hundred, and each drawn arc costs a phone a draw call.
func ring(at: Vector2, r: float, c: Color) -> void:
	_rims.get_or_add(roundi(r), []).append([at, c])


## The rings, after all the fills: changing between the two costs a draw call each time.
func _draw_rims() -> void:
	for r: int in _rims:
		if r > 160 or r < 1:  # too large to keep a picture of
			for rim: Array in _rims[r]:
				draw_arc(rim[0], r, 0.0, TAU, 48, rim[1], 1.0)
			continue
		if not _hoops.has(r):
			_hoops[r] = _bow_of(r, PI, 1.0)
		var half := Vector2.ONE * (r + 2.5)
		for rim: Array in _rims[r]:
			draw_texture(_hoops[r], (rim[0] - half).ceil(), rim[1])
	_rims.clear()


## Part of a ring round the middle of the picture, open to the left, half as long as this angle to each side.
func _bow_of(r: int, half: float, wide: float) -> ImageTexture:
	var n := r * 2 + 5
	var img := Image.create(n, n, false, Image.FORMAT_LA8)
	var steps := ceili(half * r * 1.5)
	for i in range(-steps, steps + 1):
		for w in int(wide):
			img.set_pixelv(Vector2i((Vector2.ONE * n * 0.5 + Vector2.from_angle(half * i / steps) * (r - w)).floor()), Color.WHITE)
	return ImageTexture.create_from_image(img)


## A shield or crest: the same picture for all who hold one of this size.
func bow(at: Vector2, turn: float, r: int, half: float, wide: float, c: Color) -> void:
	var key := Vector3(r, half, wide)
	if not _bows.has(key):
		_bows[key] = _bow_of(r, half, wide)
	stamp(_bows[key], at, turn, Rect2(-Vector2.ONE * (r + 2.5), Vector2.ONE * (r * 2 + 5)), c)


## How far something has come, as a ring that closes from the top, in 24 steps.
func dial(at: Vector2, r: int, k: float, c: Color) -> void:
	var half := ceilf(k * 24.0) / 24.0 * PI
	if half > 0.0:
		bow(at, half - PI / 2.0, r, half, 2.0, c)


## Drawn later, together with everything else that uses this picture.
func stamp(tex: Texture2D, at: Vector2, turn: float, where: Rect2, c: Color = Color.WHITE) -> void:
	_late.get_or_add(tex, []).append([at, turn, where, c])


func _draw_late() -> void:
	var off := _offset()
	for tex: Texture2D in _late:
		for s: Array in _late[tex]:
			draw_set_transform(off + s[0], s[1])
			draw_texture_rect(tex, s[2], false, s[3])
	_late.clear()
	draw_set_transform(off)


## Turned rectangles, not polygons: the graphics chip draws a whole volley of them at once.
func _warn_line(at: Vector2, a: float, length: float, width: float, k: float) -> void:
	draw_set_transform(_offset() + at, a)
	draw_rect(Rect2(0, -width * 0.5, length, width), Color(DANGER, 0.15))
	draw_rect(Rect2(0, -width * 0.5, length * k, width), Color(DANGER, 0.14))
	var x := 4.0 + fmod(clock * 30.0, 14.0)
	while x < length:  # ticks that march the way it will go
		draw_rect(Rect2(x, -width * 0.5, 2, width), Color(DANGER_EDGE, 0.5 if x < length * k else 0.2))
		x += 14.0
	draw_rect(Rect2(0, -width * 0.5 - 0.5, length, 1), DANGER_EDGE)
	draw_rect(Rect2(0, width * 0.5 - 0.5, length, 1), DANGER_EDGE)
	draw_rect(Rect2(length - 0.5, -width * 0.5, 1, width), DANGER_EDGE)
	draw_set_transform(_offset())


## Burning lumps and then smoke, in the largest size that fits. False when it would have to be stretched.
func blast(at: Vector2, r: float, k: float, strong: float = 1.0) -> bool:
	var double := 2.0 if r >= 112.0 else 1.0
	var y := 0
	var fits := -1
	for i in BLASTS.size():
		if BLASTS[i] * double > r + 2.0:
			break
		fits = BLASTS[i] * 3
		y += fits
	if fits < 0 or r > 200.0:
		return false
	var wide := Vector2.ONE * fits * double
	draw_texture_rect_region(_tex.blasts, Rect2((at - wide * 0.5).round(), wide), Rect2(clampi(int(k * 5.0), 0, 4) * fits, y - fits, fits, fits), Color(1, 1, 1, strong * minf(1.0, (1.0 - k) * 2.5)))
	return true


## What is left in the air behind a blade: nothing where it began, thick and white at the edge that cuts.
func _smear(at: Vector2, r: float, from: float, arc: float, alpha: float) -> void:
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	var order := PackedInt32Array()
	for band in 4:
		var c := Color(SMEAR[band], alpha * (0.5 if band == 0 else 0.85))
		for i in 21:
			var t := i / 20.0
			var way := Vector2.from_angle(from + arc * t)
			var deep := r * 0.44 * sin(minf(1.0, maxf(0.0, t - band * 0.1) * 1.08) * PI * 0.62) * (1.0 - band * 0.27)
			pts.append(at + way * r)
			pts.append(at + way * (r - deep))
			cols.append(c)
			cols.append(c)
			if i > 0:
				var n := pts.size()
				order.append_array([n - 4, n - 3, n - 2, n - 3, n - 1, n - 2])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), order, pts, cols)


func _wedge(at: Vector2, a: float, arc: float, r: float, color: Color) -> void:
	var pts := PackedVector2Array([at])
	for i in 13:
		pts.append(at + Vector2.from_angle(a - arc / 2.0 + arc * i / 12.0) * r)
	draw_colored_polygon(pts, color)


func _draw_hazard(h: Dictionary) -> void:
	var k := clampf(h.t / maxf(h.warn, 0.01), 0.0, 1.0)
	var fired: bool = h.done or (h.dur > 0.0 and h.t >= h.warn)
	var fade: float = 1.0 if h.dur > 0.0 else 1.0 - (h.t - h.warn) / 0.3
	if ViewWild.hazard(self, h, k, fired, fade):
		return
	match h.type:
		"circle":
			var at := p(h.pos)
			if h.friendly:  # the Wanderer's own stars, never red
				if fired:
					if not blast(at, h.r * S, 1.0 - fade, 0.85):
						_disc(at, h.r * S, Color(1.0, 0.75, 0.4, 0.55 * fade))
					ring(at, h.r * S, Color(1.0, 0.82, 0.54, 0.5 * fade))
				else:
					draw_arc(at, h.r * S, 0.0, TAU, 48, Color(1.0, 0.82, 0.54, 0.45), 1.0)
					var from := at + Vector2(-70, -110) * (1.0 - k)
					draw_line(from - Vector2(12, 19), from, Color(1.0, 0.8, 0.5, 0.7), 2.0)
					draw_circle(from, 4.0, Color("ffe9b0"))
			elif fired:
				_disc(at, h.r * S, Color(1.0, 0.45, 0.3, 0.3 * fade))
				if not blast(at, h.r * S, 1.0 - fade, 0.8):
					_disc(at, h.r * S, Color(1.0, 0.45, 0.3, 0.36 * fade))
			elif h.spawn != "":
				draw_arc(at, h.r * S, clock * 4.0, clock * 4.0 + 4.5, 20, DANGER_EDGE, 2.0)
				draw_circle(at, h.r * S * k, Color(DANGER, 0.25))
			else:
				_warn_circle(at, h.r * S, k)
		"line":
			if fired:
				draw_set_transform(_offset() + p(h.pos), h.a)
				draw_rect(Rect2(0, -h.w * S * 0.5, h.len * S, h.w * S), Color(1.0, 0.55, 0.4, 0.8 * fade))
				draw_set_transform(_offset())
			else:
				_warn_line(p(h.pos), h.a, h.len * S, h.w * S, k)
		"cone":
			if fired:
				_wedge(p(h.pos), h.a, h.arc, h.r * S, Color(1.0, 0.45, 0.35, 0.55 * fade))
			else:
				_wedge(p(h.pos), h.a, h.arc, h.r * S, Color(DANGER, 0.08))
				_wedge(p(h.pos), h.a, h.arc, h.r * S * k, Color(DANGER, 0.13))
				var strokes := maxi(3, int(h.arc * 5.0))
				for i in range(1, strokes):  # in the order it will pass
					var way := Vector2.from_angle(h.a + h.arc * (float(i) / strokes - 0.5))
					draw_line(p(h.pos) + way * 12.0, p(h.pos) + way * h.r * S, Color(DANGER_EDGE, 0.5 if i < strokes * k else 0.14), 1.0)
				draw_arc(p(h.pos), h.r * S, h.a - h.arc / 2.0, h.a + h.arc / 2.0, 16, DANGER_EDGE, 1.0)
				draw_line(p(h.pos), p(h.pos + Vector2.from_angle(h.a - h.arc / 2.0) * h.r), Color(DANGER_EDGE, 0.6), 1.0)
				draw_line(p(h.pos), p(h.pos + Vector2.from_angle(h.a + h.arc / 2.0) * h.r), Color(DANGER_EDGE, 0.6), 1.0)
		"ring":
			var r: float = SimCore.ring_radius(h) * S
			var from: float = h.gap + h.gap_w / 2.0 if h.gap_w > 0.0 else 0.0
			var to: float = h.gap - h.gap_w / 2.0 + TAU if h.gap_w > 0.0 else TAU
			if h.t < h.warn:
				draw_arc(p(h.pos), h.r0 * S, from, to, 72, Color(DANGER_EDGE, 0.35 + 0.5 * k), 2.0)
			elif not h.done:
				draw_arc(p(h.pos), r, from, to, 72, Color(DANGER, 0.55), h.thick * S)
				draw_arc(p(h.pos), r, from, to, 72, DANGER_EDGE, 2.0)
		"beam":
			var a: float = SimCore.beam_angle(h)
			if h.t < h.warn:
				_warn_line(p(h.pos), h.a, h.len * S, h.w * S, k)
				draw_arc(p(h.pos), 60.0, h.a, h.a + signf(h.spin) * 1.0, 16, DANGER_EDGE, 2.0)  # which way it will turn
			elif not h.done:
				var end := p(h.pos + Vector2.from_angle(a) * h.len)
				draw_line(p(h.pos), end, Color(DANGER, 0.7), h.w * S)
				draw_line(p(h.pos), end, Color(1.0, 0.75, 0.55, 0.95), h.w * S * 0.45)
				draw_line(p(h.pos), end, Color.WHITE, 1.0)


## A pool of this radius with its rim, painted once: a city can have a hundred on screen.
func _pool(r: int) -> Texture2D:
	if not _pools.has(r):
		var n := r * 2 + 2
		var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
		for i in n * n:
			var d := Vector2(i % n - r - 0.5, i / n - r - 0.5).length()
			if d < r + 0.5:
				img.set_pixel(i % n, i / n, Color(1, 1, 1, 0.64 if d > r - 0.5 else 0.22))
		_pools[r] = ImageTexture.create_from_image(img)
	return _pools[r]


func _draw_ground(seen: Rect2) -> void:
	var specks := []
	for pool: Dictionary in sim.pools:
		var at := p(pool.pos)
		if not seen.grow(60.0).has_point(at):
			continue
		var a := minf(1.0, pool.life)
		var c: Color = POOLS[pool.kind]
		var pic := _pool(ceili(pool.r * S))
		draw_texture(pic, (at - pic.get_size() * 0.5).round(), Color(c, a))
		for i in 1 + particles:
			var q: Vector2 = at + Vector2.from_angle(i * 2.1 + clock * 2.0 + pool.pos.x) * pool.r * S * 0.55
			specks.append([Rect2(q.round(), Vector2(2, 2)), Color(c, 0.9 * a)])
	for k: Array in specks:
		draw_rect(k[0], k[1])
	for a: Dictionary in sim.patches:
		var c := Color(0.6, 0.95, 1.0) if a.source == "nova" else Color(1.0, 0.7, 0.35)  # a crater burns amber
		draw_circle(p(a.pos), a.r * S, Color(c, 0.07 + 0.04 * sin(clock * 12.0)))
		draw_arc(p(a.pos), a.r * S, clock, clock + 5.0, 32, Color(c, 0.35), 1.0)
	for m: Dictionary in sim.mines:
		var at := p(m.pos)
		if seen.has_point(at):
			var armed: bool = m.arm <= 0.0 and fmod(clock, 0.5) < 0.3
			_item("mine_lit" if armed else "mine", at)
			if armed:
				draw_arc(at, 13.0, 0.0, TAU, 20, Color(1.0, 0.78, 0.4, 0.4), 1.0)
	for h: Dictionary in sim.hazards:
		_draw_hazard(h)
	_draw_rims()
	for h: Dictionary in sim.hazards:  # flames along the lines that have fired
		if h.type == "line" and (h.done or (h.dur > 0.0 and h.t >= h.warn)):
			var fade: float = 1.0 if h.dur > 0.0 else 1.0 - (h.t - h.warn) / 0.3
			for i in 14:
				var q: Vector2 = p(h.pos + Vector2.from_angle(h.a) * (i + 0.5) * h.len / 14.0)
				draw_texture_rect(_tex.flame, Rect2(q - Vector2(4, 7 * fade + 1), Vector2(8, 7 * fade + 4)), false, Color(0.85, 0.75, 1.0, fade))
	for e in sim.enemies:  # a warder's field
		if e.ai == "warder":
			draw_set_transform(_offset() + p(e.pos), -clock * 0.5)
			draw_texture(_tex.field, Vector2(-66, -66))
	draw_set_transform(_offset())
	var near := seen.grow(140.0)
	for e in sim.enemies:
		if e.elite != "":
			var c: Color = Data.ELITES[e.elite].color
			draw_arc(p(e.pos) + Vector2(2, 3), e.r * S + 5.0, clock * 2.0, clock * 2.0 + 5.0, 32, c, 2.0)
		if (e.wind > 0.0 or e.elite != "" or e.hasty > 0.0 or ViewWild.SHOWS.has(e.ai)) and near.has_point(p(e.pos)):
			ViewWild.tell(self, e)
		if e.wind <= 0.0:
			continue
		var k := clampf(1.0 - e.wind / maxf(e.wind_max, 0.01), 0.0, 1.0)
		match e.ai:
			"caster", "blinker", "gunner":
				_warn_line(p(e.pos), e.aim, 65.0, 4.0, k)
			"wisp":
				for off: float in [-0.28, 0.0, 0.28]:
					_warn_line(p(e.pos), e.aim + off, 60.0, 3.0, k)
			"stalker":
				_warn_line(p(e.pos), e.aim, 130.0, 15.0, k)
			"mauler":
				_warn_line(p(e.pos), e.aim, 100.0, 26.0, k)
			"diver":
				_warn_line(p(e.pos), e.aim, 215.0, 12.0, k)
			"leaper":
				draw_dashed_line(p(e.pos), p(e.mark), DANGER_EDGE, 1.0, 4.0)
			"boss", "lord":
				if e == sim.lord and not sim.lord_tell.is_empty():
					_lord_tell(e, sim.lord_tell)
				match sim.boss_attack:
					"ring":
						draw_arc(p(e.pos), 50.0 + 20.0 * k, sim.boss_gap + 0.42, sim.boss_gap - 0.42 + TAU, 48, Color(DANGER, 0.4 + 0.5 * k), 4.0)
					"spiral":
						for arm in 2:
							draw_arc(p(e.pos), 40.0 + 30.0 * k, clock * 3.0 + arm * PI, clock * 3.0 + arm * PI + 1.6, 16, DANGER_EDGE, 3.0)
					"glide", "charge":
						_warn_line(p(e.pos), e.aim, 270.0, e.r, k)
					"flurry":
						_wedge(p(e.pos), e.aim, 1.2, 70.0 + 40.0 * k, Color(DANGER, 0.14 + 0.14 * k))
					"mirror":
						for i in 3:
							var from := p(sim.pos + Vector2.from_angle(e.aim + i * TAU / 3.0 + PI) * 330.0)
							_warn_circle(from, 14.0, k)
						_draw_rims()
					"maw":
						for i in 4:
							var q := 95.0 * fposmod(1.0 - clock * 1.4 + i * 0.25, 1.0)
							draw_arc(p(e.pos), q, 0.0, TAU, 40, Color(0.9, 0.5, 0.8, 0.45), 1.0)
	_draw_rims()
	_draw_late()


## What a miniboss gathers itself for, when it cannot be marked where it will land.
func _lord_tell(e: SimCore.Foe, tell: Dictionary) -> void:
	var at := p(e.pos)
	var k: float = tell.k
	match tell.what:
		"fan":
			var arc := minf(tell.arc, TAU)
			_wedge(at, e.aim, arc, 60.0 + 90.0 * k, Color(DANGER, 0.1 + 0.16 * k))
			for s: float in [-0.5, 0.5]:
				draw_line(at + Vector2.from_angle(e.aim + s * arc) * 26.0, at + Vector2.from_angle(e.aim + s * arc) * (60.0 + 90.0 * k), DANGER_EDGE, 1.0)
		"spin":
			for arm in 3:
				var a := clock * (2.0 + 6.0 * k) + arm * TAU / 3.0
				draw_arc(at, 34.0 + 12.0 * arm, a, a + 1.7, 14, Color(DANGER, 0.45 + 0.45 * k), 3.0)
		"pull":
			for i in 3:
				var q: float = tell.r * S * (1.0 + 1.3 * fposmod(1.0 - clock * 1.2 + i / 3.0, 1.0))
				draw_arc(at, q, 0.0, TAU, 40, Color(0.9, 0.5, 0.8, 0.4), 1.0)
		_:  # everything it has, all round
			draw_arc(at, lerpf(96.0, 30.0, k), 0.0, TAU, 44, Color(DANGER, 0.3 + 0.6 * k), 2.0 + 3.0 * k)


func _player_frame() -> Vector2i:  # (row, column)
	var dir := row((sim.aim_at - sim.pos).angle() if sim.manual and sim.trigger else sim.face)
	if sim.ended and not sim.won:
		return Vector2i(dir, 12 + mini(3, int(end_t * 5.0)))
	if sim.dash_t > 0.0:
		return Vector2i(row(sim.dash_dir.angle()), 16)
	if sim.hurt > 0.2:
		return Vector2i(dir, 11)
	if sim.t - sim.pose_at < 0.24:
		return Vector2i(row(sim.pose_aim), 8 + mini(2, int((sim.t - sim.pose_at) / 0.08)))
	if sim.moving:
		return Vector2i(dir, 2 + int(sim.t * 12.0) % 6)
	return Vector2i(dir, int(clock * 2.0) % 2)


## How full the hero's own meter is, 0..1: Flow, fragments, plating or static.
func trait_level() -> float:
	return sim.meter()


func _draw_pickup(g: Dictionary, at: Vector2) -> void:
	if g.has("chest"):
		draw_circle(at, 21.0 + sin(clock * 6.0) * 2.0, Color(1.0, 0.82, 0.45, 0.2))
		_item("chest", at + Vector2(0, roundi(sin(clock * 5.0) * 2.0)))
	elif g.has("mote"):
		_item("coin", at + Vector2(0, roundi(sin(clock * 4.0 + g.pos.x))))
	elif g.has("relic"):
		draw_circle(at, 22.0 + sin(clock * 5.0) * 2.0, Color(0.8, 0.6, 1.0, 0.25))
		_item("relic", at)
	elif g.has("power"):
		draw_circle(at, 17.0 + sin(clock * 6.0), Color(0.9, 0.96, 1.0, 0.22))
		_item(g.power, at)
	elif g.heal > 0.0:
		_item("heal", at + Vector2(0, roundi(sin(clock * 4.0 + g.pos.x))))
	else:
		_item("gem_big" if g.v > 3 else "gem", at)


func _draw_actors(seen: Rect2) -> void:
	var me := p(sim.pos)
	var tails := PackedVector2Array()  # of what flies in after the boss has fallen, all in one stroke
	for g: Dictionary in sim.gems:
		if g.has("home") and g.fly > 200.0 and seen.has_point(p(g.pos)):
			var at := p(g.pos)
			tails.append_array([at, at + Vector2(at - me).limit_length(minf(16.0, g.fly * 0.012))])
	if not tails.is_empty():
		draw_multiline(tails, Color(0.75, 0.92, 1.0, 0.4), 2.0)
	for g: Dictionary in sim.gems:
		var at := p(g.pos)
		if seen.has_point(at):
			_draw_pickup(g, at)
	for d: Dictionary in sim.dying:
		var at := p(d.pos)
		if d.t < 0.0 or not seen.has_point(at):
			continue
		if d.kind == "burst":
			draw_arc(at, 4.0 + d.t * 70.0, 0.0, TAU, 24, Color(0.85, 0.65, 1.0, 1.0 - d.t / 0.4), 2.0)
		elif d.has("boss"):
			var k: float = d.t / 2.4
			var shake := Vector2(sin(clock * 90.0), cos(clock * 71.0)) * (2.0 + k * 4.0)
			var fade := 1.0 - maxf(0.0, k - 0.6) * 2.5
			var size := 1.0 - maxf(0.0, k - 0.6)
			var col := 7
			if redrawn(d.kind) != "":  # it comes apart instead of shrinking
				size = 1.0
				col = 7 + mini(4, int(k * 6.0))
			_sprite(self, d.kind, at + shake, row(d.dir.angle()), col, false, Color(1, 1, 1, fade), size)
			if fmod(d.t, 0.24 - k * 0.16) < 0.06:
				_sprite(self, d.kind, at + shake, row(d.dir.angle()), col, true, Color(1, 1, 1, 0.45 * fade), size)
			draw_arc(at, 30.0 + fmod(d.t * 150.0, 140.0), 0.0, TAU, 48, Color(0.8, 0.6, 1.0, 1.0 - fmod(d.t * 150.0, 140.0) / 140.0), 2.0)
		else:
			_sprite(self, d.kind, at, row(d.dir.angle()), 8 + mini(3, int(d.t * 10.0)), false, Color(1, 1, 1, clampf((0.4 - d.t) * 10.0, 0.0, 1.0)) if redrawn(d.kind) != "" else Color.WHITE)
	# all the shadows, then the foes one kind after another: the graphics chip gets few pictures to switch between
	var bars := []
	var sick := []
	var kinds := {}
	for e in sim.enemies:
		var at := p(e.pos)
		if not seen.has_point(at):
			continue
		if e.under:  # all there is to see of it is the earth it moves
			continue
		if e.ai != "boss":
			_shadow(at + (Vector2(12, 18) if e.over else Vector2.ZERO), e.r * S * (0.95 - 0.4 * absf(sim.lord_lift if e == sim.lord else 0.0)))
		if not kinds.has(e.kind):
			kinds[e.kind] = []
		kinds[e.kind].append(e)
	var crowd := []
	var above := "lord" if kinds.has("lord") and redrawn("lord") != "" else ""  # its shape is worth seeing: the crowd goes under it
	for k: String in kinds:
		if k != above and (sim.boss == null or k != sim.boss.kind):
			crowd.append_array(kinds[k])
	crowd.append_array(kinds.get(above, []))
	if sim.boss != null:
		crowd.append_array(kinds.get(sim.boss.kind, []))
	var kind := ""
	var champion := false
	var name := ""  # of its redrawn sheet
	var sheet: Texture2D
	var cell := 0
	var dressed := []  # what the redrawn ones wear: [column, size of the thing, place, row, tint]
	for e: SimCore.Foe in crowd:
		if e.kind != kind or (e.elite != "") != champion:
			kind = e.kind
			champion = e.elite != ""
			name = redrawn(kind)
			if name != "":
				sheet = new_sheet(name, sim.boss_phase > 1 and (e == sim.boss or e == sim.lord), champion and not Art.boss(name))
			else:
				sheet = _sheet(kind, false) if _sheets.has(kind) else flesh(sim.brood.foes[kind]).get_texture()
			cell = sheet.get_height() / 8
		if e.elite != "" or e.ai == "pod" or e.ai == "turret":
			bars.append(e)
		if e.venom > 0 or e.burn_t > 0.0 or e.cold > 0 or sim.t < e.branded:
			sick.append(e)
		var at := p(e.pos)
		var size := 1.0 if e == sim.lord else (1.5 if e.goal and e.speed == 0.0 else (1.35 if champion and name == "" else 1.0))
		var frozen: bool = sim.freeze_t > 0.0 and e != sim.boss
		var col := int((0.0 if frozen else sim.t) * 8.0 + e.phase * 4.0) % 4
		if e.dash > 0.0 or e.strike > 0.0:
			col = 6
		elif e.wind > 0.0:
			col = 4 if e.wind > e.wind_max * 0.5 else 5
		var tint := Color.WHITE
		if e.slow > 0.0 or frozen:
			tint = Color(0.6, 0.85, 1.0)
		elif e.venom > 0 or e.burn_t > 0.0 or e.cold > 0:
			tint = Color(0.8, 1.0, 0.62)
		if e.asleep:
			tint = Color(0.62, 0.66, 0.78)
			col = 0
		if e == sim.boss and sim.boss_phase == 3:
			tint = tint * Color(1.08, 0.93, 1.04)
		if e == sim.boss and sim.boss_attack == "burrow" and e.wind > 0.0:  # under the sand: only its shape shows
			tint.a = 0.3
		if ViewWild.HIDES.has(e.ai):
			tint.a *= ViewWild.shown(self, e)
		if e == sim.lord and sim.lord_lift != 0.0:
			if sim.lord_lift < 0.0:
				tint.a = 1.0 + 0.75 * sim.lord_lift
			else:
				at.y -= 62.0 * sim.lord_lift
			col = 6
		var wide := Vector2(cell, cell) * size
		if name != "":
			if (e == sim.boss or e == sim.lord) and shadows == 1:  # too large for a round shadow
				draw_texture_rect_region(sheet, Rect2((at - wide * 0.5).round() + (Vector2(5, 7) if sim.lord_lift <= 0.0 or e == sim.boss else Vector2(5, 7 + 62.0 * sim.lord_lift)), wide), Rect2(col * cell, row(e.dir.angle()) * cell, cell, cell), Color(0, 0, 0, 0.35 * tint.a))
			if e != sim.boss and e != sim.lord:
				var family: String = name.get_slice("_", 1)
				for what: String in [sim.brood.foes[kind].get("strain", ""), e.elite]:
					if what != "":
						dressed.append([Art.WORN.find(what), champion or family in Art.LARGE, at, row(e.dir.angle()), tint])
		draw_texture_rect_region(sheet, Rect2((at - wide * 0.5).round(), wide), Rect2(col * cell, row(e.dir.angle()) * cell, cell, cell), tint)
		if bodies != null:
			bodies.append([sheet, Rect2((at - wide * 0.5).round(), wide), Rect2(col * cell, row(e.dir.angle()) * cell, cell, cell), 0.7 if e == sim.boss or e == sim.lord else 0.42])
		if e.flash > 0.0:  # a tint of white, never a solid blot: the fight stays readable
			if name != "":
				_cell(self, sheet, at, row(e.dir.angle()), col, true, Color(1, 1, 1, 0.3 if e == sim.boss else 0.35), size)
			else:
				_sprite(self, e.kind, at, row(e.dir.angle()), col, true, Color(1, 1, 1, 0.3 if e == sim.boss else 0.35), size)
		if e == sim.boss and sim.boss_phase > 1:  # pieces of it orbit
			for i in (sim.boss_phase - 1) * 5:
				var q := at + Vector2.from_angle(clock * (1.2 if sim.boss_phase == 2 else 2.4) + i * TAU / ((sim.boss_phase - 1) * 5.0)) * (64.0 + 3.0 * sin(clock * 4.0 + i))
				if name != "":
					_cell(self, new_sheet(name.get_slice("_", 0) + "_bits"), q.round(), row(clock * 3.0 + i), 0, false, Color.WHITE)
				else:
					_sprite(self, "shard", q.round(), row(clock * 3.0 + i), 0, false, Color("c58ae8"), 0.8)
	for q: Array in dressed:
		_cell(self, new_sheet("worn_big" if q[1] else "worn"), q[2], q[3], q[0], false, q[4])
	for e: SimCore.Foe in bars:  # after all the foes: one between two foes costs two picture switches
		var at := p(e.pos)
		var w: float = e.r
		draw_rect(Rect2(at + Vector2(-w / 2.0, -e.r * S - 9.0), Vector2(w, 2)), Color("1b2128"))
		draw_rect(Rect2(at + Vector2(-w / 2.0, -e.r * S - 9.0), Vector2(roundf(w * clampf(e.hp / e.max_hp, 0.0, 1.0)), 2)), Data.ELITES[e.elite].color if e.elite != "" else Color("b0773a"))
	for e: SimCore.Foe in sick:
		ViewArms.venom(self, e, p(e.pos))
		ViewForge.marks(self, e, p(e.pos))
		ViewDeep.marks(self, e, p(e.pos))
	ViewFinds.marks(self, seen)
	_draw_weapons_under(me)
	ViewArms.under(self, me)
	ViewForge.under(self, me)
	ViewDeep.under(self, me)
	ViewCast.under(self, me)
	_draw_hero(me)
	ViewArms.over(self)
	ViewForge.over(self)
	ViewDeep.over(self, p(sim.pos))
	ViewCast.over(self)
	_draw_weapons_over()
	_hero_again(me)
	_draw_shots(seen)
	var told := {}
	for n: Dictionary in sim.numbers:
		var at := p(n.pos) - Vector2(0, n.t * 18.0)
		var spot := Vector2i(at) / 14
		if seen.has_point(at) and not told.has(spot) and absf(at.x - me.x) + absf(at.y - me.y) > 30.0:  # never a heap of them, never on the hero
			told[spot] = true
			Pix.draw(self, str(n.v), at, Color(1.0, 0.75, 0.35, 1.0 - n.t / 0.6) if n.big else Color(1.0, 0.95, 0.8, 1.0 - n.t / 0.6), 1, 1)


## Once more over the hero's own effects, with a bright edge: whatever goes on, the hero is seen.
func _hero_again(me: Vector2) -> void:
	if sim.ended or sim.inv > 0.0 and fmod(clock, 0.16) < 0.06:
		return
	var f := _player_frame()
	for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		_sprite(self, sim.hero_id, me + side, f.x, f.y, true, Color(sim.hero.color, 0.8))
	_sprite(self, sim.hero_id, me, f.x, f.y, sim.hurt > 0.28)


func _draw_hero(me: Vector2) -> void:
	var color: Color = sim.hero.color
	for r: Dictionary in sim.rifts:  # a torn place that turns faster until it bursts
		var at := p(r.pos)
		var k: float = r.t / Data.HERO.rift_life
		var wide: float = Data.HERO.rift_r * sim.area * S
		draw_circle(at, wide, Color(0.3, 0.32, 0.75, 0.2))
		draw_arc(at, wide, 0.0, TAU, 40, Color(color, 0.7), 1.0)
		for i in 6:
			draw_line(at + Vector2.from_angle(clock * 2.0 + i * TAU / 6.0) * wide * (1.0 - k * 0.6), at + Vector2.from_angle(clock * 2.0 + (i + 2) * TAU / 6.0) * wide * (1.0 - k * 0.6), Color(color, 0.35 + 0.5 * k), 1.0)
		_item("star", at)
	draw_circle(me + Vector2(3, 5), 14.0 if sim.hero_id in ["brann", "cassia", "dorn"] else 11.0, Color(0, 0, 0, 0.35))
	draw_texture_rect(_tex.glow_white, Rect2(me - Vector2(80, 80), Vector2(160, 160)), false, Color(color, 0.4))  # under the hero, never over
	# the ring underfoot keeps the hero findable in a crowd, and fills with the hero's own meter
	draw_arc(me + Vector2(0, 1), 21.0, 0.0, TAU, 40, Color(0.02, 0.04, 0.08, 0.5), 4.0)
	draw_arc(me + Vector2(0, 1), 21.0, 0.0, TAU, 40, Color(color, 0.35), 1.0)
	var full := trait_level()
	if full > 0.0:
		draw_arc(me + Vector2(0, 1), 21.0, -PI / 2.0, -PI / 2.0 + TAU * full, 40, color if full < 1.0 or fmod(clock, 0.3) < 0.15 else Color.WHITE, 2.0)
	if sim.manual and not sim.ended:  # a mark on the ring: this way
		var way := Vector2.from_angle((sim.aim_at - sim.pos).angle())
		var tip := me + Vector2(0, 1) + way * 27.0
		draw_colored_polygon(PackedVector2Array([tip, tip - way * 6.0 + way.orthogonal() * 4.0, tip - way * 6.0 - way.orthogonal() * 4.0]), Color(color, 0.95 if sim.trigger else 0.6))
	var f := _player_frame()
	if sim.dash_t > 0.0 and sim.dash_speed() > 0.0:
		for i in range(1, 5):
			_sprite(self, sim.hero_id, me - (sim.dash_dir * i * 13.0).round(), f.x, f.y, true, Color(color, 0.42 - i * 0.08))
	elif sim.flow > 0 and sim.moving:  # Flow leaves a wake
		for i in range(1, 3):
			_sprite(self, sim.hero_id, me - (sim.vel * 0.02 * i).round(), f.x, f.y, true, Color(color, 0.3 * sim.flow / Data.HERO.flow_max))
	var blink := sim.inv > 0.0 and not sim.ended and fmod(clock, 0.16) < 0.06
	_sprite(self, sim.hero_id, me, f.x, f.y, sim.hurt > 0.28, Color(1, 1, 1, 0.45 if blink else 1.0))
	if sim.plate > 1.0:
		for i in 3:
			var a := clock * 0.6 + i * TAU / 3.0
			draw_arc(me, 25.0, a, a + 1.5 * full, 10, Color(1.0, 0.86, 0.66, 0.85), 2.0)
	if sim.hero_id == "nyx" and (full > 0.55 or sim.storm_t > 0.0):  # static crawls over the body
		for i in (6 if sim.storm_t > 0.0 else 3):
			var q := me + Vector2.from_angle(hash(int(clock * 14.0) * 7 + i) % 628 * 0.01) * 14.0
			var r := q + Vector2(hash(int(clock * 14.0) + i * 3) % 13 - 6, hash(int(clock * 14.0) + i * 5) % 13 - 6)
			draw_polyline(PackedVector2Array([q, (q + r) * 0.5 + Vector2(2, -2), r]), Color(0.85, 1.0, 0.95, 0.9), 1.0)
	if sim.storm_t > 0.0:
		for i in 3:
			draw_arc(me, 34.0 + i * 9.0, -clock * (5.0 - i) + i * 2.0, -clock * (5.0 - i) + i * 2.0 + 2.4, 20, Color(color, 0.4 - i * 0.1), 2.0)
	if sim.ward > 0.0 and sim.shield <= 0.0 and not sim.ended:  # the Aegis is up
		for i in 6:
			draw_arc(me, 23.0, clock + i * TAU / 6.0, clock + i * TAU / 6.0 + 0.6, 6, Color(1.0, 0.82, 0.45, 0.8), 1.0)
	if sim.bastion_t > 0.0:
		draw_circle(me, 30.0, Color(1.0, 0.82, 0.45, 0.18))
		draw_arc(me, 30.0, -clock * 3.0, -clock * 3.0 + TAU, 8, Color("ffd089"), 2.0)
	if sim.overdrive_t > 0.0:
		for i in 3:
			draw_arc(me, 27.0, clock * 9.0 + i * 2.1, clock * 9.0 + i * 2.1 + 0.9, 8, Color("e6f6fa"), 2.0)


func _draw_weapons_under(me: Vector2) -> void:
	for w: Dictionary in sim.weapons:
		match w.id:
			"glaive":
				draw_arc(me, 22.0, 0.0, TAU, 40, Color(0.6, 0.9, 0.95, 0.3), 1.0)
				for i in 2:
					var a := clock * 5.0 + i * PI
					draw_arc(me + Vector2.from_angle(a) * 22.0, 7.0, a - 0.4, a + 2.4, 10, Color("e6f6fa"), 2.0)
			"singularity":
				if w.has("hole"):
					var h: Dictionary = w.hole
					var at := p(h.pos)
					draw_circle(at, 34.0, Color(0.35, 0.2, 0.55, 0.28))
					for i in 3:
						var r: float = 14.0 + h.t * 36.0 + i * 7.0
						draw_arc(at, r, clock * 7.0 + i * 2.1, clock * 7.0 + i * 2.1 + 3.4, 24, Color(0.78, 0.55, 0.95, 0.85), 2.0)
					draw_circle(at, 9.0, Color("08070d"))
					draw_arc(at, 10.0, 0.0, TAU, 24, Color("e6f6fa"), 1.0)


func _draw_weapons_over() -> void:
	for w: Dictionary in sim.weapons:
		match w.id:
			"shards", "constellation":
				var s := sim.shard_stats(w)
				var big: bool = w.id == "constellation"
				if big:
					var line := PackedVector2Array()
					for i in s.n + 1:
						line.append(p(sim.shard_pos(w, s.n, s.orbit, i * 3 % s.n)))
					draw_polyline(line, Color(0.6, 0.92, 0.95, 0.28), 1.0)
				for i in s.n:
					var a: float = w.get("a", 0.0) + float(i) / s.n * TAU
					_sprite(self, "shard", p(sim.shard_pos(w, s.n, s.orbit, i)), row(a + PI / 2.0), 1 if big or w.lvl >= 4 else 0)
			"beam", "lattice":
				if w.get("on", 0.0) > 0.0:
					var me := p(sim.pos)
					var width: float = (15.0 if w.id == "lattice" else (13.0 if w.lvl < 3 else 20.0)) * sim.area
					var length := 220.0 if w.id == "lattice" else 235.0
					for a: float in sim.beam_angles(w):
						var end := me + Vector2.from_angle(a) * length
						draw_line(me + Vector2.from_angle(a) * 24.0, end, Color(1.0, 0.75, 0.4, 0.28), width)
						draw_line(me + Vector2.from_angle(a) * 24.0, end, Color(1.0, 0.86, 0.55, 0.8), width * 0.4)
						draw_line(me + Vector2.from_angle(a) * 24.0, end, Color.WHITE, 1.0)
			"drone", "warden":
				for d: Dictionary in w.get("list", []):
					var at := p(d.pos) + Vector2(0, roundi(sin(clock * 3.0)))
					_shadow(at + Vector2(3, 5), 4.0)
					_sprite(self, "warden" if w.id == "warden" else "drone", at, row(d.a), int(clock * 8.0) % 2)
					if w.id == "drone":  # upgrades bolt onto the machine
						var f := Vector2.from_angle(d.a)
						if w.lvl >= 3:
							for side: float in [-1.0, 1.0]:
								draw_rect(Rect2((at + f.orthogonal() * side * 8.0 + f * 3.0).round() - Vector2.ONE, Vector2(3, 3)), Color("ffc46a"))
						if w.lvl >= 5:
							for i in 3:
								draw_rect(Rect2((at - f * 9.0 + f.orthogonal() * (i - 1) * 4.0).round(), Vector2(2, 2)), Color("e6f6fa"))


func _draw_shots(seen: Rect2) -> void:
	var i_fx := 0
	for f: Dictionary in sim.fx:
		var k: float = f.t / f.life
		i_fx += 1
		if f.type == "spark":  # nearly all of them are
			if (particles == 2 or i_fx % (3 - particles) == 0) and seen.has_point(p(f.pos)):
				draw_rect(Rect2(p(f.pos), Vector2(2, 2) if k < 0.5 else Vector2.ONE), Color(TINT[f.tint], 1.0 - k * 0.7))
			continue
		match f.type:
			"slash":
				ViewArms.effect(self, f, k)
			"lash", "frost", "crack", "rail", "dice":
				ViewForge.effect(self, f, k)
			"rock":
				ViewCast.rock(self, f, k)
			"sweep":
				var me := p(sim.pos)
				_smear(me, f.r * S, f.a - f.arc / 2.0, f.arc * minf(1.0, 0.25 + k * 2.5), 1.0 - k)
				for i in range(1, f.layers):
					var r: float = f.r * S * (1.0 - i * 0.13) * (0.75 + 0.25 * minf(1.0, k * 3.0))
					draw_arc(me, r, f.a - f.arc / 2.0, f.a - f.arc / 2.0 + f.arc * minf(1.0, k * 2.5), 40,
						Color(0.4, 0.88, 0.95, (1.0 - k) * 0.6), 1.0)
			"nova":
				if f.tint == "amber":
					blast(p(f.pos), f.r * S, k, 0.85)
				draw_arc(p(f.pos), f.r * S * (0.25 + 0.75 * minf(1.0, k * 1.6)), 0.0, TAU, 64, Color(TINT[f.tint], 1.0 - k), 3.0)
				draw_circle(p(f.pos), f.r * S * minf(1.0, k * 1.6), Color(TINT[f.tint], 0.09 * (1.0 - k)))
			"zap":
				var line := PackedVector2Array()
				for i in f.line.size() - 1:
					var a := p(f.line[i])
					var b := p(f.line[i + 1])
					var side := (b - a).normalized().orthogonal() * minf(9.0, a.distance_to(b) * 0.14)
					line.append(a)
					for j in range(1, 6):  # short straight runs, never a curve
						line.append(a.lerp(b, j / 6.0) + side * (hash(int(clock * 20.0) * 31 + i * 7 + j) % 201 * 0.01 - 1.0))
				line.append(p(f.line[-1]))
				draw_polyline(line, Color(0.2, 0.28, 0.61, 0.8 * (1.0 - k)), 5.0)
				draw_polyline(line, Color(0.42, 0.68, 0.98, 1.0 - k), 3.0)
				draw_polyline(line, Color(1, 1, 1, 1.0 - k), 1.0)
	for s: Dictionary in sim.shots:
		var at := p(s.pos)
		if not seen.has_point(at):
			continue
		var dir := Vector2.from_angle(s.a)
		var c: Color = TINT[s.tint]
		match s.kind:
			"needle", "rebound":
				ViewArms.shot(self, s, at, dir)
			"blood":
				ViewDeep.shot(self, s, at, dir)
			"hornet":
				ViewForge.shot(self, s, at, dir)
			"bolt":
				draw_line(at - dir * 9.0, at - dir * 3.0, Color(c, 0.35), 1.0)
				draw_line(at - dir * 4.0, at + dir * 2.0, c, 3.0)
				draw_line(at - dir, at + dir * 3.0, Color.WHITE, 1.0)
			"lance":
				var r: float = s.r * S
				var side := dir.orthogonal() * r * 0.45
				draw_colored_polygon(PackedVector2Array([at + side, at - dir * r * 6.0, at - side]), Color(c, 0.32))
				draw_colored_polygon(PackedVector2Array([at + dir * r * 2.6, at + dir.orthogonal() * r * 0.8, at - dir * r * 2.0, at - dir.orthogonal() * r * 0.8]), c)
				draw_line(at - dir * r * 1.8, at + dir * r * 2.2, Color.WHITE, 1.0)
				if s.source == "starfall" or r >= 8.0:
					for k: float in [-1.0, 0.8]:
						draw_arc(at + dir * r * k, r * 1.1, s.a + PI / 2.0 - 0.9, s.a + PI / 2.0 + 0.9, 8, Color("ffd089"), 1.0)
						draw_arc(at + dir * r * k, r * 1.1, s.a - PI / 2.0 - 0.9, s.a - PI / 2.0 + 0.9, 8, Color("ffd089"), 1.0)
			"crescent":
				draw_arc(at, 10.0, clock * 14.0, clock * 14.0 + 3.4, 12, Color("e6f6fa"), 3.0)
				draw_arc(at, 7.0, clock * 14.0 + 0.4, clock * 14.0 + 3.0, 10, Color("5fd6e0"), 1.0)
			"star":
				draw_line(at - dir * 14.0, at, Color(1.0, 0.85, 0.5, 0.5), 3.0)
				_item("star", at)
			"chakram":
				if s.pos.distance_to(sim.pos) < 40.0:
					continue  # leaving or coming home: never drawn over the hero
				var r: float = s.r * S
				draw_arc(at, r, clock * 20.0, clock * 20.0 + 2.2, 10, Color("ffd089"), 3.0)
				draw_arc(at, r, clock * 20.0 + PI, clock * 20.0 + PI + 2.2, 10, Color("ffd089"), 3.0)
				draw_arc(at, r * 0.55, 0.0, TAU, 12, Color("c49a62"), 1.0)
	for s: Dictionary in sim.foe_shots:  # enemy fire: red rimmed, whatever its heart
		var at := p(s.pos)
		if seen.has_point(at):
			if s.has("page"):  # a leaf, turning as it goes
				draw_set_transform(_offset() + at, clock * 6.0 + s.pos.x * 0.01)
				draw_rect(Rect2(-7, -5, 14, 10), DANGER_EDGE)
				draw_rect(Rect2(-6, -4, 12, 8), Color("efe3c2"))
				for i in 3:
					draw_rect(Rect2(-4, -2.5 + i * 2.0, 8, 1), Color("5c4a30"))
				draw_set_transform(_offset())
				continue
			draw_texture_rect_region(_tex.shot, Rect2(at.round() - Vector2(6, 6), Vector2(12, 12)), Rect2(12 if s.chill else 0, 0, 12, 12))
	ViewWild.gale(self)


func _light(tex: String, at: Vector2, size: float, strength: float = 1.0) -> void:
	_glow.draw_texture_rect(_tex[tex], Rect2(at - Vector2(size, size) * 0.5, Vector2(size, size)), false, Color(1, 1, 1, strength))


func _draw_glows() -> void:
	var off := _offset()
	_glow.draw_set_transform(off)
	var seen := Rect2(-off, Screen.size).grow(60.0)
	for pr: Array in world.props:
		var at: Vector2 = (pr[1] as Rect2).get_center() * S
		if EMITTERS.has(pr[0]) and seen.has_point(at):
			_light(EMITTERS[pr[0]][0], at, EMITTERS[pr[0]][1] * 1.4, 0.55 + 0.08 * sin(clock * 2.0 + at.x))
	if sim == null or demo:
		return
	if sim.boss != null:
		_light({"matriarch": "glow_cyan", "tyrant": "glow_amber", "devourer": "glow_amber", "kraken": "glow_cyan",
			"stag": "glow_amber", "regent": "glow_amber", "conductor": "glow_cyan", "king": "glow_cyan", "horologe": "glow_amber"}.get(sim.boss_id, "glow_violet"), p(sim.boss.pos), 220.0, 0.55)
	if lighting == 1:
		return
	var budget: int = [16, 40, 70][particles]
	for pool: Dictionary in sim.pools:
		if budget > 0 and pool.kind == "fire" and seen.has_point(p(pool.pos)):
			_light("glow_amber", p(pool.pos), pool.r * 1.8, 0.6)
			budget -= 1
	for s: Dictionary in sim.shots:
		if budget > 0 and seen.has_point(p(s.pos)) and s.pos.distance_to(sim.pos) > 60.0:  # their light would bleach the hero
			_light("glow_amber" if s.tint == "amber" else "glow_cyan", p(s.pos), 24.0, 0.8)
			budget -= 1
	for s: Dictionary in sim.foe_shots:
		if budget > 0 and seen.has_point(p(s.pos)):
			_light("glow_amber", p(s.pos), 22.0, 0.7)
			budget -= 1
	ViewFinds.glows(self, seen)
	for f: Dictionary in sim.fx:
		if f.type == "nova":
			_light("glow_cyan" if f.tint != "void" else "glow_violet", p(f.pos), f.r, (1.0 - f.t / f.life) * 0.8)
