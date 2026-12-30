extends RefCounted

const START := Vector2(500, 900)


func _swipe(offset: Vector2) -> int:
	var reader := GestureReader.new(1000.0)
	reader.press(START)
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
	reader.press(START)
	reader.drag(START + Vector2(60, 0))
	t.eq(reader.drag(START + Vector2(200, 0)), GestureReader.Gesture.NONE)
	t.eq(reader.release(START + Vector2(200, 0)), GestureReader.Gesture.NONE)


func test_small_movement_is_a_tap(t) -> void:
	var reader := GestureReader.new(1000.0)
	reader.press(START)
	t.eq(reader.drag(START + Vector2(30, 0)), GestureReader.Gesture.NONE)
	t.eq(reader.release(START + Vector2(30, 0)), GestureReader.Gesture.TAP)


func test_flick_without_drag_events_still_counts(t) -> void:
	var reader := GestureReader.new(1000.0)
	reader.press(START)
	t.eq(reader.release(START + Vector2(-90, 0)), GestureReader.Gesture.LEFT)


func test_every_quick_tap_is_a_tap(t) -> void:
	var reader := GestureReader.new(1000.0)
	for i in 2:
		reader.press(START)
		t.eq(reader.release(START), GestureReader.Gesture.TAP)


func test_drag_without_press_is_ignored(t) -> void:
	var reader := GestureReader.new(1000.0)
	t.eq(reader.drag(START), GestureReader.Gesture.NONE)
	t.eq(reader.release(START), GestureReader.Gesture.NONE)
