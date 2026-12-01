extends Node
## Autoload: the only place that reads gameplay input.
## Touch goes through GestureRecognizer and the arrow keys through
## KeyboardControls. Scenes listen to the signals below and never read raw
## input. The mouse is ignored on purpose: it only clicks menu buttons.
##
## Levels turn the router on with `enabled = true` and tell it where the
## defense button is with `set_defense_button_rect()`.

signal moved_by(dy: float)              ## touch: move by this many pixels
signal move_axis_changed(axis: int)     ## keyboard: -1 up, 0 stop, 1 down
signal boost_started
signal boost_ended
signal defend_pressed

## Off by default so menu taps never reach the squid.
var enabled := false:
	set(value):
		if enabled and not value:
			release_all()
		enabled = value

## Returns the current time in seconds. Tests replace it.
var clock: Callable = func() -> float: return Time.get_ticks_msec() / 1000.0

var _gestures := GestureRecognizer.new()
var _keys := KeyboardControls.new()
var _touch_boosting := false
var _key_boosting := false


func set_defense_button_rect(rect: Rect2) -> void:
	_gestures.defense_button_rect = rect


func is_boosting() -> bool:
	return _touch_boosting or _key_boosting


func vertical_axis() -> int:
	return _keys.vertical_axis()


func _input(event: InputEvent) -> void:
	if not enabled:
		return
	var now: float = clock.call()
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_apply(_gestures.touch_down(touch.index, touch.position, now), true)
		else:
			_apply(_gestures.touch_up(touch.index, touch.position, now), true)
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		_apply(_gestures.touch_move(drag.index, drag.position, now), true)
	elif event is InputEventKey:
		var key := event as InputEventKey
		_apply(_keys.key_changed(key.keycode, key.pressed, key.echo), false)


func _process(_delta: float) -> void:
	if enabled:
		_apply(_gestures.update(clock.call()), true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		release_all()


## Lets go of every touch and key, for example when the app loses focus.
func release_all() -> void:
	_apply(_gestures.cancel(), true)
	_apply(_keys.release_all(), false)


func _apply(actions: Array[ControlAction], from_touch: bool) -> void:
	for action in actions:
		match action.kind:
			ControlAction.Kind.MOVE_BY:
				moved_by.emit(action.amount)
			ControlAction.Kind.MOVE_AXIS:
				move_axis_changed.emit(int(action.amount))
			ControlAction.Kind.DEFEND:
				defend_pressed.emit()
			ControlAction.Kind.BOOST_START:
				_set_boosting(from_touch, true)
			ControlAction.Kind.BOOST_END:
				_set_boosting(from_touch, false)


## Touch and the Right arrow can both hold a boost; it only starts when the
## first one begins and only ends when the last one lets go.
func _set_boosting(from_touch: bool, on: bool) -> void:
	var was_boosting := is_boosting()
	if from_touch:
		_touch_boosting = on
	else:
		_key_boosting = on
	if is_boosting() and not was_boosting:
		boost_started.emit()
	elif was_boosting and not is_boosting():
		boost_ended.emit()
