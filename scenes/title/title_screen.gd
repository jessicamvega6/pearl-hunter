extends Control
## The title screen (spec: features/screens_and_settings.feature): "Pearl
## Hunter", Play and Settings, matching the title mockup. The bottom stays
## clear for the banner ad (Phase 7).

signal play_pressed
signal settings_pressed

const SKY_TOP := Color("#FFC9A0")
const SKY_MIDDLE := Color("#FFE3C4")
const SKY_BOTTOM := Color("#BFE7FB")
const WATER_TOP := Color("#3CCBE8")
const WATER_BOTTOM := Color("#0E4E8C")
const HORIZON := 252.0

@onready var play_button: Button = %Play
@onready var settings_button: Button = %Settings


func _ready() -> void:
	play_button.pressed.connect(play_pressed.emit)
	settings_button.pressed.connect(settings_pressed.emit)
	play_button.grab_focus()


func _draw() -> void:
	var w := size.x
	_gradient(Rect2(0, 0, w, HORIZON * 0.5), SKY_TOP, SKY_MIDDLE)
	_gradient(Rect2(0, HORIZON * 0.5, w, HORIZON * 0.5), SKY_MIDDLE, SKY_BOTTOM)
	for cloud in [[Vector2(160, 80), 0.9], [Vector2(1030, 64), 1.1], [Vector2(660, 175), 0.45]]:
		_art("cloud", cloud[0], cloud[1])
	# The fishing boat on the horizon; the sea hides its hull below the waterline.
	_art("boat", Vector2(180, HORIZON), 0.36 / 1.5)
	_gradient(Rect2(0, HORIZON, w, size.y - HORIZON), WATER_TOP, WATER_BOTTOM)
	for x in [120.0, 520.0, 900.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(x, HORIZON), Vector2(x + 70, HORIZON),
			Vector2(x + 330, size.y), Vector2(x + 180, size.y)]), Color(1, 1, 1, 0.07))
	draw_line(Vector2(0, HORIZON + 12), Vector2(w, HORIZON + 12), Color("#A6F0FF", 0.7), 3.0)
	draw_line(Vector2(0, HORIZON), Vector2(w, HORIZON), Color.WHITE, 5.0)
	_art("kelp", Vector2(70, size.y + 6), 1.4)
	_art("kelp", Vector2(1190, size.y + 6), 1.1)
	# Speed lines behind the squid.
	for line in [[Vector2(36, 392), 44.0], [Vector2(24, 418), 56.0], [Vector2(40, 444), 36.0]]:
		draw_line(line[0], line[0] + Vector2(line[1], 0), Color(1, 1, 1, 0.6), 3.0)
	# Pearls drifting to the right of the buttons, with sparkles.
	for pearl in [[Vector2(1030, 380), 1.5], [Vector2(1094, 444), 1.05], [Vector2(971, 481), 0.85]]:
		_art("pearl", pearl[0], pearl[1])
	for sparkle in [[Vector2(1062, 350), 2.0], [Vector2(1000, 420), 1.0], [Vector2(1118, 418), 0.9]]:
		_art("sparkle", sparkle[0], sparkle[1])
	for fish in [[Vector2(967, 585), 1.6], [Vector2(1030, 612), 1.4], [Vector2(950, 632), 1.25]]:
		_art("fish", fish[0], fish[1])
	for bubble in [[Vector2(470, 560), 9.0], [Vector2(484, 530), 6.0], [Vector2(472, 504), 4.0], [Vector2(860, 520), 7.0]]:
		draw_circle(bubble[0], bubble[1], Color(1, 1, 1, 0.2))
		draw_arc(bubble[0], bubble[1], 0.0, TAU, 16, Color("#E8FBFF"), 2.0, true)


func _art(name: String, at: Vector2, scale_by: float) -> void:
	draw_set_transform(at, 0.0, Vector2.ONE * scale_by)
	Art.draw(self, name)
	draw_set_transform(Vector2.ZERO)


func _gradient(rect: Rect2, top: Color, bottom: Color) -> void:
	draw_polygon(PackedVector2Array([rect.position, rect.position + Vector2(rect.size.x, 0),
		rect.end, rect.position + Vector2(0, rect.size.y)]), PackedColorArray([top, top, bottom, bottom]))
