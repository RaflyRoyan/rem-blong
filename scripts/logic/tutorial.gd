class_name Tutorial
extends RefCounted
## Decides which hint a first-time rider needs right now.
## Made for the road in ChunkLibrary.tutorial().

const G := GestureReader.Gesture
const K := ObstacleRules.Kind


## RIGHT stands for a swipe to either side.
func hint(run: RunState) -> GestureReader.Gesture:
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


## Time nearly stops until the rider makes the move that is needed.
func time_scale(run: RunState) -> float:
	return 1.0 if hint(run) == G.NONE else Tuning.TUTORIAL_SLOWDOWN


## The last lesson is the portal.
func is_over(run: RunState) -> bool:
	return not run.finished and run.obstacles.any(func(item: Dictionary) -> bool:
		return item.kind == K.PORTAL and item.z < run.speed.distance)
