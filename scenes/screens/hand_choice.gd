extends Control
## The first-launch question on touch screens: "Which hand do you tap with?"
## Each card shows a little phone with the defense button on that side.
## Matches the hand-choice mockup.
## Spec: features/screens_and_settings.feature

## "left" or "right".
signal hand_chosen(hand: String)

@onready var left_button: Button = %Left
@onready var right_button: Button = %Right


func _ready() -> void:
	left_button.pressed.connect(func() -> void: hand_chosen.emit("left"))
	right_button.pressed.connect(func() -> void: hand_chosen.emit("right"))
	for button in [left_button, right_button]:
		button.draw.connect(_draw_phone.bind(button))


func _draw() -> void:
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
		PackedColorArray([Color("#1B6E9E"), Color("#1B6E9E"), Color("#0F4C78"), Color("#0F4C78")]))


## A little landscape phone above the label: the defense button sits in the
## bottom corner on the button's side, the energy bar in the other.
func _draw_phone(button: Button) -> void:
	var left := button == left_button
	var phone := Rect2(Vector2((button.size.x - 300.0) / 2.0, 24.0), Vector2(300, 168))
	var screen := StyleBoxFlat.new()
	screen.bg_color = Color("#2287B8")
	screen.border_color = Color("#0A1A2A")
	screen.set_border_width_all(4)
	screen.set_corner_radius_all(16)
	button.draw_style_box(screen, phone)
	var defend_x := phone.position.x + 36.0 if left else phone.end.x - 36.0
	var meter_x := phone.end.x - 102.0 if left else phone.position.x + 16.0
	button.draw_circle(Vector2(defend_x, phone.end.y - 36.0), 24.0, Color("#FFD27A"))
	button.draw_circle(Vector2(defend_x, phone.end.y - 36.0), 16.0, Color(0.031, 0.094, 0.157, 0.92))
	button.draw_rect(Rect2(Vector2(meter_x, phone.end.y - 30.0), Vector2(86, 12)), Color("#7CF5C8"))
