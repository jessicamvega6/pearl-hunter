extends GdUnitTestSuite
## Spec: features/screens_and_settings.feature
## Test names must match scenario names (see tools/check_spec_coverage.py).


# Scenario: The Game Over screen appears when the squid dies
func test_the_game_over_screen_appears_when_the_squid_dies() -> void:
	var game := LevelHarness.new(self)
	game.put_shark_ahead(150.0)
	while not game.level.dead and game.now < 3.0:
		game.wait(1.0 / 60.0)
	var screen: CanvasLayer = game.level.game_over
	assert_bool(screen.visible).is_false()

	game.wait(Tuning.DEATH_ANIMATION_SECONDS + 0.05)

	assert_bool(screen.visible).is_true()
	var try_again: Button = screen.get_node("%TryAgain")
	var title: Button = screen.get_node("%Title")
	assert_bool(try_again.is_visible_in_tree()).is_true()
	assert_str(try_again.text).is_equal("Try Again")
	assert_bool(title.is_visible_in_tree()).is_true()
	assert_str(title.text).is_equal("Title")
	assert_str(screen.get_node("%CauseLabel").text).is_equal("Eaten by a shark on level 1")
	game.dispose()


# Scenario: The game opens on the title screen
func test_the_game_opens_on_the_title_screen() -> void:
	var run := GameHarness.new(self)

	assert_bool(run.is_title()).is_true()
	assert_str(run.screen.get_node("Logo").text).is_equal("Pearl Hunter")
	assert_str(run.screen.get_node("%Play").text).is_equal("Play")
	assert_bool(run.screen.get_node("%Play").is_visible_in_tree()).is_true()
	assert_str(run.screen.get_node("%Settings").text).is_equal("Settings")
	assert_bool(run.screen.get_node("%Settings").is_visible_in_tree()).is_true()
	run.dispose()


# Scenario: Trying again starts over from level 1
func test_trying_again_starts_over_from_level_1() -> void:
	var run := GameHarness.new(self)
	run.game.dive.level = 4
	run.game.dive.pearl_total = 21
	run.game.start_level(4)
	run.get_eaten()
	assert_str(run.screen.game_over.get_node("%CauseLabel").text).ends_with("on level 4")

	run.tap(run.screen.game_over.get_node("%TryAgain"))

	assert_bool(run.is_level()).is_true()  # straight into level 1, no intro
	assert_int(run.screen.level_number).is_equal(1)
	assert_int(run.game.dive.pearl_total).is_equal(0)
	assert_int(run.screen.dive_pearls_before).is_equal(0)
	run.dispose()


# Scenario: Returning to the title from Game Over
func test_returning_to_the_title_from_game_over() -> void:
	var run := GameHarness.new(self)
	run.tap(run.screen.get_node("%Play"))
	run.get_eaten()

	run.tap(run.screen.game_over.get_node("%Title"))

	assert_bool(run.is_title()).is_true()
	run.dispose()

