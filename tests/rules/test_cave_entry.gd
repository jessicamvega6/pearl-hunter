extends GdUnitTestSuite
## Unit tests for the CaveEntry animation path.

const START := Vector2(1000, 400)
const MOUTH := Vector2(1120, 420)


func test_the_loop_starts_and_ends_where_the_squid_touched_the_rock() -> void:
	var entry := CaveEntry.new(START, MOUTH, 30.0, 690.0)

	assert_vector(entry.sample(0.0).position).is_equal_approx(START, Vector2(0.01, 0.01))
	assert_vector(entry.sample(Tuning.CAVE_LOOP_SECONDS - 0.0001).position) \
		.is_equal_approx(START, Vector2(0.5, 0.5))


func test_the_loop_never_goes_into_the_rock() -> void:
	var entry := CaveEntry.new(START, MOUTH, 30.0, 690.0)

	for i in 50:
		var t := Tuning.CAVE_LOOP_SECONDS * i / 50.0
		assert_float(entry.sample(t).position.x).is_less_equal(START.x + 0.01)


func test_the_loop_goes_up_first_and_stays_in_the_water() -> void:
	var entry := CaveEntry.new(Vector2(1000, 400), MOUTH, 360.0, 690.0)

	assert_float(entry.sample(0.15).position.y).is_less(400.0)
	for i in 50:
		var y: float = entry.sample(Tuning.CAVE_LOOP_SECONDS * i / 50.0).position.y
		assert_float(y).is_between(360.0 - 0.01, 690.0 + 0.01)
	assert_float(entry.radius).is_equal(40.0)


func test_the_squid_swims_into_the_mouth_and_fades_out() -> void:
	var entry := CaveEntry.new(START, MOUTH, 30.0, 690.0)
	var end := entry.sample(Tuning.CAVE_LOOP_SECONDS + Tuning.CAVE_SWIM_IN_SECONDS)

	assert_vector(end.position).is_equal_approx(MOUTH, Vector2(0.01, 0.01))
	assert_float(end.alpha).is_equal(0.0)
	assert_float(end.scale).is_equal(0.5)
	assert_float(entry.sample(0.5).alpha).is_equal(1.0)


func test_the_animation_finishes_after_a_short_pause() -> void:
	var entry := CaveEntry.new(START, MOUTH, 30.0, 690.0)

	assert_bool(entry.is_done(CaveEntry.duration() - 0.01)).is_false()
	assert_bool(entry.is_done(CaveEntry.duration())).is_true()
	assert_float(CaveEntry.duration()).is_less(2.5)


func test_the_squid_swells_at_the_top_of_the_loop() -> void:
	var entry := CaveEntry.new(START, MOUTH, 30.0, 690.0)

	assert_float(entry.sample(0.0).scale).is_equal(1.0)
	assert_float(entry.sample(Tuning.CAVE_LOOP_SECONDS / 2.0).scale) \
		.is_equal_approx(1.0 + Tuning.CAVE_LOOP_POP, 0.001)
	assert_bool(entry.sample(0.2).looping).is_true()
	assert_bool(entry.sample(Tuning.CAVE_LOOP_SECONDS + 0.1).looping).is_false()

