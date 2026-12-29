class_name RunState
extends RefCounted
## One run from start to finish, without any graphics.
##
## Obstacles are {kind, lane, z, sudden}, pickups are {kind, lane, z}.
## z is the distance from the start of the run to the item's near edge.

const MAX_STEP := 1.0 / 60.0

var speed := SpeedModel.new()
var chase := ChaseModel.new()
var motor := LaneMotor.new()
var coins := 0
var obstacles: Array = []
var pickups: Array = []
var finished := false
var finish_reason := ""


## Moves the run forward and returns what happened as [{type, item}].
## Long frames are split up so nothing on the road can be skipped.
func advance(delta: float, slope: int) -> Array:
	var events: Array = []
	while delta > 0.0 and not finished:
		var step := minf(delta, MAX_STEP)
		delta -= step
		_step(step, slope, events)
	return events


func _step(delta: float, slope: int, events: Array) -> void:
	var from := speed.distance
	motor.advance(delta)
	chase.advance(delta, slope == 1 or speed.is_braking())
	speed.advance(delta, slope)
	_collect(from, events)
	_meet_obstacles(from, events)


func _collect(from: float, events: Array) -> void:
	for item: Dictionary in pickups:
		if item.has("taken") or item.lane != motor.occupied_lane():
			continue
		if item.z <= from or item.z > speed.distance:
			continue
		item.taken = true
		if item.kind == "coin":
			coins += 1
		else:
			speed.add_sandal()
		events.append({"type": item.kind, "item": item})


func _meet_obstacles(from: float, events: Array) -> void:
	for item: Dictionary in obstacles:
		if finished:
			return
		if item.has("met") or speed.distance < item.z:
			continue
		if from > item.z + ObstacleRules.length_of(item.kind):
			continue
		var full_width := ObstacleRules.is_full_width(item.kind)
		if not full_width and item.lane != motor.occupied_lane():
			continue
		var from_side: bool = from > item.z
		var outcome := ObstacleRules.resolve(item.kind, motor.pose, speed.is_braking(), from_side)
		# A hole can still catch a rider who lands in it, so a safe pass
		# only settles obstacles that span the whole road.
		if outcome != ObstacleRules.Outcome.SAFE or full_width:
			item.met = true
		_apply(outcome, item, events)


func _apply(outcome: ObstacleRules.Outcome, item: Dictionary, events: Array) -> void:
	match outcome:
		ObstacleRules.Outcome.SPLASH:
			events.append({"type": "splash", "item": item})
		ObstacleRules.Outcome.STUMBLE:
			events.append({"type": "stumble", "item": item})
			if item.kind in [ObstacleRules.Kind.ANGKOT, ObstacleRules.Kind.CAR]:
				motor.bounce_back()
			if chase.stumble():
				_finish("caught", item, events)
		ObstacleRules.Outcome.CRASH:
			_finish("crash", item, events)


func _finish(reason: String, item: Dictionary, events: Array) -> void:
	finished = true
	finish_reason = reason
	events.append({"type": reason, "item": item})
