class_name Scenery
## What stands beside the road. Side is -1 for left and 1 for right.

const WALLS := [Color("f2c9a0"), Color("a9d6c5"), Color("f0b3a8"), Color("c5d8ee"), Color("f3e2a4")]
const ROOFS := [Color("b5543a"), Color("a34a35"), Color("c26a42")]
const CLOTHES := [Color("e5575a"), Color("f6f3ea"), Color("4a90c8"), Color("f3b63f"), Color("7bb274")]
const WOOD := Color("8a5f3b")
const LEAF := Color("5f9e4a")


## One 5 m slab of village alley, centred on its middle.
static func gang(kit: MeshKit, side: float, index: int) -> void:
	kit.box(Vector3(side * 6.4, -0.12, 0), Vector3(6.4, 0.2, 5.1), Color("b59f7a"))
	kit.box(Vector3(side * 3.32, 0.02, 0), Vector3(0.24, 0.14, 5.1), Color("cfc9bb"))
	match index % 5:
		0, 3:
			_house(kit, side, index)
		1:
			_fence(kit, side)
		2:
			_warung(kit, side)
		4:
			_laundry(kit, side, index)
	if side < 0.0:
		for height in [5.3, 5.6]:
			kit.tube(Vector3(-3.6, height, -2.55), Vector3(-3.6, height, 2.55), 0.02, 0.02, Color("2f2f33"))
		if index % 4 == 1:
			kit.tube(Vector3(-3.6, 0, 0), Vector3(-3.6, 6.0, 0), 0.11, 0.08, Color("9b9a94"))
			kit.box(Vector3(-3.6, 5.45, 0), Vector3(1.1, 0.09, 0.09), Color("77756f"))


static func _house(kit: MeshKit, side: float, index: int) -> void:
	var wall: Color = WALLS[index % WALLS.size()]
	var face := side * 3.75
	kit.box(Vector3(side * 5.4, 1.4, 0), Vector3(3.3, 2.8, 4.5), wall)
	kit.box(Vector3(side * 5.38, 0.3, 0), Vector3(3.34, 0.6, 4.54), wall.darkened(0.25))
	kit.roof(Vector3(side * 5.4, 3.35, 0), Vector3(4.3, 1.2, 5.0), ROOFS[index % ROOFS.size()])
	kit.box(Vector3(face, 1.0, 1.1), Vector3(0.1, 2.0, 0.95), WOOD)
	kit.box(Vector3(face, 1.55, -0.9), Vector3(0.08, 1.1, 1.4), Color("f7f3e8"))
	kit.box(Vector3(face - side * 0.03, 1.55, -0.9), Vector3(0.08, 0.9, 1.2), Color("5c8296"))
	kit.box(Vector3(face - side * 0.05, 1.55, -0.9), Vector3(0.08, 0.9, 0.07), Color("f7f3e8"))
	_plant(kit, Vector3(side * 3.62, 0, -1.95))


static func _fence(kit: MeshKit, side: float) -> void:
	kit.box(Vector3(side * 3.75, 0.7, 0), Vector3(0.22, 1.4, 4.9), Color("b4654a"))
	for row in 4:
		kit.box(Vector3(side * 3.75, 0.25 + row * 0.33, 0), Vector3(0.235, 0.03, 4.9), Color("d5a58e"))
	kit.box(Vector3(side * 3.75, 1.44, 0), Vector3(0.32, 0.1, 5.0), Color("e0d7c4"))
	kit.tube(Vector3(side * 5.4, 0, 0.3), Vector3(side * 5.2, 2.6, 0.1), 0.17, 0.12, WOOD)
	kit.ball(Vector3(side * 5.2, 3.3, 0), Vector3(1.3, 1.1, 1.5), LEAF)
	kit.ball(Vector3(side * 4.7, 3.0, 0.9), Vector3(0.9, 0.75, 0.9), LEAF.lightened(0.12))
	for spot in [Vector3(4.2, 2.6, 0.3), Vector3(4.4, 2.7, -0.9), Vector3(4.1, 2.9, 1.2)]:
		kit.ball(Vector3(side * spot.x, spot.y, spot.z), Vector3(0.1, 0.14, 0.1), Color("f0a63a"))


static func _warung(kit: MeshKit, side: float) -> void:
	kit.box(Vector3(side * 5.6, 1.3, 0), Vector3(2.8, 2.6, 4.2), Color("6fb1a0"))
	kit.box(Vector3(side * 4.18, 1.55, 0), Vector3(0.06, 1.3, 3.4), Color("4b3a30"))
	kit.box(Vector3(side * 4.0, 0.5, 0), Vector3(0.55, 1.0, 3.8), Color("c98d4f"))
	for i in 8:
		var stripe := Color("e5463c") if i % 2 == 0 else Color("fbf6ea")
		kit.box(Vector3(side * 3.95, 2.45, -1.75 + i * 0.5), Vector3(1.3, 0.06, 0.5), stripe, Vector3(0, 0, side * -0.3))
	for i in 6:
		var color: Color = CLOTHES[i % CLOTHES.size()]
		var at := Vector3(side * 3.95, 1.0, -1.5 + i * 0.6)
		kit.tube(at, at + Vector3(0, 0.3, 0), 0.12, 0.12, color)
		kit.tube(at + Vector3(0, 0.3, 0), at + Vector3(0, 0.36, 0), 0.09, 0.09, Color("3a3a40"))
	for i in 5:
		kit.box(Vector3(side * 4.1, 1.95, -1.4 + i * 0.7), Vector3(0.04, 0.4, 0.28), CLOTHES[(i + 2) % 5])


static func _laundry(kit: MeshKit, side: float, index: int) -> void:
	kit.box(Vector3(side * 6.4, 1.3, 0), Vector3(1.8, 2.6, 4.6), WALLS[(index + 2) % WALLS.size()])
	kit.roof(Vector3(side * 6.4, 3.05, 0), Vector3(2.8, 0.9, 5.0), ROOFS[(index + 1) % ROOFS.size()])
	for z in [-2.0, 2.0]:
		kit.tube(Vector3(side * 4.2, 0, z), Vector3(side * 4.2, 2.0, z), 0.05, 0.05, WOOD)
	kit.tube(Vector3(side * 4.2, 1.92, -2), Vector3(side * 4.2, 1.92, 2), 0.015, 0.015, Color("f0f0f0"))
	for i in 5:
		var tall := 0.6 + (i % 3) * 0.14
		kit.box(Vector3(side * 4.2, 1.92 - tall / 2.0, -1.5 + i * 0.75), Vector3(0.05, tall, 0.55), CLOTHES[i])
	_plant(kit, Vector3(side * 3.7, 0, 0.4))
	_plant(kit, Vector3(side * 3.7, 0, -1.1))


static func _plant(kit: MeshKit, at: Vector3) -> void:
	kit.tube(at, at + Vector3(0, 0.3, 0), 0.13, 0.18, Color("c7683f"))
	kit.ball(at + Vector3(0, 0.55, 0), Vector3(0.24, 0.3, 0.24), LEAF)
