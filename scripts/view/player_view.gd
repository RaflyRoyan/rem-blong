class_name PlayerView
extends Node3D
## Bejo on his bike. The front wheel touches the ground at the origin.

const WOBBLE_TIME := 0.7
const RIDER_SEAT := Vector3(0, Bike.SEAT.y - Person.HIP_HEIGHT + 0.09, Bike.SEAT.z)

var bike: Bike
var bejo: Person
var extras: PowerUpView

var _tilt: Node3D
var _shadow: MeshInstance3D
var _wobble := 0.0
var _crouch := 0.0


func _ready() -> void:
	_shadow = MeshKit.new().tube(Vector3(0, 0.015, 0.6), Vector3(0, 0.025, 0.6), 0.42, 0.42, Color("4c4e55")).build()
	add_child(_shadow)
	_tilt = Node3D.new()
	add_child(_tilt)
	bike = Bike.new()
	_tilt.add_child(bike)
	bejo = Cast.bejo()
	_tilt.add_child(bejo)
	bejo.shadow.visible = false
	extras = PowerUpView.new(self, _tilt)
	add_child(extras)


## Used for blinking.
func show_body(shown: bool) -> void:
	_tilt.visible = shown


## Lets the ending place Bejo and his bike separately.
func dismount() -> void:
	reset()
	_tilt.transform = Transform3D()
	_shadow.visible = false
	bejo.shadow.visible = true


func stumble() -> void:
	_wobble = WOBBLE_TIME


func reset() -> void:
	extras.reset()
	_wobble = 0.0
	_crouch = 0.0
	position = Vector3.ZERO
	rotation = Vector3.ZERO
	bike.transform = Transform3D()
	bejo.rotation = Vector3.ZERO
	_shadow.visible = true
	bejo.shadow.visible = false


func sync(run: RunState, delta: float) -> void:
	position.x = run.motor.x
	_tilt.position.y = run.motor.height
	_shadow.scale = Vector3.ONE * (1.0 - run.motor.height * 0.3)
	var ducking := run.motor.pose == LaneMotor.Pose.DUCKING
	_crouch = move_toward(_crouch, 1.0 if ducking else 0.0, delta * 8.0)
	_wobble = maxf(_wobble - delta, 0.0)
	var lean := (run.motor.lane * Tuning.LANE_WIDTH - run.motor.x) * -0.18
	_tilt.rotation.z = lean + sin(_wobble * 30.0) * 0.35 * _wobble / WOBBLE_TIME
	ride(run.speed.distance, _crouch)
	if run.motor.pose == LaneMotor.Pose.JUMPING:
		_tilt.rotation.x = cos(run.motor.height / Tuning.JUMP_HEIGHT * PI) * 0.12
		bejo.hips.position.y += 0.08
	else:
		_tilt.rotation.x = 0.0
	if _wobble > 0.0:
		bejo.gasp()
	extras.sync(run.powers, delta)


## Seats Bejo on the bike. Crouch goes from 0 to 1.
func ride(distance: float, crouch := 0.0) -> void:
	bike.roll(distance)
	bejo.stand(0.0)
	bejo.position = RIDER_SEAT
	bejo.torso.rotation.x = lerpf(-0.42, -1.25, crouch)
	bejo.head.rotation.x = lerpf(0.3, 0.95, crouch)
	for side in 2:
		var grip := Vector3(Bike.GRIP.x * Person.SIDES[side], Bike.GRIP.y + 0.01, Bike.GRIP.z)
		bejo.reach_hand(side, grip - RIDER_SEAT)
		bejo.reach_foot(side, bike.pedal(side) - RIDER_SEAT)
