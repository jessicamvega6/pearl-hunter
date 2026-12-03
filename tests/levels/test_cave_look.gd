extends GdUnitTestSuite
## The cave's rock rises above the water on levels with sky.

const CaveScene := preload("res://scenes/cave/cave.tscn")


func test_on_a_level_with_sky_the_rock_rises_out_of_the_water() -> void:
	var cave: Node2D = auto_free(CaveScene.instantiate())
	cave.waterline_y = 360.0

	assert_float(cave.headland_top()).is_greater(0.0)
	assert_float(cave.headland_top()).is_less(cave.waterline_y)


func test_with_no_sky_there_is_no_headland() -> void:
	var cave: Node2D = auto_free(CaveScene.instantiate())
	cave.waterline_y = 0.0

	assert_float(cave.headland_top()).is_equal(0.0)


func test_touching_the_cave_still_starts_at_its_face() -> void:
	var cave: Node2D = auto_free(CaveScene.instantiate())
	cave.position = Vector2(5000, 0)
	cave.waterline_y = 360.0

	assert_bool(cave.is_touched_by(Rect2(4900, 400, 99, 40))).is_false()
	assert_bool(cave.is_touched_by(Rect2(4920, 400, 80, 40))).is_true()
