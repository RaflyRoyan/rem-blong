class_name PlayerView
extends Node3D
## Bejo on his bike. The front wheel touches the ground at the origin.

const WOBBLE_TIME := 0.7
const RIDER_SEAT := Vector3(0, Bike.SEAT.y - Person.HIP_HEIGHT + 0.09, Bike.SEAT.z)

## Where Bejo hangs, from the front wheel.
const HANGING := Vector3(0, 0, 0.5)

var bike: Bike
var bejo: Person
var extras: PowerUpView
var kite: Kite

var _tilt: Node3D
var _shadow: Node3D
var _wobble := 0.0
var _crouch := 0.0
var _time := 0.0
## Steers the bike around things while nobody sits on it.
var _alone: CrowdPath


func _ready() -> void:
	_shadow = MeshKit.contact_shadow(Vector3(0, 0, 0.6), Vector2(0.34, 1.05))
	add_child(_shadow)
	_tilt = Node3D.new()
	add_child(_tilt)
	bike = Bike.new()
	_tilt.add_child(bike)
	MeshKit.cast_shadows(bike)
	bejo = Cast.bejo()
	_tilt.add_child(bejo)
	bejo.shadow.visible = false
	kite = Kite.new()
	add_child(kite)
	extras = PowerUpView.new(self, _tilt)
	add_child(extras)


## Puts Bejo on another bike.
func set_bike(kind: String) -> void:
	if bike.kind == kind:
		return
	bike.free()
	bike = Bike.new(kind)
	_tilt.add_child(bike)
	MeshKit.cast_shadows(bike)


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
	visible = true
	extras.reset()
	_wobble = 0.0
	_crouch = 0.0
	position = Vector3.ZERO
	rotation = Vector3.ZERO
	bike.transform = Transform3D()
	bike.droop(0.0)
	bejo.transform = Transform3D(Basis(), RIDER_SEAT)
	_tilt.transform = Transform3D()
	_alone = null
	kite.visible = false
	_shadow.visible = true
	_shadow.position = Vector3.ZERO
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
	kite.visible = run.flight.is_on()
	_shadow.position = Vector3.ZERO
	_tilt.position.x = 0.0
	_tilt.position.z = 0.0
	if run.flight.is_on():
		_fly(run, delta)
	else:
		_alone = null
	extras.sync(run.powers, delta)


## The middle of Bejo, wherever he is.
func heart() -> Vector3:
	return bejo.global_position + bejo.global_basis.y * 0.8


## Bejo hangs under the kite while the bike finds its own way below.
func _fly(run: RunState, delta: float) -> void:
	_time += delta
	var height := run.flight.height()
	var away := height / Flight.HEIGHT
	var speed := run.speed.current_speed(0)
	var lead := run.flight.bike_lead()
	var spots: Array[Vector2] = [Vector2(run.motor.x, -lead)]
	if _alone == null:
		_alone = CrowdPath.new(spots)
	var before := _alone.xs[0]
	_alone.advance(delta, run.speed.distance, speed, run.obstacles, spots)
	var sideways := (_alone.xs[0] - before) / maxf(delta, 0.001)
	var x := lerpf(_alone.xs[0], run.motor.x, run.flight.landing()) - run.motor.x
	_tilt.position = Vector3(x, CrowdPath.hop(run.obstacles, run.speed.distance + lead, _alone.xs[0], speed), -lead)
	_tilt.rotation = Vector3(0, sideways * -0.05, sideways * -0.04 + sin(_time * 7.0) * 0.05 * away)
	_shadow.position = Vector3(x, 0, -lead)

	# Straight up, even where the road slopes.
	var up := global_basis.inverse() * Vector3.UP
	var swing := (run.motor.lane * Tuning.LANE_WIDTH - run.motor.x) * -0.16
	var hold := smoothstep(0.0, 0.25, away)
	bejo.hang(_time, hold)
	bejo.transform = _tilt.transform.affine_inverse() * Transform3D(Basis(Vector3.BACK, swing * away), RIDER_SEAT.lerp(HANGING, away) + up * height)
	kite.fly(_time, run.flight, _tilt.transform * bejo.position + Vector3(0, Person.HIP_HEIGHT, 0), swing)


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
