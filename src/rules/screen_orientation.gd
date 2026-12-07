class_name ScreenOrientation
extends RefCounted
## When the game asks the player to turn their device sideways.
## Spec: features/platform.feature


## Mobile browsers can't lock the screen to landscape, so when one is held
## upright (taller than wide) the game asks the player to rotate it. Phone and
## tablet apps lock to landscape themselves; computers are never asked.
static func asks_to_rotate(mobile_browser: bool, window_size: Vector2) -> bool:
	return mobile_browser and window_size.y > window_size.x
