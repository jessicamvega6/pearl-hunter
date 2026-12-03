extends GdUnitTestSuite
## Unit tests for the Haptics service.

const HapticsScript := preload("res://src/services/haptics.gd")


func test_a_device_that_cannot_vibrate_never_does() -> void:
	var haptics: Node = auto_free(HapticsScript.new())
	haptics.supported = false

	haptics.vibrate("heavy")

	assert_array(haptics.played).is_empty()


func test_every_pattern_starts_with_a_buzz() -> void:
	for name in HapticsScript.PATTERNS:
		var steps: Array = HapticsScript.PATTERNS[name]
		assert_float(steps[0]).is_between(0.0, 1.0)
		assert_int(steps.size() % 2).is_equal(0)  # strength, then buzz/gap pairs ending in a buzz
