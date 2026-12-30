class_name GestureReader
extends RefCounted
## Turns one finger's touches into game gestures.

enum Gesture { NONE, LEFT, RIGHT, UP, DOWN, TAP }

var _threshold: float
var _pressed := false
var _start := Vector2.ZERO


func _init(screen_width: float) -> void:
	_threshold = screen_width * Tuning.SWIPE_FRACTION


func press(pos: Vector2) -> void:
	_pressed = true
	_start = pos


func drag(pos: Vector2) -> Gesture:
	if not _pressed or pos.distance_to(_start) < _threshold:
		return Gesture.NONE
	# One touch gives one swipe, so the rest of this touch is ignored.
	_pressed = false
	var offset := pos - _start
	if absf(offset.x) >= absf(offset.y):
		return Gesture.RIGHT if offset.x > 0.0 else Gesture.LEFT
	return Gesture.DOWN if offset.y > 0.0 else Gesture.UP


func release(pos: Vector2) -> Gesture:
	if not _pressed:
		return Gesture.NONE
	var swipe := drag(pos)
	if swipe != Gesture.NONE:
		return swipe
	_pressed = false
	return Gesture.TAP
