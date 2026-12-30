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
