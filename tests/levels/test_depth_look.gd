extends GdUnitTestSuite
## DepthLook and how the level scene uses it.


func test_sunlight_rays_fade_with_depth_and_are_gone_by_level_6() -> void:
	assert_float(DepthLook.light_rays(1)).is_equal(1.0)
	for n in range(2, 11):
		assert_float(DepthLook.light_rays(n)).is_less_equal(DepthLook.light_rays(n - 1))
	assert_float(DepthLook.light_rays(6)).is_equal(0.0)


func test_glowing_specks_appear_from_level_7_and_grow() -> void:
	for n in range(1, 7):
		assert_int(DepthLook.glow_specks(n)).is_equal(0)
	for n in range(8, 11):
		assert_int(DepthLook.glow_specks(n)).is_greater(DepthLook.glow_specks(n - 1))
	assert_int(DepthLook.glow_specks(7)).is_greater(0)


func test_bubbles_dim_and_the_hud_darkens_in_the_deep() -> void:
	assert_float(DepthLook.bubble_alpha(10)).is_less(DepthLook.bubble_alpha(1))
	assert_float(DepthLook.hud_backdrop(10).get_luminance()) \
		.is_less(DepthLook.hud_backdrop(1).get_luminance())


func test_a_shallow_level_gets_sunlight_and_no_specks() -> void:
	var game := LevelHarness.new(self, 0.5)
	assert_int(game.level.scenery.glow_specks).is_equal(0)
	assert_float(DepthLook.light_rays(game.level.level_number)).is_greater(0.0)
	game.dispose()


func test_a_deep_level_gets_specks_and_a_darker_hud() -> void:
	var game := LevelHarness.new(self, 0.0, func(level: Node) -> void: level.level_number = 9)
	assert_int(game.level.scenery.glow_specks).is_equal(DepthLook.glow_specks(9))
	assert_that(game.level.pearl_counter.backdrop).is_equal(DepthLook.hud_backdrop(9))
	var panel: Panel = game.level.meters.get_node("Panel")
	assert_that((panel.get_theme_stylebox("panel") as StyleBoxFlat).bg_color) \
		.is_equal(DepthLook.hud_backdrop(9))
	game.dispose()
