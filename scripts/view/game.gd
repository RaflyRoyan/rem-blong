extends Node3D
## Connects touch input, the run, the story scenes and their pictures.

enum Phase { TITLE, INTRO, RUNNING, ENDING, ENDED, PAUSED, SHOP }

const RESTART_DELAY := 0.7
## Coins picked up quickly after each other sound higher and higher, up
## these steps in semitones.
const COIN_STEPS := [0, 2, 4, 5, 7, 9, 11, 12]
const COIN_STREAK_TIME := 0.6
## What it sounds like when something thrown hits Bejo.
const HITS := {
	ObstacleRules.Kind.THROWN_SANDAL: "plak",
	ObstacleRules.Kind.THROWN_WATER: "splash",
	ObstacleRules.Kind.THROWN_POT: "klontang",
}

var phase := Phase.TITLE
var run: RunState
var save := SaveStore.new()
var weather := Weather.new(randi())
var quit: Callable = func() -> void: get_tree().quit()

var _gestures: GestureReader
var _lecture := Lecture.new()
var _line := ""
var _phase_time := 0.0
var _tutorial: Tutorial
var _is_record := false
## Coins of this run that are already in the savings.
var _banked := 0
## Seconds until the run goes on after a pause.
var _resume_in := 0.0
var _fov := GameCamera.FOV
var _coin_streak := 0
var _last_coin := -INF

@onready var _road: RoadView = $Road
@onready var _stage: Stage = $Stage
@onready var _camera: Camera3D = $Camera
@onready var _hud: Hud = $Hud
@onready var _caption: Caption = $Caption
@onready var _screens: Screens = $Screens
@onready var _audio: Audio = $Audio
@onready var _weather_view: WeatherView = $WeatherView
@onready var _environment: Environment = $WorldEnvironment.environment


func _ready() -> void:
	_gestures = GestureReader.new(get_viewport().get_visible_rect().size.x)
	save.load_data()
	_audio.set_enabled(save.sound_on)
	_hud.pause_button.pressed.connect(_pause)
	_screens.pressed.connect(_on_button)
	_screens.shop.chosen.connect(_on_shop)
	go_to(Phase.TITLE)


## From is where a scene starts, in seconds.
func go_to(next: Phase, from := 0.0) -> void:
	var before := phase
	phase = next
	_phase_time = from
	_caption.visible = false
	_hud.show_numbers(phase == Phase.RUNNING)
	_hud.show_hint(GestureReader.Gesture.NONE)
	_hud.show_count("")
	_screens.hide_all()
	_audio.set_paused(phase == Phase.PAUSED)
	match phase:
		Phase.TITLE:
			_reset()
			_screens.show_title(save)
		Phase.SHOP:
			_audio.stop_voices()
			_reset()
			_screens.show_shop(save)
		Phase.INTRO:
			_reset()
			if Intro.CUES.has(from):
				_audio.play(Intro.CUES[from])
		Phase.RUNNING:
			if before == Phase.PAUSED:
				_resume_in = Tuning.RESUME_TIME
			else:
				_reset()
		Phase.PAUSED:
			_keep_result()
			_screens.show_pause(int(run.speed.distance), run.coins, save)
		Phase.ENDING:
			_keep_result()
			_line = _lecture.next()
		Phase.ENDED:
			_audio.stop_voices()
			_screens.show_end(int(run.speed.distance), run.coins, save, _is_record)
	_draw_phase(0.0)


func _reset() -> void:
	_tutorial = null if save.tutorial_seen else Tutorial.new()
	run = RunState.new(ChunkPicker.new(randi(), ChunkLibrary.tutorial() if _tutorial else []))
	Shop.equip(save, run)
	_banked = 0
	_is_record = false
	_resume_in = 0.0
	_fov = GameCamera.FOV
	_coin_streak = 0
	_last_coin = -INF
	_audio.stop_voices()
	_road.clear_thrown()
	_road.run = run
	_stage.player.set_bike(save.bike)
	_stage.reset()


## Saved as soon as the ride stops, in case the app is closed after that.
func _keep_result() -> void:
	if save.submit_distance(int(run.speed.distance)):
		_is_record = true
	save.coins += run.coins - _banked
	_banked = run.coins
	save.save_data()


func _process(delta: float) -> void:
	if phase == Phase.PAUSED:
		return
	delta = minf(delta, Tuning.LONGEST_FRAME)
	_phase_time += delta
	weather.advance(delta)
	_mix(delta)
	match phase:
		Phase.INTRO:
			if _phase_time >= Intro.LENGTH:
				go_to(Phase.RUNNING)
		Phase.RUNNING:
			_weather_view.watch(delta, Engine.get_frames_per_second())
			delta = _ride(delta)
		Phase.ENDING:
			if _phase_time >= Ending.LENGTH:
				go_to(Phase.ENDED)
	_draw_phase(delta)


## Moves the run on and returns how much time passed in it.
func _ride(delta: float) -> float:
	if _resume_in > 0.0:
		_resume_in -= delta
		_hud.show_count("" if _resume_in <= 0.0 else str(ceili(_resume_in / Tuning.RESUME_TIME * 3.0)))
		return 0.0
	if _tutorial:
		_hud.show_hint(_tutorial.hint(run))
		delta *= _tutorial.time_scale(run)
	for event in run.advance(delta, run.slope_at(run.speed.distance)):
		_handle(event)
	if _tutorial and _tutorial.is_over(run):
		_tutorial = null
		_hud.show_hint(GestureReader.Gesture.NONE)
		save.tutorial_seen = true
		save.save_data()
	return delta


## Sets how loud the music, the crowd and the wheels are.
func _mix(delta: float) -> void:
	var music := 1.0
	var crowd := 0.0
	var wheels := 0.0
	match phase:
		Phase.INTRO:
			music = 0.6
			crowd = Intro.crowd_level(_phase_time)
		Phase.RUNNING:
			crowd = Audio.crowd_level(run.chase.gap)
			if _resume_in <= 0.0:
				wheels = run.speed.current_speed(run.slope_at(run.speed.distance)) * (1.0 - 0.7 * run.flight.height() / Flight.HEIGHT)
		Phase.ENDING:
			music = 0.35
			crowd = Ending.crowd_level(_phase_time)
		Phase.ENDED:
			music = 0.6
	var before := _phase_time - delta
	if phase == Phase.INTRO:
		_audio.play_cues(Intro.CUES, before, _phase_time)
	elif phase == Phase.ENDING:
		_audio.play_cues(Ending.cues(Lecture.LINES.find(_line)), before, _phase_time)
	_audio.set_level("music", music)
	_audio.set_level("rain", weather.rain)
	_audio.set_level("crowd", crowd)
	_audio.set_wheel_speed(wheels)
	_audio.advance(delta)


func _handle(event: Dictionary) -> void:
	if event.type in Audio.EFFECTS and event.type != "coin":
		_audio.play(event.type)
	if event.type in ["stumble", "helm_off", "bounced", "caught"] and event.item.kind in HITS:
		if event.type != "caught":
			_audio.play(HITS[event.item.kind])
		if event.item.kind == ObstacleRules.Kind.THROWN_WATER and event.type != "bounced":
			_stage.player.extras.soak()
	match event.type:
		"coin":
			_take_coin()
			if event.item.has("bonus"):
				_hud.fly_coin(_camera.unproject_position(_stage.player.bike.global_position))
		"smash":
			_road.throw(event.item)
			Input.vibrate_handheld(40)
		"helm_off":
			_stage.player.stumble()
			_stage.player.extras.drop_helmet()
			Input.vibrate_handheld(80)
		"stumble":
			_stage.player.stumble()
			Input.vibrate_handheld(80)
		"crash":
			Input.vibrate_handheld(200)
			go_to(Phase.ENDING)
		"caught":
			_audio.play("kena")
			go_to(Phase.ENDING)


func _take_coin() -> void:
	_coin_streak = mini(_coin_streak + 1, COIN_STEPS.size() - 1) if _phase_time - _last_coin < COIN_STREAK_TIME else 0
	_last_coin = _phase_time
	_audio.play("coin", 2.0 ** (COIN_STEPS[_coin_streak] / 12.0))
	_stage.player.extras.sparkle()
	_hud.fly_coin(_camera.unproject_position(_stage.player.heart()))


func _draw_phase(delta: float) -> void:
	var distance := run.speed.distance
	_stage.position = Vector3(0, _road.surface_at(distance), -distance)
	_stage.rotation.x = _road.pitch_at(distance)
	match phase:
		Phase.TITLE:
			_stage.player.ride(0.0)
			_stage.chasers.visible = false
			_stage.aim(_camera, Vector3(1.8, 1.35, -3.45), Vector3(0, 1.18, 0.6), 38)
			_screens.title.animate(_phase_time)
		Phase.SHOP:
			# Turning on the spot, high in the picture, above the shelves.
			_stage.player.ride(_phase_time * 1.5)
			_stage.player.rotation.y = 0.6 + _phase_time * 0.6
			_stage.player.position = Vector3(0, 0, -0.55).rotated(Vector3.UP, _stage.player.rotation.y)
			_stage.chasers.visible = false
			_stage.aim(_camera, Vector3(0.6, 1.7, -6.9), Vector3(0, -0.92, 0), 38)
		Phase.INTRO:
			_stage.chasers.visible = true
			Intro.show(_stage, _camera, _caption, _phase_time)
		Phase.RUNNING, Phase.PAUSED:
			_draw_run(delta)
		Phase.ENDING:
			Ending.show(_stage, _camera, _caption, _phase_time, run.finish_reason, _line)
		Phase.ENDED:
			Ending.show(_stage, _camera, _caption, Ending.LENGTH + _phase_time, run.finish_reason, _line)
			_caption.visible = false
			_screens.end.animate(_phase_time)
	# The losing scene is cut to a clear bit of road. The road comes last
	# because it depends on where the camera faces.
	var on_set := phase == Phase.ENDED or (phase == Phase.ENDING and _phase_time >= Ending.SURROUNDED)
	_road.show_items([] if on_set else run.obstacles, [] if on_set else run.pickups, distance,
			run.speed.current_speed(0), delta)
	_weather_view.show_weather(weather, _environment)
	var start := _road.joint_before(distance) - 3 * RoadView.SLAB_LENGTH
	_weather_view.lay_shadows(start, _road.joint_heights(start, 8))
	_weather_view.sync(_camera, _stage, _stage.player.global_position)


func _draw_run(delta: float) -> void:
	_stage.chasers.visible = true
	_stage.player.sync(run, delta)
	_stage.chasers.sync(run, delta)
	_fov = move_toward(_fov, GameCamera.fov_for(run.speed.current_speed(run.slope_at(run.speed.distance)) / run.powers.boost(), run.powers.boost()), GameCamera.FOV_CHANGE * delta)
	_camera.fov = _fov
	_camera.position = _stage.position + GameCamera.OFFSET
	_camera.position.x = run.motor.x * GameCamera.FOLLOW
	var flown := run.flight.height() / Flight.HEIGHT
	_camera.position.y += run.flight.height()
	_camera.look_at(_camera.position + GameCamera.DIRECTION.slerp(GameCamera.SKY_DIRECTION, flown))
	_hud.sync(run, delta)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_pause()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_go_back()


func _pause() -> void:
	if phase == Phase.RUNNING:
		go_to(Phase.PAUSED)


func _go_back() -> void:
	match phase:
		Phase.TITLE:
			quit.call()
		Phase.RUNNING:
			_pause()
		Phase.ENDING:
			go_to(Phase.ENDED)
		_:
			go_to(Phase.TITLE)


## Buys, uses or only shows what was touched in the shop.
func _on_shop(action: String, thing: String) -> void:
	var news := ""
	var shown := save.bike
	if Shop.BIKES.has(thing):
		shown = thing
	if action == "take":
		if Shop.buy(save, thing):
			_audio.play("beli")
			news = "Terbeli!"
		elif not Shop.ride(save, thing) and Shop.price(save, thing) > save.coins:
			news = "Koin kurang %s" % Chip.dotted(Shop.price(save, thing) - save.coins)
		save.save_data()
	if shown != _stage.player.bike.kind:
		# Another bike is first seen from its side.
		_phase_time = 0.0
	_stage.player.set_bike(shown)
	_screens.shop.news.text = news
	_screens.shop.sync(save, thing)


func _on_button(action: String) -> void:
	match action:
		"sound":
			save.sound_on = not save.sound_on
			save.save_data()
			_audio.set_enabled(save.sound_on)
			_screens.show_sound(save.sound_on)
		"shop":
			if phase == Phase.TITLE or _phase_time >= RESTART_DELAY:
				go_to(Phase.SHOP)
		"play":
			_continue()
		"resume":
			go_to(Phase.RUNNING)
		"title":
			go_to(Phase.TITLE)
		"again":
			# The short wait stops the tap that skipped the scene.
			if _phase_time >= RESTART_DELAY:
				go_to(Phase.INTRO, Intro.AGAIN_FROM)


## Buttons come first, so this only gets what they leave.
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.index == 0:
		if event.pressed:
			_gestures.press(event.position)
		else:
			_act(_gestures.release(event.position))
	elif event is InputEventScreenDrag and event.index == 0:
		_act(_gestures.drag(event.position))
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_go_back()
			return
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
			return GestureReader.Gesture.TAP
	return GestureReader.Gesture.NONE


func _act(gesture: GestureReader.Gesture) -> void:
	if phase == Phase.RUNNING:
		_steer(gesture)
	elif gesture == GestureReader.Gesture.TAP:
		_continue()


func _continue() -> void:
	match phase:
		Phase.TITLE:
			go_to(Phase.INTRO)
		Phase.INTRO:
			go_to(Phase.RUNNING)
		Phase.ENDING:
			# The short wait stops a last-second tap from skipping the scene.
			if _phase_time >= RESTART_DELAY:
				go_to(Phase.ENDED)


func _steer(gesture: GestureReader.Gesture) -> void:
	if _resume_in > 0.0:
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
