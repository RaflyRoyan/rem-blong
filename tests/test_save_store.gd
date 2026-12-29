extends RefCounted

## Tests run side by side, so each process needs its own file.
var _path := "user://test_store_%d.json" % OS.get_process_id()


func _load_from(text: String) -> SaveStore:
	var file := FileAccess.open(_path, FileAccess.WRITE)
	file.store_string(text)
	file.close()
	var store := SaveStore.new(_path)
	store.load_data()
	return store


func _is_fresh(t, store: SaveStore, label: String) -> void:
	t.eq(store.best_distance, 0)
	t.ok(not store.intro_seen and not store.tutorial_seen and store.sound_on, label)


func test_what_is_saved_comes_back(t) -> void:
	var store := SaveStore.new(_path)
	store.intro_seen = true
	store.tutorial_seen = true
	store.sound_on = false
	t.ok(store.submit_distance(1240))
	store.save_data()
	var again := SaveStore.new(_path)
	again.load_data()
	t.eq(again.best_distance, 1240)
	t.ok(again.intro_seen and again.tutorial_seen and not again.sound_on)
	DirAccess.remove_absolute(_path)


func test_missing_or_broken_files_start_fresh(t) -> void:
	DirAccess.remove_absolute(_path)
	var missing := SaveStore.new(_path)
	missing.load_data()
	_is_fresh(t, missing, "missing")
	for text in ["", "{\"best_dist", "[1, 2]", "null", "{\"best_distance\": \"abc\", \"sound_on\": 3, \"intro_seen\": \"ya\"}",
			"{\"best_distance\": -5}", "{\"best_distance\": 1e300}", "{\"best_distance\": null}"]:
		_is_fresh(t, _load_from(text), text)
	DirAccess.remove_absolute(_path)


func test_one_bad_value_does_not_lose_the_others(t) -> void:
	var store := _load_from("{\"best_distance\": 300, \"intro_seen\": 7, \"tutorial_seen\": true}")
	t.eq(store.best_distance, 300)
	t.ok(store.tutorial_seen and not store.intro_seen)
	DirAccess.remove_absolute(_path)


func test_only_a_longer_ride_is_a_record(t) -> void:
	var store := SaveStore.new(_path)
	t.ok(not store.submit_distance(0))
	t.ok(store.submit_distance(100))
	t.ok(not store.submit_distance(100))
	t.ok(not store.submit_distance(40))
	t.eq(store.best_distance, 100)
