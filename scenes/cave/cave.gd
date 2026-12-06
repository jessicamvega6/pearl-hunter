extends Node2D
## The underwater cave at the end of a level: a rock face as tall as the sea
## with a small mouth. Touching the rock anywhere ends the level, and the
## squid then loops and swims into the mouth (decision 38). On levels with
## sky a granite headland with a lighthouse rises above the water. The node's
## x is where the rock face begins. The squid is drawn in front of it and
## fades out as it swims inside.

## Underwater rock: [fill, shadow band, highlight, outline], seen through
## bright water on levels with sky and through the dark on deep levels.
const SKY_ROCK := [Color("#3A6280"), Color("#2A4D68"), Color("#6290B2"), Color("#0F2738")]
const DEEP_ROCK := [Color("#163A57"), Color("#0F2B42"), Color("#2E6A92"), Color("#071624")]
const GRANITE := Color("#9AA6B4")       # the headland above the water, in sunlight
const GRANITE_SHADE := Color("#6F7C8C")
const GRANITE_RIM := Color("#CBD4DE")
const GRANITE_LINE := Color("#26303C")
const WET_ROCK := Color("#4A5563")       # the band just above the waterline
const GRASS := Color("#4FBF6E")
const GRASS_SHADE := Color("#2F9A55")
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
	var rock: Array = SKY_ROCK if top > 0.0 else DEEP_ROCK
	if top > 0.0:
		_draw_headland(top)
	# The rock face: a slightly jagged edge from the waterline to the seabed.
	var edge := PackedVector2Array([Vector2(24, top), Vector2(16, top + 60.0), Vector2(2, top + 140.0),
		Vector2(18, my - h - 40.0), Vector2(4, my - h), Vector2(4, my + h), Vector2(14, my + h + 30.0),
		Vector2(-4, 560), Vector2(8, 640), Vector2(-6, 720)])
	var face := PackedVector2Array(edge)
	face.append(Vector2(DEPTH, 720))
	face.append(Vector2(DEPTH, top))
	draw_colored_polygon(face, rock[0])
	# A darker band further in, and a lit edge along the face.
	var band := PackedVector2Array()
	for p in edge:
		band.append(p + Vector2(260, 0))
	band.append(Vector2(DEPTH, 720))
	band.append(Vector2(DEPTH, top))
	draw_colored_polygon(band, rock[1])
	var lit := PackedVector2Array()
	for p in edge:
		lit.append(p + Vector2(10, 0))
	draw_polyline(lit, rock[2], 6.0, true)
	draw_polyline(edge, rock[3], 4.0, true)
	# The mouth: a rocky arch hung with kelp, glowing inside.
	var center := Vector2(MOUTH_INSET + MOUTH_HALF_WIDTH, my)
	Art.draw(self, "cave_mouth_sky" if top > 0.0 else "cave_mouth_deep", center)


## The rock above the water on levels with sky: a sunlit granite cliff rising
## from the waterline to a grassy top, with the lighthouse on its highest
## point, a sunlit rim on the seaward face and a wet, darker band where the
## sea meets it.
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
	draw_colored_polygon(cliff, GRANITE)
	# Shade on the lower, inland part of the cliff.
	draw_colored_polygon(PackedVector2Array([Vector2(80, waterline), Vector2(110, waterline - rise * 0.5),
		Vector2(200, waterline - rise * 0.62), Vector2(DEPTH, waterline - rise * 0.7),
		Vector2(DEPTH, waterline)]), GRANITE_SHADE)
	# A few cracks.
	for crack in [[Vector2(60, peak + 50.0), Vector2(90, peak + 90.0)],
			[Vector2(160, peak + 40.0), Vector2(150, peak + 110.0)],
			[Vector2(260, peak + 70.0), Vector2(300, peak + 100.0)]]:
		if crack[1].y < waterline - 10.0:
			draw_line(crack[0], crack[1], GRANITE_LINE, 3.0)
	# Wet, darker rock just above the waterline.
	var wet := minf(22.0, rise * 0.25)
	draw_colored_polygon(PackedVector2Array([Vector2(-14, waterline), Vector2(-6, waterline - wet),
		Vector2(DEPTH, waterline - wet), Vector2(DEPTH, waterline)]), WET_ROCK)
	# Grass along the top, then the outline with a sunlit rim on the seaward face.
	var grass := PackedVector2Array()
	for i in range(5, outline.size()):
		grass.append(outline[i] + Vector2(0, -3))
	for i in range(outline.size() - 1, 4, -1):
		grass.append(outline[i] + Vector2(0, 12))
	draw_colored_polygon(grass, GRASS)
	var under := PackedVector2Array()
	for i in range(5, outline.size()):
		under.append(outline[i] + Vector2(0, 12))
	draw_polyline(under, GRASS_SHADE, 4.0, true)
	draw_polyline(PackedVector2Array(outline.slice(0, 6)), GRANITE_RIM, 8.0, true)
	draw_polyline(PackedVector2Array(outline), GRANITE_LINE, 4.0, true)
	# The lighthouse and keeper's hut stand on the highest point.
	Art.draw(self, "lighthouse", Vector2(230, peak + 2.0))
