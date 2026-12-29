class_name MeshKit
extends RefCounted
## Builds one coloured low-poly mesh out of simple shapes, so that a whole
## model costs the phone a single draw call.

static var _material: StandardMaterial3D

var _vertices := PackedVector3Array()
var _normals := PackedVector3Array()
var _colors := PackedColorArray()
var _indices := PackedInt32Array()


func box(center: Vector3, size: Vector3, color: Color, rotation := Vector3.ZERO) -> MeshKit:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _add(mesh, color, Transform3D(Basis.from_euler(rotation), center))


func ball(center: Vector3, radii: Vector3, color: Color, rotation := Vector3.ZERO) -> MeshKit:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 14
	mesh.rings = 7
	return _add(mesh, color, Transform3D(Basis.from_euler(rotation) * Basis.from_scale(radii), center))


## A round bar between two points. Squash flattens it front to back.
func tube(from: Vector3, to: Vector3, from_radius: float, to_radius: float, color: Color, squash := 1.0) -> MeshKit:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = from_radius
	mesh.top_radius = to_radius
	mesh.height = from.distance_to(to)
	mesh.radial_segments = 12
	mesh.rings = 1
	var dir := (to - from).normalized()
	var basis := Basis(Vector3.RIGHT, PI)
	if dir.dot(Vector3.DOWN) < 0.9999:
		basis = Basis(Quaternion(Vector3.UP, dir))
	return _add(mesh, color, Transform3D(basis * Basis.from_scale(Vector3(1, 1, squash)), (from + to) / 2.0))


## A ring standing upright, like a wheel seen from the side.
func ring(center: Vector3, radius: float, thickness: float, color: Color) -> MeshKit:
	var mesh := TorusMesh.new()
	mesh.outer_radius = radius
	mesh.inner_radius = radius - thickness
	mesh.rings = 24
	mesh.ring_segments = 8
	return _add(mesh, color, Transform3D(Basis(Vector3.BACK, PI / 2.0), center))


## A pitched roof whose ridge runs along the road.
func roof(center: Vector3, size: Vector3, color: Color) -> MeshKit:
	var mesh := PrismMesh.new()
	mesh.size = size
	return _add(mesh, color, Transform3D(Basis(), center))


func build() -> MeshInstance3D:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _vertices
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_COLOR] = _colors
	arrays[Mesh.ARRAY_INDEX] = _indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if _material == null:
		_material = StandardMaterial3D.new()
		_material.vertex_color_use_as_albedo = true
		_material.vertex_color_is_srgb = true
		_material.roughness = 1.0
	mesh.surface_set_material(0, _material)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	return node


func _add(mesh: PrimitiveMesh, color: Color, where: Transform3D) -> MeshKit:
	var arrays := mesh.get_mesh_arrays()
	var normal_basis := where.basis.inverse().transposed()
	var first := _vertices.size()
	for vertex: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		_vertices.append(where * vertex)
		_colors.append(color)
	for normal: Vector3 in arrays[Mesh.ARRAY_NORMAL]:
		_normals.append((normal_basis * normal).normalized())
	for index: int in arrays[Mesh.ARRAY_INDEX]:
		_indices.append(first + index)
	return self
