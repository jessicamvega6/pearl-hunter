class_name Headland
extends RefCounted
## The granite headland with the lighthouse: above the cave on levels with
## sky, and beside the boat at the end of the net reel-up.

const GRANITE := Color("#9AA6B4")       # the headland above the water, in sunlight
const GRANITE_SHADE := Color("#6F7C8C")
const GRANITE_RIM := Color("#CBD4DE")
const GRANITE_LINE := Color("#26303C")
const WET_ROCK := Color("#4A5563")       # the band just above the waterline
const GRASS := Color("#4FBF6E")
const GRASS_SHADE := Color("#2F9A55")


## Draws the headland on `canvas`, its seaward face at x = 0 and reaching
## `depth` to the right: a sunlit granite cliff rising from `waterline` to a
## grassy top at `peak`, with the lighthouse on its highest point (230 px in),
## a sunlit rim on the seaward face and a wet, darker band where the sea meets it.
static func draw(canvas: CanvasItem, waterline: float, peak: float, depth: float) -> void:
	var rise := waterline - peak
	var outline := [Vector2(-14, waterline), Vector2(6, waterline - rise * 0.25),
		Vector2(-2, waterline - rise * 0.45), Vector2(22, waterline - rise * 0.62),
		Vector2(40, waterline - rise * 0.8), Vector2(78, peak + 14.0), Vector2(120, peak + 2.0),
		Vector2(170, peak + 10.0), Vector2(230, peak), Vector2(300, peak + 8.0),
		Vector2(380, peak - 4.0), Vector2(470, peak + 6.0), Vector2(depth, peak + 6.0)]
	var cliff := PackedVector2Array(outline)
	cliff.append(Vector2(depth, waterline))
	canvas.draw_colored_polygon(cliff, GRANITE)
	# Shade on the lower, inland part of the cliff.
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(80, waterline),
		Vector2(110, waterline - rise * 0.5),
		Vector2(200, waterline - rise * 0.62), Vector2(depth, waterline - rise * 0.7),
		Vector2(depth, waterline)]), GRANITE_SHADE)
	# A few cracks.
	for crack in [[Vector2(60, peak + 50.0), Vector2(90, peak + 90.0)],
			[Vector2(160, peak + 40.0), Vector2(150, peak + 110.0)],
			[Vector2(260, peak + 70.0), Vector2(300, peak + 100.0)]]:
		if crack[1].y < waterline - 10.0:
			canvas.draw_line(crack[0], crack[1], GRANITE_LINE, 3.0)
	# Wet, darker rock just above the waterline.
	var wet := minf(22.0, rise * 0.25)
	canvas.draw_colored_polygon(PackedVector2Array([Vector2(-14, waterline), Vector2(-6, waterline - wet),
		Vector2(depth, waterline - wet), Vector2(depth, waterline)]), WET_ROCK)
	# Grass along the top, then the outline with a sunlit rim on the seaward face.
	var grass := PackedVector2Array()
	for i in range(5, outline.size()):
		grass.append(outline[i] + Vector2(0, -3))
	for i in range(outline.size() - 1, 4, -1):
		grass.append(outline[i] + Vector2(0, 12))
	canvas.draw_colored_polygon(grass, GRASS)
	var under := PackedVector2Array()
	for i in range(5, outline.size()):
		under.append(outline[i] + Vector2(0, 12))
	canvas.draw_polyline(under, GRASS_SHADE, 4.0, true)
	canvas.draw_polyline(PackedVector2Array(outline.slice(0, 6)), GRANITE_RIM, 8.0, true)
	canvas.draw_polyline(PackedVector2Array(outline), GRANITE_LINE, 4.0, true)
	# The lighthouse and keeper's hut stand on the highest point.
	Art.draw(canvas, "lighthouse", Vector2(230, peak + 2.0))
