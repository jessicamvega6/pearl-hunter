class_name SafeArea
extends RefCounted
## Keeping buttons and the HUD clear of notches, camera holes, rounded
## corners and the home bar on phones. The safe area is the part of the
## screen nothing covers; its margins are how far in from each edge it starts.
## Spec: features/platform.feature

const NONE := {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0}


## The margins in game pixels, from the safe area and screen in device
## pixels and the size of the game's view (the game scales the screen
## evenly, so one ratio converts both ways).
static func margins(safe: Rect2, screen: Vector2, view: Vector2) -> Dictionary:
	if screen.x <= 0.0 or safe.size.x <= 0.0 or safe.size.y <= 0.0:
		return NONE.duplicate()
	var scale := view.x / screen.x
	return {
		"left": maxf(0.0, safe.position.x) * scale,
		"top": maxf(0.0, safe.position.y) * scale,
		"right": maxf(0.0, screen.x - safe.end.x) * scale,
		"bottom": maxf(0.0, screen.y - safe.end.y) * scale,
	}


## This device's margins. Only phones and tablets have a safe area: on a
## computer the "safe area" is the desktop without its menu bar and dock,
## which says nothing about the game's window.
static func of_device(view: Vector2) -> Dictionary:
	if not (OS.has_feature("android") or OS.has_feature("ios")):
		return NONE.duplicate()
	return margins(Rect2(DisplayServer.get_display_safe_area()), Vector2(DisplayServer.screen_get_size()), view)


## Moves a control pinned to the screen's edges in by the margins on those
## edges. Controls stretched across the whole screen (backgrounds, dimming)
## stay as they are, so they still reach under the notch.
static func keep_clear(control: Control, margins: Dictionary) -> void:
	var across := control.anchor_left == 0.0 and control.anchor_right == 1.0
	var down := control.anchor_top == 0.0 and control.anchor_bottom == 1.0
	if across and down:
		return
	if control.anchor_left == 0.0:
		control.offset_left += margins.left
	if control.anchor_right == 0.0:
		control.offset_right += margins.left
	if control.anchor_left == 1.0:
		control.offset_left -= margins.right
	if control.anchor_right == 1.0:
		control.offset_right -= margins.right
	if control.anchor_top == 0.0:
		control.offset_top += margins.top
	if control.anchor_bottom == 0.0:
		control.offset_bottom += margins.top
	if control.anchor_top == 1.0:
		control.offset_top -= margins.bottom
	if control.anchor_bottom == 1.0:
		control.offset_bottom -= margins.bottom
