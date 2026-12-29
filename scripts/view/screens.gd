class_name Screens
extends CanvasLayer
## The title, pause and result screens. The game decides what buttons do.

signal pressed(action: String)

const YELLOW := Color("ffd23c")
const INK := Color("20242c")
const CREAM := Color("fff6e4")

var _title: Control
var _pause: Control
var _end: Control
var _buttons := {}
var _record: Label
var _distance: Label
var _news: Label
var _coins: Label


func _ready() -> void:
	_title = _page()
	_label(_title, "REM BLONG", 130, 180, YELLOW)
	_record = _label(_title, "", 345, 64, CREAM)
	_label(_title, "Ketuk untuk mulai", -560, 84, CREAM)
	_button(_title, "sound", "", -270, Vector2(-250, 460))
	_button(_title, "story", "Lihat cerita", -270, Vector2(250, 460))

	_pause = _page()
	var shade := ColorRect.new()
	shade.color = Color(INK, 0.72)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause.add_child(shade)
	_label(_pause, "JEDA", 480, 180, YELLOW)
	_button(_pause, "resume", "Lanjut", -900, Vector2(0, 640), true)
	_button(_pause, "title", "Ke judul", -680, Vector2(0, 640))

	_end = _page()
	_distance = _label(_end, "", 130, 170, YELLOW)
	_news = _label(_end, "", 350, 72, CREAM)
	_coins = _label(_end, "", 450, 60, Color("ffd95c"))
	_button(_end, "again", "Kabur lagi", -480, Vector2(0, 640), true)
	_button(_end, "home", "Ke judul", -260, Vector2(0, 640))
	hide_all()


func hide_all() -> void:
	for page: Control in [_title, _pause, _end]:
		page.visible = false


func show_title(save: SaveStore) -> void:
	_title.visible = true
	_record.text = "Rekor: %d m" % save.best_distance if save.best_distance > 0 else ""
	button("sound").text = "Suara: nyala" if save.sound_on else "Suara: mati"
	button("story").visible = save.intro_seen
	button("sound").offset_left = -480 if save.intro_seen else -230
	button("sound").offset_right = -20 if save.intro_seen else 230


func show_pause() -> void:
	_pause.visible = true
	button("resume").grab_focus()


func show_end(meters: int, coins: int, best: int, is_record: bool) -> void:
	_end.visible = true
	_distance.text = "%d m" % meters
	_news.text = "REKOR BARU!" if is_record else "Rekor: %d m" % best
	_news.modulate = Color("7dff8a") if is_record else Color.WHITE
	_coins.text = "Rp %d" % coins
	button("again").grab_focus()


func button(action: String) -> Button:
	return _buttons[action]


static func box(color: Color, radius: int, edge: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.border_color = INK
	style.set_border_width_all(edge)
	if edge > 0:
		style.border_width_bottom = edge * 2
	return style


func _page() -> Control:
	var page := Control.new()
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(page)
	return page


## A negative top counts from the bottom of the screen.
func _label(page: Control, text: String, top: float, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if top >= 0.0 else Control.PRESET_BOTTOM_WIDE)
	label.offset_top = top
	label.offset_bottom = top + font_size * 1.3
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", INK)
	label.add_theme_constant_override("outline_size", maxi(20, font_size / 5))
	page.add_child(label)
	return label


## Place is the shift from the middle and the width.
func _button(page: Control, action: String, text: String, top: float, place: Vector2, is_main := false) -> void:
	var made := Button.new()
	made.name = action.capitalize()
	made.text = text
	made.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	made.offset_left = place.x - place.y / 2.0
	made.offset_right = place.x + place.y / 2.0
	made.offset_top = top
	made.offset_bottom = top + (180 if is_main else 150)
	made.add_theme_font_size_override("font_size", 84 if is_main else 58)
	var color := YELLOW if is_main else CREAM
	made.add_theme_stylebox_override("normal", box(color, 44, 8))
	made.add_theme_stylebox_override("hover", box(color, 44, 8))
	made.add_theme_stylebox_override("pressed", box(color.darkened(0.18), 44, 8))
	made.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		made.add_theme_color_override(state, INK)
	made.pressed.connect(func() -> void: pressed.emit("title" if action == "home" else action))
	page.add_child(made)
	_buttons[action] = made
