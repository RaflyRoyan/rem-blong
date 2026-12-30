extends RefCounted

const K := ObstacleRules.Kind


func _vertices(node: Node) -> PackedVector3Array:
	var all := PackedVector3Array()
	for part: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		all.append_array(part.mesh.get_faces())
	return all


func _items() -> Array:
	var items: Array = []
	for kind in K.values().filter(func(kind): return kind not in ObstacleRules.CROSSING + ObstacleRules.THROWN):
		for z in [20.0, 21.0, 22.0]:
			items.append({"kind": kind, "lane": 0, "z": z, "sudden": false})
	items.append({"kind": K.POTHOLE, "lane": 0, "z": 20.0, "sudden": true})
	return items


func test_models_match_what_the_rider_hits(t) -> void:
	for item in _items():
		var node := ObstacleModels.build(ObstacleModels.name_of(item))
		var box := AABB(_vertices(node)[0], Vector3.ZERO)
		for vertex in _vertices(node):
			box = box.expand(vertex)
		var label: String = ObstacleModels.name_of(item)
		var length := ObstacleRules.length_of(item.kind)
		t.ok(box.end.z < 0.2 and box.position.z > -length - 0.2, "%s spans z %s to %s" % [label, box.position.z, box.end.z])
		t.ok(box.size.z > length * 0.85, "%s is %.2f m long" % [label, box.size.z])
		if ObstacleRules.is_full_width(item.kind):
			t.ok(box.size.x > 6.0, label)
		else:
			t.ok(box.size.x > 1.6 and box.size.x < 2.1, "%s is %.2f m wide" % [label, box.size.x])
		node.free()


func test_there_is_room_to_duck_under_the_portal(t) -> void:
	var node := ObstacleModels.build("portal")
	for vertex in _vertices(node):
		if absf(vertex.x) < 2.9:
			t.ok(vertex.y > 1.77)
	node.free()


func test_every_model_exists_and_is_light(t) -> void:
	for label in _items().map(func(item): return ObstacleModels.name_of(item)) + ["coin", Flight.KIND, "mobil_lintas", "motor_lintas"] + PowerUps.KINDS:
		var node := ObstacleModels.build(label)
		var triangles := _vertices(node).size() / 3
		t.ok(triangles > 10 and triangles < 2500, "%s has %d triangles" % [label, triangles])
		node.free()


func test_a_sudden_hole_shows_cracks_first(t) -> void:
	var node := ObstacleModels.build("lubang_mendadak")
	ObstacleModels.open_hole(node, 1.2)
	t.ok(node.get_child(0).visible and not node.get_child(1).visible)
	ObstacleModels.open_hole(node, Tuning.HOLE_OPENS_AT - 0.2)
	t.ok(node.get_child(1).visible)
	t.near(node.get_child(1).scale.x, 1.0)
	node.free()
