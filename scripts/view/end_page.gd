class_name EndPage
extends Control
## The result of a run, in the style of the title: a big number, three
## small ones and three round buttons.

const COUNT_TIME := 0.8
const EDGE := TitlePage.EDGE
const EARNED_TOP := 412.0

var savings: Chip
var record: Chip
var earned: Chip
var again: IconButton
var shop: IconButton
var home: IconButton
var is_record := false

var _meters := 0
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
	again = IconButton.new("again", "Kabur lagi", 300.0, Screens.YELLOW)
	again.focus_mode = Control.FOCUS_ALL
	shop = IconButton.new("shop", "Warung", 200.0, Screens.CREAM)
	home = IconButton.new("home", "Ke judul", 200.0, Screens.CREAM)
	IconButton.line_up(self, [[shop, "Shop"], [again, "Again"], [home, "Home"]])


func sync(meters: int, coins: int, save: SaveStore, new_record: bool) -> void:
	_meters = meters
	is_record = new_record
	savings.show_number(save.coins)
	savings.position = Vector2(EDGE, EDGE)
	record.show_number(save.best_distance)
	record.stay_right(EDGE, EDGE)
	earned.show_number(coins, "+")
	earned.stay_centered(EARNED_TOP)


## The distance, counting up from 0 when the screen appears.
func shown_at(time: float) -> String:
	var way := 1.0 - clampf(time / COUNT_TIME, 0.0, 1.0)
	return Chip.dotted(roundi(_meters * (1.0 - way * way * way))) + " m"


func animate(time: float) -> void:
	_headline.show_text(shown_at(time), is_record, time)
	# The coins pop up once the distance has been counted.
	var way := clampf((time - COUNT_TIME) / 0.25, 0.0, 1.0)
	earned.scale = Vector2.ONE * way * (1.0 + 0.6 * (1.0 - way))
	again.beat(time)


## The distance, tilted like the logo. A record gets a trophy and rays.
class Headline extends Control:
	const LETTERS := 220
	const BASE := 362.0
	const ROOM := 860.0
	const TROPHY := 1.95
	const RAYS := 430.0
	const TROPHY_ROOM := 200.0

	var _text := ""
	var _is_record := false
	var _time := 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		rotation = TitlePage.Logo.TILT

	func show_text(text: String, new_record: bool, time: float) -> void:
		if text == _text and new_record == _is_record and not new_record:
			return
		_text = text
		_is_record = new_record
		_time = time
		queue_redraw()

	func _draw() -> void:
		var font := get_theme_default_font()
		var beside := TROPHY_ROOM if _is_record else 0.0
		var full := font.get_string_size(_text, HORIZONTAL_ALIGNMENT_LEFT, -1, LETTERS).x
		var letters := mini(LETTERS, int(LETTERS * (ROOM - beside) / full))
		var width := full * letters / LETTERS
		var at := Vector2((beside - width) / 2.0, BASE)
		var middle := BASE - letters * 0.36
		if _is_record:
			_draw_rays(Vector2(0, middle))
		for shift: Vector2 in [TitlePage.Logo.DEPTH, Vector2.ZERO]:
			draw_string_outline(font, at + shift, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, letters, 48, Screens.INK)
		draw_string(font, at + TitlePage.Logo.DEPTH * 0.5, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, letters, Screens.YELLOW.darkened(0.28))
		draw_string(font, at, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, letters, Screens.YELLOW)
		if _is_record:
			var c := Vector2(at.x - TROPHY_ROOM / 2.0 - 10.0, middle)
			draw_circle(c + Vector2(0, 10), 98.0, Screens.INK, true, -1.0, true)
			draw_circle(c, 98.0, Screens.INK, true, -1.0, true)
			draw_circle(c, 86.0, ShopPage.RED, true, -1.0, true)
			draw_set_transform(c, 0.08 * sin(_time * 5.0), Vector2.ONE * TROPHY)
			Chip.draw_trophy(self, Vector2.ZERO)
			draw_set_transform(Vector2.ZERO)

	func _draw_rays(c: Vector2) -> void:
		for i in 14:
			var angle := TAU * i / 14.0 + _time * 0.25
			draw_polygon(PackedVector2Array([c, c + Vector2.from_angle(angle - 0.11) * RAYS, c + Vector2.from_angle(angle + 0.11) * RAYS]),
					PackedColorArray([Color(1.0, 0.85, 0.3, 0.75), Color(1.0, 0.85, 0.3, 0.0), Color(1.0, 0.85, 0.3, 0.0)]))
