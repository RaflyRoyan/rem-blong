class_name ObstacleRules
## What happens when the rider meets each obstacle.

enum Kind { POTHOLE, PUDDLE, PUDDLE_HOLE, SPEED_BUMP, ANGKOT, CAR, PORTAL }
enum Outcome { SAFE, SPLASH, STUMBLE, CRASH }


static func resolve(kind: Kind, pose: LaneMotor.Pose, braking: bool, from_side: bool) -> Outcome:
	var jumping := pose == LaneMotor.Pose.JUMPING
	match kind:
		Kind.POTHOLE, Kind.PUDDLE_HOLE:
			return Outcome.SAFE if jumping else Outcome.STUMBLE
		Kind.PUDDLE:
			return Outcome.SAFE if jumping else Outcome.SPLASH
		Kind.SPEED_BUMP:
			return Outcome.SAFE if jumping or braking else Outcome.STUMBLE
		Kind.ANGKOT, Kind.CAR:
			return Outcome.STUMBLE if from_side else Outcome.CRASH
		Kind.PORTAL:
			return Outcome.SAFE if pose == LaneMotor.Pose.DUCKING else Outcome.CRASH
	return Outcome.SAFE


## Length along the road, starting at the obstacle's near edge.
static func length_of(kind: Kind) -> float:
	match kind:
		Kind.SPEED_BUMP:
			return 0.6
		Kind.ANGKOT, Kind.CAR:
			return 4.5
		Kind.PORTAL:
			return 0.3
	return 1.5


static func is_full_width(kind: Kind) -> bool:
	return kind == Kind.SPEED_BUMP or kind == Kind.PORTAL
