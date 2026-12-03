extends CanvasLayer
## Shown over a frozen level after the player left the app or hid the tab:
## "Tap to continue", then a 3-2-1 countdown before play resumes. Matches the
## resume mockup. The level drives the countdown with `advance(delta)`.
## Spec: features/screens_and_settings.feature

## The countdown finished; play can resume.
signal resumed

const COUNT_FROM := 3

var counting := false
var _left := 0.0

@onready var tap_button: Button = %Tap
@onready var count_label: Label = %Count


func _ready() -> void:
	visible = false
	tap_button.pressed.connect(start_countdown)


func show_waiting() -> void:
	counting = false
	visible = true
	tap_button.visible = true
	count_label.visible = false
	tap_button.grab_focus()


func is_waiting() -> bool:
	return visible and not counting


func start_countdown() -> void:
	counting = true
	_left = COUNT_FROM
	tap_button.visible = false
	count_label.visible = true
	count_label.text = str(COUNT_FROM)


## The number showing now (3, 2 or 1), or 0 when not counting.
func shown_count() -> int:
	return count_label.text.to_int() if counting else 0


func advance(delta: float) -> void:
	if not counting:
		return
	_left -= delta
	if _left <= 0.0:
		counting = false
		visible = false
		resumed.emit()
	else:
		count_label.text = str(ceili(_left - 0.001))  # (a hair of rounding slack)
