extends Node2D
## A level in progress. The squid swims forward on its own; the World node
## scrolls left so the squid stays SQUID_SCREEN_X from the left edge.
## Input arrives as InputRouter signals.
## Spec: features/movement.feature, features/energy_and_feeding.feature,
## features/pearls_and_levels.feature, features/predators.feature,
## features/defenses.feature

## The squid entered the cave. `rating` is 0 to 3.
signal completed(collected: int, total: int, rating: int)
## The player tapped "Next Level" on the Level Complete screen.
signal next_level_requested
## The squid was eaten. `cause` is who ate it, like "a shark".
signal died(cause: String)
## The player tapped "Try Again" or "Title" on the Game Over screen.
signal try_again_requested
signal title_requested

const FishScene := preload("res://scenes/fish/fish.tscn")
const PearlScene := preload("res://scenes/pearl/pearl.tscn")
const CreatureScenes := {
	"shark": preload("res://scenes/predators/shark.tscn"),
	"dolphin": preload("res://scenes/predators/dolphin.tscn"),
	"seal": preload("res://scenes/predators/seal.tscn"),
	"killer_whale": preload("res://scenes/predators/killer_whale.tscn"),
}
const SeaBirdScene := preload("res://scenes/predators/sea_bird.tscn")
const FishingNetScene := preload("res://scenes/fishing/fishing_net.tscn")
const ReelUpScene := preload("res://scenes/fishing/reel_up.tscn")
const InkCloudScene := preload("res://scenes/effects/ink_cloud.tscn")
const TITLE_SCENE := "res://scenes/title/title_screen.tscn"

const SKY_TOP := Color("#3FA2EA")
const SKY_BOTTOM := Color("#BFE7FB")
const WIDE := 6000.0  # wider than any screen, so wide phones never see an edge

## The share of the screen that is sky (0.5 on level 1). Set before adding
## the level to the tree. Level data replaces this in Phase 2.
@export_range(0.0, 1.0) var sky_share := 0.0
## Water colour at the top and bottom of the screen; deeper levels are darker.
@export var water_top := Color("#2E97C6")
@export var water_bottom := Color("#1B6E9E")
## The level to play. Left empty, the level loads `level_number`'s data
## (or the number after `--level=` on the command line).
@export var definition: LevelDefinition
## Fills the level from its LevelDefinition. Tests turn it off and place
## their own pearls, fish and predators.
@export var load_layout := true
## Level 5 (sharks only) when the level runs on its own.
@export var level_number := 5
## Where the cave mouth is, in game pixels from the start.
@export var level_length := 9000.0
## Touch screens get a tappable defense button; desktop browsers get a
## display-only one with a Left arrow hint.
@export var touch_screen := DisplayServer.is_touchscreen_available()
## On the last level, reaching the cave goes straight to You Win (the game
## shows it) instead of Level Complete.
@export var is_final_level := false
## Pearls from earlier levels on this dive, so Game Over can show the total.
@export var dive_pearls_before := 0
## Puts the defense button bottom-left and the meters bottom-right.
## Set from the player's hand choice (Phase 3).
@export var left_handed := false

## The input router to listen to. Defaults to the InputRouter autoload; tests
## pass their own.
var router: Node
## Plays the sound effects. Defaults to the Audio autoload; tests pass their own.
var audio: Node
## Vibrates the phone. Defaults to the Haptics autoload; tests pass their own.
var haptics: Node

## Every level starts with full energy and ink.
var motion := SquidMotion.new()
var defenses := DefenseSystem.new()
## How far the squid has swum, in game pixels.
var distance := 0.0
var pearls_collected := 0
var pearls_total := 0
## True once the squid has disappeared into the cave and Level Complete shows.
var finished := false
## True while the game is frozen because the player left the app or hid the
## tab, until "Tap to continue" and the 3-2-1 countdown are done.
var frozen := false
## True once the squid has been eaten or caught.
var dead := false
## The net the squid is tangled in, if it was caught.
var caught_in: Node2D
## Caught in the net: the reel-up past every level to the boat (see ReelUpPath).
var reel_up: Node2D
## Seconds of play so far; the defenses use it as their clock.
var elapsed := 0.0
## Set while the squid loops into the cave (see CaveEntry).
var cave_entry: CaveEntry
var _cave_time := 0.0
var _death_time := 0.0
var _game_over_sound_played := false
var _cause := ""
## Where the tangled squid sits in the net, relative to the net's top centre.
var _tangle_offset := Vector2.ZERO

@onready var world: Node2D = $World
@onready var scenery: Node2D = $World/Scenery
@onready var pickups: Node2D = $World/Pickups
@onready var squid: Node2D = $World/Squid
@onready var meters: Control = $HUD/Meters
@onready var energy_meter: Control = $HUD/Meters/EnergyMeter
@onready var ink_meter: Control = $HUD/Meters/InkMeter
@onready var defense_button: Control = $HUD/DefenseButton
@onready var ink_clouds: Node2D = $World/InkClouds
## The most recent ink cloud's visuals, if any.
var ink_cloud: CPUParticles2D
## Ink clouds that are still stunning predators that swim into them.
var ink_fields: Array[InkField] = []
@onready var pearl_counter: Control = $HUD/PearlCounter
@onready var cave: Node2D = $World/Cave
@onready var level_complete: CanvasLayer = $LevelComplete
@onready var celebration: Node2D = $World/Celebration
@onready var predators: Node2D = $World/Predators
@onready var blood: Node2D = $World/BloodCloud
@onready var game_over: CanvasLayer = $GameOver
@onready var resume_overlay: CanvasLayer = $ResumeOverlay


func _ready() -> void:
	if router == null:
		router = get_node("/root/InputRouter")
	if audio == null:
		audio = get_node_or_null("/root/Audio")
	if haptics == null:
		haptics = get_node_or_null("/root/Haptics")
	if load_layout:
		_use_definition()
	motion.set_play_area(waterline_y())
	motion.y = maxf(motion.top, 360.0)
	scenery.waterline_y = waterline_y()
	_apply_depth_look()
	cave.waterline_y = waterline_y()
	place_cave(level_length)
	level_complete.next_level_pressed.connect(_on_next_level_pressed)
	game_over.try_again_pressed.connect(_on_try_again_pressed)
	game_over.title_pressed.connect(_on_title_pressed)
	resume_overlay.resumed.connect(_unfreeze)

	motion.boost_changed.connect(func(on: bool) -> void:
		squid.boosting = on
		if on:
			_sound("whoosh"))
	motion.energy_flash_requested.connect(energy_meter.flash)
	router.moved_by.connect(motion.move_by)
	router.move_axis_changed.connect(motion.set_axis)
	router.boost_started.connect(motion.start_boost)
	router.boost_ended.connect(motion.end_boost)
	router.defend_pressed.connect(_on_defend_pressed)
	_place_hud()
	router.enabled = true
	if load_layout:
		_spawn_from_definition()
	# Running on its own (not inside the Game), a level plays its own music.
	if audio and get_parent() == get_tree().root:
		audio.play_music(DepthLook.music(level_number))
	_sync()


## Leaving the app or hiding the browser tab freezes the level. There's no
## pause button.
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		freeze()


## Stops everything and shows "Tap to continue". Only while playing: the end
## screens and animations are left alone.
func freeze() -> void:
	if frozen or finished or dead or cave_entry or not is_inside_tree():
		return
	frozen = true
	router.enabled = false
	motion.end_boost()
	motion.set_axis(0)
	_sync()
	resume_overlay.show_waiting()


func _unfreeze() -> void:
	frozen = false
	router.enabled = true


func _exit_tree() -> void:
	if router:
		router.enabled = false


func _physics_process(delta: float) -> void:
	tick(delta)


## Advances the level by `delta` seconds. Tests call this directly.
func tick(delta: float) -> void:
	if finished:
		return
	if frozen:
		resume_overlay.advance(delta)
		return
	if dead:
		_animate_death(delta)
		return
	if cave_entry:
		_animate_cave_entry(delta)
		return
	elapsed += delta
	motion.step(delta)
	distance += motion.forward_speed() * delta
	_sync()
	_move_predators(delta)
	_apply_ink_fields()
	_eat_touching_fish()
	_collect_touching_pearls()
	_check_eaten()
	if dead:
		return
	if cave.is_touched_by(Feeding.squid_hitbox(squid.position)):
		_start_cave_entry()


## True while the squid loops into the cave, before Level Complete shows.
func is_entering_cave() -> bool:
	return cave_entry != null and not finished


func _sound(name: String) -> void:
	if audio:
		audio.play(name)


func _buzz(pattern: String) -> void:
	if haptics:
		haptics.vibrate(pattern)


func _use_definition() -> void:
	if definition == null:
		definition = Levels.load_level(Levels.from_command_line(level_number))
	level_number = definition.number
	sky_share = definition.sky_share
	water_top = definition.water_top
	water_bottom = definition.water_bottom
	level_length = definition.length


## Places the definition's pearls, fish and predators. Kinds that aren't
## built yet (Phase 2 adds them step by step) are left out for now.
func _spawn_from_definition() -> void:
	for at in definition.pearls:
		spawn_pearl(at)
	for at in definition.fish:
		spawn_fish(at)
	for i in definition.predator_kinds.size():
		var at := definition.predator_positions[i]
		match definition.predator_kinds[i]:
			"shark", "dolphin", "seal", "killer_whale":
				spawn_sea_creature(definition.predator_kinds[i], at)
			"sea_bird":
				spawn_sea_bird_flock(at)
			"fishing_net":
				spawn_fishing_net(at.x)


func waterline_y() -> float:
	return 720.0 * sky_share


## Puts a fish in the world at `world_position` (x is distance along the level).
func spawn_fish(world_position: Vector2) -> Node2D:
	var fish: Node2D = FishScene.instantiate()
	fish.position = world_position
	pickups.add_child(fish)
	return fish


## Puts a pearl in the world. Every pearl placed counts toward the level's total.
func spawn_pearl(world_position: Vector2) -> Node2D:
	var pearl: Node2D = PearlScene.instantiate()
	pearl.position = world_position
	pickups.add_child(pearl)
	pearls_total += 1
	_sync()
	return pearl


## Puts a sea creature ("shark", "dolphin", "seal" or "killer_whale") in the
## world at `world_position`.
func spawn_sea_creature(kind: String, world_position: Vector2) -> Node2D:
	var creature: Node2D = CreatureScenes[kind].instantiate()
	creature.position = world_position
	predators.add_child(creature)
	return creature


func spawn_shark(world_position: Vector2) -> Node2D:
	return spawn_sea_creature("shark", world_position)


## A flock of 5 to 8 sea birds gliding in the sky around `world_position`.
## The size is picked from the position, so a level always gets the same
## flocks. Returns the birds.
func spawn_sea_bird_flock(world_position: Vector2, count: int = -1) -> Array[Node2D]:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(world_position)
	if count < 0:
		count = rng.randi_range(Tuning.SEA_BIRD_FLOCK_MIN, Tuning.SEA_BIRD_FLOCK_MAX)
	var birds: Array[Node2D] = []
	# Keep every bird's wings on screen: below the top edge, above the water.
	var sky_bottom := maxf(waterline_y() - 12.0, 12.0)
	var sky_top := minf(26.0, sky_bottom)
	for i in count:
		var at := world_position + Vector2(i * 55.0 + rng.randf_range(-10, 10), rng.randf_range(-30, 30))
		at.y = clampf(at.y, sky_top, sky_bottom)
		var ahead := rng.randf_range(Tuning.SEA_BIRD_DIVE_AHEAD_MIN, Tuning.SEA_BIRD_DIVE_AHEAD_MAX)
		birds.append(spawn_sea_bird(at, ahead))
	return birds


## The level 10 fishing net, waiting unseen above the water at `world_x`.
func spawn_fishing_net(world_x: float) -> Node2D:
	var net: Node2D = FishingNetScene.instantiate()
	net.setup(world_x)
	predators.add_child(net)
	return net


func spawn_sea_bird(world_position: Vector2, dive_ahead: float) -> Node2D:
	var bird: Node2D = SeaBirdScene.instantiate()
	bird.setup(world_position, dive_ahead, waterline_y())
	predators.add_child(bird)
	return bird


## Predators can't see the squid while it's camouflaged.
func is_squid_visible() -> bool:
	return not defenses.is_camouflaged(elapsed)


## Moves the cave mouth to `x` game pixels from the start.
func place_cave(x: float) -> void:
	level_length = x
	cave.position = Vector2(x, 0)


func pearls_left() -> int:
	return pickups.get_children().filter(func(n: Node) -> bool: return n.is_in_group("pearls")).size()


func fish_left() -> int:
	return pickups.get_children().filter(func(n: Node) -> bool: return n.is_in_group("fish")).size()


func _eat_touching_fish() -> void:
	var hitbox := Feeding.squid_hitbox(squid.position)
	for fish in pickups.get_children():
		if fish.is_in_group("fish") and hitbox.intersects(fish.hitbox()):
			Feeding.eat_fish(motion, defenses)
			_sound("gulp")
			pickups.remove_child(fish)
			fish.queue_free()
	_sync()


func _collect_touching_pearls() -> void:
	var hitbox := Feeding.squid_hitbox(squid.position)
	for pearl in pickups.get_children():
		if pearl.is_in_group("pearls") and hitbox.intersects(pearl.hitbox()):
			pearls_collected += 1
			_sound("pearl")
			pickups.remove_child(pearl)
			pearl.queue_free()
	_sync()


func _move_predators(delta: float) -> void:
	var squid_visible := is_squid_visible()
	for predator in predators.get_children():
		predator.step(delta, squid.position, squid_visible, elapsed)


## A predator touching a visible squid eats it. The fishing net catches the
## squid whatever it's doing: camouflaged, in its own ink, or boosting.
func _check_eaten() -> void:
	var hitbox := Feeding.squid_hitbox(squid.position)
	for predator in predators.get_children():
		if not hitbox.intersects(predator.hitbox()):
			continue
		if predator.get("ignores_defenses"):
			_catch(predator)
			return
		if is_squid_visible() and not predator.is_stunned(elapsed):
			_die(predator.display_name)
			return


## Caught in the net: tangled (no blood), no control, then the net is reeled
## up past every level to the fishing boat from the intro.
func _catch(net: Node2D) -> void:
	dead = true
	caught_in = net
	_cause = "Caught in the net"
	_stop_music()  # no chomp in the net: the "wah-wah" plays with Game Over
	_death_time = 0.0
	router.enabled = false
	motion.end_boost()
	squid.modulate.a = 1.0
	var drop: NetDrop = net.drop
	var inside := drop.rect().grow(-60.0)
	var tangled := squid.position.clamp(inside.position, inside.end)
	_tangle_offset = tangled - Vector2(drop.x, drop.top)
	drop.reel_in()
	died.emit("the net")


## The defense button or the Left arrow: deploy the next defense, or shake
## the button if the cooldown isn't over.
func _on_defend_pressed() -> void:
	match defenses.try_deploy(elapsed):
		DefenseSystem.Defense.INK:
			_deploy_ink()
			_sound("ink_splash")
			_buzz("light")
		DefenseSystem.Defense.CAMOUFLAGE:
			_sound("shimmer")  # the squid fades in _sync while camouflaged
			_buzz("light")
		_:
			defense_button.shake()
			_sound("denied")
			_buzz("double_pulse")
	_sync()


## Ink billows around the squid and stays there as a cloud that stuns every
## predator in it, including ones that swim in while it lasts.
func _deploy_ink() -> void:
	ink_cloud = InkCloudScene.instantiate()
	ink_clouds.add_child(ink_cloud)
	ink_cloud.play_at(squid.position)
	ink_fields.append(InkField.new(squid.position, elapsed))
	_apply_ink_fields()


func _apply_ink_fields() -> void:
	var all_predators := predators.get_children()
	for field in ink_fields:
		for predator in field.new_victims(all_predators, elapsed):
			predator.stun(elapsed + Tuning.INK_STUN_SECONDS)
	ink_fields = ink_fields.filter(func(f: InkField) -> bool: return f.is_active(elapsed))


## Right-handed: defense button bottom-right, meters bottom-left. Left-handed
## swaps them. On desktop the button is display-only (the Left arrow defends).
func _place_hud() -> void:
	_dock(defense_button, not left_handed)
	defense_button.docked_right = not left_handed
	_dock(meters, left_handed)
	defense_button.show_key_hint = not touch_screen
	_update_defense_button_rect()


func _dock(control: Control, right: bool) -> void:
	var width := control.size.x
	control.anchor_left = 1.0 if right else 0.0
	control.anchor_right = control.anchor_left
	control.offset_left = -24.0 - width if right else 24.0
	control.offset_right = -24.0 if right else 24.0 + width


func _update_defense_button_rect() -> void:
	router.set_defense_button_rect(defense_button.get_global_rect() if touch_screen else Rect2())


func _die(cause: String) -> void:
	dead = true
	_cause = "Eaten by " + cause
	_death_time = 0.0
	router.enabled = false
	motion.end_boost()
	squid.visible = false
	blood.play_at(squid.position)
	# The music stops just before the chomp; the "wah-wah" follows it.
	_stop_music()
	_sound("chomp")
	_buzz("heavy")
	died.emit(cause)


## Eaten: the blood cloud blooms, then Game Over appears over it as it thins.
## Caught: the squid is pulled into the net, which is then reeled up past
## every level to the intro's boat before Game Over.
func _animate_death(delta: float) -> void:
	_death_time += delta
	if caught_in:
		_animate_caught(delta)
		return
	if _death_time >= Tuning.GAME_OVER_SOUND_DELAY:
		_play_game_over_sound()
	if _death_time >= Tuning.DEATH_ANIMATION_SECONDS and not game_over.visible:
		_show_game_over()


## Game Over. When eaten, its sound has already played right after the chomp;
## caught in the net, it plays now. The next screen (Try Again or Title)
## starts its music again.
func _show_game_over() -> void:
	game_over.show_result(_cause, level_number, dive_pearls_before + pearls_collected)
	_play_game_over_sound()


func _play_game_over_sound() -> void:
	if not _game_over_sound_played:
		_game_over_sound_played = true
		_sound("game_over")


func _stop_music() -> void:
	if audio:
		audio.stop_music()


func _animate_caught(delta: float) -> void:
	var drop: NetDrop = caught_in.drop
	if drop.state != NetDrop.State.GONE:
		drop.step(delta, squid.position.x)
		caught_in.queue_redraw()
	# The squid is pulled into the mesh, then rides up inside the net.
	var in_net := Vector2(drop.x, drop.top) + _tangle_offset
	squid.position = squid.position.move_toward(in_net, 900.0 * delta)
	if reel_up == null:
		if _death_time >= Tuning.REEL_UP_START_SECONDS:
			_start_reel_up(drop)
		return
	reel_up.advance(delta)
	if reel_up.is_done() and not game_over.visible:
		_show_game_over()


## Covers the level with the reel-up, starting from where the net is now.
func _start_reel_up(drop: NetDrop) -> void:
	var layer := CanvasLayer.new()
	layer.layer = resume_overlay.layer - 1  # under "Tap to continue" and Game Over
	add_child(layer)
	reel_up = ReelUpScene.instantiate()
	layer.add_child(reel_up)
	reel_up.setup(world.position + Vector2(drop.x, drop.top), _tangle_offset, get_viewport_rect().size.x)
	$HUD.visible = false


func _on_try_again_pressed() -> void:
	# Until the screen flow exists (Phase 3), replay this level when it runs on its own.
	if try_again_requested.get_connections().is_empty():
		get_tree().reload_current_scene()
	else:
		try_again_requested.emit()


func _on_title_pressed() -> void:
	if title_requested.get_connections().is_empty():
		get_tree().change_scene_to_file(TITLE_SCENE)
	else:
		title_requested.emit()




## The squid touched the rock: take control away and play the loop.
func _start_cave_entry() -> void:
	router.enabled = false
	motion.end_boost()
	_sync()
	cave_entry = CaveEntry.new(squid.position, cave.mouth_target(), motion.top, motion.bottom)
	# The music stops just before the chime; the next level starts it again.
	_stop_music()
	_sound("level_complete")
	_buzz("success")
	_cave_time = 0.0


func _animate_cave_entry(delta: float) -> void:
	_cave_time += delta
	var pose := cave_entry.sample(_cave_time)
	squid.position = pose.position
	squid.rotation = pose.rotation
	squid.scale = Vector2.ONE * pose.scale
	squid.modulate.a = pose.alpha
	celebration.position = squid.position
	if pose.looping != celebration.is_trailing():
		celebration.set_trailing(pose.looping)
		if not pose.looping:
			celebration.play_burst()
	if cave_entry.is_done(_cave_time):
		_complete()


func _complete() -> void:
	finished = true
	squid.visible = false
	var rating := PearlRating.for_level(pearls_collected, pearls_total)
	if not is_final_level:
		level_complete.show_result(level_number, pearls_collected, pearls_total)
	completed.emit(pearls_collected, pearls_total, rating)


func _on_next_level_pressed() -> void:
	# Until the screen flow exists (Phase 3), replay the level when it runs on its own.
	if next_level_requested.get_connections().is_empty():
		get_tree().reload_current_scene()
	else:
		next_level_requested.emit()






## Where the squid is drawn on screen, after scrolling.
func squid_screen_position() -> Vector2:
	return world.position + squid.position


func _sync() -> void:
	squid.position = Vector2(distance, motion.y)
	world.position.x = Tuning.SQUID_SCREEN_X - distance
	energy_meter.value = motion.energy
	var camouflaged := defenses.is_camouflaged(elapsed)
	if not cave_entry:
		squid.modulate.a = Tuning.CAMOUFLAGE_OPACITY if camouflaged else 1.0
	defense_button.next_defense = defenses.next_defense()
	var cooldown := defenses.current_cooldown
	defense_button.cooldown_progress = 1.0 if cooldown <= 0.0 \
		else 1.0 - defenses.cooldown_remaining(elapsed) / cooldown
	ink_meter.charges = defenses.ink_charges
	_update_defense_button_rect()
	pearl_counter.collected = pearls_collected
	pearl_counter.total = pearls_total


## Deeper levels: fewer sunlight rays, glowing specks, dimmer bubbles and a
## darker HUD background (see DepthLook).
func _apply_depth_look() -> void:
	scenery.bubble_alpha = DepthLook.bubble_alpha(level_number)
	scenery.glow_specks = DepthLook.glow_specks(level_number)
	scenery.kelp_tint = Color.WHITE.lerp(water_bottom, 0.25 + 0.55 * (level_number - 1) / 9.0)
	var backdrop := DepthLook.hud_backdrop(level_number)
	var panel_style: StyleBoxFlat = meters.get_node("Panel").get_theme_stylebox("panel").duplicate()
	panel_style.bg_color = backdrop
	meters.get_node("Panel").add_theme_stylebox_override("panel", panel_style)
	pearl_counter.backdrop = backdrop
	queue_redraw()


func _draw() -> void:
	var water_y := waterline_y()
	if water_y > 0.0:
		_draw_gradient(Rect2(-WIDE, 0, WIDE * 2, water_y), SKY_TOP, SKY_BOTTOM)
	_draw_gradient(Rect2(-WIDE, water_y, WIDE * 2, 720.0 - water_y), water_top, water_bottom)
	_draw_light_rays(water_y, DepthLook.light_rays(level_number))
	if water_y > 0.0:
		_draw_surface(water_y)


## The waterline: a gently rolling white line with a turquoise one just below.
func _draw_surface(water_y: float) -> void:
	var white := PackedVector2Array()
	var glint := PackedVector2Array()
	var x := -WIDE
	while x <= WIDE:
		var wave := sin(x / 80.0 * PI) * 4.0
		white.append(Vector2(x, water_y + wave))
		glint.append(Vector2(x, water_y + 12.0 - wave * 0.6))
		x += 20.0
	draw_polyline(glint, Color("#A6F0FF", 0.7), 3.0, true)
	draw_polyline(white, Color.WHITE, 5.0, true)


## Slanted shafts of sunlight coming down from the surface.
func _draw_light_rays(water_y: float, strength: float) -> void:
	if strength <= 0.0:
		return
	for i in 6:
		var x := 80.0 + i * 260.0
		var top_width := 60.0 + (i % 3) * 30.0
		var shaft := PackedVector2Array([Vector2(x, water_y), Vector2(x + top_width, water_y),
			Vector2(x + top_width + 260.0, 720.0), Vector2(x + 160.0, 720.0)])
		var alpha := 0.07 * strength
		draw_polygon(shaft, PackedColorArray([Color(1, 1, 1, alpha), Color(1, 1, 1, alpha),
			Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.0)]))


func _draw_gradient(rect: Rect2, top_color: Color, bottom_color: Color) -> void:
	var points := PackedVector2Array([rect.position, rect.position + Vector2(rect.size.x, 0),
		rect.end, rect.position + Vector2(0, rect.size.y)])
	draw_polygon(points, PackedColorArray([top_color, top_color, bottom_color, bottom_color]))
