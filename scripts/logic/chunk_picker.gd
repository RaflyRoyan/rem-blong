class_name ChunkPicker
extends RefCounted
## Chooses the next road piece and leaves enough empty road before it.

const PICKUP_SPOTS := [36.0, 20.0, 12.0, 4.0]
const PICKUP_CLEARANCE := 6.0

var _rng := RandomNumberGenerator.new()
var _first: Array
var _last_id := ""
var _last_row: Array = []
var _last_end := -INF
var _next_sandal := Tuning.SANDAL_EVERY
var _next_power_up := Tuning.POWER_UP_EVERY
var _last_power_up := ""


## The road opens with the chunks in first, then becomes random.
func _init(rng_seed: int, first: Array = []) -> void:
	_rng.seed = rng_seed
	_first = first.duplicate()


## at_distance is where the road ends so far. The returned chunk starts at
## start_z, after spacer meters of empty road.
func next(at_distance: float) -> Dictionary:
	var is_lesson := not _first.is_empty()
	var chunk := _pick(at_distance)
	var spacer := _spacer_for(chunk, at_distance)
	var start := at_distance + spacer
	if start + Tuning.CHUNK_LENGTH > _next_sandal and _add_pickup(chunk, "sandal"):
		_next_sandal += Tuning.SANDAL_EVERY
	if not is_lesson and start + Tuning.CHUNK_LENGTH > _next_power_up:
		var others := PowerUps.KINDS.filter(func(kind: String) -> bool: return kind != _last_power_up)
		var power_up: String = others[_rng.randi_range(0, others.size() - 1)]
		if _add_pickup(chunk, power_up):
			_last_power_up = power_up
			_next_power_up += Tuning.POWER_UP_EVERY
	var rows := Fairness.rows_of(chunk.obstacles)
	if not rows.is_empty():
		_last_row = rows[-1]
		_last_end = start + Fairness.end_of(rows[-1])
	_last_id = chunk.id
	return {"chunk": chunk, "spacer": spacer, "start_z": start}


func _pick(at_distance: float) -> Dictionary:
	if not _first.is_empty():
		return _first.pop_front()
	var setting := "gang" if int(at_distance / Tuning.SETTING_LENGTH) % 2 == 0 else "jalan"
	var easiest := 1 if at_distance < Tuning.EASY_UNTIL else 2
	var hardest := 1
	if at_distance >= Tuning.HARD_FROM:
		hardest = 3
	elif at_distance >= Tuning.MEDIUM_FROM:
		hardest = 2
	var choices := ChunkLibrary.all().filter(func(chunk: Dictionary) -> bool:
		return (chunk.setting == setting and chunk.id != _last_id
				and chunk.difficulty >= easiest and chunk.difficulty <= hardest))
	return choices[_rng.randi_range(0, choices.size() - 1)]


func _spacer_for(chunk: Dictionary, at_distance: float) -> float:
	var rows := Fairness.rows_of(chunk.obstacles)
	if rows.is_empty() or _last_row.is_empty():
		return 0.0
	# Assume the worst: downhill, and as fast as the end of this chunk.
	var model := SpeedModel.new()
	model.distance = at_distance + 2.0 * Tuning.CHUNK_LENGTH
	var needed := Fairness.required_gap(_last_row, rows[0]) * model.current_speed(-1)
	var available: float = at_distance + rows[0][0].z - _last_end
	return maxf(needed - available, 0.0)


func _add_pickup(chunk: Dictionary, kind: String) -> bool:
	var spots: Array = []
	for z in PICKUP_SPOTS:
		for lane in Fairness.LANES:
			if _is_clear(chunk, lane, z):
				spots.append({"kind": kind, "lane": lane, "z": z})
	if spots.is_empty():
		return false
	chunk.pickups.append(spots[_rng.randi_range(0, spots.size() - 1)])
	return true


func _is_clear(chunk: Dictionary, lane: int, z: float) -> bool:
	for item in chunk.obstacles:
		if item.lane == lane or ObstacleRules.is_full_width(item.kind):
			var end: float = item.z + ObstacleRules.length_of(item.kind)
			if z > item.z - PICKUP_CLEARANCE and z < end + PICKUP_CLEARANCE:
				return false
	return chunk.pickups.all(func(coin): return coin.lane != lane or absf(coin.z - z) > 2.0)
