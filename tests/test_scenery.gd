extends RefCounted


func test_the_road_and_the_camera_stay_clear(t) -> void:
	for kit in _slabs():
		var faces := _faces(kit)
		var blocked := 0
		for i in range(0, faces.size(), 3):
			var middle := (faces[i] + faces[i + 1] + faces[i + 2]) / 3.0
			for corner: Vector3 in [faces[i], faces[i + 1], faces[i + 2], middle]:
				if absf(corner.x) < 3.1 and corner.y > 0.05 and corner.y < Scenery.CLEAR_HEIGHT:
					blocked += 1
		t.eq(blocked, 0)


func test_slabs_are_light_enough_for_a_phone(t) -> void:
	var slabs := _slabs()
	for start in [0, RoadView.SLAB_COUNT]:
		var total := 0
		for index in RoadView.SLAB_COUNT:
			var triangles := _faces(slabs[start + index]).size() / 3
			total += triangles
			t.ok(triangles < 6500, "slab %d has %d triangles" % [start + index, triangles])
		t.ok(total < 130000, "%d triangles in all" % total)


func test_every_plan_is_one_the_builder_knows(t) -> void:
	var known := ["house", "tall", "warung", "ronda", "garden", "laundry", "cart", "bengkel"]
	for plan: String in Scenery.LEFT + Scenery.RIGHT:
		t.ok(plan in known, plan)


func test_lamps_stand_where_the_shader_lights_the_road(t) -> void:
	var code := FileAccess.get_file_as_string("res://assets/weather/light.gdshaderinc")
	t.ok(code.contains("const vec2 LAMP = vec2(%.1f, %.1f);" % [Scenery.LAMP.x, Scenery.LAMP.y]))
	t.ok(code.contains("const float LAMP_EVERY = 15.0;"))
	for number in range(0, 300):
		if Scenery.has_lamp(posmod(number, RoadView.SLAB_COUNT)):
			var z := -(number + 0.5) * Scenery.SLAB + Scenery.LAMP.z
			t.near(z, roundf(z / 15.0) * 15.0, 0.1)


func test_the_road_is_left_out_of_the_mirror(t) -> void:
	for kit in _slabs():
		var node: MeshInstance3D = kit.build()
		var under := node.get_children().filter(func(part): return part.layers == MeshKit.GROUND_LAYER)
		t.eq(under.size(), 1)
		for corner: Vector3 in node.mesh.get_faces():
			if absf(corner.x) < 3.1 and corner.y < 0.05:
				t.ok(false, "standing part on the road at %s" % corner)
				break
		node.free()


## All corners of a slab, with the ground.
func _faces(kit: MeshKit) -> PackedVector3Array:
	var node := kit.build()
	var faces: PackedVector3Array = node.mesh.get_faces()
	for part: MeshInstance3D in node.get_children():
		faces.append_array(part.mesh.get_faces())
	node.free()
	return faces


## Every alley slab, then every highway slab.
func _slabs() -> Array:
	var slabs := range(RoadView.SLAB_COUNT).map(func(i: int) -> MeshKit: return Scenery.gang(i))
	slabs += range(RoadView.SLAB_COUNT).map(func(i: int) -> MeshKit: return Highway.slab(i))
	for setting in ["gang", "jalan"]:
		slabs += [Street.slab(setting, false), Street.slab(setting, true)]
	return slabs
