extends Node2D
## The fishing net on level 10 (see NetDrop). Hidden until it drops, with no
## shadow or warning. No defense stops it: it ignores camouflage, isn't
## stunned by ink, and catches a boosting squid too. A rope mesh with
## orange floats along the top and ropes up to the boat.
## Spec: features/predators.feature

const ROPE := Color("#CDBB92")
const ROPE_DARK := Color("#6E5A36")
## The part of the net drawing that covers the net's area: from the floats
## along the top rope down to the weighted bottom (game pixels from its anchor).
const ART_BODY := Rect2(0, 0, 380, 330)

var display_name := "the net"
## Nothing protects the squid from the net (see the level's _check_eaten).
var ignores_defenses := true
var drop: NetDrop


func setup(world_x: float) -> void:
	drop = NetDrop.new(world_x)
	position = Vector2(world_x, 0)
	visible = false


func hitbox() -> Rect2:
	return drop.rect() if drop.is_in_water() else Rect2()


## Ink doesn't stop the net.
func stun(_until: float) -> void:
	pass


func is_stunned(_now: float) -> bool:
	return false


func shows_question_marks() -> bool:
	return false


func step(delta: float, squid_position: Vector2, _squid_visible: bool, _now: float) -> void:
	drop.step(delta, squid_position.x)
	visible = drop.is_in_water()
	queue_redraw()


func _draw() -> void:
	if not drop.is_in_water():
		return
	var r := drop.rect()
	r.position -= position
	# Ropes up to the boat, above the screen.
	for rope in [[Vector2(r.position.x + 60, r.position.y), Vector2(-40, r.position.y - 400)],
			[Vector2(r.end.x - 60, r.position.y), Vector2(40, r.position.y - 400)]]:
		draw_line(rope[0], rope[1], ROPE_DARK, 6.0)
		draw_line(rope[0], rope[1], ROPE, 3.5)
	Art.draw_fitted(self, "net", ART_BODY, r)
