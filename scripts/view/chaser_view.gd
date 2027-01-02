class_name ChaserView
extends Node3D
## The angry neighbours running behind the bike.

## Drawn closer than they are, so they come into view after a stumble
## and stay behind the camera at the normal gap.
const DRAWN_GAP := 0.4
## How fast they close in on screen, in meters of gap per second.
const CLOSING_SPEED := 16.0
const BOOST_LEAD := 10.0
const SPREAD := [Vector2(-1.5, 0.3), Vector2(-0.6, 1.0), Vector2(0.7, 0.8), Vector2(1.6, 0.0)]

## While Bejo flies they run after his bike, just in view below him.
const UNDER_KITE := -3.5
## They drop back this many seconds before he lands, to be behind the
## camera again when it comes down.
const DROP_BACK := 1.9

var people: Array[Person] = []

var _time := 0.0
var _gap := Tuning.GAP_NORMAL
var _path: CrowdPath


func _ready() -> void:
	for i in Cast.WARGA.size():
		var person := Cast.warga(i)
		add_child(person)
		people.append(person)
	reset()


func reset() -> void:
	_gap = Tuning.GAP_NORMAL
	_path = CrowdPath.new(_spots())
	# Their hands are empty during the contest, and that can be skipped.
	for person in people:
		person.visible = true
		person.prop.visible = true


## Where one neighbour runs for a gap in meters.
static func spot(index: int, gap: float) -> Vector3:
	return Vector3(SPREAD[index].x, 0, 1.4 + gap * DRAWN_GAP + SPREAD[index].y)


func sync(run: RunState, delta: float) -> void:
	_time += delta
	# Jamu leaves them behind for a moment.
	var lead := BOOST_LEAD * (run.powers.boost() - 1.0) / (PowerUps.JAMU_SPEED - 1.0)
	var chases_bike := run.flight.height() > Flight.HEIGHT / 2.0 and run.flight.seconds_left() > DROP_BACK
	_gap = move_toward(_gap, UNDER_KITE if chases_bike else run.chase.gap + lead, CLOSING_SPEED * delta)
	var speed := run.speed.current_speed(0)
	var spots := _spots()
	var before := _path.xs.duplicate()
	_path.advance(delta, run.speed.distance, speed, run.obstacles, spots)
	for i in people.size():
		var person := people[i]
		var place := run.speed.distance - spots[i].y
		person.position = Vector3(_path.xs[i], 0, spots[i].y)
		person.run(_time + i * 0.17, true)
		person.crouch(CrowdPath.duck(run.obstacles, place, speed))
		person.leap(CrowdPath.hop(run.obstacles, place, _path.xs[i], speed))
		person.head.rotation.x += 0.7 * run.flight.height() / Flight.HEIGHT
		# They turn towards where they swerve.
		var sideways: float = (_path.xs[i] - before[i]) / maxf(delta, 0.001)
		person.rotation.y = lerpf(person.rotation.y, sideways * -0.09, minf(delta * 12.0, 1.0))


func _spots() -> Array[Vector2]:
	var spots: Array[Vector2] = []
	for i in people.size():
		var at := spot(i, _gap)
		spots.append(Vector2(at.x, at.z))
	return spots
