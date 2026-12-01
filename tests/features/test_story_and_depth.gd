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
