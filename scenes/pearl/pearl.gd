extends Node2D
## A pearl to collect: an iridescent sphere with a soft glow and a highlight.

const RADIUS := 14.0


## The area that counts as touching the pearl, in the parent's coordinates.
func hitbox() -> Rect2:
	return Rect2(position - Vector2(RADIUS, RADIUS), Vector2(RADIUS, RADIUS) * 2.0)


func _draw() -> void:
	Art.draw(self, "pearl")
