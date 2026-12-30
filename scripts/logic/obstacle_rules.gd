class_name ObstacleRules
## What happens when the rider meets each obstacle.

## A low portal has its bar down and must be jumped. The crossing ones come
## out of a side street. The thrown ones come from neighbours beside the road.
enum Kind { POTHOLE, PUDDLE, PUDDLE_HOLE, SPEED_BUMP, ANGKOT, CAR, PORTAL, PORTAL_LOW, CROSSING_CAR, CROSSING_MOTOR,
		THROWN_SANDAL, THROWN_WATER, THROWN_POT }
enum Outcome { SAFE, SPLASH, STUMBLE, CRASH }

const CROSSING := [Kind.CROSSING_CAR, Kind.CROSSING_MOTOR]
const THROWN := [Kind.THROWN_SANDAL, Kind.THROWN_WATER, Kind.THROWN_POT]
## Meters per second.
const CROSSING_SPEED := 7.0


static func resolve(kind: Kind, pose: LaneMotor.Pose, from_side: bool) -> Outcome:
	var jumping := pose == LaneMotor.Pose.JUMPING
	match kind:
		Kind.POTHOLE, Kind.PUDDLE_HOLE, Kind.SPEED_BUMP, Kind.THROWN_POT:
			return Outcome.SAFE if jumping else Outcome.STUMBLE
		Kind.PUDDLE:
			return Outcome.SAFE if jumping else Outcome.SPLASH
		Kind.THROWN_SANDAL:
			return Outcome.SAFE if pose == LaneMotor.Pose.DUCKING else Outcome.STUMBLE
		Kind.THROWN_WATER:
			return Outcome.STUMBLE
		Kind.ANGKOT, Kind.CAR:
			return Outcome.STUMBLE if from_side else Outcome.CRASH
		Kind.PORTAL:
			return Outcome.SAFE if pose == LaneMotor.Pose.DUCKING else Outcome.CRASH
		Kind.PORTAL_LOW:
			return Outcome.SAFE if jumping else Outcome.CRASH
		Kind.CROSSING_CAR, Kind.CROSSING_MOTOR:
			return Outcome.CRASH
	return Outcome.SAFE


## Length along the road, starting at the obstacle's near edge.
static func length_of(kind: Kind) -> float:
	match kind:
		Kind.SPEED_BUMP:
			return 0.6
		Kind.ANGKOT, Kind.CAR:
			return 4.5
		Kind.PORTAL, Kind.PORTAL_LOW:
			return 0.3
		Kind.CROSSING_CAR:
			return 1.7
		Kind.CROSSING_MOTOR:
			return 0.8
		Kind.THROWN_SANDAL:
			return 0.5
		Kind.THROWN_WATER:
			return 1.0
		Kind.THROWN_POT:
			return 0.7
	return 1.5


static func is_full_width(kind: Kind) -> bool:
	return kind in [Kind.SPEED_BUMP, Kind.PORTAL, Kind.PORTAL_LOW]


## Whether an obstacle is in this lane when the rider gets there. A crossing
## car takes the middle lane and the one it is heading for. What is still in a hand is in no lane.
static func covers(item: Dictionary, lane: int) -> bool:
	if item.kind == Kind.CROSSING_CAR:
		return lane == 0 or lane == item.way
	if item.kind in THROWN and not item.has("heard"):
		return false
	return item.lane == lane or is_full_width(item.kind)


## Whether hitting it with enough force sends it flying.
static func is_loose(kind: Kind) -> bool:
	return kind in [Kind.ANGKOT, Kind.CAR, Kind.PORTAL, Kind.PORTAL_LOW] or kind in CROSSING


## Where the middle of a crossing vehicle is, this many seconds before the
## rider arrives. Way is 1 when it drives to the right.
static func crossing_x(item: Dictionary, time: float) -> float:
	var goal: float = item.way * 0.5 if item.kind == Kind.CROSSING_CAR else float(item.lane)
	return goal * Tuning.LANE_WIDTH - item.way * CROSSING_SPEED * time
