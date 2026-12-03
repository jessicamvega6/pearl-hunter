extends GdUnitTestSuite
## Spec: features/audio_and_haptics.feature
## Test names must match scenario names (see tools/check_spec_coverage.py).


## A game on the title screen, with Music and Sound Effects set as given.
func _game(music: bool = true, sound_effects: bool = true) -> GameHarness:
	var run := GameHarness.new(self)
	run.game.settings.set_value("music", music)
	run.game.settings.set_value("sound_effects", sound_effects)
	return run


# Scenario: Title music plays
func test_title_music_plays() -> void:
	var run := _game()

	assert_bool(run.is_title()).is_true()
	assert_str(run.audio.current_music()).is_equal("title")
	run.dispose()


# Scenario: Level music plays
func test_level_music_plays() -> void:
	var run := _game()

	run.play_to_level_1()

	assert_str(run.audio.current_music()).is_equal("shallow")
	run.dispose()


# Scenario Outline: The music turns tense as the squid goes deeper
func test_the_music_turns_tense_as_the_squid_goes_deeper(level: int, mood: String, test_parameters := [
	[1, "playful"],
	[4, "playful"],
	[5, "tense"],
	[10, "tense"],
]) -> void:
	var run := _game()

	run.game.start_level(level)

	assert_str(run.audio.current_music()).is_equal("shallow" if mood == "playful" else "deep")
	run.dispose()


# Scenario: No music when music is off
func test_no_music_when_music_is_off() -> void:
	var run := _game(false)

	run.play_to_level_1()

	assert_str(run.audio.current_music()).is_empty()
	run.dispose()


# Scenario Outline: Sound effects play for game events
func test_sound_effects_play_for_game_events(event: String, sound: String, test_parameters := [
	["the squid collects a pearl", "pearl"],
	["the squid eats a fish", "gulp"],
	["the squid starts boosting", "whoosh"],
	["ink is deployed", "ink splash"],
	["camouflage is deployed", "shimmer"],
	["the player taps the defense button during cooldown", "denied"],
	["the squid is eaten", "chomp"],
	["the squid enters the cave", "level complete"],
	["the chomp of being eaten has finished", "game over"],
]) -> void:
	var game := LevelHarness.new(self)
	match event:
		"the squid collects a pearl":
			game.put_pearl_ahead(80.0)
			game.wait(0.6)
		"the squid eats a fish":
			game.put_fish_ahead(80.0)
			game.wait(0.6)
		"the squid starts boosting":
			game.key(KEY_RIGHT, true)
		"ink is deployed":
			game.key(KEY_LEFT, true)
		"camouflage is deployed":
			game.level.defenses.ink_charges = 0
			game.key(KEY_LEFT, true)
		"the player taps the defense button during cooldown":
			game.tap_defense_button()
			game.wait(1.0)
			game.tap_defense_button()
		"the squid is eaten":
			game.put_shark_ahead(150.0)
			game.wait(1.5)
		"the squid enters the cave":
			game.level.place_cave(game.level.distance + 150.0)
			game.wait(1.0)
		"the chomp of being eaten has finished":
			game.put_shark_ahead(150.0)
			while not game.level.dead:
				game.wait(1.0 / 60.0)
			game.wait(Tuning.GAME_OVER_SOUND_DELAY + 0.05)

	assert_array(game.audio.played).contains([sound.replace(" ", "_")])
	game.dispose()


# Scenario: The music stops for the game over sound
func test_the_music_stops_for_the_game_over_sound() -> void:
	var run := _game()
	run.play_to_level_1()
	assert_str(run.audio.current_music()).is_equal("shallow")
	var level: Node2D = run.screen
	# Note what's playing at the moment of the chomp.
	var music_at_chomp := ["?"]
	run.audio.played_sound.connect(func(sound: String) -> void:
		if sound == "chomp":
			music_at_chomp[0] = run.audio.current_music())
	level.spawn_shark(Vector2(level.distance + 150.0, level.motion.y))
	while not level.dead:
		run.wait(1.0 / 60.0)

	assert_str(music_at_chomp[0]).is_empty()  # stopped just before the chomp
	assert_array(run.audio.played).contains_exactly(["chomp"])
	run.wait(Tuning.GAME_OVER_SOUND_DELAY + 0.05)
	assert_array(run.audio.played).contains_exactly(["chomp", "game_over"])  # right after it
	assert_bool(level.game_over.visible).is_false()
	run.wait(Tuning.DEATH_ANIMATION_SECONDS)
	assert_bool(level.game_over.visible).is_true()
	assert_array(run.audio.played).contains_exactly(["chomp", "game_over"])  # only once
	# Try Again brings the level music back.
	run.tap(level.game_over.get_node("%TryAgain"))
	assert_str(run.audio.current_music()).is_equal("shallow")
	run.dispose()


# Scenario: The music stops for the cave
func test_the_music_stops_for_the_cave() -> void:
	var run := _game()
	run.play_to_level_1()
	assert_str(run.audio.current_music()).is_equal("shallow")
	var level: Node2D = run.screen
	var music_at_chime := ["?"]
	run.audio.played_sound.connect(func(sound: String) -> void:
		if sound == "level_complete":
			music_at_chime[0] = run.audio.current_music())
	level.place_cave(level.distance + 150.0)

	while not level.is_entering_cave():
		run.wait(1.0 / 60.0)

	assert_str(music_at_chime[0]).is_empty()  # stopped just before the chime
	run.wait(1.0)
	assert_bool(level.is_entering_cave()).is_true()  # the loop plays...
	assert_str(run.audio.current_music()).is_empty()  # ...without music
	run.finish_level(0)
	run.tap(level.level_complete.get_node("%NextLevel"))
	assert_str(run.audio.current_music()).is_equal("shallow")  # back for level 2
	run.dispose()


# Scenario: Sound effects still play when only music is off
func test_sound_effects_still_play_when_only_music_is_off() -> void:
	var run := _game(false, true)
	run.play_to_level_1()
	var level: Node2D = run.screen
	level.spawn_pearl(Vector2(level.distance + 80.0, level.motion.y))

	run.wait(0.6)

	assert_array(run.audio.played).contains(["pearl"])
	run.dispose()


# Scenario: No sound effects when sound effects are off
func test_no_sound_effects_when_sound_effects_are_off() -> void:
	var run := _game(true, false)
	run.play_to_level_1()
	var level: Node2D = run.screen
	level.spawn_pearl(Vector2(level.distance + 80.0, level.motion.y))

	run.wait(0.6)

	assert_int(level.pearls_collected).is_equal(1)
	assert_array(run.audio.played).is_empty()
	run.dispose()


# Scenario: Music still plays when only sound effects are off
func test_music_still_plays_when_only_sound_effects_are_off() -> void:
	var run := _game(true, false)

	run.play_to_level_1()

	assert_str(run.audio.current_music()).is_equal("shallow")
	run.dispose()


# --- Haptics -------------------------------------------------------------------

## Makes `event` happen in a fresh level and returns the harness.
func _do(event: String, haptics_on: bool = true) -> LevelHarness:
	var game := LevelHarness.new(self)
	var settings := GameSettings.load_from("user://test_haptics_%d.cfg" % randi())
	settings.haptics = haptics_on
	game.haptics.settings = settings
	match event:
		"a defense is deployed":
			game.key(KEY_LEFT, true)
		"the player taps the defense button during cooldown":
			game.tap_defense_button()
			game.wait(1.0)
			game.tap_defense_button()
		"the squid is eaten":
			game.put_shark_ahead(150.0)
			game.wait(1.5)
		"the squid enters the cave":
			game.level.place_cave(game.level.distance + 150.0)
			game.wait(1.0)
	return game


# Scenario Outline: The device vibrates for key events
func test_the_device_vibrates_for_key_events(event: String, pattern: String, test_parameters := [
	["a defense is deployed", "light"],
	["the player taps the defense button during cooldown", "double pulse"],
	["the squid is eaten", "heavy"],
	["the squid enters the cave", "success"],
]) -> void:
	var game := _do(event)

	assert_array(game.haptics.played).contains([pattern.replace(" ", "_")])
	game.dispose()


# Scenario: No vibration when haptics are off
func test_no_vibration_when_haptics_are_off() -> void:
	var game := _do("the squid is eaten", false)

	assert_bool(game.level.dead).is_true()
	assert_array(game.haptics.played).is_empty()
	game.dispose()
