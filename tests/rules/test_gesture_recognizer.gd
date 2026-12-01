extends GdUnitTestSuite
## Unit tests for GestureRecognizer. The movement and defense scenarios that
## use it get their own tests once the squid exists.

const BUTTON := Rect2(1160, 600, 96, 96)
const MIDDLE := Vector2(640, 360)

var _gestures: GestureRecognizer


func before_test() -> void:
	_gestures = GestureRecognizer.new()
	_gestures.defense_button_rect = BUTTON


## Turns actions into short strings like "move_by:-30" so tests read easily.
func _names(actions: Array[ControlAction]) -> Array[String]:
	var names: Array[String] = []
	for action in actions:
		match action.kind:
			ControlAction.Kind.MOVE_BY:
				names.append("move_by:%d" % action.amount)
			ControlAction.Kind.MOVE_AXIS:
				names.append("move_axis:%d" % action.amount)
			ControlAction.Kind.BOOST_START:
				names.append("boost_start")
			ControlAction.Kind.BOOST_END:
				names.append("boost_end")
			ControlAction.Kind.DEFEND:
				names.append("defend")
	return names


func test_a_still_hold_starts_a_boost_after_the_hold_time() -> void:
	_gestures.touch_down(0, MIDDLE, 0.0)

	assert_array(_names(_gestures.update(0.29))).is_empty()
	assert_array(_names(_gestures.update(0.3))).contains_exactly(["boost_start"])
	assert_bool(_gestures.is_boosting()).is_true()


func test_a_small_wobble_still_counts_as_a_hold() -> void:
	_gestures.touch_down(0, MIDDLE, 0.0)

	assert_array(_names(_gestures.touch_move(0, MIDDLE + Vector2(5, 15), 0.1))).is_empty()
	assert_array(_names(_gestures.update(0.3))).contains_exactly(["boost_start"])


func test_releasing_a_boost_ends_it() -> void:
	_gestures.touch_down(0, MIDDLE, 0.0)
	_gestures.update(0.3)

	assert_array(_names(_gestures.touch_up(0, MIDDLE, 1.0))).contains_exactly(["boost_end"])
	assert_bool(_gestures.is_boosting()).is_false()


func test_a_quick_tap_does_nothing() -> void:
	assert_array(_names(_gestures.touch_down(0, MIDDLE, 0.0))).is_empty()
	assert_array(_names(_gestures.touch_up(0, MIDDLE, 0.1))).is_empty()


func test_a_swipe_moves_by_the_full_drag_once_past_the_slop() -> void:
	_gestures.touch_down(0, MIDDLE, 0.0)

	assert_array(_names(_gestures.touch_move(0, MIDDLE + Vector2(0, -15), 0.05))).is_empty()
	assert_array(_names(_gestures.touch_move(0, MIDDLE + Vector2(0, -30), 0.1))) \
		.contains_exactly(["move_by:-30"])
	assert_array(_names(_gestures.touch_move(0, MIDDLE + Vector2(0, 10), 0.15))) \
		.contains_exactly(["move_by:40"])


func test_a_swipe_never_turns_into_a_boost() -> void:
	_gestures.touch_down(0, MIDDLE, 0.0)
	_gestures.touch_move(0, MIDDLE + Vector2(0, 40), 0.1)

	assert_array(_names(_gestures.update(2.0))).is_empty()
	assert_array(_names(_gestures.touch_up(0, MIDDLE, 2.1))).is_empty()


func test_dragging_while_boosting_steers() -> void:
	_gestures.touch_down(0, MIDDLE, 0.0)
	_gestures.update(0.3)

	assert_array(_names(_gestures.touch_move(0, MIDDLE + Vector2(0, -50), 0.5))) \
		.contains_exactly(["move_by:-50"])
	assert_bool(_gestures.is_boosting()).is_true()


func test_a_hold_that_moves_after_the_hold_time_boosts_then_steers() -> void:
	_gestures.touch_down(0, MIDDLE, 0.0)

	assert_array(_names(_gestures.touch_move(0, MIDDLE + Vector2(0, 40), 0.4))) \
		.contains_exactly(["boost_start", "move_by:40"])


func test_tapping_the_defense_button_defends() -> void:
	assert_array(_names(_gestures.touch_down(0, BUTTON.get_center(), 0.0))) \
		.contains_exactly(["defend"])
	assert_array(_names(_gestures.touch_up(0, BUTTON.get_center(), 0.1))).is_empty()


func test_holding_the_defense_button_does_not_boost() -> void:
	_gestures.touch_down(0, BUTTON.get_center(), 0.0)

	assert_array(_names(_gestures.update(2.0))).is_empty()
	assert_bool(_gestures.is_boosting()).is_false()


func test_a_second_finger_can_defend_while_the_first_boosts() -> void:
	_gestures.touch_down(0, MIDDLE, 0.0)
	_gestures.update(0.3)

	assert_array(_names(_gestures.touch_down(1, BUTTON.get_center(), 0.5))) \
		.contains_exactly(["defend"])
	assert_array(_names(_gestures.touch_up(1, BUTTON.get_center(), 0.6))).is_empty()
	assert_bool(_gestures.is_boosting()).is_true()


func test_a_second_finger_off_the_button_is_ignored() -> void:
	_gestures.touch_down(0, MIDDLE, 0.0)
	_gestures.update(0.3)

	assert_array(_names(_gestures.touch_down(1, Vector2(100, 100), 0.5))).is_empty()
	assert_array(_names(_gestures.touch_move(1, Vector2(100, 300), 0.6))).is_empty()
	assert_array(_names(_gestures.touch_up(1, Vector2(100, 300), 0.7))).is_empty()
	assert_bool(_gestures.is_boosting()).is_true()


func test_without_a_defense_button_every_touch_is_a_gesture() -> void:
	_gestures.defense_button_rect = Rect2()

	assert_array(_names(_gestures.touch_down(0, BUTTON.get_center(), 0.0))).is_empty()
	assert_array(_names(_gestures.update(0.3))).contains_exactly(["boost_start"])


func test_cancel_ends_a_boost_and_forgets_the_touch() -> void:
	_gestures.touch_down(0, MIDDLE, 0.0)
	_gestures.update(0.3)

	assert_array(_names(_gestures.cancel())).contains_exactly(["boost_end"])
	assert_array(_names(_gestures.touch_up(0, MIDDLE, 1.0))).is_empty()
