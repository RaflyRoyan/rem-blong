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
