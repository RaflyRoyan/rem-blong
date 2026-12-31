class_name EndPage
extends RunPage
## The result of a run.

const COUNT_TIME := 0.8

var again: IconButton
var shop: IconButton
var home: IconButton
var is_record := false

var _meters := 0


func _ready() -> void:
	super()
	again = IconButton.new("again", "Kabur lagi", 300.0, Screens.YELLOW)
	again.focus_mode = Control.FOCUS_ALL
	shop = IconButton.new("shop", "Warung", 200.0, Screens.CREAM)
	home = IconButton.new("home", "Ke judul", 200.0, Screens.CREAM)
	IconButton.line_up(self, [[shop, "Shop"], [again, "Again"], [home, "Home"]])


func sync(meters: int, coins: int, save: SaveStore, new_record: bool) -> void:
	_meters = meters
	is_record = new_record
	show_numbers(coins, save)


## The distance, counting up from 0 when the screen appears.
func shown_at(time: float) -> String:
	var way := 1.0 - clampf(time / COUNT_TIME, 0.0, 1.0)
	return Chip.dotted(roundi(_meters * (1.0 - way * way * way))) + " m"


func animate(time: float) -> void:
	_headline.show_text(shown_at(time), "trophy" if is_record else "", time)
	# The coins pop up once the distance has been counted.
	var way := clampf((time - COUNT_TIME) / 0.25, 0.0, 1.0)
	earned.scale = Vector2.ONE * way * (1.0 + 0.6 * (1.0 - way))
	again.beat(time)
