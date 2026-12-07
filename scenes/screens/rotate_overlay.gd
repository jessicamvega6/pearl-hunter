extends CanvasLayer
## "Rotate your device", shown over everything when a mobile browser is held
## upright. It covers the screen and takes every tap until the device is
## turned sideways again. Matches the rotate mockup.
## Spec: features/platform.feature

const TOP := Color("#1B6E9E")
const BOTTOM := Color("#0F4C78")
const GOLD := Color("#FFD27A")
const TEXT_SOFT := Color("#C9D6E2")
const ICON_SIZE := 150.0

var _backdrop: Control
var _icon: Control


func _init() -> void:
	layer = 50
	visible = false
	_backdrop = Control.new()
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP  # nothing behind it can be tapped
	_backdrop.draw.connect(_draw_backdrop)
	add_child(_backdrop)
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 32.0
	column.offset_right = -32.0
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 28)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_backdrop.add_child(column)
	_icon = Control.new()
	_icon.custom_minimum_size = Vector2.ONE * ICON_SIZE
	_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.draw.connect(_draw_icon)
	column.add_child(_icon)
	var heading := Label.new()
	heading.name = "Heading"
	heading.theme_type_variation = &"HeadingLabel"
	heading.text = "Rotate your device"
	heading.add_theme_font_size_override("font_size", 40)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(heading)
	var body := Label.new()
	body.text = "Pearl Hunter plays in landscape. The game is frozen until you turn your phone sideways."
	body.add_theme_font_size_override("font_size", 20)
	body.add_theme_color_override("font_color", TEXT_SOFT)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(body)


## The message shown, for tests.
func message() -> String:
	return (_backdrop.find_child("Heading", true, false) as Label).text


func _draw_backdrop() -> void:
	var r := Rect2(Vector2.ZERO, _backdrop.size)
	_backdrop.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, 0), r.end, Vector2(0, r.end.y)]),
		PackedColorArray([TOP, TOP, BOTTOM, BOTTOM]))


## A faint upright phone, the same phone turned sideways in gold, and an
## arrow turning it.
func _draw_icon() -> void:
	_rounded_frame(Rect2(48, 22, 54, 96), Color(1, 1, 1, 0.45), 5.0)
	_rounded_frame(Rect2(27, 50, 96, 54), GOLD, 6.0)
	# The arc from (118, 30) round to (132, 64), on a circle of radius 46.
	var center := Vector2(86.5, 64.0)
	var from := (Vector2(118, 30) - center).angle()
	var to := (Vector2(132, 64) - center).angle()
	_icon.draw_arc(center, 46.0, from, to, 16, GOLD, 5.0, true)
	_icon.draw_polyline(PackedVector2Array([Vector2(124, 64), Vector2(132, 66), Vector2(136, 58)]), GOLD, 5.0, true)


func _rounded_frame(rect: Rect2, color: Color, width: float) -> void:
	var style := StyleBoxFlat.new()
	style.draw_center = false
	style.border_color = color
	style.set_border_width_all(int(width))
	style.set_corner_radius_all(10)
	style.anti_aliasing = true
	_icon.draw_style_box(style, rect)
