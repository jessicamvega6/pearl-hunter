class_name Feeding
extends RefCounted
## Spec: features/energy_and_feeding.feature
## What eating a small fish does, and when the squid is touching something.


## The box around the squid that touches fish, pearls and predators.
static func squid_hitbox(squid_center: Vector2) -> Rect2:
	return Rect2(squid_center - Tuning.SQUID_HIT_SIZE / 2.0, Tuning.SQUID_HIT_SIZE)


## One fish: +25% energy (up to 100%) and +1 ink charge (up to the maximum).
static func eat_fish(motion: SquidMotion, defenses: DefenseSystem) -> void:
	motion.energy = minf(1.0, motion.energy + Tuning.FISH_ENERGY)
	defenses.add_ink(Tuning.FISH_INK)
