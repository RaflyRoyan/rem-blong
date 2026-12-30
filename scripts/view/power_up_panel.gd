class_name PowerUpPanel
extends Control
## The working items with the time they have left.

const NAMES := {"helm": "Helm", "magnet": "Magnet", "gorengan": "Gorengan", "jamu": "Jamu kuat", Flight.KIND: "Layangan"}
const COLORS := {"helm": Color("e2463a"), "magnet": Color("e2463a"), "gorengan": Color("eba13a"), "jamu": Color("8fd14a"), Flight.KIND: Color("ffc83a")}
const INK := Color("20242c")
const ICON := 92.0
const ROW := 116.0
const BAR := 170.0
## It blinks when less than this many seconds are left.
const BLINK := 1.5

var _powers: PowerUps
var _flight: Flight


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func sync(powers: PowerUps, flight: Flight) -> void:
	_powers = powers
	_flight = flight
	queue_redraw()


## Whether an item is drawn right now, for blinking.
static func is_lit(seconds: float) -> bool:
	return seconds > BLINK or fmod(seconds, 0.3) > 0.12


func _draw() -> void:
	if _powers == null:
		return
	var y := 0.0
	if _flight.is_on():
		if is_lit(_flight.seconds_left()):
			_row(Flight.KIND, y, _flight.left())
		y += ROW
	for kind: String in PowerUps.KINDS:
		if not _powers.is_active(kind):
			continue
		if is_lit(_powers.seconds_left(kind)):
			_row(kind, y, _powers.left(kind) if PowerUps.TIMES.has(kind) else 0.0)
		y += ROW


## Left goes from 1 to 0. Without it there is no bar.
func _row(kind: String, y: float, left: float) -> void:
	draw_circle(Vector2(ICON / 2.0, y + ICON / 2.0), ICON / 2.0, Color(INK, 0.6))
	draw_icon(self, kind, Vector2(ICON / 2.0, y + ICON / 2.0))
	var font := get_theme_default_font()
	var at := Vector2(ICON + 14.0, y + 44.0)
	var text: String = NAMES[kind]
	if kind == "helm" and _powers.helmets() > 1:
		text += " x%d" % _powers.helmets()
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, 14, INK)
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color.WHITE)
	if left > 0.0:
		draw_rect(Rect2(ICON + 14.0, y + 60.0, BAR, 20.0), Color(INK, 0.75))
		draw_rect(Rect2(ICON + 18.0, y + 64.0, (BAR - 8.0) * left, 12.0), COLORS[kind])


## The picture of an item, drawn on any control.
static func draw_icon(on: CanvasItem, kind: String, c: Vector2) -> void:
	match kind:
		Flight.KIND:
			for part: Array in [[Vector2(-26, -8), "d8332c"], [Vector2(26, -8), "ffc83a"]]:
				on.draw_colored_polygon([c + Vector2(0, -34), c + part[0], c + Vector2(0, 26)], Color(part[1]))
			on.draw_line(c + Vector2(0, 26), c + Vector2(10, 38), Color.WHITE, 5.0)
		"helm":
			var dome := PackedVector2Array()
			for i in 17:
				dome.append(c + Vector2(-cos(PI * i / 16.0) * 28.0, 10.0 - sin(PI * i / 16.0) * 32.0))
			on.draw_colored_polygon(dome, COLORS.helm)
			on.draw_line(c + Vector2(-8, 13), c + Vector2(38, 13), Color.WHITE, 9.0)
		"magnet":
			on.draw_arc(c + Vector2(0, -4), 21.0, PI, TAU, 20, COLORS.magnet, 14.0)
			for side: float in [-21.0, 21.0]:
				on.draw_line(c + Vector2(side, -5), c + Vector2(side, 14), COLORS.magnet, 14.0)
				on.draw_line(c + Vector2(side, 14), c + Vector2(side, 26), Color.WHITE, 14.0)
		"gorengan":
			for spot: Vector2 in [Vector2(-13, 8), Vector2(13, 8), Vector2(0, -12)]:
				on.draw_circle(c + spot, 17.0, Color("a8641c"))
				on.draw_circle(c + spot + Vector2(-2, -3), 13.0, COLORS.gorengan)
		"jamu":
			on.draw_rect(Rect2(c + Vector2(-7, -34), Vector2(14, 20)), Color("fff6e4"))
			on.draw_rect(Rect2(c + Vector2(-17, -16), Vector2(34, 46)), COLORS.jamu)
			on.draw_rect(Rect2(c + Vector2(-17, -4), Vector2(34, 18)), Color("fff6e4"))
