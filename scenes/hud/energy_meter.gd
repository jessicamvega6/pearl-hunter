extends Control
## HUD energy meter. Shows the squid's boost energy and flashes when a boost
## runs out or is asked for with no energy left.

const FILL := Color("#7CF5C8")
const TRACK := Color(1, 1, 1, 0.18)
const FLASH := Color("#FF6B6B")
const FLASH_SECONDS := 0.6

## 0.0 (empty) to 1.0 (full).
var value := 1.0:
	set(v):
		value = clampf(v, 0.0, 1.0)
		queue_redraw()

var _flash_left := 0.0


func flash() -> void:
	_flash_left = FLASH_SECONDS
	queue_redraw()


func is_flashing() -> bool:
	return _flash_left > 0.0


func _process(delta: float) -> void:
	if _flash_left > 0.0:
		_flash_left = maxf(0.0, _flash_left - delta)
		queue_redraw()


func _draw() -> void:
	var bar := Rect2(Vector2.ZERO, size)
	draw_rect(bar, TRACK)
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * value, bar.size.y)), FILL)
	# Blink the outline three times while flashing.
	if _flash_left > 0.0 and int(_flash_left * 10.0) % 2 == 0:
		draw_rect(bar.grow(3.0), FLASH, false, 3.0)
