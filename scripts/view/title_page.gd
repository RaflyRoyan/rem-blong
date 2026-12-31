class_name TitlePage
extends Control
## The first screen: the logo, two numbers and three round buttons. Apart
## from the logo everything is said with pictures.

const DROP_TIME := 0.5
const EDGE := 48.0

var savings: Chip
var record: Chip
var play: IconButton
var shop: IconButton
var sound: IconButton

var _logo: Logo


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	_logo = Logo.new()
	_logo.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	add_child(_logo)
	savings = Chip.new("coin")
	record = Chip.new("trophy")
	for chip: Chip in [savings, record]:
		add_child(chip)
	play = IconButton.new("play", "Main", 300.0, Screens.YELLOW)
	shop = IconButton.new("shop", "Warung", 200.0, Screens.CREAM)
	sound = IconButton.new("sound", "", 200.0, Screens.CREAM)
	for place: Array in [[play, "Play", 0.0], [shop, "Shop", -330.0], [sound, "Sound", 330.0]]:
		var button: IconButton = place[0]
		var box := button.size
		button.name = place[1]
		button.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		button.offset_left = place[2] - box.x / 2.0
		button.offset_right = place[2] + box.x / 2.0
		# All three share one middle line.
		button.offset_top = -250.0 - box.y / 2.0
		button.offset_bottom = -250.0 + box.y / 2.0
		button.pivot_offset = box / 2.0
		add_child(button)


func sync(save: SaveStore) -> void:
	savings.show_number(save.coins)
	savings.position = Vector2(EDGE, EDGE)
	record.show_number(save.best_distance)
	record.visible = save.best_distance > 0
	record.stay_right(EDGE, EDGE)
	sound.show_icon("sound" if save.sound_on else "muted", "Suara nyala" if save.sound_on else "Suara mati")


## Draws the moment this many seconds after the title appeared.
func animate(time: float) -> void:
	var way := clampf(time / DROP_TIME, 0.0, 1.0) - 1.0
	# Falls past its place and comes back.
	var landed := 1.0 + 2.7 * way * way * way + 1.7 * way * way
	_logo.position.y = lerpf(-700.0, 0.0, landed)
	_logo.turn(time)
	play.scale = Vector2.ONE * (1.0 + 0.04 * sin(time * 4.0))


## The name rolling downhill, with a turning bicycle wheel for the O.
class Logo extends Control:
	const TILT := 0.07
	const DEPTH := Vector2(0, 16)
	const TYRE := 82.0

	var _wheel := Wheel.new()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		rotation = TILT
		add_child(_wheel)

	func turn(time: float) -> void:
		_wheel.rotation = time * 3.0

	func _draw() -> void:
		var letters: Array = []
		_word("REM", 210, 350.0, 130.0, Screens.CREAM, letters)
		_word("BLONG", 290, 560.0, 0.0, Screens.YELLOW, letters)
		# Every outline goes under every letter.
		for pass_index in 3:
			for letter: Dictionary in letters:
				var at: Vector2 = letter.at
				if letter.text == "O":
					_wheel.position = at + Vector2(letter.width / 2.0, -letter.size * 0.36)
					if pass_index == 0:
						draw_circle(_wheel.position + DEPTH, TYRE + 24.0, Screens.INK, true, -1.0, true)
						draw_circle(_wheel.position, TYRE + 24.0, Screens.INK, true, -1.0, true)
				elif pass_index == 0:
					for shift: Vector2 in [DEPTH, Vector2.ZERO]:
						draw_string_outline(letter.font, at + shift, letter.text, HORIZONTAL_ALIGNMENT_LEFT, -1, letter.size, 48, Screens.INK)
				elif pass_index == 1:
					draw_string(letter.font, at + DEPTH * 0.5, letter.text, HORIZONTAL_ALIGNMENT_LEFT, -1, letter.size, letter.color.darkened(0.28))
				else:
					draw_string(letter.font, at, letter.text, HORIZONTAL_ALIGNMENT_LEFT, -1, letter.size, letter.color)
		# Rushing past: three lines behind the short word.
		for line: Array in [[-40.0, 250.0], [-85.0, 190.0], [-130.0, 270.0]]:
			var y: float = 335.0 + line[0]
			for stroke: Array in [[26.0, Screens.INK], [12.0, Screens.CREAM]]:
				draw_line(Vector2(-100, y), Vector2(-100 - line[1], y), stroke[1], stroke[0], true)
				for x: float in [-100.0, -100.0 - line[1]]:
					draw_circle(Vector2(x, y), stroke[0] / 2.0, stroke[1], true, -1.0, true)

	func _word(text: String, letter_size: int, base: float, middle: float, color: Color, into: Array) -> void:
		var font := get_theme_default_font()
		var widths: Array = []
		var total := 0.0
		for letter in text:
			var width := TYRE * 2.0 + 26.0 if letter == "O" else font.get_string_size(letter, HORIZONTAL_ALIGNMENT_LEFT, -1, letter_size).x
			widths.append(width)
			total += width
		var x := middle - total / 2.0
		for i in text.length():
			into.append({"text": text[i], "at": Vector2(x, base), "width": widths[i], "size": letter_size, "color": color, "font": font})
			x += widths[i]


class Wheel extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		for i in 8:
			draw_line(Vector2.ZERO, Vector2.from_angle(TAU * i / 8.0) * Logo.TYRE * 0.75, Screens.CREAM, 6.0, true)
		draw_arc(Vector2.ZERO, Logo.TYRE - 15.0, 0.0, TAU, 48, Screens.YELLOW, 34.0, true)
		draw_circle(Vector2.ZERO, 17.0, Screens.YELLOW, true, -1.0, true)
