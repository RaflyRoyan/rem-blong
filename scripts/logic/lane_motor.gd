class_name LaneMotor
extends RefCounted
## Moves the rider between lanes and through jumps and ducks.
## Lanes are -1, 0 and 1 from left to right.

enum Pose { RIDING, JUMPING, DUCKING }

const TIME_EPSILON := 0.0001

var lane := 0
var x := 0.0
var pose := Pose.RIDING
var height := 0.0
## Under the kite there is nothing to jump off or duck behind.
var flying := false

## Seconds to the next lane.
var lane_time := Tuning.LANE_TIME

var _lane_left := 0
var _pose_left := 0.0


func move(dir: int) -> void:
	lane = clampi(lane + dir, -1, 1)


func jump() -> void:
	if pose != Pose.JUMPING and not flying:
		pose = Pose.JUMPING
		_pose_left = Tuning.JUMP_TIME


func duck() -> void:
	if flying:
		return
	pose = Pose.DUCKING
	_pose_left = Tuning.DUCK_TIME
	height = 0.0


## Returns to the lane the rider was in before entering the current one.
func bounce_back() -> void:
	lane = _lane_left


func occupied_lane() -> int:
	return clampi(roundi(x / Tuning.LANE_WIDTH), -1, 1)


func advance(delta: float) -> void:
	var before := occupied_lane()
	x = move_toward(x, lane * Tuning.LANE_WIDTH, Tuning.LANE_WIDTH / lane_time * delta)
	if occupied_lane() != before:
		_lane_left = before
	if pose == Pose.RIDING:
		return
	_pose_left -= delta
	if _pose_left <= TIME_EPSILON:
		pose = Pose.RIDING
		height = 0.0
	elif pose == Pose.JUMPING:
		var progress := 1.0 - _pose_left / Tuning.JUMP_TIME
		height = 4.0 * Tuning.JUMP_HEIGHT * progress * (1.0 - progress)
