class_name GameSettings
extends RefCounted
## Spec: features/screens_and_settings.feature
## The player's settings, saved on the device in a ConfigFile so they're
## remembered between sessions. Everything is on by default; the hand is
## unknown until the player picks one (Phase 3, step 3).

signal changed

const DEFAULT_PATH := "user://settings.cfg"

var music := true
var sound_effects := true
var haptics := true
## Empty until chosen; then "left" or "right".
var hand := ""

var _path: String


## Loads saved settings from `path`, or the defaults if there are none.
static func load_from(path: String = DEFAULT_PATH) -> GameSettings:
	var settings := GameSettings.new()
	settings._path = path
	var file := ConfigFile.new()
	if file.load(path) == OK:
		settings.music = file.get_value("audio", "music", true)
		settings.sound_effects = file.get_value("audio", "sound_effects", true)
		settings.haptics = file.get_value("feel", "haptics", true)
		settings.hand = file.get_value("controls", "hand", "")
	return settings


func is_left_handed() -> bool:
	return hand == "left"


## Changes one setting by name ("music", "sound_effects", "haptics", "hand")
## and saves straight away.
func set_value(setting: String, value: Variant) -> void:
	set(setting, value)
	save()
	changed.emit()


func save() -> void:
	var file := ConfigFile.new()
	file.set_value("audio", "music", music)
	file.set_value("audio", "sound_effects", sound_effects)
	file.set_value("feel", "haptics", haptics)
	file.set_value("controls", "hand", hand)
	file.save(_path)
