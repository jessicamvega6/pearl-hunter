class_name Levels
extends RefCounted
## Loads the ten LevelDefinitions by number.

const COUNT := 10


static func path_for(number: int) -> String:
	return "res://src/levels/level_%02d.tres" % number


static func load_level(number: int) -> LevelDefinition:
	assert(number >= 1 and number <= COUNT, "There are only %d levels" % COUNT)
	return load(path_for(number)) as LevelDefinition


## Which level the command line asks for (`-- --level=7`), or `fallback`.
static func from_command_line(fallback: int) -> int:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--level="):
			return clampi(arg.get_slice("=", 1).to_int(), 1, COUNT)
	return fallback


static func all() -> Array[LevelDefinition]:
	var levels: Array[LevelDefinition] = []
	for n in range(1, COUNT + 1):
		levels.append(load_level(n))
	return levels
