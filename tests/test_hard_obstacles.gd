extends RefCounted
## Portals that move and vehicles that come out of side streets.

const K := ObstacleRules.Kind
const STEP := 1.0 / 60.0


func _special(kind: int, lane := 0, way := 1) -> Dictionary:
	var item := {"kind": kind, "lane": lane, "z": 40.0, "sudden": false}
	if kind in ObstacleRules.CROSSING:
		item.way = way
	else:
		item.moving = true
	return item


func _run(item: Dictionary, lane := 0) -> RunState:
	var run := RunState.new()
	run.obstacles = [item]
	run.motor.lane = lane
	run.motor.x = lane * Tuning.LANE_WIDTH
	return run


func test_only_the_right_move_passes_a_moving_portal(t) -> void:
	for kind in [K.PORTAL, K.PORTAL_LOW]:
		for move in ["jump", "duck", ""]:
			var run := _run(_special(kind))
			while run.speed.distance < 37.0:
				run.advance(STEP, 0)
			if move:
				run.motor.call(move)
			run.advance(0.8, 0)
			t.eq(run.finished, move != ("duck" if kind == K.PORTAL else "jump"))


func test_a_crossing_vehicle_hits_what_is_in_front_of_it(t) -> void:
	for lane in [-1, 0, 1]:
		var run := _run(_special(K.CROSSING_CAR), lane)
		run.advance(6.0, 0)
		t.eq(run.finished, lane != -1)
		run = _run(_special(K.CROSSING_MOTOR, 1), lane)
		run.advance(6.0, 0)
		t.eq(run.finished, lane == 1)


func test_helmet_and_jamu_work_on_them(t) -> void:
	for kind in [K.PORTAL_LOW, K.CROSSING_CAR, K.CROSSING_MOTOR]:
		for item in ["helm", "jamu"]:
			var run := _run(_special(kind))
			while run.speed.distance < 38.0:
				run.advance(STEP, 0)
			run.powers.take(item)
			var types := run.advance(0.5, 0).map(func(event): return event.type)
			t.ok("smash" in types and not run.finished)


func test_both_are_heard_once_and_in_time(t) -> void:
	for pair in [[K.PORTAL_LOW, "portal_rests", 1.0], [K.CROSSING_CAR, "horn", 1.6], [K.CROSSING_MOTOR, "horn_motor", 1.6]]:
		var run := _run(_special(pair[0]), -1)
		run.powers.take("jamu")
		run.powers.paused = true
		var heard := []
		while run.speed.distance < 39.0 and not run.finished:
			for event in run.advance(STEP, 0):
				if event.type == pair[1]:
					heard.append((40.0 - run.speed.distance) / run.speed.current_speed(0))
		t.eq(heard.size(), 1)
		t.near(heard[0], pair[2], 0.05)


func test_they_come_late_never_twice_in_a_row_and_more_often_later(t) -> void:
	var early := 0
	var late := 0
	var ids := {}
	for rng_seed in 40:
		var picker := ChunkPicker.new(rng_seed)
		var at := 20.0
		var was := false
		while at < 3200.0:
			var part := picker.next(at)
			var special: bool = part.chunk.has("from")
			t.ok(not (special and was))
			was = special
			if special and part.chunk.obstacles[0].kind not in ObstacleRules.THROWN:
				ids[part.chunk.id] = true
				t.ok(at >= (Tuning.CROSSING_FROM if part.chunk.has("crossing") else Tuning.MOVING_PORTAL_FROM))
				early += int(at >= 800.0 and at < 1600.0)
				late += int(at >= 2400.0)
			if part.chunk.has("crossing"):
				# Side streets are drawn on whole slabs, away from the lamps.
				t.near(fposmod(part.start_z + part.chunk.crossing, 15.0), 10.0)
			at = part.start_z + Tuning.CHUNK_LENGTH
	t.eq(ids.size(), 6)
	t.ok(late > early, "%d early, %d late" % [early, late])


func test_the_bar_rests_in_time_where_it_belongs(t) -> void:
	var node := ObstacleModels.build("portal_gerak")
	for kind in [K.PORTAL, K.PORTAL_LOW]:
		var item := _special(kind)
		var rest: float = ObstacleModels.BAR_UP if kind == K.PORTAL else ObstacleModels.BAR_DOWN
		var lowest := INF
		var highest := -INF
		var last := INF
		for i in 240:
			var time := 4.0 - i / 60.0
			ObstacleModels.move_bar(node, item, time)
			var y := (node.get_node("bar") as Node3D).position.y
			t.ok(last == INF or absf(y - last) < 0.08)
			last = y
			lowest = minf(lowest, y)
			highest = maxf(highest, y)
			if time <= Tuning.PORTAL_RESTS_AT:
				t.near(y, rest)
		t.near(lowest, ObstacleModels.BAR_DOWN, 0.02)
		t.near(highest, ObstacleModels.BAR_UP, 0.02)
	node.free()


func test_the_screen_shows_which_side_someone_comes_from(t) -> void:
	var alert := SideAlert.new()
	for way in [-1, 1]:
		var run := _run(_special(K.CROSSING_CAR, 0, way))
		alert.sync(run)
		t.eq(alert.side, 0)
		while run.speed.distance < 30.0:
			run.advance(STEP, 0)
		alert.sync(run)
		t.eq(alert.side, -way)
		run.speed.distance = 39.0
		alert.sync(run)
		t.eq(alert.side, 0)
	alert.free()


func test_side_streets_replace_the_houses(t) -> void:
	var game: Node = load("res://scenes/game.tscn").instantiate()
	game.save = SaveStore.new("user://test_hard_%d.json" % OS.get_process_id())
	Engine.get_main_loop().root.add_child(game)
	for setting in ["gang", "jalan"]:
		var run := RunState.new()
		run._parts[0].setting = setting
		run.crossings = [55.0, 100.0]
		run.obstacles = [_special(K.CROSSING_CAR)]
		game.go_to(game.Phase.RUNNING)
		game.run = run
		game._road.run = run
		game._draw_phase(0.0)
		for spot in [[-52.5, false], [-57.5, true], [-102.5, true], [-62.5, "none"]]:
			var shown := []
			for slab in game._road.find_children("*", "MeshInstance3D", false, false):
				if slab.visible and absf(slab.position.z - spot[0]) < 0.1:
					shown.append(slab)
			t.eq(shown.size(), 1)
			t.eq(shown[0].get_meta("street", "none"), spot[1])
	game.free()
