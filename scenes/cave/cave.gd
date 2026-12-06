extends Node2D
## The underwater cave at the end of a level: a rock face as tall as the sea
## with a small mouth. Touching the rock anywhere ends the level, and the
## squid then loops and swims into the mouth (decision 38). On levels with
## sky a granite headland with a lighthouse rises above the water (see
## Headland). The node's x is where the rock face begins. The squid is drawn in front of it and
## fades out as it swims inside.

## Underwater rock: [fill, shadow band, highlight, outline], seen through
## bright water on levels with sky and through the dark on deep levels.
const SKY_ROCK := [Color("#3A6280"), Color("#2A4D68"), Color("#6290B2"), Color("#0F2738")]
const DEEP_ROCK := [Color("#163A57"), Color("#0F2B42"), Color("#2E6A92"), Color("#071624")]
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
		Headland.draw(self, top, headland_top(), DEPTH)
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
