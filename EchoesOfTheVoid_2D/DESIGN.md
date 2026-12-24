# Design notes

## What is generated, and what is not
The player picks a hero, the planet to fly to and which open level to enter. One seed gives a whole journey: the creatures of all eight planets and the map of every level, so it can be made again.
- Maps: `Atlas` works on a grid of 40-unit cells. Each world has three functions, each with its own idea of the place (a walled sanctum, courts joined by causeways over a flood, an archive of rooms and doors), and the seed picks one. No gap may be too tight for the largest foe. A map is thrown away and drawn again if too little of it can be reached. Seed 1 of every level is tested and used if twelve tries fail.
- Levels: a level names its layout, a shape cut into it (`AtlasTools.SHAPES`), who hunts there (`Brood.MIXES`), its light and what ends it. `test_galaxy.gd` measures how much of the walkable ground differs between any two levels of a planet and fails under 12%; the closest pair, in the Drowned Temple, is at about 15%.
- Hidden places: eight sub-biomes in `Planets.DEEPS`, one for each planet, with their own ground, props, dangers and two visiting creatures. One level lies wholly in it. An ordinary level opens on a part of it about one time in eight, more often on a strange planet.
- Creatures: `Brood` rolls legs, arms, body, back and head from lists that fit the world, in one of its three palettes. Arms follow behaviour (a rifle shoots, a shield blocks), so a new creature can still be read. Health and speed trade against each other, so a roll changes the feel more than the difficulty. Some rolls are still harder than others.
- Strains: a creature may carry one of six (frenzied, weaving, stoneskin, spined, chilling, mending). Each shows on its back and in its name.
- Encounters: each world has a rhythm (steady, tides, storm) and sends formations (ring, column, wall, pincer, escort, battery) that enter outside the widest screen.
- Finds: a few places per level out of eight kinds, on spots the map set aside for them.
- Waves: one common foe from the start, a ranged and a striking one in either order, a heavy one past halfway, a fifth near the end.
- By hand: the eight bosses, the heroes, the props, and every part and material the generators draw on.

## Planets (six to eight levels, seven to eleven minutes in all)
| id | Name | Ground | Solid ground | Hazard (also hurts foes) | Boss |
|---|---|---|---|---|---|
| ruins | Drowned Temple | stone flags, moss, a gold seal | walls, pillars, pools | none | Hollow Sovereign |
| rime | Rime Expanse | drifted snow, glass ice | cliffs, crevasses, an outpost | ice, falling icicles | Rime Matriarch |
| dunes | Sunscar Waste | rippled sand | mesas, a wreck, domes | sinking sand | Dune Devourer: burrows up under you |
| city | Vanta City | wet road, a lit square | rooftops, shafts | traffic lanes on a 9 s beat | Black Magistrate: walking barrage, four turning rays |
| bloom | Verdant Deep | soil, ferns, leaf light | canopy, a river with fords | spore clouds | Bloom Mother |
| ember | Ember Refinery | basalt and steel deck | lava, pipes, tanks | vents on a 6 s beat, belts | Furnace Tyrant |
| tide | Pelagia Station | ringed deck plates | the sea, domes | lightning | Storm Beneath: swims, arms fall across your path |
| rift | Umbra Station | deck plates, asteroid dust | the void, bulkheads | gravity wells, paired gates | The Unmade |
| steppe | Windward Steppe | red grass, kite masts | long windbreaks, barrows | gusts that carry you | Zephyr Stag |
| hive | Mellivane | wax cells | cell walls, combs | honey that holds | Wax Regent |
| thunder | Thunder Reach | black rock, hexagon plates | cliffs over cloud, coils | rods that call lightning | Conductor |
| marrow | Ossuran | bone plain, dark flesh | ribs, vertebrae | hearts that beat outward | Marrow King |
| orrery | The Meridian | engraved plates | blocks and rails | clock hands that sweep | Horologe |
| archive | Vellum | carpet, parquet | shelves | ink that weakens weapons | Redactor |
| glass | Vitrail | leaded glass | panes, lenses | walking light that burns | Rose Window |
| nadir | Nadir | dark slabs | broken walls | darkness away from the lamps | Last Eclipse |

Rule for a new world: it must be told apart from its play screenshot alone, so it needs its own ground and landmarks, not a new tint. Sunken ground is shaded on its upper left inside; tall ground throws its shadow down and to the right.

## The journey
- Galaxy, planet, level, tyrant, galaxy. Routes open one at a time the first time round; later journeys may start on any planet reached. Difficulty follows the number of tyrants broken in this journey, not the planet, with a little more for skipping ahead.
- One build through sixteen planets. Past the eighth tyrant the pressure climbs by 0.4 of a step for each planet instead of a full one (`SimCore.heat`): by then a build is nearly complete, so the far arm brings harder company and rules of its own instead of more health.
- No full heal on the way: 7% after a level, a quarter for a rest paid in motes, a fifth after a tyrant, then a gift to choose (mend 40%, an upgrade, an artifact). Springs, urns, the merchant and a few drops give the rest.
- `depth()` (planets freed, plus how far along this one's road) sets the health of every foe, through `threat()`. Difficulty after that comes from more and faster champions, formations and strains, blows that hurt more (72% of full strength on the first planet, about 175% on the last, and never more than 27% of the hero's bare health at once), and bosses that rest less and, from the fifth world, fire while a ground attack is still landing.
- What protects has to be worth a card. The limit on one blow counts the health a hero has without upgrades (`bare_health`) and comes before anything that softens blows. While it counted full health and came last, five levels of either changed nothing far out.
- Builds gain strength faster than the road does. `staying()` gives tyrants and minibosses 12% more health for each planet past the third and the horde 8% past the fourth, each on top of the last; it never touches how hard they strike. The fewer foes are left near the hero, the faster new ones come, and that floor rises with the journey.
- A quarter of the common foes cut the way off instead of trailing behind (`SimFoes._chase`).
- Neither that nor the floor under the crowd applies on the first planet, except where foes are the goal: with them, a slow player with the Wanderer fell there in three journeys of four, and in none of the same four without.
- A tyrant that loses sight of the hero walks round the walls, whatever its own way of moving (`SimBoss._boss_move`).
- Measure before changing any of this: `tools/test_runs.gd`, whole journeys, with a build for damage and one for safety, and with `--quick`. Journeys that start halfway hide how strong a grown build is.
- A hero well below the usual level for that depth learns faster (`learn()`), so one thin map does not sink a journey.
- Cards lean toward what the hero holds, and toward the partner a weapon needs to evolve. A finished build gets mastery cards instead of nothing.
- No level has a time limit. Lighting a beacon or breaking a nest calls in a formation, so finishing one is never the quiet part.
- Every level has a miniboss (`scripts/minibosses.gd`), and no two share a look, a name or a set of attacks. Each has about a fifth to just under half of a tyrant's health. Its fall is the only thing that clears a level (`SimGoals._goal_step`); the level then stays open until the hero goes through the gate (`way_open`, `walk_on`), and the save already holds the win. The task of the level only calls it (`called()`), and no clock clears anything. In a tyrant's level it stands guard, and its fall wakes the tyrant. In an onslaught or hazard level it also comes after a while to a hero who fells too little, so nobody waits for nothing. Only a tyrant frees a planet. `test_play.gd --part=duels` checks that every attack hits a hero who stands still and can be walked or dashed out of.
- Nobody chooses a difficulty. Old saves lose that setting and keep everything else. `_hour()` (planets behind you plus how far into this level) drives formations, champions and the mix of foes. From the fourth planet on, formations carry strikers in their ranks.
- Upgrades: weapons have eight levels, disciplines five, paths pay at 3, 7 and 12 (`Data.PATH`). Levels 6 to 8 of a weapon change its strength and pace, not its shape, so they live in `SimCore._temper`.
- Cards come from levelling first. Only the first champion of a level carries a chest (in a hunt, every third); the others leave motes, and every third a power. A merchant always has another lesson, at twice the last price.
- The save holds the journey in space, on a planet's road or at the start of a level, never in mid-fight.

## Content
Weapons, heroes and worlds are listed in README.md; the numbers are in `scripts/data.gd`. Every weapon has to differ from the others in how it is used, not only in damage: Razor Wake needs movement, Rampart needs shots to stop, Legion needs falls. Weapons, disciplines and augments that open farther out are in `scripts/deep.gd`, with the number of tyrants that must fall first. The cards on the pause screen get their numbers from `Proof`, which tries the weapon under the real rules, so a new weapon needs no numbers written for it. One that only hurts where the hero has walked goes into `Proof.PACED`.

Finds are rolled per level from `SimEvents.FINDS` and `Strange.KINDS`. A new one needs a row there, its rule in `sim_strange.gd`, a picture and a map icon. Rings and bargains never start by standing near them, only by choice.

What outlasts a journey (`legacy.gd`) is kept small on purpose. The whole Sanctum strikes about 1.6 times as hard as an empty one, and mastery adds at most 10% to a weapon and 5% to a hero, because the difficulty rises within a journey and has to stay ahead. Each level of an upgrade costs 1, 3, 6, 10 and 15 times its base price, about 27,000 relics for everything.

## Interface
- The world is pixel art on its own small picture (`stage` in `main.gd`). The interface is drawn over it at the full resolution of the screen, in the same units, so 1 unit is 3 pixels on a 1920x1080 screen.
- Everything on it comes from `scripts/kit.gd` (letters, surfaces, bars, light) and the pieces in `scripts/ui.gd` (`panel`, `plate`, `surface`, `gem`, `header`, `draw_button`). A new screen uses those and adds no colours of its own.
- Colours: near-black navy behind, cyan for what can be pressed and for progress, violet for evolutions, artifacts and side roads, gold for rewards and what has been won, red for danger and for what cannot be undone.
- Panels have no frame. An outline with corner marks means "selected".
- Letters are Chakra Petch in five sizes (`fine`, `body`, `lead`, `head`, `grand`), larger for fingers. The licence is in `assets/fonts/OFL.txt` and ships with the game.
- Pictures from the game are only ever shown at a whole number of screen pixels to each of their own (`Ui.crisp`).
- Menus have the galaxy behind them (`scripts/cosmos.gd`); its eclipse and light move from screen to screen. What opens during a fight darkens the fight instead.
- A screen fades in over 0.16 s. It answers from its first moment, except for the short pause before a card can be taken that was there before.

## Rules
Red is danger only; turquoise and amber are the player's. All names, creatures and art are original. 200 foe cap.

## PC and phone
- Both play by the same rules and see foes arrive from outside the picture. On a PC weapons fire at the pointer by themselves; a pad fires by itself until the right stick is pushed; fingers have no spare thumb, so a phone always aims by itself. The player also aims dashes, with the pointer on a PC and a swipe on a phone.
- The phone has its own layouts, not a smaller copy of the PC ones: larger text, targets of at least 44 game pixels, cards that are chosen first and taken second, thumb controls in the lower corners.
- Input and layout checks for both live in `tools/test_ui.gd` (`--part=inputs`, `--part=touch`, `--part=layout`, `--part=words`). The last one draws every screen with its longest contents and fails if words are cut, covered or off the screen, or if a gamepad cannot reach a button. Run all four after any change to a screen.
- Details and limits: [PLATFORMS.md](PLATFORMS.md).
