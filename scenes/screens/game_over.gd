extends CanvasLayer
## Game Over screen, shown after the squid's death animation.
## Spec: features/screens_and_settings.feature

signal try_again_pressed
signal title_pressed

@onready var cause_label: Label = %CauseLabel
@onready var pearls_label: Label = %PearlsLabel
@onready var try_again_button: Button = %TryAgain
@onready var title_button: Button = %Title


func _ready() -> void:
	visible = false
	try_again_button.pressed.connect(try_again_pressed.emit)
	title_button.pressed.connect(title_pressed.emit)


## `cause` is who ate the squid, like "a shark".
func show_result(cause: String, level_number: int, pearls: int) -> void:
	cause_label.text = "Eaten by %s on level %d" % [cause, level_number]
	pearls_label.text = "%d pearls" % pearls if pearls != 1 else "1 pearl"
	visible = true
	try_again_button.grab_focus()
