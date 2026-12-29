class_name CoinFlights
extends Control
## Small coins that fly from the road to the number at the top.

const TIME := 0.45

## Each is {from, time}.
var _flights: Array = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func start(from: Vector2) -> void:
	_flights.append({"from": from, "time": 0.0})


func clear() -> void:
	_flights.clear()
	queue_redraw()


func count() -> int:
	return _flights.size()


## Returns how many coins arrived.
func advance(delta: float) -> int:
	for flight: Dictionary in _flights:
		flight.time += delta
	var before := _flights.size()
	_flights = _flights.filter(func(flight: Dictionary) -> bool: return flight.time < TIME)
	queue_redraw()
	return before - _flights.size()


func draw_towards(target: Vector2) -> void:
	for flight: Dictionary in _flights:
		flight.target = target


func _draw() -> void:
	for flight: Dictionary in _flights:
		if not flight.has("target"):
			continue
		var way: float = flight.time / TIME
		var at: Vector2 = flight.from.lerp(flight.target, way * way)
		at.x += sin(way * PI) * 90.0
		var radius := lerpf(40.0, 24.0, way)
		draw_circle(at, radius, Color("b06f0c"))
		draw_circle(at, radius * 0.86, Color("eba61f"))
		draw_circle(at, radius * 0.62, Color("ffd84a"))
