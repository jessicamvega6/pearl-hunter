extends GdUnitTestSuite
## Unit tests for SeaBirdDive (screen positions).

const WATERLINE := 360.0
const SQUID := Vector2(320, 400)


func test_reach_is_a_third_of_the_way_down_the_sea() -> void:
	assert_float(SeaBirdDive.reach_y(360.0)).is_equal(480.0)
	assert_float(SeaBirdDive.reach_y(0.0)).is_equal(240.0)


func test_a_bird_waits_until_the_squid_is_close_behind_it() -> void:
	var dive := SeaBirdDive.new(200.0, 300.0)

	assert_bool(dive.should_dive(Vector2(700, 200), SQUID, true)).is_false()
	assert_bool(dive.should_dive(Vector2(610, 200), SQUID, true)).is_true()
	assert_bool(dive.should_dive(Vector2(610, 200), SQUID, false)).is_false()


func test_a_dive_aims_at_the_squid_but_no_deeper_than_reach() -> void:
	var dive := SeaBirdDive.new(200.0, 300.0)
	dive.start_dive(Vector2(600, 200), SQUID, WATERLINE)
	assert_vector(dive.target).is_equal(SQUID)

	var deep := SeaBirdDive.new(200.0, 300.0)
	deep.start_dive(Vector2(600, 200), Vector2(320, 650), WATERLINE)
	assert_vector(deep.target).is_equal(Vector2(320, 480))


func test_a_squid_that_holds_still_is_reached() -> void:
	var dive := SeaBirdDive.new(200.0, 300.0)
	dive.start_dive(Vector2(600, 200), SQUID, WATERLINE)

	while dive.state == SeaBirdDive.State.DIVING:
		dive.step(1.0 / 60.0)

	assert_vector(dive.position).is_equal(SQUID)


func test_after_its_dive_a_bird_flies_back_up_and_stays_done() -> void:
	var dive := SeaBirdDive.new(200.0, 300.0)
	dive.start_dive(Vector2(600, 200), SQUID, WATERLINE)

	for i in 120:
		dive.step(1.0 / 60.0)

	assert_int(dive.state).is_equal(SeaBirdDive.State.DONE)
	assert_float(dive.position.y).is_equal(200.0)
	assert_bool(dive.should_dive(Vector2(330, 200), SQUID, true)).is_false()
