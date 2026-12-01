extends Node2D
## Sparkles for the squid's celebratory loop into the cave: a trail that
## streams off the squid while it loops, and a burst as the loop ends.
## It lives beside the squid (not inside it) so the squid's fade-out doesn't
## fade the sparkles too.

@onready var trail: CPUParticles2D = $Trail
@onready var burst: CPUParticles2D = $Burst


func set_trailing(on: bool) -> void:
	trail.emitting = on


func is_trailing() -> bool:
	return trail.emitting


func play_burst() -> void:
	burst.restart()
	burst.emitting = true


func has_burst() -> bool:
	return burst.emitting
