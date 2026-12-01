extends Node2D
## A shark: chases a visible squid within sight range at 1.1x the squid's
## normal speed, so a boosting squid can outrun it. Placeholder art matching
## the mockups, drawn facing left and flipped when it swims right.
## Spec: features/predators.feature

const BODY := Color("#7C8E9C")
const BELLY := Color("#C7D2DB")
const GILLS := Color("#5C6E7C")
const EYE := Color("#0E1318")
const QUESTION := Color("#FFD27A")

## Shown on Game Over: "Eaten by a shark".
var display_name := "a shark"
var speed := Tuning.SHARK_SPEED
var sight_range := Tuning.SHARK_SIGHT_RANGE
var velocity := Vector2.ZERO
## Ink stuns the shark until this time (the level's `elapsed` clock).
var stunned_until := -INF
var _stunned := false


## The part of the body that eats the squid, in the parent's coordinates.
func hitbox() -> Rect2:
	return Rect2(position - Tuning.SHARK_HIT_SIZE / 2.0, Tuning.SHARK_HIT_SIZE)


## Ink: the shark stops and can't eat the squid until `until`.
func stun(until: float) -> void:
	stunned_until = maxf(stunned_until, until)


func is_stunned(now: float) -> bool:
	return now < stunned_until


## True while the "?" symbols show.
func shows_question_marks() -> bool:
	return _stunned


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


func is_hunting(squid_position: Vector2, squid_visible: bool) -> bool:
	return Chase.is_hunting(position, squid_position, squid_visible, sight_range)


func _draw() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(-92, 0), Vector2(-70, -18), Vector2(10, -22),
		Vector2(60, -8), Vector2(92, -30), Vector2(84, -2), Vector2(94, 24), Vector2(60, 8),
		Vector2(10, 22), Vector2(-70, 18)]), BODY)
	draw_colored_polygon(PackedVector2Array([Vector2(-20, -18), Vector2(0, -44), Vector2(12, -18)]), BODY)
	draw_colored_polygon(PackedVector2Array([Vector2(-86, 4), Vector2(-50, 14), Vector2(10, 15),
		Vector2(50, 6), Vector2(10, 10), Vector2(-50, 9)]), BELLY)
	for x in [-50.0, -44.0, -38.0]:
		draw_line(Vector2(x, -6), Vector2(x - 2, 4), GILLS, 2.0)
	draw_circle(Vector2(-70, -4), 3.2, EYE)
	if _stunned:
		# Undo the left/right flip so the "?" symbols always read the right way.
		draw_set_transform(Vector2.ZERO, 0.0, Vector2(scale.x, 1.0))
		var font := ThemeDB.fallback_font
		for mark in [[Vector2(-40, -52), 34], [Vector2(-8, -66), 28], [Vector2(22, -50), 24]]:
			draw_string(font, mark[0], "?", HORIZONTAL_ALIGNMENT_LEFT, -1, mark[1], QUESTION)
