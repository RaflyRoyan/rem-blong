extends RefCounted

const G := GestureReader.Gesture


## Tests run side by side, so each process needs its own file.
var _save_path := "user://test_save_%d.json" % OS.get_process_id()


## Opens the game with its own save file, as if the tutorial is behind us.
func _open(tutorial_seen := true) -> Node:
	DirAccess.remove_absolute(_save_path)
	var store := SaveStore.new(_save_path)
	store.tutorial_seen = tutorial_seen
	store.save_data()
	return _reopen()


## Removes the save file when this test object goes away.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		DirAccess.remove_absolute(_save_path)


func _reopen() -> Node:
	var game: Node = load("res://scenes/game.tscn").instantiate()
	game.save = SaveStore.new(_save_path)
	Engine.get_main_loop().root.add_child(game)
	return game


func _open_running() -> Node:
	var game := _open()
	game.go_to(game.Phase.RUNNING)
	_wait(game, 1.0)
	return game


## A finger as the phone reports it, so that buttons get their say.
func _touch(game: Node, at: Vector2) -> void:
	for pressed in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = game.get_viewport().get_final_transform() * at
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()


func _press(game: Node, action: String) -> void:
	_touch(game, game._screens.button(action).get_global_rect().get_center())


func _wait(game: Node, seconds: float) -> void:
	for i in ceili(seconds * 30.0):
		game._process(1.0 / 30.0)


func _crash(game: Node) -> void:
	game.run.obstacles = [{"kind": ObstacleRules.Kind.PORTAL, "lane": 0, "z": game.run.speed.distance + 1.0, "sudden": false}]
	_wait(game, 0.5)


func test_story_flows_from_intro_to_ending(t) -> void:
	var game := _open()
	t.eq(game.phase, game.Phase.TITLE)
	game._act(G.TAP)
	t.eq(game.phase, game.Phase.INTRO)
	t.near(game.run.speed.distance, 0.0)
	_wait(game, Intro.LENGTH + 0.2)
	t.eq(game.phase, game.Phase.RUNNING)
	_crash(game)
	t.eq(game.phase, game.Phase.ENDING)
	_wait(game, Ending.LENGTH + 0.2)
	t.eq(game.phase, game.Phase.ENDED)
	game.free()


func test_scenes_can_be_skipped_and_riding_again_has_a_short_intro(t) -> void:
	var game := _open()
	game._act(G.TAP)
	game._act(G.TAP)
	t.eq(game.phase, game.Phase.RUNNING)
	_crash(game)
	_wait(game, 1.0)
	game._act(G.TAP)
	t.eq(game.phase, game.Phase.ENDED)
	_wait(game, 1.0)
	_press(game, "again")
	t.eq(game.phase, game.Phase.INTRO)
	t.near(game._phase_time, Intro.AGAIN_FROM)
	t.ok(not game._stage.pak_rt.visible and not game._stage.stars.visible)
	for person: Person in game._stage.chasers.people:
		t.ok(person.is_visible_in_tree())
	_wait(game, Intro.LENGTH - Intro.AGAIN_FROM + 0.1)
	t.eq(game.phase, game.Phase.RUNNING)
	t.ok(game.run.speed.distance < 2.0)
	_crash(game)
	_wait(game, 1.0)
	game._act(G.TAP)
	_wait(game, 1.0)
	_press(game, "again")
	game._act(G.TAP)
	t.eq(game.phase, game.Phase.RUNNING)
	# From the title it is told in full.
	game.go_to(game.Phase.TITLE)
	_press(game, "play")
	t.near(game._phase_time, 0.0)
	game.free()


func test_the_result_speaks_in_pictures(t) -> void:
	var game := _open()
	var page: EndPage = game._screens.end
	for ride: Array in [[1240, 84, true], [900, 7, false]]:
		game.go_to(game.Phase.RUNNING)
		game.run.speed.distance = ride[0]
		game.run.coins = ride[1]
		game.go_to(game.Phase.ENDING)
		game.go_to(game.Phase.ENDED)
		t.eq(page.is_record, ride[2])
		t.eq(page.shown_at(0.0), "0 m")
		t.eq(page.shown_at(5.0), "%s m" % Chip.dotted(ride[0]))
		t.eq(page.earned.number(), "+%d" % ride[1])
		t.ok(page.earned.size.x >= Chip.HEIGHT + page.earned._number.size.x, "pill is %s" % page.earned.size)
		t.near(page.earned.position.x + page.earned.size.x / 2.0, page.size.x / 2.0, 1.0)
		t.eq(page.record.number(), "1.240")
	t.eq(page.savings.number(), "91")
	var actions := []
	for button: Button in page.find_children("*", "Button", true, false):
		actions.append(button.name.to_lower())
		t.eq(button.text, "")
		t.ok(button.accessibility_name != "" and button.size.x >= 144.0)
	actions.sort()
	t.eq(actions, ["again", "home", "shop"])
	_wait(game, 1.0)
	_press(game, "home")
	t.eq(game.phase, game.Phase.TITLE)
	game.free()


func test_actors_are_back_in_place_after_an_ending(t) -> void:
	var game := _open()
	game._act(G.TAP)
	game._act(G.TAP)
	_wait(game, 0.1)
	var seat: Vector3 = game._stage.player.bejo.position
	_crash(game)
	_wait(game, Ending.LENGTH + 1.5)
	_press(game, "again")
	game._act(G.TAP)
	_wait(game, 0.1)
	t.near(game._stage.player.bejo.position.distance_to(seat), 0.0, 0.05)
	t.near(game._stage.player.bike.rotation.length(), 0.0, 0.1)
	t.ok(not game._stage.pak_rt.visible)
	game.free()


func test_road_reaches_the_haze_wherever_the_camera_faces(t) -> void:
	var game := _open()
	game._act(G.TAP)
	for moment in [3.0, 7.0]:
		game._phase_time = moment
		game._draw_phase(0.0)
		var ahead: float = -signf(game._camera.global_basis.z.z)
		var reach := 0.0
		for slab: Node3D in game._road._slabs.gang:
			reach = maxf(reach, slab.position.z * ahead)
		t.ok(reach > 100.0, "road is drawn for %d m" % reach)
	game.free()


func test_skipping_the_intro_at_any_moment_leaves_the_right_people(t) -> void:
	for moment in [0.0, 1.0, 3.0, 4.6, 6.1, 7.5, 9.0, 10.8]:
		var game := _open()
		game._act(G.TAP)
		_wait(game, moment)
		game._act(G.TAP)
		t.eq(game.phase, game.Phase.RUNNING)
		_wait(game, 0.1)
		for person: Person in game._stage.chasers.people:
			t.ok(person.is_visible_in_tree(), "neighbour hidden after a skip at %.1f s" % moment)
			t.ok(person.prop.visible, "empty hands after a skip at %.1f s" % moment)
		t.ok(not game._stage.contest.visible, "contest left after a skip at %.1f s" % moment)
		t.ok(game._stage.player.visible, "Bejo hidden after a skip at %.1f s" % moment)
		t.near(game._stage.player.bike._lever.rotation.length(), 0.0)
		_crash(game)
		_wait(game, Ending.LENGTH - 0.6)
		for person: Person in game._stage.chasers.people + [game._stage.pak_rt]:
			t.ok(person.is_visible_in_tree(), "missing from the ending after a skip at %.1f s" % moment)
		game.free()


func test_bejo_never_slows_down_before_the_run(t) -> void:
	var before := 0.0
	for i in range(1, int(Intro.LENGTH * 10.0)):
		var speed := (Intro.place((i - 1) / 10.0) - Intro.place(i / 10.0)) * 10.0
		t.ok(speed > 2.0 and speed >= before - 0.001, "%.2f m/s after %.2f at %.1f s" % [speed, before, i / 10.0])
		before = speed
	t.near(Intro.place(Intro.CRASHES_THROUGH), Contest.PLACE.z)
	t.near(Intro.place(Intro.LENGTH), 0.0)


func test_pak_rt_finds_the_brake_broken(t) -> void:
	var game := _open()
	game.go_to(game.Phase.ENDING)
	var lever: Node3D = game._stage.player.bike._lever
	_wait(game, Ending.KLEK - 0.2)
	t.ok(game._stage.pak_rt.visible)
	t.near(lever.rotation.length(), 0.0)
	_wait(game, 0.5)
	t.ok(lever.rotation.length() > 1.0)
	game.free()


func test_leaving_the_app_pauses_and_nothing_moves(t) -> void:
	for cause in [Node.NOTIFICATION_APPLICATION_PAUSED, Node.NOTIFICATION_WM_GO_BACK_REQUEST]:
		var game := _open_running()
		var before: float = game.run.speed.distance
		game.notification(cause)
		t.eq(game.phase, game.Phase.PAUSED)
		_wait(game, 3.0)
		game._process(60.0)
		t.near(game.run.speed.distance, before)
		_press(game, "resume")
		t.eq(game.phase, game.Phase.RUNNING)
		_wait(game, 0.5)
		t.near(game.run.speed.distance, before)
		game._process(60.0)
		_wait(game, Tuning.RESUME_TIME)
		t.ok(game.run.speed.distance > before and game.run.speed.distance < before + 30.0)
		game.free()


func test_pause_button_pauses_and_the_title_is_one_tap_away(t) -> void:
	var game := _open_running()
	_touch(game, game._hud.pause_button.get_global_rect().get_center())
	t.eq(game.phase, game.Phase.PAUSED)
	_touch(game, Vector2(540, 300))
	t.eq(game.phase, game.Phase.PAUSED)
	_press(game, "title")
	t.eq(game.phase, game.Phase.TITLE)
	t.near(game.run.speed.distance, 0.0)
	t.ok(not game._stage.chasers.visible)
	game.free()


func test_the_pause_speaks_in_pictures(t) -> void:
	var game := _open_running()
	game.save.best_distance = 5000
	game.save.coins = 40
	game.run.speed.distance = 1050.4
	game.run.coins = 12
	game._pause()
	var page: PausePage = game._screens.pause
	t.ok(page.visible and not game._hud._numbers.visible)
	t.eq([page.distance(), page.earned.number(), page.savings.number(), page.record.number()], ["1.050 m", "+12", "52", "5.000"])
	var actions := []
	for button: Button in page.find_children("*", "Button", true, false):
		actions.append(button.name.to_lower())
		t.eq(button.text, "")
		t.ok(button.accessibility_name != "" and button.size.x >= 144.0)
	actions.sort()
	t.eq(actions, ["home", "resume", "sound"])
	t.eq(page.find_children("*", "Label", true, false).size(), 3)
	_press(game, "pause_sound")
	t.eq([game.phase, game.save.sound_on, page.sound.icon_name()], [game.Phase.PAUSED, false, "muted"])
	t.ok(not game._screens.title.visible)
	_press(game, "pause_sound")
	t.eq([game.save.sound_on, page.sound.icon_name()], [true, "sound"])
	_press(game, "resume")
	t.eq(game.phase, game.Phase.RUNNING)
	t.ok(game._hud._numbers.visible and not page.visible)
	game.free()


func test_back_leads_out_of_every_screen(t) -> void:
	var game := _open()
	var quits := [0]
	game.quit = func() -> void: quits[0] += 1
	game._act(G.TAP)
	t.eq(game.phase, game.Phase.INTRO)
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	t.eq(game.phase, game.Phase.TITLE)
	t.eq(quits[0], 0)
	game.go_to(game.Phase.RUNNING)
	_wait(game, 0.5)
	_crash(game)
	for expected in [game.Phase.ENDED, game.Phase.TITLE, game.Phase.TITLE]:
		game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		t.eq(game.phase, expected)
	t.eq(quits[0], 1)
	game.free()


func test_sound_choice_is_kept_and_does_not_start_the_game(t) -> void:
	var game := _open()
	var presses := []
	game._screens.pressed.connect(func(action: String) -> void: presses.append(action))
	_press(game, "sound")
	t.eq(presses, ["sound"])
	t.eq(game.phase, game.Phase.TITLE)
	t.ok(not game.save.sound_on and AudioServer.is_bus_mute(0))
	game.free()
	game = _reopen()
	t.ok(not game.save.sound_on and AudioServer.is_bus_mute(0))
	_press(game, "sound")
	t.ok(game.save.sound_on and not AudioServer.is_bus_mute(0))
	_touch(game, Vector2(540, 900))
	t.eq(game.phase, game.Phase.INTRO)
	game.free()


func test_record_survives_a_restart_and_the_title_always_tells_the_story(t) -> void:
	var game := _open()
	game._act(G.TAP)
	game._act(G.TAP)
	_wait(game, 1.0)
	_crash(game)
	var reached := int(game.run.speed.distance)
	t.ok(reached > 5)
	# Closed during the losing scene.
	game.free()
	game = _reopen()
	t.eq(game.save.best_distance, reached)
	for i in 2:
		_press(game, "play")
		t.eq(game.phase, game.Phase.INTRO)
		game._go_back()
	game.free()


func test_the_title_speaks_in_pictures(t) -> void:
	var game := _open()
	var page: TitlePage = game._screens.title
	var actions := []
	for button: Button in page.find_children("*", "Button", true, false):
		actions.append(button.name.to_lower())
		t.eq(button.text, "")
		t.ok(button.accessibility_name != "", "%s has no spoken name" % button.name)
		t.ok(button.size.x >= 144.0 and button.size.y >= 144.0)
	actions.sort()
	t.eq(actions, ["play", "shop", "sound"])
	for label: Label in page.find_children("*", "Label", true, false):
		t.ok(label.text == "" or label.text.replace(".", "").is_valid_int(), label.text)
	game.free()


func test_the_title_shows_the_record_savings_and_sound(t) -> void:
	var game := _open()
	var page: TitlePage = game._screens.title
	t.ok(not page.record.visible)
	game.save.best_distance = 1240
	game.save.coins = 640
	game.go_to(game.Phase.TITLE)
	t.ok(page.record.visible)
	t.eq([page.record.number(), page.savings.number()], ["1.240", "640"])
	t.eq(game._screens.button("sound").icon_name(), "sound")
	_press(game, "sound")
	t.eq(game._screens.button("sound").icon_name(), "muted")
	_press(game, "sound")
	game.free()


func test_the_title_keeps_clear_of_the_camera_hole(t) -> void:
	var game := _open()
	var page: TitlePage = game._screens.title
	Screens.keep_clear(page, Vector2(130, 60))
	t.ok(page.savings.get_global_rect().position.y >= 130.0)
	t.ok(game._screens.button("play").get_global_rect().end.y <= game.get_viewport().get_visible_rect().size.y - 60.0)
	game.free()


func test_tutorial_runs_until_it_is_finished_once(t) -> void:
	var game := _open(false)
	game.go_to(game.Phase.RUNNING)
	t.ok(game._tutorial != null)
	_wait(game, 12.0)
	t.eq(game.phase, game.Phase.ENDING)
	t.ok(not game.save.tutorial_seen)
	game.go_to(game.Phase.RUNNING)
	for i in 3000:
		if game._tutorial == null or game.phase != game.Phase.RUNNING:
			break
		game._act(game._tutorial.hint(game.run))
		game._process(1.0 / 60.0)
	t.eq(game.phase, game.Phase.RUNNING)
	t.ok(game.save.tutorial_seen)
	game.free()
	game = _reopen()
	game.go_to(game.Phase.RUNNING)
	t.ok(game._tutorial == null)
	game.free()


func test_screens_keep_clear_of_the_camera_hole(t) -> void:
	# A 1080 x 2400 phone drawn at half size, 90 px taken at the top.
	t.eq(Hud.insets(Rect2i(0, 90, 1080, 2250), Vector2i(1080, 2400), 1200.0), Vector2(45, 30))
	t.eq(Hud.insets(Rect2i(), Vector2i(1080, 2400), 1200.0), Vector2.ZERO)
	var game := _open_running()
	game._hud.keep_clear(Vector2(130, 60))
	t.ok(game._hud.pause_button.get_global_rect().position.y >= 130.0)
	t.ok(game._hud._distance.get_global_rect().position.y >= 130.0)
	game.free()


func test_buttons_are_big_enough_to_hit(t) -> void:
	var game := _open_running()
	# 48 dp on a phone that is 360 dp wide.
	for button: Button in game.find_children("*", "Button", true, false):
		t.ok(button.size.x >= 144.0 and button.size.y >= 144.0, "%s is %s" % [button.name, button.size])
	game.free()
