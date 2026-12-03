class_name LevelHarness
extends RefCounted
## Builds a real level scene with its own InputRouter and a fake clock, so
## scenario tests can send touches and key presses and step time exactly.

const LevelScene := preload("res://scenes/level/level.tscn")
const InputRouterScript := preload("res://src/services/input_router.gd")
const AudioScript := preload("res://src/services/audio.gd")
const HapticsScript := preload("res://src/services/haptics.gd")
const MIDDLE := Vector2(640, 400)

var level: Node2D
var router: Node
## Records the sound effects the level asks for (nothing is heard).
var audio: Node
## Records the vibrations asked for (nothing buzzes).
var haptics: Node
var now := 0.0


## Adds a level under `parent` (the test suite). Physics is off; call `wait`.
## `configure` can set level options before it starts, like `touch_screen`.
func _init(parent: Node, sky_share: float = 0.0, configure: Callable = Callable()) -> void:
	router = InputRouterScript.new()
	router.clock = func() -> float: return now
	level = LevelScene.instantiate()
	level.sky_share = sky_share
	level.load_layout = false
	level.level_number = 1
	level.touch_screen = true
	if configure.is_valid():
		configure.call(level)
	level.router = router
	audio = AudioScript.new()
	level.audio = audio
	haptics = HapticsScript.new()
	level.haptics = haptics
	parent.add_child(level)
	level.set_physics_process(false)


func dispose() -> void:
	level.queue_free()
	router.free()
	audio.free()
	haptics.free()


var motion: SquidMotion:
	get:
		return level.motion


## Lets `seconds` of game time pass, in small frames like the real game.
func wait(seconds: float, frame: float = 1.0 / 60.0) -> void:
	var left := seconds
	while left > 0.0001:
		var step := minf(frame, left)
		now += step
		router._process(step)
		level.tick(step)
		left -= step


func touch(index: int, position: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = position
	event.pressed = pressed
	router._input(event)


func drag(index: int, position: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = position
	router._input(event)


## A quick swipe from `from` by `dy` pixels, in a few drag steps.
func swipe(dy: float, from: Vector2 = MIDDLE) -> void:
	touch(0, from, true)
	for i in range(1, 5):
		wait(0.02)
		drag(0, from + Vector2(0, dy * i / 4.0))
	touch(0, from + Vector2(0, dy), false)


## Presses and holds the screen still for `seconds`, without lifting.
func hold(seconds: float, at: Vector2 = MIDDLE) -> void:
	touch(0, at, true)
	wait(seconds)


func key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = pressed
	router._input(event)


func squid_y() -> float:
	return level.motion.y


func is_boosting() -> bool:
	return level.motion.boosting


func trail_visible() -> bool:
	return level.squid.get_node("Trail").visible


## Puts a fish `ahead` pixels in front of the squid, at the squid's height.
func put_fish_ahead(ahead: float = 100.0) -> Node2D:
	return level.spawn_fish(Vector2(level.distance + ahead, level.motion.y))


func ink() -> int:
	return level.defenses.ink_charges


func energy() -> float:
	return level.motion.energy


## Puts a pearl `ahead` pixels in front of the squid, at the squid's height.
func put_pearl_ahead(ahead: float = 100.0) -> Node2D:
	return level.spawn_pearl(Vector2(level.distance + ahead, level.motion.y))


## Adds pearls far beyond the cave, so they count toward the total only.
func add_far_pearls(count: int) -> void:
	for i in count:
		level.spawn_pearl(Vector2(level.level_length + 5000.0 + i * 50.0, level.motion.y))


## Puts a shark `ahead` pixels in front of the squid, at the squid's height.
func put_shark_ahead(ahead: float = 300.0) -> Node2D:
	return put_creature_ahead("shark", ahead)


## Puts a sea creature `ahead` pixels in front of the squid, at its height.
func put_creature_ahead(kind: String, ahead: float = 300.0) -> Node2D:
	return level.spawn_sea_creature(kind, Vector2(level.distance + ahead, level.motion.y))


## The centre of the defense button, where a finger taps it.
func defense_button_center() -> Vector2:
	return level.defense_button.get_global_rect().get_center()


## Taps the defense button with finger `index`.
func tap_defense_button(index: int = 1) -> void:
	touch(index, defense_button_center(), true)
	touch(index, defense_button_center(), false)


func last_defense() -> DefenseSystem.Defense:
	return level.defenses.last_used

