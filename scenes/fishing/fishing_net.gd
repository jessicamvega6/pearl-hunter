extends Node2D
## The fishing net on level 10 (see NetDrop). Hidden until it drops, with no
## shadow or warning. No defense stops it: it ignores camouflage, isn't
## stunned by ink, and catches a boosting squid too. Placeholder art
## matching the Level 10 mockup: a rope mesh with orange floats along the
## top and ropes up to the boat.
## Spec: features/predators.feature

const ROPE := Color("#CDBB92")
const FLOAT := Color("#F2A33A")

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
	draw_line(Vector2(r.position.x + 60, r.position.y), Vector2(-40, r.position.y - 400), ROPE, 3.0)
	draw_line(Vector2(r.end.x - 60, r.position.y), Vector2(40, r.position.y - 400), ROPE, 3.0)
	# Rope mesh.
	var mesh := Color(ROPE, 0.75)
	var gap := 26.0
	var x := r.position.x + gap
	while x < r.end.x:
		draw_line(Vector2(x, r.position.y), Vector2(x, r.end.y), mesh, 2.0)
		x += gap
	var y := r.position.y + gap
	while y < r.end.y:
		draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), mesh, 2.0)
		y += gap
	draw_rect(r, ROPE, false, 4.0)
	draw_line(r.position, Vector2(r.end.x, r.position.y), ROPE, 8.0)
	for i in 5:
		draw_circle(r.position + Vector2(r.size.x * i / 4.0, 0), 11.0, FLOAT)
