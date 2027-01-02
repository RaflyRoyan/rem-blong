class_name Contest
extends Node3D
## The cracker eating contest that Bejo rides through. Crackers hang from a
## line across the road, and the line ends up behind his bike.

## Where the line hangs across the road.
const PLACE := Vector3(0, 0, 16.4)
## Where the contestants stand, from left to right.
const SPOTS := [-1.75, -0.85, 0.85, 1.75]
## How far in front of them the crackers hang.
const REACH := 0.36
const LINE_HEIGHT := 2.25
const CRACKER_HEIGHT := 1.36
const LINKS := 7
const LINK_LENGTH := 0.36
const CRUMBS := 14
const CRACKER := Color("fbe3b4")
const ROPE := Color("c22f2a")

var _frame: Node3D
var _line: Node3D
var _hanging: Array[Node3D] = []
var _links: Array[Node3D] = []
var _crumbs: Array[Node3D] = []


func _ready() -> void:
	var frame := MeshKit.new()
	for side: float in [-1.0, 1.0]:
		frame.tube(Vector3(side * 2.3, 0, 0), Vector3(side * 2.3, 3.5, 0), 0.05, 0.04, Color("d9b25f"))
	frame.box(Vector3(0, 3.1, 0), Vector3(4.6, 0.62, 0.03), Color("d8332c"))
	frame.lit(0.22).box(Vector3(0, 3.1, 0), Vector3(4.61, 0.5, 0.04), Color("fff3d6"))
	for turn: float in [0.0, PI]:
		frame.text(Vector3(0, 3.1, 0.04 * cos(turn)), "LOMBA MAKAN KERUPUK", 0.36, Color("d8332c"), Vector3(0, turn, 0))
	_frame = frame.build()
	add_child(_frame)
	_line = MeshKit.new().tube(Vector3(-2.3, LINE_HEIGHT, 0), Vector3(2.3, LINE_HEIGHT, 0), 0.014, 0.014, ROPE).build()
	add_child(_line)
	for x: float in SPOTS:
		var string := Node3D.new()
		string.position = Vector3(x, LINE_HEIGHT, 0)
		var kit := MeshKit.new()
		var drop := CRACKER_HEIGHT - LINE_HEIGHT
		kit.tube(Vector3.ZERO, Vector3(0, drop + 0.13, 0), 0.008, 0.008, ROPE)
		_cracker(kit, Vector3(0, drop, 0), 0.13)
		string.add_child(kit.build())
		_line.add_child(string)
		_hanging.append(string)
	for i in LINKS:
		var kit := MeshKit.new()
		kit.tube(Vector3.ZERO, Vector3(0, 0, -LINK_LENGTH), 0.012, 0.012, ROPE)
		if i % 2 == 1:
			_cracker(kit, Vector3(0, -0.12, 0), 0.16)
		_links.append(_add(kit))
	for i in CRUMBS:
		var kit := MeshKit.new()
		if i < SPOTS.size():
			_cracker(kit, Vector3.ZERO, 0.17)
		else:
			kit.box(Vector3.ZERO, Vector3(0.17, 0.13, 0.03), CRACKER)
		_crumbs.append(_add(kit))
	MeshKit.cast_shadows(self)
	clear()


func clear() -> void:
	visible = false


## Before the crash: the crackers swing while everyone bites at them.
func hang(time: float) -> void:
	_show(true)
	for i in _hanging.size():
		_hanging[i].rotation = Vector3(sin(time * 5.0 + i * 1.9) * 0.09, 0, sin(time * 3.7 + i) * 0.07)


## After the crash: the line trails from the handlebar at grip, then falls off.
## Since counts from the crash and dropped from the moment it comes loose.
## The line is only drawn when it is seen.
func snag(grip: Vector3, since: float, dropped: float, seen: bool) -> void:
	_show(false)
	var from := grip
	for i in _links.size():
		_links[i].visible = seen
		var fall := maxf(dropped, 0.0)
		var next := grip + Vector3(0.1 + sin(since * 9.0 - i * 0.9) * 0.05 * (i + 1), -0.06 * (i + 1), LINK_LENGTH * 0.95 * (i + 1))
		next.y = maxf(next.y - 4.0 * fall * fall, 0.03)
		var start := Vector3(from.x, maxf(from.y - 4.0 * fall * fall, 0.03) if i == 0 else from.y, from.z)
		_links[i].transform = Transform3D(Basis.looking_at(next - start), start)
		from = next
	for i in _crumbs.size():
		var side := -1.0 if i % 2 == 0 else 1.0
		var out := Vector3(side * (0.3 + 0.13 * i), 3.2 + 0.6 * (i % 4), -1.6 + 0.35 * (i % 5))
		var at := PLACE + Vector3(0, CRACKER_HEIGHT, 0) + out * since - Vector3(0, 4.9 * since * since, 0)
		_crumbs[i].visible = at.y > 0.03
		_crumbs[i].position = at
		_crumbs[i].rotation = Vector3(since * 9.0 + i, since * 6.0, i)


func _show(whole: bool) -> void:
	visible = true
	_frame.position = PLACE
	_line.position = PLACE
	_line.visible = whole
	for node in _links + _crumbs:
		node.visible = not whole


func _add(kit: MeshKit) -> Node3D:
	var node := kit.build()
	add_child(node)
	return node


## A round cracker with the usual wavy rim, facing along the road.
static func _cracker(kit: MeshKit, center: Vector3, radius: float) -> void:
	kit.ball(center, Vector3(radius, radius, 0.022), CRACKER)
	for i in 9:
		var out := Vector3(radius * 0.88, 0, 0).rotated(Vector3.BACK, TAU * i / 9.0)
		kit.ball(center + out, Vector3(radius, radius, radius * 0.9) * 0.27, CRACKER.darkened(0.08))
