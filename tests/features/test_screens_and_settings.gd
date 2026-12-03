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
	run.play_to_level_1()
	run.get_eaten()

	run.tap(run.screen.game_over.get_node("%Title"))

	assert_bool(run.is_title()).is_true()
	run.dispose()



# --- Settings ------------------------------------------------------------------

func _open_settings(run: GameHarness) -> Node:
	run.tap(run.screen.get_node("%Settings"))
	return run.screen


# Scenario: Opening settings
func test_opening_settings() -> void:
	var run := GameHarness.new(self)

	var screen := _open_settings(run)

	assert_bool(run.is_settings()).is_true()
	for name in ["%Music", "%SoundEffects", "%Haptics"]:
		var toggle: CheckButton = screen.get_node(name)
		assert_bool(toggle.is_visible_in_tree()).is_true()
		assert_bool(toggle.toggle_mode).is_true()
	assert_str(screen.get_node("%Music").text).is_equal("Music")
	assert_str(screen.get_node("%SoundEffects").text).is_equal("Sound Effects")
	assert_str(screen.get_node("%Haptics").text).is_equal("Haptics")
	assert_bool(screen.get_node("%HandRow").is_visible_in_tree()).is_true()
	run.dispose()

	var desktop := GameHarness.new(self, "", func(game: Node) -> void: game.touch_screen = false)
	assert_bool(_open_settings(desktop).get_node("%HandRow").is_visible_in_tree()).is_false()
	desktop.dispose()


# Scenario: All settings are on by default
func test_all_settings_are_on_by_default() -> void:
	var run := GameHarness.new(self)

	var screen := _open_settings(run)

	assert_bool(screen.get_node("%Music").button_pressed).is_true()
	assert_bool(screen.get_node("%SoundEffects").button_pressed).is_true()
	assert_bool(screen.get_node("%Haptics").button_pressed).is_true()
	run.dispose()


# Scenario: Turning music off
func test_turning_music_off() -> void:
	var run := GameHarness.new(self)
	assert_str(run.audio.current_music()).is_equal("title")  # music is playing
	var screen := _open_settings(run)

	(screen.get_node("%Music") as CheckButton).button_pressed = false

	assert_str(run.audio.current_music()).is_empty()
	run.dispose()


# Scenario: Turning sound effects off
func test_turning_sound_effects_off() -> void:
	var run := GameHarness.new(self)
	var screen := _open_settings(run)
	var toggle: CheckButton = screen.get_node("%SoundEffects")
	assert_bool(toggle.button_pressed).is_true()

	toggle.button_pressed = false

	assert_bool(toggle.button_pressed).is_false()
	run.tap(screen.get_node("%Back"))
	run.play_to_level_1()
	var level: Node2D = run.screen
	level.spawn_pearl(Vector2(level.distance + 80.0, level.motion.y))
	level.spawn_fish(Vector2(level.distance + 200.0, level.motion.y))
	run.key_hold(KEY_LEFT)
	run.wait(1.0)
	assert_array(run.audio.played).is_empty()  # none from then on
	run.dispose()


# Scenario: The haptics toggle is hidden where vibration is not supported
func test_the_haptics_toggle_is_hidden_where_vibration_is_not_supported() -> void:
	var run := GameHarness.new(self, "", func(game: Node) -> void:
		game.vibration_supported = false)

	var screen := _open_settings(run)

	assert_bool(screen.get_node("%Haptics").is_visible_in_tree()).is_false()
	assert_bool(screen.get_node("%Music").is_visible_in_tree()).is_true()
	run.dispose()


# Scenario Outline: Settings are remembered between sessions
func test_settings_are_remembered_between_sessions(setting: String, test_parameters := [
	["Music"],
	["Sound Effects"],
	["Haptics"],
]) -> void:
	var node_name := "%" + setting.replace(" ", "")
	var first := GameHarness.new(self)
	var toggle: CheckButton = _open_settings(first).get_node(node_name)
	toggle.button_pressed = false  # what tapping the switch does
	var saved := first.settings_path
	first.dispose(true)

	var reopened := GameHarness.new(self, saved)
	var screen := _open_settings(reopened)

	assert_bool(screen.get_node(node_name).button_pressed).is_false()
	for other in ["%Music", "%SoundEffects", "%Haptics"]:
		if other != node_name:
			assert_bool(screen.get_node(other).button_pressed).is_true()
	reopened.dispose()


# Scenario: Changing hands in settings moves the defense button
func test_changing_hands_in_settings_moves_the_defense_button() -> void:
	var run := GameHarness.new(self)
	run.game.settings.set_value("hand", "right")
	var screen := _open_settings(run)

	run.tap(screen.get_node("%Left"))
	run.tap(screen.get_node("%Back"))
	run.play_to_level_1()

	var level: Node2D = run.screen
	var middle := level.get_viewport().get_visible_rect().size.x / 2.0
	assert_float(level.defense_button.get_global_rect().get_center().x).is_less(middle)
	assert_bool(run.game.settings.is_left_handed()).is_true()
	run.dispose()


# --- Choosing a hand -----------------------------------------------------------

# Scenario: The first launch asks which hand the player uses
func test_the_first_launch_asks_which_hand_the_player_uses() -> void:
	var run := GameHarness.new(self, "", Callable(), true)

	assert_bool(run.is_hand_choice()).is_true()
	assert_str(run.screen.get_node("%Question").text).is_equal("Which hand do you tap with?")
	assert_str(run.screen.get_node("%Left").text).is_equal("Left")
	assert_bool(run.screen.get_node("%Left").is_visible_in_tree()).is_true()
	assert_str(run.screen.get_node("%Right").text).is_equal("Right")
	assert_bool(run.screen.get_node("%Right").is_visible_in_tree()).is_true()

	run.tap(run.screen.get_node("%Right"))

	assert_bool(run.is_title()).is_true()
	assert_str(run.game.settings.hand).is_equal("right")
	run.dispose()


# Scenario: The hand choice is remembered
func test_the_hand_choice_is_remembered() -> void:
	var first := GameHarness.new(self, "", Callable(), true)
	first.tap(first.screen.get_node("%Left"))
	var saved := first.settings_path
	first.dispose(true)

	var reopened := GameHarness.new(self, saved)

	assert_bool(reopened.is_hand_choice()).is_false()
	assert_bool(reopened.is_title()).is_true()
	reopened.play_to_level_1()
	var level: Node2D = reopened.screen
	var middle := level.get_viewport().get_visible_rect().size.x / 2.0
	assert_float(level.defense_button.get_global_rect().get_center().x).is_less(middle)
	reopened.dispose()


# Scenario: Desktop browsers do not ask which hand
func test_desktop_browsers_do_not_ask_which_hand() -> void:
	var run := GameHarness.new(self, "", func(game: Node) -> void: game.touch_screen = false, true)

	assert_bool(run.is_hand_choice()).is_false()
	assert_bool(run.is_title()).is_true()
	run.dispose()


# --- No pause ------------------------------------------------------------------

## Every button showing in `node`'s tree.
func _visible_buttons(node: Node) -> Array:
	var found := []
	for child in node.find_children("*", "BaseButton", true, false):
		if (child as Control).is_visible_in_tree():
			found.append(child)
	return found


# Scenario: No pause button during play
func test_no_pause_button_during_play() -> void:
	var run := GameHarness.new(self)
	run.play_to_level_1()
	run.wait(1.0)

	assert_bool(run.is_level()).is_true()
	assert_array(_visible_buttons(run.screen)).is_empty()
	for node in run.screen.find_children("*", "", true, false):
		assert_str(node.name.to_lower()).not_contains("pause")
	run.dispose()


# Scenario: Leaving the app freezes the game
func test_leaving_the_app_freezes_the_game() -> void:
	var run := GameHarness.new(self)
	run.play_to_level_1()
	var level: Node2D = run.screen
	run.key_hold(KEY_RIGHT)  # boosting when the player leaves
	run.wait(0.5)

	# The app goes to the background (or the tab is hidden).
	level._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	var distance: float = level.distance
	var clock: float = level.elapsed
	run.wait(2.0)
	assert_bool(level.frozen).is_true()
	assert_float(level.distance).is_equal(distance)
	assert_float(level.elapsed).is_equal(clock)
	assert_bool(level.motion.boosting).is_false()

	# Back again: "Tap to continue" is waiting, and nothing moves until it's tapped.
	level._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	var overlay: CanvasLayer = level.resume_overlay
	assert_bool(overlay.visible).is_true()
	assert_bool(overlay.is_waiting()).is_true()
	assert_str(overlay.get_node("%Message").text).is_equal("Tap to continue")
	run.wait(1.0)
	assert_float(level.distance).is_equal(distance)

	run.tap(overlay.get_node("%Tap"))
	assert_int(overlay.shown_count()).is_equal(3)
	run.wait(1.0)
	assert_int(overlay.shown_count()).is_equal(2)
	run.wait(1.0)
	assert_int(overlay.shown_count()).is_equal(1)
	assert_float(level.distance).is_equal(distance)  # still frozen during the countdown
	run.wait(1.05)
	assert_bool(level.frozen).is_false()
	assert_bool(overlay.visible).is_false()
	run.wait(0.5)
	assert_float(level.distance).is_greater(distance)
	run.dispose()


# Scenario: Starting the game
func test_starting_the_game() -> void:
	var run := GameHarness.new(self)

	run.tap(run.screen.get_node("%Play"))

	assert_bool(run.is_intro()).is_true()
	var intro: Node2D = run.screen
	# Play the whole intro.
	run.key_hold(KEY_UP)
	run.key_hold(KEY_DOWN)
	run.key_hold(KEY_UP, false)
	run.key_hold(KEY_DOWN, false)
	run.key_hold(KEY_RIGHT)
	run.key_hold(KEY_RIGHT, false)
	run.key_hold(KEY_LEFT)
	run.wait(intro.FREE_SECONDS + 0.1)

	assert_bool(run.is_level()).is_true()
	assert_int(run.screen.level_number).is_equal(1)
	run.dispose()

