extends RefCounted

const K := ObstacleRules.Kind
const O := ObstacleRules.Outcome
const P := LaneMotor.Pose


func _row(t, kind: int, riding: int, jumping: int, ducking: int) -> void:
	t.eq(ObstacleRules.resolve(kind, P.RIDING, false), riding)
	t.eq(ObstacleRules.resolve(kind, P.JUMPING, false), jumping)
	t.eq(ObstacleRules.resolve(kind, P.DUCKING, false), ducking)


func test_holes_must_be_jumped(t) -> void:
	_row(t, K.POTHOLE, O.STUMBLE, O.SAFE, O.STUMBLE)
	_row(t, K.PUDDLE_HOLE, O.STUMBLE, O.SAFE, O.STUMBLE)


func test_plain_puddle_only_splashes(t) -> void:
	_row(t, K.PUDDLE, O.SPLASH, O.SAFE, O.SPLASH)


func test_speed_bump_must_be_jumped(t) -> void:
	_row(t, K.SPEED_BUMP, O.STUMBLE, O.SAFE, O.STUMBLE)


func test_vehicles_crash_from_the_front_only(t) -> void:
	for kind in [K.ANGKOT, K.CAR]:
		_row(t, kind, O.CRASH, O.CRASH, O.CRASH)
		for pose in [P.RIDING, P.JUMPING, P.DUCKING]:
			t.eq(ObstacleRules.resolve(kind, pose, true), O.STUMBLE)


func test_portal_must_be_ducked(t) -> void:
	_row(t, K.PORTAL, O.CRASH, O.CRASH, O.SAFE)


func test_a_low_portal_must_be_jumped(t) -> void:
	_row(t, K.PORTAL_LOW, O.CRASH, O.SAFE, O.CRASH)


func test_the_lane_behind_a_crossing_vehicle_is_always_free(t) -> void:
	for way in [-1, 1]:
		var car := {"kind": K.CROSSING_CAR, "lane": 0, "z": 0.0, "way": way}
		t.eq([-1, 0, 1].filter(func(lane): return not ObstacleRules.covers(car, lane)), [-way])
		# It really is where it is said to be, for as long as the rider passes.
		for time in [0.0, -0.1, -0.2]:
			var x := ObstacleRules.crossing_x(car, time)
			t.ok(absf(x + way * Tuning.LANE_WIDTH) > 2.25 + 0.35)
		for time in [0.0, -0.08]:
			t.ok(absf(ObstacleRules.crossing_x(car, time)) < 2.25)
		t.ok(ObstacleRules.crossing_x(car, 1.6) * way < -8.0)


func test_sizes(t) -> void:
	t.near(ObstacleRules.length_of(K.POTHOLE), 1.5)
	t.near(ObstacleRules.length_of(K.PUDDLE), 1.5)
	t.near(ObstacleRules.length_of(K.PUDDLE_HOLE), 1.5)
	t.near(ObstacleRules.length_of(K.SPEED_BUMP), 0.6)
	t.near(ObstacleRules.length_of(K.ANGKOT), 4.5)
	t.near(ObstacleRules.length_of(K.CAR), 4.5)
	t.near(ObstacleRules.length_of(K.PORTAL), 0.3)
	for kind in K.values():
		t.eq(ObstacleRules.is_full_width(kind), kind in [K.SPEED_BUMP, K.PORTAL, K.PORTAL_LOW])
