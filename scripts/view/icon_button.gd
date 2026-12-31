class_name IconButton
extends Button
## A round button with a picture instead of words.

const SHADOW := 1.0 / 14.0

var _icon: Icon


func _init(picture: String, spoken: String, width: float, color: Color) -> void:
	focus_mode = Control.FOCUS_NONE
	size = Vector2(width, width * (1.0 + SHADOW))
	var edge := roundi(width * 0.04)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style := Screens.box(color.darkened(0.18) if state == "pressed" else color, roundi(width), edge)
		style.border_width_bottom = edge + roundi(width * SHADOW)
		add_theme_stylebox_override(state, StyleBoxEmpty.new() if state == "focus" else style)
	_icon = Icon.new()
	_icon.unit = width / 100.0
	_icon.position = Vector2.ONE * width / 2.0
	add_child(_icon)
	button_down.connect(func() -> void: _icon.position.y = width * (0.5 + SHADOW * 0.6))
	button_up.connect(func() -> void: _icon.position.y = width * 0.5)
	show_icon(picture, spoken)


## Sets three buttons out along the bottom, as [button, name].
static func line_up(page: Control, buttons: Array) -> void:
	for i in buttons.size():
		var made: IconButton = buttons[i][0]
		var box := made.size
		var x := (i - 1) * 330.0
		made.name = buttons[i][1]
		made.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
		made.offset_left = x - box.x / 2.0
		made.offset_right = x + box.x / 2.0
		# All of them share one middle line.
		made.offset_top = -250.0 - box.y / 2.0
		made.offset_bottom = -250.0 + box.y / 2.0
		made.pivot_offset = box / 2.0
		page.add_child(made)


## Swells and shrinks a little, to be noticed.
func beat(time: float) -> void:
	scale = Vector2.ONE * (1.0 + 0.04 * sin(time * 4.0))


## Spoken is what a screen reader says.
func show_icon(picture: String, spoken: String) -> void:
	accessibility_name = spoken
	_icon.picture = picture
	_icon.queue_redraw()


func show_sound(is_on: bool) -> void:
	show_icon("sound" if is_on else "muted", "Suara nyala" if is_on else "Suara mati")


func icon_name() -> String:
	return _icon.picture


## A picture around its own origin, for a button that is 100 units wide.
class Icon extends Control:
	const RED := Color("e2463a")

	var picture := ""
	var unit := 1.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * unit)
		match picture:
			"play":
				var corners := PackedVector2Array([Vector2(-11, -19), Vector2(21, 0), Vector2(-11, 19)])
				draw_colored_polygon(corners, Screens.INK)
				# A thick line with round ends makes the corners round.
				for i in 3:
					draw_line(corners[i], corners[(i + 1) % 3], Screens.INK, 9.0, true)
					draw_circle(corners[i], 4.5, Screens.INK, true, -1.0, true)
			"back":
				draw_line(Vector2(-20, 0), Vector2(22, 0), Screens.INK, 11.0, true)
				draw_polyline(PackedVector2Array([Vector2(-2, -21), Vector2(-23, 0), Vector2(-2, 21)]), Screens.INK, 11.0, true)
			"again":
				# Nearly a full turn, ending in an arrow head.
				draw_arc(Vector2.ZERO, 19.0, -0.35, 4.6, 32, Screens.INK, 9.0, true)
				draw_circle(Vector2.from_angle(-0.35) * 19.0, 4.5, Screens.INK, true, -1.0, true)
				draw_colored_polygon(PackedVector2Array([Vector2(-4, -34), Vector2(16, -19), Vector2(-4, -5)]), Screens.INK)
			"home":
				draw_rect(Rect2(-18, -4, 36, 28), Screens.INK)
				draw_colored_polygon(PackedVector2Array([Vector2(0, -26), Vector2(29, 0), Vector2(-29, 0)]), Screens.INK)
				draw_polyline(PackedVector2Array([Vector2(-27, -1), Vector2(0, -25), Vector2(27, -1)]), Screens.INK, 7.0, true)
				draw_polyline(PackedVector2Array([Vector2(-20, -3), Vector2(0, -20), Vector2(20, -3)]), RED, 6.0, true)
				draw_rect(Rect2(-6, 7, 12, 17), Color("eba13a"))
			"shop":
				_draw_stall()
			"sound", "muted":
				_draw_speaker(picture == "sound")

	## A warung: striped awning, counter and two jars.
	func _draw_stall() -> void:
		for x: float in [-23.0, 23.0]:
			draw_line(Vector2(x, -6), Vector2(x, 27), Screens.INK, 5.0)
		draw_rect(Rect2(-28, 9, 56, 19), Screens.INK)
		draw_rect(Rect2(-23, 14, 46, 9), Color("eba13a"))
		for x: float in [-10.0, 8.0]:
			draw_rect(Rect2(x - 5, -1, 10, 10), Screens.INK)
			draw_rect(Rect2(x - 2, 2, 4, 7), Color("8fd14a"))
		var roof := PackedVector2Array([Vector2(-25, -30), Vector2(25, -30), Vector2(34, -8), Vector2(-34, -8)])
		draw_colored_polygon(roof, Screens.INK)
		draw_polyline(PackedVector2Array([roof[0], roof[1], roof[2], roof[3], roof[0]]), Screens.INK, 7.0, true)
		for i in 5:
			var color := RED if i % 2 == 0 else Color.WHITE
			var top := -23.0 + i * 9.2
			var bottom := -32.0 + i * 12.8
			draw_circle(Vector2(bottom + 6.4, -7), 9.0, Screens.INK, true, -1.0, true)
			draw_circle(Vector2(bottom + 6.4, -7), 6.2, color, true, -1.0, true)
			draw_colored_polygon(PackedVector2Array([Vector2(top, -28), Vector2(top + 9.2, -28), Vector2(bottom + 12.8, -7), Vector2(bottom, -7)]), color)

	func _draw_speaker(is_on: bool) -> void:
		var shift := Vector2(-6, 0)
		draw_rect(Rect2(Vector2(-22, -9) + shift, Vector2(14, 18)), Screens.INK)
		draw_colored_polygon(PackedVector2Array([Vector2(-10, -9) + shift, Vector2(6, -23) + shift, Vector2(6, 23) + shift, Vector2(-10, 9) + shift]), Screens.INK)
		if is_on:
			for radius: float in [13.0, 24.0]:
				draw_arc(Vector2(4, 0), radius, -0.85, 0.85, 16, Screens.INK, 5.5, true)
		else:
			for side: float in [-1.0, 1.0]:
				draw_line(Vector2(9, -9 * side), Vector2(27, 9 * side), RED, 7.0, true)
