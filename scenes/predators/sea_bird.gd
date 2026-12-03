extends Node2D
## A sea bird: glides in its flock until the squid is close behind it, then
## dives once at the squid's spot on screen, no deeper than the top third of
## the sea, and flies back up (see SeaBirdDive). While gliding it stays put in
## the world, so the scrolling brings it toward the squid; while diving and
## climbing it keeps pace with the screen. Placeholder art matching the Level 1
## mockup: white wings while gliding, a tucked white shape with an orange
## beak while diving.
## Spec: features/predators.feature

const WHITE := Color.WHITE
const BEAK := Color("#F2A33A")
const EYE := Color("#14213D")
const QUESTION := Color("#FFD27A")

var display_name := "a sea bird"
## The level's waterline, which sets how deep the bird can reach.
var waterline_y := 0.0
var dive: SeaBirdDive
var velocity := Vector2.ZERO
var stunned_until := -INF
var _stunned := false


func setup(start: Vector2, dive_ahead: float, waterline: float) -> void:
	position = start
	waterline_y = waterline
	dive = SeaBirdDive.new(start.y, dive_ahead)


func hitbox() -> Rect2:
	return Rect2(position - Tuning.SEA_BIRD_HIT_SIZE / 2.0, Tuning.SEA_BIRD_HIT_SIZE)


func stun(until: float) -> void:
	stunned_until = maxf(stunned_until, until)


func is_stunned(now: float) -> bool:
	return now < stunned_until


func shows_question_marks() -> bool:
	return _stunned


func is_diving() -> bool:
	return dive.state == SeaBirdDive.State.DIVING


func step(delta: float, squid_position: Vector2, squid_visible: bool, now: float) -> void:
	var stunned := is_stunned(now)
	if stunned != _stunned:
		_stunned = stunned
		queue_redraw()
	if stunned:
		velocity = Vector2.ZERO
		return
	# The squid is always SQUID_SCREEN_X across the screen, so its world x tells
	# us how far the world has scrolled.
	var scroll := Vector2(squid_position.x - Tuning.SQUID_SCREEN_X, 0)
	var squid_on_screen := squid_position - scroll
	if dive.should_dive(position - scroll, squid_on_screen, squid_visible):
		dive.start_dive(position - scroll, squid_on_screen, waterline_y)
	velocity = dive.step(delta)
	if dive.is_flying():
		position = dive.position + scroll
	queue_redraw()


func _draw() -> void:
	if is_diving() or (dive.state == SeaBirdDive.State.RETURNING and velocity.length() > 1.0):
		# Tucked wings, pointing the way it's flying.
		draw_set_transform(Vector2.ZERO, velocity.angle() if velocity.length() > 1.0 else PI / 2.0)
		draw_colored_polygon(PackedVector2Array([Vector2(14, 0), Vector2(-14, -9), Vector2(-6, 0),
			Vector2(-14, 9)]), WHITE)
		draw_colored_polygon(PackedVector2Array([Vector2(14, -2), Vector2(22, 0), Vector2(14, 2)]), BEAK)
		draw_circle(Vector2(8, -2), 1.8, EYE)
	else:
		# Gliding: an "M" of wings.
		draw_polyline(PackedVector2Array([Vector2(-24, 2), Vector2(-12, -10), Vector2(0, 0),
			Vector2(12, -10), Vector2(24, 2)]), WHITE, 4.0, true)
	if _stunned:
		draw_set_transform(Vector2.ZERO)
		var font := ThemeDB.fallback_font
		for mark in [[Vector2(-22, -18), 24], [Vector2(-2, -28), 20], [Vector2(16, -16), 18]]:
			draw_string(font, mark[0], "?", HORIZONTAL_ALIGNMENT_LEFT, -1, mark[1], QUESTION)
