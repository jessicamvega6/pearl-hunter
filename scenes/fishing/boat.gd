extends Node2D
## The fishing boat from the intro: its hull slides into view at the top of
## the screen as the net is pulled aboard (the deck and cabin stay above it).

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
	# The art's waterline sits 40 px below the deck, which lines up with `drop - 20`.
	Art.draw(self, "boat", Vector2(0, drop + 40.0))
