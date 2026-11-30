# Blog Notes: Building a Mobile Game with Spec-Driven Development

Running log of the process, decisions, and lessons learned. Written as raw material for a blog post.

---

## 2026-11-30 — Kickoff

**Started:** Monday, November 30, 2026
- 2:18 PM CST: project folder created
- 4:33 PM CST: first session describing the game and writing the spec

**Goal:** Build a mobile game using spec-driven development (SDD).

**Approach:**
1. Describe the game idea in plain language.
2. Turn that description into Gherkin specs (Given / When / Then) — one `.feature` file per area of the game.
3. Use the specs as the source of truth for implementation and tests.

**Why Gherkin?**
- Forces each behavior to be concrete and testable before any code exists.
- Readable by non-programmers, so the spec doubles as a design document.
- Scenarios can later be wired to automated tests (e.g. Cucumber-style runners).

**Starting state:** Empty project folder (`codingProjects/games`). No engine or framework chosen yet.

### Open questions
- Which engine/framework? (to be decided after the spec is drafted)
- ~~Target platforms: iOS, Android, or both?~~ Decided: iOS, Android, and web, all in landscape.

---

## 2026-11-30: From an idea to a Gherkin spec

**The pitch:** *Pearl Hunter*. A squid swims through underwater levels, collects shiny pearls, and tries to reach the underwater cave at the end of each level. It's a side-scrolling platformer inspired by classic platformers. The squid eats small fish to refuel, and killer whales and dolphins try to eat it.

**What I described:**
- Controls: swipe up or down to move, a long hold to boost (it uses energy, which fish refill), and a double tap for a defense. Defenses alternate between **ink** (stuns a predator, which shows "?" symbols) and **camouflage** (90% invisible, can't be eaten).
- Progression: 10 levels. A 3-pearl rating is based on the share of the level's pearls collected (1/3, 2/3, all).
- Screens: the title screen ("Pearl Hunter"), Game Over, and Settings (music and haptics). There's deliberately **no pause** and **no saved progress**.
- Platforms: iOS, Android, and web, all in landscape.
- When the squid is eaten, the game shows **blue blood**. Fun fact for the post: squid blood really is blue. It uses copper-based hemocyanin instead of iron-based hemoglobin.

**How the spec is organized:** 8 `.feature` files in `features/`, one per area of the game: movement, energy and feeding, defenses, predators, pearls and levels, screens and settings, audio and haptics, and platform.

**Lesson: writing the spec showed what the idea left out.** The description felt complete, but turning it into Given/When/Then exposed **15 open questions**. Every Then step needs a concrete outcome, so nothing can stay vague. Examples:
- "Platformer" plus "swipe up/down" plus "hold to boost" means the level probably scrolls on its own, like an endless runner. That's a different game from one where the player controls forward movement.
- One finger can't hold for a boost and swipe at the same time. Can you dodge while boosting?
- "No pause" sounds simple until a phone call interrupts the game.
- "No saving progress" raises a question: do settings count as progress?
- What happens when the next defense in the cycle is ink but the squid is out of ink?

I tagged these scenarios `@needs-decision` and listed every assumption in `OPEN_QUESTIONS.md`, so the spec still reads as a whole while the gaps stay visible.

**Lesson: use Scenario Outlines for the numbers.** The pearl rating and the defense cooldown are both math. Writing them as example tables made the edge cases concrete. For example, with 10 pearls in a level, does 3 pearls earn a 1-pearl rating? (No: 3/10 is less than 1/3.) Design note: keep pearl counts a multiple of 3 so the thresholds are clean.

### Design discussion: the exponential defense cooldown

Original idea: defenses alternate, with an exponential cooldown "if used within 10 seconds of each other."

Proposal written into the spec:
- Base cooldown is 3 s, and it doubles for each defense used within 10 s of the previous one.
- **Interesting side effect:** if the 10 s window is measured from the previous *deployment*, the cooldown limits itself. It goes 3, then 6, then 12 s, and by the time a 12 s cooldown ends, more than 10 s have passed, so the streak resets. You get escalation without a hard cap and without the player ever being locked out for long.
- If the window were measured from when the cooldown *ends*, the cooldown could grow forever, and we'd need an explicit cap.
- Remaining design tension: strict alternation means a player in danger can't choose camouflage when the cycle says ink. That could feel unfair, or it could be a fun skill to master. Playtesting will tell.

### Design discussion: monetization

Constraints that shape the choice: only 10 levels, no saved progress, no accounts, and a web version.

| Option | Fit | Notes |
|--------|-----|-------|
| Paid upfront ($0.99–$2.99) | OK | Simplest to build, but it's hard to get downloads for an unknown paid game. |
| Free, with an optional rewarded ad for a "second chance" after being eaten | **Good** | Fits the Game Over moment naturally. Players choose to watch, so it doesn't feel pushy. |
| Ads between levels (interstitials) | Poor | Interrupts a short game. Players tend to dislike them. |
| In-app purchases (remove ads, squid skins) | Later | A purchase must survive reinstalling even without saved progress, so the game needs a "Restore Purchases" button. Apple requires one. |
| Web game portals with built-in ad SDKs and revenue sharing | Good for web | The portal brings the audience and the ads. |

Leaning toward: free, with a rewarded "second chance" revive (once per level), plus a portal release for web. If the game targets kids, ad networks have extra child-directed rules, so the target audience needs to be decided first.

---

## 2026-11-30: First round of decisions

I went through `OPEN_QUESTIONS.md` and answered 12 of the 15 questions. Most of my assumed defaults were accepted as-is. The ones I changed are the interesting part of the story:

- **"Try Again" sends you back to level 1.** There's one life for all 10 levels and no saved progress. This changes the game a lot: it's now closer to a roguelike "one run" game than a level-by-level game. It also makes the rewarded "second chance" ad more valuable, because losing at level 9 costs much more.
- **Separate toggles for music and sound effects.** My first description only mentioned music. Writing scenarios like "sound effects still play when music is off" made it obvious that players expect both toggles.
- **Mouse *and* keyboard on desktop web.** A double click is awkward on a keyboard, so the spec proposes: Up/W and Down/S to move, hold Space to boost, and E to deploy a defense.
- **The "You Win" screen shows the total pearls collected,** not a combined star rating. A raw count of pearls feels more like a treasure haul.

**Process note:** going through the questions as a table was fast. I pasted the table back with answers filled in, and the spec was updated from it. Each decision removed one `@needs-decision` tag. Watching the tags disappear is a nice progress bar for the spec.

### How age affects the blue blood

I asked why the target age group affects how graphic the death effect can be. In short:

1. **Store age ratings come from a questionnaire.** Apple has its own questionnaire. Google Play uses IARC, which produces ESRB ratings in the US and PEGI ratings in Europe. All of them ask about violence and blood, how realistic it is, and how often it happens.
   - Rough guide: mild cartoon violence with no blood usually stays in the youngest rating. Any blood or gore tends to push the rating up, more so if it looks realistic or lingers on screen.
   - Non-realistic blood (blue, on a cartoon squid) and quick, stylized effects are usually rated more leniently than realistic red blood. The exact result depends on the questionnaire answers, though.
2. **Kids' store programs have their own rules.** Apple's Kids category and Google Play's Families program expect content suitable for that age band, and they're stricter about ads.
3. **Ads and privacy rules change.** If the game is aimed at children (under 13 in the US under COPPA), ads must be non-personalized and come from ad networks approved for kids' apps. Purchases and outside links need a parental gate. That lowers ad revenue and adds work.

**Design levers to keep the game all-ages:** make the death a quick cartoon "chomp" with a puff of blue ink-like particles that fades out. Avoid lingering pools of blood or body parts. A pun like "Calamari'd!" on the Game Over screen keeps the tone light.


## 2026-11-30: Borrowing Flappy Bird's model for age and money

For the last two big decisions, I looked at Flappy Bird (2013). It's a famously simple, famously hard one-life arcade game, and Pearl Hunter has drifted toward the same loop now that "Try Again" sends you back to level 1.

What I learned about Flappy Bird:
- It had essentially **no marketing**. It sat in obscurity for months, then went viral through social media and YouTube, mostly because players shared how frustratingly hard it was.
- It was listed as a **free, casual arcade game** with a simple pitch: tap to flap and get through the pipes.
- It targeted a **general, all-ages audience** with retro cartoon art. It wasn't a "kids' game," and it had no blood.
- It made money with **banner ads only**. There were no in-app purchases.

**Decision: copy that model.**
- **Age:** general audience, not directed at children. That avoids the extra ad and privacy rules for kids' apps. To keep the rating low, the blue blood is a brief cartoon particle splash that fades within a second, with no gore.
- **Money:** free, banner ads, no in-app purchases (so no "Remove Ads" and no "Restore Purchases" button).
- **Ad placement:** banners appear on the title, Level Complete, Game Over, and You Win screens, never during a level. In a landscape game every pixel of height matters, and an ad during play would hide predators.
- **Ad rules I learned about:** banners mustn't sit right next to buttons (accidental taps break ad network policies). Regions like the EU require an ad consent prompt on first launch. The game also has to keep working when an ad can't load, for example when the device is offline.

**Interesting reversal:** Claude's first recommendation was a rewarded "watch an ad for a second chance" revive. Following Flappy Bird means no revive, so every death really is final. That's simpler to build and arguably truer to the one-life tension.

New spec file: `features/monetization.feature`.


## 2026-11-30: Keyboard controls use only the arrow keys

Desktop web controls use only the four arrow keys:
- **Up / Down:** move the squid.
- **Hold Right:** boost. Pushing "forward" to go faster feels natural in a game that scrolls to the right.
- **Press Left:** deploy the next defense. On touch a defense needs a double tap so it isn't triggered by accident, but a dedicated key doesn't have that problem, so a single press is enough.

The proposal had been W/S, Space, and E. Using only the arrow keys means the whole game can be played with one hand on one cluster of keys, which fits a simple Flappy Bird-style arcade game.


## 2026-11-30: A journey from the surface to the deep

The game now has a story and a shape:
- **Intro:** the squid breaks free from a fishing boat's net at the surface.
- **Levels 1 to 10** each go deeper. Level 1 is at the surface with the sky in view, the sky is barely in frame by level 3, and from level 4 on the squid is fully underwater.
- **The ending mirrors the start:** on level 10 the humans drop a net again. The game begins and ends with a net, and the cave at the bottom is the squid's final escape.

**The predator roster:**

| Predator | Levels | How it behaves |
|---|---|---|
| Sea birds | 1–2 | Fastest. Arrive in groups and dive from the sky, but only into the top third of the screen. |
| Dolphins | 2–3 | Fast. Chase a visible squid. |
| Seals | 3–4 | As fast as dolphins. Chase. |
| Sharks | 4–10 | Speed between killer whales and dolphins. Chase. |
| Killer whales | 6–10 | Big body, slow. Chase. |
| Fishing net | 10 | Falls as fast as a sea bird dives. **No defense works.** |

**Design notes:**
- **The predators tell the story of depth.** Animals that live at the surface (birds, then dolphins and seals) give way to deep-water hunters (sharks, then killer whales). The setting explains the difficulty curve.
- **Each predator tests a different skill.** Birds are dodged by staying deep, since the top third of the screen is their zone. Fast chasers are handled with defenses. Killer whales are slow but huge, so they test where you position the squid. The net cancels everything you've learned: defenses don't work, so the only answer is to move.
- **Level 5 has only sharks.** That could be a breather level in the middle of the game, before killer whales arrive at level 6.
- **Spec technique: test the order, not the numbers.** The speed scenarios state relationships ("a killer whale is slower than a shark") instead of exact values. The exact speeds live in a placeholder table that can be tuned during playtesting without breaking the spec.
- **Fairness question raised by the spec:** an obstacle no defense can stop needs a warning, or players will feel cheated. The spec proposes a net shadow before it drops.


## 2026-11-30: The intro becomes the tutorial

**The intro now teaches the controls.** Instead of a cutscene, the net escape is a three-step tutorial, and each control helps the squid break free:
1. "Swipe up and down to wriggle": the net loosens.
2. "Hold to push forward": the squid pushes against the net and it tears.
3. "Double tap to squirt ink": the squid bursts free, and level 1 begins.

Each step waits until the player has actually tried the control. On desktop the prompts show the mouse and arrow-key versions instead. A **Skip** button skips the intro, and "Try Again" goes straight to level 1 without it.

**The net comes back.** Being caught on level 10 now finishes the story arc: the squid is tangled (no blue blood), the net is reeled up to the surface, and it's pulled aboard **the same fishing boat from the intro**. Then Game Over. The squid ends up right where it started.

The net drops with no warning.

## 2026-11-30: Banner ads, and how ads actually get on screen

**Decided:** banner ads appear at the bottom of the title, Level Complete, Game Over, and You Win screens. They never appear during a level or in settings. That was the last open question, so **the spec has no `@needs-decision` tags left.**

**What I learned about getting ads to display:** a game doesn't host ads itself. You join an **ad network**, add its code library (SDK) to the game, and the SDK fetches and shows ads in the spaces you set aside. The network pays you for the impressions.
- **iOS and Android:** Google AdMob is the most common choice for banners. You register the app, create a banner "ad unit," and put that unit's ID in the game. During development you must use **test ads**. Clicking your own live ads can get the account banned.
- **Web:** AdMob doesn't serve ads to websites. The usual routes are Google AdSense (which can be hard to get approved for a site that's only a game) or releasing on web game portals that provide their own ad SDK and share revenue.
- **Paperwork:**
  - A privacy consent prompt for players in places like the EU. AdMob offers a ready-made one.
  - Apple's tracking permission prompt if ads are personalized.
  - Privacy disclosures in both app stores.
  - An `app-ads.txt` file on a developer website that confirms which ad networks are allowed to sell ads for the game.
- **Engine choice matters:** how you add the AdMob SDK depends on the game engine, so ad support is now one of the criteria for choosing it.


## 2026-11-30: Choosing a game engine

**What the engine has to handle (taken straight from the spec):**
- iOS, Android, **and** web from one codebase, in landscape
- A 2D side-scroller
- Touch gestures (swipe, long hold, double tap) plus mouse and arrow keys
- Haptics, music and sound effects, and saved settings
- AdMob banners on mobile, and an ad SDK for web portals
- **A way to run the Gherkin `.feature` files as automated tests.** This is the whole point of spec-driven development.

**Candidates compared:**

| | Phaser + Capacitor (TypeScript) | Godot | Unity | Flutter + Flame |
|---|---|---|---|---|
| Web | Built for it | Supported, but large downloads and some mobile-browser quirks | Heavy on mobile browsers | Supported |
| iOS and Android | Wrapped with Capacitor | Native export | Native export | Native |
| AdMob banners | Community Capacitor plugin | Community plugins | Official plugin | Official plugin |
| Running Gherkin specs | **Cucumber.js runs the `.feature` files directly** | Limited tools | Reqnroll (.NET) | flutter_gherkin |
| Language | TypeScript (JavaScript) | GDScript or C# | C# | Dart |
| Fit for a small 2D game | Great | Great | Overkill | Good |

**Leaning toward: Phaser + TypeScript + Capacitor.**
- **The specs become tests with almost no glue.** Cucumber.js reads the existing `.feature` files as they are. If the game's rules (cooldowns, pearl ratings, energy, predator speeds) are written as plain TypeScript, separate from the Phaser drawing code, the specs can test them in milliseconds without opening a browser.
- **Web is the native platform,** and web portal ad SDKs are JavaScript.
- **One codebase:** Capacitor wraps the web game as iOS and Android apps and adds plugins for haptics and AdMob.
- **Familiar territory** for someone who already works in JavaScript and React.

**Trade-off:** on phones, the game runs inside a web view instead of a native engine. That's fine for a 2D sprite game, but it's worth testing on an older Android phone early.


**What if spec-driven development weren't a factor?** I asked whether the engine choice would change without SDD. It would get much closer. Phaser's biggest edge, running the `.feature` files directly with Cucumber.js, disappears. Then **Godot** becomes the strongest choice for a 2D game. Its visual editor, built-in tile maps, animation tools, and particle effects (ink clouds, blue blood) make it much faster to design 10 handcrafted levels. Without SDD, the decision comes down to two questions:
1. **How important is the web version?** If it matters as much as the mobile apps, Phaser still wins.
2. **Do I want a visual editor for building levels?** If yes, Godot wins.

So the SDD requirement is what tips the balance toward Phaser.


**Decided: mobile apps first, web as a demo.** The web version is only a playable demo to embed in this blog post. The iOS and Android apps are the real product. That changes the engine decision:
- Phaser's edge on the web stops mattering much. Godot's web export is good enough for a demo, and sites like itch.io host Godot web builds that can be embedded in a blog for free.
- Godot exports native iOS and Android apps, with built-in vibration support and no web view in between.
- Its visual editor makes building 10 handcrafted levels easier.

**Keeping the spec-driven approach in Godot:** the `.feature` files stay the source of truth. Each scenario gets a matching automated test with the same name, written with the GdUnit4 testing tool, and a small script checks that no scenario is missing its test. It's less automatic than Cucumber, which runs the Gherkin directly, but the spec still drives the work.


**Final decisions:**
- **Engine: Godot 4 with GDScript.**
- **The web demo is the full game,** all 10 levels.
- **The web demo has no ads.** AdMob doesn't work in browsers, and other web ad options would take real extra work for a demo.

### Setting up the tools (macOS, Apple Silicon)

What I already had: Homebrew, Git, VS Code, Xcode 26.2, Android Studio with the Android SDK, and Java (JDK) 17, the version Godot 4's Android builds need.

What I still needed:

| Tool | Why | Cost |
|---|---|---|
| Godot 4 editor (the standard build, not the .NET/C# one) | The engine | Free |
| Godot export templates | Turn the project into iOS, Android, and web builds | Free |
| GdUnit4 (installed from Godot's built-in asset library) | Tests for each Gherkin scenario | Free |
| godot-tools extension for VS Code | Editing GDScript in VS Code | Free |
| Apple Developer Program | Publish to the App Store (testing on my own iPhone works with a free Apple ID) | $99/year |
| Google Play Console | Publish to Google Play | $25 one-time |
| AdMob account + a community Godot AdMob plugin | Banner ads in the apps | Free |
| itch.io account | Hosts the web demo and gives an embed for the blog | Free |


## 2026-11-30: Project setup and the first passing specs

**Setup:**
- Godot 4.7.2 installed with Homebrew, and a git repository started.
- `project.godot` is configured for **landscape** (both directions) with the **Compatibility renderer**, the best choice for web and older phones. The "keep height" stretch mode means every screen shows the full height of the level, which a scenario in `platform.feature` requires.
- **GdUnit4 v6.2.3** (it supports Godot 4.7) is added under `addons/`.
- A placeholder title screen that just says "Pearl Hunter."

**The bridge between Gherkin and Godot:** since Godot can't run `.feature` files directly, I used a naming convention:
- `features/defenses.feature` → `tests/features/test_defenses.gd`
- `Scenario: The first defense in a level is ink` → `func test_the_first_defense_in_a_level_is_ink()`
- A **Scenario Outline** becomes one parameterized test, and its Examples table is copied in as `test_parameters`.

A ~90-line Python script (`tools/check_spec_coverage.py`) reads every `.feature` file and lists scenarios that don't have a test yet. It also flags tests that don't match any scenario, which catches a scenario that was renamed in the spec but not in the tests. `tools/run_tests.sh` runs the tests and then the coverage check.

**Design choice: keep the rules separate from the engine.** The first code is in `src/rules/` and is plain GDScript with no scenes or nodes:
- `PearlRating.for_level(collected, total)` uses integer math (`collected * 3 / total`), so floating-point rounding can never decide whether 6 of 9 pearls counts as two-thirds.
- `DefenseSystem` handles the ink/camouflage alternation, ink charges, and the doubling cooldown. The current time is passed in as a number, so tests can jump forward 10 seconds instantly instead of waiting.
- `Tuning` collects every placeholder number in one file, ready for playtesting.

**First results:** 24 test cases pass in **42 ms**. They cover 7 scenarios, including every row of the pearl rating and cooldown example tables.

**Coverage: 7 of 110 scenarios tested (6%).** Seeing the spec's full size in one number is useful. The spec has grown to 110 scenarios across 10 feature files, and this report will track progress from here.

**Gotcha:** GdUnit4 refuses to run in headless mode unless you add `--ignoreHeadlessMode`. That's fine for pure-rule tests, which don't need real input events.


## 2026-11-30: A guardrail for running several Claude sessions at once

I often have more than one Claude Code session open on this repo. Some run in their own git worktrees, but others share the main checkout. That is risky: if one session runs `git checkout other-branch` while another session has edits in progress, those edits either come along to the wrong branch or block the switch. Either way, nobody asked me first.

**The fix: a Claude Code hook.** Hooks are shell commands that Claude Code runs at set points, and a `PreToolUse` hook runs before every tool call and can stop it. Mine has two parts:
- `.claude/settings.json` registers the hook for every Bash command.
- `.claude/hooks/guard-branch-switch.sh` checks whether the command is `git checkout` or `git switch`, then runs `git status --porcelain` in the folder the command targets.

If the working tree has uncommitted or untracked changes, the hook returns `"permissionDecision": "ask"`. Claude Code then pauses and shows me a prompt listing the changed files, and I decide whether the switch goes ahead. A clean tree switches without a prompt. `git checkout -- file` is ignored too, because it only restores files and doesn't change the branch.

**Why it's worth having:**
- **Work doesn't get lost or tangled.** A half-finished change can't quietly end up on the wrong branch or get mixed into another session's commit.
- **It's enforced, not just remembered.** I could write "ask before switching branches" in instructions, but a session can forget or misjudge an instruction. A hook runs every time, outside the model's control.
- **It asks instead of refusing.** Creating a feature branch with changes in progress is often exactly what I want, so the hook asks me rather than blocking. It costs one click when the switch is fine and saves real work when it isn't.
- **It travels with the repo.** The settings file and script are committed, so every session working on this project gets the same guardrail without any setup.

**Gotcha:** on macOS, BSD `sed` doesn't turn `\n` in a replacement into a newline, so my first draft's way of splitting `a && b` into separate commands would have failed silently. I switched to `awk`'s `gsub`, which handles it correctly.
