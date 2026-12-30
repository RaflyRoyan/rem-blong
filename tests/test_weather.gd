extends RefCounted


func test_every_kind_of_weather_comes_by_in_a_few_minutes(t) -> void:
	for number in 10:
		var weather := Weather.new(number)
		var seen := {}
		for i in 6000:
			weather.advance(0.05)
			seen[[weather.day == 1.0, weather.rain == 1.0]] = true
		t.ok(seen.size() == 4, "seed %d only gave %s" % [number, seen.keys()])


func test_the_first_weather_is_chosen_by_chance(t) -> void:
	var seen := {}
	for number in 40:
		var weather := Weather.new(number)
		seen[[weather.is_day, weather.is_rainy]] = true
	t.eq(seen.size(), 4)


func test_changes_are_smooth(t) -> void:
	var weather := Weather.new(3)
	var jumps := 0
	for i in 6000:
		var before := [weather.day, weather.cloud, weather.rain, weather.wet]
		weather.advance(0.05)
		var after := [weather.day, weather.cloud, weather.rain, weather.wet]
		for part in 4:
			if absf(after[part] - before[part]) > 0.03 or after[part] < 0.0 or after[part] > 1.0:
				jumps += 1
	t.eq(jumps, 0)


func test_rain_needs_clouds_and_leaves_the_road_wet(t) -> void:
	var weather := Weather.new(3)
	var stayed_wet := false
	for i in 6000:
		weather.advance(0.05)
		if weather.rain > 0.0 and weather.cloud < 0.6:
			t.ok(false, "rain without clouds")
		stayed_wet = stayed_wet or (weather.rain == 0.0 and weather.cloud == 0.0 and weather.wet > 0.3)
	t.ok(stayed_wet)
