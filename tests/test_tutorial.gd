extends RefCounted

const G := GestureReader.Gesture


## Rides the first road, answering each hint after some seconds of real time.
func _ride(reaction: float) -> Dictionary:
	var run := RunState.new(ChunkPicker.new(3, ChunkLibrary.tutorial()))
	var tutorial := Tutorial.new()
	var seen: Array = []
	var waited := 0.0
	var stumbles := 0
	while not run.finished and not tutorial.is_over(run) and run.speed.distance < 400.0:
		var hint := tutorial.hint(run)
		if hint == G.NONE:
			waited = 0.0
		else:
			if seen.is_empty() or seen[-1] != hint:
				seen.append(hint)
			waited += 1.0 / 60.0
			if waited >= reaction:
				match hint:
					G.RIGHT:
						run.motor.move(1)
					G.UP:
						run.motor.jump()
					G.DOWN:
						run.motor.duck()
				waited = 0.0
		for event in run.advance(tutorial.time_scale(run) / 60.0, run.slope_at(run.speed.distance)):
			if event.type == "stumble":
				stumbles += 1
	return {"run": run, "seen": seen, "stumbles": stumbles, "over": tutorial.is_over(run)}


func test_answering_each_hint_gets_a_beginner_through(t) -> void:
	for reaction in [0.1, 0.8, 2.0, 3.0]:
		var ride := _ride(reaction)
		t.ok(ride.over and not ride.run.finished, "stopped at %d m after %.1f s" % [ride.run.speed.distance, reaction])
		t.eq(ride.stumbles, 0)
		t.eq(ride.seen, [G.RIGHT, G.UP, G.DOWN])


func test_ignoring_the_first_hint_ends_the_run(t) -> void:
	var ride := _ride(INF)
	t.ok(ride.run.finished and not ride.over)
	t.eq(ride.seen, [G.RIGHT])


func test_time_only_slows_down_for_a_hint_that_is_needed_now(t) -> void:
	var run := RunState.new(ChunkPicker.new(3, ChunkLibrary.tutorial()))
	var tutorial := Tutorial.new()
	t.near(tutorial.time_scale(run), 1.0)
	while tutorial.hint(run) == G.NONE:
		run.advance(1.0 / 60.0, 0)
	t.near(tutorial.time_scale(run), Tuning.TUTORIAL_SLOWDOWN)
	run.motor.move(-1)
	t.near(tutorial.time_scale(run), 1.0)


func test_crashing_into_the_last_lesson_does_not_finish_it(t) -> void:
	var run := RunState.new()
	var tutorial := Tutorial.new()
	run.obstacles = [{"kind": ObstacleRules.Kind.PORTAL, "lane": 0, "z": 2.0, "sudden": false}]
	run.advance(1.0, 0)
	t.ok(run.finished and not tutorial.is_over(run))
