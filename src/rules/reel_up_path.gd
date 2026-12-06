class_name ReelUpPath
extends RefCounted
## Spec: features/predators.feature (caught in the net)
## Where the camera is while the caught squid's net is reeled up past every
## level. The levels are stacked as one column of water, level 1 on top: the
## waterline is y = 0 and level n fills y = (n - 1) * BAND to n * BAND. The
## camera starts on level 10, rises to the surface in about half a second
## per level, then holds while the net is hauled up on the boat's crane.

const LEVELS := 10
## One level's height in the column: a full screen.
const BAND := 720.0
## The camera's top at the end: the waterline sits WATERLINE down the screen,
## as in the intro.
const END_TOP := -200.0
## Where the net's middle is held on screen while it rises.
const NET_SCREEN_Y := 380.0

## Seconds since the reel-up started.
var time := 0.0


static func rise_seconds() -> float:
	return Tuning.REEL_UP_LEVEL_SECONDS * LEVELS


static func total_seconds() -> float:
	return rise_seconds() + Tuning.REEL_UP_HAUL_SECONDS + Tuning.CAUGHT_BOAT_SECONDS


func advance(delta: float) -> void:
	time = minf(time + delta, total_seconds())


## Jumps to the end (the player tapped to skip).
func skip() -> void:
	time = total_seconds()


func is_rising() -> bool:
	return time < rise_seconds()


## 0 while rising, then 0 to 1 while the net is hauled up on the crane.
func haul_progress() -> float:
	return clampf((time - rise_seconds()) / Tuning.REEL_UP_HAUL_SECONDS, 0.0, 1.0)


func is_done() -> bool:
	return time >= total_seconds()


## The column y at the top of the screen. Starts with level 10 filling the
## screen, speeds up, and slows down again as it nears the surface.
func view_top() -> float:
	var start := (LEVELS - 1) * BAND
	var t := clampf(time / rise_seconds(), 0.0, 1.0)
	return lerpf(start, END_TOP, smoothstep(0.0, 1.0, t))


## The level the net is passing: the band its middle is in.
func level_shown() -> int:
	var y := view_top() + NET_SCREEN_Y
	return clampi(int(floor(y / BAND)) + 1, 1, LEVELS)


## How far through its level's band the net is, 0 at the bottom to 1 at the top.
func through_level() -> float:
	var y := view_top() + NET_SCREEN_Y
	return 1.0 - clampf(y / BAND - (level_shown() - 1), 0.0, 1.0)


## The column y of the top of level `n`'s band.
static func band_top(n: int) -> float:
	return (n - 1) * BAND


## The predators that watch from the sides of a level's band: its sea
## predators, without the sea birds (they're in the sky) or the net.
static func watcher_kinds(predator_set: Array) -> Array[String]:
	var kinds: Array[String] = []
	for kind in predator_set:
		if kind != "sea_bird" and kind != "fishing_net":
			kinds.append(kind)
	return kinds
