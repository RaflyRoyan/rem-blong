extends RefCounted


func test_the_mirror_camera_sees_the_picture_upside_down(t) -> void:
	var eye := Transform3D(Basis.IDENTITY, Vector3(0.5, 4.4, 7.6)).looking_at(Vector3(0, 0, -20))
	var road := Vector3(0, 1.0, 0)
	var up := Vector3(0, 1, 0.1).normalized()
	var below := Night.mirrored(eye, road, up)
	t.near(below.basis.determinant(), 1.0, 0.001)
	for point: Vector3 in [Vector3(1, 3, -5), Vector3(-2, 0.5, -30), Vector3(3, 6, -12)]:
		var image := point - 2.0 * (point - road).dot(up) * up
		# Seen in the road from above, and straight from below.
		var above := eye.affine_inverse() * image
		var under := below.affine_inverse() * point
		t.near(above.x, under.x, 0.001)
		t.near(above.y, -under.y, 0.001)
		t.near(above.z, under.z, 0.001)


func test_quality_only_drops_when_the_phone_stays_slow(t) -> void:
	var night := Night.new()
	Engine.get_main_loop().root.add_child(night)
	for i in 100:
		night.watch(0.1, 60.0 if i % 20 == 0 else 40.0)
	t.eq(night.quality, 0)
	for i in 32:
		night.watch(0.1, 40.0)
	t.eq(night.quality, 1)
	for i in 100:
		night.watch(0.1, 40.0)
	t.eq(night.quality, Night.MIRROR_SCALES.size() - 1)
	t.eq(MeshKit.ground_material().get_shader_parameter("mirror_on"), 0.0)
	t.near(night.get_viewport().scaling_3d_scale, Night.WORLD_SCALES[-1])
	night.set_quality(0)
	t.near(night.get_viewport().scaling_3d_scale, 1.0)
	night.free()


func test_lit_shapes_shine_and_the_next_one_does_not(t) -> void:
	var kit := MeshKit.new()
	kit.lit(0.8).box(Vector3.ZERO, Vector3.ONE, Color.WHITE)
	kit.box(Vector3.ZERO, Vector3.ONE, Color.WHITE)
	var node := kit.build()
	var looks: PackedVector2Array = node.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
	t.near(looks[0].y, 0.8)
	t.near(looks[-1].y, 0.0)
	node.free()
