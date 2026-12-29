extends RefCounted

const K := ObstacleRules.Kind


func _run(obstacles: Array) -> RunState:
	var run := RunState.new()
	run.obstacles = obstacles
	return run


func _obstacle(kind: int, lane: int, z: float) -> Dictionary:
	return {"kind": kind, "lane": lane, "z": z, "sudden": false}


func _count(events: Array, type: String) -> int:
	return events.filter(func(event): return event.type == type).size()


func test_front_crash_ends_the_run(t) -> void:
	var run := _run([_obstacle(K.ANGKOT, 0, 3.0)])
	var events := run.advance(0.5, 0)
	t.eq(_count(events, "crash"), 1)
	t.ok(run.finished)
	t.eq(run.finish_reason, "crash")


func test_side_hit_stumbles_and_bounces_back(t) -> void:
	var run := _run([_obstacle(K.ANGKOT, 1, 1.0)])
	run.advance(0.2, 0)
	run.motor.move(1)
	var events := run.advance(0.2, 0)
	t.eq(_count(events, "stumble"), 1)
	events = run.advance(0.4, 0)
	t.eq(_count(events, "stumble"), 0)
	t.eq(run.motor.lane, 0)
	t.near(run.motor.x, 0.0)
	t.ok(not run.finished)


func test_one_long_frame_cannot_skip_an_obstacle(t) -> void:
	var run := _run([_obstacle(K.POTHOLE, 0, 2.0)])
	t.eq(_count(run.advance(0.5, 0), "stumble"), 1)


func test_one_obstacle_counts_once(t) -> void:
	var run := _run([_obstacle(K.POTHOLE, 0, 2.0)])
	var hits := 0
	for i in 60:
		hits += _count(run.advance(0.01, 0), "stumble")
	t.eq(hits, 1)


func test_two_stumbles_close_together_get_caught(t) -> void:
	var run := _run([_obstacle(K.POTHOLE, 0, 2.0), _obstacle(K.POTHOLE, 0, 20.0)])
	var events := run.advance(3.0, 0)
	t.eq(_count(events, "caught"), 1)
	t.ok(run.finished)
	t.eq(run.finish_reason, "caught")


func test_other_lane_is_untouched(t) -> void:
	var run := _run([_obstacle(K.ANGKOT, 1, 3.0)])
	t.eq(run.advance(1.0, 0), [])


func test_full_width_obstacle_hits_every_lane(t) -> void:
	for dir in [-1, 1]:
		var run := _run([_obstacle(K.SPEED_BUMP, 0, 5.0)])
		run.motor.move(dir)
		t.eq(_count(run.advance(1.0, 0), "stumble"), 1)


func test_ducked_portal_stays_safe_when_the_duck_ends_under_it(t) -> void:
	var run := _run([_obstacle(K.PORTAL, 0, 5.7)])
	run.motor.duck()
	run.advance(1.0, 0)
	t.ok(not run.finished)


func test_coin_is_collected_once_and_only_in_lane(t) -> void:
	var run := _run([])
	run.pickups = [
		{"kind": "coin", "lane": 0, "z": 3.0},
		{"kind": "coin", "lane": 1, "z": 3.0},
	]
	t.eq(_count(run.advance(1.0, 0), "coin"), 1)
	t.eq(run.coins, 1)


func test_sandal_refills_the_brake(t) -> void:
	var run := _run([])
	run.speed.sandals = 1
	run.pickups = [{"kind": "sandal", "lane": 0, "z": 3.0}]
	t.eq(_count(run.advance(1.0, 0), "sandal"), 1)
	t.eq(run.speed.sandals, 2)


func test_climbing_lets_chasers_gain(t) -> void:
	var run := _run([])
	run.advance(2.0, 1)
	t.near(run.chase.gap, 10.0, 0.05)


func test_finished_run_does_not_move(t) -> void:
	var run := _run([_obstacle(K.PORTAL, 0, 3.0)])
	run.advance(1.0, 0)
	var distance := run.speed.distance
	t.eq(run.advance(1.0, 0), [])
	t.near(run.speed.distance, distance, 0.0001)


func test_the_road_never_runs_out(t) -> void:
	for rng_seed in 3:
		var run := RunState.new(ChunkPicker.new(rng_seed))
		var most := 0
		var settings := {}
		while run.speed.distance < 5000.0:
			run.advance(1.0 / 30.0, 0)
			run.finished = false
			run.chase.gap = Tuning.GAP_NORMAL
			most = maxi(most, run.obstacles.size())
			settings[run.setting_at(run.speed.distance)] = true
			if run.filled_to() < run.speed.distance + 80.0:
				t.ok(false, "road ends at %d m" % run.filled_to())
				break
		t.ok(most > 3 and most <= 60, "%d obstacles kept" % most)
		t.eq(settings.size(), 2)


func test_road_height_follows_the_slopes(t) -> void:
	var run := RunState.new(ChunkPicker.new(4))
	t.near(run.height_at(-30.0), 0.0)
	var climbs := 0
	while run.speed.distance < 2500.0:
		var at := run.speed.distance + 20.0
		var rise := (run.height_at(at + 0.01) - run.height_at(at)) / 0.01
		if run.slope_at(at) == run.slope_at(at + 0.01):
			t.near(rise, run.slope_at(at) * Tuning.SLOPE_RATE, 0.01)
		climbs += absi(run.slope_at(at))
		run.advance(1.0 / 20.0, 0)
		run.finished = false
	t.ok(climbs > 0)


func test_obstacles_stay_until_the_crowd_has_passed(t) -> void:
	var run := RunState.new(ChunkPicker.new(1))
	run.obstacles = [{"kind": ObstacleRules.Kind.CAR, "lane": 1, "z": 1.0, "sudden": false}]
	while run.speed.distance < 15.0:
		run.advance(0.02, 0)
	t.ok(run.obstacles.any(func(item): return item.z == 1.0))
	while run.speed.distance < 25.0:
		run.advance(0.02, 0)
	t.ok(not run.obstacles.any(func(item): return item.z == 1.0))


## Plays like a careful person: picks an open lane, jumps and ducks.
func _steer(run: RunState) -> void:
	var here := run.speed.distance
	var speed := run.speed.current_speed(run.slope_at(here))
	var ahead := run.obstacles.filter(func(item): return item.z > here)
	if ahead.is_empty():
		return
	var row: Array = Fairness.rows_of(ahead)[0]
	var time: float = (row[0].z - here) / speed
	var beside := run.obstacles.filter(func(item): return item.z <= here and here < item.z + ObstacleRules.length_of(item.kind) + 0.3)
	if beside.is_empty() and not ObstacleRules.is_full_width(row[0].kind) and time < 1.5 and is_equal_approx(run.motor.x, run.motor.lane * Tuning.LANE_WIDTH):
		var best := run.motor.lane
		var cost := INF
		for lane: int in [-1, 0, 1]:
			var price: float = Fairness._cost(row, lane) * 10.0 + absi(lane - run.motor.lane)
			if price < cost:
				cost = price
				best = lane
		if best != run.motor.lane:
			run.motor.move(signi(best - run.motor.lane))
	for item in row:
		if item.kind == ObstacleRules.Kind.PORTAL:
			if time < 0.2:
				run.motor.duck()
		elif item.kind == ObstacleRules.Kind.SPEED_BUMP or item.lane == run.motor.lane:
			if item.kind not in [ObstacleRules.Kind.CAR, ObstacleRules.Kind.ANGKOT] and time < 0.12:
				run.motor.jump()


func test_a_careful_rider_can_go_on_and_on(t) -> void:
	_ride_carefully(t, 15, false)


## Mostly checks that the way back from jamu speed is fair.
func test_a_careful_rider_can_go_on_with_items(t) -> void:
	_ride_carefully(t, 10, true)


func _ride_carefully(t, rides: int, with_items: bool) -> void:
	for rng_seed in rides:
		var run := RunState.new(ChunkPicker.new(rng_seed))
		var stumbles := 0
		while run.speed.distance < 4000.0 and not run.finished:
			if not with_items:
				run.pickups = run.pickups.filter(func(item): return item.kind not in PowerUps.KINDS)
			_steer(run)
			for event in run.advance(1.0 / 60.0, run.slope_at(run.speed.distance)):
				if event.type in ["stumble", "helm_off"]:
					stumbles += 1
		t.ok(not run.finished, "seed %d ended at %d m" % [rng_seed, run.speed.distance])
		t.eq(stumbles, 0)
