extends GdUnitTestSuite
## The developer-only option to start the full game at any level.


func test_starting_at_a_level_skips_the_title_intro_and_hand_question() -> void:
	var run := GameHarness.new(self, "", func(game: Node) -> void: game.start_at_level = 7, true)

	assert_bool(run.is_level()).is_true()
	assert_int(run.screen.level_number).is_equal(7)
	assert_int(run.game.dive.level).is_equal(7)
	assert_int(run.game.dive.pearl_total).is_equal(0)
	assert_str(run.audio.current_music()).is_equal("deep")
	run.dispose()


func test_the_dive_carries_on_from_that_level() -> void:
	var run := GameHarness.new(self, "", func(game: Node) -> void: game.start_at_level = 3)
	assert_str(run.audio.current_music()).is_equal("shallow")

	run.finish_level(6)
	run.tap(run.screen.level_complete.get_node("%NextLevel"))

	assert_int(run.screen.level_number).is_equal(4)
	assert_int(run.game.dive.pearl_total).is_equal(6)
	run.dispose()


func test_a_normal_start_is_unchanged() -> void:
	var run := GameHarness.new(self)

	assert_int(run.game.start_at_level).is_equal(0)
	assert_bool(run.is_title()).is_true()
	run.dispose()


func test_the_command_line_picks_the_level() -> void:
	assert_int(Levels.from_command_line(5)).is_equal(5)  # tests run without --level
