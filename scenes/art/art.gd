class_name Art
extends RefCounted
## Draws the final art: textures exported from art/style_a.svg by
## tools/export_art.py, each placed by ArtSheet relative to the node drawing it.
## The textures are twice their in-game size, so they stay crisp on phones.

static var _textures := {}


static func texture(name: String) -> Texture2D:
	if not _textures.has(name):
		_textures[name] = load("res://assets/art/%s.svg" % name)
	return _textures[name]


## Where `name` sits around a node's origin, in game pixels.
static func rect(name: String) -> Rect2:
	return ArtSheet.RECTS[name]


## Draws `name` with its anchor at `at` in `canvas`'s coordinates.
static func draw(canvas: CanvasItem, name: String, at := Vector2.ZERO, tint := Color.WHITE) -> void:
	var r := rect(name)
	r.position += at
	canvas.draw_texture_rect(texture(name), r, false, tint)


## Draws `name` stretched to fill `area`, mapping its anchor box onto it:
## `source` is the part of the drawing (relative to its anchor, in game pixels)
## that should land exactly on `area`.
static func draw_fitted(canvas: CanvasItem, name: String, source: Rect2, area: Rect2, tint := Color.WHITE) -> void:
	var r := rect(name)
	var sx := area.size.x / source.size.x
	var sy := area.size.y / source.size.y
	var pos := area.position + (r.position - source.position) * Vector2(sx, sy)
	canvas.draw_texture_rect(texture(name), Rect2(pos, r.size * Vector2(sx, sy)), false, tint)


## The undersea backdrop behind the menu screens (Settings, the hand choice):
## bright water with sunlight shafts, a sandy seabed, kelp, fish and bubbles.
static func draw_undersea(canvas: CanvasItem, size: Vector2) -> void:
	var top := Color("#3CCBE8")
	var bottom := Color("#0E4E8C")
	canvas.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
		PackedColorArray([top, top, bottom, bottom]))
	for x in [120.0, 520.0, 900.0]:
		canvas.draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + 70, 0),
			Vector2(x + 330, size.y), Vector2(x + 180, size.y)]), Color(1, 1, 1, 0.07))
	var sand := PackedVector2Array([Vector2(0, size.y)])
	var x := 0.0
	while x <= size.x:
		sand.append(Vector2(x, size.y - 60.0 + sin(x / 160.0 * PI) * 10.0))
		x += 40.0
	sand.append(Vector2(size.x, size.y))
	canvas.draw_colored_polygon(sand, Color("#F4D9A0"))
	canvas.draw_polyline(sand.slice(1, sand.size() - 1), Color("#6A4A2E"), 3.0, true)
	for kelp in [[Vector2(70, size.y + 4), 1.4], [Vector2(size.x - 120, size.y + 4), 1.2]]:
		_draw_scaled(canvas, "kelp", kelp[0], kelp[1])
	for fish in [[Vector2(size.x - 120, 300), 1.6], [Vector2(size.x - 60, 338), 1.4], [Vector2(size.x - 110, 366), 1.2]]:
		_draw_scaled(canvas, "fish", fish[0], fish[1])
	for bubble in [[Vector2(200, 330), 9.0], [Vector2(214, 300), 6.0], [Vector2(202, 274), 4.0],
			[Vector2(size.x - 180, 560), 8.0], [Vector2(size.x - 170, 532), 5.0]]:
		canvas.draw_circle(bubble[0], bubble[1], Color(1, 1, 1, 0.2))
		canvas.draw_arc(bubble[0], bubble[1], 0.0, TAU, 16, Color("#E8FBFF"), 2.0, true)
	_draw_scaled(canvas, "pearl", Vector2(160, size.y - 110), 1.1)


static func _draw_scaled(canvas: CanvasItem, name: String, at: Vector2, scale_by: float) -> void:
	canvas.draw_set_transform(at, 0.0, Vector2.ONE * scale_by)
	draw(canvas, name)
	canvas.draw_set_transform(Vector2.ZERO)
