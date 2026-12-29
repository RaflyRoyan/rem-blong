class_name Tutorial
extends RefCounted
## Decides which hint a first-time rider needs right now.
## Made for the road in ChunkLibrary.tutorial().

const G := GestureReader.Gesture
const K := ObstacleRules.Kind

var _went_downhill := false
var _has_braked := false


## RIGHT stands for a swipe to either side.
func hint(run: RunState) -> GestureReader.Gesture:
	var needed := _needed_now(run)
	if needed != G.NONE:
		return needed
	_has_braked = _has_braked or run.speed.is_braking()
	if run.slope_at(run.speed.distance) == -1 and not _has_braked:
		return G.DOUBLE_TAP
	return G.NONE


## Time nearly stops until the rider makes the move that is needed.
func time_scale(run: RunState) -> float:
	return 1.0 if _needed_now(run) == G.NONE else Tuning.TUTORIAL_SLOWDOWN


## The last lesson is the way down.
func is_over(run: RunState) -> bool:
	var downhill := run.slope_at(run.speed.distance) == -1
	_went_downhill = _went_downhill or downhill
	return _went_downhill and not downhill


func _needed_now(run: RunState) -> GestureReader.Gesture:
	var here := run.speed.distance
	var reach := run.speed.current_speed(run.slope_at(here)) * Tuning.TUTORIAL_WINDOW
	for item: Dictionary in run.obstacles:
		if item.z <= here or item.z > here + reach:
			continue
		match item.kind:
			K.CAR:
				if item.lane == run.motor.lane:
					return G.RIGHT
			K.SPEED_BUMP:
				if run.motor.pose != LaneMotor.Pose.JUMPING:
					return G.UP
			K.PORTAL:
				if run.motor.pose != LaneMotor.Pose.DUCKING:
					return G.DOWN
	return G.NONE
