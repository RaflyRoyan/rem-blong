class_name PlayerView
extends Node3D
## The rider and his bike. The front wheel touches the ground at the origin.

const WOBBLE_TIME := 0.7

var _body: Node3D
var _rider: Node3D
var _foot: MeshInstance3D
var _shadow: MeshInstance3D
var _wheels: Array[Node3D] = []
var _wobble := 0.0


func _ready() -> void:
	_shadow = GreyBox.cylinder(self, 0.5, 0.01, Color("3c3e44"), Vector3(0, 0.03, 0.6))
	_body = Node3D.new()
	add_child(_body)
	for z in [0.0, 1.2]:
		var wheel := Node3D.new()
		wheel.position = Vector3(0, 0.35, z)
		_body.add_child(wheel)
		_wheels.append(wheel)
		var tyre := GreyBox.cylinder(wheel, 0.35, 0.08, Color("202226"))
		tyre.rotation_degrees.z = 90
		GreyBox.box(wheel, Vector3(0.1, 0.55, 0.06), Color("d0d0d0"))
	GreyBox.box(_body, Vector3(0.08, 0.1, 1.1), Color("e8642c"), Vector3(0, 0.6, 0.6))
	GreyBox.box(_body, Vector3(0.6, 0.06, 0.06), Color("202226"), Vector3(0, 1.0, 0.1))
	_rider = Node3D.new()
	_rider.position = Vector3(0, 0.75, 0.75)
	_body.add_child(_rider)
	GreyBox.capsule(_rider, 0.24, 0.85, Color("2f6fd6"), Vector3(0, 0.4, 0))
	GreyBox.capsule(_rider, 0.17, 0.36, Color("c98d62"), Vector3(0, 1.0, -0.05))
	_foot = GreyBox.box(_body, Vector3(0.2, 0.1, 0.4), Color("ff6f91"), Vector3(0.4, 0.06, 0.7))
	_foot.visible = false


func stumble() -> void:
	_wobble = WOBBLE_TIME


func sync(run: RunState, delta: float) -> void:
	position.x = run.motor.x
	_body.position.y = run.motor.height
	var ducking := run.motor.pose == LaneMotor.Pose.DUCKING
	_rider.scale.y = move_toward(_rider.scale.y, 0.45 if ducking else 1.0, delta * 8.0)
	_foot.visible = run.speed.is_braking()
	var lean := (run.motor.lane * Tuning.LANE_WIDTH - run.motor.x) * -0.18
	_wobble = maxf(_wobble - delta, 0.0)
	_body.rotation.z = lean + sin(_wobble * 30.0) * 0.35 * _wobble / WOBBLE_TIME
	for wheel in _wheels:
		wheel.rotation.x = -run.speed.distance / 0.35
	_shadow.scale = Vector3.ONE * (1.0 - run.motor.height * 0.3)
