extends Node2D
## Scenery that scrolls with the world: clouds in the sky, bubbles, kelp and
## rocks along the seabed, and glowing specks on the deep levels (see
## DepthLook). The same seed every time, so a level always looks the same.

const LENGTH := 20000.0
const ROCK := Color(0, 0, 0, 0.22)
const ROCK_LINE := Color(0, 0, 0, 0.3)
const SPECK := Color("#7CF5C8")
## Clouds only fit in a sky at least this tall.
const CLOUD_MIN_SKY := 100.0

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
## Kelp darkens with the water the deeper the level.
var kelp_tint := Color.WHITE:
	set(value):
		kelp_tint = value
		queue_redraw()


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	_draw_clouds()
	# Bubbles: thin rings with a glint, catching less light in the deep.
	for i in int(LENGTH / 90.0):
		var x := i * 90.0 + rng.randf_range(0.0, 60.0)
		var y := rng.randf_range(waterline_y + 20.0, 690.0)
		var r := rng.randf_range(3.0, 7.0)
		draw_circle(Vector2(x, y), r, Color(1, 1, 1, bubble_alpha * 0.5))
		draw_arc(Vector2(x, y), r, 0.0, TAU, 16, Color(1, 1, 1, minf(1.0, bubble_alpha * 3.0)), 1.5, true)
		draw_circle(Vector2(x - r * 0.35, y - r * 0.35), r * 0.3, Color(1, 1, 1, minf(1.0, bubble_alpha * 4.0)))
	# Seabed rocks, with kelp growing between them.
	for i in int(LENGTH / 400.0):
		var x := i * 400.0 + rng.randf_range(0.0, 200.0)
		var r := rng.randf_range(40.0, 90.0)
		draw_circle(Vector2(x, 740.0), r, ROCK)
		draw_arc(Vector2(x, 740.0), r, PI, TAU, 24, ROCK_LINE, 3.0, true)
		var size := rng.randf_range(0.55, 1.0)
		draw_set_transform(Vector2(x + 180.0, 724.0), 0.0, Vector2.ONE * size)
		Art.draw(self, "kelp", Vector2.ZERO, kelp_tint)
		draw_set_transform(Vector2.ZERO)
	var glow := RandomNumberGenerator.new()
	glow.seed = 11
	for i in int(LENGTH / 1280.0 * glow_specks):
		var at := Vector2(glow.randf_range(0.0, LENGTH), glow.randf_range(waterline_y + 10.0, 700.0))
		var r := glow.randf_range(1.4, 2.6)
		draw_circle(at, r * 3.0, Color(SPECK, 0.08))
		draw_circle(at, r, Color(SPECK, glow.randf_range(0.35, 0.65)))


## Puffy clouds across the sky, sized to fit it, when there's room.
func _draw_clouds() -> void:
	if waterline_y < CLOUD_MIN_SKY:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var size := clampf(waterline_y / 400.0, 0.45, 0.9)
	for i in int(LENGTH / 700.0):
		var at := Vector2(i * 700.0 + rng.randf_range(0.0, 300.0), waterline_y * rng.randf_range(0.2, 0.42))
		draw_set_transform(at, 0.0, Vector2.ONE * size * rng.randf_range(0.8, 1.15))
		Art.draw(self, "cloud")
	draw_set_transform(Vector2.ZERO)
