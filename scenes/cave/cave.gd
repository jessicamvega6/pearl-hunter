extends Node2D
## The underwater cave at the end of a level. Its mouth is as tall as the
## sea, so the squid enters it at any height (decision 38). Placeholder art
## matching the Level 6 mockup: a rock wall with a dark opening and a faint
## glow inside. The node's x is where the mouth begins.

const ROCK := Color("#152B3F")
const DARK := Color("#020B14")
const GLOW := Color(1.0, 0.82, 0.48, 0.16)
const DEPTH := 900.0  # how far the cave reaches past its mouth

## The top of the sea; the cave starts here so it never pokes into the sky.
var waterline_y := 0.0:
	set(value):
		waterline_y = value
		queue_redraw()


## True once the squid's hitbox reaches the mouth.
func is_entered_by(squid_hitbox: Rect2) -> bool:
	return squid_hitbox.end.x >= position.x


func _draw() -> void:
	var top := waterline_y
	var height := 720.0 - top
	var mid := top + height * 0.5
	# The dark mouth, as tall as the sea, fading in from the open water.
	for i in 6:
		var x := i * 24.0
		draw_rect(Rect2(x, top, 24.0, height), Color(DARK, 0.3 + i * 0.14))
	draw_rect(Rect2(144.0, top, DEPTH, height), DARK)
	# A soft golden glow deep inside: rings that fade outwards.
	for i in 24:
		var r := height * (0.34 - i * 0.012)
		draw_circle(Vector2(360, mid), r, Color(GLOW, GLOW.a * 0.12))
	# Rocky overhang along the top and a rock floor along the bottom, so the
	# mouth reads as an arch.
	var overhang := PackedVector2Array([Vector2(-30, top), Vector2(DEPTH, top),
		Vector2(DEPTH, top + 70.0), Vector2(260, top + 60.0), Vector2(150, top + 48.0),
		Vector2(70, top + 64.0), Vector2(20, top + 40.0)])
	draw_colored_polygon(overhang, ROCK)
	var floor_rock := PackedVector2Array([Vector2(-50, 720), Vector2(-10, 690),
		Vector2(60, 676), Vector2(140, 688), Vector2(240, 668), Vector2(DEPTH, 662),
		Vector2(DEPTH, 720)])
	draw_colored_polygon(floor_rock, ROCK)
