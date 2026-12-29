class_name ChaserView
extends Node3D
## The angry neighbours running behind the bike.

## Drawn closer than they are, so they come into view after a stumble
## and stay behind the camera at the normal gap.
const DRAWN_GAP := 0.4
const SPREAD := [Vector2(-1.5, 0.3), Vector2(-0.6, 1.0), Vector2(0.7, 0.8), Vector2(1.6, 0.0)]

var people: Array[Person] = []

var _time := 0.0


func _ready() -> void:
	for i in Cast.WARGA.size():
		var person := Cast.warga(i)
		add_child(person)
		people.append(person)


## Where one neighbour runs for a gap in meters.
static func spot(index: int, gap: float) -> Vector3:
	return Vector3(SPREAD[index].x, 0, 1.4 + gap * DRAWN_GAP + SPREAD[index].y)


func sync(gap: float, delta: float) -> void:
	_time += delta
	for i in people.size():
		people[i].position = spot(i, gap)
		people[i].rotation.y = 0.0
		people[i].run(_time + i * 0.17, true)
