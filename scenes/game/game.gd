extends Node
## The whole game: shows one screen at a time (title, a level, You Win) and
## moves between them, keeping track of the dive (level and pearl total).
## Nothing is saved, so every launch starts on the title screen.
## Spec: features/screens_and_settings.feature, features/pearls_and_levels.feature
##
##   Title --Play--> level 1 --Next Level--> level 2 ... level 10 --> You Win
##   Game Over --Try Again--> level 1 (pearls reset)   --Title--> Title
##   You Win --Play Again--> Title

## A screen was shown; `screen` is the new one (handy for tests).
signal screen_changed(screen: Node)

const TitleScene := preload("res://scenes/title/title_screen.tscn")
const LevelScene := preload("res://scenes/level/level.tscn")
const YouWinScene := preload("res://scenes/screens/you_win.tscn")

## The input router levels listen to. Defaults to the autoload; tests pass
## their own.
var router: Node
var dive := DiveProgress.new()
## The screen showing now.
var screen: Node


func _ready() -> void:
	if router == null:
		router = get_node_or_null("/root/InputRouter")
	show_title()


func show_title() -> void:
	var title := TitleScene.instantiate()
	title.play_pressed.connect(start_game)
	_show(title)


## Play: a fresh dive from level 1. (The intro comes before it in Phase 3, step 5.)
func start_game() -> void:
	dive.start_over()
	start_level(dive.level)


func start_level(number: int) -> void:
	var level: Node2D = LevelScene.instantiate()
	level.definition = Levels.load_level(number)
	level.router = router
	level.is_final_level = number >= Levels.COUNT
	level.dive_pearls_before = dive.pearl_total
	level.completed.connect(_on_level_completed)
	level.next_level_requested.connect(_on_next_level)
	level.try_again_requested.connect(_on_try_again)
	level.title_requested.connect(show_title)
	_show(level)


func show_you_win() -> void:
	var you_win := YouWinScene.instantiate()
	you_win.play_again_pressed.connect(show_title)
	_show(you_win)
	you_win.show_total(dive.pearl_total)


func _on_level_completed(collected: int, _total: int, _rating: int) -> void:
	dive.finish_level(collected)
	if dive.is_final_level():
		show_you_win()


func _on_next_level() -> void:
	dive.advance()
	start_level(dive.level)


## Try Again: straight back to level 1 with the pearl total reset (no intro).
func _on_try_again() -> void:
	dive.start_over()
	start_level(dive.level)


func _show(next: Node) -> void:
	if screen:
		remove_child(screen)
		screen.queue_free()
	screen = next
	add_child(screen)
	screen_changed.emit(screen)
