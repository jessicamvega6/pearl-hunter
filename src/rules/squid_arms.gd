class_name SquidArms
extends RefCounted
## Spec: features/story_and_depth.feature (the squid's family)
## The shape of a squid's eight arms and two long tentacles at a moment, for
## the family on the You Win screen. Each arm is a chain of joints starting
## at the head. A wave runs along it from base to tip, bigger toward the tip
## and out of step from one arm to the next, so they never move as one.
## Coordinates are the body art's own (see FamilySquid): the head is at the
## origin and the arms hang toward -x, away from the mantle.

const COUNT := 10
const JOINTS := 14
const ARM_LENGTH := 150.0
const TENTACLE_LENGTH := 230.0
## Babies' arms are this much shorter.
const BABY_LENGTH := 0.7
## How fast the wave runs along an arm, and the gap between joints and arms.
const WAVE_SPEED := 2.2
const JOINT_LAG := 0.25
const ARM_LAG := 0.9
const WAVE_SIZE := 2.6
## A slow swing of the whole arm from its base, so the tips drift too.
const SWING := 0.22
const SWING_SPEED := 1.3


## The two outer limbs are the long tentacles, with clubs at their tips.
static func is_tentacle(arm: int) -> bool:
	return arm == 0 or arm == COUNT - 1


static func length(arm: int, baby: bool) -> float:
	return (TENTACLE_LENGTH if is_tentacle(arm) else ARM_LENGTH) * (BABY_LENGTH if baby else 1.0)


## Where an arm joins the head: in a row across the head's underside.
static func base(arm: int) -> Vector2:
	return Vector2(-8.0, -18.0 + arm * 44.0 / (COUNT - 1))


## The wave's bend at one joint of one arm at `time`: -1 to 1. It peaks
## later the further along the arm, so it travels from base to tip.
static func wave(arm: int, joint: int, time: float) -> float:
	return sin(time * WAVE_SPEED - joint * JOINT_LAG + arm * ARM_LAG)


## The arm's joints, base first, at `time` and in this pose:
## `trail` 0 hovering to 1 jetting (arms straight out behind, together);
## `curl` bends them round to hold something; `sweep` bends them all one
## way (to hug); `reach` points the tentacles at an angle, in radians, unless NAN.
static func points(arm: int, time: float, baby := false, trail := 0.0, curl := 0.0,
		sweep := 0.0, reach := NAN) -> PackedVector2Array:
	var spread := (arm - (COUNT - 1) / 2.0) * (0.11 if baby else 0.1)
	var angle := PI + spread * (1.0 - trail * 0.6)
	if is_tentacle(arm) and not is_nan(reach):
		angle = reach
	angle += SWING * (1.0 - trail) * sin(time * SWING_SPEED + arm * 1.7)
	var step := length(arm, baby) / JOINTS
	var at := base(arm)
	var found := PackedVector2Array([at])
	var side := -1.0 if arm < COUNT / 2 else 1.0
	for joint in range(1, JOINTS + 1):
		var along := float(joint) / JOINTS
		angle += WAVE_SIZE * (1.0 - trail) * along * wave(arm, joint, time) / JOINTS
		angle += (curl * side + sweep) * along / JOINTS * 2.4
		at += Vector2.from_angle(angle) * step
		found.append(at)
	return found
