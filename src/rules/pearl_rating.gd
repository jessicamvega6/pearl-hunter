class_name PearlRating
extends RefCounted
## Spec: features/pearls_and_levels.feature
## The rating is the number of full thirds of a level's pearls collected (0 to 3).

const MAX_RATING := 3


static func for_level(collected: int, total: int) -> int:
	if total <= 0:
		return 0
	var clamped := clampi(collected, 0, total)
	# Integer math avoids float rounding at the 1/3 and 2/3 thresholds.
	return (clamped * MAX_RATING) / total
