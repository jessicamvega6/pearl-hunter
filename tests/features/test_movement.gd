extends GdUnitTestSuite
## Spec: features/movement.feature
## Test names must match scenario names (see tools/check_spec_coverage.py).

var _game: LevelHarness


func before_test() -> void:
	_game = LevelHarness.new(self)


func after_test() -> void:
	_game.dispose()


# Scenario: Squid swims forward at normal speed without input
func test_squid_swims_forward_at_normal_speed_without_input() -> void:
	var start_distance: float = _game.level.distance
	var start_screen_x: float = _game.level.squid_screen_position().x

	_game.wait(2.0)

	assert_float(_game.level.distance - start_distance) \
		.is_equal_approx(Tuning.NORMAL_SWIM_SPEED * 2.0, 0.5)
	assert_float(_game.level.squid_screen_position().x).is_equal_approx(start_screen_x, 0.01)
	assert_float(start_screen_x).is_equal(Tuning.SQUID_SCREEN_X)


# Scenario: Swipe up moves the squid upward
func test_swipe_up_moves_the_squid_upward() -> void:
	var start := _game.squid_y()

	_game.swipe(-120.0)

	assert_float(_game.squid_y()).is_equal_approx(start - 120.0, 0.01)


# Scenario: Swipe down moves the squid downward
func test_swipe_down_moves_the_squid_downward() -> void:
	var start := _game.squid_y()

	_game.swipe(120.0)

	assert_float(_game.squid_y()).is_equal_approx(start + 120.0, 0.01)


# Scenario: Squid cannot leave the top of the play area
func test_squid_cannot_leave_the_top_of_the_play_area() -> void:
	_game.motion.y = _game.motion.top

	_game.swipe(-200.0)

	assert_float(_game.squid_y()).is_equal(_game.motion.top)


# Scenario: Squid cannot leave the bottom of the play area
func test_squid_cannot_leave_the_bottom_of_the_play_area() -> void:
	_game.motion.y = _game.motion.bottom

	_game.swipe(200.0)

	assert_float(_game.squid_y()).is_equal(_game.motion.bottom)


# Scenario: Holding the screen starts a boost
func test_holding_the_screen_starts_a_boost() -> void:
	_game.hold(0.2)
	assert_bool(_game.is_boosting()).is_false()

	_game.wait(0.15)

	assert_bool(_game.is_boosting()).is_true()
	assert_float(_game.motion.forward_speed()) \
		.is_equal_approx(Tuning.NORMAL_SWIM_SPEED * Tuning.BOOST_SPEED_MULTIPLIER, 0.01)
	assert_bool(_game.trail_visible()).is_true()


# Scenario: Releasing the hold ends the boost
func test_releasing_the_hold_ends_the_boost() -> void:
	_game.hold(0.5)
	assert_bool(_game.is_boosting()).is_true()

	_game.touch(0, LevelHarness.MIDDLE, false)

	assert_bool(_game.is_boosting()).is_false()
	assert_float(_game.motion.forward_speed()).is_equal(Tuning.NORMAL_SWIM_SPEED)
	assert_bool(_game.trail_visible()).is_false()


# Scenario: Boosting drains energy
func test_boosting_drains_energy() -> void:
	_game.hold(Tuning.HOLD_TO_BOOST_SECONDS)
	assert_bool(_game.is_boosting()).is_true()
	# Energy starts draining the frame the boost begins, so time one second
	# of boosting from a full tank.
	_game.motion.energy = 1.0

	_game.wait(1.0)

	assert_float(_game.motion.energy).is_equal_approx(0.8, 0.001)


# Scenario: Boost stops when energy runs out
func test_boost_stops_when_energy_runs_out() -> void:
	_game.motion.energy = 0.1
	_game.hold(Tuning.HOLD_TO_BOOST_SECONDS)
	assert_bool(_game.is_boosting()).is_true()

	_game.wait(0.6)

	assert_float(_game.motion.energy).is_equal(0.0)
	assert_bool(_game.is_boosting()).is_false()
	assert_float(_game.motion.forward_speed()).is_equal(Tuning.NORMAL_SWIM_SPEED)
	assert_bool(_game.level.energy_meter.is_flashing()).is_true()


# Scenario: Holding with no energy does not boost
func test_holding_with_no_energy_does_not_boost() -> void:
	_game.motion.energy = 0.0

	_game.hold(1.0)

	assert_bool(_game.is_boosting()).is_false()
	assert_float(_game.motion.forward_speed()).is_equal(Tuning.NORMAL_SWIM_SPEED)
	assert_bool(_game.level.energy_meter.is_flashing()).is_true()


# Scenario: Player can steer while boosting
func test_player_can_steer_while_boosting() -> void:
	_game.hold(0.5)
	var start := _game.squid_y()

	_game.drag(0, LevelHarness.MIDDLE + Vector2(0, -80))

	assert_float(_game.squid_y()).is_equal_approx(start - 80.0, 0.01)
	assert_bool(_game.is_boosting()).is_true()


# Scenario: A slow swipe does not start a boost
func test_a_slow_swipe_does_not_start_a_boost() -> void:
	var start := _game.squid_y()
	_game.touch(0, LevelHarness.MIDDLE, true)
	_game.wait(0.1)
	_game.drag(0, LevelHarness.MIDDLE + Vector2(0, 40))

	_game.wait(1.0)

	assert_float(_game.squid_y()).is_equal_approx(start + 40.0, 0.01)
	assert_bool(_game.is_boosting()).is_false()
