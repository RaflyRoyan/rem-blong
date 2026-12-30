class_name RoadView
extends Node3D
## Draws the road and everything on it. Distance d is drawn at z = -d.

const SLAB_LENGTH := 5.0
const SLABS_BEHIND := 8
const SLAB_COUNT := 30
## Used instead while the camera faces back down the road.
const SLABS_BEHIND_FACING_BACK := 24

## Spins per second of whatever can be picked up.
const PICKUP_SPIN := 2.2
## Coins start moving to the magnet this many meters ahead.
const MAGNET_REACH := 14.0
## As many side streets as can be seen at once.
const STREETS := 3
const THROWN_TIME := 0.9

## Where the road shape comes from.
var run: RunState

## Slabs for each setting.
var _slabs := {}
## Side streets for each setting, as [the slab before it, the crossing].
var _streets := {}
var _time := 0.0
static var _beam_mesh: CylinderMesh
var _pools := {}
var _used := {}
## Things knocked off the road, as {item, time}.
var _thrown: Array = []


func _ready() -> void:
	# Made early, so the ride does not stutter when the first one comes.
	for model: String in Cast.PELEMPAR:
		_borrow(model).visible = false
	for setting: String in ["gang", "jalan"]:
		_slabs[setting] = []
		for i in SLAB_COUNT:
			var slab := (Scenery.gang(i) if setting == "gang" else Highway.slab(i)).build()
			if Scenery.has_lamp(i):
				slab.add_child(_beam())
			add_child(slab)
			_slabs[setting].append(slab)
		_streets[setting] = []
		for i in STREETS:
			var pair: Array[Node3D] = []
			for is_crossing: bool in [false, true]:
				var slab := Street.slab(setting, is_crossing).build()
				slab.set_meta("street", is_crossing)
				add_child(slab)
				pair.append(slab)
			_streets[setting].append(pair)


## The light of a street lamp in the wet air.
static func _beam() -> MeshInstance3D:
	if _beam_mesh == null:
		_beam_mesh = CylinderMesh.new()
		_beam_mesh.top_radius = 0.14
		_beam_mesh.bottom_radius = 2.1
		_beam_mesh.height = Scenery.LAMP.y - 0.1
		_beam_mesh.cap_top = false
		_beam_mesh.cap_bottom = false
		_beam_mesh.radial_segments = 24
		_beam_mesh.rings = 0
		var material := ShaderMaterial.new()
		material.shader = preload("res://assets/weather/beam.gdshader")
		_beam_mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = _beam_mesh
	node.position = Scenery.LAMP - Vector3(0, _beam_mesh.height / 2.0, 0)
	return node


func throw(item: Dictionary) -> void:
	_thrown.append({"item": item, "time": 0.0})


func clear_thrown() -> void:
	_thrown.clear()


func show_items(obstacles: Array, pickups: Array, distance: float, speed: float, delta: float) -> void:
	_time += delta
	_place_slabs(distance)
	_used.clear()
	var far := distance + (SLAB_COUNT - SLABS_BEHIND - 1) * SLAB_LENGTH
	# While Bejo flies, his bike is the one that has to get through.
	var place := distance + run.flight.bike_lead()
	for item: Dictionary in obstacles:
		if item.z < far:
			var node := _borrow(ObstacleModels.name_of(item))
			_place(node, item)
			if item.sudden:
				ObstacleModels.open_hole(node, (item.z - distance) / speed)
			ObstacleModels.move(node, item, (item.z - place) / speed)
	for item: Dictionary in pickups:
		if item.z < far and not item.has("taken"):
			var node := _borrow(item.kind)
			_place(node, item)
			if item.has("air"):
				node.position.y += Flight.HEIGHT
			node.rotation.y = _time * PICKUP_SPIN + item.z * 0.3
			if item.kind == "coin" and run.powers.is_active("magnet"):
				var near := clampf(1.0 - (item.z - distance) / MAGNET_REACH, 0.0, 1.0)
				node.position.x = lerpf(node.position.x, run.motor.x, near * near)
	_show_thrown(speed, delta)
	for kind in _pools:
		for i in range(_used.get(kind, 0), _pools[kind].size()):
			_pools[kind][i].visible = false


## Height of the road as it is drawn, in straight slabs.
func surface_at(distance: float) -> float:
	var near := floorf(distance / SLAB_LENGTH) * SLAB_LENGTH
	return lerpf(run.height_at(near), run.height_at(near + SLAB_LENGTH), (distance - near) / SLAB_LENGTH)


## Where the slab under this spot begins.
func joint_before(distance: float) -> float:
	return floorf(distance / SLAB_LENGTH) * SLAB_LENGTH


## Heights of the road where slabs meet.
func joint_heights(start: float, count: int) -> PackedFloat32Array:
	var heights := PackedFloat32Array()
	for i in count:
		heights.append(run.height_at(start + i * SLAB_LENGTH))
	return heights


## Upward tilt of the road in radians.
func pitch_at(distance: float) -> float:
	return atan2(surface_at(distance + 0.5) - surface_at(distance - 0.5), 1.0)


func _place(node: Node3D, item: Dictionary) -> void:
	node.visible = true
	var x := 0.0
	var is_centred: bool = item.kind is int and (ObstacleRules.is_full_width(item.kind) or item.kind in ObstacleRules.CROSSING or item.kind in ObstacleRules.THROWN)
	if not is_centred:
		x = item.lane * Tuning.LANE_WIDTH
	node.position = Vector3(x, surface_at(item.z), -item.z)
	node.rotation = Vector3(pitch_at(item.z), 0, 0)


## Up, to the side and away, tumbling.
func _show_thrown(speed: float, delta: float) -> void:
	for piece: Dictionary in _thrown:
		piece.time += delta
	_thrown = _thrown.filter(func(piece: Dictionary) -> bool: return piece.time < THROWN_TIME)
	for piece: Dictionary in _thrown:
		var item: Dictionary = piece.item
		var time: float = piece.time
		var node := _borrow(ObstacleModels.name_of(item))
		_place(node, item)
		ObstacleModels.move(node, item, 0.0)
		var side: float = item.lane if item.lane != 0 else (1.0 if int(item.z) % 2 else -1.0)
		node.position += Vector3(side * 9.0 * time, 11.0 * time - 9.0 * time * time, -(speed * 1.1 + 4.0) * time)
		node.rotation += Vector3(3.5 * time, side * 4.0 * time, side * -5.0 * time)


## Reuses a model of this kind, or makes one when all are in use.
func _borrow(kind: String) -> Node3D:
	var pool: Array = _pools.get_or_add(kind, [])
	var index: int = _used.get(kind, 0)
	_used[kind] = index + 1
	if index == pool.size():
		var node := ObstacleModels.build(kind)
		add_child(node)
		pool.append(node)
	return pool[index]


func _place_slabs(distance: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var faces_back := camera != null and camera.global_basis.z.z < 0.0
	var behind := SLABS_BEHIND_FACING_BACK if faces_back else SLABS_BEHIND
	for setting: String in _streets:
		for pair: Array in _streets[setting]:
			for slab: Node3D in pair:
				slab.visible = false
	var used := {"gang": 0, "jalan": 0}
	var first := floori(distance / SLAB_LENGTH) - behind
	for number in range(first, first + SLAB_COUNT):
		var spot := posmod(number, SLAB_COUNT)
		var setting := run.setting_at((number + 0.5) * SLAB_LENGTH)
		for other: String in _slabs:
			_slabs[other][spot].visible = other == setting
		var slab: Node3D = _slabs[setting][spot]
		for part in 2:
			# The slab before a side street comes first.
			if run.crossings.has((number + 1 - part) * SLAB_LENGTH) and used[setting] < STREETS:
				slab.visible = false
				slab = _streets[setting][used[setting]][part]
				slab.visible = true
				used[setting] += part
				break
		var near := run.height_at(number * SLAB_LENGTH)
		var far := run.height_at((number + 1) * SLAB_LENGTH)
		slab.position = Vector3(0, (near + far) / 2.0, -(number + 0.5) * SLAB_LENGTH)
		slab.rotation.x = atan2(far - near, SLAB_LENGTH)
		# A slope is longer than the flat road under it.
		slab.scale.z = Vector2(SLAB_LENGTH, far - near).length() / SLAB_LENGTH
