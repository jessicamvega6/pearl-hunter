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
const SUNLIT_ROCK := Color("#5E6D79")   # the headland above the water, in sunlight
const SUNLIT_RIM := Color("#8494A0")
const WET_ROCK := Color("#3A4A57")       # the band just above the waterline
const DEPTH := 4000.0            # how far the rock reaches past its face (past any screen edge)
const MOUTH_HALF_HEIGHT := 85.0  # the mouth is about 170 px tall
const MOUTH_HALF_WIDTH := 70.0   # and 140 px wide
const MOUTH_INSET := 26.0        # how far in from the face the mouth starts

## The top of the sea; the rock starts here so it never pokes into the sky.
var waterline_y := 0.0:
	set(value):
		waterline_y = value
		queue_redraw()


## On levels with sky, the rock rises out of the water as a headland, up to
## this height. Returns the waterline when there's no sky.
func headland_top() -> float:
	return waterline_y * 0.22 if waterline_y > 0.0 else 0.0


## True once the squid's hitbox touches the rock face, at any height.
func is_touched_by(squid_hitbox: Rect2) -> bool:
	return squid_hitbox.end.x >= position.x


## Where the squid swims to inside the mouth, in the parent's coordinates.
func mouth_target() -> Vector2:
	return position + Vector2(MOUTH_INSET + MOUTH_HALF_WIDTH + 18.0, _mouth_y() + 10.0)


func _mouth_y() -> float:
	return waterline_y + (720.0 - waterline_y) * 0.55


func _draw() -> void:
	var top := waterline_y
	var my := _mouth_y()
	var h := MOUTH_HALF_HEIGHT
	if top > 0.0:
		_draw_headland(top)
	# The rock face: a slightly jagged edge from the waterline to the seabed.
	var face := PackedVector2Array([Vector2(24, top), Vector2(DEPTH, top), Vector2(DEPTH, 720),
		Vector2(-6, 720), Vector2(8, 640), Vector2(-4, 560), Vector2(14, my + h + 30.0),
		Vector2(4, my + h), Vector2(4, my - h), Vector2(18, my - h - 40.0), Vector2(2, top + 140.0),
		Vector2(16, top + 60.0)])
	draw_colored_polygon(face, ROCK)
	draw_polyline(PackedVector2Array([Vector2(24, top), Vector2(16, top + 60.0),
		Vector2(2, top + 140.0), Vector2(18, my - h - 40.0), Vector2(4, my - h)]), ROCK_EDGE, 4.0)
	# The mouth: an uneven arched opening in the rock, closed in on all sides.
	var center := Vector2(MOUTH_INSET + MOUTH_HALF_WIDTH, my)
	draw_colored_polygon(_opening(center, 1.14), ROCK_EDGE)  # lighter rim
	# Dark inside, deepening toward the middle so it reads as a hollow.
	for i in 5:
		var shade := DARK.lerp(ROCK, 0.45 - i * 0.11)
		draw_colored_polygon(_opening(center + Vector2(i * 4.0, i * 3.0), 1.0 - i * 0.14), shade)
	# A faint golden glow deep inside.
	for i in 12:
		draw_circle(center + Vector2(18, 10), h * (0.45 - i * 0.035), Color(GLOW, 0.05))


## The rock above the water on levels with sky: a sunlit cliff rising from the
## waterline to a jagged top, with a highlighted rim and a wet, darker band
## where the sea meets it, so the cave doesn't end in a flat cut.
func _draw_headland(waterline: float) -> void:
	var peak := headland_top()
	var rise := waterline - peak
	var outline := [Vector2(-14, waterline), Vector2(6, waterline - rise * 0.25),
		Vector2(-2, waterline - rise * 0.45), Vector2(22, waterline - rise * 0.62),
		Vector2(40, waterline - rise * 0.8), Vector2(78, peak + 14.0), Vector2(120, peak + 2.0),
		Vector2(170, peak + 10.0), Vector2(230, peak), Vector2(300, peak + 8.0),
		Vector2(380, peak - 4.0), Vector2(470, peak + 6.0), Vector2(DEPTH, peak + 6.0)]
	var cliff := PackedVector2Array(outline)
	cliff.append(Vector2(DEPTH, waterline))
	draw_colored_polygon(cliff, SUNLIT_ROCK)
	# Sunlit rim along the top and the seaward face.
	draw_polyline(PackedVector2Array(outline), SUNLIT_RIM, 4.0, true)
	# A few cracks and ledges.
	for crack in [[Vector2(60, peak + 50.0), Vector2(90, peak + 90.0)],
			[Vector2(160, peak + 40.0), Vector2(150, peak + 110.0)],
			[Vector2(260, peak + 70.0), Vector2(300, peak + 100.0)]]:
		if crack[1].y < waterline - 10.0:
			draw_line(crack[0], crack[1], WET_ROCK, 3.0)
	# Wet, darker rock just above the waterline.
	var band := minf(26.0, rise * 0.3)
	draw_colored_polygon(PackedVector2Array([Vector2(-14, waterline), Vector2(-6, waterline - band),
		Vector2(DEPTH, waterline - band), Vector2(DEPTH, waterline)]), WET_ROCK)


## An uneven arch: taller than wide, flatter along the bottom, with a few bumps.
func _opening(center: Vector2, size: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var bumps := [1.0, 0.94, 1.04, 0.97, 1.02, 0.92, 1.0, 1.05, 0.95, 1.03, 0.98, 1.01]
	for i in 24:
		var a := TAU * i / 24.0
		var r: float = bumps[i % bumps.size()] * size
		var y := sin(a) * MOUTH_HALF_HEIGHT * r
		if y > 0.0:
			y *= 0.8  # flatter floor
		points.append(center + Vector2(cos(a) * MOUTH_HALF_WIDTH * r, y))
	return points
