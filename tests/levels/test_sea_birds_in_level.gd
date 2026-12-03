extends GdUnitTestSuite
## Sea birds in a running level, beyond what the scenarios cover.


func test_a_sea_bird_that_reaches_a_visible_squid_eats_it() -> void:
	var game := LevelHarness.new(self, 0.5)
	game.level.motion.y = 420.0
	var causes := []
	game.level.died.connect(func(cause: String) -> void: causes.append(cause))
	game.level.spawn_sea_bird(Vector2(game.level.distance + 400.0, 200), 300.0)

	var stop := game.now + 3.0
	while not game.level.dead and game.now < stop:
		game.wait(1.0 / 60.0)

	assert_array(causes).contains_exactly(["a sea bird"])
	game.dispose()


func test_a_squid_that_moves_out_of_the_way_dodges_the_dive() -> void:
	var game := LevelHarness.new(self, 0.5)
	game.level.motion.y = 420.0
	var bird: Node2D = game.level.spawn_sea_bird(Vector2(game.level.distance + 400.0, 200), 300.0)
	var stop := game.now + 3.0
	while not bird.is_diving() and game.now < stop:
		game.wait(1.0 / 60.0)

	game.key(KEY_DOWN, true)  # dive away, below the birds' reach
	game.wait(2.0)

	assert_bool(game.level.dead).is_false()
	game.dispose()
