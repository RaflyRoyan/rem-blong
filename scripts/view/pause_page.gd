class_name PausePage
extends RunPage
## The run standing still, dimmed behind the way back into it.

const SHADE := 0.6

var resume: IconButton
var home: IconButton
var sound: IconButton

var _meters := 0
var _time := 0.0


func _ready() -> void:
	var shade := ColorRect.new()
	shade.color = Color(Screens.INK, SHADE)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Also behind the camera hole and the system bar.
	shade.offset_top = -400.0
	shade.offset_bottom = 400.0
	add_child(shade)
	super()
	resume = IconButton.new("play", "Lanjut", 300.0, Screens.YELLOW)
	resume.focus_mode = Control.FOCUS_ALL
	home = IconButton.new("home", "Ke judul", 200.0, Screens.CREAM)
	sound = IconButton.new("sound", "", 200.0, Screens.CREAM)
	IconButton.line_up(self, [[home, "Home"], [resume, "Resume"], [sound, "Sound"]])


## The game stands still, so this page keeps its own time.
func _process(delta: float) -> void:
	if visible:
		_time += delta
		resume.beat(_time)


func distance() -> String:
	return Chip.dotted(_meters) + " m"


func sync(meters: int, coins: int, save: SaveStore) -> void:
	_meters = meters
	show_numbers(coins, save)
	sound.show_sound(save.sound_on)
	_headline.show_text(distance(), "pause")
