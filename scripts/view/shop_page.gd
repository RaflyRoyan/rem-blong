class_name ShopPage
extends Control
## The shop: a shelf with items and one with bikes. Bejo stands above it on
## the bike that is being looked at.

## "buy" for an item, "bike" to buy or ride one, "look" to only see it.
signal chosen(action: String, thing: String)

const NAMES := {"lama": "Sepeda lama", "mini": "Sepeda mini", "bmx": "BMX", "gunung": "Sepeda gunung"}
const PERKS := {
	"lama": "Setia dari dulu",
	"mini": "Bonus 1 koin tiap 5 koin",
	"bmx": "Pindah jalur 20% lebih cepat",
	"gunung": "Warga tertinggal lebih cepat",
}
const ROW := 154.0
const SHELF := -1030.0
const TABS := -1192.0
const GREEN := Color("7dd36a")
const GREY := Color("b9b4a6")
const FADED := Color("5d5a55")

var news: Label

var _coins: Label
var _shelves := {}
var _tabs := {}
var _rows := {}


## What an item does at a level.
static func effect(kind: String, level: int) -> String:
	var seconds: float = Shop.TIMES[kind][level]
	var text := String.num(seconds, 1).trim_suffix(".0").replace(".", ",") + " dtk"
	if kind == "helm":
		return "Kebal " + text + (", tahan 2x" if level >= Shop.STRONG_HELMET else "")
	return text


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	var back := ColorRect.new()
	back.color = Color(Screens.INK, 0.8)
	back.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	back.offset_top = TABS - 76.0
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	_coins = Screens.label(self, "", 165, 72, Color("ffd95c"))
	news = Screens.label(self, "", TABS - 68.0, 44, Screens.CREAM)
	for tab: Array in [["items", "Item", -250.0], ["bikes", "Sepeda", 250.0]]:
		_tabs[tab[0]] = _button(self, tab[1], 58)
		_put(_tabs[tab[0]], tab[2] - 230.0, tab[2] + 230.0, TABS, 150.0)
		_tabs[tab[0]].pressed.connect(open.bind(tab[0]))
		var shelf := Control.new()
		shelf.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		shelf.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(shelf)
		_shelves[tab[0]] = shelf
	for i in Shop.ITEMS.size():
		_row("items", i, Shop.ITEMS[i], "buy")
	for i in Shop.BIKES.size():
		_row("bikes", i, Shop.BIKES.keys()[i], "bike")
	open("items")


func open(shelf: String) -> void:
	for name: String in _shelves:
		_shelves[name].visible = name == shelf
		Screens.paint(_tabs[name], Screens.YELLOW if name == shelf else Screens.CREAM)
	news.text = ""


## The button that buys or uses a thing.
func button(thing: String) -> Button:
	return _rows[thing].button


func sync(save: SaveStore, looked_at := "") -> void:
	_coins.text = "Rp %d" % save.coins
	for thing: String in _rows:
		var row: Dictionary = _rows[thing]
		var price := Shop.price(save, thing)
		var is_bike: bool = Shop.BIKES.has(thing)
		var color := Screens.YELLOW if save.coins >= price else GREY
		if price > 0:
			row.button.text = "Rp %d" % price
		elif is_bike:
			row.button.text = "Dipakai" if thing == save.bike else "Pakai"
			color = GREEN if thing == save.bike else Screens.CREAM
		else:
			row.button.text = "Penuh"
			color = GREEN
		Screens.paint(row.button, color)
		if is_bike:
			row.panel.add_theme_stylebox_override("panel", Screens.box(Screens.CREAM, 30, 10 if thing == looked_at else 0))
		else:
			var level := save.level(thing)
			row.effect.text = effect(thing, level) if price == 0 else "%s > %s" % [effect(thing, level), effect(thing, level + 1).trim_prefix("Kebal 2 dtk, " if level > 0 else "")]
			row.picture.level = level
			row.picture.queue_redraw()


func _row(shelf: String, index: int, thing: String, action: String) -> void:
	var is_bike := action == "bike"
	var top := SHELF + index * ROW
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", Screens.box(Screens.CREAM, 30, 0))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shelves[shelf].add_child(panel)
	_put(panel, -510.0, 510.0, top, ROW - 6.0)
	if is_bike:
		var look := Button.new()
		look.name = "Look " + thing
		look.focus_mode = Control.FOCUS_NONE
		for state in ["normal", "hover", "pressed", "focus"]:
			look.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		look.pressed.connect(func() -> void: chosen.emit("look", thing))
		panel.add_child(look)
		look.size = Vector2(740.0, ROW - 6.0)
	var picture := Picture.new()
	picture.thing = thing
	panel.add_child(picture)
	var left := 40.0 if is_bike else 150.0
	_text(panel, NAMES[thing] if is_bike else PowerUpPanel.NAMES[thing], Vector2(left, 14), 54, Screens.INK)
	var effect_label := _text(panel, PERKS.get(thing, ""), Vector2(left, 82), 40, FADED)
	var button := _button(panel, "", 50)
	button.name = "Buy " + thing
	button.position = Vector2(752, 1)
	button.size = Vector2(260, 146)
	button.pressed.connect(func() -> void: chosen.emit(action, thing))
	_rows[thing] = {"panel": panel, "button": button, "effect": effect_label, "picture": picture}


## Places something by its distance from the bottom of the screen.
static func _put(node: Control, left: float, right: float, top: float, height: float) -> void:
	node.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	node.offset_left = left
	node.offset_right = right
	node.offset_top = top
	node.offset_bottom = top + height


static func _button(parent: Control, text: String, font_size: int) -> Button:
	var made := Button.new()
	made.text = text
	made.focus_mode = Control.FOCUS_NONE
	made.add_theme_font_size_override("font_size", font_size)
	Screens.paint(made, Screens.CREAM)
	parent.add_child(made)
	return made


static func _text(parent: Control, text: String, at: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.position = at
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label


## The icon of an item, with a dot for every level.
class Picture extends Control:
	var thing := ""
	var level := 0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		if Shop.BIKES.has(thing):
			return
		var c := Vector2(78, 58)
		draw_circle(c, 50.0, Color(Screens.INK, 0.75))
		PowerUpPanel.draw_icon(self, thing, c)
		for i in Shop.PRICES.size():
			var dot := c + Vector2((i - 1) * 32.0, 68.0)
			draw_circle(dot, 12.0, Screens.INK)
			draw_circle(dot, 8.0, ShopPage.GREEN if i < level else Screens.CREAM)
