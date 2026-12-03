class_name DiveProgress
extends RefCounted
## Spec: features/pearls_and_levels.feature, features/screens_and_settings.feature
## One dive from level 1 toward the deep cave: which level the squid is on and
## how many pearls it has collected so far. It's never saved, so closing the
## game always starts over from level 1.

var level := 1
## Pearls from the levels already finished on this dive.
var pearl_total := 0


## Play, Try Again: back to level 1 with no pearls.
func start_over() -> void:
	level = 1
	pearl_total = 0


func is_final_level() -> bool:
	return level >= Levels.COUNT


## The squid reached the cave with `collected` pearls; they join the total.
func finish_level(collected: int) -> void:
	pearl_total += collected


## Next Level: moves on, unless this was the last level.
func advance() -> void:
	level = mini(level + 1, Levels.COUNT)
