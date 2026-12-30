extends RefCounted

const K := ObstacleRules.Kind
const STEP := 1.0 / 60.0


func _obstacle(kind: int, lane: int, z: float) -> Dictionary:
	return {"kind": kind, "lane": lane, "z": z, "sudden": false}


## A run that has just picked up the kite.
func _flying(obstacles := []) -> RunState:
	var run := RunState.new()
	run.obstacles = obstacles
	run.pickups = [{"kind": Flight.KIND, "lane": 0, "z": 1.0}]
	while not run.flight.is_on():
		run.advance(STEP, 0)
	return run


func _land(run: RunState) -> float:
	var time := 0.0
	while run.flight.is_on() and time < 30.0:
		run.advance(STEP, 0)
		time += STEP
	return time


func test_the_kite_lifts_the_rider_and_sets_them_down_again(t) -> void:
	var run := _flying()
	var last := 0.0
	var top := 0.0
	var time := 0.0
	while run.flight.is_on():
		run.advance(STEP, 0)
		time += STEP
		t.ok(absf(run.flight.height() - last) < 0.45)
		last = run.flight.height()
		top = maxf(top, last)
	t.near(top, Flight.HEIGHT)
	t.near(run.flight.height(), 0.0)
	t.ok(time > 5.5 and time < 7.5, "%.1f s" % time)


func test_nothing_on_the_road_reaches_the_flyer(t) -> void:
	var things := []
	for i in 8:
		things.append(_obstacle([K.PORTAL, K.CAR, K.POTHOLE, K.SPEED_BUMP][i % 4], 0, 4.0 + i * 6.0))
	var run := _flying(things)
	run.pickups.append({"kind": "helm", "lane": 0, "z": 30.0})
	run.pickups.append({"kind": "coin", "lane": 0, "z": 31.0})
	run.chase.gap = 3.0
	_land(run)
	t.ok(not run.finished and not run.powers.is_active("helm"))
	t.ok(not run.pickups.any(func(item): return item.has("taken") and not item.has("air")))
	t.near(run.chase.gap, Tuning.GAP_NORMAL)


func test_the_sky_is_full_of_coins_that_can_all_be_reached(t) -> void:
	for start: float in [1000.0, 1500.0, 3000.0]:
		var run := RunState.new()
		run.speed.distance = start
		run.pickups = [{"kind": Flight.KIND, "lane": 0, "z": start + 1.0}]
		run.advance(0.2, 0)
		var sky := run.pickups.filter(func(item): return item.has("air"))
		t.ok(sky.size() >= 24, "%d coins" % sky.size())
		t.ok(sky.any(func(item): return item.lane != sky[0].lane))
		while run.flight.is_on():
			var ahead := sky.filter(func(item): return item.z > run.speed.distance)
			if not ahead.is_empty() and ahead[0].lane != run.motor.lane:
				run.motor.move(signi(ahead[0].lane - run.motor.lane))
			run.advance(STEP, 0)
		t.eq(run.coins, sky.size())


func test_sky_coins_are_out_of_reach_from_the_road(t) -> void:
	var run := RunState.new()
	run.pickups = [{"kind": "coin", "lane": 0, "z": 1.0, "air": true}]
	run.advance(0.3, 0)
	t.eq(run.coins, 0)


func test_the_landing_is_clear(t) -> void:
	var things := []
	for i in 60:
		things.append(_obstacle(K.CAR, 0, 10.0 + i * 5.0))
	var run := _flying(things)
	_land(run)
	var speed := run.speed.current_speed(0)
	run.advance(Flight.CLEAR_AFTER - 0.2, 0)
	t.ok(not run.finished)
	t.ok(run.obstacles.any(func(item): return item.z > run.speed.distance + speed))


func test_new_road_keeps_the_landing_clear(t) -> void:
	for rng_seed in 10:
		var run := RunState.new(ChunkPicker.new(rng_seed))
		run.speed.distance = 1500.0
		run.flight.start(1500.0, 22.0)
		run.advance(STEP, 0)
		var spot := run.flight.landing_strip()
		while run.filled_to() < spot.y + 50.0:
			run.advance(0.2, 0)
		for item in run.obstacles:
			t.ok(item.z > spot.y or item.z + ObstacleRules.length_of(item.kind) < spot.x)


func test_other_items_wait_until_the_landing(t) -> void:
	var run := _flying()
	for kind: String in PowerUps.TIMES:
		run.powers.take(kind)
	run.advance(1.5, 0)
	t.near(run.powers.boost(), 1.0)
	_land(run)
	for kind: String in PowerUps.TIMES:
		t.ok(run.powers.left(kind) > 0.98, kind)
	run.advance(0.5, 0)
	t.near(run.powers.boost(), PowerUps.JAMU_SPEED)


func test_no_jumping_or_ducking_in_the_air(t) -> void:
	var run := _flying()
	run.motor.jump()
	t.eq(run.motor.pose, LaneMotor.Pose.RIDING)
	run.motor.duck()
	t.eq(run.motor.pose, LaneMotor.Pose.RIDING)
	run.motor.move(1)
	t.eq(run.motor.lane, 1)
	_land(run)
	run.motor.jump()
	t.eq(run.motor.pose, LaneMotor.Pose.JUMPING)


func test_a_kite_waits_every_kilometre_with_room_to_take_off(t) -> void:
	for rng_seed in 40:
		var picker := ChunkPicker.new(rng_seed)
		var at := Tuning.LEAD_IN
		var kites: Array = []
		var others: Array = []
		var things: Array = []
		while at < 5500.0:
			var part := picker.next(at)
			for item in part.chunk.pickups:
				if item.kind == Flight.KIND:
					kites.append({"z": item.z + part.start_z, "lane": item.lane})
				elif item.kind != "coin":
					others.append(item.z + part.start_z)
			for item in part.chunk.obstacles:
				things.append({"z": item.z + part.start_z, "lane": item.lane, "kind": item.kind})
			at = part.start_z + Tuning.CHUNK_LENGTH
		t.eq(kites.size(), 5)
		for i in kites.size():
			var kite: Dictionary = kites[i]
			t.ok(absf(kite.z - 1000.0 * (i + 1)) < 200.0, "seed %d: kite at %d m" % [rng_seed, kite.z])
			for z: float in others:
				t.ok(z < kite.z or z > kite.z + 177.0, "seed %d: item at %d m under the kite of %d m" % [rng_seed, z, kite.z])
			for item in things:
				if item.lane == kite.lane or ObstacleRules.is_full_width(item.kind):
					t.ok(item.z < kite.z or item.z >= kite.z + ChunkPicker.TAKE_OFF_ROOM, "seed %d" % rng_seed)


func _open_running() -> Node:
	var game: Node = load("res://scenes/game.tscn").instantiate()
	game.save = SaveStore.new("user://test_flight_%d.json" % OS.get_process_id())
	game.save.tutorial_seen = true
	Engine.get_main_loop().root.add_child(game)
	game.go_to(game.Phase.RUNNING)
	return game


func test_bejo_flies_while_the_bike_rolls_on_and_gets_it_back(t) -> void:
	var game := _open_running()
	var player: PlayerView = game._stage.player
	game.run = RunState.new()
	game._road.run = game.run
	game.run.obstacles = [_obstacle(K.CAR, 0, 45.0)]
	game.run.pickups = [{"kind": Flight.KIND, "lane": 0, "z": 1.0}]
	var closest := INF
	var bejo_was := player.bejo.global_position
	var bike_was := player.bike.global_position
	var shown := false
	while not game.run.flight.is_on():
		game._process(STEP)
		bejo_was = player.bejo.global_position
		bike_was = player.bike.global_position
	while game.run.flight.is_on():
		game._process(STEP)
		t.ok(player.bejo.global_position.distance_to(bejo_was) < 0.6)
		t.ok(player.bike.global_position.distance_to(bike_was) < 0.6)
		bejo_was = player.bejo.global_position
		bike_was = player.bike.global_position
		var place := -player.bike.global_position.z
		if place > 44.0 and place < 49.0:
			closest = minf(closest, absf(player.bike.global_position.x))
		if game.run.flight.height() > Flight.HEIGHT - 0.01:
			t.ok(player.bejo.global_position.y > Flight.HEIGHT - 0.5)
			t.ok(player.bike.global_position.y < 1.0)
			shown = shown or player.kite.visible
	t.ok(shown)
	t.ok(closest > 1.0, "the bike passed the car at %.1f m" % closest)
	game._process(STEP)
	t.ok(player.bejo.position.is_equal_approx(PlayerView.RIDER_SEAT))
	t.near(player.bike.global_position.x, game.run.motor.x)
	t.ok(not player.kite.visible)
	game.free()


func test_leaving_in_mid_air_puts_everything_back(t) -> void:
	var game := _open_running()
	game.run.flight.start(game.run.speed.distance, 10.0)
	for i in 90:
		game._process(STEP)
	t.ok(game.run.flight.height() > 5.0)
	game.go_to(game.Phase.TITLE)
	var player: PlayerView = game._stage.player
	t.ok(player._tilt.transform.is_equal_approx(Transform3D()))
	t.ok(player.bejo.position.is_equal_approx(PlayerView.RIDER_SEAT))
	t.ok(not player.kite.visible)
	game.free()


func test_sparks_fly_where_bejo_is(t) -> void:
	var player := PlayerView.new()
	Engine.get_main_loop().root.add_child(player)
	player.position.x = 2.0
	player.extras.sparkle()
	t.near(player.extras._sparkles[0].global_position.x, 2.0)
	player.free()
