extends SceneTree
## Draws the app icon and loading screen from the game's own art into
## assets/brand/. Run it again after changing the art:
##
##   godot --path . --script tools/make_brand_art.gd
##
## Not headless: the loading screen is a real render of the You Win reunion.
##
##   icon.png                       1024 px app icon: the squid swimming up
##                                  through a blue ocean (iOS, the project)
##   icon_android_foreground.png    Android's adaptive icon, in two layers: the
##   icon_android_background.png    squid alone (smaller, inside the middle 2/3
##                                  every launcher shows) and the ocean
##   splash.png                     1920 x 1080 loading screen: the family
##                                  with their pearls in the cave, under the title

const OUT := "res://assets/brand/"
const ICON := 1024
const ADAPTIVE := 432
const OCEAN_TOP := Color("#3CCBE8")
const OCEAN_BOTTOM := Color("#0E4E8C")
const BUBBLE_FILL := Color(1, 1, 1, 0.18)
const BUBBLE_RING := Color(0.91, 0.98, 1.0, 0.85)
## The squid's heading, swimming up and to the right.
const HEADING := -PI / 5.0
## When in the reunion the loading screen is taken: the family together and
## each baby holding a pearl, one tossing its pearl up.
const SPLASH_SECONDS := 8.4


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var squid := _svg("res://assets/art/squid.svg", 2.6)
	var icon := _ocean(ICON, [[Vector2(250, 760), 26.0], [Vector2(205, 830), 16.0], [Vector2(290, 880), 11.0],
		[Vector2(800, 260), 20.0], [Vector2(850, 200), 12.0]])
	_paste_rotated(icon, squid, Vector2(512, 520), HEADING)
	_save(icon, "icon.png")
	# Android: the squid at 60% so it fits the circle, the bubbles inside it too.
	var small := squid.duplicate()
	small.resize(int(squid.get_width() * 0.6 * ADAPTIVE / ICON), int(squid.get_height() * 0.6 * ADAPTIVE / ICON),
		Image.INTERPOLATE_CUBIC)
	var foreground := Image.create(ADAPTIVE, ADAPTIVE, false, Image.FORMAT_RGBA8)
	_paste_rotated(foreground, small, Vector2(ADAPTIVE, ADAPTIVE) / 2.0, HEADING)
	_save(foreground, "icon_android_foreground.png")
	var k := ADAPTIVE / float(ICON)
	_save(_ocean(ADAPTIVE, [[Vector2(330, 700) * k, 22.0 * k], [Vector2(300, 760) * k, 13.0 * k],
		[Vector2(700, 330) * k, 16.0 * k], [Vector2(740, 290) * k, 10.0 * k]]), "icon_android_background.png")
	await _render_splash()
	print("Wrote assets/brand/")
	quit()


func _svg(path: String, scale: float) -> Image:
	var image := Image.new()
	image.load_svg_from_string(FileAccess.get_file_as_string(path), scale)
	return image


func _save(image: Image, name: String) -> void:
	image.save_png(ProjectSettings.globalize_path(OUT + name))


## The ocean: light at the top, deep blue below, soft rays from the top
## left, and bubbles: [[centre, radius]] in this image's pixels.
func _ocean(size: int, bubbles: Array) -> Image:
	var image := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var rays := [[0.117, 0.088], [0.41, 0.137], [0.742, 0.098]]
	for y in size:
		var c := OCEAN_TOP.lerp(OCEAN_BOTTOM, float(y) / size)
		for x in size:
			var u := (float(x) - float(y) * 0.45) / size
			var lit := c
			for ray in rays:
				if u > ray[0] and u < ray[0] + ray[1]:
					lit = lit.lerp(Color.WHITE, 0.10 * (1.0 - float(y) / size))
			image.set_pixel(x, y, lit)
	for bubble in bubbles:
		_bubble(image, bubble[0], bubble[1], maxf(2.0, bubble[1] * 0.2))
	return image


func _bubble(image: Image, at: Vector2, r: float, ring: float) -> void:
	for y in range(int(at.y - r - 2), int(at.y + r + 3)):
		for x in range(int(at.x - r - 2), int(at.x + r + 3)):
			if x < 0 or y < 0 or x >= image.get_width() or y >= image.get_height():
				continue
			var d := Vector2(x, y).distance_to(at)
			if d <= r:
				var color := BUBBLE_FILL if d <= r - ring else BUBBLE_RING
				image.set_pixel(x, y, image.get_pixel(x, y).blend(color))


## Draws `src` turned by `angle`, centred on `center`.
func _paste_rotated(dest: Image, src: Image, center: Vector2, angle: float) -> void:
	var half := Vector2(src.get_width(), src.get_height()) / 2.0
	var reach := int(half.length()) + 2
	for y in range(int(center.y) - reach, int(center.y) + reach):
		for x in range(int(center.x) - reach, int(center.x) + reach):
			if x < 0 or y < 0 or x >= dest.get_width() or y >= dest.get_height():
				continue
			var p := (Vector2(x, y) - center).rotated(-angle) + half
			if p.x < 0 or p.y < 0 or p.x >= src.get_width() - 1 or p.y >= src.get_height() - 1:
				continue
			var c := src.get_pixelv(Vector2i(p))
			if c.a > 0.0:
				dest.set_pixel(x, y, dest.get_pixel(x, y).blend(c))


## The You Win reunion at SPLASH_SECONDS with the title screen's logo on top.
## As a still the arms would look caught mid-swing, so they're posed to hang
## calmly: no hug or reach, babies' arms uncurled, and each squid at the
## moment in its arm wave when they hang closest to straight down.
func _render_splash() -> void:
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	for i in 20:
		await process_frame
	var you_win = load("res://scenes/screens/you_win.tscn").instantiate()
	get_root().add_child(you_win)
	await process_frame
	you_win.set_physics_process(false)
	you_win.show_total(24)
	var title = load("res://scenes/title/title_screen.tscn").instantiate()
	var logo: Label = title.get_node("Logo")
	title.remove_child(logo)
	title.free()
	var layer := CanvasLayer.new()
	layer.layer = 10
	layer.add_child(logo)
	get_root().add_child(layer)
	var t := 0.0
	while t < SPLASH_SECONDS:
		you_win.tick(1.0 / 60.0)
		t += 1.0 / 60.0
	you_win.column.visible = false
	for squid in you_win.reunion.get_children():
		if "sweep" in squid:
			squid.sweep = 0.0
			squid.reach = NAN
			squid.trail = 0.0
			squid.curl = 0.0
			squid.time = _calmest_time(squid)
			squid.queue_redraw()
	for i in 2:
		await process_frame
	await RenderingServer.frame_post_draw
	var picture := get_root().get_texture().get_image()
	if picture.get_size() != Vector2i(1920, 1080):
		push_error("The window is %s, not 1920 x 1080: run without --headless." % picture.get_size())
	_save(picture, "splash.png")


func _calmest_time(squid: Node2D) -> float:
	var best := 0.0
	var least := INF
	var t := 0.0
	while t < 30.0:
		squid.time = t
		var spread := 0.0
		for arm in squid.arms():
			spread += absf(arm[arm.size() - 1].y - arm[0].y)
		if spread < least:
			least = spread
			best = t
		t += 0.05
	return best
