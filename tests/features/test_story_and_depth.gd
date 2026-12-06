extends GdUnitTestSuite
## Spec: features/story_and_depth.feature
## Test names must match scenario names (see tools/check_spec_coverage.py).


# Scenario: The squid stays in the water
func test_the_squid_stays_in_the_water() -> void:
	var game := LevelHarness.new(self, 0.5)  # level 1: half sky
	var waterline: float = game.level.waterline_y()
	game.motion.y = game.motion.top

	game.swipe(-200.0)

	assert_float(game.squid_y()).is_equal(game.motion.top)
	assert_float(game.squid_y() - Tuning.SQUID_HALF_HEIGHT).is_greater_equal(waterline)
	game.dispose()


# Scenario Outline: How much sky each level shows
func test_how_much_sky_each_level_shows(level: int, sky: String, test_parameters := [
	[1, "50%"], [2, "45%"], [3, "40.5%"], [4, "36.45%"], [5, "5%"],
	[6, "0%"], [7, "0%"], [8, "0%"], [9, "0%"], [10, "0%"],
]) -> void:
	var share := sky.trim_suffix("%").to_float() / 100.0

	assert_float(Levels.load_level(level).sky_share).is_equal_approx(share, 0.0001)


# Scenario Outline: The water gets darker as the squid goes deeper
func test_the_water_gets_darker_as_the_squid_goes_deeper(shallower: int, deeper: int, test_parameters := [
	[1, 2],
	[4, 5],
	[9, 10],
]) -> void:
	var a := Levels.load_level(shallower)
	var b := Levels.load_level(deeper)

	assert_float(b.water_top.get_luminance()).is_less(a.water_top.get_luminance())
	assert_float(b.water_bottom.get_luminance()).is_less(a.water_bottom.get_luminance())



# --- The intro -----------------------------------------------------------------

func _intro(run: GameHarness) -> Node2D:
	run.tap(run.screen.get_node("%Play"))
	return run.screen


## Touch: a quick swipe of `dy` px from the middle of the screen.
func _swipe(run: GameHarness, dy: float) -> void:
	var start := Vector2(640, 400)
	run.touch(0, start, true)
	for i in range(1, 5):
		run.wait(0.02)
		run.drag(0, start + Vector2(0, dy * i / 4.0))
	run.touch(0, start + Vector2(0, dy), false)


func _hold(run: GameHarness, seconds: float) -> void:
	run.touch(0, Vector2(640, 400), true)
	run.wait(seconds)
	run.touch(0, Vector2(640, 400), false)


func _tap_ink_button(run: GameHarness, intro: Node2D) -> void:
	var at: Vector2 = intro.ink_button.get_global_rect().get_center()
	run.touch(1, at, true)
	run.touch(1, at, false)


# Scenario: The intro starts with the squid caught in a net
func test_the_intro_starts_with_the_squid_caught_in_a_net() -> void:
	var run := GameHarness.new(self)

	var intro := _intro(run)

	assert_bool(run.is_intro()).is_true()
	var net: Node2D = intro.net
	assert_bool(net.open).is_false()
	assert_bool(net.torn).is_false()
	assert_vector(intro.squid.position).is_equal(net.position)  # tangled inside it
	assert_float(net.position.y - 105.0).is_greater(intro.WATERLINE)  # just under the surface
	assert_str(intro.prompt_label.text).is_equal("Swipe up and down to wriggle")
	run.dispose()


# Scenario: The intro waits for the player to try each control
func test_the_intro_waits_for_the_player_to_try_each_control() -> void:
	var run := GameHarness.new(self)
	var intro := _intro(run)

	_hold(run, 1.0)            # a hold isn't a wriggle
	run.key_hold(KEY_LEFT)     # nor is ink
	_swipe(run, -60.0)         # up alone isn't enough
	run.wait(5.0)

	assert_int(intro.steps.step).is_equal(IntroSteps.Step.WRIGGLE)
	assert_str(intro.prompt_label.text).is_equal("Swipe up and down to wriggle")
	assert_bool(run.is_intro()).is_true()
	run.dispose()


# Scenario Outline: Each control loosens the net
func test_each_control_loosens_the_net(prompt: String, gesture: String, animation: String,
		next_step: String, test_parameters := [
	["Swipe up and down to wriggle", "swipes up and swipes down",
		"wriggles and the net loosens", "the prompt \"Hold to push forward\""],
	["Hold to push forward", "holds the screen",
		"pushes against the net and it tears", "the prompt \"Tap the ink button to squirt ink\""],
	["Tap the ink button to squirt ink", "taps the ink button",
		"squirts ink and breaks free", "level 1"],
]) -> void:
	var run := GameHarness.new(self)
	var intro := _intro(run)
	# Get to the step being tested.
	if prompt != "Swipe up and down to wriggle":
		_swipe(run, -60.0)
		_swipe(run, 60.0)
	if prompt == "Tap the ink button to squirt ink":
		_hold(run, 0.5)
	assert_str(intro.prompt_label.text).is_equal(prompt)

	match gesture:
		"swipes up and swipes down":
			_swipe(run, -60.0)
			_swipe(run, 60.0)
		"holds the screen":
			_hold(run, 0.5)
		"taps the ink button":
			assert_bool(intro.ink_button.is_visible_in_tree()).is_true()
			_tap_ink_button(run, intro)

	match animation:
		"wriggles and the net loosens":
			assert_float(intro._wriggle_left).is_greater(0.0)
			assert_float(intro.net.looseness).is_equal(1.0)
		"pushes against the net and it tears":
			assert_bool(intro.net.torn).is_true()
		"squirts ink and breaks free":
			assert_bool(intro.ink_cloud.is_playing()).is_true()
			assert_bool(intro.net.open).is_true()
			assert_bool(intro.is_free()).is_true()
	if next_step == "level 1":
		run.wait(intro.FREE_SECONDS + 0.1)
		assert_bool(run.is_level()).is_true()
		assert_int(run.screen.level_number).is_equal(1)
	else:
		assert_str(intro.prompt_label.text).is_equal(next_step.trim_prefix("the prompt ").trim_prefix("\"").trim_suffix("\""))
	run.dispose()


# Scenario Outline: The intro shows arrow key prompts on desktop
func test_the_intro_shows_arrow_key_prompts_on_desktop(step: String, prompt: String, test_parameters := [
	["wriggle", "Press Up and Down to wriggle"],
	["push forward", "Hold the Right arrow to push forward"],
	["squirt ink", "Press the Left arrow to squirt ink"],
]) -> void:
	var run := GameHarness.new(self, "", func(game: Node) -> void: game.touch_screen = false)
	var intro := _intro(run)
	if step != "wriggle":
		run.key_hold(KEY_UP)
		run.key_hold(KEY_UP, false)
		run.key_hold(KEY_DOWN)
		run.key_hold(KEY_DOWN, false)
	if step == "squirt ink":
		run.key_hold(KEY_RIGHT)
		run.key_hold(KEY_RIGHT, false)

	assert_str(intro.prompt_label.text).is_equal(prompt)
	assert_bool(intro.ink_button.is_visible_in_tree()).is_false()
	run.dispose()


# Scenario: The player can skip the intro
func test_the_player_can_skip_the_intro() -> void:
	var run := GameHarness.new(self)
	_intro(run)

	run.tap(run.screen.get_node("%Skip"))

	assert_bool(run.is_intro()).is_false()
	assert_bool(run.is_level()).is_true()
	assert_int(run.screen.level_number).is_equal(1)
	run.dispose()


# Scenario: "Try Again" does not replay the intro
func test_try_again_does_not_replay_the_intro() -> void:
	var run := GameHarness.new(self)
	var intros := [0]
	run.game.screen_changed.connect(func(screen: Node) -> void:
		if screen.has_signal("finished"):
			intros[0] += 1)
	run.play_to_level_1()
	run.get_eaten()

	run.tap(run.screen.game_over.get_node("%TryAgain"))

	assert_bool(run.is_level()).is_true()
	assert_int(run.screen.level_number).is_equal(1)
	assert_int(intros[0]).is_equal(1)  # only the one from Play
	run.dispose()


# --- Winning: home to the family ----------------------------------------------

const YouWinScene := preload("res://scenes/screens/you_win.tscn")


## The You Win screen, with the reunion just starting.
func _you_win() -> Control:
	var win: Control = YouWinScene.instantiate()
	add_child(win)
	win.size = Vector2(1280, 720)
	win.set_physics_process(false)
	win.show_total(88)
	return win


func _play(win: Control, seconds: float) -> void:
	var left := seconds
	while left > 0.0001:
		var step := minf(1.0 / 60.0, left)
		win.tick(step)
		left -= step


func _on_screen(at: Vector2) -> bool:
	return Rect2(0, 0, 1280, 720).has_point(at)


# Scenario: The squid comes home to its family
func test_the_squid_comes_home_to_its_family() -> void:
	var win := _you_win()
	var family: Dictionary = win.reunion.squids
	var hero: Node2D = family.hero
	assert_bool(_on_screen(hero.position)).is_false()  # it swims in from off screen
	assert_bool(win.column.visible).is_false()

	# It swims into the cave, to the pearl hoard.
	_play(win, 1.7)
	assert_float(hero.position.x).is_between(250.0, 640.0)
	# Its mate and four babies come out to meet it.
	_play(win, 1.8)
	assert_int(family.size()).is_equal(6)
	for name in ["mate", "baby_peach", "baby_mint", "baby_rose", "baby_lilac"]:
		assert_bool(_on_screen(family[name].position)).is_true()
		assert_float(family[name].position.y).is_less(620.0)  # out from behind the hoard
	# The squid and its mate hug: their arms wrap round each other.
	_play(win, 1.5)
	var mate: Node2D = family.mate
	assert_float(hero.position.distance_to(mate.position)).is_less(140.0)
	var closest := INF
	for a in hero.arm_tips():
		for b in mate.arm_tips():
			closest = minf(closest, a.distance_to(b))
	assert_float(closest).is_less(40.0)
	# Then the four babies join the hug: each reaches in among the grown-ups' arms.
	_play(win, FamilyReunion.BABIES_JOIN + 0.6 - win.reunion.time)
	var grown_ups: Array[Vector2] = hero.arm_tips() + mate.arm_tips()
	for name in FamilyReunion.BABIES:
		var nearest := INF
		for a in family[name].arm_tips():
			for b in grown_ups:
				nearest = minf(nearest, a.distance_to(b))
		assert_float(nearest).is_less(60.0)
	assert_bool(win.column.visible).is_false()
	# Then You Win, the total and Play Again fade in.
	_play(win, FamilyReunion.SECONDS - win.reunion.time + 0.05)
	assert_bool(win.column.visible).is_true()
	assert_float(win.column.modulate.a).is_equal(1.0)
	assert_int(win.shown_total()).is_equal(88)
	assert_bool(win.play_again_button.visible).is_true()
	win.free()


# Scenario: The baby squid play with the pearls
func test_the_baby_squid_play_with_the_pearls() -> void:
	var win := _you_win()
	var family: Dictionary = win.reunion.squids
	for name in FamilyReunion.BABIES:
		assert_bool(family[name].holding).is_false()

	_play(win, FamilyReunion.TAKE_PEARLS + 0.6)

	for name in FamilyReunion.BABIES:
		var baby: Node2D = family[name]
		assert_bool(baby.holding).is_true()
		if baby.pearl_in_arms:
			# Held among its arms, below its head.
			assert_float(baby.pearl_position().distance_to(baby.position)).is_less(80.0)
			assert_float(baby.pearl_position().y).is_greater(baby.position.y)
	# One tosses its pearl up and catches it again.
	var tosser: Node2D = family.baby_lilac
	var heights: Array[float] = []
	for i in 20:
		_play(win, FamilyReunion.TOSS_SECONDS / 20.0)
		heights.append(tosser.pearl_position().y)
	assert_float(heights.max() - heights.min()).is_greater(60.0)
	win.free()


# Scenario: With fewer than 5 pearls the babies fight over them
func test_with_fewer_than_5_pearls_the_babies_fight_over_them() -> void:
	for pearls in [0, 3, 4]:
		var win := _you_win()
		win.show_total(pearls)
		var reunion: Node2D = win.reunion
		assert_bool(reunion.is_fight()).is_true()
		# Only the pearls the squid collected: no hoard.
		assert_int(reunion.pile_count()).is_equal(pearls)

		_play(win, FamilyReunion.FIGHT_FROM + 0.6)

		assert_bool(reunion.is_fighting()).is_true()
		var babies: Array = FamilyReunion.BABIES.map(func(n: String) -> Node2D: return reunion.squids[n])
		for baby in babies:
			assert_bool(baby.holding).is_false()  # nobody gets one each
			assert_float(baby.position.distance_to(FamilyReunion.FIGHT_AT)).is_less(130.0)
			assert_float(baby.speed).is_greater(2.0)  # arms flailing
		# The pearls pop in and out of the scuffle.
		var before: Array[Vector2] = reunion.fight_pearls()
		assert_int(before.size()).is_equal(pearls)
		var spots: Array[Vector2] = []
		for baby in babies:
			spots.append(baby.position)
		_play(win, 0.2)
		for i in babies.size():
			assert_vector(babies[i].position).is_not_equal(spots[i])  # tumbling round
		if pearls > 0:
			assert_vector(reunion.fight_pearls()[0]).is_not_equal(before[0])
		# And it goes on while You Win shows.
		_play(win, FamilyReunion.SECONDS + 1.0 - reunion.time)
		assert_bool(win.column.visible).is_true()
		assert_bool(reunion.is_fighting()).is_true()
		win.free()

	# With 5 or more there's one each, and no fight.
	var enough := _you_win()
	enough.show_total(5)
	assert_bool(enough.reunion.is_fight()).is_false()
	enough.free()


# Scenario: The squids' arms move like a real squid's
func test_the_squids_arms_move_like_a_real_squid_s() -> void:
	# Eight arms and two longer tentacles.
	assert_int(SquidArms.COUNT).is_equal(10)
	var tentacles := range(SquidArms.COUNT).filter(func(a: int) -> bool: return SquidArms.is_tentacle(a))
	assert_int(tentacles.size()).is_equal(2)
	for arm in SquidArms.COUNT:
		if not SquidArms.is_tentacle(arm):
			assert_float(SquidArms.length(arm, false)).is_less(SquidArms.length(tentacles[0], false))
	# A wave runs from base to tip: what one joint does, the next does a moment later.
	var lag := SquidArms.JOINT_LAG / SquidArms.WAVE_SPEED
	for joint in range(1, SquidArms.JOINTS):
		assert_float(SquidArms.wave(3, joint + 1, 1.0 + lag)).is_equal_approx(SquidArms.wave(3, joint, 1.0), 0.0001)
	# Out of step with the other arms.
	assert_float(absf(SquidArms.wave(3, 5, 1.0) - SquidArms.wave(4, 5, 1.0))).is_greater(0.05)
	# The arms really move.
	var before := SquidArms.points(3, 1.0)
	var after := SquidArms.points(3, 1.4)
	assert_float(before[SquidArms.JOINTS].distance_to(after[SquidArms.JOINTS])).is_greater(5.0)

	# Jetting forward, they stream out behind, close together.
	var hovering := _tip_spread(0.0)
	var jetting := _tip_spread(1.0)
	assert_float(jetting).is_less(hovering * 0.6)
	for arm in SquidArms.COUNT:
		var joints := SquidArms.points(arm, 1.0, false, 1.0)
		assert_float(joints[SquidArms.JOINTS].x).is_less(joints[0].x - 100.0)  # behind the head

	# Every squid in the family has them, with clubs drawn on the tentacles.
	var win := _you_win()
	for squid in win.reunion.squids.values():
		assert_int(squid.arms().size()).is_equal(10)
	win.free()


## How far apart the arms' tips are, across the squid.
func _tip_spread(trail: float) -> float:
	var ys: Array[float] = []
	for arm in range(1, SquidArms.COUNT - 1):
		ys.append(SquidArms.points(arm, 1.0, false, trail)[SquidArms.JOINTS].y)
	return ys.max() - ys.min()


# Scenario: Tapping skips to Play Again
func test_tapping_skips_to_play_again() -> void:
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	var key := InputEventKey.new()
	key.keycode = KEY_SPACE
	key.pressed = true
	for event in [tap, key]:
		var win := _you_win()
		_play(win, 1.0)
		assert_bool(win.column.visible).is_false()

		win._unhandled_input(event)

		assert_bool(win.column.visible).is_true()
		assert_float(win.column.modulate.a).is_equal(1.0)
		assert_bool(win.reunion.is_finished()).is_true()
		win.free()
