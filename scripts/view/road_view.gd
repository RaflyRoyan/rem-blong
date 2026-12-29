class_name RoadView
extends Node3D
## Draws the road and everything on it. Distance d is drawn at z = -d.

const SLAB_LENGTH := 5.0
const SLABS_BEHIND := 8
const SLAB_COUNT := 30

## Road height for a distance.
var height_at: Callable = func(_distance: float) -> float: return 0.0

var _slabs: Array[Node3D] = []
var _pools := {}
var _used := {}


func _ready() -> void:
	for i in SLAB_COUNT:
		_slabs.append(_make_slab(i))


func show_items(obstacles: Array, pickups: Array, distance: float) -> void:
	_place_slabs(distance)
	_used.clear()
	var far := distance + (SLAB_COUNT - SLABS_BEHIND - 1) * SLAB_LENGTH
	for item: Dictionary in obstacles:
		if item.z < far:
			_place(_borrow(item.kind), item)
	for item: Dictionary in pickups:
		if item.z < far and not item.has("taken"):
			_place(_borrow(item.kind), item)
	for kind in _pools:
		for i in range(_used.get(kind, 0), _pools[kind].size()):
			_pools[kind][i].visible = false


## Upward tilt of the road in radians.
func pitch_at(distance: float) -> float:
	return atan2(height_at.call(distance + 0.5) - height_at.call(distance - 0.5), 1.0)


func _place(node: Node3D, item: Dictionary) -> void:
	node.visible = true
	var x := 0.0
	if item.kind is String or not ObstacleRules.is_full_width(item.kind):
		x = item.lane * Tuning.LANE_WIDTH
	node.position = Vector3(x, height_at.call(item.z), -item.z)
	node.rotation.x = pitch_at(item.z)


## Reuses a model of this kind, or makes one when all are in use.
func _borrow(kind: Variant) -> Node3D:
	var pool: Array = _pools.get_or_add(kind, [])
	var index: int = _used.get(kind, 0)
	_used[kind] = index + 1
	if index == pool.size():
		var node := GreyBox.pickup(kind) if kind is String else GreyBox.obstacle(kind)
		add_child(node)
		pool.append(node)
	return pool[index]


func _place_slabs(distance: float) -> void:
	var first := floori(distance / SLAB_LENGTH) - SLABS_BEHIND
	for number in range(first, first + SLAB_COUNT):
		var slab := _slabs[posmod(number, SLAB_COUNT)]
		var near: float = height_at.call(number * SLAB_LENGTH)
		var far: float = height_at.call((number + 1) * SLAB_LENGTH)
		slab.position = Vector3(0, (near + far) / 2.0, -(number + 0.5) * SLAB_LENGTH)
		slab.rotation.x = atan2(far - near, SLAB_LENGTH)


func _make_slab(index: int) -> Node3D:
	var slab := Node3D.new()
	add_child(slab)
	var kit := MeshKit.new()
	kit.box(Vector3(0, -0.1, 0), Vector3(6.4, 0.2, SLAB_LENGTH + 0.1), Color("85837f"))
	for side in [-1.0, 1.0]:
		kit.box(Vector3(side * 1.0, 0.005, 0), Vector3(0.09, 0.012, 1.8), Color("d9d4c8"))
		Scenery.gang(kit, side, index if side > 0.0 else index + 2)
	slab.add_child(kit.build())
	return slab
