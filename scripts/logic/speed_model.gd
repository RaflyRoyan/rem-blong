class_name SpeedModel
extends RefCounted
## How fast the bike rolls. Slope is -1 downhill, 0 flat, 1 uphill.

var distance := 0.0
var sandals := Tuning.MAX_SANDALS
## How many times faster than usual, set by the jamu.
var boost := 1.0

var _brake_left := 0.0


func current_speed(slope: int) -> float:
	var progress := clampf(distance / Tuning.TOP_SPEED_AT, 0.0, 1.0)
	var speed := lerpf(Tuning.START_SPEED, Tuning.TOP_SPEED, progress)
	speed *= (1.0 - Tuning.SLOPE_FACTOR * slope) * boost
	if is_braking():
		speed *= 1.0 - Tuning.BRAKE_FACTOR
	return speed


func advance(delta: float, slope: int) -> float:
	var travelled := current_speed(slope) * delta
	distance += travelled
	_brake_left = maxf(_brake_left - delta, 0.0)
	if is_zero_approx(_brake_left):
		_brake_left = 0.0
	return travelled


func try_brake() -> bool:
	if is_braking() or sandals <= 0:
		return false
	sandals -= 1
	_brake_left = Tuning.BRAKE_TIME
	return true


func is_braking() -> bool:
	return _brake_left > 0.0


func add_sandal() -> void:
	sandals = mini(sandals + 1, Tuning.MAX_SANDALS)
