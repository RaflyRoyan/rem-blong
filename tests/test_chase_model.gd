extends RefCounted


func test_first_stumble_brings_chasers_close(t) -> void:
	var chase := ChaseModel.new()
	t.near(chase.gap, 12.0)
	t.ok(not chase.stumble())
	t.near(chase.gap, 4.0)


func test_second_stumble_within_four_seconds_is_caught(t) -> void:
	var chase := ChaseModel.new()
	chase.stumble()
	chase.advance(3.9, false)
	t.ok(chase.stumble())


func test_second_stumble_after_four_seconds_survives(t) -> void:
	var chase := ChaseModel.new()
	chase.stumble()
	chase.advance(4.1, false)
	t.ok(not chase.stumble())


func test_gap_recovers_and_stops_at_normal(t) -> void:
	var chase := ChaseModel.new()
	chase.stumble()
	chase.advance(8.0, false)
	t.near(chase.gap, 12.0)
	chase.advance(5.0, false)
	t.near(chase.gap, 12.0)


func test_climbing_never_goes_below_the_floor(t) -> void:
	var chase := ChaseModel.new()
	chase.advance(10.0, true)
	t.near(chase.gap, 9.0)


func test_climbing_when_close_only_stops_recovery(t) -> void:
	var chase := ChaseModel.new()
	chase.stumble()
	chase.advance(5.0, true)
	t.near(chase.gap, 4.0)


func test_the_crowd_forgives_less_and_less(t) -> void:
	var chase := ChaseModel.new()
	var gained: Array = []
	for distance: float in [0.0, 500.0, 1500.0, 2500.0, 9000.0]:
		chase.move_to(distance)
		chase.gap = 4.0
		chase.advance(2.0, false)
		gained.append(snappedf(chase.gap - 4.0, 0.01))
	t.eq(gained, [2.0, 2.0, 1.5, 1.0, 1.0])
