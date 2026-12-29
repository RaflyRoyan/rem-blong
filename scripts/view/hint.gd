class_name Hint
extends Control
## A moving picture of the gesture to make, with its name.

const G := GestureReader.Gesture
const WORDS := {
	G.RIGHT: "Geser ke samping", G.UP: "Geser ke atas", G.DOWN: "Geser ke bawah",
	G.DOUBLE_TAP: "Ketuk dua kali: rem sandal",
}
const YELLOW := Color("ffd23c")
const INK := Color("20242c")
const LOOP := 1.0

var _gesture := G.NONE
var _time := 0.0
var _words: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	_words = Label.new()
	_words.set_anchors_and_offsets_preset(PRESET_HCENTER_WIDE)
	_words.offset_top = -520
	_words.offset_bottom = -400
	_words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_words.add_theme_font_size_override("font_size", 78)
	_words.add_theme_color_override("font_outline_color", INK)
	_words.add_theme_constant_override("outline_size", 26)
	add_child(_words)
	visible = false


func show_gesture(gesture: GestureReader.Gesture) -> void:
	if gesture == _gesture:
		return
	_gesture = gesture
	_time = 0.0
	visible = gesture != G.NONE
	_words.text = WORDS.get(gesture, "")


func _process(delta: float) -> void:
	if visible:
		_time = fmod(_time + delta, LOOP)
		queue_redraw()


func _draw() -> void:
	var middle := size / 2.0 + Vector2(0, -250)
	var progress := _time / LOOP
	match _gesture:
		G.RIGHT:
			_arrow(middle + Vector2(110 + 60 * progress, 0), Vector2.RIGHT)
			_arrow(middle - Vector2(110 + 60 * progress, 0), Vector2.LEFT)
		G.UP:
			_arrow(middle + Vector2(0, 40 - 80 * progress), Vector2.UP)
		G.DOWN:
			_arrow(middle + Vector2(0, -40 + 80 * progress), Vector2.DOWN)
		G.DOUBLE_TAP:
			# Two quick taps, then a rest.
			for start: float in [0.0, 0.25]:
				var since := progress - start
				if since >= 0.0 and since < 0.4:
					draw_arc(middle, 50 + 200 * since, 0, TAU, 48, Color(YELLOW, 1.0 - since / 0.4), 16, true)
			var is_down := fmod(progress, 0.25) < 0.12 and progress < 0.5
			draw_circle(middle, 56 if is_down else 66, INK, true, -1, true)
			draw_circle(middle, 44 if is_down else 54, YELLOW, true, -1, true)


func _arrow(at: Vector2, direction: Vector2) -> void:
	var side := direction.orthogonal()
	var outline := func(grow: float) -> PackedVector2Array:
		return PackedVector2Array([
			at + direction * (85 + grow * 1.6), at + side * (75 + grow * 1.6) - direction * grow,
			at + side * (30 + grow) - direction * grow, at + side * (30 + grow) - direction * (75 + grow),
			at - side * (30 + grow) - direction * (75 + grow), at - side * (30 + grow) - direction * grow,
			at - side * (75 + grow * 1.6) - direction * grow,
		])
	draw_colored_polygon(outline.call(12.0), INK)
	draw_colored_polygon(outline.call(0.0), YELLOW)
