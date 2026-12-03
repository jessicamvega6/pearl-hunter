extends GdUnitTestSuite
## Spec: features/story_and_depth.feature
## Test names must match scenario names (see tools/check_spec_coverage.py).


# Scenario: The squid stays in the water
func test_the_squid_stays_in_the_water() -> void:
	var game := LevelHarness.new(self, 0.5)  # level 1: half sky
	var waterline: float = game.level.waterline_y()
	game.motion.y = game.motion.top

	game.swipe(-200.0)

	assert_float(game.squid_y()).is_equal(game.motion.top)
	assert_float(game.squid_y() - Tuning.SQUID_HALF_HEIGHT).is_greater_equal(waterline)
	game.dispose()


# Scenario Outline: How much sky each level shows
func test_how_much_sky_each_level_shows(level: int, sky: String, test_parameters := [
	[1, "50%"], [2, "45%"], [3, "40.5%"], [4, "36.45%"], [5, "5%"],
	[6, "0%"], [7, "0%"], [8, "0%"], [9, "0%"], [10, "0%"],
]) -> void:
	var share := sky.trim_suffix("%").to_float() / 100.0

	assert_float(Levels.load_level(level).sky_share).is_equal_approx(share, 0.0001)


# Scenario Outline: The water gets darker as the squid goes deeper
func test_the_water_gets_darker_as_the_squid_goes_deeper(shallower: int, deeper: int, test_parameters := [
	[1, 2],
	[4, 5],
	[9, 10],
]) -> void:
	var a := Levels.load_level(shallower)
	var b := Levels.load_level(deeper)

	assert_float(b.water_top.get_luminance()).is_less(a.water_top.get_luminance())
	assert_float(b.water_bottom.get_luminance()).is_less(a.water_bottom.get_luminance())



# --- The intro -----------------------------------------------------------------

func _intro(run: GameHarness) -> Node2D:
	run.tap(run.screen.get_node("%Play"))
	return run.screen


## Touch: a quick swipe of `dy` px from the middle of the screen.
func _swipe(run: GameHarness, dy: float) -> void:
	var start := Vector2(640, 400)
	run.touch(0, start, true)
	for i in range(1, 5):
		run.wait(0.02)
		run.drag(0, start + Vector2(0, dy * i / 4.0))
	run.touch(0, start + Vector2(0, dy), false)


func _hold(run: GameHarness, seconds: float) -> void:
	run.touch(0, Vector2(640, 400), true)
	run.wait(seconds)
	run.touch(0, Vector2(640, 400), false)


func _tap_ink_button(run: GameHarness, intro: Node2D) -> void:
	var at: Vector2 = intro.ink_button.get_global_rect().get_center()
	run.touch(1, at, true)
	run.touch(1, at, false)


# Scenario: The intro starts with the squid caught in a net
func test_the_intro_starts_with_the_squid_caught_in_a_net() -> void:
	var run := GameHarness.new(self)

	var intro := _intro(run)

	assert_bool(run.is_intro()).is_true()
	var net: Node2D = intro.net
	assert_bool(net.open).is_false()
	assert_bool(net.torn).is_false()
	assert_vector(intro.squid.position).is_equal(net.position)  # tangled inside it
	assert_float(net.position.y - 105.0).is_greater(intro.WATERLINE)  # just under the surface
	assert_str(intro.prompt_label.text).is_equal("Swipe up and down to wriggle")
	run.dispose()


# Scenario: The intro waits for the player to try each control
func test_the_intro_waits_for_the_player_to_try_each_control() -> void:
	var run := GameHarness.new(self)
	var intro := _intro(run)

	_hold(run, 1.0)            # a hold isn't a wriggle
	run.key_hold(KEY_LEFT)     # nor is ink
	_swipe(run, -60.0)         # up alone isn't enough
	run.wait(5.0)

	assert_int(intro.steps.step).is_equal(IntroSteps.Step.WRIGGLE)
	assert_str(intro.prompt_label.text).is_equal("Swipe up and down to wriggle")
	assert_bool(run.is_intro()).is_true()
	run.dispose()


# Scenario Outline: Each control loosens the net
func test_each_control_loosens_the_net(prompt: String, gesture: String, animation: String,
		next_step: String, test_parameters := [
	["Swipe up and down to wriggle", "swipes up and swipes down",
		"wriggles and the net loosens", "the prompt \"Hold to push forward\""],
	["Hold to push forward", "holds the screen",
		"pushes against the net and it tears", "the prompt \"Tap the ink button to squirt ink\""],
	["Tap the ink button to squirt ink", "taps the ink button",
		"squirts ink and breaks free", "level 1"],
]) -> void:
	var run := GameHarness.new(self)
	var intro := _intro(run)
	# Get to the step being tested.
	if prompt != "Swipe up and down to wriggle":
		_swipe(run, -60.0)
		_swipe(run, 60.0)
	if prompt == "Tap the ink button to squirt ink":
		_hold(run, 0.5)
	assert_str(intro.prompt_label.text).is_equal(prompt)

	match gesture:
		"swipes up and swipes down":
			_swipe(run, -60.0)
			_swipe(run, 60.0)
		"holds the screen":
			_hold(run, 0.5)
		"taps the ink button":
			assert_bool(intro.ink_button.is_visible_in_tree()).is_true()
			_tap_ink_button(run, intro)

	match animation:
		"wriggles and the net loosens":
			assert_float(intro._wriggle_left).is_greater(0.0)
			assert_float(intro.net.looseness).is_equal(1.0)
		"pushes against the net and it tears":
			assert_bool(intro.net.torn).is_true()
		"squirts ink and breaks free":
			assert_bool(intro.ink_cloud.is_playing()).is_true()
			assert_bool(intro.net.open).is_true()
			assert_bool(intro.is_free()).is_true()
	if next_step == "level 1":
		run.wait(intro.FREE_SECONDS + 0.1)
		assert_bool(run.is_level()).is_true()
		assert_int(run.screen.level_number).is_equal(1)
	else:
		assert_str(intro.prompt_label.text).is_equal(next_step.trim_prefix("the prompt ").trim_prefix("\"").trim_suffix("\""))
	run.dispose()


# Scenario Outline: The intro shows arrow key prompts on desktop
func test_the_intro_shows_arrow_key_prompts_on_desktop(step: String, prompt: String, test_parameters := [
	["wriggle", "Press Up and Down to wriggle"],
	["push forward", "Hold the Right arrow to push forward"],
	["squirt ink", "Press the Left arrow to squirt ink"],
]) -> void:
	var run := GameHarness.new(self, "", func(game: Node) -> void: game.touch_screen = false)
	var intro := _intro(run)
	if step != "wriggle":
		run.key_hold(KEY_UP)
		run.key_hold(KEY_UP, false)
		run.key_hold(KEY_DOWN)
		run.key_hold(KEY_DOWN, false)
	if step == "squirt ink":
		run.key_hold(KEY_RIGHT)
		run.key_hold(KEY_RIGHT, false)

	assert_str(intro.prompt_label.text).is_equal(prompt)
	assert_bool(intro.ink_button.is_visible_in_tree()).is_false()
	run.dispose()


# Scenario: The player can skip the intro
func test_the_player_can_skip_the_intro() -> void:
	var run := GameHarness.new(self)
	_intro(run)

	run.tap(run.screen.get_node("%Skip"))

	assert_bool(run.is_intro()).is_false()
	assert_bool(run.is_level()).is_true()
	assert_int(run.screen.level_number).is_equal(1)
	run.dispose()


# Scenario: "Try Again" does not replay the intro
func test_try_again_does_not_replay_the_intro() -> void:
	var run := GameHarness.new(self)
	var intros := [0]
	run.game.screen_changed.connect(func(screen: Node) -> void:
		if screen.has_signal("finished"):
			intros[0] += 1)
	run.play_to_level_1()
	run.get_eaten()

	run.tap(run.screen.game_over.get_node("%TryAgain"))

	assert_bool(run.is_level()).is_true()
	assert_int(run.screen.level_number).is_equal(1)
	assert_int(intros[0]).is_equal(1)  # only the one from Play
	run.dispose()
