class_name PowerUps
extends RefCounted
## What the items on the road do for the rider. They work the moment they
## are picked up.

const KINDS := ["helm", "magnet", "gorengan", "jamu"]
## Seconds. The helmet stays on until it is needed.
const TIMES := {"magnet": 8.0, "gorengan": 6.0, "jamu": 4.0}
const JAMU_SPEED := 1.5
## Seconds to get up to speed and to slow down again.
const SPEEDING_UP := 0.3
const SLOWING_DOWN := 0.6
## Nothing can hurt the rider for this long after jamu or a lost helmet.
const GRACE := 1.0

## Set while the kite carries the rider: the time of all items stands still.
var paused := false

var _left := {}
var _grace := 0.0
var _boost := 0.0


func take(kind: String) -> void:
	_left[kind] = TIMES.get(kind, INF)


func advance(delta: float) -> void:
	_grace = maxf(_grace - delta, 0.0)
	if paused:
		_boost = maxf(_boost - delta / SLOWING_DOWN, 0.0)
		return
	for kind: String in _left.keys():
		_left[kind] -= delta
		if _left[kind] <= 0.0:
			_left.erase(kind)
			if kind == "jamu":
				_grace = GRACE
	var goal := clampf(_left.get("jamu", 0.0) / SLOWING_DOWN, 0.0, 1.0)
	_boost = minf(goal, _boost + delta / SPEEDING_UP)


func is_active(kind: String) -> bool:
	return _left.has(kind)


## What is left of an item, from 1 to 0.
func left(kind: String) -> float:
	return clampf(_left.get(kind, 0.0) / TIMES.get(kind, 1.0), 0.0, 1.0)


func seconds_left(kind: String) -> float:
	return _left.get(kind, 0.0)


## How many times faster the bike goes.
func boost() -> float:
	return lerpf(1.0, JAMU_SPEED, _boost)


func is_safe() -> bool:
	return is_active("jamu") or _grace > 0.0


## Safe, but not for much longer.
func is_safety_ending() -> bool:
	return _grace > 0.0 and not is_active("jamu")


## Returns true when a helmet took the blow.
func use_helmet() -> bool:
	if not _left.erase("helm"):
		return false
	_grace = GRACE
	return true
