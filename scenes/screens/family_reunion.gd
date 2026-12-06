class_name FamilyReunion
extends Node2D
## The You Win screen's opening: the squid comes home to its family in the
## deep cave. It jets in, turns upright, its mate and four babies come out from
## behind the pearl hoard, the two grown-ups hug and then the babies join the
## hug, and the babies each take a pearl (one tosses its pearl up and catches
## it). With fewer than 5 pearls there aren't enough to go round: the cave
## holds only those pearls and the babies fight over them in a cloud of
## bubbles. Then the family hovers over the pearls while You Win fades in, and
## keeps moving. Laid out for a 1280 px wide screen; You Win centres it.
## Spec: features/story_and_depth.feature

## The family is together and You Win can show (or the player skipped to it).
signal finished

const FamilySquid := preload("res://scenes/screens/family_squid.gd")
## How long the reunion plays before You Win fades in, and how long the fade takes.
const SECONDS := 9.6
const FADE_SECONDS := 0.8
const GROWN_UP := 0.72
const BABY := 0.6
const HEART := Color("#FF7A9A")
const HEART_LINE := Color("#7A2A3E")
const MARK := Color("#FFD27A")
const TOSS_SECONDS := 1.6
const TOSS_HEIGHT := 120.0
## The pearls at the front of the hoard, which the babies hide behind at first.
const FRONT_PEARLS := [[520, 630, 1.1], [560, 620, 1.2], [600, 608, 1.35], [640, 600, 1.5], [680, 608, 1.35],
	[720, 620, 1.2], [760, 630, 1.1], [540, 590, 1.1], [740, 590, 1.1]]

## Each squid's moves: [seconds, position, rotation in degrees, pose]. Between
## two moves it eases from one to the next. A pose sets trail, curl, sweep or
## reach (see SquidArms); anything it leaves out is 0 (reach: none).
const MOVES := {
	"hero": [
		[0.0, Vector2(-320, 300), 0.0, {"trail": 0.85}],
		[1.6, Vector2(400, 300), 0.0, {"trail": 0.85}],
		[2.4, Vector2(400, 300), -90.0, {}],
		[3.2, Vector2(400, 300), -90.0, {}],
		[4.4, Vector2(590, 330), -100.0, {"sweep": -1.6}],
		[7.0, Vector2(590, 330), -100.0, {"sweep": -1.6}],
		[8.0, Vector2(300, 300), -84.0, {}],
		[9.0, Vector2(230, 470), -90.0, {}],
	],
	"mate": [
		[0.0, Vector2(640, 940), -90.0, {}],
		[2.0, Vector2(640, 940), -90.0, {}],
		[3.2, Vector2(880, 300), -90.0, {}],
		[4.4, Vector2(690, 330), -80.0, {"sweep": 1.6}],
		[7.0, Vector2(690, 330), -80.0, {"sweep": 1.6}],
		[8.0, Vector2(980, 300), -96.0, {}],
		[9.0, Vector2(1050, 470), -90.0, {}],
	],
	# The babies pop up, wait at the sides while the grown-ups hug, join the
	# hug (leaning in, arms reaching to the middle), then take their pearls.
	"baby_peach": [
		[0.0, Vector2(575, 535), -90.0, {}],
		[2.2, Vector2(575, 535), -90.0, {}],
		[2.8, Vector2(560, 470), -90.0, {}],
		[3.4, Vector2(390, 560), -70.0, {}],
		[4.6, Vector2(390, 520), -70.0, {}],
		[5.6, Vector2(525, 440), -110.0, {"sweep": -1.4}],
		[7.0, Vector2(525, 440), -110.0, {"sweep": -1.4}],
		[7.4, Vector2(560, 500), -90.0, {}],
		[8.0, Vector2(500, 400), -90.0, {"curl": 1.6}],
		[9.0, Vector2(420, 590), -90.0, {"curl": 1.6}],
	],
	"baby_mint": [
		[0.0, Vector2(705, 540), -90.0, {}],
		[2.2, Vector2(705, 540), -90.0, {}],
		[2.8, Vector2(720, 476), -90.0, {}],
		[3.4, Vector2(890, 560), -110.0, {}],
		[4.6, Vector2(890, 520), -110.0, {}],
		[5.7, Vector2(608, 468), -96.0, {"sweep": -0.9}],
		[7.0, Vector2(608, 468), -96.0, {"sweep": -0.9}],
		[7.4, Vector2(640, 490), -90.0, {}],
		[8.0, Vector2(640, 370), -90.0, {"curl": 1.6}],
		[9.0, Vector2(560, 572), -90.0, {"curl": 1.6}],
	],
	"baby_rose": [
		[0.0, Vector2(600, 800), -90.0, {}],
		[2.4, Vector2(600, 800), -90.0, {}],
		[3.0, Vector2(440, 600), -70.0, {}],
		[3.6, Vector2(420, 230), -100.0, {}],
		[4.6, Vector2(440, 210), -100.0, {}],
		[5.8, Vector2(672, 468), -84.0, {"sweep": 0.9}],
		[7.0, Vector2(672, 468), -84.0, {"sweep": 0.9}],
		[7.4, Vector2(720, 500), -90.0, {}],
		[8.0, Vector2(780, 400), -90.0, {"curl": 1.6}],
		[9.0, Vector2(720, 572), -90.0, {"curl": 1.6}],
	],
	"baby_lilac": [
		[0.0, Vector2(680, 800), -90.0, {}],
		[2.4, Vector2(680, 800), -90.0, {}],
		[3.0, Vector2(840, 600), -110.0, {}],
		[3.6, Vector2(860, 220), -80.0, {}],
		[4.6, Vector2(840, 210), -80.0, {}],
		[5.6, Vector2(755, 440), -70.0, {"sweep": 1.4}],
		[7.0, Vector2(755, 440), -70.0, {"sweep": 1.4}],
		[7.4, Vector2(760, 520), -90.0, {}],
		[8.0, Vector2(880, 520), -90.0, {"reach": 40.0}],
		[9.0, Vector2(860, 590), -90.0, {"reach": 40.0}],
	],
}
## Colours for each squid's arms: [arm, outline].
const ARMS := {
	"hero": [Color("#FFC9D6"), Color("#5A2A4A")],
	"mate": [Color("#E3D2FF"), Color("#3E2A5A")],
	"baby_peach": [Color("#FFD1B3"), Color("#6A3A2A")],
	"baby_mint": [Color("#BDEBD6"), Color("#2A5A4A")],
	"baby_rose": [Color("#FFD9E2"), Color("#5A2A4A")],
	"baby_lilac": [Color("#EADCFF"), Color("#3E2A5A")],
}
## When the babies take their pearls, and the lilac baby starts tossing its own.
const TAKE_PEARLS := 7.5
const TOSS_FROM := 8.0
## While the family hugs, hearts keep floating up, more once the babies join.
const HEARTS := [4.2, 7.0]
const BABIES_JOIN := 5.6
## When the babies pop up and spot the squid: "!" over the first two.
const SPOTTED := [2.4, 3.3]
const BABIES := ["baby_peach", "baby_mint", "baby_rose", "baby_lilac"]
## Fewer pearls than this and the babies fight over them.
const FIGHT_BELOW := 5
## Where they fight, and from when (as they leave the hug for the pearls).
const FIGHT_AT := Vector2(640, 600)
const FIGHT_FROM := 7.4
## Where the few pearls lie before the fight.
const PILE := [Vector2(620, 615), Vector2(660, 615), Vector2(640, 594), Vector2(598, 620)]
const CLOUD := Color("#E8FBFF")
const CLOUD_LINE := Color("#2B6CB0")

## Seconds since the reunion started.
var time := 0.0
var squids := {}
## How many pearls the squid collected in all (see set_pearls).
var pearls := 100
var _moves := MOVES
var _finished := false

@onready var _hoard_front := Node2D.new()
@onready var _effects := Node2D.new()


func _ready() -> void:
	# Babies first, so the front of the hoard hides them, then the grown-ups.
	for name in BABIES:
		_add_squid(name, BABY, true)
	add_child(_hoard_front)
	_hoard_front.draw.connect(_draw_hoard_front)
	_add_squid("hero", GROWN_UP, false)
	_add_squid("mate", GROWN_UP, false)
	add_child(_effects)
	_effects.z_index = 2  # over the babies, so the scuffle's cloud hides them
	_effects.draw.connect(_draw_effects)
	_pose_all()


## How many pearls the squid collected in all. With fewer than FIGHT_BELOW
## the babies fight over them, and they come up from below instead of
## hiding behind a hoard (there isn't one).
func set_pearls(count: int) -> void:
	pearls = count
	_moves = MOVES.duplicate(true)
	if is_fight():
		for name in ["baby_peach", "baby_mint"]:
			for i in 2:
				_moves[name][i][1] = Vector2(_moves[name][i][1].x, 800)
	_pose_all()


func is_fight() -> bool:
	return pearls < FIGHT_BELOW


## How many pearls are in the cave when the babies fight: only those collected.
func pile_count() -> int:
	return mini(pearls, PILE.size())


## Where the pearls are while the babies fight: popping in and out of the scuffle.
func fight_pearls() -> Array[Vector2]:
	var found: Array[Vector2] = []
	var count := pile_count()
	for i in count:
		var hop := fposmod(time * 1.6 + i * 0.37, 1.0)
		var x := FIGHT_AT.x + (i - (count - 1) / 2.0) * 46.0 + sin(time * 5.0 + i * 2.0) * 30.0
		found.append(Vector2(x, FIGHT_AT.y + 20.0 - 4.0 * hop * (1.0 - hop) * 110.0))
	return found


## True once the babies are fighting.
func is_fighting() -> bool:
	return is_fight() and time >= FIGHT_FROM - 0.2


func _add_squid(name: String, size: float, baby: bool) -> void:
	var squid := FamilySquid.new()
	squid.name = name
	squid.body = "squid_body" if name == "hero" else name if baby else "mate_body"
	squid.baby = baby
	squid.arm_color = ARMS[name][0]
	squid.line_color = ARMS[name][1]
	squid.scale = Vector2.ONE * size
	add_child(squid)
	squids[name] = squid


func advance(delta: float) -> void:
	time += delta
	for squid in squids.values():
		squid.advance(delta)
	_pose_all()
	if not _finished and time >= SECONDS:
		_finished = true
		finished.emit()


## Jumps to the end: the family together over the hoard, You Win showing.
func skip() -> void:
	if time < SECONDS:
		advance(SECONDS - time)


func is_finished() -> bool:
	return _finished


## How far You Win has faded in: 0 until the end of the reunion, then 1.
func you_win_alpha() -> float:
	return clampf((time - (SECONDS - FADE_SECONDS)) / FADE_SECONDS, 0.0, 1.0)


func _pose_all() -> void:
	for name in squids:
		var squid: Node2D = squids[name]
		var move := _sample(_moves[name], time)
		var bob := sin(time * 1.8 + name.length()) * 5.0 if time > 2.4 else 0.0
		squid.position = move.position + Vector2(0, bob)
		squid.rotation = deg_to_rad(move.rotation)
		squid.trail = move.trail
		squid.curl = move.curl
		squid.sweep = move.sweep
		squid.reach = deg_to_rad(move.reach) if not is_nan(move.reach) else NAN
	for name in BABIES:
		var baby: Node2D = squids[name]
		# In the hug the babies snuggle in front of the grown-ups.
		baby.z_index = 1 if time >= BABIES_JOIN - 0.6 and time < TAKE_PEARLS else 0
		baby.speed = 1.0
		if is_fight():
			baby.holding = false
			_fight(baby, BABIES.find(name))
		else:
			baby.holding = time >= TAKE_PEARLS
			if name == "baby_lilac" and time >= TOSS_FROM:
				_toss(baby)
			else:
				baby.pearl_in_arms = true
	_hoard_front.visible = time < 3.4 and not is_fight()
	queue_redraw()
	_hoard_front.queue_redraw()
	_effects.queue_redraw()


## A baby in the scuffle: tumbling round and round the pearls, twisting,
## its arms flailing three times as fast.
func _fight(baby: Node2D, i: int) -> void:
	var k := smoothstep(FIGHT_FROM - 0.4, FIGHT_FROM, time)
	if k <= 0.0:
		return
	var a := time * 3.2 + i * TAU / BABIES.size()
	var jostle := Vector2(sin(time * 11.0 + i), cos(time * 13.0 + i)) * 6.0
	var spot := FIGHT_AT + Vector2(cos(a) * 80.0, sin(a) * 24.0 - 10.0) + jostle
	baby.position = baby.position.lerp(spot, k)
	baby.rotation = lerp_angle(baby.rotation, deg_to_rad(-90.0 + sin(time * 6.0 + i * 1.3) * 40.0), k)
	baby.curl = sin(time * 5.0 + i) * 1.2 * k
	baby.sweep = cos(time * 4.0 + i) * 1.5 * k
	baby.speed = lerpf(1.0, 3.5, k)
	baby.z_index = 1


## The lilac baby tosses its pearl up and catches it in its tentacles, over
## and over: the pearl rises from between the clubs and falls back.
func _toss(baby: Node2D) -> void:
	var limbs: Array = baby.arms()
	var clubs: Vector2 = (limbs[0][limbs[0].size() - 1] + limbs[9][limbs[9].size() - 1]) / 2.0
	var f := fposmod(time - TOSS_FROM, TOSS_SECONDS) / TOSS_SECONDS
	var up := Vector2.UP.rotated(-baby.rotation) / baby.scale.x
	baby.pearl_in_arms = false
	baby.pearl_at = clubs + up * TOSS_HEIGHT * 4.0 * f * (1.0 - f)


## Eases through a squid's moves to where it is at `at` seconds.
func _sample(moves: Array, at: float) -> Dictionary:
	var before: Array = moves[0]
	var after: Array = moves[moves.size() - 1]
	for i in moves.size() - 1:
		if at >= moves[i][0] and at <= moves[i + 1][0]:
			before = moves[i]
			after = moves[i + 1]
			break
	if at >= after[0]:
		before = after
	var span: float = after[0] - before[0]
	var t := smoothstep(0.0, 1.0, (at - before[0]) / span) if span > 0.0 else 1.0
	var a: Dictionary = before[3]
	var b: Dictionary = after[3]
	var reach := NAN
	if b.has("reach") or a.has("reach"):
		reach = lerpf(a.get("reach", b.get("reach")), b.get("reach", a.get("reach")), t)
	return {
		"position": (before[1] as Vector2).lerp(after[1], t),
		"rotation": lerpf(before[2], after[2], t),
		"trail": lerpf(a.get("trail", 0.0), b.get("trail", 0.0), t),
		"curl": lerpf(a.get("curl", 0.0), b.get("curl", 0.0), t),
		"sweep": lerpf(a.get("sweep", 0.0), b.get("sweep", 0.0), t),
		"reach": reach,
	}


## The few pearls on the cave floor before the babies fight over them.
func _draw() -> void:
	if not is_fight() or is_fighting():
		return
	for i in pile_count():
		draw_set_transform(PILE[i], 0.0, Vector2.ONE * 1.2)
		Art.draw(self, "pearl")
	draw_set_transform(Vector2.ZERO)


func _draw_hoard_front() -> void:
	for pearl in FRONT_PEARLS:
		_hoard_front.draw_set_transform(Vector2(pearl[0], pearl[1]), 0.0, Vector2.ONE * pearl[2])
		Art.draw(_hoard_front, "pearl")
	_hoard_front.draw_set_transform(Vector2.ZERO)


## Hearts floating up while the grown-ups hug, "!" as the babies spot the
## squid, and speed streaks while it jets in.
func _draw_effects() -> void:
	var font := ThemeDB.fallback_font
	var theme := ThemeDB.get_project_theme()
	if theme and theme.default_font:
		font = theme.default_font
	if time >= SPOTTED[0] and time <= SPOTTED[1]:
		for name in ["baby_peach", "baby_mint"]:
			var at: Vector2 = squids[name].position + Vector2(-10, -120)
			_effects.draw_string_outline(font, at, "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, 8, Color("#3A2410"))
			_effects.draw_string(font, at, "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 44, MARK)
	# A new heart every so often while they hug, twice as often once the
	# babies join; each rises and fades over 1.6 s.
	var born: float = HEARTS[0]
	var count := 0
	while born < HEARTS[1]:
		var age := time - born
		if age >= 0.0 and age <= 1.6:
			var fade := clampf(1.0 - age / 1.6, 0.0, 1.0)
			var at := Vector2(640 + ((count % 3) - 1) * 50 + sin(age * 3.0 + count) * 10.0, 250 - age * 70.0)
			_draw_heart(at, 1.4 - (count % 3) * 0.3, fade)
		born += 0.25 if born >= BABIES_JOIN else 0.5
		count += 1
	if is_fighting():
		_draw_fight(font)
	if time < 1.6:
		var hero: Node2D = squids["hero"]
		for i in 2:
			var y := hero.position.y - 8.0 + i * 22.0
			_effects.draw_line(Vector2(hero.position.x - 330, y), Vector2(hero.position.x - 270, y),
				Color("#BFF6FF", 0.7), 3.0)


## The scuffle: a cloud of bubbles puffing over the babies, the pearls
## popping in and out of it, and stars and "#@!" flying round.
func _draw_fight(font: Font) -> void:
	for j in 7:
		var a := j * TAU / 7.0 + time * 2.0
		var at := FIGHT_AT + Vector2(cos(a) * 55.0, sin(a) * 22.0 - 10.0)
		var r := 40.0 + sin(time * 9.0 + j * 1.7) * 8.0
		_effects.draw_circle(at, r, Color(CLOUD, 0.82))
		_effects.draw_arc(at, r, 0.0, TAU, 24, Color(CLOUD_LINE, 0.5), 3.0, true)
	for at in fight_pearls():
		_effects.draw_set_transform(at, 0.0, Vector2.ONE * 1.1)
		Art.draw(_effects, "pearl")
	for k in 3:
		var at := FIGHT_AT + Vector2(cos(time * 4.0 + k * 2.1) * 110.0, -80.0 + sin(time * 5.0 + k) * 16.0)
		_effects.draw_set_transform(at, time * 3.0 + k, Vector2.ONE * 1.6)
		Art.draw(_effects, "sparkle")
	_effects.draw_set_transform(Vector2.ZERO)
	var words := ["#@!", "!", "%&!"]
	var shown := int(time * 2.5) % words.size()
	var spot := FIGHT_AT + Vector2(sin(time * 2.5) * 90.0, -110.0)
	_effects.draw_string_outline(font, spot, words[shown], HORIZONTAL_ALIGNMENT_LEFT, -1, 30, 7, Color("#3A2410"))
	_effects.draw_string(font, spot, words[shown], HORIZONTAL_ALIGNMENT_LEFT, -1, 30, MARK)


func _draw_heart(at: Vector2, size: float, alpha: float) -> void:
	var points := PackedVector2Array()
	for i in 33:
		var t := TAU * i / 32.0
		# The classic heart curve, upside down for screen coordinates.
		points.append(at + Vector2(16.0 * pow(sin(t), 3),
			-(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))) * size)
	_effects.draw_colored_polygon(points, Color(HEART, alpha))
	points.append(points[0])
	_effects.draw_polyline(points, Color(HEART_LINE, alpha), 2.5, true)
