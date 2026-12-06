extends Node2D
## The fishing net the squid starts tangled in, hanging from the boat. It
## loosens when the squid wriggles, tears when it pushes, and falls open when
## it squirts ink. Drawn over the squid so it reads as tangled inside.

const ROPE := Color("#CDBB92")
const ROPE_DARK := Color("#6E5A36")  # outline and the mesh's shadow
const MESH := Color("#EADBB2")
## The rope reaches up to the boat's crane tip (see Intro.BOAT_AT).
const ROPE_UP := 251.0
const SIZE := Vector2(260, 210)

## 0 tight, 1 loose (after the wriggle).
var looseness := 0.0:
	set(value):
		looseness = value
		queue_redraw()
var torn := false:
	set(value):
		torn = value
		queue_redraw()
var open := false:
	set(value):
		open = value
		queue_redraw()


func _draw() -> void:
	var half := SIZE / 2.0
	# The rope up to the boat's crane, tied to the top of the bag.
	var top := -half.y * 0.7
	draw_line(Vector2(0, top), Vector2(0, -half.y - ROPE_UP), ROPE_DARK, 6.0)
	draw_line(Vector2(0, top), Vector2(0, -half.y - ROPE_UP), ROPE, 3.5)
	if open:
		_draw_open(Vector2(0, top))
		return
	var sag := looseness * 18.0
	var outline := PackedVector2Array()
	for i in 33:
		var t := TAU * i / 32.0
		var p := Vector2(cos(t) * half.x, sin(t) * half.y)
		if p.y < 0.0:
			p.y *= 0.7  # flatter top, rounder bottom like a bag
		else:
			p.y += sag * (p.y / half.y)
		outline.append(p)
	draw_colored_polygon(outline, Color(ROPE_DARK, 0.12))
	# The mesh: a diagonal grid that stretches as the net loosens.
	var gap := 26.0 + looseness * 10.0
	var d := -SIZE.x
	while d < SIZE.x:
		for sign in [1.0, -1.0]:
			var a := Vector2(d - SIZE.y, -half.y) * Vector2(sign, 1)
			var b := Vector2(d + SIZE.y, half.y + sag) * Vector2(sign, 1)
			var clipped := _clip_to_bag(a, b, half, sag)
			if clipped.size() == 2 and not (torn and _in_tear(clipped[0], clipped[1])):
				draw_line(clipped[0] + Vector2(2, 3), clipped[1] + Vector2(2, 3), Color(ROPE_DARK, 0.6), 2.5)
				draw_line(clipped[0], clipped[1], MESH, 2.5)
		d += gap
	draw_polyline(outline, ROPE_DARK, 7.0, true)
	draw_polyline(outline, ROPE, 4.0, true)
	if torn:
		# A ragged hole where the squid pushed through.
		var hole := PackedVector2Array([Vector2(70, -40), Vector2(118, -20), Vector2(128, 30),
			Vector2(96, 60), Vector2(62, 30), Vector2(80, 0)])
		draw_colored_polygon(hole, Color("#2A95CC"))
		for p in hole:
			draw_line(p, p + Vector2(10, 6), ROPE, 2.0)


## Fallen open: the empty net hangs limp from a knot at the end of the rope,
## a diamond mesh gathered at the top and spreading as it hangs, with a gap on
## the right where the squid tore through and a ragged bottom edge.
func _draw_open(knot: Vector2) -> void:
	const COLUMNS := 8
	const ROWS := 6
	const LENGTH := 150.0
	const SPREAD := 64.0
	var lines := []
	# Mesh knots sit where column + row is even; each joins the two below it.
	for k in ROWS:
		for i in COLUMNS + 1:
			if (i + k) % 2 != 0:
				continue
			for di in [-1, 1]:
				var j: int = i + di
				if j < 0 or j > COLUMNS:
					continue
				if k == 3 and mini(i, j) == 5:
					continue  # the tear
				if k == ROWS - 1 and mini(i, j) == 2:
					continue  # a ragged bottom edge
				lines.append([_open_knot(knot, i, k, COLUMNS, ROWS, LENGTH, SPREAD),
					_open_knot(knot, j, k + 1, COLUMNS, ROWS, LENGTH, SPREAD)])
	for line in lines:
		draw_line(line[0] + Vector2(1.5, 2), line[1] + Vector2(1.5, 2), Color(ROPE_DARK, 0.6), 4.0)
	for line in lines:
		draw_line(line[0], line[1], MESH, 2.2)
	# The bag's rim, gathered up into the knot.
	for side in [0, COLUMNS]:
		var edge := PackedVector2Array()
		for k in ROWS + 1:
			edge.append(_open_knot(knot, side, k, COLUMNS, ROWS, LENGTH, SPREAD))
		draw_polyline(edge, ROPE_DARK, 5.0, true)
		draw_polyline(edge, ROPE, 3.0, true)
	draw_circle(knot, 7.0, ROPE_DARK)
	draw_circle(knot, 4.5, ROPE)


## Where mesh knot (column i, row k) of the fallen-open net hangs: every
## column meets at the top knot, then they fan out and hang straighter.
func _open_knot(knot: Vector2, i: int, k: int, columns: int, rows: int, length: float,
		spread: float) -> Vector2:
	var t := k / float(rows)
	var side := i / float(columns) * 2.0 - 1.0
	var fan := pow(t, 0.55)
	return knot + Vector2(side * spread * fan, length * t + (1.0 - absf(side)) * 8.0 * t)


func _in_tear(a: Vector2, b: Vector2) -> bool:
	var mid := (a + b) / 2.0
	return mid.x > 60.0 and mid.y > -50.0 and mid.y < 70.0


## Keeps a mesh line inside the bag's ellipse by sampling along it.
func _clip_to_bag(a: Vector2, b: Vector2, half: Vector2, sag: float) -> PackedVector2Array:
	var first := Vector2.INF
	var last := Vector2.INF
	for i in 41:
		var p := a.lerp(b, i / 40.0)
		var ry := half.y * (0.7 if p.y < 0.0 else 1.0) + (sag if p.y > 0.0 else 0.0)
		if (p.x * p.x) / (half.x * half.x) + (p.y * p.y) / (ry * ry) <= 0.92:
			if first == Vector2.INF:
				first = p
			last = p
	if first == Vector2.INF:
		return PackedVector2Array()
	return PackedVector2Array([first, last])
