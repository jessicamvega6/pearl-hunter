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
