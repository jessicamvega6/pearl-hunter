class_name CaveEntry
extends RefCounted
## Spec: features/pearls_and_levels.feature
## The little celebration after the squid touches the cave rock: a loop (the
## squid swells at the top, with sparkles streaming off it), then a
## swim into the cave mouth while it shrinks and fades, then a short pause
## before Level Complete. `sample(t)` says where the squid is at time `t`
## seconds into the animation.
##
## The loop starts with the squid at its right-most point, so it never goes
## through the rock. It goes up first, then back, down and round to the start.

var start: Vector2
var mouth: Vector2
var radius: float

var _center: Vector2


## `top` and `bottom` are the highest and lowest the squid may go; the loop
## shrinks to fit when the squid is close to either.
func _init(start_position: Vector2, mouth_position: Vector2, top: float, bottom: float) -> void:
	start = start_position
	mouth = mouth_position
	radius = clampf(minf(start.y - top, bottom - start.y), 20.0, Tuning.CAVE_LOOP_RADIUS)
	_center = start - Vector2(radius, 0)


static func duration() -> float:
	return Tuning.CAVE_LOOP_SECONDS + Tuning.CAVE_SWIM_IN_SECONDS + Tuning.CAVE_PAUSE_SECONDS


func is_done(t: float) -> bool:
	return t >= duration()


## Returns {position, rotation, scale, alpha, looping} for time `t`.
func sample(t: float) -> Dictionary:
	if t < Tuning.CAVE_LOOP_SECONDS:
		var phi := -TAU * smoothstep(0.0, 1.0, t / Tuning.CAVE_LOOP_SECONDS)
		var velocity := Vector2(sin(phi), -cos(phi))
		return {
			position = _center + radius * Vector2(cos(phi), sin(phi)),
			rotation = velocity.angle(),
			scale = 1.0 + Tuning.CAVE_LOOP_POP * sin(PI * t / Tuning.CAVE_LOOP_SECONDS),
			alpha = 1.0,
			looping = true,
		}
	var u := clampf((t - Tuning.CAVE_LOOP_SECONDS) / Tuning.CAVE_SWIM_IN_SECONDS, 0.0, 1.0)
	var heading := (mouth - start).angle()
	return {
		position = start.lerp(mouth, ease(u, 2.0)),
		rotation = lerp_angle(-PI / 2.0, heading, minf(1.0, u * 3.0)),
		scale = lerpf(1.0, 0.5, u),
		alpha = 1.0 - smoothstep(0.4, 1.0, u),
		looping = false,
	}
