class_name Bike
extends Node3D
## Bejo's old bicycle. The front wheel touches the ground at the origin.

const WHEEL_RADIUS := 0.36
const FRONT := Vector3(0, WHEEL_RADIUS, 0)
const REAR := Vector3(0, WHEEL_RADIUS, 1.15)
const CRANK := Vector3(0, 0.34, 0.7)
const SEAT := Vector3(0, 0.74, 0.88)
const GRIP := Vector3(0.24, 0.97, 0.32)
const CRANK_LENGTH := 0.12
const PAINT := Color("e5322d")
const METAL := Color("c9ced6")

var _wheels: Array[Node3D] = []
var _cranks: Node3D
var _bag: Node3D


func _init() -> void:
	for center in [FRONT, REAR]:
		var wheel := Node3D.new()
		wheel.position = center
		add_child(wheel)
		var kit := MeshKit.new()
		kit.ring(Vector3.ZERO, WHEEL_RADIUS, 0.055, Color("1d1e22"))
		kit.ring(Vector3.ZERO, WHEEL_RADIUS - 0.045, 0.02, METAL)
		for i in 4:
			var spoke := Vector3(0, WHEEL_RADIUS - 0.05, 0).rotated(Vector3.RIGHT, PI * i / 4.0)
			kit.tube(-spoke, spoke, 0.006, 0.006, METAL)
		wheel.add_child(kit.build())
		_wheels.append(wheel)

	var neck := Vector3(0, 0.8, 0.19)
	var frame := MeshKit.new()
	frame.tube(FRONT, Vector3(0, GRIP.y - 0.03, 0.27), 0.026, 0.026, PAINT)
	frame.tube(neck, CRANK, 0.028, 0.028, PAINT)
	frame.tube(Vector3(0, 0.72, 0.17), Vector3(0, 0.56, 0.79), 0.022, 0.022, PAINT)
	frame.tube(CRANK, SEAT - Vector3(0, 0.06, 0), 0.026, 0.026, PAINT)
	frame.tube(CRANK, REAR, 0.02, 0.02, PAINT)
	frame.tube(Vector3(0, 0.6, 0.8), REAR, 0.018, 0.018, PAINT)
	frame.ball(SEAT, Vector3(0.1, 0.045, 0.16), Color("2a2522"))
	frame.tube(Vector3(-GRIP.x, GRIP.y, GRIP.z), GRIP, 0.018, 0.018, METAL)
	for side in [-1.0, 1.0]:
		var grip := Vector3(side * GRIP.x, GRIP.y, GRIP.z)
		frame.tube(grip - Vector3(side * 0.05, 0, 0), grip + Vector3(side * 0.05, 0, 0), 0.026, 0.026, Color("1d1e22"))
		frame.tube(grip + Vector3(-side * 0.06, -0.01, -0.02), grip + Vector3(side * 0.04, -0.04, -0.07), 0.01, 0.01, METAL)
	# Mudguard, luggage rack and rear light: the parts seen while playing.
	frame.box(Vector3(0, 0.76, 1.15), Vector3(0.2, 0.025, 0.42), Color("3a3d45"))
	frame.tube(Vector3(0, 0.75, 1.3), REAR, 0.012, 0.012, Color("3a3d45"))
	frame.box(Vector3(0, 0.6, 1.44), Vector3(0.1, 0.16, 0.03), Color("f7f3e8"))
	frame.lit(1.0).ball(Vector3(0, 0.7, 1.4), Vector3(0.04, 0.04, 0.03), Color("ff2416"))
	frame.halo(Vector3(0, 0.7, 1.44), 0.35, Color("a01408"))
	add_child(frame.build())

	_cranks = Node3D.new()
	_cranks.position = CRANK
	add_child(_cranks)
	var pedals := MeshKit.new()
	pedals.ring(Vector3(0.04, 0, 0), 0.085, 0.02, METAL)
	for side in [-1.0, 1.0]:
		var end := Vector3(side * 0.07, CRANK_LENGTH * side, 0)
		pedals.tube(Vector3(side * 0.05, 0, 0), end, 0.012, 0.012, METAL)
		pedals.box(end + Vector3(side * 0.04, 0, 0), Vector3(0.09, 0.025, 0.08), Color("1d1e22"))
	_cranks.add_child(pedals.build())

	# A plastic bag of fritters swinging from the handlebar.
	_bag = Node3D.new()
	_bag.position = Vector3(-0.15, GRIP.y - 0.02, 0.28)
	add_child(_bag)
	var bag := MeshKit.new()
	bag.tube(Vector3.ZERO, Vector3(0, -0.12, 0), 0.01, 0.05, Color("f4f4f0"))
	bag.ball(Vector3(0, -0.22, 0), Vector3(0.1, 0.12, 0.09), Color("f4f4f0"))
	bag.ball(Vector3(0, -0.17, -0.03), Vector3(0.075, 0.06, 0.07), Color("e0a13a"))
	_bag.add_child(bag.build())


## Turns the moving parts for the distance travelled.
func roll(distance: float) -> void:
	for wheel in _wheels:
		wheel.rotation.x = -fposmod(distance / WHEEL_RADIUS, TAU)
	_cranks.rotation.x = -fposmod(distance * 0.9, TAU)
	_bag.rotation = Vector3(sin(distance * 0.8) * 0.2, 0, sin(distance * 0.55) * 0.25)


func pedal(side: int) -> Vector3:
	var sign := -1.0 if side == 0 else 1.0
	var arm := Vector3(0, CRANK_LENGTH * sign, 0).rotated(Vector3.RIGHT, _cranks.rotation.x)
	return CRANK + arm + Vector3(sign * 0.1, 0.02, 0)
