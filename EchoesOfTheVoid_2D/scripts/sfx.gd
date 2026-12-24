class_name Sfx
extends Node
## Sound effects (one voice per name, at most one start every 60 ms so a crowd never turns to noise) and music.

const NAMES := ["arc", "shard", "drone", "lance", "nova", "hit", "die", "frag", "heal", "ouch", "shield", "level", "pick", "charge", "spit",
	"lunge", "slam", "roar", "victory", "defeat", "boss_down", "move", "confirm", "back", "deny", "zap", "beam", "dash", "ultimate", "power", "chest", "portal", "achieve",
	"block", "bash", "glyph", "raise", "star", "bounce", "needle", "rush", "phase", "pulse", "stasis", "bastion", "storm", "phalanx", "cuts", "converge", "reclaim",
	"fire", "burst", "omen", "sweep", "summon", "phase_up", "evolve", "rise", "buy", "event", "trial", "spring", "cross", "journey",
	"bell", "beat", "clank", "tick",
	"crack", "mortar", "frost", "thread", "flame", "build", "gong", "buzz", "quake", "mirror", "rail", "vine", "dice", "orb", "scythe",
	"carousel", "rockfall", "queen", "broadside", "garden", "borrowed", "faces", "totality",
	"note0", "note1", "note2", "note3", "gate", "tear", "cage", "map", "crest"]
const QUIET := {"nova": -9.0, "hit": -10.0, "die": -7.0, "frag": -10.0, "shard": -12.0, "drone": -14.0, "arc": -7.0, "move": -8.0,
	"block": -9.0, "bash": -9.0, "glyph": -9.0, "raise": -12.0, "star": -11.0, "bounce": -15.0, "needle": -14.0, "fire": -13.0, "burst": -8.0,
	"bell": -9.0, "beat": -10.0, "clank": -16.0, "tick": -14.0,
	"crack": -10.0, "mortar": -8.0, "frost": -11.0, "thread": -12.0, "flame": -17.0, "build": -10.0, "gong": -8.0, "buzz": -15.0, "quake": -8.0, "mirror": -14.0,
	"rail": -6.0, "vine": -12.0, "dice": -9.0, "orb": -10.0, "scythe": -12.0}

var played := {}  # name -> times started, for the tests
var _players := {}
var _last := {}
var _music: AudioStreamPlayer
var _track := ""


func _ready() -> void:
	for bus in ["Music", "Effects"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for n: String in NAMES:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://assets/audio/%s.wav" % n)
		p.bus = "Effects"
		p.volume_db = QUIET.get(n, -3.0)
		p.max_polyphony = 3
		add_child(p)
		_players[n] = p
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	_music.volume_db = -6.0
	add_child(_music)


func set_levels(music: int, effects: int) -> void:
	for pair: Array in [["Music", music], ["Effects", effects]]:
		var i := AudioServer.get_bus_index(pair[0])
		AudioServer.set_bus_mute(i, pair[1] <= 0)
		AudioServer.set_bus_volume_db(i, linear_to_db(maxf(pair[1], 1) / 10.0))


func play(n: String) -> void:
	var now := Time.get_ticks_msec()
	if not _players.has(n) or now - _last.get(n, -1000) < 60:
		return
	_last[n] = now
	played[n] = played.get(n, 0) + 1
	_players[n].play()


func music(track: String) -> void:
	if track == _track:
		return
	_track = track
	_music.stream = looped(track)
	_music.play()


static func looped(track: String) -> AudioStreamWAV:
	var stream := load("res://assets/audio/%s.wav" % track).duplicate() as AudioStreamWAV
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = int(stream.get_length() * stream.mix_rate)  # in samples: the imported data is compressed, so its size says nothing
	return stream
