extends GdUnitTestSuite
## Spec: features/predators.feature
## Test names must match scenario names (see tools/check_spec_coverage.py).

const KIND_NAMES := {
	"sea_bird": "sea birds",
	"dolphin": "dolphins",
	"seal": "seals",
	"shark": "sharks",
	"killer_whale": "killer whales",
	"fishing_net": "the fishing net",
}

const SPEEDS := {
	"killer whale": Tuning.KILLER_WHALE_SPEED,
	"shark": Tuning.SHARK_SPEED,
	"dolphin": Tuning.DOLPHIN_SPEED,
	"seal": Tuning.SEAL_SPEED,
	"sea bird": Tuning.SEA_BIRD_DIVE_SPEED,
}


# Scenario Outline: Predators by level
func test_predators_by_level(level: int, predators: String, test_parameters := [
	[1, "sea birds"],
	[2, "sea birds, dolphins"],
	[3, "sea birds, dolphins, seals"],
	[4, "sea birds, seals, sharks"],
	[5, "sea birds, sharks"],
	[6, "sharks, killer whales"],
	[7, "sharks, killer whales"],
	[8, "sharks, killer whales"],
	[9, "sharks, killer whales"],
	[10, "sharks, killer whales, the fishing net"],
]) -> void:
	var names := Levels.load_level(level).predator_set().map(func(k: String) -> String:
		return KIND_NAMES[k])

	assert_str(", ".join(names)).is_equal(predators)


# Scenario Outline: Sea birds appear on every level with sky
func test_sea_birds_appear_on_every_level_with_sky(level: int, appear: String, test_parameters := [
	[1, "appear"],
	[5, "appear"],
	[6, "do not appear"],
]) -> void:
	var definition := Levels.load_level(level)
	var has_birds := definition.predator_kinds.has("sea_bird")

	assert_str("appear" if has_birds else "do not appear").is_equal(appear)
	assert_bool(has_birds).is_equal(definition.sky_share > 0.0)


# Scenario Outline: Predator speeds compare as designed
func test_predator_speeds_compare_as_designed(slower: String, faster: String, test_parameters := [
	["killer whale", "shark"],
	["shark", "dolphin"],
	["shark", "seal"],
	["dolphin", "sea bird"],
	["seal", "sea bird"],
]) -> void:
	assert_float(SPEEDS[slower]).is_less(SPEEDS[faster])


# Scenario: Dolphins and seals move at the same speed
func test_dolphins_and_seals_move_at_the_same_speed() -> void:
	assert_float(Tuning.DOLPHIN_SPEED).is_equal(Tuning.SEAL_SPEED)


# Scenario: The fishing net falls as fast as a sea bird dives
func test_the_fishing_net_falls_as_fast_as_a_sea_bird_dives() -> void:
	assert_float(Tuning.FISHING_NET_FALL_SPEED).is_equal(Tuning.SEA_BIRD_DIVE_SPEED)


# Scenario: The squid is eaten by a predator
# The spec's example is a killer whale; killer whales arrive in step 8 of
# PLAN.md, and every predator eats the squid the same way, so this uses a shark.
func test_the_squid_is_eaten_by_a_predator() -> void:
	var game := LevelHarness.new(self)
	var causes := []
	game.level.died.connect(func(cause: String) -> void: causes.append(cause))
	game.put_shark_ahead(250.0)
	assert_bool(game.level.is_squid_visible()).is_true()

	while not game.level.dead and game.now < 3.0:
		game.wait(1.0 / 60.0)

	assert_bool(game.level.dead).is_true()
	assert_array(causes).contains_exactly(["a shark"])
	assert_bool(game.level.blood.is_playing()).is_true()
	assert_bool(game.router.enabled).is_false()
	var y := game.squid_y()
	game.key(KEY_UP, true)
	game.wait(0.3)
	assert_float(game.squid_y()).is_equal(y)

	assert_bool(game.level.game_over.visible).is_false()
	game.wait(Tuning.DEATH_ANIMATION_SECONDS + 0.05)
	assert_bool(game.level.game_over.visible).is_true()
	game.dispose()


# Scenario: The blue blood clouds the water and disperses
func test_the_blue_blood_clouds_the_water_and_disperses() -> void:
	var game := LevelHarness.new(self)
	game.put_shark_ahead(150.0)
	while not game.level.dead and game.now < 3.0:
		game.wait(1.0 / 60.0)
	var blood: Node2D = game.level.blood

	# A cloud spreads out from where the squid was.
	assert_bool(blood.is_playing()).is_true()
	assert_vector(blood.position).is_equal_approx(game.level.squid.position, Vector2(0.01, 0.01))
	for emitter: CPUParticles2D in blood.emitters():
		assert_bool(emitter.one_shot).is_true()
		assert_vector(emitter.texture.get_size()).is_not_equal(Vector2.ZERO)  # soft, round puffs
		# It drifts slowly and swells as it thins, rather than spraying.
		assert_float(emitter.initial_velocity_max).is_less(100.0)
		assert_float(emitter.damping_min).is_greater(0.0)
		assert_float(emitter.scale_amount_curve.sample(1.0)) \
			.is_greater(emitter.scale_amount_curve.sample(0.0))
		assert_float(emitter.color_ramp.sample(1.0).a).is_equal(0.0)
		assert_that(emitter.color).is_equal(Tuning.BLOOD_BLUE)
	# It has faded away within 3 seconds, and lingers past Game Over.
	assert_float(blood.longest_lifetime()).is_less_equal(3.0)
	assert_float(blood.longest_lifetime()).is_greater(Tuning.DEATH_ANIMATION_SECONDS)
	# Its blue isn't used anywhere else.
	assert_bool(_colour_used_elsewhere(Tuning.BLOOD_BLUE)).is_false()
	# Nothing else is shown: no gore, body parts or pools of blood.
	assert_int(blood.get_child_count()).is_equal(2)
	assert_bool(game.level.squid.visible).is_false()
	game.dispose()


## True if any other script or scene in the game uses `colour`, by its hex code.
func _colour_used_elsewhere(colour: Color) -> bool:
	var hex := colour.to_html(false).to_upper()
	for path in _files("res://scenes") + _files("res://src"):
		if path.ends_with("tuning.gd"):
			continue
		var text := FileAccess.get_file_as_string(path).to_upper()
		if text.contains(hex):
			return true
	return false


func _files(dir_path: String) -> Array[String]:
	var found: Array[String] = []
	var dir := DirAccess.open(dir_path)
	for file in dir.get_files():
		if file.ends_with(".gd") or file.ends_with(".tscn"):
			found.append(dir_path.path_join(file))
	for sub in dir.get_directories():
		found.append_array(_files(dir_path.path_join(sub)))
	return found
