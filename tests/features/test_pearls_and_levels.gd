extends GdUnitTestSuite
## Spec: features/pearls_and_levels.feature
## Test names must match scenario names (see tools/check_spec_coverage.py).


# Scenario: Collecting a pearl
func test_collecting_a_pearl() -> void:
	var game := LevelHarness.new(self)
	game.add_far_pearls(8)
	game.level.pearls_collected = 2
	var pearl := game.put_pearl_ahead(100.0)
	assert_int(game.level.pearls_total).is_equal(9)

	game.wait(1.0)

	assert_bool(is_instance_valid(pearl) and pearl.is_inside_tree()).is_false()
	assert_int(game.level.pearls_collected).is_equal(3)
	assert_str(game.level.pearl_counter.label_text()).is_equal("3 / 9")
	game.dispose()


# Scenario: Entering the cave
func test_entering_the_cave() -> void:
	var game := LevelHarness.new(self)
	game.add_far_pearls(9)
	game.level.pearls_collected = 6
	game.level.place_cave(game.level.distance + 200.0)
	var results := []
	game.level.completed.connect(func(collected: int, total: int, rating: int) -> void:
		results.append([collected, total, rating]))
	assert_bool(game.level.finished).is_false()

	game.wait(1.5)

	assert_bool(game.level.finished).is_true()
	assert_array(results).contains_exactly([[6, 9, 2]])
	var screen: CanvasLayer = game.level.level_complete
	assert_bool(screen.visible).is_true()
	assert_int(screen.rating).is_equal(2)
	assert_int(screen.get_node("%RatingSlots").rating).is_equal(2)
	assert_str(screen.get_node("%CountLabel").text).is_equal("6 / 9 pearls")
	assert_bool(game.router.enabled).is_false()
	game.dispose()


# Scenario Outline: Pearl rating (both Examples tables)
func test_pearl_rating(total: int, collected: int, expected: int, test_parameters := [
	[9, 0, 0],
	[9, 2, 0],
	[9, 3, 1],
	[9, 5, 1],
	[9, 6, 2],
	[9, 8, 2],
	[9, 9, 3],
	[10, 3, 0],
	[10, 4, 1],
	[10, 6, 1],
	[10, 7, 2],
	[10, 9, 2],
	[10, 10, 3],
]) -> void:
	assert_int(PearlRating.for_level(collected, total)).is_equal(expected)
