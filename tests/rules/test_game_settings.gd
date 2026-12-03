extends GdUnitTestSuite
## Unit tests for GameSettings.

var _path: String


func before_test() -> void:
	_path = "user://test_game_settings_%d.cfg" % randi()


func after_test() -> void:
	DirAccess.remove_absolute(_path)


func test_everything_is_on_and_no_hand_is_chosen_by_default() -> void:
	var settings := GameSettings.load_from(_path)

	assert_bool(settings.music).is_true()
	assert_bool(settings.sound_effects).is_true()
	assert_bool(settings.haptics).is_true()
	assert_str(settings.hand).is_empty()
	assert_bool(settings.is_left_handed()).is_false()


func test_changes_save_straight_away_and_load_back() -> void:
	var settings := GameSettings.load_from(_path)
	settings.set_value("music", false)
	settings.set_value("hand", "left")

	var reloaded := GameSettings.load_from(_path)

	assert_bool(reloaded.music).is_false()
	assert_bool(reloaded.sound_effects).is_true()
	assert_bool(reloaded.is_left_handed()).is_true()


func test_changing_a_setting_announces_it() -> void:
	var settings := GameSettings.load_from(_path)
	var heard := [0]
	settings.changed.connect(func() -> void: heard[0] += 1)

	settings.set_value("haptics", false)

	assert_int(heard[0]).is_equal(1)
