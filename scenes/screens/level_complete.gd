extends CanvasLayer
## Level Complete screen, shown over the level when the squid enters the cave.
## Spec: features/pearls_and_levels.feature

signal next_level_pressed

var rating := 0

@onready var level_label: Label = %LevelLabel
@onready var count_label: Label = %CountLabel
@onready var slots: Control = %RatingSlots
@onready var next_button: Button = %NextLevel


func _ready() -> void:
	visible = false
	next_button.pressed.connect(next_level_pressed.emit)


func show_result(level_number: int, collected: int, total: int) -> void:
	rating = PearlRating.for_level(collected, total)
	level_label.text = "LEVEL %d" % level_number
	count_label.text = "%d / %d pearls" % [collected, total]
	slots.rating = rating
	visible = true
	next_button.grab_focus()
