extends RefCounted
## Saved coins, what they buy, and what that changes in a run.

const K := ObstacleRules.Kind
const STEP := 1.0 / 60.0

var _path := "user://test_shop_%d.json" % OS.get_process_id()


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		DirAccess.remove_absolute(_path)


func _save(coins := 0) -> SaveStore:
	var save := SaveStore.new(_path)
	save.coins = coins
	save.tutorial_seen = true
	save.intro_seen = true
	return save


func _equipped(save: SaveStore) -> RunState:
	var run := RunState.new()
	Shop.equip(save, run)
	return run


func _open(coins := 0) -> Node:
	_save(coins).save_data()
	var game: Node = load("res://scenes/game.tscn").instantiate()
	game.save = SaveStore.new(_path)
	Engine.get_main_loop().root.add_child(game)
	return game


func _wait(game: Node, seconds: float) -> void:
	for i in ceili(seconds * 30.0):
		game._process(1.0 / 30.0)


func test_an_item_goes_up_three_levels_and_no_further(t) -> void:
	var save := _save(600)
	for price in [75, 150, 300]:
		t.eq(Shop.price(save, "magnet"), price)
		t.ok(Shop.buy(save, "magnet"))
	t.eq(save.coins, 75)
	t.eq(Shop.price(save, "magnet"), 0)
	t.ok(not Shop.buy(save, "magnet"))
	t.eq(save.coins, 75)


func test_nothing_is_sold_without_enough_coins(t) -> void:
	var save := _save(74)
	t.ok(not Shop.buy(save, "jamu") and not Shop.buy(save, "bmx"))
	t.eq(save.coins, 74)
	t.eq(save.level("jamu"), 0)
	t.eq(save.bikes, ["lama"])


func test_a_bike_is_bought_once_and_used_at_once(t) -> void:
	var save := _save(700)
	t.ok(Shop.buy(save, "bmx") and Shop.buy(save, "mini"))
	t.eq(save.coins, 0)
	t.eq(save.bike, "mini")
	t.ok(not Shop.buy(save, "bmx"))
	t.ok(Shop.ride(save, "bmx") and not Shop.ride(save, "gunung"))
	t.eq(save.bike, "bmx")


func test_purchases_come_back_and_nonsense_does_not(t) -> void:
	var save := _save(1000)
	Shop.buy(save, "helm")
	Shop.buy(save, "mini")
	save.save_data()
	var again := SaveStore.new(_path)
	again.load_data()
	t.eq([again.coins, again.level("helm"), again.level("jamu"), again.bike], [725, 1, 0, "mini"])
	for text in ['{"coins": -4, "levels": [], "bikes": 3, "bike": 7}', '{"coins": "x", "levels": {"magnet": 9, "helm": "a", "roket": 2}, "bikes": ["roket", 5], "bike": "gunung"}']:
		var file := FileAccess.open(_path, FileAccess.WRITE)
		file.store_string(text)
		file.close()
		again = SaveStore.new(_path)
		again.load_data()
		t.eq([again.coins, again.level("magnet"), again.level("helm"), again.bikes, again.bike], [0, 0, 0, ["lama"], "lama"])


func test_better_items_last_longer(t) -> void:
	var save := _save()
	for kind: String in PowerUps.TIMES:
		var last := 0.0
		for level in 4:
			save.levels[kind] = level
			var powers := _equipped(save).powers
			powers.take(kind)
			t.ok(powers.seconds_left(kind) > last)
			last = powers.seconds_left(kind)
			t.near(powers.left(kind), 1.0)
		save.levels[kind] = 0
		t.near(_equipped(save).powers.times[kind], PowerUps.TIMES[kind])


func test_a_better_kite_flies_longer_and_is_full_of_coins(t) -> void:
	var save := _save()
	var counts := []
	for level in [0, 3]:
		save.levels[Flight.KIND] = level
		var run := _equipped(save)
		run.speed.distance = 1600.0
		run.pickups = [{"kind": Flight.KIND, "lane": 0, "z": 1601.0}]
		run.advance(0.2, 0)
		var time := 0.2
		while run.flight.is_on():
			run.advance(STEP, 0)
			time += STEP
		counts.append(run.pickups.size())
		t.near(time, [6.5, 8.0][level / 3], 0.3)


func test_the_best_helmet_takes_two_blows(t) -> void:
	var save := _save()
	for level in [0, 3]:
		save.levels.helm = level
		var run := _equipped(save)
		run.powers.take("helm")
		t.eq(run.powers.helmets(), 2 if level == 3 else 1)
		t.ok(run.powers.use_helmet())
		t.eq(run.powers.is_active("helm"), level == 3)
		run.powers.advance(1.2)
		t.eq(run.powers.is_safe(), level == 3)
		t.eq(run.powers.use_helmet(), level == 3)
		t.ok(not run.powers.is_active("helm") and not run.powers.use_helmet())


func test_each_bike_helps_in_its_own_way(t) -> void:
	var results := {}
	for bike: String in Shop.BIKES:
		var save := _save()
		save.bike = bike
		var run := _equipped(save)
		for i in 10:
			run.pickups.append({"kind": "coin", "lane": 0, "z": 1.0 + i * 0.5})
		run.chase.gap = 4.0
		run.advance(1.0, 0)
		run.motor.move(1)
		var time := 0.0
		while run.motor.x < Tuning.LANE_WIDTH:
			run.advance(1.0 / 240.0, 0)
			time += 1.0 / 240.0
		results[bike] = [run.coins, snappedf(run.chase.gap - 4.0 - time * run.chase.recovery, 0.1), snappedf(time, 0.01)]
	t.eq(results.lama, [10, 1.0, 0.25])
	t.eq(results.mini, [12, 1.0, 0.25])
	t.eq(results.bmx, [10, 1.0, 0.2])
	t.eq(results.gunung, [10, 1.5, 0.25])


func test_coins_are_saved_once_however_the_run_ends(t) -> void:
	var game := _open(10)
	game.go_to(game.Phase.RUNNING)
	game.run.coins = 7
	game._pause()
	t.eq(game.save.coins, 17)
	game.go_to(game.Phase.RUNNING)
	_wait(game, Tuning.RESUME_TIME + 0.1)
	game.run.coins += 3
	game._pause()
	game._on_button("title")
	t.eq(game.save.coins, 20)
	game.go_to(game.Phase.RUNNING)
	game.run.coins = 5
	game.go_to(game.Phase.ENDING)
	game.go_to(game.Phase.ENDED)
	t.eq(game.save.coins, 25)
	var saved := SaveStore.new(_path)
	saved.load_data()
	t.eq(saved.coins, 25)
	game.free()


func test_the_shop_sells_and_the_next_run_has_it(t) -> void:
	var game := _open(300)
	var screens: Screens = game._screens
	screens.button("shop").pressed.emit()
	t.eq(game.phase, game.Phase.SHOP)
	screens.shop.button("magnet").pressed.emit()
	t.eq(game.save.level("magnet"), 1)
	screens.shop.button("gunung").pressed.emit()
	t.eq(game.save.bike, "lama")
	t.eq(game._stage.player.bike.kind, "gunung")
	t.ok(screens.shop.news.text != "")
	screens.shop.button("mini").pressed.emit()
	t.eq([game.save.bike, game.save.coins, game._stage.player.bike.kind], ["mini", 25, "mini"])
	screens.shop.button("gunung").pressed.emit()
	game._go_back()
	t.eq(game.phase, game.Phase.TITLE)
	t.eq(game._stage.player.bike.kind, "mini")
	game.go_to(game.Phase.RUNNING)
	t.near(game.run.powers.times.magnet, 10.0)
	t.eq(game.run.bonus_every, 5)
	game.free()


func test_touching_the_shop_does_not_start_a_run(t) -> void:
	var game := _open()
	game.go_to(game.Phase.SHOP)
	game._act(GestureReader.Gesture.TAP)
	t.eq(game.phase, game.Phase.SHOP)
	game.go_to(game.Phase.ENDED)
	game._phase_time = 1.0
	game._screens.button("end_shop").pressed.emit()
	t.eq(game.phase, game.Phase.SHOP)
	game.free()


func test_every_bike_keeps_bejo_in_the_saddle(t) -> void:
	var player := PlayerView.new()
	Engine.get_main_loop().root.add_child(player)
	for kind: String in Shop.BIKES:
		player.set_bike(kind)
		player.ride(3.0)
		t.eq(player.bike.kind, kind)
		t.ok(player.bike.is_inside_tree())
		t.near(player.bejo.position.distance_to(PlayerView.RIDER_SEAT), 0.0)
		var lowest := INF
		for part: MeshInstance3D in player.bike.find_children("*", "MeshInstance3D", true, false):
			for vertex in part.mesh.get_faces():
				lowest = minf(lowest, (player.global_transform.affine_inverse() * part.global_transform * vertex).y)
		t.near(lowest, 0.0, 0.06)
	player.free()
