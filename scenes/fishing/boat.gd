extends Node2D
## The fishing boat from the intro, seen from below: its dark hull slides
## into view at the top of the screen as the net is pulled aboard. Colours
## match the intro mockup's boat.

const HULL := Color("#3B2F2A")
const KEEL := Color("#2A211D")
const SLIDE_SECONDS := 0.5

## How far the hull hangs down into the screen once it's in view.
var _shown := 0.0


func appear() -> void:
	visible = true
	_shown = 0.0


func is_in_view() -> bool:
	return visible and _shown >= 1.0


## Slides the hull into view; the level calls this while the net is reeled in.
func advance(delta: float) -> void:
	if visible and _shown < 1.0:
		_shown = minf(1.0, _shown + delta / SLIDE_SECONDS)
		queue_redraw()


func _draw() -> void:
	var drop := lerpf(-90.0, 0.0, ease(_shown, 0.4))
	draw_colored_polygon(PackedVector2Array([Vector2(-320, drop - 20), Vector2(320, drop - 20),
		Vector2(260, drop + 60), Vector2(-250, drop + 60)]), HULL)
	draw_rect(Rect2(-150, drop + 58, 300, 12), KEEL)
