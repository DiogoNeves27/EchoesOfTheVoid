class_name Data
extends RefCounted
## Every number and every piece of content.
## Distances are in game units; the view draws them at half size.

const TUNE := {
	"worst_blow": 0.27, "tyrant_health": 6.0,
	"player_speed": 215.0, "iframes": 0.9, "pickup_radius": 100.0,
	"ward": [0.0, 16.0, 12.0, 9.0, 7.5, 6.0], "heartstone_regen": 0.4, "warden_mend": 1.2, "guardian_health": 25.0,
	"enemy_cap": 200, "threat": 0.9, "threat_curve": 0.48, "threat_late": 0.45, "boss_late": 0.36, "mastery": 0.08, "mend": 0.4, "crossing_mend": 0.2, "camp_mend": 0.07, "bed_mend": 0.25,
	"enemy_damage": 1.95, "damage_first": 0.72, "damage_climb": 0.1, "warn_scale": 1.0, "heal_chance": 0.005, "xp_base": 4, "xp_step": 6, "xp_curve": 0.34,
}

## The families of foes. Brood gives each world its own creature of every family, built on these numbers.
static var FOES := Far.with({
	"crawler": {"name": "Weavers", "ai": "weave", "r": 13.0, "hp": 18.0, "speed": 78.0, "dmg": 7.0, "xp": 1, "desc": "Skitters in a weave."},
	"enforcer": {"name": "Brawlers", "ai": "chase", "r": 13.0, "hp": 20.0, "speed": 76.0, "dmg": 8.0, "xp": 1, "desc": "Comes straight at you."},
	"caster": {"name": "Casters", "ai": "caster", "r": 14.0, "hp": 30.0, "speed": 55.0, "dmg": 6.0, "xp": 2, "shots": 1, "desc": "Keeps its distance and throws slow orbs."},
	"wisp": {"name": "Chillers", "ai": "wisp", "r": 13.0, "hp": 34.0, "speed": 62.0, "dmg": 6.0, "xp": 2, "shots": 3, "desc": "Fires a fan of cold bolts that slow you."},
	"gunner": {"name": "Gunners", "ai": "gunner", "r": 14.0, "hp": 44.0, "speed": 56.0, "dmg": 7.0, "xp": 3, "shots": 3, "desc": "Holds its range and fires in bursts."},
	"spitter": {"name": "Spitters", "ai": "spitter", "r": 15.0, "hp": 46.0, "speed": 58.0, "dmg": 6.0, "xp": 3, "desc": "Lobs bile that stays on the ground."},
	"blinker": {"name": "Blinkers", "ai": "blinker", "r": 14.0, "hp": 55.0, "speed": 68.0, "dmg": 11.0, "xp": 3, "desc": "Steps through space, then fires."},
	"stalker": {"name": "Stalkers", "ai": "stalker", "r": 15.0, "hp": 48.0, "speed": 100.0, "dmg": 12.0, "xp": 2, "desc": "Shows its path, then lunges."},
	"diver": {"name": "Divers", "ai": "diver", "r": 14.0, "hp": 46.0, "speed": 118.0, "dmg": 12.0, "xp": 3, "desc": "Circles, then dives through you."},
	"leaper": {"name": "Leapers", "ai": "leaper", "r": 15.0, "hp": 56.0, "speed": 70.0, "dmg": 12.0, "xp": 3, "desc": "Marks a spot, then lands on it."},
	"hound": {"name": "Hounds", "ai": "hound", "r": 15.0, "hp": 60.0, "speed": 118.0, "dmg": 11.0, "xp": 3, "desc": "Leaves burning ground where it runs."},
	"cinder": {"name": "Bursters", "ai": "cinder", "r": 13.0, "hp": 26.0, "speed": 112.0, "dmg": 8.0, "xp": 2, "desc": "Runs at you and bursts. The blast burns its own kind."},
	"splitter": {"name": "Shells", "ai": "chase", "r": 19.0, "hp": 70.0, "speed": 52.0, "dmg": 10.0, "xp": 3, "split": true, "desc": "Cracks into three when broken."},
	"shardling": {"name": "Splinters", "ai": "chase", "r": 9.0, "hp": 10.0, "speed": 112.0, "dmg": 5.0, "xp": 1, "desc": "Born from a broken shell."},
	"sentinel": {"name": "Crushers", "ai": "sentinel", "r": 24.0, "hp": 160.0, "speed": 38.0, "dmg": 14.0, "xp": 6, "heavy": true, "desc": "Slams the ground around itself."},
	"mauler": {"name": "Shieldbearers", "ai": "mauler", "r": 23.0, "hp": 190.0, "speed": 46.0, "dmg": 15.0, "xp": 7, "heavy": true, "desc": "Its shield turns blows from the front. Get behind it."},
	"turret": {"name": "Emplacements", "ai": "turret", "r": 18.0, "hp": 120.0, "speed": 0.0, "dmg": 8.0, "xp": 5, "heavy": true, "desc": "Rooted. Draws a line, then burns along it."},
	"pod": {"name": "Nests", "ai": "pod", "r": 20.0, "hp": 150.0, "speed": 0.0, "dmg": 8.0, "xp": 6, "heavy": true, "desc": "Rooted. Hatches more until you break it."},
	"warder": {"name": "Warders", "ai": "warder", "r": 18.0, "hp": 130.0, "speed": 56.0, "dmg": 9.0, "xp": 6, "heavy": true, "desc": "Foes inside its field take half damage."},
	"urn": {"name": "Relic Urn", "ai": "none", "r": 14.0, "hp": 24.0, "speed": 0.0, "dmg": 0.0, "xp": 0, "desc": "Break it for a gift."},
}, Far.FOES)
## Creatures of earlier versions and the family each belongs to now, so old records keep counting.
const OLD_FOES := {"skitter": "crawler", "scrap": "crawler", "grub": "crawler", "mote": "crawler", "scarab": "crawler", "pincer": "crawler", "burrower": "leaper", "eel": "diver"}

## The eight worlds, in the order a journey takes them. run: seconds until the boss wakes. horde: health, speed and damage of the common foe; the rest is up to Brood. air: colour, drift and streak of what hangs in it.
## hunters: how many of the ranged and striking foes come for every ten of the common one, where that is not the usual 1.7.
## fall: what the sky throws down: how many at a time, how wide, how often.
static var STAGES := Far.then([
	{"id": "ruins", "name": "Drowned Temple", "blurb": "A sanctum with eight gates. Fight among the pillars, or by the long pools.", "color": Color("9be7f2"),
		"run": 180.0, "dmg": 0.74, "spawn": [1.0, 5.6], "music": "music_run", "boss": "sovereign",
		"air": [Color("d8c890"), Vector2(7, 0), 0.0],
		"horde": [16.0, 72.0, 7.0]},
	{"id": "rime", "name": "Rime Expanse", "blurb": "A frozen world. The lake carries you; icicles fall on anyone.", "color": Color("bfe6ff"),
		"run": 180.0, "dmg": 0.84, "spawn": [1.5, 7.0], "music": "music_rime", "boss": "matriarch",
		"air": [Color("d9f2ff"), Vector2(16, 26), 0.0], "fall": {"n": 3, "r": 46.0, "every": 2.6, "dmg": 11.0},
		"horde": [15.0, 86.0, 7.0]},
	{"id": "dunes", "name": "Sunscar Waste", "blurb": "A desert world. Keep off the turning sand; it swallows whatever stops.", "color": Color("f0c078"),
		"run": 180.0, "dmg": 0.96, "spawn": [1.7, 7.8], "music": "music_dunes", "boss": "devourer",
		"air": [Color("e8c088"), Vector2(150, 12), 7.0],
		"horde": [17.0, 80.0, 7.0]},
	{"id": "city", "name": "Vanta City", "blurb": "Night streets under the towers. The traffic lanes do not stop for you.", "color": Color("8ab4ff"),
		"run": 190.0, "dmg": 1.14, "spawn": [2.3, 10.6], "music": "music_city", "boss": "magistrate",
		"air": [Color("8ab8e8"), Vector2(-24, 210), 5.0],
		"horde": [22.0, 98.0, 8.0], "hunters": 3.0},
	{"id": "bloom", "name": "Verdant Deep", "blurb": "A jungle world. Cross the river at the fords; hold your breath near spores.", "color": Color("b8e58a"),
		"run": 190.0, "dmg": 1.24, "spawn": [2.2, 10.0], "music": "music_bloom", "boss": "mother",
		"air": [Color("c8f070"), Vector2(7, 4), 0.0],
		"horde": [21.0, 68.0, 8.0]},
	{"id": "ember", "name": "Ember Refinery", "blurb": "Steel decks over rivers of lava, live vents and belts that never stop.", "color": Color("ffb070"),
		"run": 200.0, "dmg": 1.36, "spawn": [2.4, 10.6], "music": "music_ember", "boss": "tyrant",
		"air": [Color("ff8c34"), Vector2(8, -18), 0.0],
		"horde": [18.0, 82.0, 7.0]},
	{"id": "tide", "name": "Pelagia Station", "blurb": "Platforms over a storm sea. Narrow bridges, and lightning on all of them.", "color": Color("7fe0e8"),
		"run": 200.0, "dmg": 1.5, "spawn": [2.6, 11.6], "music": "music_tide", "boss": "kraken",
		"air": [Color("a8d8f0"), Vector2(-90, 330), 9.0], "fall": {"n": 2, "r": 60.0, "every": 3.4, "dmg": 13.0},
		"horde": [23.0, 72.0, 8.0]},
	{"id": "rift", "name": "Umbra Station", "blurb": "A base cut into an asteroid. Wells pull; gates carry you across the void.", "color": Color("d6b0ff"),
		"run": 210.0, "dmg": 1.66, "spawn": [2.8, 12.6], "music": "music_rift", "boss": "unmade",
		"air": [Color("bfa6ff"), Vector2(7, 0), 0.0],
		"horde": [22.0, 90.0, 8.0]},
], Far.STAGES)

## Each boss: three phases of attacks, taken in turn.
static var BOSSES := Far.with({
	"sovereign": {"name": "The Hollow Sovereign", "hp": 8500.0, "r": 48.0, "speed": 34.0, "more": ["cage", "fans", "trail"],
		"phases": {1: ["tears", "tears", "collapse"], 2: ["ring", "collapse3", "tears"], 3: ["spiral", "tears", "ring", "collapse3", "brood"]},
		"lines": [["The crown breaks open", "Slip through the gap in each ring"], ["The Sovereign unravels", "Keep moving"]]},
	"matriarch": {"name": "The Rime Matriarch", "hp": 22000.0, "r": 46.0, "speed": 52.0, "more": ["rakes", "petals", "cage"],
		"phases": {1: ["icicles", "flurry", "glide"], 2: ["closing", "flurry", "shardwall", "glide"], 3: ["closing", "icicles", "glide", "shardwall", "flurry"]},
		"lines": [["The lake cracks", "Find the gap as the ring closes"], ["Whiteout", "Dash through what you cannot outrun"]]},
	"tyrant": {"name": "The Furnace Tyrant", "hp": 115000.0, "r": 52.0, "speed": 30.0, "more": ["rakes", "trail", "bloom"],
		"phases": {1: ["quake", "eruption", "charge"], 2: ["sweep", "quake", "brood", "eruption"], 3: ["sweep", "eruption", "quake", "charge", "sweep"]},
		"lines": [["The furnace opens", "Stay ahead of the burning arm"], ["Meltdown", "Dash through the shockwaves"]]},
	"mother": {"name": "The Bloom Mother", "hp": 85000.0, "r": 54.0, "speed": 18.0, "more": ["petals", "trail", "guard"],
		"phases": {1: ["roots", "seeds", "spores"], 2: ["maw", "roots", "seeds", "spores"], 3: ["spiral", "maw", "roots", "spores", "seeds"]},
		"lines": [["She unfurls", "Do not let her draw you in"], ["Full bloom", "Keep to clean ground"]]},
	"unmade": {"name": "The Unmade", "hp": 180000.0, "r": 46.0, "speed": 46.0, "more": ["cage", "fans", "petals", "bloom"],
		"phases": {1: ["sectors", "mirror", "collapse3"], 2: ["cross", "sectors", "mirror", "closing"], 3: ["cross", "mirror", "sectors", "closing", "collapse3", "spiral"]},
		"lines": [["It remembers you", "Your own light, turned back"], ["Nothing holds", "Read the floor, then move"]]},
	"devourer": {"name": "The Dune Devourer", "hp": 42000.0, "r": 50.0, "speed": 40.0, "more": ["trail", "rakes", "guard"],
		"phases": {1: ["burrow", "quake", "brood"], 2: ["burrow", "closing", "maw", "quake"], 3: ["burrow", "burrow", "quake", "maw", "closing", "brood"]},
		"lines": [["The dunes give way", "When it dives, leave the spot you stand on"], ["All mouth", "Do not stop moving"]]},
	"magistrate": {"name": "The Black Magistrate", "hp": 72000.0, "r": 46.0, "speed": 40.0, "more": ["fans", "cage", "guard"],
		"phases": {1: ["barrage", "flurry", "charge"], 2: ["cross", "barrage", "brood", "flurry"], 3: ["cross", "charge", "barrage", "spiral", "flurry", "brood"]},
		"lines": [["Sentence is passed", "Step out of the line of fire"], ["No appeal", "Stay between the turning blades"]]},
	"kraken": {"name": "The Storm Beneath", "hp": 140000.0, "r": 52.0, "speed": 44.0, "more": ["petals", "rakes", "bloom"],
		"phases": {1: ["lash", "collapse3", "shardwall"], 2: ["lash", "closing", "brood", "flurry"], 3: ["lash", "sweep", "closing", "lash", "collapse3", "brood"]},
		"lines": [["The sea stands up", "Each arm falls where you are heading"], ["The deck breaks", "Dash across an arm before it lands"]]},
}, Far.BOSSES)

static var ELITES := Far.with({
	"swift": {"name": "Swift", "color": Color("9be7f2")}, "armored": {"name": "Armored", "color": Color("c6d2dc")},
	"volatile": {"name": "Volatile", "color": Color("ff8a4c")}, "rallying": {"name": "Rallying", "color": Color("c58ae8")},
}, More.ELITES)

const POWERS := {
	"magnet": {"name": "Magnet", "line": "Every fragment comes to you"}, "bomb": {"name": "Starburst", "line": "Everything in sight is struck"},
	"freeze": {"name": "Stillness", "line": "The horde is frozen"}, "overdrive": {"name": "Overdrive", "line": "Weapons work twice as fast"},
	"heal": {"name": "Mending", "line": "+30 health"},
}

## Each hero: a starting weapon, a dash, a trait that is always on and an ultimate. Their damage grows with level (SimCore.might).
static var CHARACTERS := Far.with({
	"wanderer": {"name": "The Wanderer", "title": "Duellist", "weapon": "arc", "signature": ["arc", "glaive"], "hp": 115.0, "speed": 1.0, "cd": 0.0, "crit": 0.0, "ult": "pulse",
		"dashes": 1, "dash_cd": 2.4, "color": Color("5fd6e0"), "blurb": "Dash through the horde. Every cut makes the next come sooner.",
		"dash_name": "Cutting Step", "dash_line": "Cuts every foe you pass through",
		"trait_name": "Flow", "trait_line": "Each cut speeds your weapons, up to 40%",
		"ult_name": "Void Pulse", "ult_line": "A great blast that clears all shots"},
	"aster": {"name": "Aster", "title": "Star scholar", "weapon": "shards", "signature": ["shards", "constellation"], "hp": 90.0, "speed": 1.0, "cd": 0.08, "crit": 0.0, "ult": "stasis",
		"dashes": 1, "dash_cd": 2.6, "color": Color("ffd98a"), "blurb": "Blink away and let the fragments fight for you.",
		"dash_name": "Blink", "dash_line": "Leaves a rift that slows foes, then bursts",
		"trait_name": "Star Chart", "trait_line": "Every 14 fragments release six seeking stars",
		"ult_name": "Stasis", "ult_line": "Freezes the horde, then shatters it"},
	"brann": {"name": "Brann", "title": "Foundry sapper", "weapon": "mines", "signature": ["mines", "minefield"], "hp": 135.0, "speed": 0.92, "cd": 0.0, "crit": 0.0, "ult": "bastion",
		"dashes": 1, "dash_cd": 2.8, "color": Color("ff9a4c"), "blurb": "Walk into the crowd. The plating holds, and hits back.",
		"dash_name": "Ram", "dash_line": "Shoves foes aside and drops a heavy mine",
		"trait_name": "Plating", "trait_line": "Soaks up damage, blasts when it breaks, then mends",
		"ult_name": "Bastion", "ult_line": "Nothing harms you while the ground shakes"},
	"nyx": {"name": "Nyx", "title": "Storm runner", "weapon": "chain", "signature": ["chain", "tempest"], "hp": 80.0, "speed": 1.1, "cd": 0.0, "crit": 0.12, "ult": "storm",
		"dashes": 2, "dash_cd": 2.0, "color": Color("6ef0b4"), "blurb": "Never stand still. Running builds the storm.",
		"dash_name": "Slipstream", "dash_line": "Two charges, one after the other",
		"trait_name": "Static", "trait_line": "Moving builds charge that leaps out as lightning",
		"ult_name": "Stormfront", "ult_line": "A storm runs with you and strikes all around"},
	"cassia": {"name": "Cassia", "title": "Vanguard", "weapon": "rampart", "signature": ["rampart", "citadel"], "hp": 125.0, "speed": 0.95, "cd": 0.0, "crit": 0.0, "ult": "phalanx",
		"dashes": 1, "dash_cd": 2.9, "color": Color("8fb4ff"), "blurb": "Let them shoot. Everything you stop comes back at them.",
		"dash_name": "Shield Rush", "dash_line": "Stops shots in the way and throws foes back",
		"trait_name": "Resolve", "trait_line": "Shots stopped and blows taken build a great counterblow",
		"ult_name": "Phalanx", "ult_line": "Eight shields turn every shot around",
		"unlock": "boss3", "unlock_line": "Defeat three different bosses"},
	"sable": {"name": "Sable", "title": "Wraith", "weapon": "wake", "signature": ["wake", "comet"], "hp": 75.0, "speed": 1.07, "cd": 0.0, "crit": 0.05, "ult": "cuts",
		"dashes": 1, "dash_cd": 2.0, "color": Color("ff94c4"), "blurb": "Stay unhurt and unseen, then strike where it counts.",
		"dash_name": "Phase", "dash_line": "Marks every foe you pass. The marks strike a moment later",
		"trait_name": "Veil", "trait_line": "Unhurt for 7 seconds, every hit is critical for a while",
		"ult_name": "Thousand Cuts", "ult_line": "Cuts down the toughest foes in sight, one by one",
		"unlock": "untouched", "unlock_line": "Go two minutes without losing health"},
	"orin": {"name": "Orin", "title": "Arcanist", "weapon": "glyph", "signature": ["glyph", "seal"], "hp": 90.0, "speed": 0.98, "cd": 0.0, "crit": 0.0, "ult": "converge",
		"dashes": 1, "dash_cd": 2.4, "color": Color("c8a0ff"), "blurb": "Keep them at arm's length. Distance is your strength.",
		"dash_name": "Displace", "dash_line": "A burst throws nearby foes back and slows them",
		"trait_name": "Attunement", "trait_line": "Up to +35% damage while no foe is close",
		"ult_name": "Convergence", "ult_line": "Drags the horde into one point, then bursts",
		"unlock": "evolve3", "unlock_line": "Hold three evolved weapons at once"},
	"maren": {"name": "Maren", "title": "Reclaimer", "weapon": "legion", "signature": ["legion", "host"], "hp": 100.0, "speed": 1.0, "cd": 0.0, "crit": 0.0, "ult": "reclaim",
		"dashes": 1, "dash_cd": 2.6, "color": Color("8ce0a0"), "blurb": "Slow to start. Everything that falls makes you stronger.",
		"dash_name": "Scavenge", "dash_line": "Pulls in what lies about and leaves a scrap drone",
		"trait_name": "Salvage", "trait_line": "Every 16 falls leave a pack of health or experience",
		"ult_name": "Reclamation", "ult_line": "Weak foes fall at once. You heal, and six rise for you",
		"unlock": "depth5", "unlock_line": "Reach the Verdant Deep"},
}, More.CHARACTERS)

const HERO := {
	"cut": 46.0, "cut_refund": 0.22, "flow_max": 10, "flow_each": 0.04, "flow_time": 4.0,
	"blink": 175.0, "rift_r": 78.0, "rift_life": 1.1, "rift": 42.0, "chart": 14, "chart_star": 26.0, "shatter": 130.0,
	"ram": 26.0, "ram_mine": 60.0, "plate": 20.0, "plate_level": 1.0, "plate_rest": 9.0, "plate_blast": 60.0, "quake": 46.0,
	"static_run": 430.0, "static": 34.0, "storm": 7.0, "storm_hit": 58.0,
	"rush": 30.0, "counter": 95.0, "resolve_shot": 0.07, "resolve_hit": 0.34, "phalanx": 26.0, "phalanx_soak": 0.4,
	"mark": 62.0, "veil_time": 7.0, "veil_lasts": 2.6, "cuts": 88.0,
	"attune": 0.35, "displace": 30.0, "converge": 26.0, "converge_end": 170.0,
	"salvage": 16, "scrap": 14.0, "reclaim": 90.0,
}

static var ACHIEVEMENTS := Far.with({
	"first": {"name": "First Light", "desc": "Finish a journey, whatever its end", "relics": 20},
	"slayer": {"name": "Thinning the Herd", "desc": "Fell 1500 foes in all", "relics": 60},
	"boss1": {"name": "Crownbreaker", "desc": "Defeat any boss", "relics": 80},
	"boss2": {"name": "Twice Crowned", "desc": "Defeat two different bosses", "relics": 100},
	"boss3": {"name": "Deep Walker", "desc": "Defeat three different bosses", "relics": 150},
	"boss5": {"name": "Silence", "desc": "Defeat five different bosses", "relics": 400},
	"boss8": {"name": "Eight Crowns", "desc": "Defeat eight different bosses", "relics": 500},
	"evolve": {"name": "Metamorphosis", "desc": "Evolve a weapon", "relics": 40},
	"evolve3": {"name": "Arsenal", "desc": "Hold three evolved weapons", "relics": 120},
	"elite": {"name": "Giant Killer", "desc": "Fell 10 elites in all", "relics": 60},
	"shrine": {"name": "Devout", "desc": "Claim a shrine", "relics": 30},
	"level30": {"name": "Ascendant", "desc": "Reach level 30", "relics": 60},
	"untouched": {"name": "Untouched", "desc": "Go two minutes without losing health", "relics": 80},
	"nightmare": {"name": "Sleepless", "desc": "Fell 20 different minibosses", "relics": 250},
	"roster": {"name": "Company", "desc": "Defeat a boss with two different heroes", "relics": 100},
	"depth5": {"name": "Halfway Down", "desc": "Reach the Verdant Deep in one journey", "relics": 120},
	"journey": {"name": "The Whole Way", "desc": "Break all eight tyrants in one journey", "relics": 500},
	"journey3": {"name": "No Dawn", "desc": "Fell 52 different minibosses", "relics": 1000},
	"crew": {"name": "Every Hand", "desc": "Defeat a boss with eight different heroes", "relics": 400},
	"heroes8": {"name": "Full Table", "desc": "Bring four late heroes to your side", "relics": 200},
	"reaper": {"name": "Quiet Fields", "desc": "Fell 20000 foes in all", "relics": 200},
	"weapons16": {"name": "Armourer", "desc": "Carry 16 different weapons", "relics": 250},
	"evolve8": {"name": "Perfect Forms", "desc": "Evolve eight different weapons", "relics": 250},
	"bond": {"name": "Well Matched", "desc": "Join two weapons in a bond", "relics": 40},
	"artifact": {"name": "Keepsake", "desc": "Take an artifact", "relics": 40},
	"artifact12": {"name": "Collector", "desc": "Hold 12 different artifacts", "relics": 300},
	"trial": {"name": "Proven", "desc": "Win a trial", "relics": 60},
	"hunt": {"name": "Paid in Full", "desc": "Claim a bounty", "relics": 60},
	"titan": {"name": "Rude Awakening", "desc": "Fell a sleeping giant", "relics": 100},
	"star": {"name": "Before It Cools", "desc": "Reach a fallen star", "relics": 40},
	"trade": {"name": "Fair Trade", "desc": "Buy something from the merchant", "relics": 30},
	"close": {"name": "By a Thread", "desc": "Defeat a boss with a tenth of your health left", "relics": 100},
	"swift": {"name": "Short Audience", "desc": "Defeat a boss within 20 seconds", "relics": 100},
	"lord": {"name": "Regicide in Small", "desc": "Fell a miniboss", "relics": 60},
	"stray": {"name": "Far from Home", "desc": "Meet a stray from another planet", "relics": 60},
	"detour": {"name": "The Long Way Round", "desc": "Clear a level off the main road", "relics": 40},
	"levels25": {"name": "Surveyor", "desc": "Clear 25 different levels", "relics": 150},
	"thorough": {"name": "No Stone Unturned", "desc": "Clear every level of one planet", "relics": 120},
	"mapped": {"name": "Cartographer", "desc": "Set foot on eight planets", "relics": 250},
	"marks60": {"name": "Well Marked", "desc": "Earn 60 level marks", "relics": 400},
}, More.ACHIEVEMENTS)

static var WEAPONS := Far.with({
	"chain": {"name": "Storm Coil", "max": 8, "levels": ["Lightning leaps between three foes", "Leaps further", "Harder strikes", "Fires more often", "Leaps through eight foes", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"mines": {"name": "Void Mines", "max": 8, "levels": ["Drops a mine where you walk", "A wider blast", "Lays them faster", "Harder blast", "Two mines at once", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"chakram": {"name": "Twin Chakram", "max": 8, "levels": ["A blade that flies out and returns", "Harder edge", "Two blades", "Flies further", "Three great blades", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"meteor": {"name": "Starcall", "max": 8, "levels": ["Calls a star down on a foe", "Two stars", "A wider crater", "Three stars", "Craters that burn", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"beam": {"name": "Sunlance", "max": 8, "levels": ["A ray that burns along a line", "Burns longer", "A broader ray", "A second ray behind", "A searing ray", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"tempest": {"name": "Tempest", "max": 1, "evolved": true, "levels": ["Storms of lightning strike across the screen"]},
	"minefield": {"name": "Minefield", "max": 1, "evolved": true, "levels": ["Rings of heavy mines that never stop"]},
	"eclipse": {"name": "Eclipse Wheel", "max": 1, "evolved": true, "levels": ["Six great blades wheeling out and back"]},
	"cataclysm": {"name": "Cataclysm", "max": 1, "evolved": true, "levels": ["A rain of burning stars"]},
	"lattice": {"name": "Solar Lattice", "max": 1, "evolved": true, "levels": ["Four rays turning around you"]},
	"arc": {"name": "Arc Blade", "max": 8, "levels": ["Sweeps energy at the nearest foe", "A second wave layer, harder", "A third layer, also sweeps behind", "Longer, wider sweeps", "Five layers, faster and much harder", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"shards": {"name": "Void Shards", "max": 8, "levels": ["A crystal circles you and fires bolts", "A second crystal", "A third crystal, wider orbit", "Harder hits, faster fire", "A fourth crystal, spinning fast", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"nova": {"name": "Pulse Nova", "max": 8, "levels": ["Bursts with energy around you", "A wider burst", "Harder, more often", "Leaves a field that keeps burning", "Huge twin-ringed burst", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"drone": {"name": "Sentinel Drone", "max": 8, "levels": ["A companion machine that shoots", "Fires faster", "Twin emitters", "Bolts pierce and hit harder", "Crowned drone whose bolts slow", "Strikes 20% harder", "Strikes 15% harder still", "Strikes 30% harder still"]},
	"lance": {"name": "Rift Lance", "max": 8, "levels": ["Hurls a piercing lance", "A heavier lance", "Fires more often", "Two lances", "Great lances that split space", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"glaive": {"name": "Eclipse Glaive", "max": 1, "evolved": true, "levels": ["A full ring of light that throws turning crescents"]},
	"constellation": {"name": "Shard Constellation", "max": 1, "evolved": true, "levels": ["Eight crystals in a turning constellation, firing without rest"]},
	"singularity": {"name": "Singularity Nova", "max": 1, "evolved": true, "levels": ["A dark star drags foes together, then bursts"]},
	"warden": {"name": "Warden Drones", "max": 1, "evolved": true, "levels": ["Two great drones that pierce, slow and mend you"]},
	"rampart": {"name": "Rampart", "max": 8, "levels": ["A shield of light that turns to danger, stops shots and bashes", "A harder bash", "Stopped shots fly back", "A much wider shield", "Bashes faster and throws back two", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"wake": {"name": "Razor Wake", "max": 8, "levels": ["Walking leaves blades of light behind you", "The blades last longer", "Sharper blades", "Two rows of blades", "The blades cut more often", "Strikes 20% harder", "Strikes 15% harder still", "Strikes 30% harder still"]},
	"glyph": {"name": "Binding Glyph", "max": 8, "levels": ["Draws a sign under the thickest crowd: it slows, then bursts", "A wider sign", "Bursts harder for every foe caught", "Two signs", "Signs drag foes in", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"legion": {"name": "Legion", "max": 8, "levels": ["Some of the fallen rise and fight for you", "A fourth servant, stronger", "Six servants, and they last longer", "Seven, and they hit harder", "Ten servants", "Strikes 20% harder", "Strikes 15% harder still", "Strikes 30% harder still"]},
	"rebound": {"name": "Rebound Star", "max": 8, "levels": ["A star that rebounds from walls and screen edges, harder each time", "A heavier star", "Two stars that fly longer", "Larger stars", "Three stars", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"blight": {"name": "Blight Needles", "max": 8, "levels": ["Needles that poison. Doses add up", "A third needle, stronger poison", "Poison passes on when its victim falls", "Four needles", "Six needles, deadly poison", "Strikes 20% harder", "Works 15% faster", "Strikes 30% harder still"]},
	"citadel": {"name": "Citadel", "max": 1, "evolved": true, "levels": ["Four walls of light turn around you and throw back every shot threefold"]},
	"comet": {"name": "Comet Trail", "max": 1, "evolved": true, "levels": ["Your wake burns in two rows and bursts as it fades"]},
	"seal": {"name": "Grand Seal", "max": 1, "evolved": true, "levels": ["A great seal drags the crowd in and bursts three times"]},
	"host": {"name": "Host of Echoes", "max": 1, "evolved": true, "levels": ["Fourteen servants that burst when their time is up"]},
	"pinwheel": {"name": "Pinwheel", "max": 1, "evolved": true, "levels": ["Three great stars that throw off seeking sparks at every rebound"]},
	"plague": {"name": "Plague Bloom", "max": 1, "evolved": true, "levels": ["Whatever falls poisoned infects everything near it"]},
	"starfall": {"name": "Starfall Lance", "max": 1, "evolved": true, "levels": ["Three star lances, then one more behind you"]},
}, Far.with(More.WEAPONS, Deep.WEAPONS))

static var PASSIVES := Far.with({
	"bulwark": {"name": "Aegis Ward", "tree": "guardian", "max": 5, "levels": ["A shield that absorbs one hit", "The shield returns sooner", "The shield returns much sooner", "Sooner still", "As good as always up"]},
	"vitality": {"name": "Old Heartstone", "tree": "guardian", "max": 5, "levels": ["+15 health, slow mending", "+15 health, more mending", "+15 health, more mending", "+15 health, more mending", "+15 health, more mending"]},
	"focus": {"name": "Keen Sight", "tree": "seeker", "max": 5, "levels": ["+12% damage", "+12% damage", "+12% damage", "+12% damage", "+12% damage"]},
	"stride": {"name": "Far Step", "tree": "seeker", "max": 5, "levels": ["+8% movement speed", "+8% movement speed", "+8% movement speed", "+5% movement speed", "+5% movement speed"]},
	"tempo": {"name": "Still Mind", "tree": "seeker", "max": 5, "levels": ["Weapons work 8% faster", "Weapons work 8% faster", "Weapons work 8% faster", "Weapons work 5% faster", "Weapons work 5% faster"]},
	"surge": {"name": "Void Surge", "tree": "voidborn", "max": 5, "levels": ["+12% blast and sweep size", "+12% blast and sweep size", "+12% blast and sweep size", "+8% blast and sweep size", "+8% blast and sweep size"]},
	"prism": {"name": "Lucky Prism", "tree": "seeker", "max": 5, "levels": ["+8% chance to strike twice as hard", "+8% more", "+8% more", "+6% more", "+6% more"]},
	"ember": {"name": "Ember Core", "tree": "voidborn", "max": 5, "levels": ["Critical strikes hit harder, +4% chance", "Harder still", "Harder still", "Harder still", "Harder still"]},
	"echo": {"name": "Long Echo", "tree": "guardian", "max": 5, "levels": ["Fields, mines and powers last 20% longer", "20% longer again", "20% longer again", "20% longer again", "20% longer again"]},
	"riposte": {"name": "Riposte", "tree": "guardian", "max": 5, "levels": ["When a hit lands or is absorbed, you strike back all round", "A stronger blow that also clears shots", "A far stronger blow", "It strikes harder and wider", "Harder and wider again"]},
	"harvest": {"name": "Grim Harvest", "tree": "guardian", "max": 5, "levels": ["Every 40 falls mend 3 health", "Every 30 falls", "Every 22 falls", "Every 18 falls", "Every 14 falls"]},
	"momentum": {"name": "Momentum", "tree": "seeker", "max": 5, "levels": ["Up to +12% damage while you keep moving", "Up to +20%", "Up to +28%", "Up to +36%", "Up to +45%"]},
	"piercing": {"name": "Long Flight", "tree": "seeker", "max": 5, "levels": ["Shots pass through one more foe and fly farther", "Two more foes, farther still", "Three more foes, farther still", "Four more foes, farther still", "Five more foes, farther still"]},
	"overload": {"name": "Overload", "tree": "voidborn", "max": 5, "levels": ["8% chance that a weapon strikes twice", "14% chance", "20% chance", "25% chance", "30% chance"]},
	"cruelty": {"name": "Cruelty", "tree": "voidborn", "max": 5, "levels": ["+15% damage to slowed, poisoned or frozen foes", "+28% to them", "+40% to them", "+52% to them", "+65% to them"]},
	"hunger": {"name": "Rift Pull", "tree": "voidborn", "max": 5, "levels": ["Fragments fly from farther, +5% damage", "Farther still, +5% damage", "Farther still, +5% damage", "Farther still, +5% damage", "Farther still, +5% damage"]},
}, Far.with(More.PASSIVES, Deep.PASSIVES))

const PATH := [3, 7, 12]  # levels of a path that bring its three bonuses

const TREES := {
	"guardian": {"name": "Guardian", "color": Color("d99a4a"), "at": ["more health", "shield returns 30% sooner", "once a world, death passes you by"]},
	"seeker": {"name": "Seeker", "color": Color("9be7f2"), "at": ["+10% speed", "+10% weapon speed", "one more dash"]},
	"voidborn": {"name": "Voidborn", "color": Color("c58ae8"), "at": ["+10% size", "every 10th fall detonates", "every 5th fall detonates"]},
}

## What a level can be marked for, each for good.
const MARKS := ["Cleared", "Never below 60% health", "Miniboss felled unhurt"]

const ARM := 8  # planets in one arm of the galaxy
const WEAPON_SLOTS := 6
const PASSIVE_SLOTS := 6
## In motes, in the first world; a tenth more in each world after.
const PRICES := {"artifact": 15, "mend": 7, "train": 9, "bed": 6}

static var EVOLUTIONS := Far.then([
	{"from": "arc", "with": "focus", "to": "glaive"},
	{"from": "chain", "with": "bulwark", "to": "tempest"},
	{"from": "mines", "with": "hunger", "to": "minefield"},
	{"from": "chakram", "with": "prism", "to": "eclipse"},
	{"from": "meteor", "with": "ember", "to": "cataclysm"},
	{"from": "beam", "with": "echo", "to": "lattice"},
	{"from": "shards", "with": "tempo", "to": "constellation"},
	{"from": "nova", "with": "surge", "to": "singularity"},
	{"from": "drone", "with": "vitality", "to": "warden"},
	{"from": "lance", "with": "stride", "to": "starfall"},
	{"from": "rampart", "with": "riposte", "to": "citadel"},
	{"from": "wake", "with": "momentum", "to": "comet"},
	{"from": "glyph", "with": "overload", "to": "seal"},
	{"from": "legion", "with": "harvest", "to": "host"},
	{"from": "rebound", "with": "piercing", "to": "pinwheel"},
	{"from": "blight", "with": "cruelty", "to": "plague"},
], Far.then(More.EVOLUTIONS, Deep.EVOLUTIONS))

## Pairs of weapons that help each other, whether evolved or not.
static var BONDS := Far.then([
	{"id": "guard", "name": "Duellist's Guard", "pair": [["arc", "glaive"], ["rampart", "citadel"]], "line": "A stopped shot makes the blade sweep at once"},
	{"id": "refraction", "name": "Refraction", "pair": [["shards", "constellation"], ["lance", "starfall"]], "line": "Every lance flies with two void bolts"},
	{"id": "corona", "name": "Corona", "pair": [["nova", "singularity"], ["beam", "lattice"]], "line": "Every nova relights your rays"},
	{"id": "command", "name": "Command", "pair": [["drone", "warden"], ["legion", "host"]], "line": "Drones and servants strike 25% harder"},
	{"id": "conductor", "name": "Conductor", "pair": [["chain", "tempest"], ["blight", "plague"]], "line": "Lightning hits poisoned foes 40% harder"},
	{"id": "tripwire", "name": "Tripwire", "pair": [["mines", "minefield"], ["rebound", "pinwheel"]], "line": "Stars set off mines, and mines blast wider"},
	{"id": "whirl", "name": "Whirl", "pair": [["chakram", "eclipse"], ["wake", "comet"]], "line": "Your wake cuts 30% harder"},
	{"id": "sign", "name": "Falling Sign", "pair": [["meteor", "cataclysm"], ["glyph", "seal"]], "line": "Stars fall on your signs"},
], More.BONDS)

static var PERKS := Far.then([
	{"id": "hearty", "name": "Reinforced Suit", "desc": "+10 max health", "max": 5, "cost": 30, "wing": 1},
	{"id": "sharp", "name": "Honed Crystals", "desc": "+6% damage", "max": 5, "cost": 40, "wing": 0},
	{"id": "quick", "name": "Light Step", "desc": "+4% speed", "max": 3, "cost": 35, "wing": 2},
	{"id": "reach", "name": "Resonance", "desc": "+15% pull range", "max": 3, "cost": 25, "wing": 2},
	{"id": "fleet", "name": "Quick Feet", "desc": "Dash returns 0.25 s sooner", "max": 3, "cost": 60, "wing": 2},
	{"id": "fate", "name": "Loaded Dice", "desc": "+1 reroll and banish", "max": 3, "cost": 50, "wing": 3},
], More.PERKS)

const BOONS := {"might": {"name": "Boon of Might", "line": "+8% damage for this journey"}, "haste": {"name": "Boon of Haste", "line": "+5% movement speed for this journey"},
	"life": {"name": "Boon of Life", "line": "+20 maximum health for this journey"}}

## Found after a boss, at merchants and in hidden places. Each changes a rule for the rest of the journey.
static var ARTIFACTS := Far.with({
	"glass": {"name": "Glass Crown", "line": "+30% damage, but a quarter less health"},
	"ledger": {"name": "Red Ledger", "line": "Below half health your weapons work 30% faster"},
	"moons": {"name": "Twin Moons", "line": "Falls fill the ultimate 50% faster"},
	"boots": {"name": "Cinder Boots", "line": "Your dash leaves a line of fire"},
	"seed": {"name": "Storm Seed", "line": "Critical strikes leap to a second foe"},
	"bell": {"name": "Hollow Bell", "line": "Champions come more often, and the first pays double"},
	"lantern": {"name": "Frost Lantern", "line": "Foes close to you are slowed"},
	"ash": {"name": "Phoenix Ash", "line": "When you would fall, rise once at half health"},
	"hourglass": {"name": "Long Hourglass", "line": "Powers, fields and ultimates last 40% longer"},
	"knot": {"name": "Gravity Knot", "line": "Blasts pull foes in, and everything is 15% larger"},
	"scale": {"name": "Merchant's Scale", "line": "Motes drop twice as often, prices fall by a third"},
	"stone": {"name": "Echo Stone", "line": "Your ultimate sets off every weapon and doubles their speed for 3 seconds"},
}, More.ARTIFACTS)
