extends Node2D
## Placeholder scenery that scrolls with the world: bubbles, seabed rocks, and
## glowing specks on the deep levels (see DepthLook). Replaced in Phase 5.

const LENGTH := 20000.0
const ROCK := Color(0, 0, 0, 0.18)
const SPECK := Color("#7CF5C8")

var waterline_y := 0.0:
	set(value):
		waterline_y = value
		queue_redraw()
var bubble_alpha := 0.18:
	set(value):
		bubble_alpha = value
		queue_redraw()
## Glowing specks per 1280 px of level.
var glow_specks := 0:
	set(value):
		glow_specks = value
		queue_redraw()


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in int(LENGTH / 90.0):
		var x := i * 90.0 + rng.randf_range(0.0, 60.0)
		var y := rng.randf_range(waterline_y + 20.0, 690.0)
		draw_circle(Vector2(x, y), rng.randf_range(3.0, 7.0), Color(1, 1, 1, bubble_alpha))
	for i in int(LENGTH / 400.0):
		var x := i * 400.0 + rng.randf_range(0.0, 200.0)
		draw_circle(Vector2(x, 740.0), rng.randf_range(40.0, 90.0), ROCK)
	var glow := RandomNumberGenerator.new()
	glow.seed = 11
	for i in int(LENGTH / 1280.0 * glow_specks):
		var at := Vector2(glow.randf_range(0.0, LENGTH), glow.randf_range(waterline_y + 10.0, 700.0))
		var r := glow.randf_range(1.4, 2.6)
		draw_circle(at, r * 3.0, Color(SPECK, 0.08))
		draw_circle(at, r, Color(SPECK, glow.randf_range(0.35, 0.65)))
