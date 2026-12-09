# Pearl Hunter: Open Questions

Every scenario tagged `@needs-decision` in `features/` rests on one of the assumptions below.
When a question is settled, update the scenario, remove its tag, and move the question to "Decided."

## Needs a decision

| # | Question | Notes |
|---|----------|-------|
| 30 | Which AdMob plugin? | Needed before ads work starts. Leading candidates: Poing Studios `godot-admob-plugin`, with `godot-sdk-integrations/godot-admob` as the fallback. Confirm it runs on Godot 4.7 and supports the consent prompt (UMP) first. |

## Placeholder numbers (tune during playtesting)

| Value | Placeholder |
|-------|-------------|
| Hold time before a boost starts | 0.3 s |
| How far a finger can drift and still count as a hold | 20 px (in the 1280×720 game view) |
| Energy drained by boosting | 20% per second (5 s of boost from full) |
| Energy from eating one fish | +25% |
| Maximum ink charges | 3 |
| Ink from eating one fish | +1 charge |
| Ink stun duration | 3 s |
| Ink range (radius of the ink cloud; a predator touching it is stunned) | 150 game px |
| How long the ink cloud stays and keeps stunning | 3 s |
| Camouflage duration | 3 s |
| Camouflage opacity | 10% (from "90% invisible") |
| Base defense cooldown | 3 s |
| Rapid-use window | 10 s from the previous deployment |
| Cooldown growth | doubles each rapid use (3, 6, 12, then resets) |
| Squid normal speed | 240 game px per second |
| Squid boost speed | 1.6 × normal speed |
| Squid up/down speed with the arrow keys | 420 game px per second |
| Squid's distance from the left edge of the screen | 320 game px |
| Killer whale speed | 0.8 × squid normal speed |
| Shark speed | 1.1 × squid normal speed |
| Dolphin and seal speed | 1.5 × squid normal speed |
| Sea bird dive speed | 2.0 × squid normal speed |
| Fishing net fall speed | 0.5 × squid normal speed |
| Sea bird group size | 5 to 8 birds |
| When a sea bird dives | Each bird dives once, when the squid is 200–520 game px behind it (random per bird) |
| Fishing net | 380 × 330 game px; drops when the squid is 1,450 px behind it (mostly off screen, so it's already sinking when it comes into view); rests 1 s on the seabed, then is reeled up at 1.5 × squid speed |
| Sight range (sharks, dolphins, seals, killer whales) | 200 game px each |
| Body (hit box) sizes | killer whale 310 × 80, dolphin 150 × 32, shark 140 × 36, seal 130 × 40, sea bird 34 × 18 game px |
| Predators' speed before they see the squid | 0.3 × squid normal speed, drifting toward the squid's side |
| Death animation before Game Over | 2 s (the blood cloud keeps thinning behind Game Over and is gone by 3 s) |
| Sky share of the screen | 50%, 45%, 40.5%, 36.45%, 5% for levels 1–5, then none |
| Level length (to the cave) | 9,000 game px on level 1, +800 per level (16,200 on level 10) |
| Pearls per level | 9 (10 on level 10), in groups of three |
| Fish per level | 10 + the level number |
| Predators per level | 2 + level ÷ 3 of each sea creature; 2 + level ÷ 2 sea-bird flocks; 2 nets on level 10 |

## Decided (2026-11-30)

| # | Question | Decision |
|---|----------|----------|
| 1 | Does the level scroll on its own? | Yes. Swipes only move the squid up and down. |
| 2 | Can the player steer while boosting? | Yes: drag the held finger up or down. |
| 3 | Do energy and ink refill at the start of each level? | Yes, both start full. |
| 4 | Which defense comes first in a level? | Ink. |
| 5 | Ink is next but the squid has no ink? | Camouflage is used instead. |
| 6 | Can a stunned predator eat the squid? | No. |
| 7 | Which predators are there, and how do they differ? | Sea birds (levels 1–5, every level with sky; fastest, in groups, dive into the top third of the sea), dolphins (2–3, fast), seals (3–4, fast like dolphins), sharks (4–10, between whales and dolphins), killer whales (6–10, big and slow), and a fishing net (level 10, sinks at half the squid's speed, no defense works). All but the birds and the net chase a visible squid. _Amended 2026-12-01 (see #32, #33) and 2026-12-03 (net speed)._ |
| 8 | What does "Try Again" do? | It goes back to **level 1**, and the pearl total resets. |
| 9 | What happens when the player leaves the app? | The game freezes, then "Tap to continue" and a 3-2-1 countdown. |
| 10 | Are settings saved between sessions? | Yes. |
| 11 | Can players turn sound effects off? | Yes. Music and sound effects have separate toggles. |
| 12 | Desktop web controls? | Arrow keys only. The mouse just clicks menu buttons. _Amended 2026-12-01 (see #34)._ |
| 12a | Which keyboard keys? | Arrow keys only: Up/Down move, hold Right to boost, press Left to deploy a defense. |
| 13 | What does the "You Win" screen show? | The total number of pearls collected across all 10 levels. |
| 14 | Monetization model | Follow Flappy Bird: free, banner ads only, no in-app purchases. |
| 14a | Which screens show a banner ad? | Title, Level Complete, Game Over, and You Win. Never during a level or in settings. |
| 15 | Target age group | Follow Flappy Bird: a general all-ages audience, not directed at children. The blue blood is a cloud of vivid ultramarine that spreads, drifts and thins out like blood in water, gone within 3 seconds. Its blue isn't used anywhere else, and there's no gore. _Amended 2026-12-01._ |
| 16 | Is the intro a cutscene or interactive? | Interactive. It teaches the controls: swipe to wriggle, hold to push forward, tap the ink button to squirt ink and break free. _Amended 2026-12-01 (see #35)._ |
| 17 | Can the intro be skipped, and does "Try Again" replay it? | A "Skip" button skips it. "Try Again" goes straight to level 1 without it. |
| 18 | Where is "1/3 of the screen down" measured from? | From the waterline: sea birds reach the top third of the sea, not of the screen. _Amended 2026-12-01 (see #32)._ |
| 19 | Do sea birds aim at the squid? | Each bird dives toward where the squid was **on screen** when its dive began. The squid always sits at the same place across the screen, so a squid that holds still is hit and the player dodges by moving up or down. _Amended 2026-12-03._ |
| 20 | Do ink and camouflage work against sea birds? | Yes. |
| 21 | Is there a warning before the net drops? | **No.** The net just drops. |
| 22 | What does being caught in the net look like? | The squid is tangled (no blue blood), the net is reeled up to the surface and pulled aboard the same boat from the intro, then Game Over. |
| 23 | Does the water get darker with each level? | Yes. |
| 24 | Which ad networks, and does the web demo show ads? | AdMob for iOS and Android. The web demo has **no ads**: AdMob doesn't work on the web, so adding them isn't easy. |
| 25 | Which game engine? | **Godot 4 with GDScript.** GdUnit4 tests map one-to-one to the Gherkin scenarios. |
| 26 | Does the web demo include all 10 levels? | Yes, the full game. |
| 27 | How are scenarios that can't be automated handled? | Tag them `@manual`. The coverage check lists them as a release checklist and leaves them out of the total, so `--strict` can pass. |
| 28 | Are levels hand-built scenes or data? | **Data:** one `LevelDefinition` resource per level with hand-tuned spawn lists. Mockups of the screens and levels are made before any game code. |
| 29 | Is there CI? | Yes. A GitHub Action runs the GdUnit4 tests and the coverage check on every pull request. |
| 31 | How much sky does each level show? | Level 1 is half sky and half sea. Levels 2–4 each show 90% of the previous level's sky (45%, 40.5%, 36.45%). Level 5 shows a thin strip (5%). Levels 6–10 show none. |
| 32 | Where do sea birds' dives stop? | At the top third of the **sea**, measured from the waterline down to the bottom of the screen. With half the screen as sky, a limit of the top third of the screen would never reach the water. |
| 33 | Which levels have sea birds? | Every level that shows sky: levels 1–5. They're added to levels 3, 4 and 5 alongside the predators already there. |
| 34 | Does the mouse control the squid in a desktop browser? | **No.** Desktop uses the arrow keys only, and the mouse just clicks menu buttons. Mouse controls added too much complexity: moving and boosting both started with press-and-hold, and boosting and defending at the same time needed two buttons. The keyboard does all of it, including defending while boosting. |
| 35 | How does a touch screen player defend? | **An on-screen defense button**, which replaces the double tap. The HUD's defense indicator becomes the button. One tap is quicker than two, can't be confused with a swipe or hold, and lets one thumb boost while the other defends. Holding the button never boosts. On desktop the button is display-only and shows the Left arrow key. |
| 36 | Which side is the defense button on? | **The player's choice.** On first launch, touch screen players are asked "Which hand do you tap with?" (after any ad consent prompt). The button goes in that bottom corner and the energy and ink meters move to the other. Saved, and changeable in Settings. Desktop doesn't ask. |
| 37 | How does a swipe move the squid, and how is it told apart from a hold? | The squid follows the finger's vertical drag (a longer swipe moves it further). A touch becomes a boost only if the finger stays within 20 px for 0.3 s. If it moves further first, it's a swipe until the finger lifts. Once a boost starts, dragging steers. |
| 38 | Does the squid have to line up with the cave mouth? | **No.** The cave is a rock face as tall as the sea with a small mouth. Touching the rock anywhere ends the level. The squid then does a loop and swims into the mouth, and Level Complete appears once it has disappeared. _Amended 2026-12-01._ |
| 39 | Does ink only stun predators that are close when it's squirted? | **No.** The ink cloud stays where it was squirted for 3 s, and any predator that swims into it is stunned too. Each cloud stuns a predator once, so one can't stay frozen in it. |
| 40 | What style is the music? | **Title:** playful and gentle. **Levels 1–4:** playful adventure (bouncy, catchy). **Levels 5–10:** tense and mysterious (low drone, heartbeat, echoing plucks), a darker track for the deep. Composed by `tools/generate_audio.py`. |
| 41 | What is the app ID on Android and iOS? | **`dev.jaycovega.pearlhunter`**, the owner's domain `jaycovega.dev` reversed. Both stores make it permanent once the app is published. |
| 42 | Does the game have analytics? | **Yes, PostHog, on iOS, Android and the web.** Each device gets a random anonymous ID, and the game sends `first_open` (the first launch only), `app_opened`, `dive_started` (Play or Try Again: one play) and `level_started` with the level number. No other player details are sent, and there's no consent prompt. Sending is off in debug builds and while no PostHog key is set. |
