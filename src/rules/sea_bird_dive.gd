class_name SeaBirdDive
extends RefCounted
## Spec: features/predators.feature (sea birds)
## One sea bird's dive, worked out in screen positions. The squid always sits
## at the same place across the screen and only moves up and down, so "where
## the squid was when the dive began" is a spot on screen: a squid that holds
## still gets hit, and the player dodges by moving up or down.
##
## The bird glides in the sky until the squid is close enough behind it, then
## dives once toward that spot, never deeper than the top third of the sea,
## then flies straight back up to its height in the sky. It never chases.

enum State { GLIDING, DIVING, RETURNING, DONE }

var state := State.GLIDING
## The bird's position on screen while it dives or returns.
var position := Vector2.ZERO
var target := Vector2.ZERO
## The bird's height in the sky, which it returns to.
var sky_y: float
## How far ahead of the squid (on screen) the bird is when it starts its dive.
var dive_ahead: float


func _init(start_sky_y: float, ahead: float) -> void:
	sky_y = start_sky_y
	dive_ahead = ahead


## The deepest a sea bird can reach: a third of the way from the waterline to
## the bottom of the screen.
static func reach_y(waterline_y: float, screen_height: float = 720.0) -> float:
	return waterline_y + (screen_height - waterline_y) / 3.0


static func speed() -> float:
	return Tuning.SEA_BIRD_DIVE_SPEED * Tuning.NORMAL_SWIM_SPEED


## True once the squid is close enough behind the bird for it to dive.
func should_dive(bird_on_screen: Vector2, squid_on_screen: Vector2, squid_visible: bool) -> bool:
	return state == State.GLIDING and squid_visible \
		and bird_on_screen.x - squid_on_screen.x <= dive_ahead


## Starts the dive from the bird's spot on screen toward the squid's spot,
## kept within reach.
func start_dive(bird_on_screen: Vector2, squid_on_screen: Vector2, waterline_y: float) -> void:
	state = State.DIVING
	position = bird_on_screen
	target = Vector2(squid_on_screen.x, minf(squid_on_screen.y, reach_y(waterline_y)))


## Abandons the dive (after an ink stun): the bird flies straight up from
## where it is to its height in the sky, without going after the squid.
func give_up() -> void:
	if is_flying():
		state = State.RETURNING
		target = Vector2(position.x, target.y)


func is_flying() -> bool:
	return state == State.DIVING or state == State.RETURNING


## Moves the bird along its dive or climb; returns its velocity on screen.
func step(delta: float) -> Vector2:
	if not is_flying():
		return Vector2.ZERO
	var goal := target if state == State.DIVING else Vector2(target.x, sky_y)
	var before := position
	position = position.move_toward(goal, speed() * delta)
	if position.is_equal_approx(goal):
		state = State.RETURNING if state == State.DIVING else State.DONE
	return (position - before) / delta if delta > 0.0 else Vector2.ZERO
