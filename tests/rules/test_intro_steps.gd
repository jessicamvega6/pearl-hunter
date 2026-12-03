extends GdUnitTestSuite
## Unit tests for IntroSteps.


func test_the_steps_happen_in_order() -> void:
	var intro := IntroSteps.new()

	assert_bool(intro.boost_started()).is_false()
	assert_bool(intro.defended()).is_false()
	assert_int(intro.step).is_equal(IntroSteps.Step.WRIGGLE)

	intro.moved_by(-40.0)
	assert_int(intro.step).is_equal(IntroSteps.Step.WRIGGLE)  # up only isn't a wriggle
	assert_bool(intro.moved_by(40.0)).is_true()
	assert_int(intro.step).is_equal(IntroSteps.Step.PUSH)

	assert_bool(intro.defended()).is_false()
	assert_bool(intro.boost_started()).is_true()
	assert_int(intro.step).is_equal(IntroSteps.Step.INK)

	assert_bool(intro.defended()).is_true()
	assert_int(intro.step).is_equal(IntroSteps.Step.FREE)


func test_tiny_jiggles_are_not_a_wriggle() -> void:
	var intro := IntroSteps.new()

	intro.moved_by(-10.0)
	intro.moved_by(10.0)

	assert_int(intro.step).is_equal(IntroSteps.Step.WRIGGLE)


func test_up_and_down_keys_wriggle() -> void:
	var intro := IntroSteps.new()

	assert_bool(intro.moved_axis(-1)).is_false()
	assert_bool(intro.moved_axis(1)).is_true()


func test_touch_and_keyboard_prompts() -> void:
	var intro := IntroSteps.new()

	assert_str(intro.prompt(true)).is_equal("Swipe up and down to wriggle")
	assert_str(intro.prompt(false)).is_equal("Press Up and Down to wriggle")
