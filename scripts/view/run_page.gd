class_name RunPage
extends Control
## What the pause and the result have in common, in the style of the
## title: the distance in big letters and three pills with numbers.

const EDGE := TitlePage.EDGE
const EARNED_TOP := 412.0

var savings: Chip
var record: Chip
var earned: Chip

var _headline: Headline


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_headline = Headline.new()
	_headline.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	add_child(_headline)
	savings = Chip.new("coin")
	record = Chip.new("trophy")
	earned = Chip.new("coin")
	for chip: Chip in [savings, record, earned]:
		add_child(chip)


func show_numbers(coins: int, save: SaveStore) -> void:
	savings.show_number(save.coins)
	savings.position = Vector2(EDGE, EDGE)
	record.show_number(save.best_distance)
	record.stay_right(EDGE, EDGE)
	earned.show_number(coins, "+")
	earned.stay_centered(EARNED_TOP)


## The distance, tilted like the logo, with a badge in front of it. A
## trophy also gets rays.
class Headline extends Control:
	const LETTERS := 220
	const BASE := 362.0
	const ROOM := 860.0
	const TROPHY := 1.95
	const RAYS := 430.0
	const BADGE_ROOM := 200.0

	var _text := ""
	var _badge := ""
	var _time := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		rotation = TitlePage.Logo.TILT

	func show_text(text: String, badge := "", time := 0.0) -> void:
		if text == _text and badge == _badge and badge != "trophy":
			return
		_text = text
		_badge = badge
		_time = time
		queue_redraw()

	func _draw() -> void:
		var font := get_theme_default_font()
		var beside := BADGE_ROOM if _badge != "" else 0.0
		var full := font.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1, LETTERS).x
		var letters := mini(LETTERS, int(LETTERS * (ROOM - beside) / full))
		var width := full * letters / LETTERS
		var at := Vector2((beside - width) / 2.0, BASE)
		var middle := BASE - letters * 0.36
		if _badge == "trophy":
			_draw_rays(Vector2(0, middle))
		for shift: Vector2 in [TitlePage.Logo.DEPTH, Vector2.ZERO]:
			draw_string_outline(font, at + shift, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, letters, 48, Screens.INK)
		draw_string(font, at + TitlePage.Logo.DEPTH * 0.5, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, letters, Screens.YELLOW.darkened(0.28))
		draw_string(font, at, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, letters, Screens.YELLOW)
		if _badge != "":
			var c := Vector2(at.x - BADGE_ROOM / 2.0 - 10.0, middle)
			draw_circle(c + Vector2(0, 10), 98.0, Screens.INK, true, -1.0, true)
			draw_circle(c, 98.0, Screens.INK, true, -1.0, true)
			draw_circle(c, 86.0, ShopPage.RED, true, -1.0, true)
			if _badge == "pause":
				for x: float in [-24.0, 24.0]:
					draw_style_box(Screens.box(Color.WHITE, 8, 0), Rect2(c + Vector2(x - 14.0, -40), Vector2(28, 80)))
				return
			draw_set_transform(c, 0.08 * sin(_time * 5.0), Vector2.ONE * TROPHY)
			Chip.draw_trophy(self, Vector2.ZERO)
			draw_set_transform(Vector2.ZERO)

	func _draw_rays(c: Vector2) -> void:
		for i in 14:
			var angle := TAU * i / 14.0 + _time * 0.25
			draw_polygon(PackedVector2Array([c, c + Vector2.from_angle(angle - 0.11) * RAYS, c + Vector2.from_angle(angle + 0.11) * RAYS]),
					PackedColorArray([Color(1.0, 0.85, 0.3, 0.75), Color(1.0, 0.85, 0.3, 0.0), Color(1.0, 0.85, 0.3, 0.0)]))
