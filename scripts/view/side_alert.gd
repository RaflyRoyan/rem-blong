class_name SideAlert
extends Control
## A blinking sign at the edge of the screen: someone comes out of a side
## street from there.

const SIZE := 105.0
const BLINK := 0.26
## It is gone this many seconds before they meet. By then it is all visible.
const GONE_AT := 0.35

## -1 for the left edge, 1 for the right, 0 when nobody comes.
var side := 0
var _shown := false


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func sync(run: RunState) -> void:
	side = 0
	var time := INF
	for item: Dictionary in run.obstacles:
		if item.kind in ObstacleRules.CROSSING and item.has("heard") and not run.flight.is_on():
			time = (item.z - run.speed.distance) / run.speed.current_speed(0)
			if time > GONE_AT:
				side = -item.way
	_shown = side != 0 and fmod(time, BLINK) < BLINK * 0.62
	queue_redraw()


func _draw() -> void:
	if not _shown:
		return
	var c := Vector2(150.0 if side < 0 else size.x - 150.0, size.y * 0.46)
	for ring: Array in [[1.0, "20242c"], [0.88, "ff5a1c"]]:
		var r: float = SIZE * ring[0]
		draw_colored_polygon([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0)], Color(ring[1]))
	# An arrow head that points into the road.
	var tip := c + Vector2(-side * SIZE * 1.45, 0)
	draw_colored_polygon([tip, tip + Vector2(side * 42, -44), tip + Vector2(side * 42, 44)], Color("ff5a1c"))
	draw_rect(Rect2(c + Vector2(-9, -52), Vector2(18, 62)), Color.WHITE)
	draw_circle(c + Vector2(0, 34), 11.0, Color.WHITE)
