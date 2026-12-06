extends GdUnitTestSuite
## The game over sound when caught in the net, where there's no chomp.


func test_caught_in_the_net_the_music_stops_and_the_sound_waits_for_game_over() -> void:
	var game := LevelHarness.new(self)
	game.audio.play_music("deep")
	var net: Node2D = game.level.spawn_fishing_net(game.level.distance + Tuning.FISHING_NET_DROP_AHEAD)
	var stop := game.now + 9.0
	while not game.level.dead and game.now < stop:
		game.wait(1.0 / 60.0)

	assert_object(game.level.caught_in).is_same(net)
	assert_str(game.audio.current_music()).is_empty()
	assert_array(game.audio.played).not_contains(["game_over", "chomp"])
	stop = game.now + Tuning.REEL_UP_START_SECONDS + ReelUpPath.total_seconds() + 1.0
	while not game.level.game_over.visible and game.now < stop:
		game.wait(1.0 / 60.0)
	assert_array(game.audio.played).contains_exactly(["game_over"])
	game.dispose()
