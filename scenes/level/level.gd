extends Node2D
## A level in progress. The squid swims forward on its own; the World node
## scrolls left so the squid stays SQUID_SCREEN_X from the left edge.
## Input arrives as InputRouter signals.
## Spec: features/movement.feature, features/energy_and_feeding.feature

const FishScene := preload("res://scenes/fish/fish.tscn")
const DEMO_FISH_SPACING := 700.0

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

## The input router to listen to. Defaults to the InputRouter autoload; tests
## pass their own.
var router: Node

## Every level starts with full energy and ink.
var motion := SquidMotion.new()
var defenses := DefenseSystem.new()
## How far the squid has swum, in game pixels.
var distance := 0.0

@onready var world: Node2D = $World
@onready var scenery: Node2D = $World/Scenery
@onready var pickups: Node2D = $World/Pickups
@onready var squid: Node2D = $World/Squid
@onready var energy_meter: Control = $HUD/EnergyMeter
@onready var ink_meter: Control = $HUD/InkMeter


func _ready() -> void:
	if router == null:
		router = get_node("/root/InputRouter")
	motion.set_play_area(waterline_y())
	motion.y = maxf(motion.top, 360.0)
	scenery.waterline_y = waterline_y()

	motion.boost_changed.connect(func(on: bool) -> void: squid.boosting = on)
	motion.energy_flash_requested.connect(energy_meter.flash)
	router.moved_by.connect(motion.move_by)
	router.move_axis_changed.connect(motion.set_axis)
	router.boost_started.connect(motion.start_boost)
	router.boost_ended.connect(motion.end_boost)
	router.enabled = true
	if demo_layout:
		_spawn_demo_fish()
	_sync()


func _exit_tree() -> void:
	if router:
		router.enabled = false


func _physics_process(delta: float) -> void:
	tick(delta)


## Advances the level by `delta` seconds. Tests call this directly.
func tick(delta: float) -> void:
	motion.step(delta)
	distance += motion.forward_speed() * delta
	_sync()
	_eat_touching_fish()


func waterline_y() -> float:
	return 720.0 * sky_share


## Puts a fish in the world at `world_position` (x is distance along the level).
func spawn_fish(world_position: Vector2) -> Node2D:
	var fish: Node2D = FishScene.instantiate()
	fish.position = world_position
	pickups.add_child(fish)
	return fish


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
	ink_meter.charges = defenses.ink_charges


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
