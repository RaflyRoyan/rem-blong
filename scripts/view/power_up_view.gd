class_name PowerUpView
extends Node
## Everything seen on Bejo while an item works, and the sparks of a coin.

const SPARKLES := 5
const FALL_TIME := 0.9
const HELMET_SPOT := Vector3(0, 1.77 - Person.HIP_HEIGHT - Person.NECK, 0.03)
const HELMET_SIZE := Vector3(0.9, 0.78, 0.88)
## Tipped back a little to keep the eyes free.
const HELMET_TILT := 0.16

var _player: PlayerView
var _helmet: Node3D
var _lost_helmet: Node3D
var _magnet: Node3D
var _trail: CPUParticles3D
var _sparkles: Array[CPUParticles3D] = []
var _next_sparkle := 0
var _falling := 0.0
var _time := 0.0


func _init(player: PlayerView, on_bike: Node3D) -> void:
	_player = player
	_helmet = _model("helm", player.bejo.head)
	_helmet.position = HELMET_SPOT
	_helmet.scale = HELMET_SIZE
	_helmet.rotation.x = HELMET_TILT
	_lost_helmet = _model("helm", player)
	_lost_helmet.scale = HELMET_SIZE
	_magnet = _model("magnet", on_bike)
	_trail = _particles(Color("8fd14a"), 26, 0.5)
	_trail.one_shot = false
	_trail.explosiveness = 0.0
	_trail.position = Vector3(0, 0.5, 1.3)
	_trail.direction = Vector3(0, 0.15, 1)
	_trail.spread = 14.0
	_trail.initial_velocity_min = 4.0
	_trail.initial_velocity_max = 7.0
	_trail.gravity = Vector3.ZERO
	for i in SPARKLES:
		_sparkles.append(_particles(Color("ffd84a"), 10, 0.45))
	reset()


func reset() -> void:
	_falling = 0.0
	_wear_helmet(false)
	_lost_helmet.visible = false
	_magnet.visible = false
	_trail.emitting = false
	_trail.visible = false
	for sparkle in _sparkles:
		sparkle.visible = false
	_player.show_body(true)


## Gold sparks around the rider.
func sparkle() -> void:
	var sparks := _sparkles[_next_sparkle]
	_next_sparkle = (_next_sparkle + 1) % SPARKLES
	sparks.global_position = _player.heart()
	sparks.visible = true
	sparks.restart()


func drop_helmet() -> void:
	_falling = FALL_TIME


func sync(powers: PowerUps, delta: float) -> void:
	_time += delta
	_wear_helmet(powers.is_active("helm"))
	_magnet.visible = powers.is_active("magnet")
	# Beside him under the kite, where his arms are in the way.
	var aside := 0.75 if powers.paused else 0.0
	_magnet.position = _player.bejo.position - PlayerView.RIDER_SEAT + Vector3(aside, 2.15 - aside + sin(_time * 6.0) * 0.05, 0.1)
	_magnet.rotation.y = _time * 3.0
	_trail.visible = powers.is_active("jamu") and not powers.paused
	_trail.emitting = _trail.visible
	# Blinking means that the protection is about to end.
	_player.show_body(not powers.is_safety_ending() or fmod(_time, 0.16) < 0.09)
	_falling = maxf(_falling - delta, 0.0)
	_lost_helmet.visible = _falling > 0.0
	var time := FALL_TIME - _falling
	_lost_helmet.position = Vector3(time * 2.2, 1.6 + time * 4.0 - time * time * 6.0, time * 3.0)
	_lost_helmet.rotation = Vector3(time * 9.0, 0, time * -7.0)


func _wear_helmet(on: bool) -> void:
	_helmet.visible = on
	_player.bejo.flatten_hair(on)


func _model(kind: String, parent: Node3D) -> Node3D:
	var node := ObstacleModels.worn(kind)
	parent.add_child(node)
	return node


func _particles(color: Color, count: int, seconds: float) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	var spark := MeshKit.new().box(Vector3.ZERO, Vector3(0.09, 0.09, 0.03), color, Vector3(0, 0, 0.78)).build()
	particles.mesh = spark.mesh
	particles.material_override = spark.material_override
	spark.free()
	particles.emitting = false
	particles.one_shot = true
	particles.local_coords = true
	particles.amount = count
	particles.lifetime = seconds
	particles.explosiveness = 1.0
	particles.direction = Vector3.UP
	particles.spread = 80.0
	particles.initial_velocity_min = 2.0
	particles.initial_velocity_max = 3.6
	particles.gravity = Vector3(0, -7, 0)
	var shrink := Curve.new()
	shrink.add_point(Vector2(0, 1))
	shrink.add_point(Vector2(1, 0))
	particles.scale_amount_curve = shrink
	_player.add_child(particles)
	return particles
