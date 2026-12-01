extends Node2D
## The underwater cave at the end of a level: a rock face as tall as the sea
## with a small mouth. Touching the rock anywhere ends the level, and the
## squid then loops and swims into the mouth (decision 38). Placeholder art
## matching the Level 6 mockup. The node's x is where the rock face begins.
## The squid is drawn in front of it and fades out as it swims inside.

const ROCK := Color("#152B3F")
const ROCK_EDGE := Color("#1F3A52")
const DARK := Color("#020B14")
const GLOW := Color(1.0, 0.82, 0.48)
const DEPTH := 4000.0            # how far the rock reaches past its face (past any screen edge)
const MOUTH_HALF_HEIGHT := 85.0  # the mouth is 170 px tall
const MOUTH_INSET := 26.0        # how far in from the face the mouth starts

## The top of the sea; the rock starts here so it never pokes into the sky.
var waterline_y := 0.0:
	set(value):
		waterline_y = value
		queue_redraw()


## True once the squid's hitbox touches the rock face, at any height.
func is_touched_by(squid_hitbox: Rect2) -> bool:
	return squid_hitbox.end.x >= position.x


## Where the squid swims to inside the mouth, in the parent's coordinates.
func mouth_target() -> Vector2:
	return position + Vector2(MOUTH_INSET + 90.0, _mouth_y())


func _mouth_y() -> float:
	return waterline_y + (720.0 - waterline_y) * 0.55


func _draw() -> void:
	var top := waterline_y
	var my := _mouth_y()
	var h := MOUTH_HALF_HEIGHT
	# The rock face: a slightly jagged edge from the waterline to the seabed.
	var face := PackedVector2Array([Vector2(24, top), Vector2(DEPTH, top), Vector2(DEPTH, 720),
		Vector2(-6, 720), Vector2(8, 640), Vector2(-4, 560), Vector2(14, my + h + 30.0),
		Vector2(4, my + h), Vector2(4, my - h), Vector2(18, my - h - 40.0), Vector2(2, top + 140.0),
		Vector2(16, top + 60.0)])
	draw_colored_polygon(face, ROCK)
	draw_polyline(PackedVector2Array([Vector2(24, top), Vector2(16, top + 60.0),
		Vector2(2, top + 140.0), Vector2(18, my - h - 40.0), Vector2(4, my - h)]), ROCK_EDGE, 4.0)
	# The mouth: a dark tunnel with a rounded entrance.
	var mouth := PackedVector2Array()
	for i in 17:
		var a := PI / 2.0 + PI * i / 16.0
		mouth.append(Vector2(MOUTH_INSET + 40.0 + cos(a) * 40.0, my + sin(a) * h))
	mouth.append(Vector2(DEPTH, my - h * 0.8))
	mouth.append(Vector2(DEPTH, my + h * 0.8))
	draw_colored_polygon(mouth, DARK)
	# A faint golden glow far inside.
	for i in 16:
		draw_circle(Vector2(MOUTH_INSET + 220.0, my), h * (0.9 - i * 0.05), Color(GLOW, 0.035))
