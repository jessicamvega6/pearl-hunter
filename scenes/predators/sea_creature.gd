extends Node2D
## A sea creature that hunts the squid: a shark, dolphin, seal or killer
## whale. Each drifts toward the squid's side until the squid is visible and
## within its sight range, then swims straight at it (see Chase). Ink stuns
## it, with "?" symbols. Placeholder art matching the mockups, drawn facing
## left and flipped when it swims right.
## Spec: features/predators.feature

const QUESTION := Color("#FFD27A")
const EYE := Color("#0E1318")

## Each kind's name (for Game Over), speed, sight range and body size.
const KINDS := {
	"shark": {"name": "a shark", "speed": Tuning.SHARK_SPEED,
		"sight": Tuning.SHARK_SIGHT_RANGE, "body": Tuning.SHARK_HIT_SIZE},
	"dolphin": {"name": "a dolphin", "speed": Tuning.DOLPHIN_SPEED,
		"sight": Tuning.DOLPHIN_SIGHT_RANGE, "body": Tuning.DOLPHIN_HIT_SIZE},
	"seal": {"name": "a seal", "speed": Tuning.SEAL_SPEED,
		"sight": Tuning.SEAL_SIGHT_RANGE, "body": Tuning.SEAL_HIT_SIZE},
	"killer_whale": {"name": "a killer whale", "speed": Tuning.KILLER_WHALE_SPEED,
		"sight": Tuning.KILLER_WHALE_SIGHT_RANGE, "body": Tuning.KILLER_WHALE_HIT_SIZE},
}

@export_enum("shark", "dolphin", "seal", "killer_whale") var kind := "shark":
	set(value):
		kind = value
		_configure()
		queue_redraw()

## Shown on Game Over: "Eaten by a shark".
var display_name := "a shark"
var speed := Tuning.SHARK_SPEED
var sight_range := Tuning.SHARK_SIGHT_RANGE
var body_size := Tuning.SHARK_HIT_SIZE
var velocity := Vector2.ZERO
## Ink stuns the creature until this time (the level's `elapsed` clock).
var stunned_until := -INF
var _stunned := false


func _configure() -> void:
	var config: Dictionary = KINDS[kind]
	display_name = config.name
	speed = config.speed
	sight_range = config.sight
	body_size = config.body


## The part of the body that eats the squid, in the parent's coordinates.
func hitbox() -> Rect2:
	return Rect2(position - body_size / 2.0, body_size)


## Ink: the creature stops and can't eat the squid until `until`.
func stun(until: float) -> void:
	stunned_until = maxf(stunned_until, until)


func is_stunned(now: float) -> bool:
	return now < stunned_until


## True while the "?" symbols show.
func shows_question_marks() -> bool:
	return _stunned


func is_hunting(squid_position: Vector2, squid_visible: bool) -> bool:
	return Chase.is_hunting(position, squid_position, squid_visible, sight_range)


func step(delta: float, squid_position: Vector2, squid_visible: bool, now: float) -> void:
	var stunned := is_stunned(now)
	if stunned != _stunned:
		_stunned = stunned
		queue_redraw()
	if stunned:
		velocity = Vector2.ZERO
		return
	velocity = Chase.velocity(position, squid_position, squid_visible, speed, sight_range)
	position += velocity * delta
	if absf(velocity.x) > 1.0:
		scale.x = -1.0 if velocity.x > 0.0 else 1.0


func _draw() -> void:
	match kind:
		"shark":
			_draw_shark()
		"dolphin":
			_draw_dolphin()
		"seal":
			_draw_seal()
		"killer_whale":
			_draw_killer_whale()
	if _stunned:
		# Undo the left/right flip so the "?" symbols always read the right way.
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(scale.x, 1.0))
		var top := -body_size.y / 2.0 - 18.0
		var font := ThemeDB.fallback_font
		for mark in [[Vector2(-40, top), 34], [Vector2(-8, top - 14), 28], [Vector2(22, top + 2), 24]]:
			draw_string(font, mark[0], "?", HORIZONTAL_ALIGNMENT_LEFT, -1, mark[1], QUESTION)


func _poly(points: Array, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array(points), color)


func _draw_shark() -> void:
	var body := Color("#7C8E9C")
	_poly([Vector2(-92, 0), Vector2(-70, -18), Vector2(10, -22), Vector2(60, -8), Vector2(92, -30),
		Vector2(84, -2), Vector2(94, 24), Vector2(60, 8), Vector2(10, 22), Vector2(-70, 18)], body)
	_poly([Vector2(-20, -18), Vector2(0, -44), Vector2(12, -18)], body)
	_poly([Vector2(-86, 4), Vector2(-50, 14), Vector2(10, 15), Vector2(50, 6), Vector2(10, 10),
		Vector2(-50, 9)], Color("#C7D2DB"))
	for x in [-50.0, -44.0, -38.0]:
		draw_line(Vector2(x, -6), Vector2(x - 2, 4), Color("#5C6E7C"), 2.0)
	draw_circle(Vector2(-70, -4), 3.2, EYE)


func _draw_dolphin() -> void:
	var body := Color("#4F6D8F")
	_poly([Vector2(-88, 5), Vector2(-70, -12), Vector2(-30, -19), Vector2(10, -20), Vector2(50, -9),
		Vector2(86, -27), Vector2(78, 1), Vector2(90, 27), Vector2(50, 13), Vector2(10, 22),
		Vector2(-30, 20), Vector2(-70, 15)], body)
	_poly([Vector2(-88, 5), Vector2(-102, 7), Vector2(-88, 11)], body)
	_poly([Vector2(-14, -15), Vector2(-8, -33), Vector2(4, -41), Vector2(20, -43), Vector2(10, -33),
		Vector2(6, -23), Vector2(10, -13)], body)
	_poly([Vector2(-82, 9), Vector2(-50, 17), Vector2(10, 19), Vector2(46, 11), Vector2(10, 15),
		Vector2(-50, 13)], Color("#A9C1D6"))
	_poly([Vector2(-30, 13), Vector2(-26, 23), Vector2(-16, 29), Vector2(-6, 29), Vector2(-12, 23),
		Vector2(-14, 13)], Color("#3E5A78"))
	draw_circle(Vector2(-70, 1), 3.0, EYE)


func _draw_seal() -> void:
	var body := Color("#7A6352")
	var spot := Color("#5E4B3E")
	_poly([Vector2(-81, 2), Vector2(-76, -14), Vector2(-55, -22), Vector2(-25, -24), Vector2(15, -22),
		Vector2(45, -12), Vector2(61, -2), Vector2(83, -14), Vector2(77, 4), Vector2(85, 22),
		Vector2(59, 12), Vector2(35, 22), Vector2(-5, 26), Vector2(-35, 24), Vector2(-61, 21),
		Vector2(-78, 14)], body)
	_poly([Vector2(-71, 10), Vector2(-45, 20), Vector2(5, 22), Vector2(45, 14), Vector2(5, 18),
		Vector2(-45, 18)], Color("#B49E8A"))
	_poly([Vector2(-35, 18), Vector2(-39, 30), Vector2(-31, 38), Vector2(-19, 38), Vector2(-23, 30),
		Vector2(-21, 18)], Color("#665244"))
	for at in [Vector2(-31, -12), Vector2(-5, -16), Vector2(15, -6), Vector2(-15, 2)]:
		draw_circle(at, 2.6, spot)
	draw_circle(Vector2(-63, -6), 4.0, EYE)
	draw_circle(Vector2(-62, -7), 1.2, Color.WHITE)
	draw_circle(Vector2(-78, 3), 3.5, Color("#2A211D"))
	for w in [Vector2(-91, 1), Vector2(-91, 7), Vector2(-88, 12)]:
		draw_line(Vector2(-75, 5), w, Color("#E8DCCF"), 1.4)


func _draw_killer_whale() -> void:
	var body := Color("#0E1318")
	var white := Color("#F4F6F8")
	_poly([Vector2(-170, 5), Vector2(-150, -28), Vector2(-90, -40), Vector2(-30, -42), Vector2(30, -36),
		Vector2(80, -20), Vector2(150, -55), Vector2(140, 0), Vector2(168, 45), Vector2(85, 20),
		Vector2(20, 42), Vector2(-60, 45), Vector2(-140, 30)], body)
	_poly([Vector2(-30, -38), Vector2(-10, -84), Vector2(16, -34)], body)
	_poly([Vector2(-158, 17), Vector2(-120, 35), Vector2(-40, 39), Vector2(25, 26), Vector2(-40, 23),
		Vector2(-120, 23)], white)
	var patch := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16.0
		patch.append(Vector2(-114 + cos(a) * 20.0, -9 + sin(a) * 8.0))
	draw_colored_polygon(patch, white)
