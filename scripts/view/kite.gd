class_name Kite
extends Node3D
## The kite that carries Bejo, with the string he holds on to.

const SIZE := 1.6
## The kite from his hands: up and a little ahead.
const REACH := Vector3(0, 2.7, -1.3)
## His hands above his hips.
const HANDS := 0.9

var _body: Node3D


func _init() -> void:
	var string := MeshKit.new().tube(Vector3.ZERO, REACH, 0.014, 0.014, Color("fff6e4"))
	add_child(string.box(Vector3.ZERO, Vector3(0.42, 0.05, 0.05), Color("b9854a")).build())
	_body = ObstacleModels.worn(Flight.KIND)
	_body.scale = Vector3.ONE * SIZE
	_body.position = REACH
	add_child(_body)
	MeshKit.cast_shadows(self)
	visible = false


## Hips is where Bejo's hips are. Swing leans the way he is moving.
func fly(time: float, flight: Flight, hips: Vector3, swing: float) -> void:
	position = hips + Vector3(0, HANDS, 0)
	rotation = Vector3(sin(time * 1.7) * 0.05, 0, sin(time * 2.3) * 0.07 + swing)
	scale = Vector3.ONE * smoothstep(0.0, 1.2, flight.height())
	_body.rotation = Vector3(-0.45, 0, sin(time * 3.1) * 0.12)
	# Flickering means that it is about to come down.
	var warned := flight.seconds_left() - Flight.LANDING_TIME
	visible = warned > Flight.WARNING or warned < 0.0 or fmod(time, 0.24) < 0.15
