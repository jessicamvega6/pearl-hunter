extends Control
## HUD pearl counter, top-left: a pearl icon and "collected / total".

const PILL := Color(0.031, 0.094, 0.157, 0.72)
const TEXT := Color.WHITE

## The pill's colour; deep levels make it darker (see DepthLook).
var backdrop := PILL:
	set(value):
		backdrop = value
		queue_redraw()
var collected := 0:
	set(value):
		collected = value
		queue_redraw()
var total := 0:
	set(value):
		total = value
		queue_redraw()


func label_text() -> String:
	return "%d / %d" % [collected, total]


func _draw() -> void:
	var r := size.y / 2.0
	var pill := StyleBoxFlat.new()
	pill.bg_color = backdrop
	pill.set_corner_radius_all(int(r))
	draw_style_box(pill, Rect2(Vector2.ZERO, size))
	draw_circle(Vector2(r + 4.0, r), 15.0, Color("#C9BDA8"))
	draw_circle(Vector2(r + 2.0, r - 2.0), 12.0, Color("#F4EEE3"))
	draw_circle(Vector2(r - 1.0, r - 5.0), 4.0, Color.WHITE)
	draw_string(get_theme_default_font(), Vector2(r + 30.0, r + 10.0), label_text(),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 30, TEXT)
