extends RefCounted

const G := GestureReader.Gesture


func _open() -> Node:
	var game: Node = load("res://scenes/game.tscn").instantiate()
	Engine.get_main_loop().root.add_child(game)
	return game


func _wait(game: Node, seconds: float) -> void:
	for i in ceili(seconds * 30.0):
		game._process(1.0 / 30.0)


func _crash(game: Node) -> void:
	game.run.obstacles = [{"kind": ObstacleRules.Kind.PORTAL, "lane": 0, "z": game.run.speed.distance + 1.0, "sudden": false}]
	_wait(game, 0.5)


func test_story_flows_from_intro_to_ending(t) -> void:
	var game := _open()
	t.eq(game.phase, game.Phase.READY)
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


func test_scenes_can_be_skipped_and_intro_plays_once(t) -> void:
	var game := _open()
	game._act(G.TAP)
	game._act(G.TAP)
	t.eq(game.phase, game.Phase.RUNNING)
	_crash(game)
	_wait(game, 1.0)
	game._act(G.TAP)
	t.eq(game.phase, game.Phase.ENDED)
	_wait(game, 1.0)
	game._act(G.TAP)
	t.eq(game.phase, game.Phase.RUNNING)
	t.ok(game.run.speed.distance < 1.0)
	game.free()


func test_actors_are_back_in_place_after_an_ending(t) -> void:
	var game := _open()
	game._act(G.TAP)
	game._act(G.TAP)
	_wait(game, 0.1)
	var seat: Vector3 = game._stage.player.bejo.position
	_crash(game)
	_wait(game, Ending.LENGTH + 1.5)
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
	for moment in [0.0, 1.0, 3.0, 4.2, 5.0, 7.0, 9.5, 10.8]:
		var game := _open()
		game._act(G.TAP)
		_wait(game, moment)
		game._act(G.TAP)
		t.eq(game.phase, game.Phase.RUNNING)
		_wait(game, 0.1)
		for person: Person in game._stage.chasers.people:
			t.ok(person.is_visible_in_tree(), "neighbour hidden after a skip at %.1f s" % moment)
		for brawler: Person in game._stage.brawlers:
			t.ok(not brawler.visible, "brawler left after a skip at %.1f s" % moment)
		_crash(game)
		_wait(game, Ending.LENGTH - 0.6)
		for person: Person in game._stage.chasers.people + [game._stage.pak_rt]:
			t.ok(person.is_visible_in_tree(), "missing from the ending after a skip at %.1f s" % moment)
		game.free()
