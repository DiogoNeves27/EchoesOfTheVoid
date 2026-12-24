# Echoes of the Void (2D)

A top-down pixel-art survivors-like that you aim yourself. You pick a hero and fly from planet to planet. Each of the sixteen planets has six to eight levels and a tyrant at the end. Levels and creatures are drawn anew for every journey, and the hero keeps the same build from the first level to the last tyrant.

## Play
- **Windows and Android:** the builds are not part of the source. The commands that make them are in [PLATFORMS.md](PLATFORMS.md).
- **From the source:** double-click `play.bat` (needs Godot 4.8), or open this folder in Godot and press F5.

Touch controls, iOS and the known limits are in [PLATFORMS.md](PLATFORMS.md).

| Action | Keyboard and mouse | Gamepad |
|---|---|---|
| Move | WASD or arrows | Left stick or d-pad |
| Aim and attack | Point with the mouse: weapons fire at the pointer by themselves, with no button held | Weapons aim themselves; push the right stick to aim by hand |
| Dash (passes through harm) | Space or Shift, or right click to dash toward the pointer | Right shoulder |
| Ultimate (when the gold bar is full) | Q or E | Y or left shoulder |
| Use what is near: open, talk, take | F, Enter or a click | A or X |
| Open the map | Tab, N, or a click on the small map | Back, or press the left stick |
| Pick a card | 1 to 4, click, or arrows and Enter | Left and right, A |
| Reroll or banish a card | R, X | X, Y |
| Pause, or leave a merchant | Esc or P (merchant: Esc) | Start, B |
| Game speed: 1x, 1.25x or 1.5x | T | Settings, Play, or the pause screen |
| Mute | M | |

The picture fits any window, and wider or taller screens show more of the world. Settings, Picture has lighting, shadows, particles, weather, after-effects, a frame limit and VSync; the preset Full turns on real light and cast shadows. Below them are the display mode (windowed, borderless or full screen) and the size of the window. A full screen always uses the resolution of the monitor. Aiming is in Settings, Play: set it to Automatic and every weapon picks its own target.

Some weapons choose their own targets whatever the pointer does: Pulse Nova, Void Mines, Sentinel Drone, Razor Wake, Legion, Chain Anvil, Outpost, Hollow Gong and the evolutions that circle or surround the hero.

## The journey
The map of the galaxy shows all sixteen planets, eight on each arm. At first only one has a route. Breaking a planet's tyrant opens the route to the next, and a route stays open in later journeys, so you can start on any planet you have reached. A journey ends with the sixteenth tyrant, when the hero falls, or when you end it. Breaking the eighth tyrant completes the near arm and opens a seventh weapon slot.

| | Planet | Levels | What it is | Hidden place | Stronghold miniboss | Tyrant |
|---|---|---|---|---|---|---|
| 1 | Drowned Temple | 6 | A sanctum, long pools, chapels | The crypt | The Gatekeeper | The Hollow Sovereign |
| 2 | Rime Expanse | 6 | A frozen planet: lakes, crevasses, an outpost | The fire below | Hoarfrost Bull | The Rime Matriarch |
| 3 | Sunscar Waste | 6 | A desert planet: mesas, a wreck, domes | A buried temple | The Bone Rider | The Dune Devourer |
| 4 | Vanta City | 7 | A city at night, seen over its roofs | A sector taken by plants | Warden Thirteen | The Black Magistrate |
| 5 | Verdant Deep | 6 | A jungle: rivers, fords, an overgrown shrine | A crystal cavern | Old Thornback | The Bloom Mother |
| 6 | Ember Refinery | 7 | Steel decks and pipes over lava | A breached reactor | The Foreman | The Furnace Tyrant |
| 7 | Pelagia Station | 6 | Platforms over a storm sea | A coral shelf | The Drowned Captain | The Storm Beneath |
| 8 | Umbra Station | 8 | A base cut into an asteroid | A garden under glass | Sentry Null | The Unmade |
| 9 | Windward Steppe | 6 | Red grass and kite masts. When the wind rises, go where it goes or be thrown. | The howling barrow | The Drumbearer | The Zephyr Stag |
| 10 | Mellivane | 6 | A world of wax, cell on cell. The honey holds whatever steps in it. | The nursery | Captain of the Seal | The Wax Regent |
| 11 | Thunder Reach | 6 | Black rock over a sea of cloud. Every tall thing here is waiting to be struck. | The dynamo | Old Commutator | The Conductor |
| 12 | Ossuran | 6 | You walk inside something that died standing. Its hearts still beat. | The marrow vault | Gnathos | The Marrow King |
| 13 | The Meridian | 6 | A clock the size of a world, running late. Mind the hands. | The escapement | Escapement Kell | The Horologe |
| 14 | Vellum | 6 | Every shelf there ever was, and spilled ink that takes the edge off a blade. | What was removed | The Cataloguer | The Redactor |
| 15 | Vitrail | 6 | A garden of glass. The light walks in circles here, and it burns. | The kiln | The Blowpipe | The Rose Window |
| 16 | Nadir | 7 | The place the light has not reached yet. Fight by the lamps while they last. | The kept dawn | Sister Umbrel | The Last Eclipse |

A planet's page shows the road through its levels. Some levels lie off the main road and can be passed by. Once you go past them they close for that journey.

A level is cleared when its boss falls, and in no other way. No clock clears a level. What a level asks for brings the boss out. Where that is felling the horde, the number is on the screen, foes keep coming until it is reached, and two war parties bring a champion that counts as five.

When the boss has fallen, a gate opens near you and the level stays open. You can still pick up what lies about, claim a shrine or finish a find. Stand in the gate and press F, or tap Travel on, when you want to leave. Health that comes with time stops until then.

**The pause screen** tells what each weapon and discipline does. Point at one (click to keep its card open) or tap it: its damage and pace with your build, each level, its augments, and what it evolves with.

| Kind of level | What brings out its boss |
|---|---|
| Onslaught | Felling enough of the horde |
| Champion hunt | Felling every marked champion |
| Beacons | Standing by each beacon until it burns. Progress is kept if you step away |
| Nests | Breaking the nests, which hatch foes until you do |
| Hazard | Felling enough of the horde while the planet's own weather strikes |
| Stronghold | Nothing: the boss comes for you |
| Vault (off the road) | Opening the caches, or waking their keeper early |
| Tyrant | A miniboss stands guard. When it falls, the tyrant wakes |

Each level has its own layout, light and mix of foes. One level on each planet lies wholly in its hidden place, with other ground, dangers and visitors. Now and then an ordinary level opens on a part of it.

**A miniboss in every level.** All 101 have their own name, look, way of moving and attacks. Most come when the task of the level is done, and the keepers of the vaults sleep in the arena until you go near. Felling one pays a chest, a relic or motes. A tyrant still ends each planet.

**The minimap** in the top right corner starts dark and fills in as you explore. What you have seen stays drawn but dimmer; around you it also shows foes, and icons mark the finds, chests, tasks and minibosses you have discovered. The same map opens over the whole screen while the fight waits, with a list of what you have found and how much of the level you have seen.

**It gets harder as you go.** There is no difficulty to choose. Later levels and planets send heavier foes, more champions, larger formations and two formations at once, and the minibosses and tyrants grow with them.

Between levels a little health comes back, and motes buy a rest that mends a quarter. After a tyrant a fifth returns, you keep 6 more health for the rest of the journey, and you choose one gift: mend, one more upgrade, or an artifact.

**Going back.** A planet whose tyrant you have broken before has a condition, new in each journey: restless, swarming, generous, stormy or strange. Its minibosses also change places. Each level keeps three marks: cleared, cleared without going under 60% health, and its miniboss felled without a scratch.

The game saves on the map, on a planet's page and on entering a level. "Leave for now" keeps the journey, and Continue takes it up from there; a level that was under way starts over.

## What is in it
- **36 weapons and 36 evolutions**, six weapons at a time, a seventh after the eighth tyrant. A weapon has eight levels. At the last one it evolves if you hold its paired discipline; after that it can still be mastered.
- **36 disciplines** in three paths, five levels each, with bonuses at three, seven and twelve levels in a path.
- **16 augments.** From the second planet on, a card may change how a weapon you hold works instead of raising it: what it fells bursts into shards, every sixth hit leaps on to three more foes, foes it fells mend you. A weapon holds one, later two, and keeps them when it evolves.
- **New things turn up as you go.** The first new weapon can come after one tyrant, and a new weapon, discipline or augment after nearly every one that follows. A full set of weapons can still be offered a new one in exchange for the weakest.
- **Sixteen bonds**: two weapons that change each other when carried together, such as mines set off by rebounding stars.
- **32 artifacts**: rare finds that change how a journey plays.
- **Sixteen heroes**, each with a weapon, a dash, a trait and an ultimate of their own. Four are open from the start.
- **26 kinds of finds.** Merchants, altars, trials, springs and caches, and stranger ones: a parcel to deliver against the clock, a duel nobody else may enter, stones to touch in the order they sing, a tear that pays more with each wave you stay for. Ten of them belong to certain planets only.
- **53 families of creatures**, 32 of them at home on the far eight planets. Each planet makes its own creatures from them, and some grow a strain you can see on their backs. Later planets send them in formations.
- **101 minibosses and 16 tyrants.** Tyrants keep the attack that opens each phase; the rest are drawn from a larger pool in a new order.
- 75 achievements, eight of them hidden behind a hint.

## What stays with you
- **The Sanctum:** 30 upgrades on five pages, bought with relics, one to five levels each. Some need another one first.
- **Mastery:** every level won with a hero or a weapon counts. Five ranks each: a hero gains 3 health and 1% damage per rank, a weapon 2% damage.
- **Research:** 25, 150 and 600 of a family felled. From the second step on you hit that family harder.
- **Surveys:** see 80% of a level and it pays relics, once. Seeing 15, 40 and 70% of a planet opens three parts of its past.
- **Crests:** clear every level and miniboss of a planet for relics and 2 health for good.
- **Collections:** eight sets of four artifacts. A complete set starts every journey with one more mote.

All of it is under Records and the Sanctum.

## Weapons
| Weapon | What it does | Evolves with | Into |
|---|---|---|---|
| Arc Blade | Sweeps at the nearest foe | Keen Sight | Eclipse Glaive: a full ring that throws crescents |
| Storm Coil | Lightning leaps between foes | Aegis Ward | Tempest: lightning across the screen |
| Void Mines | Drops mines where you walk | Rift Pull | Minefield: rings of heavy mines |
| Twin Chakram | Flies out and returns | Lucky Prism | Eclipse Wheel: six great blades |
| Starcall | Calls a star down | Ember Core | Cataclysm: a rain of burning stars |
| Sunlance | Burns along a line | Long Echo | Solar Lattice: four turning rays |
| Void Shards | Circling crystals that shoot | Still Mind | Shard Constellation: eight crystals |
| Pulse Nova | Bursts around you | Void Surge | Singularity Nova: drags foes in, then bursts |
| Sentinel Drone | A machine that shoots | Old Heartstone | Warden Drones: pierce, slow and mend you |
| Rift Lance | A piercing lance | Far Step | Starfall Lance: three lances and one behind |
| Rampart | A shield that stops shots and bashes | Riposte | Citadel: four walls that throw shots back |
| Razor Wake | Walking leaves blades of light | Momentum | Comet Trail: two burning rows |
| Binding Glyph | A sign that slows a crowd, then bursts | Overload | Grand Seal: drags the crowd in, bursts three times |
| Legion | Some of the fallen fight for you | Grim Harvest | Host of Echoes: fourteen servants that burst |
| Rebound Star | Bounces off walls, harder each time | Long Flight | Pinwheel: three stars that throw off sparks |
| Blight Needles | Poison that adds up | Cruelty | Plague Bloom: the poison spreads |
| Tidal Lash | A whip that bites twice as hard at its tip | Close Quarters | Riptide: Three lashes at once that drag foes to your feet |
| Chain Anvil | Swings a great weight once round you | Heart of Stone | Moonfall: Two moons that never stop swinging and daze whatever they hit |
| Sky Mortar | Lobs a shell that flies to pieces | Kindling | Barrage: Five shells at a time, and the ground they hit keeps burning |
| Rime Fan | A breath of cold. The third one cracks whoever it froze | Hoarfrost | Dead of Winter: Cold on every side, and the second breath already cracks |
| Pain Tether | Ties three foes together: each feels the others' wounds | Bramble Skin | Webwork: Eleven foes on one web that pulls itself shut |
| Cinder Stream | A steady stream of fire that leaves foes burning | Dark Feast | Walking Pyre: A roaring sheet of fire that sets the ground alight |
| Outpost | Sets down a gun that fires on its own | Kinship | Bastille: Four forts with triple guns that also stop shots |
| Hollow Gong | Remembers your blows and rings part of them back | Quiet Vigil | Reckoning: Rings across the whole room and breaks every shot it meets |
| Hornet Volley | Three stinging darts that find their own way | First Strike | Swarmlord: Nine great hornets that each sting three foes |
| Earthsplitter | The ground splits open along a line | Open Hand | Faultline: Three great cracks that fork where they end |
| Mirror Self | A second you follows your steps and cuts as you go | Loose Step | Hall of Mirrors: Three of you, one behind the other |
| Railbow | Draws slowly, then shoots through everything in the way | Far Sight | Event Horizon: A line of light as wide as a street that stays hot behind it |
| Briar Root | Roots hold two foes, then creep to the next | Second Wind | Wildwood: Fourteen roots that fork wherever something falls |
| Gambler's Dice | Two dice: their sum is the blow, and a pair hits far harder | Fortune's Thread | Jackpot: Three dice. Any pair pays, and three alike pay in powers |
| Storm Orb | A slow star that grinds foes and throws sparks | Deep Wrath | Maelstrom: Two dark stars that drag the crowd along with them |
| Pale Scythe | Goes out, turns on the spot, and takes the nearly dead | Old Maps | Last Harvest: Two great scythes that take the weak and mend you |
| Breaker (after 1 tyrant) | A rolling wave that carries foes along and breaks them against walls | Off Balance | Deluge: Two great waves roll out, turn, and drag everything back to you |
| Ward Line (after 2) | Plants posts as you walk; the light between them burns and slows | Home Ground | Cat's Cradle: Seven posts, each strung to all the others |
| Stampede (after 3) | Your dash sends spirit beasts ahead | Running Start | Wild Hunt: Nine great beasts that turn and come back through the crowd |
| Red Debt (after 4) | Each heavy shot borrows 1% of your health; foes it fells pay it back | Still Water | Blood Moon: Three shots that cost nothing and strike harder when you are hurt |

## The heroes
| Hero | Starts with | Dash | Trait | Ultimate | Opens |
|---|---|---|---|---|---|
| The Wanderer | Arc Blade | Cuts every foe on the way, and each cut brings the next dash sooner | Flow: cuts speed up all weapons, up to 40% | Void Pulse: a great blast that clears all shots | From the start |
| Aster | Void Shards | Blinks, leaving a rift that slows foes, then bursts | Star Chart: every 14 fragments release six seeking stars | Stasis: freezes the horde, then shatters it | From the start |
| Brann | Void Mines | Rams foes aside and drops a heavy mine | Plating: soaks up damage, blasts when it breaks, then mends | Bastion: nothing harms Brann while the ground shakes | From the start |
| Nyx | Storm Coil | Two charges, one after the other | Static: running builds a charge that leaps out as lightning | Stormfront: a storm strikes all around | From the start |
| Cassia | Rampart | Stops shots in the way and throws foes back | Resolve: shots stopped and blows taken build a counterblow | Phalanx: eight shields turn every shot around | Defeat three different bosses |
| Sable | Razor Wake | Marks every foe passed; the marks strike a moment later | Veil: unhurt for 7 seconds, every hit is critical for a while | Thousand Cuts: cuts down the toughest foes in sight | Go two minutes without losing health |
| Orin | Binding Glyph | A burst throws nearby foes back and slows them | Attunement: up to 35% more damage while no foe is close | Convergence: drags the horde into one point, then bursts | Hold three evolved weapons at once |
| Maren | Legion | Pulls in what lies about and leaves a scrap drone | Salvage: every 16 falls leave health or experience | Reclamation: weak foes fall at once and six rise for you | Reach the Verdant Deep |
| Ilka | Tidal Lash | Two charges. Each spins, cutting whoever is near and breaking shots | Encore: Each fall close to you adds 3.5% damage, up to 35% | Carousel: Lashes wheel around you and drag the crowd in | Free Pelagia Station |
| Dorn | Chain Anvil | A heavy charge that splits the ground and slows foes | Bedrock: Standing still: blows do a third less and the ground shakes | Rockfall: Boulders rain on the foes around you | Fell 30 different minibosses |
| Vesna | Hornet Volley | Seven hornets burst out as you go | Royal Jelly: Every 18 falls a bee joins you for the level, up to eight | The Queen Comes: A cloud of hornets fills the air | Free Mellivane |
| Ruun | Railbow | The shot that throws you goes through everything in line | Quarry: The toughest foe in sight takes 35% more. Its fall gives your dash back | Broadside: Great shots at the toughest foes, one after another | Free Thunder Reach |
| Thessaly | Briar Root | Leaves a hedge of thorns that holds foes | Overgrowth: Every 5th fall leaves a seed. Step on it: it blooms, bursts and mends you | Bone Garden: Thorns hold everything around you, and each fall mends you | Free Ossuran |
| Corvin | Outpost | Takes you back 2.5 seconds, with up to 18 lost health returned | The Hour: Every 12 seconds all your weapons go off at once | Borrowed Time: Your weapons run at double speed while foes crawl | Free the Meridian |
| Lior | Mirror Self | Two charges. Each leaves a double that keeps cutting | Glimmer: A reflection takes a blow for you and shatters. One returns every 7 seconds | Seven Faces: Seven doubles hunt the crowd | Free Vitrail |
| Solenne | Hollow Gong | A burst that turns day to night, or back | Eclipse: Day mends you. Night adds 32% damage. They change every 8 seconds | Totality: The sun goes out: shots vanish and foes wither | Defeat twelve different tyrants |

The ring under the hero fills with the trait. The same meter is in the top left corner.

## Saves
Relics, upgrades, achievements, heroes and records are kept apart from the journey, so losing a journey costs none of them. Older saves still load, and a journey saved before planets had levels goes on from the first level of the planet it had reached. If the file is damaged, the game keeps a copy and says so. Erase progress is in Settings, Play and asks first.

## Layout
| Path | Holds |
|---|---|
| `scripts/data.gd` | worlds, foes, bosses, weapons, disciplines, heroes and their numbers |
| `scripts/sim_core.gd` to `sim.gd` | the rules, with no drawing, in one chain: core, `sim_arms`, `sim_arsenal` and `sim_forge` (weapons), `sim_foes` and `sim_wild` (creatures, zones), `sim_far` and `sim_boss` (tyrants), `sim_hero`, `sim_roster` and `sim_cast` (heroes), `sim_events` and `sim_strange` (finds, formations), `sim_mini` (minibosses), `sim_goals` (what a level asks for, strays, what has been explored), `sim` (movement, spawning, going from level to level) |
| `scripts/far.gd`, `more.gd`, `strange.gd` | the tables of the far eight planets, of the second half of the heroes, weapons, upgrades and achievements, and of the stranger finds |
| `scripts/deep.gd`, `sim_deep.gd`, `view_deep.gd` | the weapons, disciplines and augments that open farther out: tables, rules, drawing |
| `scripts/ui_info.gd`, `proof.gd` | the cards on the pause screen, and the trial that measures a weapon for them |
| `scripts/legacy.gd`, `lore.gd` | mastery, research, surveys, crests and collections; the past of each planet |
| `scripts/planets.gd` | the galaxy: where each planet lies, its levels, hidden places and conditions. A new level is one line here |
| `scripts/minibosses.gd`, `far_lords.gd` | the 101 minibosses: name, look, walk, arrival, attacks and reward, one row for each level |
| `scripts/minimap.gd` | the small map, the great map and their fog |
| `scripts/checkpoint.gd` | turns a waiting journey into something the save can hold, and back |
| `scripts/atlas_tools.gd`, `atlas_first.gd`, `atlas_far.gd`, `atlas.gd` | draw up a map from a seed: three layouts for each planet, and the shapes a level cuts into them |
| `scripts/brood.gd` | makes the creatures of a map from the same seed, and draws the boss's attacks |
| `scripts/world.gd` | walls, pits, collision, path field |
| `scripts/ground.gd`, `assets/ground.gdshader` | paint the map into a picture on arriving in a level |
| `scripts/flesh.gd`, `assets/flesh.gdshader` | put a creature together from its parts and colour it |
| `scripts/view.gd`, `view_arms.gd`, `view_forge.gd`, `view_wild.gd`, `view_cast.gd`, `view_finds.gd`, `view_strange.gd` | draw the run |
| `scripts/ui.gd`, `ui_touch.gd` | every screen for keys, mouse and pad, and the same screens laid out for fingers |
| `scripts/ui_galaxy.gd` | the map of the galaxy, a planet's page and the flights |
| `scripts/ui_hud.gd`, `ui_cards.gd`, `ui_heroes.gd`, `ui_journey.gd`, `ui_records.gd` | the parts both interfaces share |
| `scripts/kit.gd`, `cosmos.gd` | the look of the interface (letters, panels, bars, light) and the sky behind the menus |
| `scripts/pix.gd` | the pixel font of the world: numbers over foes |
| `scripts/screen.gd` | fits the picture to a window or phone, and finds the safe area |
| `scripts/touch.gd` | stick and thumb buttons |
| `scripts/main.gd`, `save.gd` | screens, input, saving |
| `tools/bot.gd` | the automatic player used by the tools only |
| `tools/make_art.py`, `make_audio.py` | rebuild every image and sound |
| `tools/heroes.py`, `heroes2.py`, `heroes3.py`, `foes.py`, `foes_far.py`, `lords_far.py`, `tyrants_far.py`, `lands_far.py`, `props_far.py`, `icons_far.py`, `arms_far.py`, `finds_far.py`, `items.py`, `icons.py`, `letters.py`, `art_v2.py` | the drawings `make_art.py` renders: heroes, parts of creatures and whole bosses, pickups, props, icons, the font and the title |
| `tools/lands.py` | what the worlds are painted with: ground, roofs, walls, floor markings |
| `tools/skies.py` | the planets, the galaxy, the ship and the ground of the hidden places |
| `tools/make_icon.gd` | the app icons |
| `tools/test_sim.gd`, `test_journey.gd`, `test_galaxy.gd`, `test_play.gd`, `test_wild.gd`, `test_forge.gd`, `test_cast.gd`, `test_legacy.gd`, `test_strange.gd`, `test_content.gd`, `test_deep.gd`, `test_screen.gd`, `test_ui.gd`, `shots.gd`, `sheet.gd` | checks and screenshots |

After changing art or audio: run the Python script, then `godot --headless --path . --import`.
The save is `user://save.json` (under `%APPDATA%\Godot\app_userdata\Echoes of the Void 2D`).
The checks split into parts that can run side by side: `test_journey.gd`, `test_galaxy.gd -- --part=rules` and `--planet=0` to `--planet=15`, `test_sim.gd -- --part=rest` and `--part=bosses`, `test_ui.gd -- --part=inputs`, `--part=touch` and `--part=layout`. Run `test_ui.gd -- --part=crowd` on its own, because it measures speed.

A bot can play whole journeys, or part of one: `godot --headless --path . --script res://tools/test_sim.gd -- --runs --hero=orin --seeds=1,2 --from=0 --to=15`. `tools/test_runs.gd` does the same for one hero and prints what each level cost: health lost and mended, foes about, quiet seconds.

## How version 1 differed from the browser game it was ported from
- The world was endless; each run is now one map, 3200 x 2400, with walls and solid ruins.
- Foes find their way round walls. They spawn outside the widest screen, on ground that leads to the Wanderer.
- Walls stop bolts and Rift Caster orbs. Lances, crescents and the Sovereign's attacks pass through them.
- Drones aim only at what they can see; Void Shards too.
- The Sovereign moves over walls and ruins.
- A stalker's lunge ends if it meets something solid.
- Casters and stalkers only start an attack when nothing stands between them and the Wanderer.
- Stragglers left far behind rejoin from just off screen. The Sovereign's brood does not rise inside a wall.
- Version 2 has since changed the numbers: larger late crowds, tougher foes and much longer boss fights.
