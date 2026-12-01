class_name GestureRecognizer
extends RefCounted
## Spec: features/movement.feature, features/defenses.feature
## Pure rules that turn touches into ControlActions. Time is passed in as
## `now` (seconds) so the rules can be tested without a device.
##
## - A touch that starts on the defense button deploys a defense at once,
##   and nothing else: holding it never boosts.
## - Any other touch is a hold if the finger stays within HOLD_SLOP_PIXELS
##   for HOLD_TO_BOOST_SECONDS. Then the boost starts, and dragging steers.
## - If it moves further first, it's a swipe until the finger lifts, and the
##   squid follows the finger's vertical drag.
## - Only the first finger moves or boosts the squid. Other fingers can
##   still tap the defense button.

enum _State { IDLE, PENDING, SWIPING, BOOSTING }

## Where the on-screen defense button is, in viewport coordinates.
## Empty (the default) means there is no button, as on desktop.
var defense_button_rect := Rect2()

var _state := _State.IDLE
var _primary_id := -1
var _start := Vector2.ZERO
var _last_y := 0.0
var _down_time := 0.0
var _button_touches := {}


func touch_down(id: int, position: Vector2, now: float) -> Array[ControlAction]:
	if defense_button_rect.has_area() and defense_button_rect.has_point(position):
		_button_touches[id] = true
		return [ControlAction.defend()]
	if _primary_id != -1:
		return []
	_primary_id = id
	_state = _State.PENDING
	_start = position
	_last_y = position.y
	_down_time = now
	return []


func touch_move(id: int, position: Vector2, now: float) -> Array[ControlAction]:
	if id != _primary_id:
		return []
	var actions := update(now)
	if _state == _State.PENDING:
		if position.distance_to(_start) <= Tuning.HOLD_SLOP_PIXELS:
			return actions
		_state = _State.SWIPING
	var dy := position.y - _last_y
	_last_y = position.y
	if dy != 0.0:
		actions.append(ControlAction.move_by(dy))
	return actions


func touch_up(id: int, _position: Vector2, _now: float) -> Array[ControlAction]:
	if _button_touches.erase(id):
		return []
	if id != _primary_id:
		return []
	var was_boosting := _state == _State.BOOSTING
	_reset()
	if was_boosting:
		return [ControlAction.boost_end()]
	return []


## Call every frame: a still finger turns into a boost once the hold time passes.
func update(now: float) -> Array[ControlAction]:
	if _state == _State.PENDING and now - _down_time >= Tuning.HOLD_TO_BOOST_SECONDS:
		_state = _State.BOOSTING
		return [ControlAction.boost_start()]
	return []


## Drops every touch, for example when the app loses focus.
func cancel() -> Array[ControlAction]:
	var was_boosting := _state == _State.BOOSTING
	_reset()
	_button_touches.clear()
	if was_boosting:
		return [ControlAction.boost_end()]
	return []


func is_boosting() -> bool:
	return _state == _State.BOOSTING


func _reset() -> void:
	_state = _State.IDLE
	_primary_id = -1
