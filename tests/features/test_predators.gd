extends GdUnitTestSuite
## Spec: features/predators.feature
## Test names must match scenario names (see tools/check_spec_coverage.py).

const Defense = DefenseSystem.Defense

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


# Scenario: The fishing net falls at half the squid's speed
func test_the_fishing_net_falls_at_half_the_squid_s_speed() -> void:
	assert_float(Tuning.FISHING_NET_FALL_SPEED * Tuning.NORMAL_SWIM_SPEED) \
		.is_equal(Tuning.NORMAL_SWIM_SPEED / 2.0)


# Scenario Outline: Sea creatures hunt a visible squid
func test_sea_creatures_hunt_a_visible_squid(predator: String, test_parameters := [
	["killer whale"],
	["shark"],
	["dolphin"],
	["seal"],
]) -> void:
	var game := LevelHarness.new(self)
	var creature := game.put_creature_ahead(predator.replace(" ", "_"), 700.0)
	game.level.motion.y = 300.0  # a little above it, so "toward the squid" is clear
	assert_bool(game.level.is_squid_visible()).is_true()
	assert_bool(creature.is_hunting(game.level.squid.position, true)).is_false()

	_wait_until(game, func() -> bool:
		return creature.position.distance_to(game.level.squid.position) <= creature.sight_range, 4.0)
	game.wait(0.05)

	var toward: Vector2 = (game.level.squid.position - creature.position).normalized()
	assert_bool(creature.is_hunting(game.level.squid.position, true)).is_true()
	assert_float(creature.velocity.normalized().dot(toward)).is_greater(0.99)
	assert_float(creature.velocity.length()).is_equal_approx(
		creature.speed * Tuning.NORMAL_SWIM_SPEED, 0.5)
	game.dispose()


# Scenario: Predators do not hunt a camouflaged squid
func test_predators_do_not_hunt_a_camouflaged_squid() -> void:
	var game := LevelHarness.new(self)
	var dolphin := game.put_creature_ahead("dolphin", Tuning.DOLPHIN_SIGHT_RANGE + 200.0)
	game.level.motion.y = 250.0
	game.level.defenses.ink_charges = 0
	game.key(KEY_LEFT, true)
	assert_bool(game.level.is_squid_visible()).is_false()

	game.wait(0.8)

	assert_float(dolphin.position.distance_to(game.level.squid.position)).is_less(dolphin.sight_range)
	assert_bool(dolphin.is_hunting(game.level.squid.position, game.level.is_squid_visible())).is_false()
	# It only drifts along; it doesn't turn toward the squid above it.
	assert_float(dolphin.velocity.y).is_equal(0.0)
	game.dispose()


# Scenario: Killer whales have the largest body
func test_killer_whales_have_the_largest_body() -> void:
	var whale_area := Tuning.KILLER_WHALE_HIT_SIZE.x * Tuning.KILLER_WHALE_HIT_SIZE.y
	for size in [Tuning.SHARK_HIT_SIZE, Tuning.DOLPHIN_HIT_SIZE, Tuning.SEAL_HIT_SIZE,
			Tuning.SEA_BIRD_HIT_SIZE]:
		assert_float(whale_area).is_greater(size.x * size.y)
		assert_float(Tuning.KILLER_WHALE_HIT_SIZE.x).is_greater(size.x)

	# Touching the tip of its tail counts too, not just its mouth: the whale
	# faces left, so its tail is the right-hand end of its body.
	var game := LevelHarness.new(self)
	var squid: Vector2 = game.level.squid.position
	var whale: Node2D = game.level.spawn_sea_creature("killer_whale", squid)
	whale.position.x = squid.x - Tuning.SQUID_HIT_SIZE.x / 2.0 - Tuning.KILLER_WHALE_HIT_SIZE.x / 2.0 + 10.0
	var overlap := Feeding.squid_hitbox(squid).intersection(whale.hitbox())
	assert_float(overlap.size.x).is_equal_approx(10.0, 0.01)
	assert_float(overlap.position.x).is_greater(whale.position.x + Tuning.KILLER_WHALE_HIT_SIZE.x / 2.0 - 11.0)

	game.level._check_eaten()

	assert_bool(game.level.dead).is_true()
	game.dispose()


# Scenario: The squid is eaten by a predator
func test_the_squid_is_eaten_by_a_predator() -> void:
	var game := LevelHarness.new(self)
	var causes := []
	game.level.died.connect(func(cause: String) -> void: causes.append(cause))
	var whale := game.put_creature_ahead("killer_whale", 400.0)
	assert_bool(whale.is_stunned(game.level.elapsed)).is_false()
	assert_bool(game.level.is_squid_visible()).is_true()

	while not game.level.dead and game.now < 3.0:
		game.wait(1.0 / 60.0)

	assert_bool(game.level.dead).is_true()
	assert_array(causes).contains_exactly(["a killer whale"])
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


# --- Sea birds ---------------------------------------------------------------

## Level 1 (half sky) with the squid at `squid_y` on screen.
func _bird_level(squid_y: float) -> LevelHarness:
	var game := LevelHarness.new(self, 0.5)
	game.level.motion.y = squid_y
	return game


## A bird gliding at `sky_y`, `ahead` px in front of the squid, that dives
## when the squid is `dive_ahead` px behind it.
func _bird_ahead(game: LevelHarness, ahead: float, dive_ahead: float, sky_y := 200.0) -> Node2D:
	return game.level.spawn_sea_bird(Vector2(game.level.distance + ahead, sky_y), dive_ahead)


func _wait_until(game: LevelHarness, done: Callable, limit := 5.0) -> void:
	var stop := game.now + limit
	while not done.call() and game.now < stop:
		game.wait(1.0 / 60.0)


# Scenario: Sea birds arrive in a group
func test_sea_birds_arrive_in_a_group() -> void:
	var game := LevelHarness.new(self, 0.5)
	for x in [3000.0, 5200.0, 7400.0, 9100.0, 11300.0]:
		var flock: Array[Node2D] = game.level.spawn_sea_bird_flock(Vector2(x, 200))
		assert_int(flock.size()).is_between(Tuning.SEA_BIRD_FLOCK_MIN, Tuning.SEA_BIRD_FLOCK_MAX)
		for bird in flock:
			assert_float(bird.position.y).is_less(game.level.waterline_y())
	assert_int(Tuning.SEA_BIRD_FLOCK_MIN).is_equal(5)
	assert_int(Tuning.SEA_BIRD_FLOCK_MAX).is_equal(8)
	game.dispose()


# Scenario: A sea bird dives toward the squid
func test_a_sea_bird_dives_toward_the_squid() -> void:
	var game := _bird_level(420.0)  # in the top third of the sea (360 to 480)
	var bird := _bird_ahead(game, 400.0, 300.0)

	_wait_until(game, func() -> bool: return bird.is_diving())

	assert_bool(bird.is_diving()).is_true()
	var squid_on_screen := Vector2(Tuning.SQUID_SCREEN_X, 420.0)
	assert_vector(bird.dive.target).is_equal(squid_on_screen)
	# The squid moving away afterwards doesn't change where the bird dives.
	game.key(KEY_DOWN, true)
	game.wait(0.1)
	assert_vector(bird.dive.target).is_equal(squid_on_screen)
	game.dispose()


# Scenario: Sea birds cannot reach below the top third of the sea
func test_sea_birds_cannot_reach_below_the_top_third_of_the_sea() -> void:
	var game := _bird_level(600.0)  # below the top third
	var reach := SeaBirdDive.reach_y(game.level.waterline_y())
	var flock: Array[Node2D] = game.level.spawn_sea_bird_flock(
		Vector2(game.level.distance + 500.0, 200), Tuning.SEA_BIRD_FLOCK_MAX)
	var deepest := 0.0

	for i in 300:
		game.wait(1.0 / 60.0)
		for bird in flock:
			deepest = maxf(deepest, bird.position.y)

	assert_float(reach).is_equal(480.0)
	assert_float(deepest).is_less_equal(reach + 0.01)
	assert_float(deepest).is_greater(game.level.waterline_y())  # they did dive
	assert_bool(game.level.dead).is_false()
	game.dispose()


# Scenario: Sea birds do not chase the squid
func test_sea_birds_do_not_chase_the_squid() -> void:
	var game := _bird_level(600.0)
	var bird := _bird_ahead(game, 400.0, 300.0)
	_wait_until(game, func() -> bool: return bird.is_diving())

	_wait_until(game, func() -> bool: return bird.dive.state == SeaBirdDive.State.DONE)

	assert_int(bird.dive.state).is_equal(SeaBirdDive.State.DONE)
	assert_float(bird.position.y).is_less(game.level.waterline_y())
	var where := bird.position
	game.wait(2.0)
	assert_vector(bird.position).is_equal(where)  # back in the sky, no second dive
	game.dispose()


# Scenario: Camouflage protects the squid from sea birds
func test_camouflage_protects_the_squid_from_sea_birds() -> void:
	var game := _bird_level(420.0)
	var bird := _bird_ahead(game, 400.0, 300.0)
	_wait_until(game, func() -> bool: return bird.is_diving())
	game.level.defenses.ink_charges = 0
	game.key(KEY_LEFT, true)
	assert_bool(game.level.is_squid_visible()).is_false()

	_wait_until(game, func() -> bool:
		return bird.dive.state != SeaBirdDive.State.DIVING, 2.0)

	assert_bool(Feeding.squid_hitbox(game.level.squid.position).intersects(bird.hitbox())).is_true()
	assert_bool(game.level.dead).is_false()
	game.dispose()


# Scenario: Ink stuns a diving sea bird
func test_ink_stuns_a_diving_sea_bird() -> void:
	var game := _bird_level(420.0)
	var bird := _bird_ahead(game, 400.0, 300.0)
	_wait_until(game, func() -> bool:
		return bird.is_diving() and bird.position.distance_to(game.level.squid.position) < 120.0)

	game.key(KEY_LEFT, true)

	assert_int(game.last_defense()).is_equal(Defense.INK)
	assert_bool(bird.is_stunned(game.level.elapsed)).is_true()
	var where := bird.position
	game.wait(Tuning.INK_STUN_SECONDS - 0.1)
	assert_vector(bird.position).is_equal(where)
	assert_bool(bird.shows_question_marks()).is_true()
	assert_bool(game.level.dead).is_false()
	game.dispose()


# Scenario: A stunned sea bird gives up its dive
func test_a_stunned_sea_bird_gives_up_its_dive() -> void:
	var game := _bird_level(420.0)
	var bird := _bird_ahead(game, 400.0, 300.0)
	_wait_until(game, func() -> bool:
		return bird.is_diving() and bird.position.distance_to(game.level.squid.position) < 120.0)
	game.key(KEY_LEFT, true)
	game.wait(Tuning.INK_STUN_SECONDS + 0.05)
	assert_bool(bird.is_stunned(game.level.elapsed)).is_false()

	var behind: float = game.level.squid.position.x - bird.position.x
	var last_y: float = bird.position.y
	var climbed := true
	for i in 240:  # 4 seconds
		game.wait(1.0 / 60.0)
		climbed = climbed and bird.position.y <= last_y
		last_y = bird.position.y
		if bird.dive.state == SeaBirdDive.State.DONE:
			break

	assert_bool(climbed).is_true()  # never back down toward the squid
	# Straight up: it stays as far behind the squid as the stun left it.
	assert_float(game.level.squid.position.x - bird.position.x).is_equal_approx(behind, 1.0)
	assert_float(behind).is_greater(320.0)  # off the left of the screen
	assert_int(bird.dive.state).is_equal(SeaBirdDive.State.DONE)
	assert_float(bird.position.y).is_less(game.level.waterline_y())
	assert_bool(game.level.dead).is_false()
	game.dispose()



# --- The fishing net ---------------------------------------------------------

## Level 10 (no sky).
func _net_level() -> LevelHarness:
	return LevelHarness.new(self, 0.0, func(level: Node) -> void: level.level_number = 10)


# Scenario: The fishing net drops from above without warning
func test_the_fishing_net_drops_from_above_without_warning() -> void:
	var game := _net_level()
	var net: Node2D = game.level.spawn_fishing_net(
		game.level.distance + Tuning.FISHING_NET_DROP_AHEAD + 400.0)
	var world_nodes: int = game.level.world.get_child_count()
	var hud_nodes: int = game.level.get_node("HUD").get_child_count()

	# Before it drops there's nothing to see: no net, shadow or warning.
	game.wait(1.0)
	assert_int(net.drop.state).is_equal(NetDrop.State.WAITING)
	assert_bool(net.visible).is_false()
	assert_bool(net.hitbox().has_area()).is_false()
	assert_int(game.level.world.get_child_count()).is_equal(world_nodes)
	assert_int(game.level.get_node("HUD").get_child_count()).is_equal(hud_nodes)

	_wait_until(game, func() -> bool: return net.drop.state == NetDrop.State.FALLING)
	assert_bool(net.visible).is_true()
	assert_float(net.drop.bottom()).is_less(30.0)  # it comes from above the screen
	var top: float = net.drop.top
	game.wait(0.25)
	assert_float(net.drop.top - top).is_equal_approx(
		Tuning.FISHING_NET_FALL_SPEED * Tuning.NORMAL_SWIM_SPEED * 0.25, 1.0)
	# It falls all the way through the water to the seabed.
	game.level.motion.y = game.level.motion.top  # (out of its way, for this test)
	_wait_until(game, func() -> bool: return net.drop.state != NetDrop.State.FALLING, 9.0)
	assert_float(net.drop.bottom()).is_equal(720.0)
	game.dispose()


# Scenario Outline: No defense protects the squid from the fishing net
func test_no_defense_protects_the_squid_from_the_fishing_net(state: String, test_parameters := [
	["camouflaged"],
	["inside its own ink cloud"],
	["boosting"],
]) -> void:
	var game := _net_level()
	var net: Node2D = game.level.spawn_fishing_net(
		game.level.distance + Tuning.FISHING_NET_DROP_AHEAD + 10.0)
	# Defend just before the slow net reaches the squid.
	_wait_until(game, func() -> bool:
		return net.drop.bottom() >= game.level.squid.position.y - 140.0, 9.0)
	match state:
		"camouflaged":
			game.level.defenses.ink_charges = 0
			game.key(KEY_LEFT, true)
			assert_bool(game.level.is_squid_visible()).is_false()
		"inside its own ink cloud":
			game.key(KEY_LEFT, true)
			assert_int(game.last_defense()).is_equal(Defense.INK)
		"boosting":
			game.key(KEY_RIGHT, true)
			assert_bool(game.is_boosting()).is_true()

	_wait_until(game, func() -> bool: return game.level.dead, 5.0)

	assert_object(game.level.caught_in).is_same(net)
	game.dispose()


# Scenario: Ink does not stop the fishing net
func test_ink_does_not_stop_the_fishing_net() -> void:
	var game := _net_level()
	var net: Node2D = game.level.spawn_fishing_net(game.level.distance + 500.0)
	_wait_until(game, func() -> bool: return net.drop.state == NetDrop.State.FALLING)
	game.wait(0.3)
	var top: float = net.drop.top

	game.key(KEY_LEFT, true)
	game.wait(0.1)

	assert_int(game.last_defense()).is_equal(Defense.INK)
	assert_bool(net.is_stunned(game.level.elapsed)).is_false()
	assert_float(net.drop.top).is_greater(top)
	game.dispose()


# Scenario: Being caught in the fishing net ends the game
func test_being_caught_in_the_fishing_net_ends_the_game() -> void:
	var game := _net_level()
	var net: Node2D = game.level.spawn_fishing_net(
		game.level.distance + Tuning.FISHING_NET_DROP_AHEAD)
	_wait_until(game, func() -> bool: return game.level.dead, 9.0)
	var squid: Node2D = game.level.squid

	# Tangled in the net, with no blue blood.
	assert_bool(squid.visible).is_true()
	assert_float(squid.modulate.a).is_equal(1.0)
	assert_bool(net.drop.rect().intersects(Feeding.squid_hitbox(squid.position))).is_true()
	assert_bool(game.level.blood.is_playing()).is_false()
	# No control.
	assert_bool(game.router.enabled).is_false()
	var y := squid.position.y
	game.key(KEY_DOWN, true)
	game.wait(0.2)
	assert_float(squid.position.y).is_less(y)  # it's being reeled up, not steered down

	# Reeled up past every level to the boat from the intro, then Game Over.
	_wait_until(game, func() -> bool: return game.level.reel_up != null, 2.0)
	assert_bool(game.level.game_over.visible).is_false()
	_wait_until(game, func() -> bool: return game.level.game_over.visible, ReelUpPath.total_seconds() + 1.0)
	assert_bool(game.level.reel_up.boat_in_view()).is_true()
	assert_bool(game.level.game_over.visible).is_true()
	assert_str(game.level.game_over.get_node("%CauseLabel").text) \
		.is_equal("Caught in the net on level 10")
	game.dispose()


# --- Caught: reeled up past every level ---------------------------------------

## A level 10 game where the squid has just been caught and the reel-up has begun.
func _caught() -> LevelHarness:
	var game := _net_level()
	game.level.spawn_fishing_net(game.level.distance + Tuning.FISHING_NET_DROP_AHEAD)
	_wait_until(game, func() -> bool: return game.level.dead, 9.0)
	_wait_until(game, func() -> bool: return game.level.reel_up != null, 2.0)
	return game


# Scenario: The net is reeled up through every level
func test_the_net_is_reeled_up_through_every_level() -> void:
	var game := _caught()
	var reel: Node2D = game.level.reel_up
	var shown: Array[int] = []
	var started := game.now
	while not game.level.game_over.visible and game.now - started < ReelUpPath.total_seconds() + 1.0:
		if shown.is_empty() or shown.back() != reel.level_shown():
			shown.append(reel.level_shown())
		game.wait(1.0 / 60.0)

	# Levels 10 to 1 in turn, about a second each, in each level's own water.
	assert_array(shown).is_equal([10, 9, 8, 7, 6, 5, 4, 3, 2, 1])
	assert_float(Tuning.REEL_UP_LEVEL_SECONDS).is_between(0.4, 0.7)  # about half a second each
	assert_float(game.now - started).is_greater_equal(ReelUpPath.rise_seconds())
	for n in range(1, 11):
		var level := Levels.load_level(n)
		assert_array(reel.water_colors(n)).is_equal([level.water_top, level.water_bottom])
	# Beside the intro's boat, hanging from its crane with the squid in it.
	assert_bool(reel.boat_in_view()).is_true()
	assert_bool(reel.headland_in_view()).is_true()
	assert_float(reel.waterline_on_screen()).is_equal_approx(200.0, 1.0)  # as in the intro
	assert_float(reel.net_top().distance_to(reel.crane_on_screen())).is_less(30.0)
	assert_float(reel.net_top().y).is_less(reel.waterline_on_screen())  # out of the water
	# And then Game Over.
	assert_bool(game.level.game_over.visible).is_true()
	assert_str(game.level.game_over.get_node("%CauseLabel").text) \
		.is_equal("Caught in the net on level 10")
	game.dispose()


# Scenario Outline: Each level's sea predators watch the squid go by
func test_each_level_s_sea_predators_watch_the_squid_go_by(level: int, predators: String, test_parameters := [
	[9, "sharks and killer whales"],
	[5, "sharks"],
	[4, "seals and sharks"],
	[3, "dolphins and seals"],
	[2, "dolphins"],
]) -> void:
	var game := _caught()
	var reel: Node2D = game.level.reel_up
	_wait_until(game, func() -> bool:
		return reel.level_shown() == level and reel.path.through_level() >= 0.3, ReelUpPath.total_seconds())
	var before := _watchers_of(reel, level)
	game.wait(0.15)
	var after := _watchers_of(reel, level)

	var names := {}
	for watcher in after:
		names[KIND_NAMES[watcher.kind]] = true
		# At the sides of the screen, looking at the net.
		var at: Vector2 = watcher.position
		assert_bool(at.x < 300.0 or at.x > reel.screen_width - 300.0).is_true()
		var to_net: Vector2 = (reel.net_center() - at).normalized()
		assert_float(watcher.facing.dot(to_net)).is_greater(0.8)
	var expected := Array(predators.split(" and "))
	expected.sort()
	var found := names.keys()
	found.sort()
	assert_array(found).is_equal(expected)
	# They turn to follow the net as it goes by.
	var turned := false
	for i in after.size():
		turned = turned or absf(after[i].turn - before[i].turn) > 0.02
	assert_bool(turned).is_true()
	game.dispose()


## The watchers in level `n`'s water: the ones within its band on screen.
func _watchers_of(reel: Node2D, n: int) -> Array:
	var top: float = ReelUpPath.band_top(n) - reel.path.view_top()
	return reel.watchers().filter(func(w: Dictionary) -> bool:
		return w.position.y >= top and w.position.y < top + ReelUpPath.BAND)


# Scenario: Each level's scenery goes by
func test_each_level_s_scenery_goes_by() -> void:
	var game := _caught()
	var reel: Node2D = game.level.reel_up
	for n in range(1, 11):
		var level := Levels.load_level(n)
		var scenery: Dictionary = reel.scenery_of(n)
		assert_int(scenery.clumps).is_greater(0)  # small clumps of seaweed at the sides
		assert_int(scenery.bubbles).is_greater(0)  # with bubbles rising from them
		assert_int(scenery.pearls).is_greater(0)
		assert_bool(scenery.fish > 0).is_equal(not level.fish.is_empty())
		assert_bool(scenery.specks > 0).is_equal(n >= 7)  # glowing specks from level 7 down
	# The kelp darkens with each level's water, as in the levels.
	assert_object(reel.scenery_of(10).kelp_tint).is_not_equal(reel.scenery_of(1).kelp_tint)

	# The fish swim across while the net passes their level.
	_wait_until(game, func() -> bool: return reel.level_shown() == 4, ReelUpPath.total_seconds())
	var fish: Array = reel.fish_of(4)
	var bubbles: Array = reel.bubbles_of(4)
	var view_top: float = reel.path.view_top()
	game.wait(0.1)
	assert_float(reel.fish_of(4)[0].x).is_not_equal(fish[0].x)
	# The bubbles rise through the water (allowing for the camera rising too),
	# at the sides of the screen.
	var scrolled: float = view_top - reel.path.view_top()
	var later: Array = reel.bubbles_of(4)
	var rose := 0
	for i in bubbles.size():
		var x: float = bubbles[i].position.x
		assert_bool(x < 120.0 or x > reel.screen_width - 120.0).is_true()
		if later[i].position.y - scrolled < bubbles[i].position.y:
			rose += 1
	assert_int(rose).is_greater(bubbles.size() / 2)
	game.dispose()


# Scenario: Sea birds circle the boat as the net comes up
func test_sea_birds_circle_the_boat_as_the_net_comes_up() -> void:
	var game := _caught()
	var reel: Node2D = game.level.reel_up
	assert_array(reel.birds()).is_empty()  # deep down there's no sky
	_wait_until(game, func() -> bool: return not reel.path.is_rising(), ReelUpPath.total_seconds())
	var birds: Array = reel.birds()
	assert_int(birds.size()).is_greater_equal(5)
	var middle := 0.0
	for bird in birds:
		assert_float(bird.position.y).is_less(reel.waterline_on_screen())  # in the sky
		middle += bird.position.x / birds.size()
	assert_float(middle).is_equal_approx(reel.crane_on_screen().x, 80.0)  # over the boat
	game.wait(0.5)
	assert_vector(reel.birds()[0].position).is_not_equal(birds[0].position)  # circling
	game.dispose()


# Scenario: Tapping skips to Game Over
func test_tapping_skips_to_game_over() -> void:
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	key.pressed = true
	for event in [tap, key]:
		var game := _caught()
		game.wait(2.0)
		assert_bool(game.level.reel_up.path.is_rising()).is_true()
		assert_bool(game.level.game_over.visible).is_false()

		game.level.reel_up._input(event)
		game.wait(1.0 / 60.0)

		assert_bool(game.level.game_over.visible).is_true()
		assert_bool(game.level.reel_up.boat_in_view()).is_true()  # it ends at the boat
		game.dispose()
