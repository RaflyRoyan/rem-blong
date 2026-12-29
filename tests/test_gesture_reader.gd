extends RefCounted

const START := Vector2(500, 900)


func _swipe(offset: Vector2) -> int:
	var reader := GestureReader.new(1000.0)
	reader.press(START, 0.0)
	return reader.drag(START + offset)


func test_swipe_fires_while_dragging(t) -> void:
	t.eq(_swipe(Vector2(60, 0)), GestureReader.Gesture.RIGHT)
	t.eq(_swipe(Vector2(-60, 0)), GestureReader.Gesture.LEFT)
	t.eq(_swipe(Vector2(0, -60)), GestureReader.Gesture.UP)
	t.eq(_swipe(Vector2(0, 60)), GestureReader.Gesture.DOWN)


func test_diagonal_uses_the_longer_axis(t) -> void:
	t.eq(_swipe(Vector2(80, 50)), GestureReader.Gesture.RIGHT)
	t.eq(_swipe(Vector2(50, -80)), GestureReader.Gesture.UP)


func test_one_touch_gives_one_swipe(t) -> void:
	var reader := GestureReader.new(1000.0)
	reader.press(START, 0.0)
	reader.drag(START + Vector2(60, 0))
	t.eq(reader.drag(START + Vector2(200, 0)), GestureReader.Gesture.NONE)
	t.eq(reader.release(START + Vector2(200, 0), 0.1), GestureReader.Gesture.NONE)


func test_small_movement_is_a_tap(t) -> void:
	var reader := GestureReader.new(1000.0)
	reader.press(START, 0.0)
	t.eq(reader.drag(START + Vector2(30, 0)), GestureReader.Gesture.NONE)
	t.eq(reader.release(START + Vector2(30, 0), 0.1), GestureReader.Gesture.TAP)


func test_flick_without_drag_events_still_counts(t) -> void:
	var reader := GestureReader.new(1000.0)
	reader.press(START, 0.0)
	t.eq(reader.release(START + Vector2(-90, 0), 0.05), GestureReader.Gesture.LEFT)


func _second_tap(gap: float) -> int:
	var reader := GestureReader.new(1000.0)
	reader.press(START, 0.95)
	reader.release(START, 1.0)
	reader.press(START, 0.95 + gap)
	return reader.release(START, 1.0 + gap)


func test_double_tap_needs_two_quick_taps(t) -> void:
	t.eq(_second_tap(0.2), GestureReader.Gesture.DOUBLE_TAP)
	t.eq(_second_tap(0.5), GestureReader.Gesture.TAP)


func test_swipe_is_not_the_first_tap(t) -> void:
	var reader := GestureReader.new(1000.0)
	reader.press(START, 0.0)
	reader.release(START, 0.05)
	reader.press(START, 0.1)
	reader.drag(START + Vector2(60, 0))
	reader.release(START + Vector2(60, 0), 0.15)
	reader.press(START, 0.2)
	t.eq(reader.release(START, 0.25), GestureReader.Gesture.TAP)


func test_drag_without_press_is_ignored(t) -> void:
	var reader := GestureReader.new(1000.0)
	t.eq(reader.drag(START), GestureReader.Gesture.NONE)
	t.eq(reader.release(START, 0.1), GestureReader.Gesture.NONE)
