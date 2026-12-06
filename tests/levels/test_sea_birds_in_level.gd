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


func test_a_bird_stunned_mid_dive_carries_on_from_where_it_stopped() -> void:
	# A stunned bird stays put in the world while the squid swims on. When the
	# stun wears off it must carry on from there, not jump back to the spot on
	# screen where it was stunned (which put birds in mid-sea out of nowhere).
	var game := LevelHarness.new(self, 0.5)
	game.level.motion.y = 420.0
	var bird: Node2D = game.level.spawn_sea_bird(Vector2(game.level.distance + 400.0, 200), 300.0)
	var stop := game.now + 3.0
	while not (bird.is_diving() and bird.position.distance_to(game.level.squid.position) < 120.0) \
			and game.now < stop:
		game.wait(1.0 / 60.0)
	game.key(KEY_LEFT, true)  # ink
	assert_bool(bird.is_stunned(game.level.elapsed)).is_true()

	game.wait(Tuning.INK_STUN_SECONDS - 0.05)
	var stunned_at: Vector2 = bird.position
	game.wait(0.1)  # the stun wears off

	var one_step := SeaBirdDive.speed() * 0.1 + 1.0
	assert_float(bird.position.distance_to(stunned_at)).is_less(one_step)
	game.dispose()
