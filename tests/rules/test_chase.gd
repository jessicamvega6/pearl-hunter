extends GdUnitTestSuite
## Unit tests for Chase. The "Sea creatures hunt a visible squid" scenario
## gets its test once dolphins, seals and killer whales exist (step 8).

const SQUID := Vector2(1000, 400)


func test_a_shark_in_sight_range_swims_straight_at_a_visible_squid() -> void:
	var shark := SQUID + Vector2(Tuning.SHARK_SIGHT_RANGE * 0.75, 0)

	var v := Chase.velocity(shark, SQUID, true, Tuning.SHARK_SPEED, Tuning.SHARK_SIGHT_RANGE)

	assert_vector(v.normalized()).is_equal_approx(Vector2.LEFT, Vector2(0.001, 0.001))
	assert_float(v.length()).is_equal_approx(Tuning.SHARK_SPEED * Tuning.NORMAL_SWIM_SPEED, 0.01)
	assert_bool(Chase.is_hunting(shark, SQUID, true, Tuning.SHARK_SIGHT_RANGE)).is_true()


func test_a_shark_chases_from_any_direction() -> void:
	var shark := SQUID + Vector2(-1, 1) * Tuning.SHARK_SIGHT_RANGE * 0.5

	var v := Chase.velocity(shark, SQUID, true, Tuning.SHARK_SPEED, Tuning.SHARK_SIGHT_RANGE)

	assert_vector(v.normalized()).is_equal_approx(Vector2(1, -1).normalized(), Vector2(0.001, 0.001))


func test_a_shark_out_of_range_only_drifts() -> void:
	var shark := SQUID + Vector2(Tuning.SHARK_SIGHT_RANGE + 1.0, 0)

	var v := Chase.velocity(shark, SQUID, true, Tuning.SHARK_SPEED, Tuning.SHARK_SIGHT_RANGE)

	assert_vector(v).is_equal(Vector2.LEFT * Tuning.PREDATOR_DRIFT_SPEED * Tuning.NORMAL_SWIM_SPEED)
	assert_bool(Chase.is_hunting(shark, SQUID, true, Tuning.SHARK_SIGHT_RANGE)).is_false()


func test_a_shark_ignores_a_squid_it_cannot_see() -> void:
	var shark := SQUID + Vector2(100, 0)

	assert_bool(Chase.is_hunting(shark, SQUID, false, Tuning.SHARK_SIGHT_RANGE)).is_false()


func test_a_boosting_squid_outruns_a_chasing_shark() -> void:
	var boost := Tuning.NORMAL_SWIM_SPEED * Tuning.BOOST_SPEED_MULTIPLIER
	var normal := Tuning.NORMAL_SWIM_SPEED

	assert_float(Tuning.SHARK_SPEED * normal).is_greater(normal)
	assert_float(Tuning.SHARK_SPEED * normal).is_less(boost)
