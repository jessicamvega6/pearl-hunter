extends GdUnitTestSuite
## Sanity checks on the ten LevelDefinition files, so hand-tuning them can't
## quietly break a level.


func test_there_are_ten_levels_numbered_in_order() -> void:
	var levels := Levels.all()

	assert_int(levels.size()).is_equal(10)
	for i in levels.size():
		assert_int(levels[i].number).is_equal(i + 1)


func test_every_level_has_pearls_and_fish_in_the_water_before_the_cave() -> void:
	for level in Levels.all():
		var waterline := level.waterline_y()
		assert_int(level.pearls.size()).is_greater(0)
		assert_int(level.fish.size()).is_greater(0)
		for at in level.pearls + level.fish:
			assert_float(at.y).is_between(waterline + Tuning.SQUID_HALF_HEIGHT, 720.0 - Tuning.SQUID_HALF_HEIGHT)
			assert_float(at.x).is_between(0.0, level.length - 200.0)


func test_every_level_has_a_pearl_total_the_rating_can_use() -> void:
	for level in Levels.all():
		assert_int(level.pearls.size()).is_greater_equal(3)


func test_sea_creatures_start_in_the_water_and_flocks_in_the_sky() -> void:
	for level in Levels.all():
		assert_int(level.predator_kinds.size()).is_equal(level.predator_positions.size())
		for i in level.predator_kinds.size():
			var kind := level.predator_kinds[i]
			var at := level.predator_positions[i]
			assert_bool(LevelDefinition.KINDS.has(kind)).is_true()
			assert_float(at.x).is_less(level.length)
			if kind == "sea_bird":
				assert_float(at.y).is_less(level.waterline_y())
			elif kind != "fishing_net":
				assert_float(at.y).is_greater(level.waterline_y())


func test_later_levels_are_longer() -> void:
	var levels := Levels.all()
	for i in range(1, levels.size()):
		assert_float(levels[i].length).is_greater(levels[i - 1].length)


func test_a_level_scene_loads_its_definition() -> void:
	var level: Node2D = auto_free(load("res://scenes/level/level.tscn").instantiate())
	level.definition = Levels.load_level(1)
	level.router = auto_free(preload("res://src/services/input_router.gd").new())
	add_child(level)
	level.set_physics_process(false)

	assert_int(level.level_number).is_equal(1)
	assert_float(level.sky_share).is_equal(0.5)
	assert_float(level.waterline_y()).is_equal(360.0)
	assert_int(level.pearls_total).is_equal(9)
	assert_int(level.fish_left()).is_equal(level.definition.fish.size())
	assert_float(level.level_length).is_equal(level.definition.length)
	assert_that(level.water_top).is_equal(level.definition.water_top)


func test_a_level_scene_spawns_the_predators_that_exist_so_far() -> void:
	var level: Node2D = auto_free(load("res://scenes/level/level.tscn").instantiate())
	level.definition = Levels.load_level(5)
	level.router = auto_free(preload("res://src/services/input_router.gd").new())
	add_child(level)
	level.set_physics_process(false)

	var kinds := Array(level.definition.predator_kinds)
	var spawned: Array = level.predators.get_children()
	var sharks: Array = spawned.filter(func(p: Node) -> bool: return p.display_name == "a shark")
	var birds: Array = spawned.filter(func(p: Node) -> bool: return p.display_name == "a sea bird")
	assert_int(sharks.size()).is_equal(kinds.count("shark"))
	assert_int(birds.size()).is_between(kinds.count("sea_bird") * Tuning.SEA_BIRD_FLOCK_MIN,
		kinds.count("sea_bird") * Tuning.SEA_BIRD_FLOCK_MAX)
	assert_int(spawned.size()).is_equal(sharks.size() + birds.size())
