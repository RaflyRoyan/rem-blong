extends Node3D
## Connects touch input, the run, the story scenes and their pictures.

enum Phase { READY, INTRO, RUNNING, ENDING, ENDED }

const CONTROLS := "Geser kiri/kanan: pindah    Atas: lompat\nBawah: nunduk    Ketuk 2x: rem sandal\n\nKetuk untuk mulai"
const RESTART_DELAY := 0.7
const FILL_AHEAD := 120.0
const KEEP_BEHIND := 15.0

var phase := Phase.READY
var run: RunState

var _gestures: GestureReader
var _lecture := Lecture.new()
var _line := ""
var _intro_seen := false
var _next_lap := 0
var _phase_time := 0.0

@onready var _road: RoadView = $Road
@onready var _stage: Stage = $Stage
@onready var _camera: Camera3D = $Camera
@onready var _hud: Hud = $Hud
@onready var _caption: Caption = $Caption


func _ready() -> void:
	_gestures = GestureReader.new(get_viewport().get_visible_rect().size.x)
	_road.height_at = TestRoad.height_at
	_reset()
	go_to(Phase.READY)


func go_to(next: Phase) -> void:
	phase = next
	_phase_time = 0.0
	_caption.visible = false
	_hud.show_numbers(phase == Phase.RUNNING)
	_hud.show_message("", "")
	match phase:
		Phase.READY:
			_hud.show_message("REM BLONG", CONTROLS)
		Phase.INTRO:
			_intro_seen = true
		Phase.RUNNING:
			_reset()
		Phase.ENDING:
			_line = _lecture.next()
		Phase.ENDED:
			_hud.show_message("%d m" % int(run.speed.distance), "Rp %d\n\nKetuk untuk kabur lagi" % run.coins)
	_draw_phase(0.0)


func _reset() -> void:
	run = RunState.new()
	_next_lap = 0
	_stage.reset()
	_fill_road()


func _process(delta: float) -> void:
	_phase_time += delta
	match phase:
		Phase.INTRO:
			if _phase_time >= Intro.LENGTH:
				go_to(Phase.RUNNING)
		Phase.RUNNING:
			_fill_road()
			for event in run.advance(delta, TestRoad.slope_at(run.speed.distance)):
				_handle(event.type)
		Phase.ENDING:
			if _phase_time >= Ending.LENGTH:
				go_to(Phase.ENDED)
	_draw_phase(delta)


func _handle(type: String) -> void:
	match type:
		"stumble":
			_stage.player.stumble()
			Input.vibrate_handheld(80)
		"crash":
			Input.vibrate_handheld(200)
			go_to(Phase.ENDING)
		"caught":
			go_to(Phase.ENDING)


func _fill_road() -> void:
	while _next_lap * TestRoad.LENGTH < run.speed.distance + FILL_AHEAD:
		run.obstacles.append_array(TestRoad.obstacles(_next_lap))
		run.pickups.append_array(TestRoad.pickups(_next_lap))
		_next_lap += 1
	var limit := run.speed.distance - KEEP_BEHIND
	var is_near := func(item: Dictionary) -> bool: return item.z > limit
	run.obstacles = run.obstacles.filter(is_near)
	run.pickups = run.pickups.filter(is_near)


func _draw_phase(delta: float) -> void:
	var distance := run.speed.distance
	_stage.position = Vector3(0, _road.height_at.call(distance), -distance)
	_stage.rotation.x = _road.pitch_at(distance)
	match phase:
		Phase.READY:
			_stage.player.ride(0.0)
			_stage.chasers.visible = false
			_stage.aim(_camera, Vector3(1.7, 1.35, -3.2), Vector3(0, 0.95, 0.6), 38)
		Phase.INTRO:
			_stage.chasers.visible = true
			Intro.show(_stage, _camera, _caption, _phase_time)
		Phase.RUNNING:
			_draw_run(delta)
		Phase.ENDING:
			Ending.show(_stage, _camera, _caption, _phase_time, run.finish_reason, _line)
		Phase.ENDED:
			Ending.show(_stage, _camera, _caption, Ending.LENGTH + _phase_time, run.finish_reason, _line)
			_caption.visible = false
	# The losing scene is cut to a clear bit of road. The road comes last
	# because it depends on where the camera faces.
	var on_set := phase == Phase.ENDED or (phase == Phase.ENDING and _phase_time >= Ending.SURROUNDED)
	_road.show_items([] if on_set else run.obstacles, [] if on_set else run.pickups, distance)


func _draw_run(delta: float) -> void:
	_stage.chasers.visible = true
	_stage.player.sync(run, delta)
	_stage.chasers.sync(run.chase.gap, delta)
	_camera.fov = GameCamera.FOV
	_camera.position = _stage.position + GameCamera.OFFSET
	_camera.position.x = run.motor.x * GameCamera.FOLLOW
	_camera.look_at(_camera.position + GameCamera.DIRECTION)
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
	if phase == Phase.RUNNING:
		_steer(gesture)
	elif gesture in [GestureReader.Gesture.TAP, GestureReader.Gesture.DOUBLE_TAP]:
		_continue()


func _continue() -> void:
	match phase:
		Phase.READY:
			go_to(Phase.RUNNING if _intro_seen else Phase.INTRO)
		Phase.INTRO:
			go_to(Phase.RUNNING)
		Phase.ENDING:
			# The short wait stops a last-second tap from skipping the scene.
			if _phase_time >= RESTART_DELAY:
				go_to(Phase.ENDED)
		Phase.ENDED:
			if _phase_time >= RESTART_DELAY:
				go_to(Phase.RUNNING)


func _steer(gesture: GestureReader.Gesture) -> void:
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
			if not run.speed.try_brake() and run.speed.sandals == 0 and not run.speed.is_braking():
				_stage.player.hot_foot()
