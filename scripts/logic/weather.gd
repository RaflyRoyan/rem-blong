class_name Weather
extends RefCounted
## Sun, clouds and rain that change by chance during the ride. It only
## changes how things look and sound, never the rules.

## How long each spell lasts, in seconds, from the shortest to the longest.
const RAINY := Vector2(14, 28)
const DRY := Vector2(14, 30)
const SAME_LIGHT := Vector2(30, 55)

## How long the changes themselves take, in seconds.
const SUNSET := 8.0
const CLOUDING := 4.0
const DOWNPOUR := 2.0
const SOAKING := 5.0
const DRYING := 14.0

## 1 is noon and 0 is night.
var day := 1.0
var cloud := 0.0
var rain := 0.0
## How wet the road is. It stays wet for a while after the rain.
var wet := 0.0

var is_day := true
var is_rainy := false

var _rng := RandomNumberGenerator.new()
var _light_left := 0.0
var _spell_left := 0.0


func _init(chance_seed: int) -> void:
	_rng.seed = chance_seed
	settle(_rng.randf() < 0.5, _rng.randf() < 0.5)
	_light_left = _pick(SAME_LIGHT)
	_spell_left = _pick(RAINY if is_rainy else DRY)


## Changes to this weather at once.
func settle(to_day: bool, to_rain: bool) -> void:
	is_day = to_day
	is_rainy = to_rain
	day = float(is_day)
	cloud = float(is_rainy)
	rain = cloud
	wet = cloud


func advance(delta: float) -> void:
	_light_left -= delta
	if _light_left <= 0.0:
		is_day = not is_day
		_light_left = _pick(SAME_LIGHT)
	_spell_left -= delta
	if _spell_left <= 0.0:
		is_rainy = not is_rainy
		_spell_left = _pick(RAINY if is_rainy else DRY)
	day = move_toward(day, float(is_day), delta / SUNSET)
	# Clouds come before the rain and leave after it.
	if is_rainy or rain <= 0.0:
		cloud = move_toward(cloud, float(is_rainy), delta / CLOUDING)
	if not is_rainy or cloud > 0.6:
		rain = move_toward(rain, float(is_rainy), delta / DOWNPOUR)
	if rain > 0.0:
		wet = move_toward(wet, 1.0, rain * delta / SOAKING)
	else:
		wet = move_toward(wet, 0.0, delta / DRYING)


func _pick(times: Vector2) -> float:
	return _rng.randf_range(times.x, times.y)
