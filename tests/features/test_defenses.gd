extends GdUnitTestSuite
## Spec: features/defenses.feature
## Test names must match scenario names (see tools/check_spec_coverage.py).

const Defense = DefenseSystem.Defense


## Deploys at the first moment the cooldown is ready, starting at `start`.
## Returns the time of the deployment.
func _deploy_when_ready(defenses: DefenseSystem, start: float) -> float:
	var now := start + defenses.cooldown_remaining(start)
	defenses.try_deploy(now)
	return now


# Scenario: The first defense in a level is ink
func test_the_first_defense_in_a_level_is_ink() -> void:
	var defenses := DefenseSystem.new()

	assert_int(defenses.try_deploy(0.0)).is_equal(Defense.INK)


# Scenario Outline: Defenses alternate
func test_defenses_alternate(deploys_before: int, last: int, next: int, test_parameters := [
	[1, Defense.INK, Defense.CAMOUFLAGE],
	[2, Defense.CAMOUFLAGE, Defense.INK],
]) -> void:
	var defenses := DefenseSystem.new()
	var now := 0.0
	for i in deploys_before:
		now = _deploy_when_ready(defenses, now)
	assert_int(defenses.last_used).is_equal(last)

	now += defenses.cooldown_remaining(now)

	assert_int(defenses.try_deploy(now)).is_equal(next)


# Scenario: Deploying ink uses one ink charge
func test_deploying_ink_uses_one_ink_charge() -> void:
	var defenses := DefenseSystem.new()
	defenses.ink_charges = 2

	assert_int(defenses.try_deploy(0.0)).is_equal(Defense.INK)
	assert_int(defenses.ink_charges).is_equal(1)


# Scenario: Camouflage is used when ink is next but the squid is out of ink
func test_camouflage_is_used_when_ink_is_next_but_the_squid_is_out_of_ink() -> void:
	var defenses := DefenseSystem.new()
	defenses.ink_charges = 0
	assert_int(defenses.next_defense()).is_equal(Defense.INK)

	assert_int(defenses.try_deploy(0.0)).is_equal(Defense.CAMOUFLAGE)
	assert_int(defenses.ink_charges).is_equal(0)


# Scenario: The first defense uses the base cooldown
func test_the_first_defense_uses_the_base_cooldown() -> void:
	var defenses := DefenseSystem.new()

	defenses.try_deploy(100.0)

	assert_float(defenses.current_cooldown).is_equal(3.0)


# Scenario Outline: The cooldown escalates with rapid use and resets after a 10-second gap
func test_the_cooldown_escalates_with_rapid_use_and_resets_after_a_10_second_gap(
	gap: float, previous: float, expected: float, test_parameters := [
		[3.0, 3.0, 6.0],
		[10.0, 3.0, 6.0],
		[6.0, 6.0, 12.0],
		[11.0, 3.0, 3.0],
		[12.0, 12.0, 3.0],
	]) -> void:
	var defenses := DefenseSystem.new()
	# Given the previous cooldown was <previous> seconds: deploy as soon as
	# the cooldown allows until the cooldown reaches <previous>.
	var last_deploy := 0.0
	defenses.try_deploy(last_deploy)
	while defenses.current_cooldown < previous:
		last_deploy = _deploy_when_ready(defenses, last_deploy)
	assert_float(defenses.current_cooldown).is_equal(previous)

	# When the player deploys a defense <gap> seconds after the previous one
	var deployed := defenses.try_deploy(last_deploy + gap)

	assert_int(deployed).is_not_equal(Defense.NONE)
	assert_float(defenses.current_cooldown).is_equal(expected)
