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
			var before := Fairness.rows_of(_placed(parts[i - 1]))
			var after := Fairness.rows_of(_placed(parts[i]))
			var slope := mini(0, mini(parts[i - 1].chunk.slope, parts[i].chunk.slope))
			var problems := Fairness.problems(before[-1] + after[0], model.current_speed(slope))
			problems += Fairness.problems(_placed(parts[i]), model.current_speed(parts[i].chunk.slope))
			t.ok(problems.is_empty(), "seed %d at %d m: %s" % [rng_seed, parts[i].start_z, problems])


func test_settings_alternate_every_600_meters(t) -> void:
	for part in _road(3, 2600.0):
		var expected := "gang" if int(part.at / 600.0) % 2 == 0 else "jalan"
		t.eq(part.chunk.setting, expected)


func test_difficulty_grows(t) -> void:
	var hardest := 0
	for rng_seed in 20:
		for part in _road(rng_seed, 2500.0):
			var level: int = part.chunk.difficulty
			if part.at < 150.0:
				t.eq(level, 1)
			elif part.at < 400.0:
				t.ok(level <= 2)
			elif part.at < 1200.0:
				t.ok(level <= 3)
			t.ok(part.at < 700.0 or level >= 2)
			t.ok(part.at < 1800.0 or level >= 3 or _is_near_a_kite(part.at))
			hardest = maxi(hardest, level)
	t.eq(hardest, 4)


## Before a kite the road eases off, to leave it room.
func _is_near_a_kite(at: float) -> bool:
	return fposmod(at + 2.0 * Tuning.CHUNK_LENGTH, Tuning.KITE_EVERY) < 200.0


## Fewest swipes per minute that get a rider through this part of the road.
func _swipes_per_minute(from: float, to: float) -> float:
	var swipes := 0.0
	var seconds := 0.0
	for rng_seed in 20:
		var best := [0.0, 0.0, 0.0]
		for part in _road(rng_seed, to):
			if part.at < from:
				continue
			var model := SpeedModel.new()
			model.distance = part.at
			seconds += (part.start_z + Tuning.CHUNK_LENGTH - part.at) / model.current_speed(0)
			for row in Fairness.rows_of(part.chunk.obstacles):
				var next := [INF, INF, INF]
				for lane in 3:
					for was in 3:
						next[lane] = minf(next[lane], best[was] + absi(lane - was) + _swipes(row, lane - 1))
				best = next
		swipes += best.min()
	return swipes / seconds * 60.0


func _swipes(row: Array, lane: int) -> float:
	if row.any(func(item): return item.kind in ObstacleRules.THROWN or ObstacleRules.is_full_width(item.kind)):
		return 1.0
	var cost := Fairness._cost(row, lane)
	return cost if cost == INF else signf(cost)


func test_the_road_keeps_asking_for_more(t) -> void:
	var start := _swipes_per_minute(20.0, 500.0)
	var middle := _swipes_per_minute(500.0, 1200.0)
	var late := _swipes_per_minute(1800.0, 3000.0)
	var last := _swipes_per_minute(3000.0, 5000.0)
	t.ok(middle > start * 1.5, "%d then %d" % [start, middle])
	t.ok(late > middle * 1.3, "%d then %d" % [middle, late])
	t.ok(last > late, "%d then %d" % [late, last])


func test_no_chunk_repeats_back_to_back(t) -> void:
	for rng_seed in 20:
		var parts := _road(rng_seed, 3000.0)
		for i in range(1, parts.size()):
			t.ok(parts[i].chunk.id != parts[i - 1].chunk.id)


func test_same_seed_gives_the_same_road(t) -> void:
	t.eq(var_to_str(_road(7, 1000.0)), var_to_str(_road(7, 1000.0)))


func test_only_coins_and_power_ups_lie_on_the_road(t) -> void:
	for rng_seed in 20:
		for part in _road(rng_seed, 3000.0):
			for pickup in part.chunk.pickups:
				t.ok(pickup.kind in ["coin", Flight.KIND] or pickup.kind in PowerUps.KINDS, pickup.kind)
