extends GdUnitTestSuite
## Unit tests for DiveProgress.


func test_a_dive_starts_on_level_1_with_no_pearls() -> void:
	var dive := DiveProgress.new()

	assert_int(dive.level).is_equal(1)
	assert_int(dive.pearl_total).is_equal(0)


func test_finishing_levels_adds_pearls_and_moves_on() -> void:
	var dive := DiveProgress.new()
	dive.finish_level(6)
	dive.advance()
	dive.finish_level(9)

	assert_int(dive.level).is_equal(2)
	assert_int(dive.pearl_total).is_equal(15)


func test_the_tenth_level_is_the_last() -> void:
	var dive := DiveProgress.new()
	for i in 9:
		dive.advance()

	assert_int(dive.level).is_equal(10)
	assert_bool(dive.is_final_level()).is_true()
	dive.advance()
	assert_int(dive.level).is_equal(10)


func test_starting_over_resets_level_and_pearls() -> void:
	var dive := DiveProgress.new()
	dive.finish_level(9)
	dive.advance()

	dive.start_over()

	assert_int(dive.level).is_equal(1)
	assert_int(dive.pearl_total).is_equal(0)
