class_name Person
extends Node3D
## A jointed cartoon person, standing at the origin and facing -Z.
## Index 0 is the left side and 1 the right side.
##
## The meshes come from tools/karakter/pahat.js, which cuts them at the
## same joint positions as the constants below.

const HIP_HEIGHT := 0.64
const THIGH := 0.3
const SHIN := 0.34
const UPPER_ARM := 0.23
const FOREARM := 0.265
const SHOULDER := Vector2(0.205, 0.475)
const NECK := 0.56
const SIDES: Array[float] = [-1.0, 1.0]
const MATERIAL := preload("res://assets/characters/character.tres")

var shadow: Node3D
var hips: Node3D
var torso: Node3D
var head: Node3D
var skirt: Node3D
var arms: Array[Node3D] = []
var forearms: Array[Node3D] = []
var hands: Array[Node3D] = []
var legs: Array[Node3D] = []
var shins: Array[Node3D] = []
var feet: Array[Node3D] = []

## What is in the right hand, if anything.
var prop: Node3D

var _material: ShaderMaterial = MATERIAL
var _calm: MeshInstance3D
var _shout: MeshInstance3D
var _sad: MeshInstance3D
var _sulking := false
var _fists: Array[Dictionary] = []
var _arm_spread := 0.15
var _stride := 1.0
var _hair: MeshInstance3D
var _scalp: MeshInstance3D


## Look keys: model, and optionally size, width, prop, skirt, tint.
## Width moves the shoulders out for broader people.
func _init(look: Dictionary) -> void:
	var width: float = look.get("width", 1.0)
	scale = Vector3.ONE * look.get("size", 1.0)
	_arm_spread = 0.15 * width * width
	_stride = 0.42 if look.get("skirt", false) else 1.0
	if look.has("tint"):
		_material = MATERIAL.duplicate()
		_material.set_shader_parameter("tint", look.tint)
	shadow = MeshKit.contact_shadow(Vector3.ZERO, Vector2(0.5, 0.5))
	add_child(shadow)
	hips = _joint(self, Vector3(0, HIP_HEIGHT, 0))
	skirt = _joint(hips, Vector3.ZERO)
	torso = _joint(hips, Vector3.ZERO)
	head = _joint(torso, Vector3(0, NECK, 0))
	for side in 2:
		arms.append(_joint(torso, Vector3(SIDES[side] * SHOULDER.x * width, SHOULDER.y, 0)))
		forearms.append(_joint(arms[side], Vector3(0, -UPPER_ARM, 0)))
		hands.append(_joint(forearms[side], Vector3(0, -FOREARM, 0)))
		legs.append(_joint(hips, Vector3(SIDES[side] * 0.1, 0, 0)))
		shins.append(_joint(legs[side], Vector3(0, -THIGH, 0)))
		feet.append(_joint(shins[side], Vector3(0, -SHIN, 0)))
	_dress(look.model)
	if look.has("prop"):
		_build_prop(look.prop)
	MeshKit.cast_shadows(self)
	_reset()


func stand(time: float) -> void:
	_reset()
	torso.scale.y = 1.0 + sin(time * 3.0) * 0.012
	for i in 2:
		arms[i].rotation.z = SIDES[i] * _arm_spread
		forearms[i].rotation.x = 0.2


func run(time: float, angry := false) -> void:
	_reset()
	var swing := sin(time * 11.0)
	position.y = absf(cos(time * 11.0)) * 0.09
	shadow.position.y = -position.y / scale.y
	torso.rotation.x = -0.2
	head.rotation.x = 0.15
	for i in 2:
		var phase := swing * SIDES[i]
		legs[i].rotation.x = 0.15 + phase * 0.85 * _stride
		shins[i].rotation.x = (-0.5 - maxf(-phase, 0.0) * 0.9 * _stride) * _stride
		arms[i].rotation = Vector3(-phase * 0.8, 0, SIDES[i] * _arm_spread)
		forearms[i].rotation.x = 1.2
	skirt.rotation.x = swing * 0.1
	if angry:
		_raise_right_arm(time)
		talk(time)


## Bends a running person down low. Amount goes from 0 to 1. Call after run().
func crouch(amount: float) -> void:
	hips.position.y = HIP_HEIGHT - 0.13 * amount
	skirt.rotation.x += 0.45 * amount
	torso.rotation.x = lerpf(torso.rotation.x, -1.2, amount)
	head.rotation.x = lerpf(head.rotation.x, 0.85, amount)
	for i in 2:
		legs[i].rotation.x += 0.6 * amount
		shins[i].rotation.x -= 1.0 * amount
		arms[i].rotation = arms[i].rotation.lerp(Vector3(0.7, 0, SIDES[i] * 0.3), amount)
		forearms[i].rotation.x = lerpf(forearms[i].rotation.x, 0.6, amount)


## Lifts a running person off the ground. Call after run().
func leap(height: float) -> void:
	position.y += height
	shadow.position.y = -position.y / scale.y
	var stretch := clampf(height * 2.0, 0.0, 1.0)
	for i in 2:
		legs[i].rotation.x = lerpf(legs[i].rotation.x, [1.0, -0.4][i] * _stride, stretch)
		shins[i].rotation.x = lerpf(shins[i].rotation.x, -0.9 * _stride, stretch)


## Holds on to something overhead, with the legs dangling. Amount goes from
## 0 to 1, starting from the pose the person is in.
func hang(time: float, amount: float) -> void:
	torso.rotation.x = lerpf(torso.rotation.x, -0.08, amount)
	head.rotation.x = lerpf(head.rotation.x, 0.12, amount)
	for i in 2:
		var kick := sin(time * 5.0 + i * PI)
		arms[i].rotation = arms[i].rotation.lerp(Vector3(2.95, 0, SIDES[i] * -0.18), amount)
		forearms[i].rotation = forearms[i].rotation.lerp(Vector3(0.12, 0, 0), amount)
		legs[i].rotation = legs[i].rotation.lerp(Vector3(-0.1 + kick * 0.4, 0, SIDES[i] * 0.08), amount)
		shins[i].rotation = shins[i].rotation.lerp(Vector3(-0.55 + kick * 0.25, 0, 0), amount)
	gasp()


## Standing still, shaking whatever is in the right hand.
func scold(time: float) -> void:
	stand(time)
	_raise_right_arm(time)
	talk(time)


## Throws what is in the right hand, or empties a bucket held in both. Since
## is in seconds after letting go, and negative before.
func toss(since: float, both_hands := false) -> void:
	stand(since)
	var back := smoothstep(-0.5, -0.1, since)
	var forth := smoothstep(-0.03, 0.14, since) * (1.0 - smoothstep(0.7, 1.0, since))
	torso.rotation.x = lerpf(0.2 * back, -0.45, forth)
	if both_hands:
		for i in 2:
			arms[i].rotation = Vector3(lerpf(lerpf(0.6 + 0.1 * sin(since * 14.0), -0.3, back), 1.9, forth), 0, SIDES[i] * -0.12)
			forearms[i].rotation.x = lerpf(0.5, 0.1, forth)
	else:
		arms[1].rotation = Vector3(lerpf(lerpf(2.5 + sin(since * 14.0) * 0.35, 3.6, back), 0.9, forth), 0, 0.25)
		forearms[1].rotation.x = lerpf(0.4 + 0.5 * back, 0.1, forth)
	talk(since)


## Points straight ahead.
func point() -> void:
	arms[1].rotation = Vector3(1.5, 0, 0)
	forearms[1].rotation.x = 0.05


func talk(time: float) -> void:
	_open_mouth(sin(time * 15.0) > -0.2)


func gasp() -> void:
	_open_mouth(true)


## Only Bejo has a sad face. Call after stand().
func sulk() -> void:
	_sulking = _sad != null
	_open_mouth(false)


## Pose is "fist", "open" or, for Pak RT, "point".
func hold_hand(side: int, pose: String) -> void:
	for name: String in _fists[side]:
		_fists[side][name].visible = name == pose


## Puts the sole of one foot at a spot in this person's own space.
func reach_foot(side: int, target: Vector3) -> void:
	var local := hips.transform.affine_inverse() * target - legs[side].position
	var angles := _bend(local, THIGH, SHIN)
	legs[side].rotation = Vector3(angles.x + angles.y, 0, 0)
	shins[side].rotation = Vector3(-angles.z, 0, 0)


## Puts one hand at a spot in this person's own space.
func reach_hand(side: int, target: Vector3) -> void:
	var to_torso := (hips.transform * torso.transform).affine_inverse()
	var angles := _bend(to_torso * target - arms[side].position, UPPER_ARM, FOREARM)
	arms[side].rotation = Vector3(angles.x - angles.y, 0, 0)
	forearms[side].rotation = Vector3(angles.z, 0, 0)


## Two-bone reach in the front-back plane. Returns the direction to the
## target, how far the first bone turns off it, and the joint's bend.
func _bend(target: Vector3, first: float, second: float) -> Vector3:
	var distance := clampf(Vector2(target.y, target.z).length(), 0.05, first + second - 0.001)
	var direction := atan2(-target.z, -target.y)
	var spread := acos(clampf((first * first + distance * distance - second * second) / (2.0 * first * distance), -1.0, 1.0))
	var inside := acos(clampf((first * first + second * second - distance * distance) / (2.0 * first * second), -1.0, 1.0))
	return Vector3(direction, spread, PI - inside)


## Presses the hair flat so that it fits under a helmet.
func flatten_hair(flat: bool) -> void:
	_hair.visible = not flat
	_scalp.visible = flat


func _raise_right_arm(time: float) -> void:
	arms[1].rotation = Vector3(2.5 + sin(time * 14.0) * 0.35, 0, 0.35)
	forearms[1].rotation.x = 0.4


func _open_mouth(open: bool) -> void:
	_calm.visible = not open and not _sulking
	if _sad != null:
		_sad.visible = not open and _sulking
	_shout.visible = open


func _reset() -> void:
	position.y = 0.0
	shadow.position.y = 0.0
	hips.transform = Transform3D(Basis(), Vector3(0, HIP_HEIGHT, 0))
	torso.transform = Transform3D()
	head.rotation = Vector3.ZERO
	skirt.rotation = Vector3.ZERO
	for joint: Node3D in arms + forearms + legs + shins:
		joint.rotation = Vector3.ZERO
	_sulking = false
	_open_mouth(false)
	for side in 2:
		hold_hand(side, "fist")


func _joint(parent: Node3D, at: Vector3) -> Node3D:
	var node := Node3D.new()
	node.position = at
	parent.add_child(node)
	return node


## Hangs each mesh of the model on its joint.
func _dress(model: String) -> void:
	var source: Node = load("res://assets/characters/%s.glb" % model).instantiate()
	var meshes := {}
	for node: MeshInstance3D in source.find_children("*", "MeshInstance3D", true, false):
		meshes[str(node.name)] = node.mesh
	source.free()
	_wear(torso, meshes.torso)
	_wear(skirt, meshes.skirt)
	_hair = _wear(head, meshes.head_top)
	if meshes.has("scalp"):
		_scalp = _wear(head, meshes.scalp)
		_scalp.visible = false
	_calm = _wear(head, meshes.head_calm)
	_shout = _wear(head, meshes.head_shout)
	if meshes.has("head_sad"):
		_sad = _wear(head, meshes.head_sad)
	for side in 2:
		var tag: String = ["l", "r"][side]
		_wear(arms[side], meshes["arm_" + tag])
		_wear(legs[side], meshes["leg_" + tag])
		_wear(shins[side], meshes["shin_" + tag])
		var poses := {}
		for pose in ["fist", "open", "point"]:
			var key := "forearm_%s_%s" % [pose, tag]
			if meshes.has(key):
				poses[pose] = _wear(forearms[side], meshes[key])
		_fists.append(poses)


func _wear(joint: Node3D, mesh: Mesh) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = _material
	joint.add_child(node)
	return node


func _build_prop(kind: String) -> void:
	var kit := MeshKit.new()
	match kind:
		"sapu":
			kit.tube(Vector3(0, 0, 0.35), Vector3(0, 0, -0.75), 0.02, 0.02, Color("b9854a"))
			kit.tube(Vector3(0, 0, -0.72), Vector3(0, 0, -0.84), 0.05, 0.09, Color("c0392b"), 0.6)
			kit.tube(Vector3(0, 0, -0.84), Vector3(0, 0, -1.12), 0.09, 0.17, Color("e3bd6a"), 0.5)
		"sandal":
			kit.ball(Vector3(0, -0.16, 0), Vector3(0.08, 0.2, 0.024), Color("2f7fd8"))
			kit.box(Vector3(0, -0.2, -0.026), Vector3(0.12, 0.035, 0.02), Color.WHITE)
		"panci":
			kit.tube(Vector3(0, 0, 0.02), Vector3(0, 0, -0.24), 0.018, 0.018, Color("2b2b30"))
			kit.tube(Vector3(0, -0.08, -0.4), Vector3(0, 0.09, -0.4), 0.17, 0.18, Color("c9ced6"))
			kit.tube(Vector3(0, 0.085, -0.4), Vector3(0, 0.1, -0.4), 0.15, 0.15, Color("6d737d"))
		"ember":
			kit.tube(Vector3(-0.2, -0.42, 0), Vector3(-0.2, -0.08, 0), 0.15, 0.21, Color("2f7fd8"))
			kit.tube(Vector3(-0.2, -0.1, 0), Vector3(-0.2, -0.06, 0), 0.225, 0.225, Color("f6f3ea"))
			kit.tube(Vector3(-0.2, -0.07, 0), Vector3(-0.2, -0.05, 0), 0.19, 0.19, Color("9fd4ea"))
	prop = kit.build()
	hands[1].add_child(prop)
