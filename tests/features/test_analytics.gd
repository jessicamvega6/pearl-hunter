extends GdUnitTestSuite
## Spec: features/analytics.feature
## Test names must match scenario names (see tools/check_spec_coverage.py).

const AnalyticsScript := preload("res://src/services/analytics.gd")

var _paths: Array[String] = []


func after_test() -> void:
	for path in _paths:
		DirAccess.remove_absolute(path)
	_paths.clear()


## An analytics service that records events (not in the tree, so nothing is
## sent), saving its ID to `path`.
func _analytics(path: String) -> Node:
	var analytics: Node = auto_free(AnalyticsScript.new())
	analytics.enabled = true
	analytics.path = path
	return analytics


func _new_path() -> String:
	var path := "user://test_analytics_%d.cfg" % randi()
	_paths.append(path)
	return path


# Scenario: A new player is counted the first time the game opens
func test_a_new_player_is_counted_the_first_time_the_game_opens() -> void:
	var path := _new_path()
	var analytics := _analytics(path)

	analytics.app_opened()

	var saved := ConfigFile.new()
	assert_int(saved.load(path)).is_equal(OK)
	var id: String = saved.get_value("player", "id", "")
	assert_int(id.length()).is_equal(36)  # a UUID
	assert_str(analytics.player_id).is_equal(id)
	assert_array(analytics.sent_events()).is_equal(["first_open", "app_opened"])
	for payload in analytics.sent:
		assert_str(payload["distinct_id"]).is_equal(id)


# Scenario: A returning player keeps the same anonymous ID
func test_a_returning_player_keeps_the_same_anonymous_id() -> void:
	var path := _new_path()
	var first := _analytics(path)
	first.app_opened()

	var again := _analytics(path)
	again.app_opened()

	assert_str(again.player_id).is_equal(first.player_id)
	assert_array(again.sent_events()).is_equal(["app_opened"])
	assert_str(again.sent[0]["distinct_id"]).is_equal(first.player_id)


# Scenario Outline: Each dive started counts as a play
func test_each_dive_started_counts_as_a_play(screen: String, button: String, test_parameters := [
	["title screen", "Play"],
	["Game Over screen", "Try Again"],
]) -> void:
	var run := GameHarness.new(self)
	var tapped: Button
	if screen == "title screen":
		tapped = run.screen.get_node("%Play")
	else:
		run.play_to_level_1()
		run.get_eaten()
		run.analytics.sent.clear()
		tapped = run.screen.game_over.get_node("%TryAgain")
	assert_str(tapped.text).is_equal(button)

	run.tap(tapped)

	assert_array(run.analytics.sent_events()).contains(["dive_started"])
	assert_int(run.analytics.sent_events().count("dive_started")).is_equal(1)
	run.dispose()


# Scenario: Each level started is recorded with its number
func test_each_level_started_is_recorded_with_its_number() -> void:
	var run := GameHarness.new(self)
	run.play_to_level_1()
	var level: Node2D = run.screen
	run.finish_level(0)
	run.analytics.sent.clear()

	run.tap(level.level_complete.get_node("%NextLevel"))

	assert_array(run.analytics.sent_events()).is_equal(["level_started"])
	assert_int(run.analytics.sent[0]["properties"]["level"]).is_equal(2)
	run.dispose()


# Scenario: Events carry no personal information
func test_events_carry_no_personal_information() -> void:
	var run := GameHarness.new(self)
	run.play_to_level_1()

	assert_array(run.analytics.sent).is_not_empty()
	for payload: Dictionary in run.analytics.sent:
		assert_array(payload.keys()).contains_exactly_in_any_order(
			["api_key", "event", "distinct_id", "properties"])
		assert_str(payload["distinct_id"]).is_equal(run.analytics.player_id)
		var allowed := ["platform", "app_version", "$lib"]
		if payload["event"] == "level_started":
			allowed.append("level")
		assert_array(payload["properties"].keys()).contains_exactly_in_any_order(allowed)
	run.dispose()


# Scenario: Nothing is sent when analytics are turned off
func test_nothing_is_sent_when_analytics_are_turned_off() -> void:
	# The real service, as the editor and test runs build it: no key, debug build.
	var fresh: Node = auto_free(AnalyticsScript.new())
	assert_bool(fresh.enabled).is_false()

	var run := GameHarness.new(self, "", func(game: Node) -> void:
		game.analytics.enabled = false)
	run.play_to_level_1()

	assert_array(run.analytics.sent).is_empty()
	assert_str(run.analytics.player_id).is_empty()
	assert_bool(FileAccess.file_exists(run.analytics.path)).is_false()
	assert_bool(run.is_level()).is_true()
	assert_int(run.screen.level_number).is_equal(1)
	run.dispose()
