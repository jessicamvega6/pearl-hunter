extends Node2D
## One of the squid's family on the You Win screen: a body from the final art
## with eight arms and two tentacles drawn and moved in code (see SquidArms).
## The node sits at the squid's head. Rotation 0 swims right, mantle first;
## -90 degrees hovers upright with the arms hanging down.
## Spec: features/story_and_depth.feature

## The body art: "squid_body", "mate_body" or "baby_peach" and the like.
@export var body := "squid_body"
@export var baby := false
@export var arm_color := Color("#FFC9D6")
@export var line_color := Color("#5A2A4A")

## The pose (see SquidArms.points), set by the reunion as it plays.
var trail := 0.0
var curl := 0.0
var sweep := 0.0
var reach := NAN
## Seconds of arm movement so far, and how fast it runs (fast when flailing).
var time := 0.0
var speed := 1.0
## Holding a pearl in its arms, at hold_point().
var holding := false
## Where a held pearl is, in the squid's own coordinates (when not in its arms).
var pearl_at := Vector2.ZERO
var pearl_in_arms := true

## Each squid's arms are out of step with the others'.
var _offset := 0.0


func _ready() -> void:
	_offset = float(hash(body) % 1000) / 100.0


func advance(delta: float) -> void:
	time += delta * speed
	queue_redraw()


## The joints of every arm, in this node's coordinates.
func arms() -> Array[PackedVector2Array]:
	var found: Array[PackedVector2Array] = []
	for arm in SquidArms.COUNT:
		found.append(SquidArms.points(arm, time + _offset, baby, trail, curl, sweep, reach))
	return found


## The arms' tips on screen (in the parent's coordinates).
func arm_tips() -> Array[Vector2]:
	var found: Array[Vector2] = []
	for arm in arms():
		found.append(transform * arm[arm.size() - 1])
	return found


## Where a pearl held in curled arms sits: among the arms, below the head.
func hold_point() -> Vector2:
	return Vector2(-80.0 if baby else -110.0, 0.0)


## Where its pearl is, in the parent's coordinates.
func pearl_position() -> Vector2:
	return transform * (hold_point() if pearl_in_arms else pearl_at)


func _draw() -> void:
	var limbs := arms()
	var width := 6.0 if baby else 7.0
	# The outline first, then the fill, so the arms read as one soft shape.
	for pass_outline in [true, false]:
		for arm in limbs.size():
			var joints := limbs[arm]
			var tentacle := SquidArms.is_tentacle(arm)
			var start := width * (0.72 if tentacle else 1.0)
			for i in joints.size() - 1:
				var taper := 1.0 - float(i) / (joints.size() - 1) * (0.55 if tentacle else 0.7)
				var w := start * taper + (5.0 if pass_outline else 0.0)
				var color := line_color if pass_outline else arm_color
				draw_line(joints[i], joints[i + 1], color, w)
				draw_circle(joints[i + 1], w / 2.0, color)
			if tentacle:
				_draw_club(joints, pass_outline)
	if holding and pearl_in_arms:
		_draw_pearl(hold_point())
	Art.draw(self, body)
	if holding and not pearl_in_arms:
		_draw_pearl(pearl_at)


## The tentacle's club: a flattened oval at its tip.
func _draw_club(joints: PackedVector2Array, outline: bool) -> void:
	var tip := joints[joints.size() - 1]
	var angle := (tip - joints[joints.size() - 2]).angle()
	var size := 0.7 if baby else 1.0
	draw_set_transform(tip, angle, Vector2(1.0, 0.46) * size)
	draw_circle(Vector2.ZERO, 13.0 + (3.0 if outline else 0.0), line_color if outline else arm_color)
	draw_set_transform(Vector2.ZERO)


func _draw_pearl(at: Vector2) -> void:
	draw_set_transform(at, -rotation, Vector2.ONE * 1.3 / maxf(scale.x, 0.01) * 0.6)
	Art.draw(self, "pearl")
	draw_set_transform(Vector2.ZERO)
