class_name Levels
extends RefCounted
## Loads the ten LevelDefinitions by number.

const COUNT := 10


static func path_for(number: int) -> String:
	return "res://src/levels/level_%02d.tres" % number


static func load_level(number: int) -> LevelDefinition:
	assert(number >= 1 and number <= COUNT, "There are only %d levels" % COUNT)
	return load(path_for(number)) as LevelDefinition


static func all() -> Array[LevelDefinition]:
	var levels: Array[LevelDefinition] = []
	for n in range(1, COUNT + 1):
		levels.append(load_level(n))
	return levels
