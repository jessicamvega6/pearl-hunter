extends Control
## HUD ink display: one drop per charge, filled while the squid has it,
## plus "Ink n/3" so the count can be read at a glance.

const INK := Color("#B9A6FF")
const LABEL := Color("#C9D6E2")
const DROP_SIZE := 26.0
const GAP := 8.0

var charges := Tuning.MAX_INK_CHARGES:
	set(value):
		charges = clampi(value, 0, Tuning.MAX_INK_CHARGES)
		queue_redraw()


func label_text() -> String:
	return "Ink %d/%d" % [charges, Tuning.MAX_INK_CHARGES]


func _draw() -> void:
	for i in Tuning.MAX_INK_CHARGES:
		var center := Vector2(DROP_SIZE / 2.0 + i * (DROP_SIZE + GAP), size.y / 2.0)
		var drop := _drop_points(center)
		if i < charges:
			draw_colored_polygon(drop, INK)
		else:
			drop.append(drop[0])
			draw_polyline(drop, INK, 2.0, true)
	var font := get_theme_default_font()
	var x := Tuning.MAX_INK_CHARGES * (DROP_SIZE + GAP) + 6.0
	draw_string(font, Vector2(x, size.y / 2.0 + 7.0), label_text(),
		HORIZONTAL_ALIGNMENT_LEFT, -1, 20, LABEL)


## A teardrop: a point on top and a round bottom.
func _drop_points(center: Vector2) -> PackedVector2Array:
	var r := DROP_SIZE * 0.32
	var points := PackedVector2Array([center + Vector2(0, -DROP_SIZE * 0.5)])
	for i in 13:
		var t := PI * 1.15 * (i / 12.0) - PI * 0.075
		points.append(center + Vector2(cos(t) * r, sin(t) * r + DROP_SIZE * 0.12))
	return points
