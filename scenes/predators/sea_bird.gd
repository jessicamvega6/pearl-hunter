extends Node2D
## A sea bird: glides in its flock until the squid is close behind it, then
## dives once at the squid's spot on screen, no deeper than the top third of
## the sea, and flies back up (see SeaBirdDive). While gliding it stays put in
## the world, so the scrolling brings it toward the squid; while diving and
## climbing it keeps pace with the screen. Drawn gliding with its wings up,
## or diving with them swept back and speed streaks behind it, so the dive
## stands out against the pale sky near the horizon.
## Spec: features/predators.feature

const QUESTION := Color("#FFD27A")
const STREAK := Color("#2B3442", 0.45)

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
		# Wings swept back, beak pointing the way it's flying.
		draw_set_transform(Vector2.ZERO, velocity.angle() if velocity.length() > 1.0 else PI / 2.0)
		if velocity.length() > 1.0:
			for streak in [[-6.0, 26.0], [0.0, 36.0], [6.0, 24.0]]:
				draw_line(Vector2(-34, streak[0]), Vector2(-34 - streak[1], streak[0]), STREAK, 2.5, true)
		Art.draw(self, "sea_bird_dive")
	else:
		Art.draw(self, "sea_bird")
	if _stunned:
		draw_set_transform(Vector2.ZERO)
		var font := ThemeDB.fallback_font
		for mark in [[Vector2(-22, -18), 24], [Vector2(-2, -28), 20], [Vector2(16, -16), 18]]:
			draw_string(font, mark[0], "?", HORIZONTAL_ALIGNMENT_LEFT, -1, mark[1], QUESTION)
