class_name MeshKit
extends RefCounted
## Builds one coloured low-poly mesh out of simple shapes, so that a whole
## model costs the phone a single draw call.

## Surfaces drawn by assets/scenery.gdshader.
enum { PLAIN, WALL, TILES, IRON, PAVING, BAMBOO, BRICK, EARTH, ASPHALT, WATER }

const SHADER := preload("res://assets/scenery.gdshader")

static var _material: ShaderMaterial

## The surface of the shapes added from now on.
var surface := PLAIN
## Rounds things off with fewer triangles, for whatever is seen from afar.
var light := false
## Moves and turns the shapes added from now on.
var place := Transform3D()

var _vertices := PackedVector3Array()
var _normals := PackedVector3Array()
var _colors := PackedColorArray()
var _surfaces := PackedVector2Array()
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


## The upper half of a ball, open underneath.
func dome(center: Vector3, radii: Vector3, color: Color, rotation := Vector3.ZERO) -> MeshKit:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 1.0
	mesh.is_hemisphere = true
	mesh.radial_segments = 18
	mesh.rings = 6
	return _add(mesh, color, Transform3D(Basis.from_euler(rotation) * Basis.from_scale(radii), center))


## A round bar between two points. Squash flattens it front to back.
func tube(from: Vector3, to: Vector3, from_radius: float, to_radius: float, color: Color, squash := 1.0) -> MeshKit:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = from_radius
	mesh.top_radius = to_radius
	mesh.height = from.distance_to(to)
	mesh.radial_segments = 12
	mesh.rings = 0
	if light:
		mesh.radial_segments = 5 if maxf(from_radius, to_radius) < 0.07 else 8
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
	if light:
		mesh.rings = 14
		mesh.ring_segments = 5
	return _add(mesh, color, Transform3D(Basis(Vector3.BACK, PI / 2.0), center))


## A thin leaf or tuft, much lighter than a ball.
func leaf(center: Vector3, radii: Vector3, color: Color, rotation := Vector3.ZERO) -> MeshKit:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 5
	mesh.rings = 2
	return _add(mesh, color, Transform3D(Basis.from_euler(rotation) * Basis.from_scale(radii), center))


## Flat lettering that faces +Z before it is turned. Size is the letter height.
func text(center: Vector3, words: String, size: float, color: Color, rotation := Vector3.ZERO) -> MeshKit:
	var mesh := TextMesh.new()
	mesh.text = words
	mesh.font = preload("res://assets/fonts/LilitaOne-Regular.ttf")
	mesh.font_size = 32
	mesh.pixel_size = size / 32.0
	mesh.depth = 0.0
	mesh.curve_step = 10.0
	return _add(mesh, color, Transform3D(Basis.from_euler(rotation), center))


## A pitched roof whose ridge runs along the road.
func roof(center: Vector3, size: Vector3, color: Color, rotation := Vector3.ZERO) -> MeshKit:
	var mesh := PrismMesh.new()
	mesh.size = size
	return _add(mesh, color, Transform3D(Basis.from_euler(rotation), center))


## A solid with the given outline, seen from the side as Vector2(z, y), and
## softened edges. The outline must not have dents.
func hull(outline: PackedVector2Array, center_x: float, width: float, bevel: float, color: Color) -> MeshKit:
	var middle := Vector2.ZERO
	for point in outline:
		middle += point / outline.size()
	var inside := Vector3(center_x, middle.y, middle.x)
	var rings: Array = []
	for step: Array in [[-0.5 * width, bevel], [-0.5 * width + bevel, 0.0], [0.5 * width - bevel, 0.0], [0.5 * width, bevel]]:
		var ring := PackedVector3Array()
		for point in outline:
			var at: Vector2 = point + (middle - point).normalized() * float(step[1])
			ring.append(Vector3(center_x + step[0], at.y, at.x))
		rings.append(ring)
	var count := outline.size()
	for i in count:
		var next := (i + 1) % count
		for r in 3:
			_triangle(rings[r][i], rings[r][next], rings[r + 1][next], color, inside)
			_triangle(rings[r][i], rings[r + 1][next], rings[r + 1][i], color, inside)
		if i > 1:
			_triangle(rings[0][0], rings[0][i - 1], rings[0][i], color, inside)
			_triangle(rings[3][0], rings[3][i - 1], rings[3][i], color, inside)
	return self


## A flat, uneven blot on the ground.
func patch(center: Vector3, radii: Vector2, color: Color, shape_seed := 0) -> MeshKit:
	var points := PackedVector3Array()
	for i in 14:
		var turn := TAU * i / 14.0
		var reach := 0.86 + 0.14 * sin(i * 2.4 + shape_seed * 1.7) * cos(i * 1.3 + shape_seed)
		points.append(center + Vector3(cos(turn) * radii.x, 0, sin(turn) * radii.y) * reach)
	for i in 14:
		_triangle(center, points[i], points[(i + 1) % 14], color, center - Vector3(0, 1, 0))
	return self


func build() -> MeshInstance3D:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _vertices
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_COLOR] = _colors
	arrays[Mesh.ARRAY_TEX_UV] = _surfaces
	arrays[Mesh.ARRAY_INDEX] = _indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = SHADER
	mesh.surface_set_material(0, _material)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	return node


## One flat triangle that faces away from a point inside the solid.
func _triangle(a: Vector3, b: Vector3, c: Vector3, color: Color, inside: Vector3) -> void:
	var normal := (c - a).cross(b - a)
	if normal.length_squared() < 1e-12:
		return
	if normal.dot((a + b + c) / 3.0 - inside) < 0.0:
		var swap := b
		b = c
		c = swap
		normal = -normal
	normal = (place.basis.inverse().transposed() * normal).normalized()
	for corner: Vector3 in [a, b, c]:
		_indices.append(_vertices.size())
		_vertices.append(place * corner)
		_normals.append(normal)
		_colors.append(color)
		_surfaces.append(Vector2(surface, 0))


func _add(mesh: PrimitiveMesh, color: Color, where: Transform3D) -> MeshKit:
	where = place * where
	var arrays := mesh.get_mesh_arrays()
	var normal_basis := where.basis.inverse().transposed()
	var first := _vertices.size()
	for vertex: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		_vertices.append(where * vertex)
		_colors.append(color)
		_surfaces.append(Vector2(surface, 0))
	for normal: Vector3 in arrays[Mesh.ARRAY_NORMAL]:
		_normals.append((normal_basis * normal).normalized())
	for index: int in arrays[Mesh.ARRAY_INDEX]:
		_indices.append(first + index)
	return self
