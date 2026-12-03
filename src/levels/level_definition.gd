class_name LevelDefinition
extends Resource
## One level's data: how it looks and what's in it. Every level is a
## `level_NN.tres` file next to this script, generated once by
## `tools/generate_levels.py` and then free to hand-tune in the Godot editor.
## Spec: features/predators.feature (predators by level),
## features/story_and_depth.feature (sky share, darker water)

## The predator kinds a level can contain.
const KINDS := ["sea_bird", "dolphin", "seal", "shark", "killer_whale", "fishing_net"]

@export var number := 1
## Share of the screen height that is sky (0.0 = completely underwater).
@export_range(0.0, 1.0) var sky_share := 0.0
## Water colour at the top and bottom of the screen.
@export var water_top := Color("#2E97C6")
@export var water_bottom := Color("#1B6E9E")
## Where the cave is, in game px from the start.
@export var length := 9000.0
## Positions in the world (x = distance along the level, y = screen height).
@export var pearls := PackedVector2Array()
@export var fish := PackedVector2Array()
## Predator spawns: `predator_kinds[i]` appears at `predator_positions[i]`.
## A sea bird entry is a whole flock; a fishing net's y is ignored.
@export var predator_kinds := PackedStringArray()
@export var predator_positions := PackedVector2Array()


func waterline_y(screen_height: float = 720.0) -> float:
	return screen_height * sky_share


## The distinct predator kinds in this level, in KINDS order.
func predator_set() -> Array[String]:
	var found: Array[String] = []
	for kind in KINDS:
		if predator_kinds.has(kind):
			found.append(kind)
	return found
