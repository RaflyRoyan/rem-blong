class_name Intro
## The opening scene. Every moment is worked out from the time alone, so it
## can be skipped or inspected anywhere.

const CONTEST_SEEN := 2.7
const BRAKE_FAILS := 4.2
## The picture goes from the brake lever to his face, and then to the
## contest he is heading for.
const SHOUTS := 4.7
const HEADS_FOR_IT := 5.4
const CRASHES_THROUGH := 6.0
const STUNNED := 7.2
const ANGRY := 8.0
const ESCAPES := 9.7
const LENGTH := 11.0
## Riding again after losing starts here instead of at 0.
const AGAIN_FROM := ANGRY

## What is heard when, in order.
const CUES := {
	0.15: "bejo_pulang", BRAKE_FAILS + 0.05: "bejo_rem_blong", CRASHES_THROUGH: "smash", ANGRY: "kejar",
}

## Bejo's place on the road at each of the moments above. He never slows down.
const PATH := [
	Vector2(0.0, 33.0), Vector2(CONTEST_SEEN, 25.8), Vector2(BRAKE_FAILS, 21.6), Vector2(CRASHES_THROUGH, 16.4),
	Vector2(ANGRY, 10.0), Vector2(LENGTH, 0.0),
]


static func show(stage: Stage, camera: Camera3D, caption: Caption, time: float) -> void:
	var z := place(time)
	var bejo := stage.player.bejo
	stage.player.position.z = z
	stage.player.visible = _sees_bejo(time)
	stage.player.ride(PATH[0].y - z)
	stage.player.bike.droop(_droop(time))
	_show_contest(stage, time)
	_show_crowd(stage, time)
	if time < CONTEST_SEEN:
		caption.say("Bejo", "Pulang ah. Gorengannya keburu dingin...")
		bejo.head.rotation.z = sin(time * 4.0) * 0.12
		stage.aim(camera, Vector3(1.5, 1.45, z - 3.6), Vector3(0, 1.05, z + 0.6), 32)
	elif time < BRAKE_FAILS:
		caption.say("", "LOMBA MAKAN KERUPUK")
		var nearer := (time - CONTEST_SEEN) * 0.5
		stage.aim(camera, Contest.PLACE + Vector3(0.5, 1.75, 7.6 - nearer), Contest.PLACE + Vector3(0, 1.75, 0), 36)
	elif time < CRASHES_THROUGH:
		caption.say("Bejo", "REM BLONG!!!")
		bejo.gasp()
		bejo.head.rotation.z = sin(time * 40.0) * 0.08
		if time < SHOUTS:
			# Close to the lever, to see it give way.
			stage.aim(camera, Vector3(0.62, 1.12, z - 0.75), Vector3(0.22, 0.97, z + 0.3), 32)
		elif time < HEADS_FOR_IT:
			stage.aim(camera, Vector3(0.6, 1.6, z - 1.5), Vector3(0.06, 1.35, z + 0.6), 42)
		else:
			_aim_at_crash(stage, camera, z)
	elif time < STUNNED:
		caption.say("", "KRAUK!")
		bejo.gasp()
		_aim_at_crash(stage, camera, z)
	elif time < ESCAPES:
		if time < ANGRY:
			caption.say("Warga", "...")
		else:
			caption.say("Warga", "BERHENTI! KEJAR!")
		stage.aim(camera, Contest.PLACE + Vector3(0.5, 1.45, -6.0), Contest.PLACE + Vector3(0, 1.3, 0), 42)
	else:
		caption.say("", "KABUR!")
		var swing := smoothstep(ESCAPES, LENGTH, time)
		var from := Vector3(0, 7.5, 15.0).lerp(GameCamera.OFFSET, swing)
		stage.aim(camera, from, from + GameCamera.DIRECTION * 10.0, GameCamera.FOV)


static func _aim_at_crash(stage: Stage, camera: Camera3D, z: float) -> void:
	stage.aim(camera, Contest.PLACE + Vector3(1.9, 1.9, -6.4), Vector3(0, 1.35, lerpf(z, Contest.PLACE.z, 0.6)), 40)


## Bejo rides past the camera while it looks back at the neighbours, so he is
## left out of that picture.
static func _sees_bejo(time: float) -> bool:
	return time < STUNNED or time >= ESCAPES


## How far Bejo still is from where the run starts.
static func place(time: float) -> float:
	for i in range(1, PATH.size()):
		if time < PATH[i].x:
			return remap(time, PATH[i - 1].x, PATH[i].x, PATH[i - 1].y, PATH[i].y)
	return PATH[-1].y


## How loud the chasing crowd is, from 0 to 1.
static func crowd_level(time: float) -> float:
	return 0.2 * smoothstep(ANGRY - 0.2, ANGRY + 0.2, time) + 0.7 * smoothstep(ESCAPES - 0.2, ESCAPES + 0.2, time)


## The brake holds for a moment when he squeezes it, then hangs loose.
static func _droop(time: float) -> float:
	return smoothstep(BRAKE_FAILS + 0.25, BRAKE_FAILS + 0.4, time)


static func _show_contest(stage: Stage, time: float) -> void:
	if time < CRASHES_THROUGH:
		stage.contest.hang(time)
	else:
		# It comes loose just before the run starts.
		var loose := ESCAPES + 0.4
		var grip := Vector3(Bike.GRIP.x, Bike.GRIP.y, place(minf(time, loose)) + Bike.GRIP.z)
		stage.contest.snag(grip, time - CRASHES_THROUGH, time - loose, _sees_bejo(time))


## The contestants are the ones who chase him.
static func _show_crowd(stage: Stage, time: float) -> void:
	var people := stage.chasers.people
	for i in people.size():
		var person := people[i]
		var spot := Contest.PLACE + Vector3(Contest.SPOTS[i], 0, -Contest.REACH)
		person.visible = true
		person.prop.visible = time >= ANGRY
		person.position = spot
		person.rotation.y = PI
		if time < CRASHES_THROUGH:
			_bite(person, time + i * 0.37)
		elif time < ANGRY:
			# They turn to look after him, mouths still open.
			person.stand(time + i)
			person.gasp()
			person.rotation.y = PI * (1.0 - smoothstep(CRASHES_THROUGH + 0.25 + i * 0.08, STUNNED, time))
		elif time < ESCAPES - 0.5:
			person.scold(time + i * 0.3)
			person.rotation.y = 0.0
			if i == 2:
				person.prop.visible = false
				person.point()
		else:
			var run := smoothstep(ESCAPES - 0.5, LENGTH, time)
			person.run(time + i * 0.17, true)
			person.rotation.y = 0.0
			var height := person.position.y
			person.position = spot.lerp(ChaserView.spot(i, Tuning.GAP_NORMAL), run)
			person.position.y = height


## Hands behind the back, snapping at a cracker that keeps swinging away.
static func _bite(person: Person, time: float) -> void:
	person.stand(time)
	var lunge := maxf(sin(time * 6.0), 0.0)
	person.torso.rotation.x = -0.14 * lunge
	person.head.rotation.x = 0.28 - 0.1 * lunge
	person.head.rotation.z = sin(time * 3.1) * 0.13
	for side in 2:
		person.arms[side].rotation = Vector3(-0.55, 0, Person.SIDES[side] * 0.25)
		person.forearms[side].rotation = Vector3(0.25, 0, Person.SIDES[side] * -0.9)
	person.talk(time)
