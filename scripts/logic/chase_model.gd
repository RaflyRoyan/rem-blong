class_name ChaseModel
extends RefCounted
## How far behind the angry neighbours are.

var gap := Tuning.GAP_NORMAL


## Dragging means climbing or braking. It lets the crowd gain a little,
## but only a stumble can get the rider caught.
func advance(delta: float, dragging: bool) -> void:
	if not dragging:
		gap = minf(gap + Tuning.GAP_RECOVERY * delta, Tuning.GAP_NORMAL)
	elif gap > Tuning.GAP_DRAG_FLOOR:
		gap = maxf(gap - Tuning.GAP_DRAG * delta, Tuning.GAP_DRAG_FLOOR)


## Returns true when the stumble gets the rider caught.
func stumble() -> bool:
	gap = maxf(gap - Tuning.STUMBLE_COST, 0.0)
	return gap <= 0.0
