extends GdUnitTestSuite
## Spec: features/energy_and_feeding.feature
## Test names must match scenario names (see tools/check_spec_coverage.py).

var _game: LevelHarness


func before_test() -> void:
	_game = LevelHarness.new(self)


func after_test() -> void:
	_game.dispose()


## Swims into a fish placed just ahead, which takes well under a second.
func _eat_one_fish() -> void:
	_game.put_fish_ahead(100.0)
	_game.wait(1.0)


# Scenario: Squid starts every level with full energy and ink
func test_squid_starts_every_level_with_full_energy_and_ink() -> void:
	assert_float(_game.energy()).is_equal(1.0)
	assert_int(_game.ink()).is_equal(3)
	assert_int(Tuning.MAX_INK_CHARGES).is_equal(3)


# Scenario: The HUD shows energy and ink
func test_the_hud_shows_energy_and_ink() -> void:
	var energy_meter: Control = _game.level.energy_meter
	var ink_meter: Control = _game.level.ink_meter

	assert_bool(energy_meter.is_visible_in_tree()).is_true()
	assert_float(energy_meter.value).is_equal(1.0)
	assert_bool(ink_meter.is_visible_in_tree()).is_true()
	assert_str(ink_meter.label_text()).is_equal("Ink 3/3")

	_game.level.defenses.ink_charges = 1
	_game.wait(0.02)
	assert_str(ink_meter.label_text()).is_equal("Ink 1/3")


# Scenario: Eating a fish restores energy
func test_eating_a_fish_restores_energy() -> void:
	_game.level.motion.energy = 0.5
	var fish := _game.put_fish_ahead(100.0)

	_game.wait(1.0)

	assert_float(_game.energy()).is_equal_approx(0.75, 0.0001)
	assert_int(_game.level.fish_left()).is_equal(0)
	assert_bool(is_instance_valid(fish) and fish.is_inside_tree()).is_false()
	assert_float(_game.level.energy_meter.value).is_equal_approx(0.75, 0.0001)


# Scenario: Energy cannot go above 100%
func test_energy_cannot_go_above_100() -> void:
	_game.level.motion.energy = 0.9

	_eat_one_fish()

	assert_float(_game.energy()).is_equal(1.0)


# Scenario: Eating a fish restores one ink charge
func test_eating_a_fish_restores_one_ink_charge() -> void:
	_game.level.defenses.ink_charges = 1

	_eat_one_fish()

	assert_int(_game.ink()).is_equal(2)
	assert_str(_game.level.ink_meter.label_text()).is_equal("Ink 2/3")


# Scenario: Ink cannot go above the maximum
func test_ink_cannot_go_above_the_maximum() -> void:
	_eat_one_fish()

	assert_int(_game.ink()).is_equal(3)
