extends GdUnitTestSuite
## Unit tests for ScreenOrientation: when the game asks to rotate.


func test_a_mobile_browser_held_upright_is_asked_to_rotate() -> void:
	assert_bool(ScreenOrientation.asks_to_rotate(true, Vector2(390, 844))).is_true()


func test_a_mobile_browser_held_sideways_is_not_asked() -> void:
	assert_bool(ScreenOrientation.asks_to_rotate(true, Vector2(844, 390))).is_false()


func test_desktop_browsers_are_never_asked_whatever_the_window_shape() -> void:
	assert_bool(ScreenOrientation.asks_to_rotate(false, Vector2(390, 844))).is_false()
