extends RefCounted


func _at(distance: float) -> SpeedModel:
	var model := SpeedModel.new()
	model.distance = distance
	return model


func test_speed_grows_until_the_cap(t) -> void:
	t.near(_at(0).current_speed(0), 10.0)
	t.near(_at(750).current_speed(0), 16.0)
	t.near(_at(1500).current_speed(0), 22.0)
	t.near(_at(5000).current_speed(0), 22.0)


func test_slope_changes_speed(t) -> void:
	t.near(_at(0).current_speed(-1), 12.5)
	t.near(_at(0).current_speed(1), 7.5)


func test_advance_returns_meters_travelled(t) -> void:
	var model := _at(5000)
	t.near(model.advance(0.5, 0), 11.0)
	t.near(model.distance, 5011.0)


func test_brake_slows_then_wears_off(t) -> void:
	var model := _at(0)
	t.ok(model.try_brake())
	t.eq(model.sandals, 2)
	t.near(model.current_speed(0), 6.0)
	model.advance(1.4, 0)
	t.ok(model.is_braking())
	model.advance(0.1, 0)
	t.ok(not model.is_braking())


func test_braking_twice_costs_one_sandal(t) -> void:
	var model := _at(0)
	model.try_brake()
	t.ok(not model.try_brake())
	t.eq(model.sandals, 2)


func test_sandals_have_limits(t) -> void:
	var model := _at(0)
	model.add_sandal()
	t.eq(model.sandals, 3)
	model.sandals = 0
	t.ok(not model.try_brake())
	t.ok(not model.is_braking())
	model.add_sandal()
	t.eq(model.sandals, 1)
