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
