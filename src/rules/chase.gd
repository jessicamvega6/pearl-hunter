class_name Chase
extends RefCounted
## Spec: features/predators.feature (sea creatures hunt a visible squid)
## How a sea creature moves: it drifts toward the squid's side of the level
## until the squid is visible and within sight range, then swims straight at
## it. Speeds are multiples of the squid's normal speed (see Tuning).


## Returns the predator's velocity in game px per second.
static func velocity(predator: Vector2, squid: Vector2, squid_visible: bool,
		speed: float, sight_range: float) -> Vector2:
	if squid_visible and predator.distance_to(squid) <= sight_range:
		return (squid - predator).normalized() * speed * Tuning.NORMAL_SWIM_SPEED
	return Vector2.LEFT * Tuning.PREDATOR_DRIFT_SPEED * Tuning.NORMAL_SWIM_SPEED


static func is_hunting(predator: Vector2, squid: Vector2, squid_visible: bool,
		sight_range: float) -> bool:
	return squid_visible and predator.distance_to(squid) <= sight_range
