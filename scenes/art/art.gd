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
