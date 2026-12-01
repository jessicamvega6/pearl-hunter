extends Node2D
## A pearl to collect. Placeholder art drawn in code, matching the mockups:
## a white sphere with a soft glow and a highlight.

const RADIUS := 14.0
const GLOW := Color(1, 1, 1, 0.18)
const SHELL := Color("#F4EEE3")
const SHADE := Color("#C9BDA8")
const SHINE := Color("#FFFFFF")


## The area that counts as touching the pearl, in the parent's coordinates.
func hitbox() -> Rect2:
	return Rect2(position - Vector2(RADIUS, RADIUS), Vector2(RADIUS, RADIUS) * 2.0)


func _draw() -> void:
	draw_circle(Vector2.ZERO, RADIUS + 8.0, GLOW)
	draw_circle(Vector2.ZERO, RADIUS, SHADE)
	draw_circle(Vector2(-2, -2), RADIUS - 3.0, SHELL)
	draw_circle(Vector2(-5, -5), RADIUS * 0.3, SHINE)
