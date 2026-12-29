extends RefCounted


func test_move_takes_a_quarter_second(t) -> void:
	var motor := LaneMotor.new()
	motor.move(1)
	motor.advance(0.125)
	t.near(motor.x, 1.0)
	motor.advance(0.125)
	t.near(motor.x, 2.0)
	t.eq(motor.occupied_lane(), 1)


func test_two_quick_moves_cross_two_lanes(t) -> void:
	var motor := LaneMotor.new()
	motor.move(-1)
	motor.advance(0.25)
	motor.move(1)
	motor.move(1)
	motor.advance(0.5)
	t.eq(motor.lane, 1)
	t.near(motor.x, 2.0)


func test_move_past_the_edge_does_nothing(t) -> void:
	var motor := LaneMotor.new()
	motor.move(1)
	motor.advance(0.25)
	motor.move(1)
	motor.advance(0.1)
	t.eq(motor.lane, 1)
	t.near(motor.x, 2.0)


func test_jump_rises_and_lands(t) -> void:
	var motor := LaneMotor.new()
	motor.jump()
	motor.advance(0.3)
	t.eq(motor.pose, LaneMotor.Pose.JUMPING)
	t.ok(motor.height > 0.5)
	motor.advance(0.3)
	t.eq(motor.pose, LaneMotor.Pose.RIDING)
	t.near(motor.height, 0.0)


func test_lane_change_works_in_the_air(t) -> void:
	var motor := LaneMotor.new()
	motor.jump()
	motor.move(-1)
	motor.advance(0.25)
	t.near(motor.x, -2.0)
	t.eq(motor.pose, LaneMotor.Pose.JUMPING)


func test_duck_cancels_a_jump(t) -> void:
	var motor := LaneMotor.new()
	motor.jump()
	motor.advance(0.2)
	motor.duck()
	t.eq(motor.pose, LaneMotor.Pose.DUCKING)
	t.near(motor.height, 0.0)
	motor.advance(0.6)
	t.eq(motor.pose, LaneMotor.Pose.RIDING)


func test_jump_cancels_a_duck(t) -> void:
	var motor := LaneMotor.new()
	motor.duck()
	motor.jump()
	t.eq(motor.pose, LaneMotor.Pose.JUMPING)


func test_bounce_back_returns_to_the_lane_left(t) -> void:
	var motor := LaneMotor.new()
	motor.move(1)
	motor.advance(0.2)
	motor.bounce_back()
	motor.advance(0.25)
	t.eq(motor.lane, 0)
	t.near(motor.x, 0.0)


func test_bounce_during_a_double_move_avoids_the_blocked_lane(t) -> void:
	var motor := LaneMotor.new()
	motor.move(-1)
	motor.advance(0.25)
	motor.move(1)
	motor.move(1)
	motor.advance(0.2)
	t.eq(motor.occupied_lane(), 0)
	motor.bounce_back()
	t.eq(motor.lane, -1)
