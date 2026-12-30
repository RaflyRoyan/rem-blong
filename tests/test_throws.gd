extends RefCounted
## Neighbours beside the alley who throw things at the rider.

const K := ObstacleRules.Kind
const O := ObstacleRules.Outcome
const P := LaneMotor.Pose
const STEP := 1.0 / 60.0


func _thrown(kind: int, z := 40.0, way := 1) -> Dictionary:
	return {"kind": kind, "lane": 0, "z": z, "sudden": false, "way": way}


func _run(items: Array, lane := 0) -> RunState:
	var run := RunState.new()
	run.obstacles = items
	run.motor.lane = lane
	run.motor.x = lane * Tuning.LANE_WIDTH
	return run


## Rides until the item is this many seconds away.
func _ride_to(run: RunState, item: Dictionary, seconds: float) -> Array:
	var types := []
	while (item.z - run.speed.distance) / run.speed.current_speed(0) > seconds:
		types += run.advance(STEP, 0).map(func(event): return event.type)
	return types


func test_each_is_avoided_in_its_own_way(t) -> void:
	for row in [[K.THROWN_SANDAL, O.STUMBLE, O.SAFE], [K.THROWN_WATER, O.STUMBLE, O.STUMBLE], [K.THROWN_POT, O.SAFE, O.STUMBLE]]:
		t.eq(ObstacleRules.resolve(row[0], P.RIDING, false), O.STUMBLE)
		t.eq(ObstacleRules.resolve(row[0], P.JUMPING, false), row[1])
		t.eq(ObstacleRules.resolve(row[0], P.DUCKING, false), row[2])


func test_they_aim_at_the_rider_and_then_do_not_follow(t) -> void:
	for kind in ObstacleRules.THROWN:
		for lane in [-1, 0, 1]:
			var item := _thrown(kind)
			var run := _run([item], lane)
			_ride_to(run, item, 0.0)
			run.advance(0.1, 0)
			t.eq(item.lane, lane)
			t.ok(run.chase.gap < 6.0 and not run.finished)
			# Even a late move is enough.
			item = _thrown(kind)
			run = _run([item], lane)
			_ride_to(run, item, 0.4)
			run.motor.move(1 if lane < 1 else -1)
			run.advance(1.0, 0)
			t.near(run.chase.gap, Tuning.GAP_NORMAL)


func test_the_shout_and_the_throw_are_heard_once_in_time(t) -> void:
	for kind in ObstacleRules.THROWN:
		var item := _thrown(kind)
		var run := _run([item])
		var heard := {}
		while run.speed.distance < 39.0:
			for event in run.advance(STEP, 0):
				t.ok(not heard.has(event.type))
				heard[event.type] = (40.0 - run.speed.distance) / run.speed.current_speed(0)
		var sounds: Array = RunState.THROW_SOUNDS[kind]
		t.eq(heard.keys(), sounds)
		t.near(heard[sounds[0]], Tuning.SHOUT_TIME, 0.05)
		t.near(heard[sounds[1]], Tuning.THROW_TIME, 0.05)


func test_helmet_and_jamu_stop_them(t) -> void:
	for kind in ObstacleRules.THROWN:
		for power in ["helm", "jamu"]:
			var item := _thrown(kind)
			var run := _run([item])
			_ride_to(run, item, 0.3)
			run.powers.take(power)
			var types := run.advance(0.5, 0).map(func(event): return event.type)
			t.ok(("helm_off" if power == "helm" else "bounced") in types and "stumble" not in types)
			t.near(run.chase.gap, Tuning.GAP_NORMAL)


func test_nobody_throws_at_a_kite(t) -> void:
	var item := _thrown(K.THROWN_POT, 60.0)
	var run := _run([item])
	run.flight.start(0.0, 20.0)
	run.motor.flying = true
	while run.speed.distance < 62.0:
		t.eq(run.advance(STEP, 0), [])
	t.ok(not item.has("heard"))


func test_they_stand_only_in_the_alley_and_two_only_later(t) -> void:
	var ids := {}
	for rng_seed in 60:
		var picker := ChunkPicker.new(rng_seed)
		var at := 20.0
		while at < 3200.0:
			var part := picker.next(at)
			var items: Array = part.chunk.obstacles.filter(func(item): return item.kind in ObstacleRules.THROWN)
			if not items.is_empty():
				ids[part.chunk.id] = true
				t.eq(part.chunk.setting, "gang")
				t.ok(at >= (Tuning.CROWDED_FROM if items.size() > 1 else Tuning.THROWS_FROM))
				if items.size() > 1:
					t.eq(items[0].way, -items[1].way)
			at = part.start_z + Tuning.CHUNK_LENGTH
	t.eq(ids.size(), 4)


func test_the_thrown_thing_leaves_a_hand_and_reaches_the_lane(t) -> void:
	for kind in ObstacleRules.THROWN:
		for way in [-1, 1]:
			for lane in [-1, 0, 1]:
				var item := _thrown(kind, 40.0, way)
				item.lane = lane
				item.heard = true
				var from := ThrowerModel.spot(item, Tuning.THROW_TIME)
				t.ok(from.x * way < -2.5 and from.y > 0.8)
				t.near(ThrowerModel.spot(item, 0.0).x, lane * Tuning.LANE_WIDTH)
				var last := from
				for i in 100:
					var at := ThrowerModel.spot(item, Tuning.THROW_TIME - i * 0.02)
					t.ok(at.y >= 0.0 and at.distance_to(last) < 0.5)
					last = at


func test_the_neighbour_holds_it_until_the_throw(t) -> void:
	for kind in ObstacleRules.THROWN:
		var item := _thrown(kind)
		var node := ObstacleModels.build(ObstacleModels.name_of(item))
		ObstacleModels.move(node, item, 1.5)
		t.ok(not node.get_node("thing").visible)
		item.heard = true
		ObstacleModels.move(node, item, 0.6)
		t.ok(node.get_node("thing").visible)
		node.free()


func test_the_crowd_jumps_over_a_pot_but_not_one_still_held(t) -> void:
	var item := _thrown(K.THROWN_POT)
	t.near(CrowdPath.hop([item], 40.3, 0.0, 15.0), 0.0)
	item.heard = true
	t.ok(CrowdPath.hop([item], 40.3, 0.0, 15.0) > 0.4)


func test_water_soaks_bejo_for_a_moment(t) -> void:
	var game: Node = load("res://scenes/game.tscn").instantiate()
	game.save = SaveStore.new("user://test_throws_%d.json" % OS.get_process_id())
	game.save.tutorial_seen = true
	Engine.get_main_loop().root.add_child(game)
	game.go_to(game.Phase.RUNNING)
	var run := _run([_thrown(K.THROWN_WATER, 2.0)])
	game.run = run
	game._road.run = run
	var sounds := []
	game._audio.played.connect(func(sound): sounds.append(sound))
	for i in 20:
		game._process(STEP)
	t.ok("splash" in sounds and "stumble" in sounds)
	t.ok(game._stage.player.extras.is_wet())
	for i in 240:
		game._process(STEP)
	t.ok(not game._stage.player.extras.is_wet())
	game.free()
	DirAccess.remove_absolute("user://test_throws_%d.json" % OS.get_process_id())
