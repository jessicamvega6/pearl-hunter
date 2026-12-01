extends Node2D
## A shark: chases a visible squid within sight range at 1.1x the squid's
## normal speed, so a boosting squid can outrun it. Placeholder art matching
## the mockups, drawn facing left and flipped when it swims right.
## Spec: features/predators.feature

const BODY := Color("#7C8E9C")
const BELLY := Color("#C7D2DB")
const GILLS := Color("#5C6E7C")
const EYE := Color("#0E1318")

## Shown on Game Over: "Eaten by a shark".
var display_name := "a shark"
var speed := Tuning.SHARK_SPEED
var sight_range := Tuning.SHARK_SIGHT_RANGE
var velocity := Vector2.ZERO


## The part of the body that eats the squid, in the parent's coordinates.
func hitbox() -> Rect2:
	return Rect2(position - Tuning.SHARK_HIT_SIZE / 2.0, Tuning.SHARK_HIT_SIZE)


func step(delta: float, squid_position: Vector2, squid_visible: bool) -> void:
	velocity = Chase.velocity(position, squid_position, squid_visible, speed, sight_range)
	position += velocity * delta
	if absf(velocity.x) > 1.0:
		scale.x = -1.0 if velocity.x > 0.0 else 1.0


func is_hunting(squid_position: Vector2, squid_visible: bool) -> bool:
	return Chase.is_hunting(position, squid_position, squid_visible, sight_range)


func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(-92, 0), Vector2(-70, -18), Vector2(10, -22),
		Vector2(60, -8), Vector2(92, -30), Vector2(84, -2), Vector2(94, 24), Vector2(60, 8),
		Vector2(10, 22), Vector2(-70, 18)]), BODY)
	draw_colored_polygon(PackedVector2Array([Vector2(-20, -18), Vector2(0, -44), Vector2(12, -18)]), BODY)
	draw_colored_polygon(PackedVector2Array([Vector2(-86, 4), Vector2(-50, 14), Vector2(10, 15),
		Vector2(50, 6), Vector2(10, 10), Vector2(-50, 9)]), BELLY)
	for x in [-50.0, -44.0, -38.0]:
		draw_line(Vector2(x, -6), Vector2(x - 2, 4), GILLS, 2.0)
	draw_circle(Vector2(-70, -4), 3.2, EYE)
