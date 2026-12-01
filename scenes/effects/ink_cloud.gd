extends CPUParticles2D
## The squid's ink: a dark cloud that billows out around the squid, about as
## wide as the ink range, then fades. It stays where it was squirted and
## scrolls away with the world as the squid swims on.


func play_at(where: Vector2) -> void:
	position = where
	restart()
	emitting = true


func is_playing() -> bool:
	return emitting
