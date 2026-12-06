extends Node2D
## The player's squid (final art: the sleek hunter). Faces right; the
## propulsion trail shows while boosting.

@onready var trail: Line2D = $Trail

var boosting := false:
	set(value):
		boosting = value
		if is_node_ready():
			trail.visible = value


func _ready() -> void:
	trail.visible = boosting


func _draw() -> void:
	# Faces right, centred on its body; the tentacles trail behind.
	Art.draw(self, "squid")
