extends RefCounted


func test_foot_and_hand_reach_their_targets(t) -> void:
	var person := Cast.bejo()
	var root: Window = Engine.get_main_loop().root
	root.add_child(person)
	person.torso.rotation.x = -0.5
	var foot := Vector3(0.1, 0.35, -0.2)
	person.reach_foot(1, foot)
	t.near(person.to_local(person.feet[1].global_position).distance_to(foot), 0.0, 0.03)
	var hand := Vector3(0.24, 1.0, -0.6)
	person.reach_hand(1, hand)
	t.near(person.to_local(person.hands[1].global_position).distance_to(hand), 0.0, 0.03)
	person.free()


func test_reaching_too_far_stretches_without_breaking(t) -> void:
	var person := Cast.bejo()
	person.reach_foot(0, Vector3(-0.1, -5.0, 0.0))
	t.ok(is_finite(person.legs[0].rotation.x) and is_finite(person.shins[0].rotation.x))
	person.free()


func test_chasers_carry_only_household_things(t) -> void:
	for look in Cast.WARGA:
		t.ok(look.prop in ["sapu", "sandal", "panci"], look.prop)
	t.ok(Cast.WARGA.size() >= 4)
