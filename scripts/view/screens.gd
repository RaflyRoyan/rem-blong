class_name Screens
extends CanvasLayer
## The title, pause and result screens. The game decides what buttons do.

signal pressed(action: String)

const YELLOW := Color("ffd23c")
const INK := Color("20242c")
const CREAM := Color("fff6e4")

var title: TitlePage
var shop: ShopPage
var end: EndPage
var pause: PausePage

var _buttons := {}


func _ready() -> void:
	title = TitlePage.new()
	add_child(title)
	_listen("play", title.play)
	_listen("shop", title.shop)
	_listen("sound", title.sound)

	pause = PausePage.new()
	add_child(pause)
	_listen("resume", pause.resume)
	_listen("title", pause.home)
	_listen("pause_sound", pause.sound, "sound")

	end = EndPage.new()
	add_child(end)
	_listen("again", end.again)
	_listen("home", end.home, "title")
	_listen("end_shop", end.shop, "shop")

	shop = ShopPage.new()
	add_child(shop)
	_listen("leave", shop.leave, "title")
	if OS.has_feature("mobile"):
		for page: Control in [title, shop, end, pause]:
			keep_clear(page, Hud.insets(DisplayServer.get_display_safe_area(), DisplayServer.window_get_size(),
					get_viewport().get_visible_rect().size.y))
	hide_all()


func hide_all() -> void:
	for page: Control in [title, pause, end, shop]:
		page.visible = false


## Leaves room for the camera hole and the system bar, as (top, bottom).
static func keep_clear(page: Control, edges: Vector2) -> void:
	page.offset_top = edges.x
	page.offset_bottom = -edges.y


func show_title(save: SaveStore) -> void:
	title.visible = true
	title.sync(save)


func show_sound(is_on: bool) -> void:
	title.sound.show_sound(is_on)
	pause.sound.show_sound(is_on)


func show_pause(meters: int, coins: int, save: SaveStore) -> void:
	pause.visible = true
	pause.sync(meters, coins, save)
	button("resume").grab_focus()


func show_shop(save: SaveStore) -> void:
	shop.visible = true
	shop.news.text = ""
	shop.sync(save, save.bike)


func show_end(meters: int, coins: int, save: SaveStore, is_record: bool) -> void:
	end.visible = true
	end.sync(meters, coins, save, is_record)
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


## Gives a button this colour in every state.
static func paint(made: Button, color: Color) -> void:
	made.add_theme_stylebox_override("normal", box(color, 44, 8))
	made.add_theme_stylebox_override("hover", box(color, 44, 8))
	made.add_theme_stylebox_override("pressed", box(color.darkened(0.18), 44, 8))
	made.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		made.add_theme_color_override(state, INK)


## A negative top counts from the bottom of the screen.
static func label(page: Control, text: String, top: float, font_size: int, color: Color) -> Label:
	var made := Label.new()
	made.text = text
	made.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if top >= 0.0 else Control.PRESET_BOTTOM_WIDE)
	made.offset_top = top
	made.offset_bottom = top + font_size * 1.3
	made.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	made.add_theme_font_size_override("font_size", font_size)
	made.add_theme_color_override("font_color", color)
	made.add_theme_color_override("font_outline_color", INK)
	made.add_theme_constant_override("outline_size", maxi(20, font_size / 5))
	page.add_child(made)
	return made


func _listen(action: String, made: Button, sent := action) -> void:
	made.pressed.connect(func() -> void: pressed.emit(sent))
	_buttons[action] = made
