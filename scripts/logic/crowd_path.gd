class_name CrowdPath
extends RefCounted
## How the chasing neighbours get past what is on the road: around
## vehicles, over holes and bumps, and under portals.
##
## A spot is Vector2(usual x, meters behind the bike's front wheel).
## A place is a distance along the road.

## Keeps shoulders clear of a vehicle, measured from its middle.
const VEHICLE_CLEARANCE := 1.2
const ROAD_HALF_WIDTH := 2.6
const BODY := 0.5
const LOOK_AHEAD_TIME := 1.2
const DODGE_SPEED := 8.0
const RETURN_SPEED := 4.0
const HOP_TIME := 0.5
const HOP_HEIGHT := 0.75
const DUCK_MARGIN := 0.7
const DUCK_TIME := 0.2

## Where everyone is across the road.
var xs: Array[float] = []


func _init(spots: Array[Vector2]) -> void:
	for spot in spots:
		xs.append(spot.x)


func advance(delta: float, distance: float, speed: float, obstacles: Array, spots: Array[Vector2]) -> void:
	for i in xs.size():
		var place := distance - spots[i].y
		var avoided := _lanes_to_avoid(obstacles, place - BODY, place + BODY + speed * LOOK_AHEAD_TIME)
		var goal := _share(spots, _gaps(avoided))[i]
		var pace := RETURN_SPEED if avoided.is_empty() else DODGE_SPEED
		# Nobody crosses in front of a vehicle they would reach before they
		# are past it, nor through one that is beside them.
		var crossing := speed * absf(goal - xs[i]) / DODGE_SPEED
		var room := _nearest(_gaps(_lanes_blocked(obstacles, place - BODY, place + BODY + crossing)), xs[i])
		xs[i] = move_toward(xs[i], clampf(goal, room.x, room.y), pace * delta)


## How high someone at this place jumps, in meters.
static func hop(obstacles: Array, place: float, x: float, speed: float) -> float:
	var height := 0.0
	for item: Dictionary in obstacles:
		var share := 1.0
		match item.kind:
			ObstacleRules.Kind.POTHOLE, ObstacleRules.Kind.PUDDLE, ObstacleRules.Kind.PUDDLE_HOLE:
				share = smoothstep(1.4, 1.0, absf(x - item.lane * Tuning.LANE_WIDTH))
			ObstacleRules.Kind.THROWN_POT:
				if not item.has("heard") or item.has("met"):
					continue
				share = smoothstep(1.0, 0.6, absf(x - item.lane * Tuning.LANE_WIDTH))
			ObstacleRules.Kind.SPEED_BUMP, ObstacleRules.Kind.PORTAL_LOW:
				pass
			_:
				continue
		var length := ObstacleRules.length_of(item.kind)
		var reach := maxf(speed * HOP_TIME, length * 2.5)
		var progress: float = (place - item.z - length / 2.0) / reach + 0.5
		if progress > 0.0 and progress < 1.0:
			height = maxf(height, 4.0 * HOP_HEIGHT * progress * (1.0 - progress) * share)
	return height


## How far someone at this place bends down, from 0 to 1.
static func duck(obstacles: Array, place: float, speed: float) -> float:
	var amount := 0.0
	for item: Dictionary in obstacles:
		if item.kind != ObstacleRules.Kind.PORTAL:
			continue
		var length := ObstacleRules.length_of(item.kind)
		var away: float = absf(place - item.z - length / 2.0) - length / 2.0 - DUCK_MARGIN
		amount = maxf(amount, 1.0 - clampf(away / (speed * DUCK_TIME), 0.0, 1.0))
	return amount


static func _is_vehicle(item: Dictionary) -> bool:
	return item.kind in [ObstacleRules.Kind.ANGKOT, ObstacleRules.Kind.CAR] or item.kind in ObstacleRules.CROSSING


static func _lanes_blocked(obstacles: Array, from: float, to: float) -> Array:
	var lanes: Array = []
	for item: Dictionary in obstacles:
		if _is_vehicle(item) and item.z < to and item.z + ObstacleRules.length_of(item.kind) > from:
			for lane: int in Fairness.LANES:
				if ObstacleRules.covers(item, lane) and lane not in lanes:
					lanes.append(lane)
	return lanes


## Lanes to stay out of. Looks past the nearest vehicles for as long as
## one lane is still open all the way.
static func _lanes_to_avoid(obstacles: Array, from: float, to: float) -> Array:
	var starts: Array = []
	for item: Dictionary in obstacles:
		if _is_vehicle(item) and item.z < to and item.z + ObstacleRules.length_of(item.kind) > from:
			starts.append(item.z)
	starts.sort()
	var lanes: Array = []
	for start: float in starts:
		var more := _lanes_blocked(obstacles, from, start + 0.01)
		if more.size() > 2:
			break
		lanes = more
	return lanes


## The open stretches across the road, as Vector2(left, right).
static func _gaps(lanes: Array) -> Array[Vector2]:
	var gaps: Array[Vector2] = []
	var left := -ROAD_HALF_WIDTH
	for lane: int in [-1, 0, 1]:
		if lane in lanes:
			var middle := lane * Tuning.LANE_WIDTH
			if middle - VEHICLE_CLEARANCE > left:
				gaps.append(Vector2(left, middle - VEHICLE_CLEARANCE))
			left = middle + VEHICLE_CLEARANCE
	if left < ROAD_HALF_WIDTH:
		gaps.append(Vector2(left, ROAD_HALF_WIDTH))
	return gaps


static func _nearest(gaps: Array[Vector2], x: float) -> Vector2:
	var best := gaps[0]
	for gap in gaps:
		if absf(clampf(x, gap.x, gap.y) - x) < absf(clampf(x, best.x, best.y) - x):
			best = gap
	return best


## Sends everyone to the nearest open stretch, spread out if it is narrow.
static func _share(spots: Array[Vector2], gaps: Array[Vector2]) -> Array[float]:
	var goals: Array[float] = []
	goals.resize(spots.size())
	for gap in gaps:
		var group := range(spots.size()).filter(func(i: int) -> bool: return _nearest(gaps, spots[i].x) == gap)
		group.sort_custom(func(a: int, b: int) -> bool: return spots[a].x < spots[b].x)
		var fits := group.all(func(i: int) -> bool: return spots[i].x >= gap.x and spots[i].x <= gap.y)
		for order in group.size():
			var i: int = group[order]
			if fits:
				goals[i] = spots[i].x
			elif group.size() == 1:
				goals[i] = clampf(spots[i].x, gap.x, gap.y)
			else:
				# Use no more room than the group needs, on its own side.
				var width := minf(gap.y - gap.x, (group.size() - 1) * 0.7)
				var middle := clampf(spots[group[0]].x, gap.x + width / 2.0, gap.y - width / 2.0)
				goals[i] = middle - width / 2.0 + width * order / (group.size() - 1)
	return goals
