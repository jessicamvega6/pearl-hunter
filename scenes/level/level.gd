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
const SharkScene := preload("res://scenes/predators/shark.tscn")
const InkCloudScene := preload("res://scenes/effects/ink_cloud.tscn")
const TITLE_SCENE := "res://scenes/title/title_screen.tscn"
const DEMO_SHARKS := [3000.0, 5200.0, 7400.0]
const DEMO_FISH_SPACING := 700.0
const DEMO_PEARL_GROUPS := [2000.0, 4500.0, 7000.0]

const SKY_TOP := Color("#FFE3BE")
const SKY_BOTTOM := Color("#A8DCEF")
const WATER_TOP := Color("#2E97C6")
const WATER_BOTTOM := Color("#1B6E9E")
const WIDE := 6000.0  # wider than any screen, so wide phones never see an edge

## The share of the screen that is sky (0.5 on level 1). Set before adding
## the level to the tree. Level data replaces this in Phase 2.
@export_range(0.0, 1.0) var sky_share := 0.0
## Scatters fish along the way so the level can be played before level data
## exists (Phase 2). Tests turn it off and place their own.
@export var demo_layout := true
@export var level_number := 1
## Where the cave mouth is, in game pixels from the start.
@export var level_length := 9000.0
## Touch screens get a tappable defense button; desktop browsers get a
## display-only one with a Left arrow hint.
@export var touch_screen := DisplayServer.is_touchscreen_available()
## Puts the defense button bottom-left and the meters bottom-right.
## Set from the player's hand choice (Phase 3).
@export var left_handed := false

## The input router to listen to. Defaults to the InputRouter autoload; tests
## pass their own.
var router: Node

## Every level starts with full energy and ink.
var motion := SquidMotion.new()
var defenses := DefenseSystem.new()
## How far the squid has swum, in game pixels.
var distance := 0.0
var pearls_collected := 0
var pearls_total := 0
## True once the squid has disappeared into the cave and Level Complete shows.
var finished := false
## True once the squid has been eaten.
var dead := false
## Seconds of play so far; the defenses use it as their clock.
var elapsed := 0.0
## Set while the squid loops into the cave (see CaveEntry).
var cave_entry: CaveEntry
var _cave_time := 0.0
var _death_time := 0.0
var _cause := ""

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


func _ready() -> void:
	if router == null:
		router = get_node("/root/InputRouter")
	motion.set_play_area(waterline_y())
	motion.y = maxf(motion.top, 360.0)
	scenery.waterline_y = waterline_y()
	cave.waterline_y = waterline_y()
	place_cave(level_length)
	level_complete.next_level_pressed.connect(_on_next_level_pressed)
	game_over.try_again_pressed.connect(_on_try_again_pressed)
	game_over.title_pressed.connect(_on_title_pressed)

	motion.boost_changed.connect(func(on: bool) -> void: squid.boosting = on)
	motion.energy_flash_requested.connect(energy_meter.flash)
	router.moved_by.connect(motion.move_by)
	router.move_axis_changed.connect(motion.set_axis)
	router.boost_started.connect(motion.start_boost)
	router.boost_ended.connect(motion.end_boost)
	router.defend_pressed.connect(_on_defend_pressed)
	_place_hud()
	router.enabled = true
	if demo_layout:
		_spawn_demo_fish()
		_spawn_demo_pearls()
		_spawn_demo_sharks()
	_sync()


func _exit_tree() -> void:
	if router:
		router.enabled = false


func _physics_process(delta: float) -> void:
	tick(delta)


## Advances the level by `delta` seconds. Tests call this directly.
func tick(delta: float) -> void:
	if finished:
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


## Puts a shark in the world at `world_position`.
func spawn_shark(world_position: Vector2) -> Node2D:
	var shark: Node2D = SharkScene.instantiate()
	shark.position = world_position
	predators.add_child(shark)
	return shark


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
			pickups.remove_child(fish)
			fish.queue_free()
	_sync()


func _collect_touching_pearls() -> void:
	var hitbox := Feeding.squid_hitbox(squid.position)
	for pearl in pickups.get_children():
		if pearl.is_in_group("pearls") and hitbox.intersects(pearl.hitbox()):
			pearls_collected += 1
			pickups.remove_child(pearl)
			pearl.queue_free()
	_sync()


func _move_predators(delta: float) -> void:
	var squid_visible := is_squid_visible()
	for predator in predators.get_children():
		predator.step(delta, squid.position, squid_visible, elapsed)


## A predator touching a visible squid eats it.
func _check_eaten() -> void:
	if not is_squid_visible():
		return
	var hitbox := Feeding.squid_hitbox(squid.position)
	for predator in predators.get_children():
		if predator.is_stunned(elapsed):
			continue
		if hitbox.intersects(predator.hitbox()):
			_die(predator.display_name)
			return


## The defense button or the Left arrow: deploy the next defense, or shake
## the button if the cooldown isn't over.
func _on_defend_pressed() -> void:
	match defenses.try_deploy(elapsed):
		DefenseSystem.Defense.INK:
			_deploy_ink()
		DefenseSystem.Defense.CAMOUFLAGE:
			pass  # the squid fades in _sync while camouflaged
		_:
			defense_button.shake()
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
	_cause = cause
	_death_time = 0.0
	router.enabled = false
	motion.end_boost()
	squid.visible = false
	blood.play_at(squid.position)
	died.emit(cause)


## The blood cloud blooms, then Game Over appears over it as it thins.
func _animate_death(delta: float) -> void:
	_death_time += delta
	if _death_time >= Tuning.DEATH_ANIMATION_SECONDS and not game_over.visible:
		game_over.show_result(_cause, level_number, pearls_collected)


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


func _spawn_demo_sharks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for x in DEMO_SHARKS:
		spawn_shark(Vector2(x, rng.randf_range(motion.top + 40.0, motion.bottom - 40.0)))


## The squid touched the rock: take control away and play the loop.
func _start_cave_entry() -> void:
	router.enabled = false
	motion.end_boost()
	_sync()
	cave_entry = CaveEntry.new(squid.position, cave.mouth_target(), motion.top, motion.bottom)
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
	level_complete.show_result(level_number, pearls_collected, pearls_total)
	completed.emit(pearls_collected, pearls_total, rating)


func _on_next_level_pressed() -> void:
	# Until the screen flow exists (Phase 3), replay the level when it runs on its own.
	if next_level_requested.get_connections().is_empty():
		get_tree().reload_current_scene()
	else:
		next_level_requested.emit()


func _spawn_demo_pearls() -> void:
	for x in DEMO_PEARL_GROUPS:
		var y := clampf(360.0 + 80.0 * sin(x), motion.top + 20.0, motion.bottom - 20.0)
		for i in 3:
			spawn_pearl(Vector2(x + i * 70.0, y + (i - 1) * 30.0))


func _spawn_demo_fish() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in range(1, 30):
		spawn_fish(Vector2(i * DEMO_FISH_SPACING, rng.randf_range(motion.top + 20.0, motion.bottom - 20.0)))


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


func _draw() -> void:
	var water_y := waterline_y()
	if water_y > 0.0:
		_draw_gradient(Rect2(-WIDE, 0, WIDE * 2, water_y), SKY_TOP, SKY_BOTTOM)
	_draw_gradient(Rect2(-WIDE, water_y, WIDE * 2, 720.0 - water_y), WATER_TOP, WATER_BOTTOM)
	if water_y > 0.0:
		draw_line(Vector2(-WIDE, water_y), Vector2(WIDE, water_y), Color(1, 1, 1, 0.6), 4.0)


func _draw_gradient(rect: Rect2, top_color: Color, bottom_color: Color) -> void:
	var points := PackedVector2Array([rect.position, rect.position + Vector2(rect.size.x, 0),
		rect.end, rect.position + Vector2(0, rect.size.y)])
	draw_polygon(points, PackedColorArray([top_color, top_color, bottom_color, bottom_color]))
