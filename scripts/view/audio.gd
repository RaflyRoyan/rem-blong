class_name Audio
extends Node
## Everything that can be heard. The sounds come from tools/suara/suara.js.

signal played(sound: String)

## How loud each sound is, in decibels.
const EFFECTS := {
	"coin": -13.0, "splash": -7.0,
	"stumble": -4.0, "crash": -6.0, "horn": -14.0, "horn_motor": -13.0, "portal_rests": -9.0,
	"teriak_sandal": -6.0, "teriak_air": -6.0, "teriak_panci": -6.0,
	"lempar": -11.0, "siram": -8.0, "lempar_panci": -9.0, "plak": -5.0, "klontang": -6.0,
	"helm": -8.0, "magnet": -11.0, "gorengan": -6.0, "jamu": -9.0, "layangan": -8.0,
	"helm_off": -5.0, "beli": -8.0, "smash": -4.0,
}
## Spoken lines. They stop when their scene is left.
const VOICES := {
	"bubar": -4.0, "satu_lagi": -4.0, "kena": -4.0, "marah": -13.0,
	"bejo_pulang": -4.0, "bejo_lho": -3.0, "bejo_bukan": -3.0, "bejo_rem_blong": -2.0,
	"bejo_ampun": -3.0, "bejo_aduh": -3.0,
	"pak_rt_0": -3.0, "pak_rt_1": -3.0, "pak_rt_2": -3.0, "pak_rt_3": -3.0, "pak_rt_4": -3.0,
	"pak_rt_5": -3.0, "pak_rt_6": -3.0, "pak_rt_7": -3.0, "pak_rt_8": -3.0, "pak_rt_9": -3.0,
}
const LOOPS := {"music": -9.0, "crowd": -5.0, "chain": -13.0, "rain": -21.0}

## The crowd can always be heard, so the chase never seems over.
const FAR_CROWD := 0.15
## How fast a loop gets louder or softer, in full volumes per second.
const FADE := 4.0

## Players for each effect, so quick repeats can overlap at their own pitch.
const COPIES := 4

var _effects := {}
var _players := {}
var _levels := {}
var _goals := {}


func _ready() -> void:
	for sound: String in EFFECTS:
		_effects[sound] = []
		for i in COPIES:
			_effects[sound].append(_add(sound, EFFECTS[sound]))
	for sound: String in VOICES:
		_effects[sound] = [_add(sound, VOICES[sound])]
	for sound: String in LOOPS:
		var player := _add(sound, LOOPS[sound])
		player.stream.loop = true
		player.volume_linear = 0.0
		_levels[sound] = 0.0
		_goals[sound] = 0.0


## From FAR_CROWD at the normal gap to 1 after a stumble.
static func crowd_level(gap: float) -> float:
	return clampf(remap(gap, Tuning.GAP_NORMAL, Tuning.GAP_NORMAL - Tuning.STUMBLE_COST, FAR_CROWD, 1.0), FAR_CROWD, 1.0)


func play(sound: String, pitch := 1.0) -> void:
	var player: AudioStreamPlayer = _effects[sound].pop_front()
	_effects[sound].append(player)
	player.pitch_scale = pitch
	player.play()
	played.emit(sound)


## Plays the lines whose moment lies between two times. Cues are {time: sound}.
func play_cues(cues: Dictionary, from: float, to: float) -> void:
	for time: float in cues:
		if time > from and time <= to:
			play(cues[time])


func stop_voices() -> void:
	for sound: String in VOICES:
		_effects[sound][0].stop()


## Level goes from 0 to 1. The loop fades there by itself.
func set_level(sound: String, level: float) -> void:
	_goals[sound] = level


## The chain ticks faster as the bike speeds up. 0 is standing still.
func set_wheel_speed(speed: float) -> void:
	set_level("chain", 1.0 if speed > 0.0 else 0.0)
	if speed > 0.0:
		_players.chain.pitch_scale = minf(speed / Tuning.START_SPEED, 3.0)


func set_enabled(on: bool) -> void:
	AudioServer.set_bus_mute(0, not on)


func set_paused(paused: bool) -> void:
	for player: AudioStreamPlayer in get_children():
		player.stream_paused = paused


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
