class_name ChaserView
extends Node3D
## The neighbours running behind the bike.

## Drawn closer than they are, so they come into view after a stumble
## and stay behind the camera at the normal gap.
const DRAWN_GAP := 0.4

const SPREAD := [Vector2(-1.5, 0.3), Vector2(-0.6, 1.0), Vector2(0.7, 0.8), Vector2(1.6, 0.0)]

var _people: Array[Node3D] = []


func _ready() -> void:
	for i in SPREAD.size():
		var person := Node3D.new()
		add_child(person)
		GreyBox.capsule(person, 0.28, 1.2, Color("8a5fbf").lightened(i * 0.12), Vector3(0, 0.75, 0))
		GreyBox.capsule(person, 0.18, 0.38, Color("c98d62"), Vector3(0, 1.5, 0))
		GreyBox.box(person, Vector3(0.08, 1.1, 0.08), Color("d9b26a"), Vector3(0.35, 1.5, 0))
		_people.append(person)


## Gap is the distance in meters between the bike and the front runner.
func sync(gap: float) -> void:
	var time := Time.get_ticks_msec() / 1000.0
	for i in _people.size():
		var hop := absf(sin(time * 9.0 + i * 1.3)) * 0.2
		_people[i].position = Vector3(SPREAD[i].x, hop, 1.4 + gap * DRAWN_GAP + SPREAD[i].y)
