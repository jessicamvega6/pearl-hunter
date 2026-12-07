extends GdUnitTestSuite
## Unit tests for SafeArea: margins from the device's safe area, and moving
## controls pinned to the edges.


func test_margins_are_converted_to_game_pixels() -> void:
	# A 2400 x 1080 phone shown as 1600 x 720 game pixels (a ratio of 1.5),
	# with a notch 126 px deep on the left.
	var margins := SafeArea.margins(Rect2(126, 0, 2274, 1080), Vector2(2400, 1080), Vector2(1600, 720))
	assert_float(margins.left).is_equal_approx(84.0, 0.01)
	assert_float(margins.right).is_equal(0.0)
	assert_float(margins.top).is_equal(0.0)
	assert_float(margins.bottom).is_equal(0.0)


func test_no_safe_area_means_no_margins() -> void:
	assert_dict(SafeArea.margins(Rect2(), Vector2(2400, 1080), Vector2(1600, 720))).is_equal(SafeArea.NONE)


func test_a_control_pinned_to_the_bottom_right_moves_up_and_left() -> void:
	var control := Control.new()
	control.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	var before := Vector4(control.offset_left, control.offset_top, control.offset_right, control.offset_bottom)
	SafeArea.keep_clear(control, {"left": 40.0, "top": 0.0, "right": 30.0, "bottom": 14.0})
	assert_float(control.offset_left).is_equal(before.x - 30.0)
	assert_float(control.offset_right).is_equal(before.z - 30.0)
	assert_float(control.offset_top).is_equal(before.y - 14.0)
	assert_float(control.offset_bottom).is_equal(before.w - 14.0)
	control.free()


func test_a_control_across_the_top_shrinks_to_fit_between_the_notches() -> void:
	var control := Control.new()
	control.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	SafeArea.keep_clear(control, {"left": 40.0, "top": 10.0, "right": 30.0, "bottom": 0.0})
	assert_float(control.offset_left).is_equal(40.0)
	assert_float(control.offset_right).is_equal(-30.0)
	assert_float(control.offset_top).is_equal(10.0)
	control.free()


func test_a_full_screen_background_is_left_alone() -> void:
	var control := Control.new()
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	SafeArea.keep_clear(control, {"left": 40.0, "top": 10.0, "right": 30.0, "bottom": 14.0})
	assert_float(control.offset_left).is_equal(0.0)
	assert_float(control.offset_right).is_equal(0.0)
	control.free()
