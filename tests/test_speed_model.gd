extends RefCounted


func _at(distance: float) -> SpeedModel:
	var model := SpeedModel.new()
	model.distance = distance
	return model


func test_speed_grows_until_the_cap(t) -> void:
	t.near(_at(0).current_speed(0), 12.0)
	t.near(_at(400).current_speed(0), 16.0)
	t.near(_at(800).current_speed(0), 20.0)
	t.near(_at(1650).current_speed(0), 23.0)
	t.near(_at(2500).current_speed(0), 26.0)
	t.near(_at(5000).current_speed(0), 26.0)


func test_slope_changes_speed(t) -> void:
	t.near(_at(0).current_speed(-1), 15.0)
	t.near(_at(0).current_speed(1), 9.0)


func test_advance_returns_meters_travelled(t) -> void:
	var model := _at(5000)
	t.near(model.advance(0.5, 0), 13.0)
	t.near(model.distance, 5013.0)
