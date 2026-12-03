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

