extends RefCounted

const K := ObstacleRules.Kind


func _obstacle(kind: int, lane: int, z: float) -> Dictionary:
	return {"kind": kind, "lane": lane, "z": z, "sudden": false}


func _fair(obstacles: Array, speed := 10.0) -> bool:
	return Fairness.problems(obstacles, speed).is_empty()


func test_blocked_road_is_unfair(t) -> void:
	var cars := [_obstacle(K.CAR, -1, 20), _obstacle(K.CAR, 0, 20), _obstacle(K.CAR, 1, 20)]
	t.ok(not _fair(cars))
	t.ok(_fair(cars.slice(0, 2)))


func test_three_potholes_can_be_jumped(t) -> void:
	t.ok(_fair([_obstacle(K.POTHOLE, -1, 20), _obstacle(K.POTHOLE, 0, 20), _obstacle(K.POTHOLE, 1, 20)]))


func test_full_width_obstacles_need_room(t) -> void:
	var after := 20.0 + ObstacleRules.length_of(K.SPEED_BUMP)
	t.ok(not _fair([_obstacle(K.SPEED_BUMP, 0, 20), _obstacle(K.PORTAL, 0, after + 10.0)]))
	t.ok(_fair([_obstacle(K.SPEED_BUMP, 0, 20), _obstacle(K.PORTAL, 0, after + 15.1)]))


func test_forced_double_move_needs_time(t) -> void:
	var first := [_obstacle(K.CAR, 0, 20), _obstacle(K.CAR, 1, 20)]
	var second := [_obstacle(K.CAR, -1, 0), _obstacle(K.CAR, 0, 0)]
	for item in second:
		item.z = 24.5 + 3.0
	t.ok(not _fair(first + second))
	for item in second:
		item.z = 24.5 + 7.6
	t.ok(_fair(first + second))


func test_library_is_fair_and_uses_everything(t) -> void:
	var count := {"gang": 0, "jalan": 0}
	var kinds := {}
	var ids := {}
	for chunk in ChunkLibrary.all():
		count[chunk.setting] += 1
		ids[chunk.id] = true
		var fastest := SpeedModel.new()
		fastest.distance = Tuning.TOP_SPEED_AT
		var problems := Fairness.problems(chunk.obstacles, fastest.current_speed(chunk.slope))
		t.ok(problems.is_empty(), "%s: %s" % [chunk.id, problems])
		for item in chunk.obstacles:
			kinds[item.kind] = true
			t.ok(item.z >= 0 and item.z + ObstacleRules.length_of(item.kind) <= Tuning.CHUNK_LENGTH, chunk.id)
	t.eq(count, {"gang": 20, "jalan": 14})
	t.eq(kinds.size(), K.size())
	t.eq(ids.size(), 34)


func test_library_covers_every_setting_need(t) -> void:
	for setting in ["gang", "jalan"]:
		var chunks := ChunkLibrary.all().filter(func(c): return c.setting == setting)
		for level in [1, 2, 3, 4]:
			t.ok(chunks.filter(func(c): return c.difficulty == level).size() >= 2, "%s level %d" % [setting, level])
		for slope in [-1, 1]:
			t.ok(chunks.any(func(c): return c.slope == slope), "%s slope %d" % [setting, slope])
		t.ok(chunks.any(func(c): return not c.pickups.is_empty()))


func test_coins_never_lead_into_an_obstacle(t) -> void:
	for chunk in ChunkLibrary.all():
		for coin in chunk.pickups:
			for item in chunk.obstacles:
				if ObstacleRules.covers(item, coin.lane):
					var end: float = item.z + ObstacleRules.length_of(item.kind)
					t.ok(coin.z < item.z - 2.0 or coin.z > end + 1.0, "%s coin at %s" % [chunk.id, coin.z])
	t.ok(true)
