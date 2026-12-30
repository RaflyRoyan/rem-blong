extends RefCounted

const K := ObstacleRules.Kind


func _run(obstacles: Array, taken := "") -> RunState:
	var run := RunState.new()
	run.obstacles = obstacles
	if taken:
		run.powers.take(taken)
	return run


func _obstacle(kind: int, lane: int, z: float) -> Dictionary:
	return {"kind": kind, "lane": lane, "z": z, "sudden": false}


func _types(events: Array) -> Array:
	return events.map(func(event): return event.type)


func test_items_start_as_soon_as_they_are_picked_up(t) -> void:
	for kind: String in PowerUps.KINDS:
		var run := _run([])
		run.pickups = [{"kind": kind, "lane": 0, "z": 1.0}]
		t.ok(not run.powers.is_active(kind))
		t.eq(_types(run.advance(0.2, 0)), [kind])
		t.ok(run.powers.is_active(kind), kind)


func test_timed_items_run_out_and_refill_without_adding_up(t) -> void:
	for kind: String in PowerUps.TIMES:
		var powers := PowerUps.new()
		powers.take(kind)
		t.near(powers.left(kind), 1.0)
		powers.advance(PowerUps.TIMES[kind] / 2.0)
		t.near(powers.left(kind), 0.5)
		powers.take(kind)
		t.near(powers.left(kind), 1.0)
		powers.advance(PowerUps.TIMES[kind] + 0.01)
		t.ok(not powers.is_active(kind))


func test_helmet_saves_the_rider_once(t) -> void:
	for kind in [K.PORTAL, K.CAR, K.POTHOLE]:
		var run := _run([_obstacle(kind, 0, 3.0), _obstacle(K.PORTAL, 0, 40.0)], "helm")
		var events := _types(run.advance(1.0, 0))
		t.ok("helm_off" in events and not run.finished)
		t.ok(not run.powers.is_active("helm"))
		t.near(run.chase.gap, Tuning.GAP_NORMAL)
		run.advance(4.0, 0)
		t.eq(run.finish_reason, "crash")


func test_helmet_on_a_side_hit_still_bounces_back(t) -> void:
	var run := _run([_obstacle(K.ANGKOT, 1, 1.0)], "helm")
	run.advance(0.2, 0)
	run.motor.move(1)
	t.eq(_types(run.advance(0.2, 0)), ["helm_off"])
	t.eq(run.motor.lane, 0)


func test_magnet_takes_coins_from_every_lane_but_nothing_else(t) -> void:
	var run := _run([], "magnet")
	for lane in [-1, 0, 1]:
		run.pickups.append({"kind": "coin", "lane": lane, "z": 3.0})
	run.pickups.append({"kind": "helm", "lane": 1, "z": 3.0})
	run.advance(1.0, 0)
	t.eq(run.coins, 3)
	t.ok(not run.pickups[-1].has("taken"))


func test_snacks_send_the_crowd_back_and_make_stumbles_free(t) -> void:
	var run := _run([_obstacle(K.POTHOLE, 0, 5.0), _obstacle(K.POTHOLE, 0, 12.0)])
	run.chase.gap = 3.0
	run.powers.take("gorengan")
	var events := _types(run.advance(2.0, 0))
	t.eq(events, ["stumble", "stumble"])
	t.near(run.chase.gap, Tuning.GAP_NORMAL)
	t.ok(not run.finished)


func test_jamu_is_fast_and_knocks_things_away(t) -> void:
	var run := _run([_obstacle(K.CAR, 0, 10.0), _obstacle(K.SPEED_BUMP, 0, 20.0), _obstacle(K.PORTAL, 0, 30.0)], "jamu")
	var events := _types(run.advance(3.0, 0))
	t.eq(events.filter(func(type): return type != "horn"), ["smash", "smash"])
	t.ok(run.speed.distance > 3.0 * Tuning.START_SPEED * 1.35)
	# The crowd should not swerve around what is gone.
	t.ok(run.obstacles.all(func(item): return item.kind == K.SPEED_BUMP))


func test_jamu_protects_a_moment_after_the_speed_is_back(t) -> void:
	var powers := PowerUps.new()
	powers.take("jamu")
	powers.advance(PowerUps.TIMES.jamu + 0.01)
	t.near(powers.boost(), 1.0)
	t.ok(powers.is_safe())
	powers.advance(PowerUps.GRACE)
	t.ok(not powers.is_safe())


func test_boost_never_jumps(t) -> void:
	var powers := PowerUps.new()
	powers.take("jamu")
	var last := 1.0
	for i in 300:
		powers.advance(1.0 / 60.0)
		t.ok(absf(powers.boost() - last) < 0.06)
		last = powers.boost()


func _placed_items(rng_seed: int, first := []) -> Array:
	var picker := ChunkPicker.new(rng_seed, first)
	var found: Array = []
	var at := Tuning.LEAD_IN
	while at < 4000.0:
		var part := picker.next(at)
		for item in part.chunk.pickups:
			if item.kind in PowerUps.KINDS:
				found.append({"kind": item.kind, "z": item.z + part.start_z, "lane": item.lane})
				for other in part.chunk.obstacles:
					if other.lane == item.lane or ObstacleRules.is_full_width(other.kind):
						if absf(other.z - item.z) < 5.0:
							found.append({"kind": "in the way", "z": 0.0, "lane": 0})
		at = part.start_z + Tuning.CHUNK_LENGTH
	return found


func test_items_appear_regularly_and_never_twice_in_a_row(t) -> void:
	var seen := {}
	for rng_seed in 20:
		t.ok(absf(_placed_items(rng_seed)[1].z - _placed_items(rng_seed)[0].z - Tuning.POWER_UP_EVERY) < 150.0)
		var items := _placed_items(rng_seed)
		t.ok(items.size() >= 7 and items.size() <= 8, "seed %d: %d items" % [rng_seed, items.size()])
		for i in items.size():
			seen[items[i].kind] = true
			t.ok(i == 0 or items[i].kind != items[i - 1].kind)
	t.eq(seen.size(), PowerUps.KINDS.size())


func test_the_helmet_presses_the_hair_flat(t) -> void:
	var player := PlayerView.new()
	Engine.get_main_loop().root.add_child(player)
	var powers := PowerUps.new()
	powers.take("helm")
	player.extras.sync(powers, 0.1)
	t.ok(player.bejo._scalp.visible and not player.bejo._hair.visible)
	powers.use_helmet()
	player.extras.sync(powers, 0.1)
	t.ok(player.bejo._hair.visible and not player.bejo._scalp.visible)
	player.free()


func test_the_tutorial_has_no_items(t) -> void:
	var lesson := ChunkLibrary.tutorial()
	for rng_seed in 10:
		var first: float = _placed_items(rng_seed, ChunkLibrary.tutorial())[0].z
		t.ok(first > Tuning.LEAD_IN + lesson.size() * Tuning.CHUNK_LENGTH)
