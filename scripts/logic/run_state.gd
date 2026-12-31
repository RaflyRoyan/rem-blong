class_name RunState
extends RefCounted
## One run from start to finish, without any graphics.
##
## Obstacles are {kind, lane, z, sudden}, pickups are {kind, lane, z}.
## Portals may be "moving", and crossing vehicles have a "way". So has
## what neighbours throw; its lane is only known once it is "heard".
## Those with "air" can only be reached under the kite.
## z is the distance from the start of the run to the item's near edge.

const MAX_STEP := 1.0 / 60.0

## What a neighbour shouts, and the sound of the throw.
const THROW_SOUNDS := {
	ObstacleRules.Kind.THROWN_SANDAL: ["teriak_sandal", "lempar"],
	ObstacleRules.Kind.THROWN_WATER: ["teriak_air", "siram"],
	ObstacleRules.Kind.THROWN_POT: ["teriak_panci", "lempar_panci"],
}

var speed := SpeedModel.new()
var chase := ChaseModel.new()
var motor := LaneMotor.new()
var powers := PowerUps.new()
var flight := Flight.new()
var coins := 0
## With the basket every so many coins bring one more. 0 is never.
var bonus_every := 0
var obstacles: Array = []
var pickups: Array = []
## Where side streets begin.
var crossings: Array[float] = []
var finished := false
var finish_reason := ""

## Parts of the road as {from, slope, setting, height}, in order. Height is
## that of the near edge.
var _parts: Array = []
var _picker: ChunkPicker
var _filled := Tuning.LEAD_IN
var _last_horn := -INF
var _picked_up := 0


## Without a picker the road stays empty and flat.
func _init(picker: ChunkPicker = null) -> void:
	_picker = picker
	_parts.append({"from": -INF, "slope": 0, "setting": "gang", "height": 0.0})
	_fill()


func filled_to() -> float:
	return _filled


## 1 is uphill, -1 is downhill.
func slope_at(distance: float) -> int:
	return _part_at(distance).slope


func setting_at(distance: float) -> String:
	return _part_at(distance).setting


func height_at(distance: float) -> float:
	var part := _part_at(distance)
	if part.slope == 0:
		return part.height
	return part.height + (distance - part.from) * part.slope * Tuning.SLOPE_RATE


## Moves the run forward and returns what happened as [{type, item}].
## Long frames are split up so nothing on the road can be skipped.
func advance(delta: float, slope: int) -> Array:
	var events: Array = []
	while delta > 0.0 and not finished:
		var step := minf(delta, MAX_STEP)
		delta -= step
		_step(step, slope, events)
	_fill()
	return events


func _part_at(distance: float) -> Dictionary:
	for i in range(_parts.size() - 1, 0, -1):
		if distance >= _parts[i].from:
			return _parts[i]
	return _parts[0]


## Adds road ahead and drops what is far behind.
func _fill() -> void:
	while _picker != null and _filled < speed.distance + Tuning.ROAD_AHEAD:
		var next := _picker.next(_filled)
		var chunk: Dictionary = next.chunk
		if next.spacer > 0.0:
			_add_part(_filled, 0, chunk.setting)
		_add_part(next.start_z, chunk.slope, chunk.setting)
		if chunk.has("crossing"):
			crossings.append(next.start_z + chunk.crossing)
		for item: Dictionary in chunk.obstacles:
			var placed := _moved(item, next.start_z)
			if not _blocks_landing(placed):
				obstacles.append(placed)
		for item: Dictionary in chunk.pickups:
			pickups.append(_moved(item, next.start_z))
		_filled = next.start_z + Tuning.CHUNK_LENGTH
	var limit := speed.distance - Tuning.ROAD_BEHIND
	var is_near := func(item: Dictionary) -> bool: return item.z > limit and not item.has("thrown")
	obstacles = obstacles.filter(is_near)
	pickups = pickups.filter(is_near)
	while not crossings.is_empty() and crossings[0] < speed.distance - Tuning.SCENERY_BEHIND:
		crossings.pop_front()
	while _parts.size() > 1 and _parts[1].from < speed.distance - Tuning.SCENERY_BEHIND:
		_parts.pop_front()


func _add_part(from: float, slope: int, setting: String) -> void:
	_parts.append({"from": from, "slope": slope, "setting": setting, "height": height_at(from)})


func _blocks_landing(item: Dictionary) -> bool:
	var strip := flight.landing_strip()
	return item.z < strip.y and item.z + ObstacleRules.length_of(item.kind) > strip.x


static func _moved(item: Dictionary, by: float) -> Dictionary:
	var copy := item.duplicate()
	copy.z += by
	return copy


func _step(delta: float, slope: int, events: Array) -> void:
	var from := speed.distance
	var flying := flight.is_on()
	powers.paused = flying
	powers.advance(delta)
	speed.boost = powers.boost()
	chase.distracted = flying or powers.is_active("gorengan")
	motor.advance(delta)
	chase.move_to(from)
	chase.advance(delta, slope == 1)
	speed.advance(delta, slope)
	flight.move_to(speed.distance)
	motor.flying = flight.is_on()
	_collect(from, events)
	if flight.is_on():
		return
	_honk(slope, events)
	_announce(slope, events)
	_throw_things(events)
	_meet_obstacles(from, events)


## A car the rider is heading for warns them once.
func _honk(slope: int, events: Array) -> void:
	if speed.distance < _last_horn + Tuning.HORN_EVERY:
		return
	var reach := speed.distance + speed.current_speed(slope) * Tuning.HORN_TIME
	for item: Dictionary in obstacles:
		if item.kind not in [ObstacleRules.Kind.ANGKOT, ObstacleRules.Kind.CAR]:
			continue
		if item.lane == motor.occupied_lane() and item.z > speed.distance and item.z <= reach:
			_last_horn = speed.distance
			events.append({"type": "horn", "item": item})
			return


## A portal that comes to rest and a vehicle about to cross can be heard.
func _announce(slope: int, events: Array) -> void:
	for item: Dictionary in obstacles:
		var is_crossing: bool = item.kind in ObstacleRules.CROSSING
		if item.has("heard") or not (is_crossing or item.has("moving")):
			continue
		var time: float = (item.z - speed.distance) / speed.current_speed(slope)
		if time <= (Tuning.CROSSING_WARNING if is_crossing else Tuning.PORTAL_RESTS_AT):
			item.heard = true
			var sound := "horn" if item.kind == ObstacleRules.Kind.CROSSING_CAR else "horn_motor"
			events.append({"type": sound if is_crossing else "portal_rests", "item": item})


## Whoever stands beside the road shouts first, then aims at the lane the
## rider is heading for.
func _throw_things(events: Array) -> void:
	for item: Dictionary in obstacles:
		if item.kind not in ObstacleRules.THROWN or item.has("heard") or item.z < speed.distance:
			continue
		var time: float = (item.z - speed.distance) / speed.current_speed(0)
		if time <= Tuning.SHOUT_TIME and not item.has("shouted"):
			item.shouted = true
			events.append({"type": THROW_SOUNDS[item.kind][0], "item": item})
		if time <= Tuning.THROW_TIME:
			item.heard = true
			item.lane = motor.lane
			events.append({"type": THROW_SOUNDS[item.kind][1], "item": item})


func _collect(from: float, events: Array) -> void:
	var flying := flight.is_on()
	for item: Dictionary in pickups:
		if item.has("air") != flying:
			continue
		var pulled: bool = item.kind == "coin" and powers.is_active("magnet")
		if item.has("taken") or (item.lane != motor.occupied_lane() and not pulled):
			continue
		if item.z <= from or item.z > speed.distance:
			continue
		item.taken = true
		if item.kind == "coin":
			coins += 1
			_picked_up += 1
			if bonus_every > 0 and _picked_up % bonus_every == 0:
				coins += 1
				item.bonus = true
		elif item.kind == Flight.KIND:
			_take_off()
			events.append({"type": item.kind, "item": item})
			return
		else:
			powers.take(item.kind)
		events.append({"type": item.kind, "item": item})


func _take_off() -> void:
	flight.start(speed.distance, speed.current_speed(0) / speed.boost)
	motor.flying = true
	pickups.append_array(flight.coins(motor.lane))
	obstacles = obstacles.filter(func(item: Dictionary) -> bool: return not _blocks_landing(item))


func _meet_obstacles(from: float, events: Array) -> void:
	for item: Dictionary in obstacles:
		if finished:
			return
		if item.has("met") or speed.distance < item.z:
			continue
		if from > item.z + ObstacleRules.length_of(item.kind):
			continue
		var full_width := ObstacleRules.is_full_width(item.kind)
		if not ObstacleRules.covers(item, motor.occupied_lane()):
			continue
		var from_side: bool = from > item.z
		var outcome := ObstacleRules.resolve(item.kind, motor.pose, from_side)
		# A hole can still catch a rider who lands in it, so a safe pass
		# only settles obstacles that span the whole road.
		if outcome != ObstacleRules.Outcome.SAFE or full_width:
			item.met = true
		_apply(outcome, item, events)


func _apply(outcome: ObstacleRules.Outcome, item: Dictionary, events: Array) -> void:
	if outcome in [ObstacleRules.Outcome.STUMBLE, ObstacleRules.Outcome.CRASH]:
		if powers.is_safe():
			_throw(item, events)
			return
		if powers.use_helmet():
			events.append({"type": "helm_off", "item": item})
			if outcome == ObstacleRules.Outcome.CRASH:
				_throw(item, events)
			elif item.kind in [ObstacleRules.Kind.ANGKOT, ObstacleRules.Kind.CAR]:
				motor.bounce_back()
			return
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


## Knocks something off the road. Holes and bumps are just ridden over.
func _throw(item: Dictionary, events: Array) -> void:
	if ObstacleRules.is_loose(item.kind):
		item.thrown = true
		events.append({"type": "smash", "item": item})
	elif item.kind in ObstacleRules.THROWN:
		events.append({"type": "bounced", "item": item})


func _finish(reason: String, item: Dictionary, events: Array) -> void:
	finished = true
	finish_reason = reason
	events.append({"type": reason, "item": item})
