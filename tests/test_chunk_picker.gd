extends RefCounted


func _road(rng_seed: int, length: float) -> Array:
	var picker := ChunkPicker.new(rng_seed)
	var parts: Array = []
	var at := 20.0
	while at < length:
		var part := picker.next(at)
		part.at = at
		parts.append(part)
		at = part.start_z + Tuning.CHUNK_LENGTH
	return parts


func _placed(part: Dictionary) -> Array:
	return part.chunk.obstacles.map(func(item):
		var copy: Dictionary = item.duplicate()
		copy.z += part.start_z
		return copy)


func test_joined_chunks_are_always_fair(t) -> void:
	for rng_seed in 200:
		var parts := _road(rng_seed, 3000.0)
		for i in range(1, parts.size()):
			var model := SpeedModel.new()
			model.distance = parts[i].start_z
			var speed := model.current_speed(-1)
			var problems := Fairness.problems(_placed(parts[i - 1]) + _placed(parts[i]), speed)
			t.ok(problems.is_empty(), "seed %d at %d m: %s" % [rng_seed, parts[i].start_z, problems])


func test_settings_alternate_every_600_meters(t) -> void:
	for part in _road(3, 2600.0):
		var expected := "gang" if int(part.at / 600.0) % 2 == 0 else "jalan"
		t.eq(part.chunk.setting, expected)


func test_difficulty_grows(t) -> void:
	var hardest := 0
	for rng_seed in 20:
		for part in _road(rng_seed, 2500.0):
			if part.at < 300.0:
				t.eq(part.chunk.difficulty, 1)
			elif part.at < 900.0:
				t.ok(part.chunk.difficulty <= 2)
			hardest = maxi(hardest, part.chunk.difficulty)
	t.eq(hardest, 3)


func test_no_chunk_repeats_back_to_back(t) -> void:
	for rng_seed in 20:
		var parts := _road(rng_seed, 3000.0)
		for i in range(1, parts.size()):
			t.ok(parts[i].chunk.id != parts[i - 1].chunk.id)


func test_sandals_appear_regularly_on_clear_lanes(t) -> void:
	for rng_seed in 20:
		var sandals := 0
		for part in _road(rng_seed, 3000.0):
			for pickup in part.chunk.pickups:
				if pickup.kind != "sandal":
					continue
				sandals += 1
				for item in part.chunk.obstacles:
					var same: bool = item.lane == pickup.lane or ObstacleRules.is_full_width(item.kind)
					t.ok(not same or absf(item.z - pickup.z) > 5.0)
		t.ok(sandals >= 8 and sandals <= 10, "seed %d: %d sandals" % [rng_seed, sandals])


func test_same_seed_gives_the_same_road(t) -> void:
	t.eq(var_to_str(_road(7, 1000.0)), var_to_str(_road(7, 1000.0)))
