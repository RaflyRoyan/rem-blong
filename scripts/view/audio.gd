class_name Audio
extends Node
## Everything that can be heard. The sounds come from tools/suara/suara.js.

signal played(sound: String)

## How loud each sound is, in decibels.
const EFFECTS := {
	"coin": -13.0, "sandal": -5.0, "brake": -9.0, "splash": -7.0,
	"stumble": -4.0, "crash": -2.0, "horn": -14.0,
}
const LOOPS := {"music": -9.0, "crowd": -5.0, "chain": -13.0}

## The crowd can always be heard, so the chase never seems over.
const FAR_CROWD := 0.15
## How fast a loop gets louder or softer, in full volumes per second.
const FADE := 4.0

var _players := {}
var _levels := {}
var _goals := {}


func _ready() -> void:
	for sound: String in EFFECTS:
		_add(sound, EFFECTS[sound]).max_polyphony = 4
	for sound: String in LOOPS:
		var player := _add(sound, LOOPS[sound])
		player.stream.loop = true
		player.volume_linear = 0.0
		_levels[sound] = 0.0
		_goals[sound] = 0.0


## From FAR_CROWD at the normal gap to 1 after a stumble.
static func crowd_level(gap: float) -> float:
	return clampf(remap(gap, Tuning.GAP_NORMAL, Tuning.GAP_NORMAL - Tuning.STUMBLE_COST, FAR_CROWD, 1.0), FAR_CROWD, 1.0)


func play(sound: String) -> void:
	_players[sound].play()
	played.emit(sound)


## Level goes from 0 to 1. The loop fades there by itself.
func set_level(sound: String, level: float) -> void:
	_goals[sound] = level


## The chain ticks faster as the bike speeds up. 0 is standing still.
func set_wheel_speed(speed: float) -> void:
	set_level("chain", 1.0 if speed > 0.0 else 0.0)
	if speed > 0.0:
		_players.chain.pitch_scale = speed / Tuning.START_SPEED


func set_enabled(on: bool) -> void:
	AudioServer.set_bus_mute(0, not on)


func set_paused(paused: bool) -> void:
	for sound: String in _players:
		_players[sound].stream_paused = paused


func is_paused() -> bool:
	return _players.music.stream_paused


func stream_of(sound: String) -> AudioStreamOggVorbis:
	return _players[sound].stream


func level_of(sound: String) -> float:
	return _levels[sound]


func advance(delta: float) -> void:
	for sound: String in _levels:
		var player: AudioStreamPlayer = _players[sound]
		_levels[sound] = move_toward(_levels[sound], _goals[sound], FADE * delta)
		player.volume_linear = _levels[sound] * db_to_linear(LOOPS[sound])
		if player.playing != (_levels[sound] > 0.0):
			player.playing = _levels[sound] > 0.0


func _add(sound: String, volume: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = load("res://assets/audio/%s.ogg" % sound)
	player.volume_db = volume
	add_child(player)
	_players[sound] = player
	return player
