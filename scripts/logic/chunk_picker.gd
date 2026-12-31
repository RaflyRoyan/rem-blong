class_name ChunkPicker
extends RefCounted
## Chooses the next road piece and leaves enough empty road before it.

const PICKUP_SPOTS := [36.0, 20.0, 12.0, 4.0]
## Street lamps stand this far apart, and a chunk with a side street starts
## this far after one.
const LAMP_EVERY := 15.0
const CROSSING_AT := 5.0
const PICKUP_CLEARANCE := 6.0
## A kite needs this much empty road to lift the rider.
const TAKE_OFF_ROOM := 19.0
## No other item lies this close behind a kite, for the rider to fly over.
## Long enough for the best kite.
const FLOWN_OVER := 250.0

var _rng := RandomNumberGenerator.new()
var _first: Array
var _last_id := ""
var _was_special := false
var _last_row: Array = []
var _last_end := -INF
var _last_slope := 0
var _next_power_up := Tuning.POWER_UP_FROM
var _next_kite := Tuning.KITE_EVERY
var _flown_to := -INF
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
	# Before the spacer, which depends on the lanes that are open.
	if not is_lesson and _rng.randf() < 0.5:
		_mirror(chunk)
	var spacer := _spacer_for(chunk, at_distance)
	var start := at_distance + spacer
	if chunk.has("crossing"):
		# A side street needs a place between two street lamps.
		start = ceilf((start - CROSSING_AT) / LAMP_EVERY) * LAMP_EVERY + CROSSING_AT
		spacer = start - at_distance
	if not is_lesson and start + Tuning.CHUNK_LENGTH > _next_kite:
		if _add_pickup(chunk, Flight.KIND, TAKE_OFF_ROOM):
			_next_kite += Tuning.KITE_EVERY
			_flown_to = start + FLOWN_OVER
	elif not is_lesson and start + Tuning.CHUNK_LENGTH > _next_power_up and start > _flown_to:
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
	_last_slope = chunk.slope
	_was_special = chunk.has("from")
	return {"chunk": chunk, "spacer": spacer, "start_z": start}


func _pick(at_distance: float) -> Dictionary:
	if not _first.is_empty():
		return _first.pop_front()
	var setting := "gang" if int(at_distance / Tuning.SETTING_LENGTH) % 2 == 0 else "jalan"
	var passed := func(limit: float) -> bool: return at_distance >= limit
	var easiest := 1 + [Tuning.EASY_UNTIL, Tuning.MEDIUM_UNTIL].filter(passed).size()
	var hardest := 1 + [Tuning.MEDIUM_FROM, Tuning.HARD_FROM, Tuning.BRUTAL_FROM].filter(passed).size()
	# The special and the tightest pieces leave little room for a kite.
	var kite_is_due := at_distance + 2.0 * Tuning.CHUNK_LENGTH > _next_kite
	if kite_is_due:
		easiest = mini(easiest, 2)
		hardest = mini(hardest, 3)
	var choices := ChunkLibrary.all().filter(func(chunk: Dictionary) -> bool:
		return (chunk.setting == setting and chunk.id != _last_id
				and chunk.difficulty >= easiest and chunk.difficulty <= hardest
				and not (_was_special and chunk.has("from")) and at_distance >= chunk.get("from", 0.0)
				and not (kite_is_due and chunk.has("from"))))
	if at_distance >= Tuning.CROWDED_FROM:
		choices += choices.filter(func(chunk: Dictionary) -> bool: return chunk.has("from"))
	if at_distance >= Tuning.HARD_UNTIL and not kite_is_due:
		choices = choices.filter(func(chunk: Dictionary) -> bool: return chunk.difficulty == 4 or chunk.has("from"))
	return choices[_rng.randi_range(0, choices.size() - 1)]


## Swaps left and right.
func _mirror(chunk: Dictionary) -> void:
	for item: Dictionary in chunk.obstacles + chunk.pickups:
		item.lane = -item.lane
		if item.has("way"):
			item.way = -item.way


func _spacer_for(chunk: Dictionary, at_distance: float) -> float:
	var rows := Fairness.rows_of(chunk.obstacles)
	if rows.is_empty() or _last_row.is_empty():
		return 0.0
	# Assume the worst: as fast as the end of this chunk, and downhill if either is.
	var model := SpeedModel.new()
	model.distance = at_distance + 2.0 * Tuning.CHUNK_LENGTH
	var needed := Fairness.required_gap(_last_row, rows[0]) * model.current_speed(mini(0, mini(_last_slope, chunk.slope)))
	var available: float = at_distance + rows[0][0].z - _last_end
	return maxf(needed - available, 0.0)


## Room is how much empty road the item needs behind it.
func _add_pickup(chunk: Dictionary, kind: String, room := PICKUP_CLEARANCE) -> bool:
	var spots: Array = []
	for z in PICKUP_SPOTS:
		for lane in Fairness.LANES:
			if z + room <= Tuning.CHUNK_LENGTH + PICKUP_CLEARANCE and _is_clear(chunk, lane, z, room):
				spots.append({"kind": kind, "lane": lane, "z": z})
	if spots.is_empty():
		return false
	chunk.pickups.append(spots[_rng.randi_range(0, spots.size() - 1)])
	return true


func _is_clear(chunk: Dictionary, lane: int, z: float, room: float) -> bool:
	for item in chunk.obstacles:
		if item.kind in ObstacleRules.THROWN or ObstacleRules.covers(item, lane):
			var end: float = item.z + ObstacleRules.length_of(item.kind)
			if z > item.z - room and z < end + PICKUP_CLEARANCE:
				return false
	return chunk.pickups.all(func(coin): return coin.lane != lane or absf(coin.z - z) > 2.0)
