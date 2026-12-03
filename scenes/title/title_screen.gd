extends Control
## The title screen (spec: features/screens_and_settings.feature): "Pearl
## Hunter", Play and Settings, matching the title mockup. The bottom stays
## clear for the banner ad (Phase 7).

signal play_pressed
signal settings_pressed

const SKY_TOP := Color("#FFD9AE")
const SKY_BOTTOM := Color("#A8DCEF")
const WATER_TOP := Color("#2E97C6")
const WATER_BOTTOM := Color("#0F4C78")
const HORIZON := 250.0
const BOAT := Color("#3B2F2A")
const CABIN := Color("#5A4639")

@onready var play_button: Button = %Play
@onready var settings_button: Button = %Settings


func _ready() -> void:
	play_button.pressed.connect(play_pressed.emit)
	settings_button.pressed.connect(settings_pressed.emit)
	play_button.grab_focus()


func _draw() -> void:
	var w := size.x
	_gradient(Rect2(0, 0, w, HORIZON), SKY_TOP, SKY_BOTTOM)
	_gradient(Rect2(0, HORIZON, w, size.y - HORIZON), WATER_TOP, WATER_BOTTOM)
	draw_line(Vector2(0, HORIZON), Vector2(w, HORIZON), Color(1, 1, 1, 0.55), 4.0)
	# The fishing boat on the horizon.
	var boat := Vector2(90, 196)
	draw_colored_polygon(PackedVector2Array([boat + Vector2(10, 40), boat + Vector2(170, 40),
		boat + Vector2(150, 60), boat + Vector2(28, 60)]), BOAT)
	draw_rect(Rect2(boat + Vector2(60, 20), Vector2(50, 20)), CABIN)
	draw_rect(Rect2(boat + Vector2(120, 2), Vector2(4, 38)), BOAT)
	draw_line(boat + Vector2(124, 6), boat + Vector2(160, 40), BOAT, 2.0)
	# Pearls drifting to the right of the buttons.
	for pearl in [[Vector2(1030, 380), 20.0], [Vector2(1094, 444), 14.0], [Vector2(971, 481), 11.0]]:
		var c: Vector2 = pearl[0]
		var r: float = pearl[1]
		draw_circle(c, r + 8.0, Color(1, 1, 1, 0.16))
		draw_circle(c, r, Color("#C9BDA8"))
		draw_circle(c + Vector2(-2, -2), r - 3.0, Color("#F4EEE3"))
		draw_circle(c + Vector2(-r * 0.35, -r * 0.35), r * 0.3, Color.WHITE)


func _gradient(rect: Rect2, top: Color, bottom: Color) -> void:
	draw_polygon(PackedVector2Array([rect.position, rect.position + Vector2(rect.size.x, 0),
		rect.end, rect.position + Vector2(0, rect.size.y)]), PackedColorArray([top, top, bottom, bottom]))
