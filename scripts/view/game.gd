extends Node3D
## Connects touch input, the run and its pictures.

enum Phase { READY, RUNNING, ENDED }

const CONTROLS := "Ketuk untuk mulai\n\nGeser kiri/kanan: pindah\nGeser atas: lompat\nGeser bawah: nunduk\nKetuk 2x: rem sandal"
const CAMERA_OFFSET := Vector3(0, 4.6, 8.0)
const CAMERA_PITCH := -17.0
const CAMERA_FOLLOW := 0.6
const RESTART_DELAY := 0.7
const FILL_AHEAD := 120.0
const KEEP_BEHIND := 15.0

var phase := Phase.READY
var run: RunState

var _gestures: GestureReader
var _next_lap := 0
var _ended_for := 0.0

@onready var _road: RoadView = $Road
@onready var _actors: Node3D = $Actors
@onready var _player: PlayerView = $Actors/Player
@onready var _chasers: ChaserView = $Actors/Chasers
@onready var _camera: Camera3D = $Camera
@onready var _hud: Hud = $Hud


func _ready() -> void:
	_gestures = GestureReader.new(get_viewport().get_visible_rect().size.x)
	_road.height_at = TestRoad.height_at
	_camera.rotation_degrees.x = CAMERA_PITCH
	_reset()
	_hud.show_message(CONTROLS)


func start_run() -> void:
	_reset()
	phase = Phase.RUNNING
	_hud.show_message("")


func _reset() -> void:
	run = RunState.new()
	_next_lap = 0
	_ended_for = 0.0
	_fill_road()
	_draw_run(0.0)


func _process(delta: float) -> void:
	if phase == Phase.RUNNING:
		_fill_road()
		for event in run.advance(delta, TestRoad.slope_at(run.speed.distance)):
			_handle(event.type)
	elif phase == Phase.ENDED:
		_ended_for += delta
	_draw_run(delta)


func _handle(type: String) -> void:
	match type:
		"stumble":
			_player.stumble()
			Input.vibrate_handheld(80)
		"caught":
			_end("Tertangkap warga!")
		"crash":
			Input.vibrate_handheld(200)
			_end("Nabrak!")


func _end(title: String) -> void:
	phase = Phase.ENDED
	_hud.show_message("%s\n%d m\n\nKetuk untuk kabur lagi" % [title, int(run.speed.distance)])


func _fill_road() -> void:
	while _next_lap * TestRoad.LENGTH < run.speed.distance + FILL_AHEAD:
		run.obstacles.append_array(TestRoad.obstacles(_next_lap))
		run.pickups.append_array(TestRoad.pickups(_next_lap))
		_next_lap += 1
	var limit := run.speed.distance - KEEP_BEHIND
	var is_near := func(item: Dictionary) -> bool: return item.z > limit
	run.obstacles = run.obstacles.filter(is_near)
	run.pickups = run.pickups.filter(is_near)


func _draw_run(delta: float) -> void:
	var distance := run.speed.distance
	_road.show_items(run.obstacles, run.pickups, distance)
	_actors.position = Vector3(0, _road.height_at.call(distance), -distance)
	_actors.rotation.x = _road.pitch_at(distance)
	_player.sync(run, delta)
	_chasers.sync(run.chase.gap)
	_camera.position = _actors.position + CAMERA_OFFSET
	_camera.position.x = run.motor.x * CAMERA_FOLLOW
	_hud.sync(run)


func _input(event: InputEvent) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if event is InputEventScreenTouch and event.index == 0:
		if event.pressed:
			_gestures.press(event.position, now)
		else:
			_act(_gestures.release(event.position, now))
	elif event is InputEventScreenDrag and event.index == 0:
		_act(_gestures.drag(event.position))
	elif event is InputEventKey and event.pressed and not event.echo:
		_act(_gesture_for_key(event.keycode))


func _gesture_for_key(key: Key) -> GestureReader.Gesture:
	match key:
		KEY_LEFT:
			return GestureReader.Gesture.LEFT
		KEY_RIGHT:
			return GestureReader.Gesture.RIGHT
		KEY_UP:
			return GestureReader.Gesture.UP
		KEY_DOWN:
			return GestureReader.Gesture.DOWN
		KEY_SPACE:
			return GestureReader.Gesture.DOUBLE_TAP if phase == Phase.RUNNING else GestureReader.Gesture.TAP
	return GestureReader.Gesture.NONE


func _act(gesture: GestureReader.Gesture) -> void:
	if phase != Phase.RUNNING:
		var tapped := gesture in [GestureReader.Gesture.TAP, GestureReader.Gesture.DOUBLE_TAP]
		# The short wait stops a last-second tap from skipping the result.
		if tapped and (phase == Phase.READY or _ended_for >= RESTART_DELAY):
			start_run()
		return
	match gesture:
		GestureReader.Gesture.LEFT:
			run.motor.move(-1)
		GestureReader.Gesture.RIGHT:
			run.motor.move(1)
		GestureReader.Gesture.UP:
			run.motor.jump()
		GestureReader.Gesture.DOWN:
			run.motor.duck()
		GestureReader.Gesture.DOUBLE_TAP:
			run.speed.try_brake()
