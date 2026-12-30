class_name Flight
extends RefCounted
## The ride under a kite: up, along a row of coins, and down onto the bike.
##
## It is measured along the road and not in seconds, so that the coins and
## the place to land are known from the start.

const KIND := "layangan"
## Above the cables, the flags and the welcome gate.
const HEIGHT := 9.0
## Seconds at the speed of the moment the kite is taken.
const TIME := 6.5
const RISE_TIME := 0.8
const LANDING_TIME := 1.1
## The road stays empty this many seconds after the landing.
const CLEAR_AFTER := 2.0
## The kite flickers this many seconds before it comes down.
const WARNING := 1.5

const BIKE_LEAD := 3.0

const COIN_SPACING := 2.0
const COINS_IN_ROW := 7
## Seconds to move to the next lane between two rows.
const TURN_TIME := 0.42

## A better kite flies longer.
var time := TIME

var _from := 0.0
var _here := 0.0
var _to := -INF
var _speed := 1.0


func start(distance: float, speed: float) -> void:
	_from = distance
	_here = distance
	_speed = speed
	_to = distance + time * speed


func move_to(distance: float) -> void:
	_here = distance


func is_on() -> bool:
	return _here < _to


## How far the empty bike rolls ahead of its rider, to stay in view.
func bike_lead() -> float:
	return BIKE_LEAD * height() / HEIGHT


## Meters above the road.
func height() -> float:
	if not is_on():
		return 0.0
	return HEIGHT * smoothstep(0.0, RISE_TIME, (_here - _from) / _speed) * (1.0 - landing())


## 0 until the way down begins, 1 on the ground.
func landing() -> float:
	return smoothstep(LANDING_TIME, 0.0, seconds_left()) if is_on() else 1.0


func seconds_left() -> float:
	return maxf(_to - _here, 0.0) / _speed if is_on() else 0.0


## What is left of the flight, from 1 to 0.
func left() -> float:
	return seconds_left() / time


## Where nothing may stand in the way, as Vector2(from, to).
func landing_strip() -> Vector2:
	return Vector2(_to - LANDING_TIME * _speed, _to + CLEAR_AFTER * _speed)


## Rows of coins that wind from lane to lane, starting in the given one.
func coins(lane: int) -> Array:
	var made: Array = []
	var end := landing_strip().x
	var z := _from + RISE_TIME * _speed
	var way := 1 if int(_from) % 2 == 0 else -1
	while z < end:
		for i in COINS_IN_ROW:
			if z < end:
				made.append({"kind": "coin", "lane": lane, "z": z, "air": true})
			z += COIN_SPACING
		z += TURN_TIME * _speed - COIN_SPACING
		if absi(lane + way) > 1:
			way = -way
		lane += way
	return made
