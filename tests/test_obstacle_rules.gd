extends RefCounted

const K := ObstacleRules.Kind
const O := ObstacleRules.Outcome
const P := LaneMotor.Pose


func _row(t, kind: int, riding: int, jumping: int, ducking: int, braking := false) -> void:
	t.eq(ObstacleRules.resolve(kind, P.RIDING, braking, false), riding)
	t.eq(ObstacleRules.resolve(kind, P.JUMPING, braking, false), jumping)
	t.eq(ObstacleRules.resolve(kind, P.DUCKING, braking, false), ducking)


func test_holes_must_be_jumped(t) -> void:
	_row(t, K.POTHOLE, O.STUMBLE, O.SAFE, O.STUMBLE)
	_row(t, K.PUDDLE_HOLE, O.STUMBLE, O.SAFE, O.STUMBLE)


func test_plain_puddle_only_splashes(t) -> void:
	_row(t, K.PUDDLE, O.SPLASH, O.SAFE, O.SPLASH)


func test_speed_bump_is_safe_when_braking(t) -> void:
	_row(t, K.SPEED_BUMP, O.STUMBLE, O.SAFE, O.STUMBLE)
	_row(t, K.SPEED_BUMP, O.SAFE, O.SAFE, O.SAFE, true)


func test_vehicles_crash_from_the_front_only(t) -> void:
	for kind in [K.ANGKOT, K.CAR]:
		_row(t, kind, O.CRASH, O.CRASH, O.CRASH)
		_row(t, kind, O.CRASH, O.CRASH, O.CRASH, true)
		for pose in [P.RIDING, P.JUMPING, P.DUCKING]:
			t.eq(ObstacleRules.resolve(kind, pose, false, true), O.STUMBLE)


func test_portal_must_be_ducked(t) -> void:
	_row(t, K.PORTAL, O.CRASH, O.CRASH, O.SAFE)


func test_sizes(t) -> void:
	t.near(ObstacleRules.length_of(K.POTHOLE), 1.5)
	t.near(ObstacleRules.length_of(K.PUDDLE), 1.5)
	t.near(ObstacleRules.length_of(K.PUDDLE_HOLE), 1.5)
	t.near(ObstacleRules.length_of(K.SPEED_BUMP), 0.6)
	t.near(ObstacleRules.length_of(K.ANGKOT), 4.5)
	t.near(ObstacleRules.length_of(K.CAR), 4.5)
	t.near(ObstacleRules.length_of(K.PORTAL), 0.3)
	for kind in K.values():
		t.eq(ObstacleRules.is_full_width(kind), kind in [K.SPEED_BUMP, K.PORTAL])
