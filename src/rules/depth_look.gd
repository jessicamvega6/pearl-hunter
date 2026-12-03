class_name DepthLook
extends RefCounted
## Spec: features/story_and_depth.feature ("Each level is deeper than the one
## before"). How deep a level feels, beyond its sky share and water colour
## (which live in its LevelDefinition): sunlight rays near the surface that
## fade as the squid goes down, glowing specks in the deep, and darker HUD
## backgrounds so the HUD stays readable in dark water.

const SHALLOW_HUD := Color(0.031, 0.094, 0.157, 0.72)
const DEEP_HUD := Color(0.0, 0.0, 0.0, 0.62)
const FIRST_GLOWING_LEVEL := 7


## Strength of the sunlight rays: full on level 1, gone by level 6.
static func light_rays(level: int) -> float:
	return clampf(1.0 - (level - 1) / 5.0, 0.0, 1.0)


## How many glowing specks drift in the water: none until level 7, then more
## each level.
static func glow_specks(level: int) -> int:
	return maxi(0, level - FIRST_GLOWING_LEVEL + 1) * 18


## Bubbles catch less light the deeper the squid goes.
static func bubble_alpha(level: int) -> float:
	return lerpf(0.2, 0.07, (clampi(level, 1, 10) - 1) / 9.0)


## Which level music plays: playful adventure near the surface ("shallow",
## levels 1-4), tense and mysterious in the deep ("deep", levels 5-10).
static func music(level: int) -> String:
	return "shallow" if level <= Tuning.LAST_PLAYFUL_MUSIC_LEVEL else "deep"


## The HUD's background: dark blue near the surface, near-black in the deep.
static func hud_backdrop(level: int) -> Color:
	return DEEP_HUD if level >= 8 else SHALLOW_HUD
