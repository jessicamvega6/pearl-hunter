class_name NetDrop
extends RefCounted
## Spec: features/predators.feature (the fishing net on level 10)
## The fishing net's fall. It waits, unseen, above the water until the squid
## is FISHING_NET_DROP_AHEAD behind it; then it drops with no shadow or
## warning, falls to the seabed, rests, and is reeled back up out of sight.
## Nothing the squid does can slow or stop it.

enum State { WAITING, FALLING, RESTING, REELING, GONE }

var state := State.WAITING
## The net's centre x in the world, and the y of its top edge.
var x: float
var top: float
var _rest_left := 0.0


func _init(world_x: float) -> void:
	x = world_x
	top = -Tuning.FISHING_NET_SIZE.y - 20.0  # fully above the screen


func is_in_water() -> bool:
	return state == State.FALLING or state == State.RESTING or state == State.REELING


func bottom() -> float:
	return top + Tuning.FISHING_NET_SIZE.y


func rect() -> Rect2:
	return Rect2(Vector2(x - Tuning.FISHING_NET_SIZE.x / 2.0, top), Tuning.FISHING_NET_SIZE)


## Starts reeling up now, for example with the squid tangled inside.
func reel_in() -> void:
	state = State.REELING


func step(delta: float, squid_x: float, screen_height: float = 720.0) -> void:
	match state:
		State.WAITING:
			if x - squid_x <= Tuning.FISHING_NET_DROP_AHEAD:
				state = State.FALLING
		State.FALLING:
			top += Tuning.FISHING_NET_FALL_SPEED * Tuning.NORMAL_SWIM_SPEED * delta
			if bottom() >= screen_height:
				top = screen_height - Tuning.FISHING_NET_SIZE.y
				state = State.RESTING
				_rest_left = Tuning.FISHING_NET_REST_SECONDS
		State.RESTING:
			_rest_left -= delta
			if _rest_left <= 0.0:
				state = State.REELING
		State.REELING:
			top -= Tuning.FISHING_NET_REEL_SPEED * Tuning.NORMAL_SWIM_SPEED * delta
			if bottom() < 0.0:
				state = State.GONE
