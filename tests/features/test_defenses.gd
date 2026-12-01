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


# --- Defenses in a running level -------------------------------------------
# Scenarios that name a killer whale or dolphin use a shark: those arrive in
# step 8 of PLAN.md, and every sea creature is stunned and hunts the same way.

## A level with a shark `ahead` px in front of the squid. Returns [game, shark].
func _level_with_shark(ahead: float) -> Array:
	var game := LevelHarness.new(self)
	return [game, game.put_shark_ahead(ahead)]


## Deploys camouflage straight away (no ink left, so camouflage comes first).
func _camouflage(game: LevelHarness) -> void:
	game.level.defenses.ink_charges = 0
	game.key(KEY_LEFT, true)
	game.key(KEY_LEFT, false)


# Scenario: The HUD shows which defense is next
func test_the_hud_shows_which_defense_is_next() -> void:
	var game := LevelHarness.new(self)
	assert_int(game.level.defense_button.next_defense).is_equal(Defense.INK)

	game.tap_defense_button()
	assert_int(game.last_defense()).is_equal(Defense.INK)

	assert_int(game.level.defense_button.next_defense).is_equal(Defense.CAMOUFLAGE)
	assert_str(game.level.defense_button.label_text()).is_equal("Next: Camouflage")
	game.dispose()


# Scenario Outline: The defense button follows the player's hand
func test_the_defense_button_follows_the_player_s_hand(hand: String, button_side: String,
		meter_side: String, test_parameters := [
	["right", "right", "left"],
	["left", "left", "right"],
]) -> void:
	var game := LevelHarness.new(self, 0.0, func(level: Node) -> void:
		level.left_handed = hand == "left")
	var middle := game.level.get_viewport().get_visible_rect().size.x / 2.0
	var button_x: float = game.level.defense_button.get_global_rect().get_center().x
	var meters_x: float = game.level.meters.get_global_rect().get_center().x

	assert_str("right" if button_x > middle else "left").is_equal(button_side)
	assert_str("right" if meters_x > middle else "left").is_equal(meter_side)
	# Taps land on the button wherever it is.
	game.tap_defense_button()
	assert_int(game.last_defense()).is_equal(Defense.INK)
	game.dispose()


# Scenario: Holding the defense button does not boost
func test_holding_the_defense_button_does_not_boost() -> void:
	var game := LevelHarness.new(self)

	game.hold(1.0, game.defense_button_center())

	assert_bool(game.is_boosting()).is_false()
	assert_float(game.level.motion.forward_speed()).is_equal(Tuning.NORMAL_SWIM_SPEED)
	game.dispose()


# Scenario: The squid can defend while boosting on a touch screen
func test_the_squid_can_defend_while_boosting_on_a_touch_screen() -> void:
	var game := LevelHarness.new(self)
	game.hold(0.5)
	assert_bool(game.is_boosting()).is_true()

	game.tap_defense_button(1)

	assert_int(game.last_defense()).is_equal(Defense.INK)
	assert_bool(game.is_boosting()).is_true()
	game.dispose()


# Scenario: On desktop the defense button shows the Left arrow key
func test_on_desktop_the_defense_button_shows_the_left_arrow_key() -> void:
	var game := LevelHarness.new(self, 0.0, func(level: Node) -> void:
		level.touch_screen = false)
	assert_bool(game.level.defense_button.show_key_hint).is_true()

	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = game.defense_button_center()
	click.pressed = true
	game.router._input(click)
	click.pressed = false
	game.router._input(click)
	# Even a touch there is just a touch, not a defense, on desktop.
	game.tap_defense_button()

	assert_int(game.last_defense()).is_equal(Defense.NONE)
	game.key(KEY_LEFT, true)
	assert_int(game.last_defense()).is_equal(Defense.INK)
	game.dispose()


# Scenario: Ink stuns a predator in range
func test_ink_stuns_a_predator_in_range() -> void:
	var setup := _level_with_shark(Tuning.INK_RANGE - 20.0)
	var game: LevelHarness = setup[0]
	var shark: Node2D = setup[1]

	game.key(KEY_LEFT, true)

	assert_int(game.last_defense()).is_equal(Defense.INK)
	assert_bool(game.level.ink_cloud.is_playing()).is_true()
	assert_vector(game.level.ink_cloud.position).is_equal(game.level.squid.position)
	game.wait(0.1)
	var where := shark.position
	game.wait(2.8)
	assert_vector(shark.position).is_equal(where)
	assert_bool(shark.shows_question_marks()).is_true()
	game.dispose()


# Scenario: Ink does not affect predators out of range
func test_ink_does_not_affect_predators_out_of_range() -> void:
	var setup := _level_with_shark(Tuning.INK_RANGE + Tuning.SHARK_HIT_SIZE.x / 2.0 + 40.0)
	var game: LevelHarness = setup[0]
	var shark: Node2D = setup[1]

	game.key(KEY_LEFT, true)
	var where := shark.position
	game.wait(0.1)

	assert_vector(shark.position).is_not_equal(where)
	assert_bool(shark.is_stunned(game.level.elapsed)).is_false()
	assert_bool(shark.shows_question_marks()).is_false()
	game.dispose()


# Scenario: A predator that swims into the ink cloud is stunned
func test_a_predator_that_swims_into_the_ink_cloud_is_stunned() -> void:
	var game := LevelHarness.new(self)
	game.key(KEY_LEFT, true)
	var cloud: Vector2 = game.level.squid.position
	# Move the squid well away, so the shark wanders in instead of chasing it.
	game.level.motion.y = game.level.motion.bottom
	game.wait(1.0)
	var shark: Node2D = game.level.spawn_shark(
		cloud + Vector2(Tuning.INK_RANGE + Tuning.SHARK_HIT_SIZE.x / 2.0 + 30.0, 0))
	game.wait(0.1)
	assert_bool(shark.is_stunned(game.level.elapsed)).is_false()

	# It drifts left into the cloud.
	game.wait(0.8)

	assert_bool(shark.is_stunned(game.level.elapsed)).is_true()
	assert_bool(shark.shows_question_marks()).is_true()
	var where := shark.position
	game.wait(Tuning.INK_STUN_SECONDS - 0.5)
	assert_vector(shark.position).is_equal(where)
	game.dispose()


# Scenario: The ink cloud fades
func test_the_ink_cloud_fades() -> void:
	var game := LevelHarness.new(self)
	game.key(KEY_LEFT, true)
	var cloud: Vector2 = game.level.squid.position
	assert_int(game.level.ink_fields.size()).is_equal(1)
	assert_float(game.level.ink_cloud.lifetime).is_equal(Tuning.INK_CLOUD_SECONDS)

	game.wait(Tuning.INK_CLOUD_SECONDS + 0.05)

	assert_bool(game.level.ink_fields.is_empty()).is_true()
	var shark: Node2D = game.level.spawn_shark(cloud)
	game.wait(0.2)
	assert_bool(shark.is_stunned(game.level.elapsed)).is_false()
	assert_bool(shark.shows_question_marks()).is_false()
	game.dispose()


# Scenario: A stunned predator cannot eat the squid
func test_a_stunned_predator_cannot_eat_the_squid() -> void:
	var setup := _level_with_shark(150.0)
	var game: LevelHarness = setup[0]
	var shark: Node2D = setup[1]
	game.key(KEY_LEFT, true)
	assert_bool(shark.is_stunned(game.level.elapsed)).is_true()

	# The squid swims right through the stunned shark.
	game.wait(1.0)

	assert_bool(Feeding.squid_hitbox(game.level.squid.position).intersects(shark.hitbox()) \
		or game.level.squid.position.x > shark.position.x).is_true()
	assert_bool(game.level.dead).is_false()
	game.dispose()


# Scenario: A stunned predator recovers
func test_a_stunned_predator_recovers() -> void:
	var setup := _level_with_shark(Tuning.INK_RANGE - 20.0)
	var game: LevelHarness = setup[0]
	var shark: Node2D = setup[1]
	game.level.motion.y = game.level.motion.bottom  # keep the squid out of its way
	game.key(KEY_LEFT, true)
	game.wait(0.5)
	var where := shark.position

	game.wait(Tuning.INK_STUN_SECONDS)

	assert_vector(shark.position).is_not_equal(where)
	assert_bool(shark.shows_question_marks()).is_false()
	game.dispose()


# Scenario: Deploying camouflage
func test_deploying_camouflage() -> void:
	var game := LevelHarness.new(self)

	_camouflage(game)

	assert_int(game.last_defense()).is_equal(Defense.CAMOUFLAGE)
	assert_float(game.level.squid.modulate.a).is_equal_approx(Tuning.CAMOUFLAGE_OPACITY, 0.001)
	assert_float(Tuning.CAMOUFLAGE_OPACITY).is_equal(0.1)
	game.wait(Tuning.CAMOUFLAGE_SECONDS - 0.1)
	assert_bool(game.level.is_squid_visible()).is_false()
	game.dispose()


# Scenario: A predator touches a camouflaged squid
func test_a_predator_touches_a_camouflaged_squid() -> void:
	var game := LevelHarness.new(self)
	_camouflage(game)
	var shark := game.put_shark_ahead(150.0)

	game.wait(1.0)

	assert_bool(Feeding.squid_hitbox(game.level.squid.position).intersects(shark.hitbox()) \
		or game.level.squid.position.x > shark.position.x).is_true()
	assert_bool(game.level.dead).is_false()
	game.dispose()


# Scenario: Camouflage wears off
func test_camouflage_wears_off() -> void:
	var game := LevelHarness.new(self)
	_camouflage(game)

	game.wait(Tuning.CAMOUFLAGE_SECONDS + 0.05)

	assert_float(game.level.squid.modulate.a).is_equal(1.0)
	assert_bool(game.level.is_squid_visible()).is_true()
	game.put_shark_ahead(150.0)
	game.wait(1.0)
	assert_bool(game.level.dead).is_true()
	game.dispose()


# Scenario: A camouflaged squid can still collect pearls and eat fish
func test_a_camouflaged_squid_can_still_collect_pearls_and_eat_fish() -> void:
	var game := LevelHarness.new(self)
	_camouflage(game)
	game.level.motion.energy = 0.5
	game.put_pearl_ahead(80.0)
	game.put_fish_ahead(200.0)

	game.wait(1.2)

	assert_bool(game.level.is_squid_visible()).is_false()
	assert_int(game.level.pearls_collected).is_equal(1)
	assert_float(game.energy()).is_equal_approx(0.75, 0.0001)
	game.dispose()


# Scenario: Tapping the defense button during the cooldown does nothing
func test_tapping_the_defense_button_during_the_cooldown_does_nothing() -> void:
	var game := LevelHarness.new(self)
	game.tap_defense_button()
	game.wait(Tuning.BASE_DEFENSE_COOLDOWN - 2.0)
	assert_float(game.level.defenses.cooldown_remaining(game.level.elapsed)) \
		.is_equal_approx(2.0, 0.02)
	var charges := game.ink()

	game.tap_defense_button()

	assert_int(game.last_defense()).is_equal(Defense.INK)
	assert_int(game.ink()).is_equal(charges)
	assert_bool(game.level.defenses.is_camouflaged(game.level.elapsed)).is_false()
	assert_bool(game.level.defense_button.is_shaking()).is_true()
	game.dispose()


# Scenario: The HUD shows the remaining cooldown
func test_the_hud_shows_the_remaining_cooldown() -> void:
	var game := LevelHarness.new(self)
	var button: Control = game.level.defense_button
	assert_bool(button.is_ready()).is_true()
	game.tap_defense_button()
	game.wait(Tuning.BASE_DEFENSE_COOLDOWN - 2.0)

	var early: float = button.cooldown_progress
	game.wait(1.0)
	var later: float = button.cooldown_progress

	assert_float(early).is_between(0.0, 1.0)
	assert_float(later).is_greater(early)
	assert_bool(button.is_ready()).is_false()
	game.wait(1.05)
	assert_bool(button.is_ready()).is_true()
	game.dispose()
