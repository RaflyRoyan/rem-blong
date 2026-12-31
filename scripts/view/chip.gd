class_name Chip
extends Control
## A dark pill with a picture and a number.

const HEIGHT := 104.0
const LETTERS := 60

var _picture: String
var _number := Label.new()


func _init(picture: String) -> void:
	_picture = picture
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_number.position = Vector2(HEIGHT + 4.0, 0)
	_number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_number.add_theme_font_size_override("font_size", LETTERS)
	add_child(_number)


func number() -> String:
	return _number.text


func show_number(value: int, sign := "") -> void:
	_number.text = sign + dotted(value)
	var width := get_theme_default_font().get_string_size(_number.text, HORIZONTAL_ALIGNMENT_LEFT, -1, LETTERS).x
	_number.size = Vector2(width, HEIGHT)
	size = Vector2(HEIGHT + width + 44.0, HEIGHT)
	queue_redraw()


## Keeps to the right edge of its parent, however long the number is.
func stay_right(margin: float, top: float) -> void:
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -margin - size.x
	offset_right = -margin
	offset_top = top
	offset_bottom = top + HEIGHT


func stay_centered(top: float) -> void:
	# The size changes as soon as one side moves.
	var box := size
	set_anchors_preset(Control.PRESET_CENTER_TOP)
	offset_left = -box.x / 2.0
	offset_right = box.x / 2.0
	offset_top = top
	offset_bottom = top + HEIGHT
	pivot_offset = box / 2.0


## 1240 becomes 1.240.
static func dotted(value: int) -> String:
	var digits := str(value)
	for at in range(digits.length() - 3, 0, -3):
		digits = digits.insert(at, ".")
	return digits


static func draw_coin(on: CanvasItem, c: Vector2, radius: float) -> void:
	on.draw_circle(c, radius, Color("b06f0c"), true, -1.0, true)
	on.draw_circle(c, radius * 0.86, Color("eba61f"), true, -1.0, true)
	on.draw_circle(c, radius * 0.61, Color("ffd84a"), true, -1.0, true)


func _draw() -> void:
	draw_style_box(Screens.box(Color(Screens.INK, 0.78), roundi(HEIGHT / 2.0), 0), Rect2(Vector2.ZERO, size))
	var c := Vector2.ONE * HEIGHT / 2.0
	if _picture == "coin":
		draw_coin(self, c, 36.0)
	else:
		draw_trophy(self, c)


static func draw_trophy(on: CanvasItem, c: Vector2) -> void:
	var gold := Color("ffd84a")
	for side: float in [-1.0, 1.0]:
		on.draw_arc(c + Vector2(20 * side, -14), 11.0, 0.0, TAU, 20, Color("eba61f"), 6.0, true)
	var cup := PackedVector2Array([c + Vector2(22, -32)])
	for i in 13:
		cup.append(c + Vector2(cos(PI * i / 12.0) * 22.0, -14.0 + sin(PI * i / 12.0) * 24.0))
	cup.append(c + Vector2(-22, -32))
	on.draw_colored_polygon(cup, gold)
	on.draw_rect(Rect2(c + Vector2(-4, 8), Vector2(8, 14)), Color("eba61f"))
	on.draw_rect(Rect2(c + Vector2(-17, 21), Vector2(34, 10)), gold)
