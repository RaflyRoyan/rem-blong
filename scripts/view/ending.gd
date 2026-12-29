class_name Ending
## The losing scene: caught, ear pulled, then lectured by Pak RT.
## Every moment is worked out from the time alone.

const SURROUNDED := 0.7
const EAR_PULLED := 4.0
const LECTURED := 6.0
const LENGTH := 10.0

const BEJO_SPOT := Vector3(0, 0, 2.2)
const CROWD := [Vector3(-0.72, 0, 2.15), Vector3(-1.05, 0, 3.6), Vector3(0.45, 0, 3.7), Vector3(1.3, 0, 3.3)]


static func show(stage: Stage, camera: Camera3D, caption: Caption, time: float, reason: String, line: String) -> void:
	if time < SURROUNDED:
		caption.say("", "GUBRAK!" if reason == "crash" else "KENA KAU!")
		stage.player.rotation.x = sin(time / SURROUNDED * PI) * (-0.3 if reason == "crash" else 0.0)
		stage.player.bejo.gasp()
		for i in stage.chasers.people.size():
			stage.chasers.people[i].run(time + i * 0.17, true)
		return
	var bejo := stage.player.bejo
	stage.player.dismount()
	stage.player.bike.position = Vector3(-1.25, 0.12, 0.9)
	stage.player.bike.rotation = Vector3(0, 0.5, 1.35)
	bejo.position = BEJO_SPOT
	bejo.stand(time)
	bejo.sulk()
	_show_dizziness(stage, time, reason == "crash" and time < EAR_PULLED)
	_show_crowd(stage, time)
	if time < EAR_PULLED:
		caption.say("Bejo", "Ampun! Saya cuma lewat! Rem saya blong!")
		for side in 2:
			bejo.arms[side].rotation = Vector3(2.9, 0, Person.SIDES[side] * 0.4)
			bejo.forearms[side].rotation.x = 0.1
			bejo.hold_hand(side, "open")
		bejo.talk(time)
		stage.aim(camera, Vector3(0.5, 1.6, -2.7), Vector3(0, 1.08, 2.6), 34)
	elif time < LECTURED:
		caption.say("Bejo", "ADUH! ADUH! ADUH!")
		_pull_ear(stage, time)
		bejo.gasp()
		stage.aim(camera, Vector3(0.35, 1.6, -0.95), Vector3(-0.12, 1.32, 2.2), 32)
	else:
		caption.say("Pak RT", line)
		_pull_ear(stage, time)
		bejo.head.rotation.x = -0.35
		var walk := smoothstep(LECTURED, LECTURED + 0.9, time)
		var pak_rt := stage.pak_rt
		pak_rt.visible = true
		pak_rt.position = Vector3(3.2, 0, 1.0).lerp(Vector3(0.78, 0, 1.35), walk)
		pak_rt.rotation.y = lerpf(PI / 2.0, 0.55, walk)
		if walk < 1.0:
			pak_rt.run(time * 0.6)
		else:
			pak_rt.stand(time)
			pak_rt.talk(time)
			# A wagging finger, and one hand on the hip.
			pak_rt.hold_hand(1, "point")
			pak_rt.arms[1].rotation = Vector3(0.9, 0, 0.55)
			pak_rt.forearms[1].rotation = Vector3(1.3, 0, sin(time * 9.0) * 0.3)
			pak_rt.arms[0].rotation = Vector3(-0.35, 0, -0.75)
			pak_rt.forearms[0].rotation = Vector3(0.6, 0, 1.3)
			pak_rt.head.rotation.z = sin(time * 4.5) * 0.07
		stage.aim(camera, Vector3(0.3, 1.55, -2.7), Vector3(0.12, 1.0, 2.0), 32)


## What is said when, in order, as {time: sound}. Lecture is the number of
## Pak RT's line.
static func cues(lecture: int) -> Dictionary:
	return {
		SURROUNDED + 0.1: "marah", SURROUNDED + 0.35: "bejo_ampun",
		EAR_PULLED: "bejo_aduh", LECTURED + 0.45: "pak_rt_%d" % lecture,
	}


## How loud the chasing crowd is, from 0 to 1. The chase is over here.
static func crowd_level(time: float) -> float:
	return 1.0 - smoothstep(SURROUNDED - 0.2, SURROUNDED + 0.3, time)


static func _show_crowd(stage: Stage, time: float) -> void:
	var people := stage.chasers.people
	var arrival := smoothstep(SURROUNDED, SURROUNDED + 0.8, time)
	for i in people.size():
		people[i].position = CROWD[i] + Vector3(0, 0, 4.0 * (1.0 - arrival))
		people[i].rotation.y = 0.0
		if arrival < 1.0:
			people[i].run(time + i * 0.17, true)
		else:
			people[i].rotation.y = [-1.3, -0.25, 0.1, 0.35][i]
			people[i].scold(time + i * 0.3)


static func _pull_ear(stage: Stage, time: float) -> void:
	var tug := sin(time * 12.0) * 0.05
	var bejo := stage.player.bejo
	bejo.head.rotation.z = 0.28 + tug
	bejo.torso.rotation.z = 0.1
	var neighbour := stage.chasers.people[0]
	# The broom stays up, out of the way.
	neighbour.scold(0.0)
	neighbour.talk(time)
	neighbour.rotation.y = -PI / 2.0
	neighbour.position = BEJO_SPOT + Vector3(-0.72, 0, -0.24)
	neighbour.reach_hand(0, Vector3(-0.24, 1.42 + tug, -0.42))


static func _show_dizziness(stage: Stage, time: float, dizzy: bool) -> void:
	stage.stars.visible = dizzy
	stage.stars.position = BEJO_SPOT + Vector3(0, 2.3, 0)
	stage.stars.rotation.y = time * 5.0
