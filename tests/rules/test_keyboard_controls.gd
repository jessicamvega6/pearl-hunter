extends GdUnitTestSuite
## Unit tests for KeyboardControls (arrow keys on desktop browsers).

var _keys: KeyboardControls


func before_test() -> void:
	_keys = KeyboardControls.new()


func _kinds(actions: Array[ControlAction]) -> Array:
	return actions.map(func(a: ControlAction) -> Array: return [a.kind, int(a.amount)])


func test_up_and_down_set_the_move_direction_while_held() -> void:
	assert_array(_kinds(_keys.key_changed(KEY_UP, true))) \
		.contains_exactly([[ControlAction.Kind.MOVE_AXIS, -1]])
	assert_array(_kinds(_keys.key_changed(KEY_UP, false))) \
		.contains_exactly([[ControlAction.Kind.MOVE_AXIS, 0]])
	assert_array(_kinds(_keys.key_changed(KEY_DOWN, true))) \
		.contains_exactly([[ControlAction.Kind.MOVE_AXIS, 1]])


func test_holding_up_and_down_together_stops() -> void:
	_keys.key_changed(KEY_UP, true)

	assert_array(_kinds(_keys.key_changed(KEY_DOWN, true))) \
		.contains_exactly([[ControlAction.Kind.MOVE_AXIS, 0]])
	assert_array(_kinds(_keys.key_changed(KEY_UP, false))) \
		.contains_exactly([[ControlAction.Kind.MOVE_AXIS, 1]])


func test_holding_right_boosts_until_released() -> void:
	assert_array(_kinds(_keys.key_changed(KEY_RIGHT, true))) \
		.contains_exactly([[ControlAction.Kind.BOOST_START, 0]])
	assert_array(_kinds(_keys.key_changed(KEY_RIGHT, false))) \
		.contains_exactly([[ControlAction.Kind.BOOST_END, 0]])


func test_key_repeat_is_ignored() -> void:
	_keys.key_changed(KEY_RIGHT, true)

	assert_array(_keys.key_changed(KEY_RIGHT, true, true)).is_empty()
	assert_array(_keys.key_changed(KEY_LEFT, true, true)).is_empty()


func test_left_defends_on_press_only() -> void:
	assert_array(_kinds(_keys.key_changed(KEY_LEFT, true))) \
		.contains_exactly([[ControlAction.Kind.DEFEND, 0]])
	assert_array(_keys.key_changed(KEY_LEFT, false)).is_empty()


func test_steering_and_defending_do_not_end_a_boost() -> void:
	_keys.key_changed(KEY_RIGHT, true)

	assert_array(_kinds(_keys.key_changed(KEY_UP, true))) \
		.contains_exactly([[ControlAction.Kind.MOVE_AXIS, -1]])
	assert_array(_kinds(_keys.key_changed(KEY_LEFT, true))) \
		.contains_exactly([[ControlAction.Kind.DEFEND, 0]])
	assert_array(_kinds(_keys.key_changed(KEY_LEFT, false))).is_empty()


func test_other_keys_do_nothing() -> void:
	assert_array(_keys.key_changed(KEY_SPACE, true)).is_empty()
	assert_array(_keys.key_changed(KEY_A, true)).is_empty()


func test_release_all_stops_moving_and_boosting() -> void:
	_keys.key_changed(KEY_DOWN, true)
	_keys.key_changed(KEY_RIGHT, true)

	assert_array(_kinds(_keys.release_all())).contains_exactly([
		[ControlAction.Kind.MOVE_AXIS, 0],
		[ControlAction.Kind.BOOST_END, 0],
	])
	assert_int(_keys.vertical_axis()).is_equal(0)
