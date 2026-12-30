class_name Fairness
## Checks that the rider can always get through.
##
## A row is every obstacle that starts at the same z.

const LANES := [-1, 0, 1]
const JUMPABLE := [
	ObstacleRules.Kind.POTHOLE,
	ObstacleRules.Kind.PUDDLE,
	ObstacleRules.Kind.PUDDLE_HOLE,
]


## Seconds needed between the end of one row and the start of the next,
## whichever open lane the rider is in. INF when nobody can pass.
static func required_gap(prev_row: Array, next_row: Array) -> float:
	var worst := 0.0
	for from in LANES:
		if _cost(prev_row, from) == INF:
			continue
		var best := INF
		for to in LANES:
			var move := Tuning.REACT_TIME + Tuning.LANE_TIME * absi(to - from)
			best = minf(best, maxf(move, _cost(next_row, to)))
		worst = maxf(worst, best)
	if _is_thrown(prev_row) and _is_thrown(next_row):
		worst = maxf(worst, Tuning.THROW_TIME)
	elif _needs_room(prev_row) or _needs_room(next_row):
		worst = maxf(worst, Tuning.FULL_WIDTH_GAP)
	return worst


static func problems(obstacles: Array, speed: float) -> Array[String]:
	var found: Array[String] = []
	var rows := rows_of(obstacles)
	for i in rows.size():
		var z: float = rows[i][0].z
		if LANES.all(func(lane): return _cost(rows[i], lane) == INF):
			found.append("no way through at %.1f m" % z)
		elif i > 0:
			var gap := (z - end_of(rows[i - 1])) / speed
			var needed := required_gap(rows[i - 1], rows[i])
			if gap < needed - 0.001:
				found.append("%.2f s before %.1f m, needs %.2f s" % [gap, z, needed])
	return found


static func rows_of(obstacles: Array) -> Array:
	var sorted := obstacles.duplicate()
	sorted.sort_custom(func(a, b): return a.z < b.z)
	var rows: Array = []
	for item in sorted:
		if rows.is_empty() or not is_equal_approx(rows[-1][0].z, item.z):
			rows.append([])
		rows[-1].append(item)
	return rows


static func end_of(row: Array) -> float:
	var end := -INF
	for item in row:
		end = maxf(end, item.z + ObstacleRules.length_of(item.kind))
	return end


## Seconds a lane demands by itself: none when clear, a full jump when it
## must be jumped, INF when it is blocked.
static func _cost(row: Array, lane: int) -> float:
	var cost := 0.0
	for item in row:
		if not ObstacleRules.covers(item, lane) or ObstacleRules.is_full_width(item.kind):
			continue
		cost = maxf(cost, Tuning.JUMP_TIME if item.kind in JUMPABLE else INF)
	return cost


## These take longer to read than something that stands in one lane.
static func _needs_room(row: Array) -> bool:
	return row.any(func(item): return ObstacleRules.is_full_width(item.kind) or item.kind in ObstacleRules.CROSSING) or _is_thrown(row)


## Thrown at the lane the rider is in, so any other lane is a way out.
static func _is_thrown(row: Array) -> bool:
	return row.any(func(item): return item.kind in ObstacleRules.THROWN)
