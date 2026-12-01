extends Node2D
## The player's squid. Placeholder art drawn in code (final art comes in
## Phase 5). Faces right; the propulsion trail shows while boosting.

const BODY := Color("#FF8A65")
const FIN := Color("#F0663E")
const EYE := Color("#FFFFFF")
const PUPIL := Color("#14213D")

@onready var trail: Line2D = $Trail

var boosting := false:
	set(value):
		boosting = value
		if is_node_ready():
			trail.visible = value


func _ready() -> void:
	trail.visible = boosting


func _draw() -> void:
	# Same outline as the design mockups, centred on the squid's position.
	# Tentacles trail behind (to the left of) the body.
	for offset in [-8.0, -3.0, 3.0, 8.0]:
		var points := PackedVector2Array()
		for i in 7:
			points.append(Vector2(-36.0 - i * 6.5, offset * (1.0 + i * 0.08) + sin(i * 1.4 + offset) * 3.0))
		draw_polyline(points, BODY, 4.0, true)
	# Mantle: a teardrop pointing right, the way the squid swims.
	draw_colored_polygon(PackedVector2Array([
		Vector2(-39, -12), Vector2(-17, -20), Vector2(19, -16), Vector2(39, 0),
		Vector2(19, 16), Vector2(-17, 22), Vector2(-39, 12)]), BODY)
	draw_colored_polygon(PackedVector2Array([Vector2(17, -11), Vector2(31, -22), Vector2(34, -5)]), FIN)
	draw_colored_polygon(PackedVector2Array([Vector2(17, 11), Vector2(31, 22), Vector2(34, 5)]), FIN)
	draw_circle(Vector2(-26, -3), 7.5, EYE)
	draw_circle(Vector2(-23.5, -3), 4.0, PUPIL)
