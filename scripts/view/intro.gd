class_name Intro
## The opening scene. Every moment is worked out from the time alone, so it
## can be skipped or inspected anywhere.

const NOTICES := 2.7
const CROWD_COMES := 4.4
const BLAMED := 6.4
const TRIES_BRAKE := 8.0
const BRAKE_FAILS := 10.2
const ESCAPES := 11.7
const LENGTH := 12.7
## Riding again after losing starts here instead of at 0.
const AGAIN_FROM := BRAKE_FAILS

## What is said when, in order.
const CUES := {
	0.15: "bejo_pulang", NOTICES + 0.05: "bejo_lho", CROWD_COMES - 0.2: "bubar", BLAMED: "satu_lagi",
	TRIES_BRAKE + 0.05: "bejo_bukan", BRAKE_FAILS: "bejo_rem_blong",
}

## Bejo's place on the road at each of the moments above.
const PATH := [
	Vector2(0.0, 18.0), Vector2(NOTICES, 11.0), Vector2(CROWD_COMES, 6.0), Vector2(BLAMED, 3.0),
	Vector2(TRIES_BRAKE, 2.4), Vector2(ESCAPES, 1.2), Vector2(LENGTH, 0.0),
]


static func show(stage: Stage, camera: Camera3D, caption: Caption, time: float) -> void:
	var z := _along_path(time)
	stage.player.position.z = z
	stage.player.ride(18.0 - z)
	_show_brawl(stage, time)
	_show_crowd(stage, time)
	if time < NOTICES:
		caption.say("Bejo", "Pulang ah. Gorengannya keburu dingin...")
		stage.player.bejo.head.rotation.z = sin(time * 4.0) * 0.12
		stage.aim(camera, Vector3(1.5, 1.45, z - 3.6), Vector3(0, 1.05, z + 0.6), 32)
	elif time < CROWD_COMES:
		caption.say("Bejo", "Lho? Ada tawuran?!")
		stage.aim(camera, Vector3(1.0, 1.9, z + 2.9), Vector3(-0.1, 0.8, -7), 27)
	elif time < BLAMED:
		caption.say("Warga", "WOI! BUBAR! BUBAR!")
		stage.player.bejo.gasp()
		stage.aim(camera, Vector3(0.6, 4.0, -13.0), Vector3(0, 0.7, 3.0), 27)
	elif time < TRIES_BRAKE:
		caption.say("Warga", "ITU SATU LAGI! KEJAR!")
		stage.aim(camera, Vector3(0.75, 1.3, 4.0), Vector3(-0.1, 1.1, 6.8), 62)
	elif time < ESCAPES:
		if time < BRAKE_FAILS:
			caption.say("Bejo", "Bukan saya, Bu! Sebentar, saya rem...")
			stage.player.bejo.talk(time)
		else:
			caption.say("Bejo", "REM BLONG!!!")
			stage.player.bejo.gasp()
			stage.player.bejo.head.rotation.z = sin(time * 40.0) * 0.08
		var closeness := smoothstep(BRAKE_FAILS - 0.1, BRAKE_FAILS + 0.1, time)
		stage.aim(camera, Vector3(0.75, 1.6, z - lerpf(2.4, 1.6, closeness)), Vector3(0, 1.42, z + 0.7), 34)
	else:
		caption.say("", "KABUR!")
		var swing := smoothstep(ESCAPES, LENGTH, time)
		var from := Vector3(0, 7.5, 13.0).lerp(GameCamera.OFFSET, swing)
		stage.aim(camera, from, from + GameCamera.DIRECTION * 10.0, GameCamera.FOV)


## How loud the chasing crowd is, from 0 to 1.
static func crowd_level(time: float) -> float:
	return 0.2 * smoothstep(TRIES_BRAKE - 0.2, TRIES_BRAKE + 0.2, time) + 0.7 * smoothstep(ESCAPES - 0.2, ESCAPES + 0.2, time)


static func _show_brawl(stage: Stage, time: float) -> void:
	stage.show_dust(time, 1.0 - smoothstep(CROWD_COMES, CROWD_COMES + 1.0, time))
	for i in stage.brawlers.size():
		var brawler := stage.brawlers[i]
		brawler.visible = time < BLAMED
		var angle := TAU * i / 4.0 + minf(time, CROWD_COMES) * 1.5
		var out := Vector3(cos(angle), 0, sin(angle))
		brawler.position = Stage.BRAWL + out * 1.25
		if time < CROWD_COMES:
			brawler.rotation.y = atan2(out.x, out.z)
		else:
			# Two run off to each side, past the camera.
			var away := Vector3(-1.0 if i % 2 == 0 else 1.0, 0, -0.05 - 0.1 * i).normalized()
			brawler.position += away * (time - CROWD_COMES) * 2.6
			brawler.rotation.y = atan2(-away.x, -away.z)
		brawler.run(time + i * 0.4)


static func _show_crowd(stage: Stage, time: float) -> void:
	var people := stage.chasers.people
	for i in people.size():
		var goal := ChaserView.spot(i, Tuning.GAP_NORMAL)
		var arrival := smoothstep(CROWD_COMES - 0.4, BLAMED, time)
		people[i].visible = time >= CROWD_COMES - 0.4
		people[i].position = goal + Vector3(0, 0, 9.0 * (1.0 - arrival))
		people[i].rotation.y = 0.0
		if time < BLAMED or time >= TRIES_BRAKE:
			people[i].run(time + i * 0.17, true)
		else:
			people[i].scold(time + i * 0.3)
			if i == 0:
				people[i].point()


static func _along_path(time: float) -> float:
	for i in range(1, PATH.size()):
		if time < PATH[i].x:
			return remap(time, PATH[i - 1].x, PATH[i].x, PATH[i - 1].y, PATH[i].y)
	return PATH[-1].y
