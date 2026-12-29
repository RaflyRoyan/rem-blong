class_name SaveStore
extends RefCounted
## What the phone remembers between launches. Anything missing or damaged
## falls back to its starting value.

const MOST := 1e9

var best_distance := 0
var intro_seen := false
var tutorial_seen := false
var sound_on := true

var _path: String


func _init(path := "user://save.json") -> void:
	_path = path


func load_data() -> void:
	var json := JSON.new()
	var data := {}
	if FileAccess.file_exists(_path) and json.parse(FileAccess.get_file_as_string(_path)) == OK and json.data is Dictionary:
		data = json.data
	var best: Variant = data.get("best_distance")
	best_distance = int(best) if best is float and best >= 0.0 and best <= MOST else 0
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
	}))
	file.close()
	DirAccess.rename_absolute(draft, _path)


## Returns true when this is a new record.
func submit_distance(meters: int) -> bool:
	if meters <= best_distance:
		return false
	best_distance = meters
	return true


static func _flag(data: Dictionary, key: String, fallback: bool) -> bool:
	var value: Variant = data.get(key)
	return value if value is bool else fallback
