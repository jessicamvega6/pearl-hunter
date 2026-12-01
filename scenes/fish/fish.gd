extends Node2D
## A small fish the squid can eat. Placeholder art drawn in code, matching
## the mockups. It bobs gently in place; only the drawing moves, never the
## hitbox.

const SIZE := Vector2(30, 18)
const BODY := Color("#FFC93C")
const EYE := Color("#14213D")

var _time := randf() * TAU


## The area that counts as touching the fish, in the parent's coordinates.
func hitbox() -> Rect2:
	return Rect2(position - SIZE / 2.0, SIZE)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var bob := Vector2(0, sin(_time * 3.0) * 3.0)
	# Faces left, swimming toward the squid.
	draw_set_transform(bob)
	var body := PackedVector2Array()
	for i in 16:
		var t := TAU * i / 16.0
		body.append(Vector2(cos(t) * 11.0 - 3.0, sin(t) * 7.0))
	draw_colored_polygon(body, BODY)
	draw_colored_polygon(PackedVector2Array([Vector2(6, 0), Vector2(15, -8), Vector2(15, 8)]), BODY)
	draw_circle(Vector2(-8, -1.5), 2.0, EYE)
