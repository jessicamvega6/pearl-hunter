extends Control
## The You Win screen after level 10 (spec: features/pearls_and_levels.feature,
## features/story_and_depth.feature): first the squid comes home to its family
## (see FamilyReunion), then the pearl total across all ten levels and Play
## Again fade in over them. A tap or key press skips straight to the buttons.

signal play_again_pressed

@onready var total_label: Label = %Total
@onready var play_again_button: Button = %PlayAgain
@onready var reunion: Node2D = %Reunion
@onready var column: Control = $Column


func _ready() -> void:
	play_again_button.pressed.connect(play_again_pressed.emit)
	reunion.finished.connect(play_again_button.grab_focus)
	resized.connect(_centre_reunion)
	_centre_reunion()
	tick(0.0)


func _physics_process(delta: float) -> void:
	tick(delta)


## Moves the reunion on and fades You Win in at its end. Tests call this directly.
func tick(delta: float) -> void:
	reunion.advance(delta)
	var alpha: float = reunion.you_win_alpha()
	column.modulate.a = alpha
	column.visible = alpha > 0.0


## A tap, click or key press during the reunion skips to the buttons.
func _unhandled_input(event: InputEvent) -> void:
	if reunion.is_finished():
		return
	var pressed := (event is InputEventScreenTouch or event is InputEventMouseButton \
		or (event is InputEventKey and not event.is_echo())) and event.is_pressed()
	if pressed:
		reunion.skip()
		tick(0.0)
		get_viewport().set_input_as_handled()


## The reunion is laid out for 1280 px; wider screens show more cave either side.
func _centre_reunion() -> void:
	reunion.position.x = (size.x - 1280.0) / 2.0


func show_total(pearls: int) -> void:
	total_label.text = str(pearls)
	reunion.set_pearls(pearls)
	queue_redraw()


func shown_total() -> int:
	return total_label.text.to_int()


func _draw() -> void:
	# Inside the deep cave: rock walls lit at the edges, light falling from an
	# opening above, and the squid's hoard of pearls glowing on the floor.
	var w := size.x
	var o := Vector2((w - 1280.0) / 2.0, 0.0)  # the art is laid out for 1280 px, centred
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0A1A2A"))
	draw_colored_polygon(_at(o, [Vector2(560, 0), Vector2(720, 0), Vector2(900, 720), Vector2(380, 720)]),
		Color("#FFF2C8", 0.08))
	for i in 16:
		draw_circle(o + Vector2(640, 580), 300.0 - i * 18.0, Color(1.0, 0.85, 0.5, 0.035))
	var rock := Color("#163A57")
	var line := Color("#071624")
	var lit := Color("#3D7FA6")
	var left := [Vector2(-o.x - 10, 0), Vector2(520, 0), Vector2(450, 40), Vector2(380, 90), Vector2(300, 150),
		Vector2(200, 240), Vector2(150, 400), Vector2(140, 720), Vector2(-o.x - 10, 720)]
	var right := [Vector2(1290 + o.x, 0), Vector2(760, 0), Vector2(830, 40), Vector2(900, 100), Vector2(990, 160),
		Vector2(1080, 250), Vector2(1130, 420), Vector2(1140, 720), Vector2(1290 + o.x, 720)]
	for wall in [left, right]:
		draw_colored_polygon(_at(o, wall), rock)
		draw_polyline(_at(o, wall.slice(1, 6)), lit, 6.0, true)
		draw_polyline(_at(o, wall.slice(1, 8)), line, 4.0, true)
	for drip in [[Vector2(440, 40), 70.0], [Vector2(310, 120), 56.0], [Vector2(850, 46), 58.0], [Vector2(995, 150), 50.0]]:
		var at: Vector2 = o + drip[0]
		var tip := PackedVector2Array([at + Vector2(-12, -4), at + Vector2(12, -4), at + Vector2(0, drip[1])])
		draw_colored_polygon(tip, rock)
		draw_polyline(PackedVector2Array([tip[0], tip[2], tip[1]]), line, 3.0, true)
	draw_colored_polygon(_at(o, [Vector2(-o.x - 10, 720), Vector2(-o.x - 10, 640), Vector2(320, 630),
		Vector2(640, 642), Vector2(960, 628), Vector2(1290 + o.x, 640), Vector2(1290 + o.x, 720)]), Color("#0F2B42"))
	# The hoard: a heap of pearls with sparkles. With too few pearls to go
	# round there's no hoard; the reunion draws just those few.
	if reunion.is_fight():
		return
	for pearl in [[520, 600, 1.1], [560, 590, 1.2], [600, 578, 1.35], [640, 570, 1.5], [680, 578, 1.35],
			[720, 590, 1.2], [760, 600, 1.1], [540, 560, 1.1], [580, 548, 1.2], [620, 536, 1.35], [660, 536, 1.35],
			[700, 548, 1.2], [740, 560, 1.1], [600, 510, 1.15], [640, 500, 1.35], [680, 510, 1.15]]:
		draw_set_transform(o + Vector2(pearl[0], pearl[1] + 30.0), 0.0, Vector2.ONE * pearl[2])
		Art.draw(self, "pearl")
	for sparkle in [[590, 510, 2.0], [700, 512, 1.6], [556, 560, 1.2], [770, 570, 1.4], [640, 478, 2.0]]:
		draw_set_transform(o + Vector2(sparkle[0], sparkle[1]), 0.0, Vector2.ONE * sparkle[2])
		Art.draw(self, "sparkle")
	draw_set_transform(Vector2.ZERO)
	for speck in [Vector2(240, 300), Vector2(1040, 330), Vector2(180, 560), Vector2(1120, 560)]:
		draw_circle(o + speck, 8.0, Color("#7FF3E4", 0.18))
		draw_circle(o + speck, 2.2, Color("#B8FFF5"))


func _at(offset: Vector2, points: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		out.append(offset + p)
	return out
