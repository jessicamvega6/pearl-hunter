extends Node2D
## The intro (spec: features/story_and_depth.feature): the squid is caught in a
## fishing boat's net at the surface, and three prompts teach the controls as
## it escapes. Each waits until the player does it (see IntroSteps): wriggle
## (the net loosens), push forward (it tears), squirt ink (the squid breaks
## free). Skip ends it at once. Matches the intro mockup.

## The squid is free (or the player skipped); level 1 can start.
signal finished

const SKY_TOP := Color("#3FA2EA")
const SKY_BOTTOM := Color("#BFE7FB")
const WATER_TOP := Color("#3CCBE8")
const WATER_BOTTOM := Color("#0E4E8C")
const WATERLINE := 200.0
## The boat is drawn at this size (the art is exported at 1.5) with its crane
## tip right above the net bag's rope.
const BOAT_SCALE := 0.78
const BOAT_AT := Vector2(780.0 - 196.0 * BOAT_SCALE, WATERLINE)
const SQUID_HOME := Vector2(780, 455)
const DESIGN_WIDTH := 1280.0
const FREE_SECONDS := 1.3  # the squid swims off before level 1 starts

## The input router to listen to. Defaults to the autoload; tests pass their own.
var router: Node
var touch_screen := true
var left_handed := false
var steps := IntroSteps.new()

var _wriggle_left := 0.0
var _push_left := 0.0
var _free_time := -1.0
var _done := false

@onready var squid: Node2D = $Squid
@onready var net: Node2D = $NetBag
@onready var ink_cloud: CPUParticles2D = $InkCloud
@onready var prompt_label: Label = %Prompt
@onready var step_label: Label = %StepLabel
@onready var skip_button: Button = %Skip
@onready var ink_button: Control = %InkButton
@onready var card: Control = $HUD/Card


func _ready() -> void:
	if router == null:
		router = get_node("/root/InputRouter")
	_center_on_wide_screens()
	router.moved_by.connect(_on_moved_by)
	router.move_axis_changed.connect(_on_move_axis)
	router.boost_started.connect(_on_boost_started)
	router.defend_pressed.connect(_on_defend)
	router.enabled = true
	skip_button.pressed.connect(_finish)
	_place_ink_button()
	_make_room_for_dots()
	step_label.draw.connect(_draw_step_dots)
	_show_step()


func _exit_tree() -> void:
	if router:
		router.enabled = false
		for connection in [[router.moved_by, _on_moved_by], [router.move_axis_changed, _on_move_axis],
				[router.boost_started, _on_boost_started], [router.defend_pressed, _on_defend]]:
			if connection[0].is_connected(connection[1]):
				connection[0].disconnect(connection[1])


func _physics_process(delta: float) -> void:
	tick(delta)


## Advances the animations by `delta` seconds. Tests call this directly.
func tick(delta: float) -> void:
	if _done:
		return
	_wriggle_left = maxf(0.0, _wriggle_left - delta)
	_push_left = maxf(0.0, _push_left - delta)
	if _free_time >= 0.0:
		_free_time += delta
		squid.rotation = 0.0
		squid.position += Vector2(520.0, -40.0) * delta
		if _free_time >= FREE_SECONDS:
			_finish()
		return
	squid.rotation = deg_to_rad(-12.0) + sin(_wriggle_left * 40.0) * 0.35 * (_wriggle_left / 0.5)
	squid.position = SQUID_HOME + Vector2(18.0 * sin(PI * _push_left / 0.5), 0)


## True once the squid is free and swimming off.
func is_free() -> bool:
	return steps.step == IntroSteps.Step.FREE


func _on_moved_by(dy: float) -> void:
	_wriggle_left = 0.5
	if steps.moved_by(dy):
		_after_wriggle()


func _on_move_axis(axis: int) -> void:
	if axis != 0:
		_wriggle_left = 0.5
	if steps.moved_axis(axis):
		_after_wriggle()


func _after_wriggle() -> void:
	net.looseness = 1.0
	_show_step()


func _on_boost_started() -> void:
	if steps.boost_started():
		_push_left = 0.5
		net.torn = true
		_show_step()


func _on_defend() -> void:
	if steps.defended():
		ink_cloud.play_at(squid.position)
		net.open = true
		_free_time = 0.0
		_show_step()


func _finish() -> void:
	if _done:
		return
	_done = true
	router.enabled = false
	finished.emit()


func _show_step() -> void:
	card.visible = not is_free()
	prompt_label.text = steps.prompt(touch_screen)
	var number := mini(int(steps.step) + 1, 3)
	step_label.text = "Step %d of 3" % number
	step_label.queue_redraw()
	var ink_step := steps.step == IntroSteps.Step.INK
	ink_button.visible = ink_step and touch_screen
	_update_ink_rect()


## Three dots before "Step 1 of 3", drawn rather than typed: the fonts have
## no ● or ○, and a browser has no system font to borrow them from.
const DOT_RADIUS := 5.0
const DOT_GAP := 20.0


func _make_room_for_dots() -> void:
	var room := StyleBoxEmpty.new()
	room.content_margin_left = DOT_GAP * 3.0 + 4.0
	step_label.add_theme_stylebox_override("normal", room)


## Filled up to the current step, outlined after it.
func _draw_step_dots() -> void:
	var color := step_label.get_theme_color("font_color")
	var number := mini(int(steps.step) + 1, 3)
	for i in 3:
		var at := Vector2(DOT_RADIUS + 1.0 + i * DOT_GAP, step_label.size.y / 2.0)
		if i < number:
			step_label.draw_circle(at, DOT_RADIUS, color)
		else:
			step_label.draw_arc(at, DOT_RADIUS - 0.75, 0.0, TAU, 20, color, 1.5, true)


## The scene is laid out for a 1280-wide screen. Wider phones show more on
## the right, so the boat and net shift right by half the extra width to stay
## central, clear of the prompt card (which moves in from a notch).
func _center_on_wide_screens() -> void:
	position.x = maxf(0.0, (get_viewport_rect().size.x - DESIGN_WIDTH) / 2.0)


## The ink button sits on the player's side, as it will in levels.
func _place_ink_button() -> void:
	var width := ink_button.size.x
	ink_button.anchor_left = 0.0 if left_handed else 1.0
	ink_button.anchor_right = ink_button.anchor_left
	ink_button.offset_left = 24.0 if left_handed else -24.0 - width
	ink_button.offset_right = ink_button.offset_left + width
	ink_button.docked_right = not left_handed


func _update_ink_rect() -> void:
	var tappable := ink_button.visible and touch_screen
	router.set_defense_button_rect(ink_button.get_global_rect() if tappable else Rect2())


func _draw() -> void:
	var w := 6000.0
	_gradient(Rect2(-w, 0, w * 2, WATERLINE), SKY_TOP, SKY_BOTTOM)
	# The fishing boat at the surface, with a crane holding the net. The sea
	# is drawn after it, so it hides the hull below the waterline.
	draw_set_transform(BOAT_AT, 0.0, Vector2.ONE * BOAT_SCALE / 1.5)
	Art.draw(self, "boat")
	draw_set_transform(Vector2.ZERO)
	_gradient(Rect2(-w, WATERLINE, w * 2, 720.0 - WATERLINE), WATER_TOP, WATER_BOTTOM)
	draw_line(Vector2(-w, WATERLINE + 12.0), Vector2(w, WATERLINE + 12.0), Color("#A6F0FF", 0.7), 3.0)
	draw_line(Vector2(-w, WATERLINE), Vector2(w, WATERLINE), Color.WHITE, 5.0)
	for at in [Vector2(120, 40), Vector2(980, 70)]:
		draw_set_transform(at, 0.0, Vector2.ONE * 0.7)
		Art.draw(self, "cloud")
	draw_set_transform(Vector2.ZERO)


func _gradient(rect: Rect2, top: Color, bottom: Color) -> void:
	draw_polygon(PackedVector2Array([rect.position, rect.position + Vector2(rect.size.x, 0),
		rect.end, rect.position + Vector2(0, rect.size.y)]), PackedColorArray([top, top, bottom, bottom]))
