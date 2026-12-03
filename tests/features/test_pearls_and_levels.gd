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

	game.wait(1.0 + CaveEntry.duration())

	assert_bool(game.level.finished).is_true()
	assert_array(results).contains_exactly([[6, 9, 2]])
	var screen: CanvasLayer = game.level.level_complete
	assert_bool(screen.visible).is_true()
	assert_int(screen.rating).is_equal(2)
	assert_int(screen.get_node("%RatingSlots").rating).is_equal(2)
	assert_str(screen.get_node("%CountLabel").text).is_equal("6 / 9 pearls")
	assert_bool(game.router.enabled).is_false()
	game.dispose()


# Scenario: The squid loops into the cave before Level Complete appears
func test_the_squid_loops_into_the_cave_before_level_complete_appears() -> void:
	var game := LevelHarness.new(self)
	game.level.place_cave(game.level.distance + 200.0)
	var screen: CanvasLayer = game.level.level_complete
	var squid: Node2D = game.level.squid

	# Swim until the squid touches the rock.
	while not game.level.is_entering_cave():
		game.wait(1.0 / 60.0)
	var touch_point := squid.position
	assert_bool(game.router.enabled).is_false()
	assert_bool(screen.visible).is_false()

	# A quarter of the way round, the squid is near the top of the loop,
	# even with Down held: input no longer moves it.
	game.key(KEY_DOWN, true)
	game.wait(Tuning.CAVE_LOOP_SECONDS * 0.25)
	assert_float(squid.position.y).is_less(touch_point.y)
	assert_float(squid.position.x).is_less_equal(touch_point.x)
	assert_float(squid.scale.x).is_greater(1.0)
	assert_bool(game.level.celebration.is_trailing()).is_true()
	assert_bool(screen.visible).is_false()

	# The loop ends with a burst of sparkles.
	game.wait(Tuning.CAVE_LOOP_SECONDS * 0.75 + 0.05)
	assert_bool(game.level.celebration.is_trailing()).is_false()
	assert_bool(game.level.celebration.has_burst()).is_true()

	# Then into the mouth and out of sight.
	game.wait(Tuning.CAVE_SWIM_IN_SECONDS - 0.05)
	assert_vector(squid.position).is_equal_approx(game.level.cave.mouth_target(), Vector2(0.5, 0.5))
	assert_float(squid.modulate.a).is_equal(0.0)
	assert_bool(screen.visible).is_false()

	game.wait(Tuning.CAVE_PAUSE_SECONDS + 0.05)
	assert_bool(screen.visible).is_true()
	assert_bool(game.level.finished).is_true()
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


# --- Moving through the dive --------------------------------------------------

# Scenario: Moving to the next level
func test_moving_to_the_next_level() -> void:
	var run := GameHarness.new(self)
	run.game.dive.level = 3
	run.game.start_level(3)
	run.finish_level(5)
	assert_bool(run.screen.level_complete.visible).is_true()

	run.tap(run.screen.level_complete.get_node("%NextLevel"))

	assert_bool(run.is_level()).is_true()
	assert_int(run.screen.level_number).is_equal(4)
	assert_int(run.game.dive.level).is_equal(4)
	run.dispose()


# Scenario: Completing the final level
func test_completing_the_final_level() -> void:
	var run := GameHarness.new(self)
	run.game.dive.level = 10
	run.game.dive.pearl_total = 40
	run.game.start_level(10)

	run.finish_level(6)

	assert_bool(run.is_you_win()).is_true()
	assert_int(run.screen.shown_total()).is_equal(46)
	run.tap(run.screen.get_node("%PlayAgain"))
	assert_bool(run.is_title()).is_true()
	run.dispose()


# Scenario: The pearl total counts every level
func test_the_pearl_total_counts_every_level() -> void:
	var run := GameHarness.new(self)
	run.tap(run.screen.get_node("%Play"))
	for level in range(1, 10):
		assert_int(run.screen.level_number).is_equal(level)
		run.finish_level(9)
		run.tap(run.screen.level_complete.get_node("%NextLevel"))

	assert_int(run.screen.level_number).is_equal(10)
	run.finish_level(7)

	assert_bool(run.is_you_win()).is_true()
	assert_int(run.screen.shown_total()).is_equal(88)
	run.dispose()


# Scenario: Closing the game resets progress
func test_closing_the_game_resets_progress() -> void:
	var first := GameHarness.new(self)
	first.game.dive.level = 5
	first.game.start_level(5)
	first.dispose()

	var reopened := GameHarness.new(self)

	assert_bool(reopened.is_title()).is_true()
	reopened.tap(reopened.screen.get_node("%Play"))
	assert_int(reopened.screen.level_number).is_equal(1)
	reopened.dispose()

