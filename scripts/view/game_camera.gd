class_name GameCamera
## Where the camera sits while riding.

const OFFSET := Vector3(0, 4.4, 7.6)
const DIRECTION := Vector3(0, -0.2924, -0.9563)
## Looks further down while Bejo flies, so the bike stays in view.
const SKY_DIRECTION := Vector3(0, -0.5, -0.866)
const FOLLOW := 0.6
## Measured across the screen, so all lanes fit on every phone. From top to
## bottom this is 71 to 79 degrees on a 9:16 screen. Any wider and the crowd
## comes into view at the normal gap on tall phones.
const FOV := 44.0
const FAST_FOV := 50.0
const BOOST_FOV := 5.0
## Degrees per second, so slopes do not make it jump.
const FOV_CHANGE := 6.0


## Boost is how many times faster than usual the jamu makes the bike.
static func fov_for(speed: float, boost := 1.0) -> float:
	return BOOST_FOV * (boost - 1.0) / (PowerUps.JAMU_SPEED - 1.0) + clampf(remap(speed, Tuning.START_SPEED, Tuning.TOP_SPEED, FOV, FAST_FOV), FOV, FAST_FOV)
