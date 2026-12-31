class_name ChaseModel
extends RefCounted
## How far behind the angry neighbours are.

var gap := Tuning.GAP_NORMAL
## Too busy eating to chase, so they fall back and stay there.
var distracted := false
## Meters per second they lose again after a stumble.
var recovery := Tuning.GAP_RECOVERY
## The part of that which is left once they get angrier.
var patience := 1.0


## The further the rider gets, the less the crowd falls back.
func move_to(distance: float) -> void:
	patience = clampf(remap(distance, Tuning.GRUDGE_FROM, Tuning.GRUDGE_FULL, 1.0, Tuning.GRUDGE_RECOVERY),
			Tuning.GRUDGE_RECOVERY, 1.0)


## Climbing lets the crowd gain a little, but only a stumble can get the
## rider caught.
func advance(delta: float, climbing: bool) -> void:
	if distracted:
		gap = Tuning.GAP_NORMAL
	elif not climbing:
		gap = minf(gap + recovery * patience * delta, Tuning.GAP_NORMAL)
	elif gap > Tuning.GAP_DRAG_FLOOR:
		gap = maxf(gap - Tuning.GAP_DRAG * delta, Tuning.GAP_DRAG_FLOOR)


## Returns true when the stumble gets the rider caught.
func stumble() -> bool:
	if distracted:
		return false
	gap = maxf(gap - Tuning.STUMBLE_COST, 0.0)
	return gap <= 0.0
