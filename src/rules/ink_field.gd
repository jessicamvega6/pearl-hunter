class_name InkField
extends RefCounted
## Spec: features/defenses.feature
## One squirt of ink: a cloud INK_RANGE wide that stays where it was squirted
## for INK_CLOUD_SECONDS. Every predator inside it is stunned once: those
## there when it's squirted, and any that swim in later.

var center: Vector2
var ends_at: float

var _stunned := {}


func _init(cloud_center: Vector2, now: float) -> void:
	center = cloud_center
	ends_at = now + Tuning.INK_CLOUD_SECONDS


func is_active(now: float) -> bool:
	return now < ends_at


func contains(point: Vector2) -> bool:
	return point.distance_to(center) <= Tuning.INK_RANGE


## True if any part of `body` (a predator's hitbox) is in the cloud.
func touches(body: Rect2) -> bool:
	var nearest := center.clamp(body.position, body.end)
	return contains(nearest)


## Returns the predators this cloud should stun now: touching it, and not
## stunned by this cloud before. A predator with a `hitbox()` counts as
## touching when any part of it is in the cloud; otherwise its `position`.
func new_victims(predators: Array, now: float) -> Array:
	var victims := []
	if not is_active(now):
		return victims
	for predator in predators:
		var id: int = predator.get_instance_id()
		var inside: bool = touches(predator.hitbox()) if predator.has_method("hitbox") \
			else contains(predator.position)
		if not _stunned.has(id) and inside:
			_stunned[id] = true
			victims.append(predator)
	return victims
