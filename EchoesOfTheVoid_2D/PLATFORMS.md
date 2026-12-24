# Platforms

One game, one set of rules. The screen, the controls and the amount of decoration change with the device; damage, speed, foes and timing do not.

## Controls
| Action | PC | Phone and tablet |
|---|---|---|
| Move | WASD or arrows, gamepad stick | Put a thumb anywhere on the left half and slide |
| Attack | Point with the mouse: weapons fire at the pointer by themselves. A gamepad aims by itself until the right stick is pushed. Settings, Play, Aiming: Automatic leaves it to the weapons | Automatic |
| Dash the way you walk | Space or Shift | Dash button |
| Dash another way | Right click, toward the pointer | Swipe on the right half |
| Ultimate | Q or E | Ult button |
| Use what is near | F, Enter, a click, or A or X on a gamepad | Tap it, or the line above it |
| Open the map | Tab, N, a click on the small map, or Back on a gamepad | Tap the small map |
| Pick a card | 1 to 4, click, or arrows and Enter | Tap a card to choose it, then Take it |
| Reroll, banish | R, X | Buttons under the cards |
| Leave a merchant or altar | Esc, B or Leave | Leave, or Back on Android |
| Pause | Esc or P | Button in the top right corner, or Back on Android |

A tap on a PC with a touchscreen brings up the touch layout, and a key or the mouse puts it away. Leaving the app pauses the run.

## Screens
- The picture is 640x360 to 860x520 game pixels, depending on the shape of the screen. A wide phone sees more at the sides, a tablet more above and below.
- The world keeps its game pixels; the text and panels over it are as sharp as the screen allows.
- Foes appear outside the largest of those pictures on every device.
- The touch layout has its own menus with larger text. Buttons, the stick and the readouts stay clear of notches and rounded corners, and follow when the phone is turned round.
- Phones run in landscape only.

## Speed and memory
- Settings, Picture sets how the world is painted. Phones start on Light (few specks and lights), PCs on Balanced; Full adds real light and cast shadows and has not been measured on a phone. A frame counter is there too.
- On the phone a run uses 395 to 508 MB of video memory (219 to 329 MB before the expansion).
- The scene is drawn once for each picture, however many rule steps ran since the last one. A screen faster than 60 pictures a second shows the same scene again without painting it anew (`scripts/view.gd` `_process`).
- On a phone the interface is redrawn in the pictures where the scene stays the same, or after 0.03 seconds at the latest.

Measured on 23 December 2026 at 12:57, after the expansion and before the speed work described below, on a Samsung Galaxy A55 (Android 17, 2340x1080, 120 Hz), light effects. The test scene goes through all 101 levels, about 3 seconds each, with 200 foes round the hero (the most the rules allow for ordinary waves), or 60 and more in a stronghold miniboss or tyrant fight. The kinds of foe come in equal numbers, which is harder than the game itself. A picture is late when it takes more than 17.5 ms.

| Planet | Average fps with 200 foes, slowest to fastest level | Most late pictures in one level | Slowest fight with a stronghold miniboss or tyrant, fps |
|---|---|---|---|
| Drowned Temple | 68 to 90 | 19.7% | 120 |
| Rime Expanse | 76 to 82 | 6.6% | 120 |
| Sunscar Waste | 53 to 74 | 63.9% | 116 |
| Vanta City | 53 to 86 | 67.5% | 120 |
| Verdant Deep | 81 to 94 | 4.2% | 119 |
| Ember Refinery | 69 to 82 | 18.4% | 119 |
| Pelagia Station | 85 to 94 | 1.7% | 120 |
| Umbra Station | 73 to 86 | 10.2% | 120 |
| Windward Steppe | 67 to 88 | 23.0% | 120 |
| Mellivane | 55 to 82 | 52.0% | 117 |
| Thunder Reach | 62 to 92 | 39.1% | 111 |
| Ossuran | 51 to 82 | 47.5% | 103 |
| The Meridian | 45 to 89 | 94.4% | 107 |
| Vellum | 67 to 75 | 14.0% | 117 |
| Vitrail | 60 to 91 | 31.4% | 120 |
| Nadir | 72 to 80 | 11.3% | 120 |

The rules kept full speed in every level but one (99%), and the phone stayed at 28 to 29 degrees. Entering a level takes 0.5 to 0.8 seconds. The galaxy map and the planet pages run at 116 to 120 fps.

Seven of the 69 crowd levels fall below 60 fps with 200 foes. Nine weak levels were measured again, twice with 200 foes and once with 100 and a few more:

| Level | 200 foes, fps | About 100 to 140 foes, fps |
|---|---|---|
| `orrery/plates` | 46 to 47 | 89 |
| `city/curfew` | 50 to 53 | 97 |
| `marrow/chambers` | 52 to 53 | 91 |
| `dunes/slots` | 53 | 97 |
| `dunes/wreck` | 52 to 58 | 107 |
| `hive/comb` (242 foes) | 56 | 105 |
| `glass/nave` | 61 | 106 |
| `thunder/squall` | 63 | 97 |
| `ruins/gates` | 66 to 68 | 105 |

In 844 levels played by the bot, the largest crowd was 93 in the middle case, 179 or less in nine levels of ten, and about 200 in one level of twenty.

### After the speed work (14:00)
The weak levels were slow because several new creatures (pendulums, jammers, burrowers, tollers) were drawn from many separate circles, lines and arcs, each a drawing call of its own. They now use ready-made pictures drawn in groups. The rules give the same fights as before.

The phone was charging and warm, and held its fast cores to 2.0 of 2.75 GHz, so these figures are lower than those above. The "after" figures come from a test version made just before the last change (the small map repaints less); the installed version has not been compared with the old one in turn. The two versions ran in turn (before, after, after, before), so they can be compared with each other. Frames per second:

| Level, 200 foes | Standing, before | Standing, after | Walking, before | Walking, after |
|---|---|---|---|---|
| `ruins/gates` | 49 to 57 | 53 to 54 | 50 | 56 |
| `dunes/slots` | 34 to 45 | 58 | 28 to 31 | 56 to 57 |
| `dunes/wreck` | 44 to 49 | 48 to 51 | 36 to 37 | 57 to 61 |
| `city/curfew` | 38 to 43 | 56 to 57 | 41 to 42 | 58 to 62 |
| `hive/comb` | 32 to 37 | 40 | 36 to 38 | 44 to 45 |
| `thunder/squall` | 44 to 47 | 52 to 53 | 45 to 47 | 52 to 54 |
| `marrow/chambers` | 36 | 52 to 53 | 36 to 41 | 61 to 63 |
| `orrery/plates` | 34 | 56 to 57 | 21 to 33 | 59 to 60 |
| `glass/nave` | 42 to 45 | 46 to 47 | 41 to 44 | 50 |

On average the new version is 27% faster standing and 49% faster walking. `ruins/gates` gains least (about 1% standing, 12% walking). `hive/comb` and `glass/nave` are now the slowest. All 101 levels have not been measured again on a cool phone.

### With the redrawn art (19:35)
All 101 levels on the same Galaxy A55, Light preset, 200 foes, phone at 25 to 28 degrees and never slowed down:

| Planet | Average fps with 200 foes, slowest to fastest level | Most late pictures in one level | Slowest fight with a stronghold miniboss or tyrant, fps |
|---|---|---|---|
| Drowned Temple | 68 to 90 | 17.6% | 120 |
| Rime Expanse | 66 to 86 | 20.0% | 120 |
| Sunscar Waste | 67 to 80 | 23.4% | 115 |
| Vanta City | 68 to 83 | 11.9% | 120 |
| Verdant Deep | 76 to 95 | 9.0% | 119 |
| Ember Refinery | 66 to 80 | 31.1% | 120 |
| Pelagia Station | 80 to 86 | 2.2% | 118 |
| Umbra Station | 70 to 79 | 15.7% | 120 |
| Windward Steppe | 63 to 82 | 34.2% | 120 |
| Mellivane | 58 to 71 | 39.8% | 116 |
| Thunder Reach | 65 to 90 | 23.1% | 107 |
| Ossuran | 72 to 76 | 16.8% | 119 |
| The Meridian | 79 to 85 | 3.1% | 120 |
| Vellum | 63 to 73 | 23.9% | 119 |
| Vitrail | 58 to 80 | 31.6% | 119 |
| Nadir | 68 to 75 | 13.1% | 102 |

Two levels average below 60 fps: `hive/comb` (58, with 248 foes) and `glass/nave` (58). The rules kept 99% of full speed or more. Entering a level takes 0.5 to 0.9 seconds, and video memory peaks at 419 MB.

The version before the new art and this one also ran in turn (before, after, after, before) on eleven crowd levels, most of them the weakest: 67 to 93 fps before, 60 to 85 after, 11% less on average. The new one uses less video memory in all of them. Android's file grew from 84 to 185 MB.

### Test phase (24 December, 00:15 to 01:05)
Same Galaxy A55, on battery, 30 to 32 degrees, Light preset, compared with the version before the gameplay work.

| Situation | Average fps |
|---|---|
| 200 foes, same weapons, ten weak levels, old and new in turn | 60 to 109 before, 60 to 109 after; 2% slower on average |
| Tyrant with 60 to 107 foes, all 16 | 109 to 120 |
| Normal play, five planets | 76 to 120 |
| Normal play at 1.5x speed, two planets | 84 to 89 |
| 200 foes, new evolved weapons with augments, 1x / 1.25x / 1.5x | 55 to 74 / 44 to 63 / 32 to 72 |
| The same at 1x with the Full preset | 49 to 63 |

In `hive/comb` at 1.5x with about 250 foes the game reaches 1.44x. During 25 minutes of play on six late planets the picture did not slow down over time (68 to 114 fps a minute, the slowest in the first), memory moved between 0.74 and 1.04 GB without growing, the phone settled at 31.8 degrees and the battery went from 49 to 41%. The first opening of the pause screen takes at most 37 ms.

### Loot flying in after a boss (24 December, 02:10)
Galaxy A55, Light preset, 29 to 30 degrees: a tyrant falls with 80 foes about and 121 or 331 drops all over the map. The same win with and without the flight, in turn, 24 runs on three planets.

| Speed | With the flight | Without |
|---|---|---|
| 1x | 116.0 to 118.7 fps | 117.2 to 118.7 fps |
| 1.5x | 114.7 to 116.9 fps | 115.1 to 117.4 fps |

All of it arrived in every run. The one slow frame at the moment of the win (25 to 51 ms with, 26 to 46 ms without) is there either way.

`tools/phone_bench.gd` is the test scene. Read `/sys/devices/system/cpu/cpu4/cpufreq/scaling_max_freq` while it runs: below 2750000 the phone is holding itself back.

On the PC used to build it, 200 foes and six of the newer evolved weapons run at about 255 pictures a second.

- A slow phone slows the game down instead of skipping ahead.

## Builds
Export templates for Godot 4.8 are needed. From the project folder:

| Target | Command | Result |
|---|---|---|
| Windows | `godot --headless --path . --export-release Windows builds/windows/EchoesOfTheVoid.exe` | One file, no installer |
| Android | `godot --headless --path . --export-release Android builds/android/EchoesOfTheVoid.apk` | arm64 and armv7 |
| iOS | `godot --headless --path . --export-release iOS builds/ios/EchoesOfTheVoid.ipa` | An Xcode project, not an app |

Android reads its signing key from `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `_USER` and `_PASSWORD`. "Android emulator" is a separate preset for x86_64 test phones.

To install the APK, copy it to the phone, open it and allow installs from that source.

## Limits
- **Since the last measurement:** larger crowds near the hero, and cards on the pause screen that try each weapon out for a second or two. Neither has been timed on a phone.
- **Displays:** Settings, Picture has windowed, borderless and full screen. The list of sizes is for the window; a full screen uses the resolution of the monitor. Checked at 100% scaling with one monitor only.
- **Real phones:** speed was measured on one phone, for a few minutes at a time.
- **iOS:** the project was exported on Windows and has never been built or run. That takes a Mac with Xcode and an Apple developer team in place of `XXXXXXXXXX`.
- **Android signing:** the APK is signed with a debug key. It installs by hand, but a store needs a release key.
- **App id:** `com.echoesofthevoid.game` is a placeholder. Choose the final one before the first store release, because it cannot change afterwards.
- **Windows:** the program is not signed, so SmartScreen may warn the first time.
- **Saves** stay on each device.
