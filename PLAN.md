# Pearl Hunter: build plan

How the game gets from a spec to a released app. The Gherkin files in `features/` stay the source of truth. This file covers the order of the work and how the code is organized. Decisions live in [OPEN_QUESTIONS.md](OPEN_QUESTIONS.md).

## Ground rules

- **Mockups come before game code.** Every screen and level is drawn and reviewed first ([design mockups](https://claude.ai/artifact/3zwAE3CLiRxCAtE3cXWRjH), private to the project owner). A new area of the game gets a mockup before its branch starts.
- **Spec first, then tests, then code.** Each scenario gets a GdUnit4 test with the same name (see the [README](README.md)). Scenarios that can't be automated are tagged `@manual` and verified by hand before release.
- **One feature per branch** (`feature/<name>`), built from small commits and merged through a pull request.
- **CI runs on every pull request.** It runs `tools/run_tests.sh --strict`, which fails if a scenario has no test, unless it is tagged `@manual` or `@pending`.

## How the code is organized

Pure rules hold the logic. Scenes only draw it and pass input in.

| Layer | Location | Contents | Tested with |
|---|---|---|---|
| Rules | `src/rules/` | Gesture recognition, energy, squid motion limits, predator steering, bird dives, stun timers, level progress, settings model | Fast unit tests that pass in `now` |
| Data | `src/levels/*.tres` | One `LevelDefinition` resource per level: length, pearl and fish placement, predator spawns, water colour, how much of the screen is sky | Table tests against the spec's Examples |
| Services (autoloads) | `src/services/` | `GameState` (level, pearl total), `Settings` (saved to a ConfigFile), `Audio`, `Haptics`, `Ads`, `PlatformInfo` | Unit tests that use stand-in versions |
| Scenes | `scenes/` | Squid, predators, pickups, level, HUD, screens, intro | GdUnit `SceneRunner` tests for UI and flow scenarios |

**One input layer.** An `InputRouter` turns touch and keyboard input into the same five actions: move up, move down, boost start, boost end and defend. The rule that recognizes gestures is pure (a still hold for 0.3 s means boost, a drag means move), so it can be tested without a device. Defending comes from the on-screen defense button, not a gesture. The intro and the levels both read from the router.

**Levels are data, not hand-built scenes.** Each level is a `LevelDefinition` resource with hand-tuned spawn lists. The values come from the spec and the mockups' level data frame:

| Level | Sky | Predators |
|---|---|---|
| 1 | 50% | sea birds |
| 2 | 45% | sea birds, dolphins |
| 3 | 40.5% | sea birds, dolphins, seals |
| 4 | 36.45% | sea birds, seals, sharks |
| 5 | 5% | sea birds, sharks |
| 6–9 | none | sharks, killer whales |
| 10 | none | sharks, killer whales, the fishing net |

The water gets darker every level. Sea birds appear on every level with sky, and they can only dive into the top third of the sea, measured from the waterline.

## Phases

Each bullet is one branch. Its scenario tests land with its code.

### Done
- Gherkin spec, Godot 4.7 project, GdUnit4, spec coverage check
- `DefenseSystem` and `PearlRating` rules with tests
- CI (GitHub Actions)
- `@manual` tag for scenarios that can't be automated
- Design mockups: title, intro, settings, first-launch hand choice, levels 1, 6 and 10, level data, Level Complete, Game Over, You Win, resume, rotate
- **Phase 1, a playable level** (#14–#19): input router, squid movement and boost, energy and fish, pearls and the cave with Level Complete, sharks with being eaten and Game Over, and the defense button with ink and camouflage
- **Phase 2, all 10 levels** (#20–#24): level data files, dolphins, seals and killer whales, sea bird flocks, the level 10 fishing net, and how deep each level looks
- **Phase 3, screens and game flow** (#27–#31): the Game scene moving from title through levels 1–10 to You Win, settings saved on the device, the first-launch hand choice, freezing with Tap to continue, and the intro tutorial
- **Phase 4, audio and haptics** (#32–#33): placeholder music and sound effects played by name, and vibrations, all following the Settings switches
- **Phase 5, art and sound** (#34–#46): final art for the characters, objects, backgrounds, particles, menus, end screens and HUD; composed music and sound effects; the level 10 reel-up past every level to the boat; the You Win family reunion; a developer option to start at any level; and fixes to sea birds and the intro's net
- **Phase 6, platforms** (#48–#50): web, Android and iOS exports; a "Rotate your device" screen on mobile browsers; buttons and the HUD kept clear of notches and rounded corners; the app ID `dev.jaycovega.pearlhunter`; and the app icon and loading screen. Still to do: a test on a real iPhone, which needs a newer macOS and Xcode for iOS 27

### Phase 1: a playable vertical slice (one level, desktop)
The goal is to prove the game feels right before building it wide.
1. `feature/input-router`: the gesture rules plus touch and arrow key mapping (the mouse only clicks menu buttons) (`movement`, `platform`)
2. `feature/squid-movement`: automatic scrolling, up and down limits, boost and its trail, energy drain (`movement`)
3. `feature/energy-and-fish`: fish restore energy and ink, plus the HUD meters (`energy_and_feeding`)
4. `feature/pearls-and-cave`: pearl pickup, the counter, the cave triggering Level Complete (`pearls_and_levels`)
5. `feature/first-predator`: sharks chase the squid, being eaten, the blue blood cloud, Game Over (part of `predators`)
6. `feature/defenses-in-play`: the on-screen defense button (replaces the double tap; holding it never boosts, and it works while another finger boosts), hooked up to `DefenseSystem`, the ink cloud, stuns with "?" symbols and camouflage opacity (the rest of `defenses`). Until handedness exists, the button sits bottom-right.

**Checkpoint:** play level 5 from start to finish on desktop and tune the feel.

### Phase 2: all 10 levels
7. `feature/level-definitions`: the `LevelDefinition` resource, a level loader, and each level's predators and sky share
8. `feature/predators-sea`: dolphins, seals and killer whales, sight range, the speed order and killer whale body size
9. `feature/sea-birds`: flocks of 5 to 8 on levels 1–5, dives aimed at where the squid was, the top-third-of-the-sea limit, flying back up
10. `feature/fishing-net`: level 10's net drop that defenses can't stop, and the tangle, reel-up and boat sequence
11. `feature/depth-and-water`: the sky share for each level, darker water each level, and the squid staying in the water at the surface

### Phase 3: screens and game flow
12. `feature/screen-flow`: Title → Intro → Level → Level Complete → … → You Win, and Game Over with Try Again and Title (`GameState`, pearl total reset)
13. `feature/settings`: three toggles saved to `user://settings.cfg`, all on by default, Haptics hidden on unsupported devices
14. `feature/handedness`: the first-launch "Which hand do you tap with?" screen on touch screens, saved with the settings, a "Defense button" Left/Right choice in Settings, and the HUD swapping sides (defense button on the chosen side, energy and ink meters on the other)
15. `feature/freeze-resume`: freeze when the app goes to the background or the tab is hidden, then "Tap to continue" and a 3-2-1 countdown
16. `feature/intro-tutorial`: the net escape that waits for each gesture, the third step teaching the ink button on the player's side, desktop prompts and Skip

### Phase 4: audio and haptics
17. `feature/audio`: an `Audio` service that plays music and effects through separate buses and follows the settings
18. `feature/haptics`: a `Haptics` service with the 4 vibration patterns

### Phase 5: art and sound
19. Replace the placeholder shapes with final art: squid, 6 predator types, pearls, fish, cave, boat, darkening backgrounds and particles. The blue blood cloud stays free of gore and fades within 3 s.
20. Add the music and sound effects.

### Phase 6: platforms
21. `feature/web-export`: a web export, audio unlocked after the first click, a "Rotate your device" message on mobile browsers, and freezing when the tab is hidden
22. `feature/android-export` and `feature/ios-export`: landscape lock, safe areas, and checking `keep_height` on tablets and notched phones

### Phase 7: ads (mobile only)
23. `feature/admob`: banners on only the 4 menu screens, test ads in debug builds, and the game still working offline
24. `feature/ad-consent`: Google's consent prompt (UMP SDK) before the first title screen, and no personalized ads without consent

Choose the AdMob plugin before this phase (open question 30). The leading candidate is Poing Studios `godot-admob-plugin`, with `godot-sdk-integrations/godot-admob` as the fallback. Confirm it runs on Godot 4.7 and supports the consent prompt.

### Phase 8: tuning and release
25. Playtest and move the placeholder numbers from `OPEN_QUESTIONS.md` into `Tuning`. Run the `@manual` checklist on real devices, and prepare store listings and privacy labels.
