extends RefCounted


func test_the_road_and_the_camera_stay_clear(t) -> void:
	for index in RoadView.SLAB_COUNT:
		var faces := Scenery.gang(index).build().mesh.get_faces()
		var blocked := 0
		for i in range(0, faces.size(), 3):
			var middle := (faces[i] + faces[i + 1] + faces[i + 2]) / 3.0
			for corner: Vector3 in [faces[i], faces[i + 1], faces[i + 2], middle]:
				if absf(corner.x) < 3.1 and corner.y > 0.05 and corner.y < Scenery.CLEAR_HEIGHT:
					blocked += 1
		t.eq(blocked, 0)


func test_slabs_are_light_enough_for_a_phone(t) -> void:
	var total := 0
	for index in RoadView.SLAB_COUNT:
		var triangles := Scenery.gang(index).build().mesh.get_faces().size() / 3
		total += triangles
		t.ok(triangles < 6500, "slab %d has %d triangles" % [index, triangles])
	t.ok(total < 130000, "%d triangles in all" % total)


func test_every_plan_is_one_the_builder_knows(t) -> void:
	var known := ["house", "tall", "warung", "ronda", "garden", "laundry", "cart", "bengkel"]
	for plan: String in Scenery.LEFT + Scenery.RIGHT:
		t.ok(plan in known, plan)
