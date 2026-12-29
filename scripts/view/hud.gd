class_name Hud
extends CanvasLayer
## Numbers during the run, and one message in the middle.

var _distance: Label
var _coins: Label
var _sandals: Label
var _gap: Label
var _message: Label


func _ready() -> void:
	_distance = _label(Control.PRESET_TOP_WIDE, 110, 90, HORIZONTAL_ALIGNMENT_CENTER)
	_coins = _label(Control.PRESET_TOP_WIDE, 230, 54, HORIZONTAL_ALIGNMENT_CENTER)
	_sandals = _label(Control.PRESET_BOTTOM_WIDE, -190, 54, HORIZONTAL_ALIGNMENT_LEFT)
	_gap = _label(Control.PRESET_BOTTOM_WIDE, -190, 54, HORIZONTAL_ALIGNMENT_RIGHT)
	_message = _label(Control.PRESET_TOP_WIDE, 420, 64, HORIZONTAL_ALIGNMENT_CENTER)


func sync(run: RunState) -> void:
	_distance.text = "%d m" % int(run.speed.distance)
	_coins.text = "Rp %d" % run.coins
	_sandals.text = "Sandal: %d" % run.speed.sandals
	_gap.text = "Warga: %d m" % roundi(run.chase.gap)
	var close := run.chase.gap < Tuning.STUMBLE_COST
	_gap.modulate = Color("ff5a4d") if close else Color.WHITE


func show_message(text: String) -> void:
	_message.text = text


func _label(preset: Control.LayoutPreset, top: float, font_size: int, align: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.set_anchors_and_offsets_preset(preset)
	label.offset_left = 50
	label.offset_right = -50
	label.offset_top = top
	label.offset_bottom = top + font_size * 1.5
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_outline_color", Color("20242c"))
	label.add_theme_constant_override("outline_size", 16)
	add_child(label)
	return label
