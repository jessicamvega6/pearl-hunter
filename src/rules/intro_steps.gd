class_name IntroSteps
extends RefCounted
## Spec: features/story_and_depth.feature (the intro)
## The three things the intro teaches, in order. Each step waits until the
## player has actually done it; anything else is ignored.
##   WRIGGLE: move up AND down (a swipe each way, or Up and Down)
##   PUSH:    start a boost (hold the screen, or hold Right)
##   INK:     defend (tap the ink button, or press Left)

enum Step { WRIGGLE, PUSH, INK, FREE }

## How far a swipe has to go each way to count as a wriggle.
const WRIGGLE_DISTANCE := 30.0

const TOUCH_PROMPTS := [
	"Swipe up and down to wriggle",
	"Hold to push forward",
	"Tap the ink button to squirt ink",
]
const KEYBOARD_PROMPTS := [
	"Press Up and Down to wriggle",
	"Hold the Right arrow to push forward",
	"Press the Left arrow to squirt ink",
]

var step := Step.WRIGGLE
var _moved_up := 0.0
var _moved_down := 0.0


func prompt(touch_screen: bool) -> String:
	if step == Step.FREE:
		return ""
	return (TOUCH_PROMPTS if touch_screen else KEYBOARD_PROMPTS)[step]


## Touch: the squid was dragged by `dy`. Returns true if the step was done.
func moved_by(dy: float) -> bool:
	if step != Step.WRIGGLE:
		return false
	if dy < 0.0:
		_moved_up += -dy
	else:
		_moved_down += dy
	return _finish_wriggle_if_done()


## Keyboard: Up (-1) or Down (1) was pressed.
func moved_axis(axis: int) -> bool:
	if step != Step.WRIGGLE or axis == 0:
		return false
	if axis < 0:
		_moved_up = WRIGGLE_DISTANCE
	else:
		_moved_down = WRIGGLE_DISTANCE
	return _finish_wriggle_if_done()


func boost_started() -> bool:
	return _advance_from(Step.PUSH)


func defended() -> bool:
	return _advance_from(Step.INK)


func _finish_wriggle_if_done() -> bool:
	if _moved_up >= WRIGGLE_DISTANCE and _moved_down >= WRIGGLE_DISTANCE:
		step = Step.PUSH
		return true
	return false


func _advance_from(expected: Step) -> bool:
	if step != expected:
		return false
	step = Step.FREE if expected == Step.INK else Step.INK
	return true
