class_name Caption
extends CanvasLayer
## Film bars with the spoken line, shown during story scenes.

const INK := Color("14161c")
const NAME_COLORS := {"Bejo": Color("3fd6cc"), "Warga": Color("ff8fc0"), "Pak RT": Color("ffc94d")}

var _name: Label
var _text: Label


func _ready() -> void:
	_bar(Control.PRESET_TOP_WIDE, 0, 250)
	_bar(Control.PRESET_BOTTOM_WIDE, -470, 0)
	_name = _label(-440, 60, 46)
	_text = _label(-370, 250, 66)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var skip := _label(-90, 60, 36)
	skip.text = "Ketuk untuk lewati"
	skip.modulate.a = 0.55
	visible = false


func say(who: String, text: String) -> void:
	visible = true
	_name.text = who
	_name.modulate = NAME_COLORS.get(who, Color.WHITE)
	_text.text = text


func _bar(preset: Control.LayoutPreset, top: float, bottom: float) -> void:
	var bar := ColorRect.new()
	bar.color = INK
	bar.set_anchors_and_offsets_preset(preset)
	bar.offset_top = top
	bar.offset_bottom = bottom
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)


func _label(top: float, height: float, font_size: int) -> Label:
	var label := Label.new()
	label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	label.offset_left = 70
	label.offset_right = -70
	label.offset_top = top
	label.offset_bottom = top + height
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	add_child(label)
	return label
