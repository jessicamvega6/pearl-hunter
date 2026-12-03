extends Node
## Autoload: vibrates the phone for key moments, following the Haptics
## setting. Each pattern is a list of buzzes and gaps in milliseconds, with
## a strength from 0 to 1. Only phones and tablets can vibrate.
## Spec: features/audio_and_haptics.feature

## pattern name -> [strength, buzz ms, gap ms, buzz ms, ...]
const PATTERNS := {
	"light": [0.35, 20],
	"double_pulse": [0.6, 40, 70, 40],
	"heavy": [1.0, 140],
	"success": [0.5, 30, 60, 30, 60, 90],
}

var settings: GameSettings
## False on devices that can't vibrate (desktop browsers and computers).
var supported := true
## Every pattern actually played, in order (tests read this).
var played: Array[String] = []


func vibrate(pattern: String) -> void:
	assert(PATTERNS.has(pattern), "Unknown vibration: %s" % pattern)
	if not supported or (settings and not settings.haptics):
		return
	played.append(pattern)
	if is_inside_tree():
		_play(PATTERNS[pattern])


func _play(steps: Array) -> void:
	var strength: float = steps[0]
	for i in range(1, steps.size()):
		if i % 2 == 1:
			Input.vibrate_handheld(steps[i], strength)
		await get_tree().create_timer(steps[i] / 1000.0).timeout
