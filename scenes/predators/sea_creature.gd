extends Node2D
## A sea creature that hunts the squid: a shark, dolphin, seal or killer
## whale. Each drifts toward the squid's side until the squid is visible and
## within its sight range, then swims straight at it (see Chase). Ink stuns
## it, with "?" symbols. Drawn facing left and flipped when it swims right.
## Spec: features/predators.feature

const QUESTION := Color("#FFD27A")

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
	# Each kind's texture faces left; the node flips when it swims right.
	Art.draw(self, kind)
	if _stunned:
		# Undo the left/right flip so the "?" symbols always read the right way.
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(scale.x, 1.0))
		var top := -body_size.y / 2.0 - 18.0
		var font := ThemeDB.fallback_font
		for mark in [[Vector2(-40, top), 34], [Vector2(-8, top - 14), 28], [Vector2(22, top + 2), 24]]:
			draw_string(font, mark[0], "?", HORIZONTAL_ALIGNMENT_LEFT, -1, mark[1], QUESTION)

