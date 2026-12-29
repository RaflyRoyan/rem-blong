class_name GameCamera
## Where the camera sits while riding.

const OFFSET := Vector3(0, 4.4, 7.6)
const DIRECTION := Vector3(0, -0.2924, -0.9563)
const FOLLOW := 0.6
## Measured across the screen, so all lanes fit on every phone. From top to
## bottom this is 71 to 79 degrees on a 9:16 screen. Any wider and the crowd
## comes into view at the normal gap on tall phones.
const FOV := 44.0
const FAST_FOV := 50.0
## Degrees per second, so braking and slopes do not make it jump.
const FOV_CHANGE := 6.0


static func fov_for(speed: float) -> float:
	return clampf(remap(speed, Tuning.START_SPEED, Tuning.TOP_SPEED, FOV, FAST_FOV), FOV, FAST_FOV)
