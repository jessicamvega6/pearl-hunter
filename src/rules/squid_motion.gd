class_name SquidMotion
extends RefCounted
## Spec: features/movement.feature
## Pure rules for where the squid is, how fast it swims, and its boost energy.
## The level calls `step(delta)` every frame; nothing here touches nodes.

## The energy meter should flash: the boost ran out, or a boost was asked
## for with no energy left.
signal energy_flash_requested
signal boost_changed(boosting: bool)

## The squid's vertical position (its centre), in game pixels.
var y := 360.0
## The highest and lowest the squid's centre can go.
var top := Tuning.SQUID_HALF_HEIGHT
var bottom := 720.0 - Tuning.SQUID_HALF_HEIGHT
## 0.0 (empty) to 1.0 (full).
var energy := 1.0
var boosting := false

var _axis := 0


## Sets the play area from the waterline down to the bottom of the screen.
func set_play_area(waterline_y: float, screen_height: float = 720.0) -> void:
	top = waterline_y + Tuning.SQUID_HALF_HEIGHT
	bottom = screen_height - Tuning.SQUID_HALF_HEIGHT
	y = clampf(y, top, bottom)


## Touch: move by the finger's vertical drag.
func move_by(dy: float) -> void:
	y = clampf(y + dy, top, bottom)


## Keyboard: keep moving up (-1), down (1), or stop (0).
func set_axis(axis: int) -> void:
	_axis = clampi(axis, -1, 1)


func start_boost() -> void:
	if boosting:
		return
	if energy <= 0.0:
		energy_flash_requested.emit()
		return
	_set_boosting(true)


func end_boost() -> void:
	_set_boosting(false)


func step(delta: float) -> void:
	if _axis != 0:
		move_by(_axis * Tuning.KEY_MOVE_SPEED * delta)
	if boosting:
		energy = maxf(0.0, energy - Tuning.ENERGY_DRAIN_PER_SECOND * delta)
		if energy <= 0.0:
			_set_boosting(false)
			energy_flash_requested.emit()


func forward_speed() -> float:
	if boosting:
		return Tuning.NORMAL_SWIM_SPEED * Tuning.BOOST_SPEED_MULTIPLIER
	return Tuning.NORMAL_SWIM_SPEED


func _set_boosting(on: bool) -> void:
	if boosting == on:
		return
	boosting = on
	boost_changed.emit(on)
