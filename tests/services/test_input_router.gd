extends GdUnitTestSuite
## Tests for the InputRouter autoload: real Godot input events in, signals out.

const InputRouterScript := preload("res://src/services/input_router.gd")

var _router: Node
var _now := 0.0
var _log: Array[String] = []


func before_test() -> void:
	_router = auto_free(InputRouterScript.new())
	_router.clock = func() -> float: return _now
	_router.enabled = true
	_now = 0.0
	_log.clear()
	_router.moved_by.connect(func(dy: float) -> void: _log.append("moved_by:%d" % dy))
	_router.move_axis_changed.connect(func(axis: int) -> void: _log.append("axis:%d" % axis))
	_router.boost_started.connect(func() -> void: _log.append("boost_started"))
	_router.boost_ended.connect(func() -> void: _log.append("boost_ended"))
	_router.defend_pressed.connect(func() -> void: _log.append("defend"))


func _touch(index: int, position: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = position
	event.pressed = pressed
	_router._input(event)


func _drag(index: int, position: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = position
	_router._input(event)


func _key(keycode: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = pressed
	_router._input(event)


func _mouse_drag() -> void:
	var press := InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	press.double_click = true
	_router._input(press)
	var motion := InputEventMouseMotion.new()
	motion.relative = Vector2(0, -100)
	_router._input(motion)


func test_a_touch_hold_boosts_and_a_swipe_moves() -> void:
	_touch(0, Vector2(640, 360), true)
	_now = 0.3
	_router._process(0.0)
	_drag(0, Vector2(640, 300))
	_touch(0, Vector2(640, 300), false)

	assert_array(_log).contains_exactly(["boost_started", "moved_by:-60", "boost_ended"])


func test_the_arrow_keys_move_boost_and_defend() -> void:
	_key(KEY_UP, true)
	_key(KEY_RIGHT, true)
	_key(KEY_LEFT, true)
	_key(KEY_RIGHT, false)

	assert_array(_log).contains_exactly(["axis:-1", "boost_started", "defend", "boost_ended"])


func test_the_defense_button_defends_while_a_finger_boosts() -> void:
	_router.set_defense_button_rect(Rect2(1160, 600, 96, 96))
	_touch(0, Vector2(400, 360), true)
	_now = 0.3
	_router._process(0.0)
	_touch(1, Vector2(1200, 640), true)

	assert_array(_log).contains_exactly(["boost_started", "defend"])
	assert_bool(_router.is_boosting()).is_true()


func test_touch_and_keyboard_boosting_together_is_one_boost() -> void:
	_key(KEY_RIGHT, true)
	_touch(0, Vector2(640, 360), true)
	_now = 0.3
	_router._process(0.0)
	_key(KEY_RIGHT, false)

	assert_array(_log).contains_exactly(["boost_started"])
	_touch(0, Vector2(640, 360), false)
	assert_array(_log).contains_exactly(["boost_started", "boost_ended"])


func test_the_mouse_is_ignored() -> void:
	_mouse_drag()
	_now = 1.0
	_router._process(0.0)

	assert_array(_log).is_empty()


func test_nothing_happens_while_disabled() -> void:
	_router.enabled = false
	_key(KEY_LEFT, true)
	_touch(0, Vector2(640, 360), true)
	_now = 1.0
	_router._process(0.0)

	assert_array(_log).is_empty()


func test_disabling_releases_a_held_boost() -> void:
	_key(KEY_RIGHT, true)
	_router.enabled = false

	assert_array(_log).contains_exactly(["boost_started", "boost_ended"])
	assert_bool(_router.is_boosting()).is_false()


func test_losing_focus_releases_everything() -> void:
	_key(KEY_DOWN, true)
	_touch(0, Vector2(640, 360), true)
	_now = 0.3
	_router._process(0.0)
	_router._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)

	assert_array(_log).contains_exactly(["axis:1", "boost_started", "boost_ended", "axis:0"])
