class_name Bike
extends Node3D
## A bicycle for Bejo: his old one or one from the shop. The front wheel
## touches the ground at the origin.

const WHEEL_RADIUS := 0.36
const FRONT := Vector3(0, WHEEL_RADIUS, 0)
const REAR := Vector3(0, WHEEL_RADIUS, 1.15)
const CRANK := Vector3(0, 0.34, 0.7)
const SEAT := Vector3(0, 0.74, 0.88)
const GRIP := Vector3(0.24, 0.97, 0.32)
const CRANK_LENGTH := 0.12
## From the joint of a brake lever to its tip, on the right side.
const LEVER := Vector3(0.12, -0.03, -0.06)
const METAL := Color("c9ced6")
const RUBBER := Color("1d1e22")
const LOOKS := {
	"lama": {"paint": Color("e5322d"), "tyre": 0.055, "rim": METAL, "tube": 1.0},
	"mini": {"paint": Color("f07fa8"), "tyre": 0.055, "rim": Color("fff6e4"), "tube": 1.0},
	"bmx": {"paint": Color("9be02c"), "tyre": 0.075, "rim": Color("9be02c"), "tube": 1.25},
	"gunung": {"paint": Color("2f7fe0"), "tyre": 0.1, "rim": Color("ff8a1c"), "tube": 1.5},
}

var kind: String

var _wheels: Array[Node3D] = []
var _cranks: Node3D
var _bag: Node3D
## The right brake lever, on a joint of its own so that it can hang loose.
var _lever: Node3D


## All bikes share the saddle, the grips and the pedals, so Bejo fits on
## every one of them.
func _init(which := "lama") -> void:
	kind = which
	var look: Dictionary = LOOKS[kind]
	for center: Vector3 in [FRONT, REAR]:
		var wheel := Node3D.new()
		wheel.position = center
		add_child(wheel)
		wheel.add_child(_wheel(look).build())
		_wheels.append(wheel)
	var frame := MeshKit.new()
	_frame(frame, look)
	match kind:
		"lama":
			_mudguard(frame, Color("3a3d45"))
		"mini":
			_mudguard(frame, Color("fff6e4"))
			_basket(frame, Vector3(0, 0.86, -0.08), Vector3(0.36, 0.24, 0.26))
			for side: float in [-1.0, 1.0]:
				_basket(frame, Vector3(side * 0.2, 0.6, 1.2), Vector3(0.15, 0.22, 0.34))
		"bmx":
			_bmx_parts(frame, look)
		"gunung":
			_mountain_parts(frame, look)
	add_child(frame.build())

	_cranks = Node3D.new()
	_cranks.position = CRANK
	add_child(_cranks)
	var pedals := MeshKit.new()
	pedals.ring(Vector3(0.04, 0, 0), 0.085, 0.02, METAL)
	for side in [-1.0, 1.0]:
		var end := Vector3(side * 0.07, CRANK_LENGTH * side, 0)
		pedals.tube(Vector3(side * 0.05, 0, 0), end, 0.012, 0.012, METAL)
		pedals.box(end + Vector3(side * 0.04, 0, 0), Vector3(0.09, 0.025, 0.08), Color("1d1e22"))
	_cranks.add_child(pedals.build())

	_lever = Node3D.new()
	_lever.position = GRIP + Vector3(-0.06, -0.01, -0.02)
	add_child(_lever)
	_lever.add_child(MeshKit.new().tube(Vector3.ZERO, LEVER, 0.014, 0.018, METAL).build())

	# A plastic bag of fritters swinging from the handlebar.
	_bag = Node3D.new()
	_bag.position = Vector3(-0.15, GRIP.y - 0.02, 0.28)
	add_child(_bag)
	var bag := MeshKit.new()
	bag.tube(Vector3.ZERO, Vector3(0, -0.12, 0), 0.01, 0.05, Color("f4f4f0"))
	bag.ball(Vector3(0, -0.22, 0), Vector3(0.1, 0.12, 0.09), Color("f4f4f0"))
	bag.ball(Vector3(0, -0.17, -0.03), Vector3(0.075, 0.06, 0.07), Color("e0a13a"))
	_bag.add_child(bag.build())


## Turns the moving parts for the distance travelled.
func roll(distance: float) -> void:
	for wheel in _wheels:
		wheel.rotation.x = -fposmod(distance / WHEEL_RADIUS, TAU)
	_cranks.rotation.x = -fposmod(distance * 0.9, TAU)
	_bag.rotation = Vector3(sin(distance * 0.8) * 0.2, 0, sin(distance * 0.55) * 0.25)


## 0 is a working brake lever, 1 one that hangs down.
func droop(amount: float) -> void:
	_lever.rotation = Vector3(0, 0, -1.25 * amount)


func pedal(side: int) -> Vector3:
	var sign := -1.0 if side == 0 else 1.0
	var arm := Vector3(0, CRANK_LENGTH * sign, 0).rotated(Vector3.RIGHT, _cranks.rotation.x)
	return CRANK + arm + Vector3(sign * 0.1, 0.02, 0)


static func _wheel(look: Dictionary) -> MeshKit:
	var kit := MeshKit.new()
	kit.ring(Vector3.ZERO, WHEEL_RADIUS, look.tyre, RUBBER)
	kit.ring(Vector3.ZERO, WHEEL_RADIUS - 0.045, 0.02 + look.tyre * 0.2, look.rim)
	for i in 4:
		var spoke := Vector3(0, WHEEL_RADIUS - 0.05, 0).rotated(Vector3.RIGHT, PI * i / 4.0)
		kit.tube(-spoke, spoke, 0.006, 0.006, METAL)
	if look.tyre > 0.09:
		# Knobs for the mud.
		for i in 18:
			var out := Vector3(0, WHEEL_RADIUS + 0.012, 0).rotated(Vector3.RIGHT, TAU * i / 18.0)
			kit.box(out, Vector3(0.1, 0.03, 0.04), RUBBER, Vector3(TAU * i / 18.0, 0, 0))
	return kit


static func _frame(kit: MeshKit, look: Dictionary) -> void:
	var paint: Color = look.paint
	var wide: float = look.tube
	var neck := Vector3(0, 0.8, 0.19)
	kit.tube(FRONT, Vector3(0, GRIP.y - 0.03, 0.27), 0.026 * wide, 0.026 * wide, paint)
	kit.tube(neck, CRANK, 0.028 * wide, 0.028 * wide, paint)
	kit.tube(Vector3(0, 0.72, 0.17), Vector3(0, 0.56, 0.79), 0.022 * wide, 0.022 * wide, paint)
	kit.tube(CRANK, SEAT - Vector3(0, 0.06, 0), 0.026, 0.026, paint)
	kit.tube(CRANK, REAR, 0.02 * wide, 0.02 * wide, paint)
	kit.tube(Vector3(0, 0.6, 0.8), REAR, 0.018 * wide, 0.018 * wide, paint)
	kit.ball(SEAT, Vector3(0.1, 0.045, 0.16), Color("2a2522"))
	kit.tube(Vector3(-GRIP.x, GRIP.y, GRIP.z), GRIP, 0.018, 0.018, METAL)
	for side: float in [-1.0, 1.0]:
		var grip := Vector3(side * GRIP.x, GRIP.y, GRIP.z)
		kit.tube(grip - Vector3(side * 0.05, 0, 0), grip + Vector3(side * 0.05, 0, 0), 0.026, 0.026, RUBBER)
	kit.tube(Vector3(-GRIP.x + 0.06, GRIP.y - 0.01, GRIP.z - 0.02), Vector3(-GRIP.x - 0.04, GRIP.y - 0.04, GRIP.z - 0.07), 0.01, 0.01, METAL)
	kit.lit(1.0).ball(Vector3(0, 0.7, 1.4), Vector3(0.04, 0.04, 0.03), Color("ff2416"))
	kit.halo(Vector3(0, 0.7, 1.44), 0.35, Color("a01408"))


## Mudguard, luggage rack and plate: the parts seen while playing.
static func _mudguard(kit: MeshKit, color: Color) -> void:
	kit.box(Vector3(0, 0.76, 1.15), Vector3(0.2, 0.025, 0.42), color)
	kit.tube(Vector3(0, 0.75, 1.3), REAR, 0.012, 0.012, color)
	kit.box(Vector3(0, 0.6, 1.44), Vector3(0.1, 0.16, 0.03), Color("f7f3e8"))


## Woven bands, with a rim on top.
static func _basket(kit: MeshKit, center: Vector3, size: Vector3) -> void:
	var cane := Color("d0a050")
	for i in 3:
		var y := center.y + size.y * (i - 1) / 3.0
		kit.box(Vector3(center.x, y, center.z), Vector3(size.x, size.y / 3.4, size.z) * (1.0 + 0.06 * i), cane.darkened(0.28 * (i % 2)))
	kit.box(center + Vector3(0, size.y / 2.0, 0), Vector3(size.x * 1.2, 0.03, size.z * 1.2), Color("a8743a"))


static func _bmx_parts(kit: MeshKit, look: Dictionary) -> void:
	# High bars with a pad, a number plate, pegs and a short tail.
	for side: float in [-1.0, 1.0]:
		kit.tube(Vector3(side * 0.06, 0.84, 0.25), Vector3(side * 0.15, GRIP.y, GRIP.z), 0.016, 0.016, METAL)
		kit.tube(REAR + Vector3(side * 0.05, 0, 0), REAR + Vector3(side * 0.2, 0, 0), 0.035, 0.035, METAL)
	kit.tube(Vector3(-0.1, 0.92, 0.27), Vector3(0.1, 0.92, 0.27), 0.035, 0.035, RUBBER)
	kit.box(Vector3(0, 0.9, 0.17), Vector3(0.24, 0.22, 0.02), Color("fff6e4"))
	kit.text(Vector3(0, 0.9, 0.155), "05", 0.16, Color("20242c"), Vector3(0, PI, 0))
	kit.tube(Vector3(0, 0.68, 0.95), Vector3(0, 0.72, 1.38), 0.02, 0.02, look.paint)
	kit.box(Vector3(0, 0.73, 1.38), Vector3(0.2, 0.12, 0.02), RUBBER)


static func _mountain_parts(kit: MeshKit, look: Dictionary) -> void:
	# Fork with springs, a bottle, and a high splash guard.
	for side: float in [-1.0, 1.0]:
		kit.tube(FRONT + Vector3(side * 0.09, 0, 0), Vector3(side * 0.09, 0.76, 0.2), 0.024, 0.024, look.rim)
		kit.tube(REAR + Vector3(side * 0.09, 0, 0), Vector3(side * 0.06, 0.62, 0.82), 0.02, 0.02, look.paint)
	kit.box(Vector3(0, 0.77, 0.2), Vector3(0.24, 0.05, 0.08), look.rim)
	kit.tube(Vector3(0, 0.5, 0.55), Vector3(0, 0.66, 0.4), 0.045, 0.045, Color("fff6e4"))
	for i in 5:
		kit.ring(Vector3(0, 0.62, 0.84 + i * 0.025), 0.05, 0.014, look.rim)
	kit.box(Vector3(0, 0.84, 1.22), Vector3(0.17, 0.025, 0.55), look.rim, Vector3(0.14, 0, 0))
	kit.tube(Vector3(0, 0.66, 0.9), Vector3(0, 0.82, 1.1), 0.018, 0.018, RUBBER)
