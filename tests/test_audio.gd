extends RefCounted

const Kind := ObstacleRules.Kind

var _save_path := "user://test_audio_%d.json" % OS.get_process_id()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		DirAccess.remove_absolute(_save_path)


func _open_running() -> Node:
	var store := SaveStore.new(_save_path)
	store.tutorial_seen = true
	store.save_data()
	var game: Node = load("res://scenes/game.tscn").instantiate()
	game.save = SaveStore.new(_save_path)
	Engine.get_main_loop().root.add_child(game)
	game.go_to(game.Phase.RUNNING)
	return game


func _wait(game: Node, seconds: float) -> void:
	for i in ceili(seconds * 60.0):
		game._process(1.0 / 60.0)


func _heard(game: Node) -> Array:
	var sounds := []
	game._audio.played.connect(func(sound: String) -> void: sounds.append(sound))
	return sounds


func _item(kind: Kind, z: float, lane := 0) -> Dictionary:
	return {"kind": kind, "lane": lane, "z": z, "sudden": false}


func test_every_sound_is_there_and_loops_only_where_needed(t) -> void:
	var audio := Audio.new()
	Engine.get_main_loop().root.add_child(audio)
	for sound: String in Audio.EFFECTS.keys() + Audio.VOICES.keys():
		t.ok(audio.stream_of(sound).get_length() > 0.1, sound)
		t.ok(not audio.stream_of(sound).loop, sound)
	for sound: String in Audio.LOOPS:
		t.ok(audio.stream_of(sound).loop, sound)
	audio.free()


func test_crowd_gets_louder_as_it_gets_closer(t) -> void:
	var last := -1.0
	for gap in [Tuning.GAP_NORMAL, 9.0, 6.0, 4.0]:
		t.ok(Audio.crowd_level(gap) > last)
		last = Audio.crowd_level(gap)
	t.ok(Audio.crowd_level(Tuning.GAP_NORMAL) > 0.0)
	t.near(Audio.crowd_level(0.0), 1.0)


func test_events_on_the_road_are_heard(t) -> void:
	var game := _open_running()
	var sounds := _heard(game)
	game.run.obstacles = [_item(Kind.PUDDLE, 3.0), _item(Kind.POTHOLE, 8.0)]
	game.run.pickups = [{"kind": "coin", "lane": 0, "z": 1.0}, {"kind": "sandal", "lane": 0, "z": 1.5}]
	_wait(game, 1.0)
	t.eq(sounds, ["coin", "sandal", "splash", "stumble"])
	sounds.clear()
	game._steer(GestureReader.Gesture.DOUBLE_TAP)
	game._steer(GestureReader.Gesture.DOUBLE_TAP)
	t.eq(sounds, ["brake"])
	sounds.clear()
	game.run.obstacles = [_item(Kind.PORTAL, game.run.speed.distance + 1.0)]
	_wait(game, 0.5)
	t.eq(sounds, ["crash"])
	game.free()


func test_car_ahead_honks_once_and_only_in_the_same_lane(t) -> void:
	var run := RunState.new()
	run.obstacles = [_item(Kind.CAR, 30.0, 1), _item(Kind.ANGKOT, 30.0, 0)]
	var honks := []
	while run.speed.distance < 29.0:
		for event in run.advance(1.0 / 60.0, 0):
			if event.type == "horn":
				honks.append([event.item.kind, event.item.z - run.speed.distance])
	t.eq(honks.size(), 1)
	t.eq(honks[0][0], Kind.ANGKOT)
	# Early enough to still get out of the way.
	t.ok(honks[0][1] > run.speed.current_speed(0) * (Tuning.REACT_TIME + Tuning.LANE_TIME))


func test_a_row_of_cars_does_not_honk_all_the_time(t) -> void:
	var run := RunState.new()
	run.motor.lane = 0
	for i in 6:
		run.obstacles.append(_item(Kind.CAR, 40.0 + i * 5.0))
	var honks := 0
	while run.speed.distance < 39.0:
		for event in run.advance(1.0 / 60.0, 0):
			honks += 1 if event.type == "horn" else 0
	t.eq(honks, 1)


func test_pause_silences_everything_until_the_game_goes_on(t) -> void:
	var game := _open_running()
	_wait(game, 0.5)
	t.ok(game._audio.level_of("chain") > 0.0 and game._audio.level_of("crowd") > 0.0)
	game._pause()
	t.ok(game._audio.is_paused())
	game._on_button("title")
	t.ok(not game._audio.is_paused())
	_wait(game, 1.0)
	t.near(game._audio.level_of("chain"), 0.0)
	t.near(game._audio.level_of("crowd"), 0.0)
	t.ok(game._audio.level_of("music") > 0.0)
	game.free()


func test_wheels_are_silent_during_the_count(t) -> void:
	var game := _open_running()
	_wait(game, 0.5)
	game._pause()
	game.go_to(game.Phase.RUNNING)
	_wait(game, 0.5)
	t.near(game._audio.level_of("chain"), 0.0)
	game.free()


func test_camera_widens_smoothly_with_speed(t) -> void:
	t.near(GameCamera.fov_for(Tuning.START_SPEED), GameCamera.FOV)
	t.near(GameCamera.fov_for(Tuning.TOP_SPEED), GameCamera.FAST_FOV)
	t.near(GameCamera.fov_for(Tuning.TOP_SPEED * 1.25), GameCamera.FAST_FOV)
	var game := _open_running()
	game.run.speed.distance = Tuning.TOP_SPEED_AT
	game.run.obstacles = []
	var before: float = game._camera.fov
	game._process(1.0 / 60.0)
	t.ok(game._camera.fov > before and game._camera.fov < before + 0.5)
	game.go_to(game.Phase.TITLE)
	game.go_to(game.Phase.RUNNING)
	t.near(game._camera.fov, GameCamera.FOV)
	game.free()


func test_a_row_of_coins_rises_flies_up_and_is_counted_on_arrival(t) -> void:
	var game := _open_running()
	for i in 4:
		game.run.pickups.append({"kind": "coin", "lane": 0, "z": 1.0 + i * 2.0})
	game.run.obstacles = []
	var pitches := []
	game._audio.played.connect(func(_sound: String) -> void: pitches.append(game._audio._effects.coin[-1].pitch_scale))
	_wait(game, 0.15)
	t.eq(game.run.coins, 1)
	t.eq(game._hud._coins.text, "Rp 0")
	_wait(game, 1.4)
	t.eq(game._hud._coins.text, "Rp 4")
	t.eq(pitches.size(), 4)
	for i in range(1, pitches.size()):
		t.ok(pitches[i] > pitches[i - 1])
	game.free()


func test_items_show_on_bejo_and_are_gone_in_the_next_run(t) -> void:
	var game := _open_running()
	var extras: PowerUpView = game._stage.player.extras
	for kind: String in PowerUps.KINDS:
		game.run.powers.take(kind)
	game.run.obstacles = [_item(Kind.PORTAL, 4.0)]
	_wait(game, 0.2)
	t.ok(extras._helmet.visible and extras._magnet.visible and extras._trail.visible)
	_wait(game, 0.4)
	t.eq(game._road._thrown.size(), 1)
	t.eq(game.phase, game.Phase.RUNNING)
	game.go_to(game.Phase.TITLE)
	t.ok(not (extras._helmet.visible or extras._magnet.visible or extras._trail.visible))
	t.eq(game._road._thrown.size(), 0)
	t.ok(game._stage.player._tilt.visible)
	game.free()


func test_the_neighbours_shout_their_lines_in_both_scenes(t) -> void:
	var game := _open_running()
	var sounds := _heard(game)
	game.go_to(game.Phase.INTRO)
	_wait(game, Intro.LENGTH - 0.5)
	t.eq(sounds, Intro.CUES.values())
	sounds.clear()
	_wait(game, 1.0)
	game.run.obstacles = [_item(Kind.POTHOLE, game.run.speed.distance + 1.0), _item(Kind.POTHOLE, game.run.speed.distance + 4.0)]
	_wait(game, 1.0)
	t.eq(game.phase, game.Phase.ENDING)
	_wait(game, Ending.LENGTH - 1.2)
	t.eq(sounds, ["stumble", "stumble", "kena"] + Ending.cues(Lecture.LINES.find(game._line)).values())
	game.free()


func test_no_line_is_cut_off_or_talked_over(t) -> void:
	var audio := Audio.new()
	Engine.get_main_loop().root.add_child(audio)
	t.eq(Audio.VOICES.keys().filter(func(sound): return sound.begins_with("pak_rt_")).size(), Lecture.LINES.size())
	var scenes := [[Intro.CUES, Intro.LENGTH]]
	for i in Lecture.LINES.size():
		scenes.append([Ending.cues(i), Ending.LENGTH])
	for scene in scenes:
		var solo: Array = scene[0].keys().filter(func(time): return scene[0][time].begins_with("bejo") or scene[0][time].begins_with("pak"))
		for i in solo.size():
			var sound: String = scene[0][solo[i]]
			var next: float = solo[i + 1] if i + 1 < solo.size() else scene[1]
			var end: float = solo[i] + audio.stream_of(sound).get_length()
			t.ok(end <= next + 0.05, "%s ends at %.2f, next at %.2f" % [sound, end, next])
	audio.free()


func test_skipping_a_scene_cuts_the_shouting(t) -> void:
	var game := _open_running()
	game.go_to(game.Phase.INTRO)
	_wait(game, Intro.CROWD_COMES)
	t.ok(game._audio._effects.bubar[0].playing)
	game.go_to(game.Phase.RUNNING)
	t.ok(not game._audio._effects.bubar[0].playing)
	game.free()
