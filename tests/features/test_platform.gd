extends GdUnitTestSuite
## Spec: features/platform.feature
## Test names must match scenario names (see tools/check_spec_coverage.py).
## The level runs the same way in a desktop browser; there the arrow keys
## and mouse events below are what the browser sends.

var _game: LevelHarness


func before_test() -> void:
	_game = LevelHarness.new(self)


func after_test() -> void:
	_game.dispose()


# Scenario Outline: Keyboard controls use the arrow keys
func test_keyboard_controls_use_the_arrow_keys(key_action: String, result: String, test_parameters := [
	["holds the Up arrow", "moves upward"],
	["holds the Down arrow", "moves downward"],
	["holds the Right arrow", "boosts"],
	["releases the Right arrow", "returns to normal speed"],
	["presses the Left arrow", "deploys the next defense"],
]) -> void:
	var start := _game.squid_y()

	match key_action:
		"holds the Up arrow":
			_game.key(KEY_UP, true)
			_game.wait(0.25)
		"holds the Down arrow":
			_game.key(KEY_DOWN, true)
			_game.wait(0.25)
		"holds the Right arrow":
			_game.key(KEY_RIGHT, true)
		"releases the Right arrow":
			_game.key(KEY_RIGHT, true)
			assert_bool(_game.is_boosting()).is_true()
			_game.key(KEY_RIGHT, false)
		"presses the Left arrow":
			_game.key(KEY_LEFT, true)
			_game.key(KEY_LEFT, false)

	match result:
		"moves upward":
			assert_float(_game.squid_y()).is_less(start)
		"moves downward":
			assert_float(_game.squid_y()).is_greater(start)
		"boosts":
			assert_bool(_game.is_boosting()).is_true()
			assert_float(_game.level.motion.forward_speed()).is_greater(Tuning.NORMAL_SWIM_SPEED)
		"returns to normal speed":
			assert_bool(_game.is_boosting()).is_false()
			assert_float(_game.level.motion.forward_speed()).is_equal(Tuning.NORMAL_SWIM_SPEED)
		"deploys the next defense":
			assert_int(_game.last_defense()).is_equal(DefenseSystem.Defense.INK)


# Scenario: The squid can defend while boosting with the keyboard
func test_the_squid_can_defend_while_boosting_with_the_keyboard() -> void:
	_game.key(KEY_RIGHT, true)
	assert_bool(_game.is_boosting()).is_true()

	_game.key(KEY_LEFT, true)
	_game.key(KEY_LEFT, false)

	assert_int(_game.last_defense()).is_equal(DefenseSystem.Defense.INK)
	assert_bool(_game.is_boosting()).is_true()


# Scenario: The squid can steer while boosting with the keyboard
func test_the_squid_can_steer_while_boosting_with_the_keyboard() -> void:
	_game.key(KEY_RIGHT, true)
	assert_bool(_game.is_boosting()).is_true()
	var start := _game.squid_y()

	_game.key(KEY_UP, true)
	_game.wait(0.25)

	assert_float(_game.squid_y()).is_less(start)
	assert_bool(_game.is_boosting()).is_true()


# Scenario Outline: The mouse does not control the squid
func test_the_mouse_does_not_control_the_squid(mouse_action: String, test_parameters := [
	["clicks and drags up"],
	["presses and holds the mouse button"],
	["double clicks"],
]) -> void:
	var start := _game.squid_y()
	var defended := [false]
	_game.router.defend_pressed.connect(func() -> void: defended[0] = true)

	match mouse_action:
		"clicks and drags up":
			_mouse_button(true)
			_mouse_motion(Vector2(0, -150))
			_game.wait(0.1)
			_mouse_button(false)
		"presses and holds the mouse button":
			_mouse_button(true)
			_game.wait(1.0)
		"double clicks":
			_mouse_button(true)
			_mouse_button(false)
			_mouse_button(true, true)
			_mouse_button(false)

	assert_float(_game.squid_y()).is_equal(start)
	assert_bool(_game.is_boosting()).is_false()
	assert_bool(defended[0]).is_false()


func _mouse_button(pressed: bool, double_click: bool = false) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = LevelHarness.MIDDLE
	event.pressed = pressed
	event.double_click = double_click
	_game.router._input(event)


func _mouse_motion(relative: Vector2) -> void:
	var event := InputEventMouseMotion.new()
	event.position = LevelHarness.MIDDLE + relative
	event.relative = relative
	event.button_mask = MOUSE_BUTTON_MASK_LEFT
	_game.router._input(event)


# Scenario: Mobile browsers ask the player to rotate
func test_mobile_browsers_ask_the_player_to_rotate() -> void:
	_game.dispose()
	var harness := GameHarness.new(self, "", func(game: Node) -> void: game.mobile_browser = true)
	harness.play_to_level_1()
	var level: Node2D = harness.screen
	harness.wait(0.5)
	var distance: float = level.distance

	harness.game.check_orientation(Vector2(390, 844))  # held in portrait

	assert_bool(harness.game.rotate_overlay.visible).is_true()
	assert_str(harness.game.rotate_overlay.message()).is_equal("Rotate your device")
	assert_bool(level.frozen).is_true()
	assert_bool(harness.router.enabled).is_false()
	harness.wait(1.0)
	assert_float(level.distance).is_equal(distance)

	harness.game.check_orientation(Vector2(844, 390))  # turned sideways

	assert_bool(harness.game.rotate_overlay.visible).is_false()
	assert_bool(level.frozen).is_true()  # still frozen: "Tap to continue" waits
	assert_bool(level.resume_overlay.is_waiting()).is_true()
	harness.dispose()
	_game = LevelHarness.new(self)



# Scenario: Buttons and the HUD stay clear of notches and rounded corners
func test_buttons_and_the_hud_stay_clear_of_notches_and_rounded_corners() -> void:
	_game.dispose()
	# A notch on the left and the home bar along the bottom, in game pixels.
	var margins := {"left": 40.0, "top": 0.0, "right": 30.0, "bottom": 14.0}
	var harness := GameHarness.new(self, "", func(game: Node) -> void: game.safe_margins = margins)
	harness.play_to_level_1()
	var level: Node2D = harness.screen
	harness.wait(0.1)
	var view := level.get_viewport_rect().size
	var safe := Rect2(Vector2(margins.left, margins.top),
		view - Vector2(margins.left + margins.right, margins.top + margins.bottom))

	for control in [level.get_node("HUD/Meters"), level.get_node("HUD/PearlCounter"),
			level.get_node("HUD/DefenseButton")]:
		assert_bool(safe.encloses(control.get_global_rect())) \
			.override_failure_message("%s is outside the safe area" % control.name).is_true()
	# The defense button's tap area moved with it.
	assert_bool(safe.encloses(harness.router._gestures.defense_button_rect)).is_true()
	# Backgrounds that cover the whole screen still do.
	var dim: Control = level.get_node("ResumeOverlay/Dim")
	assert_vector(dim.get_global_rect().size).is_equal(view)
	harness.dispose()
	_game = LevelHarness.new(self)


# Scenario: Every screen shows the same amount of the level vertically
# The game is 720 game pixels tall on every screen: wider screens (most
# phones) show more of the sea ahead, and narrower ones (4:3 tablets) show
# the same picture with bars above and below. Nothing changes vertically.
func test_every_screen_shows_the_same_amount_of_the_level_vertically() -> void:
	assert_int(ProjectSettings.get_setting("display/window/size/viewport_height")).is_equal(720)
	assert_str(ProjectSettings.get_setting("display/window/stretch/mode")).is_equal("canvas_items")
	assert_str(ProjectSettings.get_setting("display/window/stretch/aspect")).is_equal("keep_height")
