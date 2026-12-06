extends Node2D
## A small fish the squid can eat. It bobs gently in place; only the
## drawing moves, never the hitbox.

const SIZE := Vector2(30, 18)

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
	Art.draw(self, "fish")
