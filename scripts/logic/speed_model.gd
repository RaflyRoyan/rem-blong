class_name SpeedModel
extends RefCounted
## How fast the bike rolls. Slope is -1 downhill, 0 flat, 1 uphill.

var distance := 0.0
## How many times faster than usual, set by the jamu.
var boost := 1.0


func current_speed(slope: int) -> float:
	return _flat_speed() * (1.0 - Tuning.SLOPE_FACTOR * slope) * boost


func _flat_speed() -> float:
	if distance < Tuning.BRISK_SPEED_AT:
		return remap(maxf(distance, 0.0), 0.0, Tuning.BRISK_SPEED_AT, Tuning.START_SPEED, Tuning.BRISK_SPEED)
	return remap(minf(distance, Tuning.TOP_SPEED_AT), Tuning.BRISK_SPEED_AT, Tuning.TOP_SPEED_AT,
			Tuning.BRISK_SPEED, Tuning.TOP_SPEED)


func advance(delta: float, slope: int) -> float:
	var travelled := current_speed(slope) * delta
	distance += travelled
	return travelled
