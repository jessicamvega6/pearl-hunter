extends GdUnitTestSuite
## Unit tests for InkField.

const CENTER := Vector2(1000, 400)


func _predator(at: Vector2) -> Node2D:
	var node: Node2D = auto_free(Node2D.new())
	node.position = at
	return node


func test_predators_inside_are_stunned_and_outside_are_not() -> void:
	var field := InkField.new(CENTER, 0.0)
	var inside := _predator(CENTER + Vector2(Tuning.INK_RANGE - 1.0, 0))
	var outside := _predator(CENTER + Vector2(Tuning.INK_RANGE + 1.0, 0))

	assert_array(field.new_victims([inside, outside], 0.0)).contains_exactly([inside])


func test_a_predator_swimming_in_later_is_stunned() -> void:
	var field := InkField.new(CENTER, 0.0)
	var shark := _predator(CENTER + Vector2(400, 0))
	assert_array(field.new_victims([shark], 0.0)).is_empty()

	shark.position = CENTER + Vector2(100, 0)

	assert_array(field.new_victims([shark], 1.0)).contains_exactly([shark])


func test_each_cloud_stuns_a_predator_only_once() -> void:
	var field := InkField.new(CENTER, 0.0)
	var shark := _predator(CENTER)

	assert_array(field.new_victims([shark], 0.0)).contains_exactly([shark])
	assert_array(field.new_victims([shark], 1.0)).is_empty()


func test_a_faded_cloud_stuns_nothing() -> void:
	var field := InkField.new(CENTER, 0.0)
	var shark := _predator(CENTER)

	assert_bool(field.is_active(Tuning.INK_CLOUD_SECONDS)).is_false()
	assert_array(field.new_victims([shark], Tuning.INK_CLOUD_SECONDS)).is_empty()


func test_a_predator_is_stunned_as_soon_as_its_body_touches_the_cloud() -> void:
	var field := InkField.new(CENTER, 0.0)
	var body := Rect2(CENTER + Vector2(Tuning.INK_RANGE - 5.0, -20), Vector2(140, 40))

	assert_bool(field.touches(body)).is_true()
	assert_bool(field.touches(body.grow_individual(-10.0, 0, 0, 0))).is_false()

