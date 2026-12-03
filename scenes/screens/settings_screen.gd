extends Control
## The settings screen, matching the mockup: Music, Sound Effects and Haptics
## switches, and on touch screens a Left/Right choice for the defense button.
## Changes save straight away. No ads on this screen.
## Spec: features/screens_and_settings.feature

signal back_pressed

const SWITCH_SIZE := Vector2i(96, 52)
const SWITCH_ON := Color("#2FB67C")
const SWITCH_OFF := Color(1, 1, 1, 0.18)

var settings: GameSettings
var vibration_supported := true
var touch_screen := true

@onready var music: CheckButton = %Music
@onready var sound_effects: CheckButton = %SoundEffects
@onready var haptics: CheckButton = %Haptics
@onready var hand_row: Control = %HandRow
@onready var left_hand: Button = %Left
@onready var right_hand: Button = %Right
@onready var back: Button = %Back


func setup(game_settings: GameSettings, can_vibrate: bool, has_touch: bool) -> void:
	settings = game_settings
	vibration_supported = can_vibrate
	touch_screen = has_touch


func _ready() -> void:
	var on := _switch_texture(true)
	var off := _switch_texture(false)
	for toggle in [music, sound_effects, haptics]:
		toggle.add_theme_icon_override("checked", on)
		toggle.add_theme_icon_override("unchecked", off)
		toggle.add_theme_icon_override("checked_mirrored", on)
		toggle.add_theme_icon_override("unchecked_mirrored", off)
	music.button_pressed = settings.music
	sound_effects.button_pressed = settings.sound_effects
	haptics.button_pressed = settings.haptics
	haptics.visible = vibration_supported
	hand_row.visible = touch_screen
	_show_hand()
	music.toggled.connect(func(on: bool) -> void: settings.set_value("music", on))
	sound_effects.toggled.connect(func(on: bool) -> void: settings.set_value("sound_effects", on))
	haptics.toggled.connect(func(on: bool) -> void: settings.set_value("haptics", on))
	left_hand.pressed.connect(func() -> void: _pick_hand("left"))
	right_hand.pressed.connect(func() -> void: _pick_hand("right"))
	back.pressed.connect(back_pressed.emit)
	back.grab_focus()


func _pick_hand(hand: String) -> void:
	settings.set_value("hand", hand)
	_show_hand()


func _show_hand() -> void:
	left_hand.button_pressed = settings.is_left_handed()
	right_hand.button_pressed = not settings.is_left_handed()


## A big, easy-to-tap switch like the mockup's: a rounded track with a white
## knob, green and knob-right when on.
static func _switch_texture(on: bool) -> ImageTexture:
	var image := Image.create(SWITCH_SIZE.x, SWITCH_SIZE.y, false, Image.FORMAT_RGBA8)
	var r := SWITCH_SIZE.y / 2.0
	var track := SWITCH_ON if on else SWITCH_OFF
	var knob_x := SWITCH_SIZE.x - r if on else r
	for y in SWITCH_SIZE.y:
		for x in SWITCH_SIZE.x:
			var p := Vector2(x + 0.5, y + 0.5)
			var nearest := Vector2(clampf(p.x, r, SWITCH_SIZE.x - r), r)
			var color := Color(0, 0, 0, 0)
			if p.distance_to(nearest) <= r:
				color = track
			if p.distance_to(Vector2(knob_x, r)) <= r - 6.0:
				color = Color.WHITE
			image.set_pixel(x, y, color)
	return ImageTexture.create_from_image(image)


func _draw() -> void:
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
		PackedColorArray([Color("#1B6E9E"), Color("#1B6E9E"), Color("#0F4C78"), Color("#0F4C78")]))
