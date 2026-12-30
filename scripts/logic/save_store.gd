class_name SaveStore
extends RefCounted
## What the phone remembers between launches. Anything missing or damaged
## falls back to its starting value.

const MOST := 1e9

var best_distance := 0
var intro_seen := false
var tutorial_seen := false
var sound_on := true
var coins := 0
## How far each item is upgraded, by its kind.
var levels := {}
## The bikes Bejo owns, and the one he rides.
var bikes: Array = ["lama"]
var bike := "lama"

var _path: String


func _init(path := "user://save.json") -> void:
	_path = path


func load_data() -> void:
	var json := JSON.new()
	var data := {}
	if FileAccess.file_exists(_path) and json.parse(FileAccess.get_file_as_string(_path)) == OK and json.data is Dictionary:
		data = json.data
	best_distance = _number(data, "best_distance", MOST)
	coins = _number(data, "coins", MOST)
	levels = {}
	if data.get("levels") is Dictionary:
		for item: String in Shop.ITEMS:
			levels[item] = _number(data.levels, item, Shop.PRICES.size())
	bikes = ["lama"]
	if data.get("bikes") is Array:
		for owned: Variant in data.bikes:
			if owned is String and Shop.BIKES.has(owned) and owned not in bikes:
				bikes.append(owned)
	var ridden: Variant = data.get("bike")
	bike = ridden if ridden is String and ridden in bikes else "lama"
	intro_seen = _flag(data, "intro_seen", false)
	tutorial_seen = _flag(data, "tutorial_seen", false)
	sound_on = _flag(data, "sound_on", true)


## Written beside the old file first, so a crash cannot leave half a file.
func save_data() -> void:
	var draft := _path + ".tmp"
	var file := FileAccess.open(draft, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify({
		"best_distance": best_distance, "intro_seen": intro_seen,
		"tutorial_seen": tutorial_seen, "sound_on": sound_on,
		"coins": coins, "levels": levels, "bikes": bikes, "bike": bike,
	}))
	file.close()
	DirAccess.rename_absolute(draft, _path)


func level(item: String) -> int:
	return levels.get(item, 0)


## Returns true when this is a new record.
func submit_distance(meters: int) -> bool:
	if meters <= best_distance:
		return false
	best_distance = meters
	return true


## 0 when it is missing, negative or too large.
static func _number(data: Dictionary, key: String, most: float) -> int:
	var value: Variant = data.get(key)
	return int(value) if value is float and value >= 0.0 and value <= most else 0


static func _flag(data: Dictionary, key: String, fallback: bool) -> bool:
	var value: Variant = data.get(key)
	return value if value is bool else fallback
