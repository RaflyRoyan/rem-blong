class_name Hud
extends CanvasLayer
## What is on screen during the run: numbers, the pause button and hints.

var pause_button: Button

var _numbers: Control
var _distance: Label
var _coins: Label
var _gap: Label
var _count: Label
var _hint: Hint
var _powers: PowerUpPanel
var _flights: CoinFlights
var _alert: SideAlert
## 1 when a coin has just arrived, then down to 0.
var _pulse := 0.0


func _ready() -> void:
	_numbers = Control.new()
	_numbers.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_numbers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_numbers)
	_distance = _label(_numbers, Control.PRESET_TOP_WIDE, 110, 100)
	_coins = _label(_numbers, Control.PRESET_TOP_WIDE, 240, 56)
	_coins.modulate = Color("ffd95c")
	_gap = _label(_numbers, Control.PRESET_BOTTOM_WIDE, -190, 56, HORIZONTAL_ALIGNMENT_RIGHT)
	_powers = PowerUpPanel.new()
	_powers.position = Vector2(50, 100)
	_numbers.add_child(_powers)
	_alert = SideAlert.new()
	_numbers.add_child(_alert)
	_flights = CoinFlights.new()
	add_child(_flights)
	pause_button = _make_pause_button()
	_numbers.add_child(pause_button)
	_count = _label(self, Control.PRESET_CENTER, -420, 300)
	_count.offset_left = -300
	_count.offset_right = 300
	_hint = Hint.new()
	add_child(_hint)
	if OS.has_feature("mobile"):
		keep_clear(insets(DisplayServer.get_display_safe_area(), DisplayServer.window_get_size(),
				get_viewport().get_visible_rect().size.y))


## How far the camera hole and the system bar reach into the picture, as
## (top, bottom) in the units of a picture that is view_height tall.
static func insets(safe: Rect2i, window: Vector2i, view_height: float) -> Vector2:
	if not safe.has_area() or window.y <= 0:
		return Vector2.ZERO
	var unit := view_height / window.y
	return Vector2(maxf(safe.position.y, 0.0), maxf(window.y - safe.end.y, 0.0)) * unit


func keep_clear(edges: Vector2) -> void:
	_numbers.offset_top = edges.x
	_numbers.offset_bottom = -edges.y


## A coin leaves this spot on the screen for the number at the top.
func fly_coin(from: Vector2) -> void:
	_flights.start(from)


func sync(run: RunState, delta := 0.0) -> void:
	_distance.text = "%d m" % int(run.speed.distance)
	_pulse = maxf(_pulse - delta * 5.0, 1.0 if _flights.advance(delta) > 0 else 0.0)
	_flights.draw_towards(_coins.get_global_rect().get_center())
	_coins.text = "Rp %d" % (run.coins - _flights.count())
	_coins.pivot_offset = _coins.size / 2.0
	_coins.scale = Vector2.ONE * (1.0 + 0.35 * _pulse)
	_powers.sync(run.powers, run.flight)
	_alert.sync(run)
	if run.flight.is_on():
		_gap.text = "Warga: melongo"
	elif run.powers.is_active("gorengan"):
		_gap.text = "Warga: jajan dulu"
	else:
		_gap.text = "Warga: %d m" % roundi(run.chase.gap)
	_gap.modulate = Color("ff6a5c") if run.chase.gap < Tuning.STUMBLE_COST else Color.WHITE


func show_numbers(shown: bool) -> void:
	_numbers.visible = shown
	if not shown:
		_flights.clear()
		_pulse = 0.0


func show_hint(gesture: GestureReader.Gesture) -> void:
	_hint.show_gesture(gesture)


func show_count(text: String) -> void:
	_count.text = text


func _make_pause_button() -> Button:
	var button := Button.new()
	button.name = "Pause"
	button.focus_mode = Control.FOCUS_NONE
	button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	button.offset_left = -180
	button.offset_right = -30
	button.offset_top = 90
	button.offset_bottom = 240
	for state in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, Screens.box(Color(Color("20242c"), 0.8 if state == "pressed" else 0.5), 40, 0))
	for x in [50, 84]:
		var bar := ColorRect.new()
		bar.position = Vector2(x, 45)
		bar.size = Vector2(18, 60)
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(bar)
	return button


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
