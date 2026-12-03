class_name GameHarness
extends RefCounted
## Builds the whole Game (title, levels, You Win) with its own InputRouter
## and a fake clock, so flow tests can tap buttons and play levels quickly.

const GameScene := preload("res://scenes/game/game.tscn")
const InputRouterScript := preload("res://src/services/input_router.gd")

var game: Node
var router: Node
var now := 0.0


func _init(parent: Node) -> void:
	router = InputRouterScript.new()
	router.clock = func() -> float: return now
	game = GameScene.instantiate()
	game.router = router
	parent.add_child(game)


func dispose() -> void:
	game.queue_free()
	router.free()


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
		if is_level():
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
