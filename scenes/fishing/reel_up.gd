extends Node2D
## Caught in the net on level 10: the net, with the squid tangled in it, is
## reeled up past every level to the fishing boat from the intro (see
## ReelUpPath for the timing). The camera follows the net up through each
## level's water, while that level's sea predators wait at the sides and turn
## to watch it go by. At the surface the sea birds circle the boat, the net is
## hauled up on its crane, and then the level shows Game Over. A tap or a key
## press skips straight to the end.
## Spec: features/predators.feature

const Intro := preload("res://scenes/intro/intro.gd")
const NetScript := preload("res://scenes/fishing/fishing_net.gd")
const ROPE := Color("#CDBB92")
const ROPE_DARK := Color("#6E5A36")
const WIDE := 6000.0
## The crane tip the net hangs from, in the column (the intro's crane tip,
## with the intro's waterline at y = 0).
const CRANE := Vector2(780.0, 99.0 - Intro.WATERLINE)
const HANG_SCALE := 0.38
const SETTLE_SECONDS := 0.8  # for the net to move from where it was caught to the middle
const BLEND := 160.0  # the soft edge between two levels' water
## The four places watchers wait in a level's band: [x from the side, y, on the left].
const SLOTS := [[150.0, 170.0, true], [150.0, 190.0, false], [130.0, 560.0, false], [130.0, 570.0, true]]
const WATCHER_SCALE := {"shark": 0.85, "killer_whale": 0.7, "dolphin": 0.95, "seal": 1.0}
const MAX_TURN := 0.6  # how far a watcher turns its head toward the net, in radians
const BIRDS := 5

var path := ReelUpPath.new()
var screen_width := 1280.0
## Each level's [water_top, water_bottom], sea predators and sunlight.
var _waters := []
var _watchers := []
var _rays := []
## Where the net's top middle was on screen when it was caught.
var _net_from := Vector2.ZERO
## Where the squid is tangled, relative to the net's top middle.
var _tangle := Vector2.ZERO


func setup(net_top_on_screen: Vector2, tangle_offset: Vector2, width: float) -> void:
	_net_from = net_top_on_screen
	_tangle = tangle_offset
	screen_width = width
	for n in range(1, ReelUpPath.LEVELS + 1):
		var level := Levels.load_level(n)
		_waters.append([level.water_top, level.water_bottom])
		_watchers.append(ReelUpPath.watcher_kinds(level.predator_set()))
		_rays.append(DepthLook.light_rays(n))
	queue_redraw()


func advance(delta: float) -> void:
	path.advance(delta)
	queue_redraw()


func is_done() -> bool:
	return path.is_done()


func skip() -> void:
	path.skip()
	queue_redraw()


## A tap, click or key press skips to Game Over.
func _input(event: InputEvent) -> void:
	if path.is_done():
		return
	var pressed := (event is InputEventScreenTouch or event is InputEventMouseButton \
		or (event is InputEventKey and not event.is_echo())) and event.is_pressed()
	if pressed:
		skip()
		get_viewport().set_input_as_handled()


## The level whose water the net is passing.
func level_shown() -> int:
	return path.level_shown()


## The waterline's y on screen (above the screen until the camera nears the top).
func waterline_on_screen() -> float:
	return -path.view_top()


## The water colours drawn for level `n`: the level's own.
func water_colors(n: int) -> Array:
	return _waters[n - 1]


func net_scale() -> float:
	return lerpf(1.0, HANG_SCALE, smoothstep(0.0, 1.0, path.haul_progress()))


## The net's top middle on screen: eased from where it was caught to the
## middle of the screen, then hauled up under the crane.
func net_top() -> Vector2:
	var rising := Vector2(CRANE.x, ReelUpPath.NET_SCREEN_Y - NetScript.ART_BODY.size.y / 2.0)
	var held := _net_from.lerp(rising, smoothstep(0.0, SETTLE_SECONDS, path.time))
	var hanging := crane_on_screen() + Vector2(0, 14)
	return held.lerp(hanging, smoothstep(0.0, 1.0, path.haul_progress()))


func net_center() -> Vector2:
	return net_top() + Vector2(0, NetScript.ART_BODY.size.y / 2.0 * net_scale())


func crane_on_screen() -> Vector2:
	return CRANE - Vector2(0, path.view_top())


## Is the boat on screen?
func boat_in_view() -> bool:
	return waterline_on_screen() > 0.0


## The sea predators on screen: [{kind, position, facing}], `facing` being a
## unit vector the way its head points.
func watchers() -> Array:
	var found := []
	for n in range(1, ReelUpPath.LEVELS + 1):
		var top := ReelUpPath.band_top(n) - path.view_top()
		var kinds: Array = _watchers[n - 1]
		if kinds.is_empty() or top <= -ReelUpPath.BAND or top >= 720.0:
			continue
		for i in SLOTS.size():
			var slot: Array = SLOTS[i]
			var left: bool = slot[2]
			var x: float = slot[0] if left else screen_width - slot[0]
			var at := Vector2(x, top + slot[1] + sin(path.time * 2.0 + i) * 6.0)
			var base := 0.0 if left else PI  # facing right on the left, left on the right
			var turn := clampf(wrapf((net_center() - at).angle() - base, -PI, PI), -MAX_TURN, MAX_TURN)
			found.append({"kind": kinds[i % kinds.size()], "position": at, "left": left,
				"turn": turn, "facing": Vector2.RIGHT.rotated(base + turn)})
	return found


## The sea birds circling above the boat, once the sky is on screen:
## [{position, heading}].
func birds() -> Array:
	var found := []
	if not boat_in_view():
		return found
	for i in BIRDS:
		var a := path.time * 0.9 + i * TAU / BIRDS
		var column := Vector2(CRANE.x + cos(a) * 320.0, -150.0 + sin(a) * 35.0 + (i % 2) * 20.0)
		found.append({"position": column - Vector2(0, path.view_top()),
			"heading": Vector2(-sin(a) * 320.0, cos(a) * 35.0).normalized()})
	return found


func _draw() -> void:
	var water_y := waterline_on_screen()
	if water_y > 0.0:
		_gradient(Rect2(-WIDE, 0, WIDE * 2, water_y), Intro.SKY_TOP, Intro.SKY_BOTTOM)
		for cloud in [Vector2(200, -160), Vector2(1060, -140)]:
			draw_set_transform(cloud + Vector2(0, water_y), 0.0, Vector2.ONE * 0.7)
			Art.draw(self, "cloud")
		# The intro's boat. The water is drawn after it and hides the hull.
		draw_set_transform(Vector2(Intro.BOAT_AT.x, water_y), 0.0, Vector2.ONE * Intro.BOAT_SCALE / 1.5)
		Art.draw(self, "boat")
		draw_set_transform(Vector2.ZERO)
	_draw_water()
	_draw_rays(maxf(water_y, 0.0))
	if water_y > -20.0:
		draw_line(Vector2(-WIDE, water_y + 12.0), Vector2(WIDE, water_y + 12.0), Color("#A6F0FF", 0.7), 3.0)
		draw_line(Vector2(-WIDE, water_y), Vector2(WIDE, water_y), Color.WHITE, 5.0)
	_draw_bubbles(water_y)
	for watcher in watchers():
		var s: float = WATCHER_SCALE[watcher.kind]
		# The art faces left: flipped on the left side so it faces the middle.
		draw_set_transform(watcher.position, watcher.turn, Vector2(-s if watcher.left else s, s))
		Art.draw(self, watcher.kind)
	draw_set_transform(Vector2.ZERO)
	_draw_net()
	for bird in birds():
		draw_set_transform(bird.position, 0.0, Vector2(-1.2 if bird.heading.x > 0.0 else 1.2, 1.2))
		Art.draw(self, "sea_bird")
	draw_set_transform(Vector2.ZERO)
	if path.is_rising():
		_draw_level_tag()


## Each level's own water, with a soft edge where two levels meet.
func _draw_water() -> void:
	for n in range(1, ReelUpPath.LEVELS + 1):
		var top := ReelUpPath.band_top(n) - path.view_top()
		if top >= 720.0 or top + ReelUpPath.BAND <= 0.0:
			continue
		var colors: Array = _waters[n - 1]
		_gradient(Rect2(-WIDE, top, WIDE * 2, ReelUpPath.BAND), colors[0], colors[1])
	for n in range(1, ReelUpPath.LEVELS):
		var edge := ReelUpPath.band_top(n + 1) - path.view_top()
		if edge < -BLEND or edge > 720.0 + BLEND:
			continue
		_gradient(Rect2(-WIDE, edge - BLEND / 2.0, WIDE * 2, BLEND), _waters[n - 1][1], _waters[n][0])


## Sunlight shafts, as strong as the level being passed has them.
func _draw_rays(from_y: float) -> void:
	var strength: float = _rays[path.level_shown() - 1]
	if strength <= 0.0:
		return
	var alpha := 0.07 * strength
	for i in 6:
		var x := 80.0 + i * 260.0
		var top_width := 60.0 + (i % 3) * 30.0
		draw_polygon(PackedVector2Array([Vector2(x, from_y), Vector2(x + top_width, from_y),
			Vector2(x + top_width + 260.0, 720.0), Vector2(x + 160.0, 720.0)]),
			PackedColorArray([Color(1, 1, 1, alpha), Color(1, 1, 1, alpha), Color(1, 1, 1, 0), Color(1, 1, 1, 0)]))


## Bubbles fixed in the water, so they rush down past the rising net, with
## streaks behind them while it's moving fast.
func _draw_bubbles(water_y: float) -> void:
	var top := path.view_top()
	var speed := absf(top - _view_top_at(path.time - 0.05)) / 0.05
	var streak := clampf(speed / 900.0, 0.0, 1.0) * 70.0
	var row := int(floor(top / 180.0))
	for r in range(row, row + 6):
		for k in 3:
			var h := hash(Vector2i(r, k))
			var at := Vector2(float(h % 1280), r * 180.0 + float((h >> 11) % 180) - top)
			if at.y < water_y + 10.0 or at.y > 730.0:
				continue
			if streak > 4.0:  # trailing above it, since it's rushing down
				var radius_gap := Vector2(0, 8)
				draw_polyline_colors(PackedVector2Array([at - radius_gap, at - radius_gap - Vector2(0, streak)]),
					PackedColorArray([Color(1, 1, 1, 0.3), Color(1, 1, 1, 0.0)]), 3.0, true)
			var radius := 4.0 + (h >> 20) % 3 * 2.0
			draw_circle(at, radius, Color(1, 1, 1, 0.18))
			draw_arc(at, radius, 0.0, TAU, 14, Color("#E8FBFF", 0.6), 2.0, true)


func _view_top_at(time: float) -> float:
	var probe := ReelUpPath.new()
	probe.time = maxf(time, 0.0)
	return probe.view_top()


## The net, with the squid tangled in it, on ropes up to the crane.
func _draw_net() -> void:
	var s := net_scale()
	var top := net_top()
	var half := NetScript.ART_BODY.size.x / 2.0 * s
	var crane := crane_on_screen()
	for x in [-half + 10.0 * s, half - 10.0 * s]:
		draw_line(top + Vector2(x, 0), crane, ROPE_DARK, 6.0)
		draw_line(top + Vector2(x, 0), crane, ROPE, 3.5)
	draw_set_transform(top + _tangle * s, -0.3, Vector2.ONE * s)
	Art.draw(self, "squid")
	draw_set_transform(Vector2.ZERO)
	Art.draw_fitted(self, "net", NetScript.ART_BODY,
		Rect2(top - Vector2(half, 0), NetScript.ART_BODY.size * s))


## "Level 9" in a pill at the top left, fading in and out as the net passes.
func _draw_level_tag() -> void:
	var through := path.through_level()
	var alpha := minf(smoothstep(0.0, 0.15, through), 1.0 - smoothstep(0.85, 1.0, through))
	if alpha <= 0.01:
		return
	var theme := ThemeDB.get_project_theme()
	var font: Font = theme.default_font if theme and theme.default_font else ThemeDB.fallback_font
	var text := "Level %d" % path.level_shown()
	var pill := Rect2(40, 40, 190, 64)
	draw_style_box(_pill_style(alpha), pill)
	var size := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30)
	var at := pill.position + Vector2((pill.size.x - size.x) / 2.0, 43)
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, 6, Color(0.024, 0.082, 0.145, alpha))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(1, 1, 1, alpha))


func _pill_style(alpha: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.024, 0.086, 0.165, 0.55 * alpha)
	style.border_color = Color(1, 1, 1, 0.7 * alpha)
	style.set_border_width_all(3)
	style.set_corner_radius_all(32)
	return style


func _gradient(rect: Rect2, top: Color, bottom: Color) -> void:
	draw_polygon(PackedVector2Array([rect.position, rect.position + Vector2(rect.size.x, 0),
		rect.end, rect.position + Vector2(0, rect.size.y)]), PackedColorArray([top, top, bottom, bottom]))
