extends CPUParticles2D
## The squid's blue blood: a brief cartoon splash of round-ish blue blobs
## that fades out within a second. Nothing else: no gore, body parts or
## pools of blood, so the game fits a general all-ages rating.
## Spec: features/predators.feature


func _ready() -> void:
	lifetime = Tuning.SPLASH_SECONDS


func play_at(where: Vector2) -> void:
	position = where
	restart()
	emitting = true
