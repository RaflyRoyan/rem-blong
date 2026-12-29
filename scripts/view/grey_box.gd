class_name GreyBox
## Plain coloured shapes that stand in for the final models.


static func material(color: Color) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 1.0
	return result


## Adds a shape whose centre is at pos.
static func add(parent: Node3D, mesh: PrimitiveMesh, color: Color, pos := Vector3.ZERO) -> MeshInstance3D:
	mesh.material = material(color)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	parent.add_child(node)
	return node


static func box(parent: Node3D, size: Vector3, color: Color, pos := Vector3.ZERO) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return add(parent, mesh, color, pos)


static func cylinder(parent: Node3D, radius: float, height: float, color: Color, pos := Vector3.ZERO) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	mesh.rings = 1
	return add(parent, mesh, color, pos)


static func capsule(parent: Node3D, radius: float, height: float, color: Color, pos := Vector3.ZERO) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	mesh.rings = 4
	return add(parent, mesh, color, pos)


## Obstacle models start at z = 0 and extend away from the rider (-z).
static func obstacle(kind: ObstacleRules.Kind) -> Node3D:
	var node := Node3D.new()
	var length := ObstacleRules.length_of(kind)
	var middle := -length / 2.0
	match kind:
		ObstacleRules.Kind.POTHOLE:
			box(node, Vector3(1.6, 0.04, length), Color("1b1b1f"), Vector3(0, 0.03, middle))
		ObstacleRules.Kind.PUDDLE, ObstacleRules.Kind.PUDDLE_HOLE:
			box(node, Vector3(1.6, 0.04, length), Color("3f8fd0"), Vector3(0, 0.03, middle))
			if kind == ObstacleRules.Kind.PUDDLE_HOLE:
				box(node, Vector3(0.12, 1.5, 0.12), Color("6b4226"), Vector3(0, 0.75, middle))
				box(node, Vector3(0.6, 0.1, 0.1), Color("6b4226"), Vector3(0.2, 1.1, middle))
		ObstacleRules.Kind.SPEED_BUMP:
			box(node, Vector3(6.0, 0.25, length), Color("f2c230"), Vector3(0, 0.12, middle))
		ObstacleRules.Kind.ANGKOT:
			box(node, Vector3(1.7, 1.9, length), Color("2e9e5b"), Vector3(0, 1.15, middle))
			box(node, Vector3(1.4, 0.6, 0.05), Color("20323d"), Vector3(0, 1.6, 0.01))
		ObstacleRules.Kind.CAR:
			box(node, Vector3(1.7, 0.8, length), Color("c8403a"), Vector3(0, 0.65, middle))
			box(node, Vector3(1.4, 0.6, length * 0.5), Color("20323d"), Vector3(0, 1.3, middle))
		ObstacleRules.Kind.PORTAL:
			for side in [-3.1, 3.1]:
				box(node, Vector3(0.2, 2.0, length), Color("e8e8e8"), Vector3(side, 1.0, middle))
			for i in 6:
				var color := Color("d8342c") if i % 2 == 0 else Color("f5f5f5")
				box(node, Vector3(1.0, 0.35, length), color, Vector3(-2.5 + i, 1.72, middle))
	return node


static func pickup(kind: String) -> Node3D:
	var node := Node3D.new()
	if kind == "coin":
		var coin := cylinder(node, 0.35, 0.08, Color("ffd23c"), Vector3(0, 0.8, 0))
		coin.rotation_degrees.x = 90
	else:
		box(node, Vector3(0.45, 0.12, 0.95), Color("ff6f91"), Vector3(0, 0.7, 0))
		box(node, Vector3(0.5, 0.1, 0.12), Color("ffffff"), Vector3(0, 0.81, -0.15))
	return node
