extends Node2D
## Placeholder scenery that scrolls with the world, so forward motion is
## visible before pearls, fish and predators exist. Replaced in Phase 5.

const LENGTH := 20000.0
const BUBBLE := Color(1, 1, 1, 0.18)
const ROCK := Color(0, 0, 0, 0.18)

var waterline_y := 0.0:
	set(value):
		waterline_y = value
		queue_redraw()


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in int(LENGTH / 90.0):
		var x := i * 90.0 + rng.randf_range(0.0, 60.0)
		var y := rng.randf_range(waterline_y + 20.0, 690.0)
		draw_circle(Vector2(x, y), rng.randf_range(3.0, 7.0), BUBBLE)
	for i in int(LENGTH / 400.0):
		var x := i * 400.0 + rng.randf_range(0.0, 200.0)
		draw_circle(Vector2(x, 740.0), rng.randf_range(40.0, 90.0), ROCK)
