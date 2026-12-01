extends Control
## Three pearl slots for the pearl rating: filled pearls for the rating,
## dashed empty slots for the rest.

const SLOT := 72.0
const GAP := 22.0

var rating := 0:
	set(value):
		rating = clampi(value, 0, PearlRating.MAX_RATING)
		queue_redraw()


func _draw() -> void:
	var width := PearlRating.MAX_RATING * SLOT + (PearlRating.MAX_RATING - 1) * GAP
	var x0 := (size.x - width) / 2.0
	for i in PearlRating.MAX_RATING:
		var c := Vector2(x0 + SLOT / 2.0 + i * (SLOT + GAP), size.y / 2.0)
		var r := SLOT / 2.0
		if i < rating:
			draw_circle(c, r + 10.0, Color(1, 1, 1, 0.15))
			draw_circle(c, r, Color("#C9BDA8"))
			draw_circle(c + Vector2(-3, -3), r - 5.0, Color("#F4EEE3"))
			draw_circle(c + Vector2(-11, -11), r * 0.25, Color.WHITE)
		else:
			draw_circle(c, r, Color(1, 1, 1, 0.06))
			for k in 16:
				var a := TAU * k / 16.0
				draw_arc(c, r - 1.5, a, a + TAU / 32.0, 4, Color(1, 1, 1, 0.4), 3.0)
