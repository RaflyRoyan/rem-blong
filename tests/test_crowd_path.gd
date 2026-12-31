extends RefCounted

const K := ObstacleRules.Kind


func _item(kind: int, lane: int, z: float) -> Dictionary:
	return {"kind": kind, "lane": lane, "z": z, "sudden": false}


func _spots(gap: float) -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for i in Cast.WARGA.size():
		var spot := ChaserView.spot(i, gap)
		spots.append(Vector2(spot.x, spot.z))
	return spots


## Runs the crowd over a road and counts the frames someone is inside a vehicle.
func _hits(road: Array, length: float, gap: float, frame: float) -> int:
	var path := CrowdPath.new(_spots(gap))
	var model := SpeedModel.new()
	var hits := 0
	var first := 0
	while model.distance < length:
		var speed := model.current_speed(0)
		model.advance(frame, 0)
		while first < road.size() and road[first].z < model.distance - 15.0:
			first += 1
		var near: Array = []
		for i in range(first, road.size()):
			if road[i].z > model.distance + 60.0:
				break
			near.append(road[i])
		var spots := _spots(gap)
		path.advance(frame, model.distance, speed, near, spots)
		for item in near:
			if item.kind != K.CAR and item.kind != K.ANGKOT:
				continue
			for i in spots.size():
				var along: float = model.distance - spots[i].y - item.z
				if along > -0.2 and along < 4.7 and absf(path.xs[i] - item.lane * Tuning.LANE_WIDTH) < 1.1:
					hits += 1
	return hits


func test_nobody_runs_through_a_vehicle(t) -> void:
	for rng_seed in 12:
		var picker := ChunkPicker.new(rng_seed)
		var road: Array = []
		var at := 20.0
		while at < 3700.0:
			var part := picker.next(at)
			for item: Dictionary in part.chunk.obstacles:
				var copy := item.duplicate()
				copy.z += part.start_z
				road.append(copy)
			at = part.start_z + Tuning.CHUNK_LENGTH
		road.sort_custom(func(a, b): return a.z < b.z)
		for gap: float in [4.0, 12.0]:
			t.eq(_hits(road, 3600.0, gap, 1.0 / 30.0), 0)


func test_the_crowd_returns_after_a_vehicle_and_keeps_apart(t) -> void:
	var spots := _spots(4.0)
	var path := CrowdPath.new(spots)
	var cars := [_item(K.CAR, 0, 20.0), _item(K.ANGKOT, -1, 20.0)]
	for i in 60:
		path.advance(1.0 / 30.0, 25.0, 10.0, cars, spots)
	for i in 4:
		t.ok(path.xs[i] > 1.1)
		for j in i:
			t.ok(absf(path.xs[i] - path.xs[j]) > 0.4)
	for i in 60:
		path.advance(1.0 / 30.0, 40.0, 10.0, cars, spots)
	for i in 4:
		t.near(path.xs[i], spots[i].x)


func test_they_duck_only_at_a_portal(t) -> void:
	var road := [_item(K.PORTAL, 0, 50.0)]
	t.near(CrowdPath.duck(road, 40.0, 10.0), 0.0)
	t.near(CrowdPath.duck(road, 49.6, 10.0), 1.0)
	t.near(CrowdPath.duck(road, 50.6, 10.0), 1.0)
	t.near(CrowdPath.duck(road, 60.0, 10.0), 0.0)
	t.near(CrowdPath.duck([_item(K.CAR, 0, 50.0)], 50.0, 10.0), 0.0)


func test_they_hop_over_holes_in_their_way(t) -> void:
	var hole := [_item(K.POTHOLE, 1, 50.0)]
	t.ok(CrowdPath.hop(hole, 50.0, 2.0, 10.0) > 0.3)
	t.ok(CrowdPath.hop(hole, 51.5, 2.0, 10.0) > 0.3)
	t.near(CrowdPath.hop(hole, 50.5, -1.0, 10.0), 0.0)
	t.near(CrowdPath.hop(hole, 40.0, 2.0, 10.0), 0.0)
	t.ok(CrowdPath.hop([_item(K.SPEED_BUMP, 0, 50.0)], 50.3, -1.5, 22.0) > 0.3)


func test_a_ducking_neighbour_fits_under_the_portal(t) -> void:
	# The bar hangs 1.77 m above the road.
	for i in Cast.WARGA.size():
		var person := Cast.warga(i)
		for step in 12:
			person.run(step * 0.05, true)
			person.crouch(1.0)
			t.ok(_top(person, Transform3D(Basis.from_scale(person.scale), person.position)) < 1.75, "neighbour %d is %.2f m tall" % [i, _top(person, Transform3D(Basis.from_scale(person.scale), person.position))])
		person.free()


func _top(node: Node3D, at: Transform3D) -> float:
	var top := -INF
	if node is MeshInstance3D and node.visible:
		for vertex: Vector3 in node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			top = maxf(top, (at * vertex).y)
	for child: Node3D in node.get_children():
		if child.visible:
			top = maxf(top, _top(child, at * child.transform))
	return top
