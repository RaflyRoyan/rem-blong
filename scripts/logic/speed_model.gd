class_name SpeedModel
extends RefCounted
## How fast the bike rolls. Slope is -1 downhill, 0 flat, 1 uphill.

var distance := 0.0
## How many times faster than usual, set by the jamu.
var boost := 1.0


func current_speed(slope: int) -> float:
	var progress := clampf(distance / Tuning.TOP_SPEED_AT, 0.0, 1.0)
	var speed := lerpf(Tuning.START_SPEED, Tuning.TOP_SPEED, progress)
	return speed * (1.0 - Tuning.SLOPE_FACTOR * slope) * boost


func advance(delta: float, slope: int) -> float:
	var travelled := current_speed(slope) * delta
	distance += travelled
	return travelled
