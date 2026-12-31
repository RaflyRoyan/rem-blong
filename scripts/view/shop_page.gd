class_name ShopPage
extends Control
## The shop is a stall: items on one shelf, bikes on the other, and a
## counter that tells about the chosen thing and sells it. Bejo stands
## above it on the bike that is being looked at.

## "look" to only see a thing, "take" to buy it or ride it.
signal chosen(action: String, thing: String)

const NAMES := {"lama": "Sepeda lama", "mini": "Sepeda mini", "bmx": "BMX", "gunung": "Sepeda gunung"}
const PERKS := {
	"magnet": "Menarik koin dari semua jalur",
	"gorengan": "Warga berhenti jajan dulu",
	"jamu": "Ngebut dan kebal",
	Flight.KIND: "Terbang di atas jalan penuh koin",
	"helm": "Menahan benturan, lalu kebal sebentar",
	"lama": "Setia dari dulu",
	"mini": "Bonus 1 koin tiap 5 koin",
	"bmx": "Pindah jalur 20% lebih cepat",
	"gunung": "Warga tertinggal lebih cepat",
}
const GREEN := Color("7dd36a")
const GREY := Color("b9b4a6")
const FADED := Color("5d5a55")
const WOOD := Color("4b2f22")
const BOARD := Color("b57a43")
const RED := Color("e2463a")

const EDGE := 48.0
const WIDTH := 1000.0
const GAP := 20.0
## Distances from the bottom of the screen.
const ROOF := -1110.0
const ITEMS := Rect2(0, -945, 184, 230)
const BIKES := Rect2(0, -665, 235, 210)
const COUNTER := Rect2(0, -405, WIDTH, 345)

var news: Label
var savings: Chip
var leave: IconButton
var deal: Deal
var selected := "lama"

var _tiles := {}
var _name: Label
var _upgrade: Label
var _perk: Label


## How long an item works now and after the next upgrade.
static func upgrade(kind: String, level: int) -> String:
	var steps: Array = Shop.TIMES[kind].map(func(seconds: float) -> String:
		return String.num(seconds, 1).trim_suffix(".0").replace(".", ","))
	if kind == "helm" and level >= Shop.STRONG_HELMET - 1:
		return "Tahan 2x" if level >= Shop.STRONG_HELMET else "Tahan 1x > 2x"
	return "%s dtk" % steps[level] if level >= Shop.PRICES.size() else "%s > %s dtk" % [steps[level], steps[level + 1]]


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	var stall := Stall.new()
	stall.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	stall.offset_top = ROOF
	add_child(stall)
	_fill(ITEMS, Shop.ITEMS)
	_fill(BIKES, Shop.BIKES.keys())

	var counter := Panel.new()
	counter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	counter.add_theme_stylebox_override("panel", Screens.box(Screens.CREAM, 44, 8))
	add_child(counter)
	_put(counter, COUNTER)
	_name = _text(counter, Vector2(40, 22), 64, Screens.INK)
	_upgrade = _text(counter, Vector2(40, 30), 52, Color("2f7a34"))
	_upgrade.size.x = WIDTH - 80.0
	_upgrade.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_perk = _text(counter, Vector2(40, 100), 44, FADED)
	deal = Deal.new()
	deal.name = "Deal"
	deal.position = Vector2(30, 168)
	deal.size = Vector2(WIDTH - 60.0, 148)
	deal.pressed.connect(func() -> void: chosen.emit("take", selected))
	counter.add_child(deal)

	news = Screens.label(self, "", ROOF - 100.0, 60, Screens.CREAM)
	savings = Chip.new("coin")
	add_child(savings)
	leave = IconButton.new("back", "Kembali", 150.0, Screens.CREAM)
	leave.name = "Leave"
	leave.position = Vector2.ONE * EDGE
	add_child(leave)


## The button of a thing on a shelf.
func tile(thing: String) -> Button:
	return _tiles[thing]


func sync(save: SaveStore, thing: String) -> void:
	selected = thing
	savings.show_number(save.coins)
	savings.stay_right(EDGE, EDGE + (leave.size.y - Chip.HEIGHT) / 2.0)
	for each: String in _tiles:
		_tiles[each].sync(save, each == selected)
	var is_bike: bool = Shop.BIKES.has(thing)
	var price := Shop.price(save, thing)
	_name.text = NAMES[thing] if is_bike else PowerUpPanel.NAMES[thing]
	_perk.text = PERKS[thing]
	_upgrade.text = "" if is_bike else upgrade(thing, save.level(thing))
	if price > 0:
		deal.offer(Chip.dotted(price), "coin", Screens.YELLOW if save.coins >= price else GREY)
	elif not is_bike:
		deal.offer("Penuh", "check", GREEN)
	elif thing == save.bike:
		deal.offer("Dipakai", "check", GREEN)
	else:
		deal.offer("Pakai", "", Screens.YELLOW)


func _fill(shelf: Rect2, things: Array) -> void:
	for i in things.size():
		var made := Tile.new(things[i])
		add_child(made)
		var left := (i - (things.size() - 1) / 2.0) * (shelf.size.x + GAP)
		_put(made, Rect2(Vector2(left, shelf.position.y), shelf.size))
		made.pivot_offset = shelf.size / 2.0
		made.pressed.connect(func() -> void: chosen.emit("look", things[i]))
		_tiles[things[i]] = made


## Places something by its middle and its distance from the bottom.
static func _put(node: Control, place: Rect2) -> void:
	node.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	node.offset_left = place.position.x - place.size.x / 2.0
	node.offset_right = place.position.x + place.size.x / 2.0
	node.offset_top = place.position.y
	node.offset_bottom = place.end.y


static func _text(parent: Control, at: Vector2, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.position = at
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label


static func draw_check(on: CanvasItem, c: Vector2, unit: float) -> void:
	on.draw_polyline(PackedVector2Array([c + Vector2(-0.8, 0.05) * unit, c + Vector2(-0.2, 0.65) * unit, c + Vector2(0.85, -0.6) * unit]), Screens.INK, unit * 0.42, true)


## The striped awning, the dark inside and the two boards.
class Stall extends Control:
	const STRIPE := 90.0
	const CLOTH := 74.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		# Runs on below, behind the system bar.
		draw_rect(Rect2(0, 20, size.x, size.y + 300.0), WOOD)
		for i in 9:
			draw_rect(Rect2(0, 150.0 + i * 120.0, size.x, 5), WOOD.darkened(0.25))
		for shelf: Rect2 in [ShopPage.ITEMS, ShopPage.BIKES]:
			var y := shelf.end.y - ROOF - 12.0
			draw_rect(Rect2(0, y - 6, size.x, 40), Screens.INK)
			draw_rect(Rect2(0, y, size.x, 26), BOARD)
			draw_rect(Rect2(0, y, size.x, 7), BOARD.lightened(0.25))
		# An odd number of stripes, so that both ends look the same.
		var count := ceili(size.x / STRIPE / 2.0) * 2 + 1
		var left := (size.x - count * STRIPE) / 2.0
		var radius := STRIPE / 2.0
		draw_rect(Rect2(0, CLOTH, size.x, 58), Color(Screens.INK, 0.45))
		for pass_index in 2:
			for i in count:
				var x := left + i * STRIPE
				var color := Screens.INK if pass_index == 0 else (RED if i % 2 == 0 else Screens.CREAM)
				draw_circle(Vector2(x + radius, CLOTH), radius + (9.0 if pass_index == 0 else 0.0), color, true, -1.0, true)
				if pass_index == 1:
					draw_rect(Rect2(x, 0, STRIPE, CLOTH), color)
					draw_rect(Rect2(x, 0, STRIPE, 16), color.darkened(0.18))
		draw_rect(Rect2(0, -9, size.x, 9), Screens.INK)


## One thing on a shelf: its picture and what it costs.
class Tile extends Button:
	const TAG := Vector2(150, 54)
	const TAG_LETTERS := 38

	var thing: String

	var _is_bike: bool
	var _level := 0
	var _price := 0
	var _can_pay := false
	var _is_used := false

	func _init(what: String) -> void:
		thing = what
		name = "Tile " + thing
		_is_bike = Shop.BIKES.has(thing)
		accessibility_name = ShopPage.NAMES[thing] if _is_bike else PowerUpPanel.NAMES[thing]
		focus_mode = Control.FOCUS_NONE
		add_theme_stylebox_override("focus", StyleBoxEmpty.new())

	func sync(save: SaveStore, is_selected: bool) -> void:
		_level = save.level(thing)
		_price = Shop.price(save, thing)
		_can_pay = save.coins >= _price
		_is_used = _price == 0 and (not _is_bike or save.bike == thing)
		var color := Screens.YELLOW if is_selected else Screens.CREAM
		for state in ["normal", "hover", "pressed"]:
			add_theme_stylebox_override(state, Screens.box(color.darkened(0.15) if state == "pressed" else color, 34, 8))
		scale = Vector2.ONE * (1.06 if is_selected else 1.0)
		z_index = 1 if is_selected else 0
		queue_redraw()

	func _draw() -> void:
		var middle := size.x / 2.0
		if _is_bike:
			# Lower when there is nothing under it.
			var y := 76.0 if _is_used or _price > 0 else 104.0
			draw_set_transform(Vector2(middle, y), 0.0, Vector2.ONE * 1.2)
			ShopPage.draw_bike(self, thing)
		else:
			draw_circle(Vector2(middle, 72), 52.0, Color("3a3f4a"), true, -1.0, true)
			draw_set_transform(Vector2(middle, 72), 0.0, Vector2.ONE * 1.1)
			PowerUpPanel.draw_icon(self, thing, Vector2.ZERO)
		draw_set_transform(Vector2.ZERO)
		if not _is_bike:
			for i in Shop.PRICES.size():
				var dot := Vector2(middle + (i - 1) * 34.0, 142)
				draw_circle(dot, 12.0, Screens.INK, true, -1.0, true)
				draw_circle(dot, 7.5, GREEN if i < _level else Screens.CREAM, true, -1.0, true)
		var tag := Rect2(Vector2(middle - TAG.x / 2.0, size.y - TAG.y - 18.0), TAG)
		var c := tag.get_center()
		if _is_used:
			draw_circle(c, 27.0, Screens.INK, true, -1.0, true)
			draw_circle(c, 22.0, GREEN, true, -1.0, true)
			ShopPage.draw_check(self, c, 14.0)
		elif _price > 0:
			draw_style_box(Screens.box(Screens.INK if _can_pay else Color("77736a"), 27, 0), tag)
			var text := Chip.dotted(_price)
			var font := get_theme_default_font()
			var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, TAG_LETTERS).x
			var left := c.x - (width + 42.0) / 2.0
			Chip.draw_coin(self, Vector2(left + 17.0, c.y), 17.0)
			draw_string(font, Vector2(left + 42.0, c.y + TAG_LETTERS * 0.35), text, HORIZONTAL_ALIGNMENT_LEFT, -1, TAG_LETTERS, Color.WHITE)


## The big button on the counter.
class Deal extends Button:
	const LETTERS := 72

	var words := ""
	var _sign := ""

	func _init() -> void:
		focus_mode = Control.FOCUS_NONE

	func offer(text: String, picture: String, color: Color) -> void:
		words = text
		_sign = picture
		accessibility_name = "Beli, %s koin" % text if picture == "coin" else text
		disabled = picture == "check"
		Screens.paint(self, color)
		add_theme_stylebox_override("disabled", Screens.box(color, 44, 0))
		queue_redraw()

	func _draw() -> void:
		var font := get_theme_default_font()
		var width := font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, LETTERS).x
		var room := 0.0 if _sign == "" else 92.0
		var left := (size.x - width - room) / 2.0
		var middle := size.y / 2.0 - (0.0 if disabled else 4.0)
		if _sign == "coin":
			Chip.draw_coin(self, Vector2(left + 34.0, middle), 34.0)
		elif _sign == "check":
			ShopPage.draw_check(self, Vector2(left + 34.0, middle), 30.0)
		draw_string(font, Vector2(left + room, middle + LETTERS * 0.35), words, HORIZONTAL_ALIGNMENT_LEFT, -1, LETTERS, Screens.INK)


## A bike from the side, in the colours of the real one.
static func draw_bike(on: CanvasItem, kind: String) -> void:
	var look: Dictionary = Bike.LOOKS[kind]
	var paint: Color = look.paint
	var tyre: float = look.tyre * 90.0
	var tube: float = 6.0 * look.tube
	var front := Vector2(-46, 18)
	var rear := Vector2(46, 18)
	for hub: Vector2 in [front, rear]:
		for i in 6:
			on.draw_line(hub, hub + Vector2.from_angle(TAU * i / 6.0 + 0.3) * 28.0, Color("9aa0aa"), 2.0, true)
		on.draw_arc(hub, 29.0 - tyre / 2.0, 0.0, TAU, 32, look.rim.darkened(0.1), 4.0, true)
		on.draw_arc(hub, 31.0, 0.0, TAU, 32, Bike.RUBBER, tyre + 1.0, true)
		if kind == "gunung":
			for i in 14:
				on.draw_circle(hub + Vector2.from_angle(TAU * i / 14.0) * 36.0, 3.2, Bike.RUBBER)
	var crank := Vector2(6, 20)
	var head := Vector2(-31, -22)
	var seat := Vector2(20, -20)
	for bar: Array in [[rear, crank], [rear, seat], [crank, seat], [crank, head], [head, seat], [head, front]]:
		on.draw_line(bar[0], bar[1], paint, tube, true)
		on.draw_circle(bar[0], tube / 2.0, paint, true, -1.0, true)
	on.draw_line(head, head + Vector2(-4, -17), Screens.INK, 5.0, true)
	on.draw_line(head + Vector2(-4, -17), head + Vector2(12, -20), Screens.INK, 6.0, true)
	on.draw_line(seat, seat + Vector2(3, -12), Screens.INK, 5.0, true)
	on.draw_line(seat + Vector2(-9, -13), seat + Vector2(15, -13), Screens.INK, 8.0, true)
	on.draw_circle(crank, 8.0, Screens.INK, true, -1.0, true)
	match kind:
		"mini":
			on.draw_rect(Rect2(-72, -34, 30, 22), Screens.INK)
			on.draw_rect(Rect2(-69, -31, 24, 16), Color("d9a45a"))
		"bmx":
			on.draw_rect(Rect2(-54, -42, 20, 20), Screens.INK)
			on.draw_rect(Rect2(-51, -39, 14, 14), Color.WHITE)
