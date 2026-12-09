extends Node
## The whole game: shows one screen at a time (title, a level, You Win) and
## moves between them, keeping track of the dive (level and pearl total).
## Nothing is saved, so every launch starts on the title screen.
## Spec: features/screens_and_settings.feature, features/pearls_and_levels.feature
##
##   (first launch, touch screens) Hand choice --> Title
##   Title --Play--> Intro --> level 1 --Next Level--> level 2 ... level 10 --> You Win
##   Game Over --Try Again--> level 1 (pearls reset)   --Title--> Title
##   You Win --Play Again--> Title

## A screen was shown; `screen` is the new one (handy for tests).
signal screen_changed(screen: Node)

const TitleScene := preload("res://scenes/title/title_screen.tscn")
const LevelScene := preload("res://scenes/level/level.tscn")
const YouWinScene := preload("res://scenes/screens/you_win.tscn")
const SettingsScene := preload("res://scenes/screens/settings_screen.tscn")
const HandChoiceScene := preload("res://scenes/screens/hand_choice.tscn")
const IntroScene := preload("res://scenes/intro/intro.tscn")
const RotateOverlay := preload("res://scenes/screens/rotate_overlay.gd")

## The input router levels listen to. Defaults to the autoload; tests pass
## their own.
var router: Node
## Music and sound effects. Defaults to the Audio autoload; tests pass their own.
var audio: Node
## Vibration. Defaults to the Haptics autoload; tests pass their own.
var haptics: Node
## Counts new players and plays. Defaults to the Analytics autoload; tests pass
## their own.
var analytics: Node
## Where settings are saved. Tests use their own file.
var settings_path := GameSettings.DEFAULT_PATH
var settings: GameSettings
## What the device can do. Tests set these.
var vibration_supported := Platform.supports_vibration()
var touch_screen := Platform.has_touch_screen()
var mobile_browser := Platform.is_mobile_browser()
## How far in from each edge the notch, rounded corners and home bar reach,
## in game pixels (see SafeArea). Worked out on start; tests set their own.
var safe_margins: Dictionary = {}
var dive := DiveProgress.new()
## Developer only: start the dive at this level, skipping the title, intro and
## hand question (0 = normal start). Set from `-- --level=N` in debug runs;
## release builds ignore it, so players always start at level 1.
var start_at_level := 0
## The screen showing now.
var screen: Node
## "Rotate your device", over every screen while a mobile browser is upright.
var rotate_overlay: CanvasLayer
var _router_was_enabled := false


func _ready() -> void:
	if router == null:
		router = get_node_or_null("/root/InputRouter")
	settings = GameSettings.load_from(settings_path)
	if audio == null:
		audio = get_node_or_null("/root/Audio")
	if audio:
		audio.settings = settings
	if haptics == null:
		haptics = get_node_or_null("/root/Haptics")
	if haptics:
		haptics.settings = settings
		haptics.supported = vibration_supported
	if analytics == null:
		analytics = get_node_or_null("/root/Analytics")
	if analytics:
		analytics.app_opened()
	if safe_margins.is_empty():
		safe_margins = SafeArea.of_device(get_viewport().get_visible_rect().size)
	rotate_overlay = RotateOverlay.new()
	add_child(rotate_overlay)
	get_window().size_changed.connect(func() -> void: check_orientation(Vector2(get_window().size)))
	if start_at_level == 0 and OS.is_debug_build():
		start_at_level = Levels.from_command_line(0)
	if start_at_level > 0:
		dive.start_over()
		dive.level = clampi(start_at_level, 1, Levels.COUNT)
		start_level(dive.level)
	elif touch_screen and settings.hand == "":
		show_hand_choice()
	else:
		show_title()
	check_orientation(Vector2(get_window().size))


## Held upright in a mobile browser: ask the player to rotate, freeze the
## level and stop the controls until the device is sideways again. A frozen
## level then waits for "Tap to continue" as usual.
func check_orientation(window_size: Vector2) -> void:
	var asking := ScreenOrientation.asks_to_rotate(mobile_browser, window_size)
	if asking == rotate_overlay.visible:
		return
	rotate_overlay.visible = asking
	if asking:
		if router:
			_router_was_enabled = router.enabled
			router.enabled = false
		if screen and screen.has_method("freeze"):
			screen.freeze()
	elif router:
		var frozen: bool = screen != null and screen.get("frozen") == true
		router.enabled = _router_was_enabled and not frozen


## First launch on a touch screen: which hand does the player tap with?
## (After the ad consent prompt, once Phase 7 adds it.)
func show_hand_choice() -> void:
	var choice := HandChoiceScene.instantiate()
	choice.hand_chosen.connect(func(hand: String) -> void:
		settings.set_value("hand", hand)
		show_title())
	_show(choice)


func show_title() -> void:
	var title := TitleScene.instantiate()
	title.play_pressed.connect(start_game)
	title.settings_pressed.connect(show_settings)
	_show(title)
	_music("title")


func show_settings() -> void:
	var screen_settings := SettingsScene.instantiate()
	screen_settings.setup(settings, vibration_supported, touch_screen)
	screen_settings.back_pressed.connect(show_title)
	_show(screen_settings)


## Play: a fresh dive. The intro plays first, then level 1.
func start_game() -> void:
	dive.start_over()
	_track("dive_started")
	show_intro()


## The squid escapes the net while learning the controls (or the player skips).
func show_intro() -> void:
	var intro: Node2D = IntroScene.instantiate()
	intro.router = router
	intro.touch_screen = touch_screen
	intro.left_handed = settings.is_left_handed()
	intro.finished.connect(func() -> void: start_level(dive.level))
	_show(intro)


func start_level(number: int) -> void:
	var level: Node2D = LevelScene.instantiate()
	level.definition = Levels.load_level(number)
	level.router = router
	level.audio = audio
	level.haptics = haptics
	level.touch_screen = touch_screen
	level.left_handed = settings.is_left_handed()
	level.is_final_level = number >= Levels.COUNT
	level.dive_pearls_before = dive.pearl_total
	level.completed.connect(_on_level_completed)
	level.next_level_requested.connect(_on_next_level)
	level.try_again_requested.connect(_on_try_again)
	level.title_requested.connect(show_title)
	_show(level)
	_track("level_started", {"level": number})
	_music(DepthLook.music(number))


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
	_track("dive_started")
	start_level(dive.level)


func _track(event: String, details: Dictionary = {}) -> void:
	if analytics:
		analytics.track(event, details)


func _music(track: String) -> void:
	if audio:
		audio.play_music(track)


func _show(next: Node) -> void:
	if screen:
		remove_child(screen)
		screen.queue_free()
	screen = next
	add_child(screen)
	_keep_clear_of_notches(screen)
	screen_changed.emit(screen)


## Moves the screen's buttons and HUD pinned to the edges in by the safe
## area margins: those directly on the screen, and those on its layers.
func _keep_clear_of_notches(node: Node) -> void:
	for child in node.get_children():
		if child is CanvasLayer:
			_keep_clear_of_notches(child)
		elif child is Control and (node == screen or node is CanvasLayer):
			SafeArea.keep_clear(child, safe_margins)
