extends Node2D
## The squid's blue blood: a few dense puffs that bloom where the squid was
## and slowly swell, drift and thin out, with smaller wisps curling outward,
## the way blood disperses in water. Gone within BLOOD_SECONDS. Its colour,
## Tuning.BLOOD_BLUE, isn't used anywhere else. No gore, body parts or pools.
## Spec: features/predators.feature

@onready var cloud: CPUParticles2D = $Cloud
@onready var wisps: CPUParticles2D = $Wisps


func _ready() -> void:
	for emitter in emitters():
		emitter.color = Tuning.BLOOD_BLUE
	cloud.lifetime = Tuning.BLOOD_SECONDS
	wisps.lifetime = Tuning.BLOOD_SECONDS * 0.85


func emitters() -> Array[CPUParticles2D]:
	return [cloud, wisps]


func play_at(where: Vector2) -> void:
	position = where
	for emitter in emitters():
		emitter.restart()
		emitter.emitting = true


func is_playing() -> bool:
	return cloud.emitting or wisps.emitting


## The longest any particle lives, in seconds.
func longest_lifetime() -> float:
	return maxf(cloud.lifetime, wisps.lifetime)
