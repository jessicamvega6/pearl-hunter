extends GdUnitTestSuite
## Spec: features/pearls_and_levels.feature
## Test names must match scenario names (see tools/check_spec_coverage.py).


# Scenario Outline: Pearl rating (both Examples tables)
func test_pearl_rating(total: int, collected: int, expected: int, test_parameters := [
	[9, 0, 0],
	[9, 2, 0],
	[9, 3, 1],
	[9, 5, 1],
	[9, 6, 2],
	[9, 8, 2],
	[9, 9, 3],
	[10, 3, 0],
	[10, 4, 1],
	[10, 6, 1],
	[10, 7, 2],
	[10, 9, 2],
	[10, 10, 3],
]) -> void:
	assert_int(PearlRating.for_level(collected, total)).is_equal(expected)
