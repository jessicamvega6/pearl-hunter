extends GdUnitTestSuite
## Spec: features/predators.feature
## Test names must match scenario names (see tools/check_spec_coverage.py).

const SPEEDS := {
	"killer whale": Tuning.KILLER_WHALE_SPEED,
	"shark": Tuning.SHARK_SPEED,
	"dolphin": Tuning.DOLPHIN_SPEED,
	"seal": Tuning.SEAL_SPEED,
	"sea bird": Tuning.SEA_BIRD_DIVE_SPEED,
}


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
	assert_bool(game.level.splash.emitting).is_true()
	assert_bool(game.router.enabled).is_false()
	var y := game.squid_y()
	game.key(KEY_UP, true)
	game.wait(0.3)
	assert_float(game.squid_y()).is_equal(y)

	assert_bool(game.level.game_over.visible).is_false()
	game.wait(Tuning.DEATH_ANIMATION_SECONDS)
	assert_bool(game.level.game_over.visible).is_true()
	game.dispose()


# Scenario: The blue blood is a brief cartoon splash
func test_the_blue_blood_is_a_brief_cartoon_splash() -> void:
	var game := LevelHarness.new(self)
	game.put_shark_ahead(150.0)
	while not game.level.dead and game.now < 3.0:
		game.wait(1.0 / 60.0)
	var splash: CPUParticles2D = game.level.splash

	# A splash of particles, all blue.
	assert_bool(splash.emitting).is_true()
	assert_bool(splash.one_shot).is_true()
	for offset in [0.0, 0.5, 1.0]:
		var color := splash.color_ramp.sample(offset)
		assert_float(color.b).is_greater(color.r)
		assert_float(color.b).is_greater(color.g)
	# Every particle is gone within 1 second.
	assert_float(splash.lifetime).is_less_equal(1.0)
	assert_float(splash.color_ramp.sample(1.0).a).is_equal(0.0)
	# Nothing else is added: no gore, body parts or pools of blood.
	assert_int(splash.get_child_count()).is_equal(0)
	assert_bool(game.level.squid.visible).is_false()
	game.dispose()
