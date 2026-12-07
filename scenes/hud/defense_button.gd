extends Control
## The HUD defense button (spec: features/defenses.feature). On touch screens
## tapping it deploys the next defense; InputRouter handles the touch using
## this control's rectangle. It shows the next defense's icon, a ring that
## fills as the cooldown ends, and shakes when tapped too early. On desktop
## it only shows information, with a Left arrow key hint.

const Defense = DefenseSystem.Defense
const GOLD := Color("#FFD27A")
const TRACK := Color(1, 1, 1, 0.18)
const FACE := Color(0.031, 0.094, 0.157, 0.92)
const INK := Color("#B9A6FF")
const CAMO := Color("#9BE7FF")
const SHAKE_SECONDS := 0.4

var next_defense := Defense.INK:
	set(value):
		next_defense = value
		queue_redraw()
## 1.0 when ready; climbs from 0.0 to 1.0 as the cooldown ends.
var cooldown_progress := 1.0:
	set(value):
		cooldown_progress = clampf(value, 0.0, 1.0)
		queue_redraw()
## Desktop browsers show a Left arrow hint instead of being tappable.
## Lines the label up with the screen edge the button sits against, so long
## labels like "Next: Camouflage" never run off the screen.
var docked_right := true:
	set(value):
		docked_right = value
		queue_redraw()
var show_key_hint := false:
	set(value):
		show_key_hint = value
		queue_redraw()

var _shake_left := 0.0


func is_ready() -> bool:
	return cooldown_progress >= 1.0


func shake() -> void:
	_shake_left = SHAKE_SECONDS


func is_shaking() -> bool:
	return _shake_left > 0.0


func label_text() -> String:
	return "Next: Ink" if next_defense == Defense.INK else "Next: Camouflage"


func _process(delta: float) -> void:
	if _shake_left > 0.0:
		_shake_left = maxf(0.0, _shake_left - delta)
		queue_redraw()


func _draw() -> void:
	var jiggle := sin(_shake_left * 60.0) * 8.0 * (_shake_left / SHAKE_SECONDS)
	var c := size / 2.0 + Vector2(jiggle, 0)
	var r := minf(size.x, size.y) / 2.0 - 4.0
	# Cooldown ring: full gold when ready, filling clockwise while cooling down.
	draw_circle(c, r, TRACK)
	if cooldown_progress > 0.0:
		var points := PackedVector2Array([c])
		var steps := 48
		for i in steps + 1:
			var a := -PI / 2.0 + TAU * cooldown_progress * i / steps
			points.append(c + Vector2(cos(a), sin(a)) * r)
		if points.size() >= 3:
			draw_colored_polygon(points, GOLD)
	draw_circle(c, r - 8.0, FACE)
	var tint := Color(1, 1, 1, 1.0 if is_ready() else 0.5)
	if next_defense == Defense.INK:
		_draw_drop(c, r * 0.45, INK * tint)
	else:
		_draw_sparkle(c, r * 0.45, CAMO * tint)
	var font := get_theme_default_font()
	var label := label_text()
	var label_width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	var label_x := size.x - label_width if docked_right else 0.0
	draw_string(font, Vector2(label_x, size.y + 22), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 16,
		Color.WHITE)
	if show_key_hint:
		var badge := Rect2(c + Vector2(r * 0.45, -r - 2.0), Vector2(30, 26))
		draw_rect(badge, Color.WHITE)
		_draw_left_arrow(badge.get_center(), Color("#14213D"))


## The Left arrow key's arrow, drawn: the fonts have no ←, and a browser
## has no system font to borrow it from.
func _draw_left_arrow(c: Vector2, color: Color) -> void:
	draw_line(c + Vector2(8, 0), c + Vector2(-7, 0), color, 2.5, true)
	draw_polyline(PackedVector2Array([c + Vector2(-1, -6), c + Vector2(-8, 0), c + Vector2(-1, 6)]),
		color, 2.5, true)


func _draw_drop(c: Vector2, s: float, color: Color) -> void:
	var points := PackedVector2Array([c + Vector2(0, -s)])
	for i in 13:
		var a := PI * 1.15 * (i / 12.0) - PI * 0.075
		points.append(c + Vector2(cos(a) * s * 0.62, sin(a) * s * 0.62 + s * 0.25))
	draw_colored_polygon(points, color)


func _draw_sparkle(c: Vector2, s: float, color: Color) -> void:
	var points := PackedVector2Array()
	for i in 8:
		var a := -PI / 2.0 + TAU * i / 8.0
		var d := s if i % 2 == 0 else s * 0.32
		points.append(c + Vector2(cos(a), sin(a)) * d)
	draw_colored_polygon(points, color)
