extends Control
## The You Win screen after level 10 (spec: features/pearls_and_levels.feature):
## the pearl total across all ten levels and Play Again, matching the mockup.

signal play_again_pressed

@onready var total_label: Label = %Total
@onready var play_again_button: Button = %PlayAgain


func _ready() -> void:
	play_again_button.pressed.connect(play_again_pressed.emit)
	play_again_button.grab_focus()


func show_total(pearls: int) -> void:
	total_label.text = str(pearls)


func shown_total() -> int:
	return total_label.text.to_int()


func _draw() -> void:
	# The deep cave: a dark glow with rock above and below.
	var w := size.x
	var center := Vector2(w / 2.0, 330.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color("#03080E"))
	for i in 20:
		draw_circle(center, 560.0 - i * 24.0, Color(0.118, 0.227, 0.322, 0.06))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, 120),
		Vector2(w * 0.8, 60), Vector2(w / 2.0, 50), Vector2(w * 0.2, 60), Vector2(0, 130)]), Color("#050C14"))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 720), Vector2(0, 560), Vector2(w * 0.2, 600),
		Vector2(w / 2.0, 616), Vector2(w * 0.8, 600), Vector2(w, 560), Vector2(w, 720)]), Color("#050C14"))
	for i in 12:
		draw_circle(Vector2(w / 2.0, 580), 200.0 - i * 15.0, Color(1.0, 0.82, 0.48, 0.03))
