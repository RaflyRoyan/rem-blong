extends RefCounted


func test_foot_and_hand_reach_their_targets(t) -> void:
	var person := Cast.bejo()
	var root: Window = Engine.get_main_loop().root
	root.add_child(person)
	person.torso.rotation.x = -0.5
	var foot := Vector3(0.1, 0.25, -0.2)
	person.reach_foot(1, foot)
	t.near(person.to_local(person.feet[1].global_position).distance_to(foot), 0.0, 0.03)
	var hand := Vector3(0.205, 0.85, -0.55)
	person.reach_hand(1, hand)
	t.near(person.to_local(person.hands[1].global_position).distance_to(hand), 0.0, 0.03)
	person.free()


func test_reaching_too_far_stretches_without_breaking(t) -> void:
	var person := Cast.bejo()
	person.reach_foot(0, Vector3(-0.1, -5.0, 0.0))
	t.ok(is_finite(person.legs[0].rotation.x) and is_finite(person.shins[0].rotation.x))
	person.free()


func test_every_model_is_complete_and_light(t) -> void:
	for look in [Cast.BEJO, Cast.PAK_RT, {"model": "perusuh"}] + Cast.WARGA:
		var person := Person.new(look)
		person.stand(0.0)
		var triangles := 0
		for node: MeshInstance3D in person.find_children("*", "MeshInstance3D", true, false):
			if node.visible:
				triangles += node.mesh.get_faces().size() / 3
		t.ok(triangles > 10000 and triangles < 27000, "%s has %d triangles" % [look.model, triangles])
		for joint in [person.torso, person.head, person.skirt] + person.arms + person.legs + person.shins:
			t.ok(joint.get_child_count() > 0, look.model)
		person.free()


func test_one_face_and_one_hand_pose_show_at_a_time(t) -> void:
	var bejo := Cast.bejo()
	var shown := func(parent: Node) -> int:
		return parent.get_children().filter(func(n): return n is MeshInstance3D and n.visible).size()
	for pose in [bejo.gasp, bejo.sulk, bejo.stand.bind(0.0), bejo.talk.bind(0.1), bejo.hold_hand.bind(0, "open")]:
		pose.call()
		t.eq(shown.call(bejo.head), 2) # hair and one face
		t.eq(shown.call(bejo.forearms[0]), 1)
	bejo.free()


func test_chasers_carry_only_household_things(t) -> void:
	for look in Cast.WARGA:
		t.ok(look.prop in ["sapu", "sandal", "panci"], look.prop)
	t.ok(Cast.WARGA.size() >= 4)
