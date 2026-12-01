class_name KeyboardControls
extends RefCounted
## Spec: features/platform.feature (desktop browsers use the arrow keys)
## Up/Down move while held, holding Right boosts, pressing Left defends.
## Each key works on its own, so the squid can steer and defend while boosting.

var _up := false
var _down := false
var _boosting := false


func key_changed(keycode: Key, pressed: bool, echo: bool = false) -> Array[ControlAction]:
	if echo:
		return []
	match keycode:
		KEY_UP:
			return _set_vertical(pressed, _down) if pressed != _up else []
		KEY_DOWN:
			return _set_vertical(_up, pressed) if pressed != _down else []
		KEY_RIGHT:
			if pressed != _boosting:
				_boosting = pressed
				return [ControlAction.boost_start() if pressed else ControlAction.boost_end()]
		KEY_LEFT:
			if pressed:
				return [ControlAction.defend()]
	return []


## -1 moves up, 1 moves down, 0 stops (also when both are held).
func vertical_axis() -> int:
	return int(_down) - int(_up)


## Lets go of every key, for example when the browser tab loses focus.
func release_all() -> Array[ControlAction]:
	var actions: Array[ControlAction] = []
	if _up or _down:
		_up = false
		_down = false
		actions.append(ControlAction.move_axis(0))
	if _boosting:
		_boosting = false
		actions.append(ControlAction.boost_end())
	return actions


func _set_vertical(up: bool, down: bool) -> Array[ControlAction]:
	_up = up
	_down = down
	return [ControlAction.move_axis(vertical_axis())]
