class_name Hud
extends CanvasLayer
## Numbers during the run, and the messages before and after it.

var _numbers: Control
var _distance: Label
var _coins: Label
var _sandals: Label
var _gap: Label
var _title: Label
var _message: Label


func _ready() -> void:
	_numbers = Control.new()
	_numbers.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_numbers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_numbers)
	_distance = _label(_numbers, Control.PRESET_TOP_WIDE, 110, 100)
	_coins = _label(_numbers, Control.PRESET_TOP_WIDE, 240, 56)
	_coins.modulate = Color("ffd95c")
	_sandals = _label(_numbers, Control.PRESET_BOTTOM_WIDE, -190, 56, HORIZONTAL_ALIGNMENT_LEFT)
	_gap = _label(_numbers, Control.PRESET_BOTTOM_WIDE, -190, 56, HORIZONTAL_ALIGNMENT_RIGHT)
	_title = _label(self, Control.PRESET_TOP_WIDE, 190, 180)
	_title.modulate = Color("ffd23c")
	_message = _label(self, Control.PRESET_BOTTOM_WIDE, -430, 58)


func sync(run: RunState) -> void:
	_distance.text = "%d m" % int(run.speed.distance)
	_coins.text = "Rp %d" % run.coins
	_sandals.text = "Sandal: %d" % run.speed.sandals
	_gap.text = "Warga: %d m" % roundi(run.chase.gap)
	_gap.modulate = Color("ff6a5c") if run.chase.gap < Tuning.STUMBLE_COST else Color.WHITE


func show_numbers(shown: bool) -> void:
	_numbers.visible = shown


func show_message(title: String, text: String) -> void:
	_title.text = title
	_message.text = text


func _label(parent: Node, preset: Control.LayoutPreset, top: float, font_size: int,
		align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := Label.new()
	label.set_anchors_and_offsets_preset(preset)
	label.offset_left = 50
	label.offset_right = -50
	label.offset_top = top
	label.offset_bottom = top + font_size * 1.4
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_outline_color", Color("20242c"))
	label.add_theme_constant_override("outline_size", 20)
	parent.add_child(label)
	return label
