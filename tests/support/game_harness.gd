class_name GameHarness
extends RefCounted
## Builds the whole Game (title, levels, You Win) with its own InputRouter
## and a fake clock, so flow tests can tap buttons and play levels quickly.

const GameScene := preload("res://scenes/game/game.tscn")
const InputRouterScript := preload("res://src/services/input_router.gd")
const AudioScript := preload("res://src/services/audio.gd")
const HapticsScript := preload("res://src/services/haptics.gd")
const AnalyticsScript := preload("res://src/services/analytics.gd")

var game: Node
var router: Node
## Records what music and sound effects were asked for (it isn't in the tree,
## so nothing is heard).
var audio: Node
## Records the vibrations asked for (nothing buzzes).
var haptics: Node
## Records the analytics events (it isn't in the tree, so nothing is sent).
var analytics: Node
var now := 0.0


## A fresh settings file per harness, unless `settings_path` is given (to
## reopen a game with the same saved settings).
var settings_path: String


## Unless `first_launch` is true, the player has already chosen a hand (right),
## so the game opens on the title screen.
func _init(parent: Node, saved_settings: String = "", configure: Callable = Callable(),
		first_launch: bool = false) -> void:
	router = InputRouterScript.new()
	router.clock = func() -> float: return now
	settings_path = saved_settings if saved_settings != "" \
		else "user://test_settings_%d.cfg" % randi()
	if saved_settings == "" and not first_launch:
		GameSettings.load_from(settings_path).set_value("hand", "right")
	game = GameScene.instantiate()
	game.router = router
	audio = AudioScript.new()
	game.audio = audio
	haptics = HapticsScript.new()
	game.haptics = haptics
	analytics = AnalyticsScript.new()
	analytics.enabled = true
	analytics.path = "user://test_analytics_%d.cfg" % randi()
	game.analytics = analytics
	game.settings_path = settings_path
	game.vibration_supported = true
	game.touch_screen = true
	if configure.is_valid():
		configure.call(game)
	parent.add_child(game)


func dispose(keep_settings: bool = false) -> void:
	game.queue_free()
	router.free()
	audio.free()
	haptics.free()
	DirAccess.remove_absolute(analytics.path)
	analytics.free()
	if not keep_settings:
		DirAccess.remove_absolute(settings_path)


var screen: Node:
	get:
		return game.screen


func is_title() -> bool:
	return screen.has_signal("play_pressed")


func is_level() -> bool:
	return screen.has_signal("completed")


func is_you_win() -> bool:
	return screen.has_signal("play_again_pressed")


func tap(button: Button) -> void:
	button.pressed.emit()


func wait(seconds: float, frame: float = 1.0 / 60.0) -> void:
	var left := seconds
	while left > 0.0001:
		var step := minf(frame, left)
		now += step
		router._process(step)
		if screen.has_method("tick"):
			screen.set_physics_process(false)
			screen.tick(step)
		left -= step


## Plays the current level to the cave having collected `collected` pearls.
func finish_level(collected: int) -> void:
	var level: Node2D = screen
	level.pearls_collected = collected
	level.place_cave(level.distance + 150.0)
	var stop := now + 5.0
	while level == screen and not level.finished and now < stop:
		wait(1.0 / 60.0)


## Lets a shark eat the squid, then waits for Game Over.
func get_eaten() -> void:
	var level: Node2D = screen
	level.spawn_shark(Vector2(level.distance + 150.0, level.motion.y))
	var stop := now + 6.0
	while not level.game_over.visible and now < stop:
		wait(1.0 / 60.0)


func is_settings() -> bool:
	return screen.has_signal("back_pressed")


func is_hand_choice() -> bool:
	return screen.has_signal("hand_chosen")


func key_hold(keycode: Key, pressed: bool = true) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = pressed
	router._input(event)


func is_intro() -> bool:
	return screen.has_signal("finished")


## Title -> Play -> Skip: straight into level 1.
func play_to_level_1() -> void:
	tap(screen.get_node("%Play"))
	tap(screen.get_node("%Skip"))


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
