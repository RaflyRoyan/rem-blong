class_name MeshKit
extends RefCounted
## Builds one coloured low-poly mesh out of simple shapes, so that a whole
## model costs the phone a single draw call.

## Surfaces drawn by assets/scenery.gdshader.
enum { PLAIN, WALL, TILES, IRON, PAVING, BAMBOO, BRICK, EARTH, ASPHALT, WATER }

const SHADER := preload("res://assets/scenery.gdshader")
const GROUND_SHADER := preload("res://assets/weather/ground.gdshader")
## Ground is on its own layer, so that the mirror camera can leave it out.
const GROUND_LAYER := 2
const CONTACT_SHADER := preload("res://assets/weather/contact.gdshader")
const CONTACT_ROWS := 8
## Everything that throws a shadow in the sun.
const CASTERS := "shadow_casters"
const HALO_SHADER := preload("res://assets/weather/halo.gdshader")
## The widest glow, as in the halo shader.
const WIDEST_HALO := 4.0

static var _material: ShaderMaterial
static var _ground_material: ShaderMaterial
static var _halo_material: ShaderMaterial
static var _contact_mesh: ArrayMesh

## The surface of the shapes added from now on.
var surface := PLAIN
## Shapes added from now on lie on the ground and mirror what is above.
var ground := false
## How much the shapes added from now on shine by themselves, from 0 to 1.
var glow := 0.0
## Rounds things off with fewer triangles, for whatever is seen from afar.
var light := false
## Moves and turns the shapes added from now on.
var place := Transform3D()

## Arrays for what stands, for the ground and for halos.
var _parts := [_empty(), _empty(), _empty()]
var _lit := 0.0


## Makes only the next shape shine by itself.
func lit(amount: float) -> MeshKit:
	_lit = amount
	return self


## The glow around a lamp.
func halo(center: Vector3, radius: float, color: Color) -> MeshKit:
	var part: Dictionary = _parts[2]
	var first: int = part.vertices.size()
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		part.vertices.append(place * center)
		part.normals.append(Vector3.UP)
		part.colors.append(Color(color, radius / WIDEST_HALO))
		part.looks.append(corner)
	for step in [0, 1, 2, 0, 2, 3]:
		part.indices.append(first + step)
	return self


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


## A thin triangle, seen from both sides.
func pane(a: Vector3, b: Vector3, c: Vector3, thickness: float, color: Color) -> MeshKit:
	var out := (b - a).cross(c - a).normalized() * thickness / 2.0
	for side: float in [-1.0, 1.0]:
		_triangle(a + out * side, b + out * side, c + out * side, color, (a + b + c) / 3.0)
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


## Ground and halos become children, unless there is nothing else.
func build() -> MeshInstance3D:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = SHADER
		_halo_material = ShaderMaterial.new()
		_halo_material.shader = HALO_SHADER
	var nodes: Array[MeshInstance3D] = []
	for i in 3:
		if not _parts[i].indices.is_empty():
			nodes.append(_instance(_parts[i], [_material, ground_material(), _halo_material][i]))
			if i == 1:
				nodes[-1].layers = GROUND_LAYER
			elif i == 2:
				# The corners only spread out in the shader.
				nodes[-1].extra_cull_margin = WIDEST_HALO
	for extra in nodes.slice(1):
		nodes[0].add_child(extra)
	return nodes[0]


## A soft dark spot on the ground under someone. Size is half its width
## and half its length.
static func contact_shadow(center: Vector3, size: Vector2) -> Node3D:
	if _contact_mesh == null:
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		var corners := PackedVector3Array()
		var spots := PackedVector2Array()
		var indices := PackedInt32Array()
		# In rows, so that it bends where the slope changes.
		for row in CONTACT_ROWS + 1:
			var z := 2.0 * row / CONTACT_ROWS - 1.0
			for x: float in [-1.0, 1.0]:
				corners.append(Vector3(x, 0, z))
				spots.append(Vector2(x, z))
			if row > 0:
				for step in [-2, -1, 1, -2, 1, 0]:
					indices.append(row * 2 + step)
		arrays[Mesh.ARRAY_VERTEX] = corners
		arrays[Mesh.ARRAY_TEX_UV] = spots
		arrays[Mesh.ARRAY_INDEX] = indices
		_contact_mesh = ArrayMesh.new()
		_contact_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var material := ShaderMaterial.new()
		material.shader = CONTACT_SHADER
		_contact_mesh.surface_set_material(0, material)
	var spot := MeshInstance3D.new()
	spot.mesh = _contact_mesh
	spot.position = center
	spot.scale = Vector3(size.x, 1, size.y)
	spot.layers = GROUND_LAYER
	# The caller may move and scale the parent freely.
	var node := Node3D.new()
	node.add_child(spot)
	return node


## Makes everything under a node throw a shadow while the sun shines.
static func cast_shadows(node: Node) -> void:
	for part: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		if part.layers == 1 and part.mesh and part.mesh.surface_get_material(0) != _halo_material:
			part.add_to_group(CASTERS)


static func ground_material() -> ShaderMaterial:
	if _ground_material == null:
		_ground_material = ShaderMaterial.new()
		_ground_material.shader = GROUND_SHADER
	return _ground_material


static func _empty() -> Dictionary:
	return {
		"vertices": PackedVector3Array(), "normals": PackedVector3Array(), "colors": PackedColorArray(),
		"looks": PackedVector2Array(), "indices": PackedInt32Array(),
	}


static func _instance(part: Dictionary, material: ShaderMaterial) -> MeshInstance3D:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = part.vertices
	arrays[Mesh.ARRAY_NORMAL] = part.normals
	arrays[Mesh.ARRAY_COLOR] = part.colors
	arrays[Mesh.ARRAY_TEX_UV] = part.looks
	arrays[Mesh.ARRAY_INDEX] = part.indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, material)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	return node


## The surface and the shine of the next shape.
func _look() -> Vector2:
	var look := Vector2(surface, maxf(glow, _lit))
	_lit = 0.0
	return look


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
	var part: Dictionary = _parts[1 if ground else 0]
	var look := Vector2(surface, glow)
	for corner: Vector3 in [a, b, c]:
		part.indices.append(part.vertices.size())
		part.vertices.append(place * corner)
		part.normals.append(normal)
		part.colors.append(color)
		part.looks.append(look)


func _add(mesh: PrimitiveMesh, color: Color, where: Transform3D) -> MeshKit:
	where = place * where
	var arrays := mesh.get_mesh_arrays()
	var normal_basis := where.basis.inverse().transposed()
	var part: Dictionary = _parts[1 if ground else 0]
	var look := _look()
	var first: int = part.vertices.size()
	for vertex: Vector3 in arrays[Mesh.ARRAY_VERTEX]:
		part.vertices.append(where * vertex)
		part.colors.append(color)
		part.looks.append(look)
	for normal: Vector3 in arrays[Mesh.ARRAY_NORMAL]:
		part.normals.append((normal_basis * normal).normalized())
	for index: int in arrays[Mesh.ARRAY_INDEX]:
		part.indices.append(first + index)
	return self
