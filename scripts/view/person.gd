class_name Person
extends Node3D
## A jointed cartoon person, standing at the origin and facing -Z.
## Index 0 is the left side and 1 the right side.

const HIP_HEIGHT := 0.78
const THIGH := 0.36
const SHIN := 0.37
const UPPER_ARM := 0.27
const FOREARM := 0.27
const SIDES: Array[float] = [-1.0, 1.0]

var shadow: Node3D
var hips: Node3D
var torso: Node3D
var head: Node3D
var mouth: Node3D
var skirt: Node3D
var arms: Array[Node3D] = []
var forearms: Array[Node3D] = []
var hands: Array[Node3D] = []
var legs: Array[Node3D] = []
var shins: Array[Node3D] = []
var feet: Array[Node3D] = []


## Look keys: skin, shirt, trim, pants, feet, top, bottom, hair, hair_color,
## and optionally belly, mustache, glasses, prop. A positive brow looks
## worried and a negative one angry.
func _init(look: Dictionary) -> void:
	shadow = MeshKit.new().tube(Vector3(0, 0.015, 0), Vector3(0, 0.022, 0), 0.3, 0.3, Color("4c4e55")).build()
	add_child(shadow)
	hips = _joint(self, Vector3(0, HIP_HEIGHT, 0))
	torso = _joint(hips, Vector3.ZERO)
	head = _joint(torso, Vector3(0, 0.5, 0))
	_build_torso(look)
	_build_head(look)
	for side in SIDES:
		_build_arm(look, side)
		_build_leg(look, side)
	if look.has("prop"):
		_build_prop(look.prop)


func stand(time: float) -> void:
	_reset()
	torso.scale.y = 1.0 + sin(time * 3.0) * 0.012
	for i in 2:
		arms[i].rotation.z = SIDES[i] * 0.15
		forearms[i].rotation.x = 0.2


func run(time: float, angry := false) -> void:
	_reset()
	var swing := sin(time * 11.0)
	position.y = absf(cos(time * 11.0)) * 0.09
	shadow.position.y = -position.y
	torso.rotation.x = -0.2
	head.rotation.x = 0.15
	for i in 2:
		var phase := swing * SIDES[i]
		legs[i].rotation.x = 0.15 + phase * 0.85
		shins[i].rotation.x = -0.5 - maxf(-phase, 0.0) * 0.9
		arms[i].rotation.x = -phase * 0.8
		forearms[i].rotation.x = 1.2
	skirt.rotation.x = swing * 0.1
	if angry:
		_raise_right_arm(time)
		talk(time)


## Standing still, shaking whatever is in the right hand.
func scold(time: float) -> void:
	stand(time)
	_raise_right_arm(time)
	talk(time)


## Points straight ahead.
func point() -> void:
	arms[1].rotation = Vector3(1.5, 0, 0)
	forearms[1].rotation.x = 0.05


func talk(time: float) -> void:
	mouth.scale.y = 1.0 + absf(sin(time * 13.0)) * 2.2


func gasp() -> void:
	mouth.scale = Vector3(1.1, 4.0, 1.0)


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


func _raise_right_arm(time: float) -> void:
	arms[1].rotation = Vector3(2.5 + sin(time * 14.0) * 0.35, 0, 0.1)
	forearms[1].rotation.x = 0.4


func _reset() -> void:
	position.y = 0.0
	shadow.position.y = 0.0
	hips.transform = Transform3D(Basis(), Vector3(0, HIP_HEIGHT, 0))
	torso.transform = Transform3D()
	head.rotation = Vector3.ZERO
	mouth.scale = Vector3.ONE
	skirt.rotation = Vector3.ZERO
	for joint: Node3D in arms + forearms + legs + shins:
		joint.rotation = Vector3.ZERO


func _joint(parent: Node3D, at: Vector3) -> Node3D:
	var node := Node3D.new()
	node.position = at
	parent.add_child(node)
	return node


func _build_torso(look: Dictionary) -> void:
	var kit := MeshKit.new()
	var shirt: Color = look.shirt
	kit.tube(Vector3(0, -0.1, 0), Vector3(0, 0.4, 0), 0.205, 0.215, shirt, 0.8)
	kit.ball(Vector3(0, 0.4, 0), Vector3(0.235, 0.1, 0.165), look.skin if look.top == "singlet" else shirt)
	kit.tube(Vector3(0, 0.4, 0), Vector3(0, 0.56, 0), 0.08, 0.08, look.skin)
	if look.get("belly", false):
		kit.ball(Vector3(0, 0.1, -0.07), Vector3(0.21, 0.2, 0.2), shirt)
	match look.top:
		"garis":
			for y in [0.04, 0.17, 0.3]:
				kit.tube(Vector3(0, y, 0), Vector3(0, y + 0.055, 0), 0.215, 0.219, look.trim, 0.81)
		"singlet":
			for side in SIDES:
				kit.box(Vector3(side * 0.12, 0.43, 0), Vector3(0.06, 0.16, 0.32), shirt)
		"batik":
			for row in 4:
				for i in 10:
					var angle := TAU * (i + 0.5 * (row % 2)) / 10.0
					var spot := Vector3(sin(angle) * 0.21, row * 0.11 + 0.0, cos(angle) * 0.165)
					kit.ball(spot, Vector3(0.028, 0.028, 0.028), look.trim)
		"bunga":
			for row in 3:
				for i in 8:
					var angle := TAU * (i + 0.5 * (row % 2)) / 8.0
					var spot := Vector3(sin(angle) * 0.205, row * 0.15 + 0.02, cos(angle) * 0.16)
					kit.ball(spot, Vector3(0.035, 0.035, 0.03), look.trim)
	torso.add_child(kit.build())

	skirt = _joint(hips, Vector3.ZERO)
	if look.bottom in ["sarung", "rok"]:
		var cloth := MeshKit.new()
		cloth.tube(Vector3(0, -0.56, 0), Vector3(0, 0.06, 0), 0.27, 0.2, look.pants, 0.85)
		if look.bottom == "sarung":
			for y in [-0.5, -0.32, -0.14]:
				var wide := lerpf(0.275, 0.21, (y + 0.56) / 0.62)
				cloth.tube(Vector3(0, y, 0), Vector3(0, y + 0.05, 0), wide, wide - 0.005, look.trim, 0.86)
		skirt.add_child(cloth.build())
	else:
		var seat := MeshKit.new()
		seat.ball(Vector3(0, -0.04, 0), Vector3(0.18, 0.13, 0.138), look.pants)
		skirt.add_child(seat.build())


func _build_head(look: Dictionary) -> void:
	var kit := MeshKit.new()
	var skin: Color = look.skin
	var hair: Color = look.get("hair_color", Color("2a201c"))
	kit.ball(Vector3(0, 0.24, 0), Vector3(0.235, 0.25, 0.225), skin)
	kit.ball(Vector3(0, 0.2, -0.23), Vector3(0.035, 0.04, 0.045), skin.darkened(0.12))
	for side in SIDES:
		if look.hair != "kerudung":
			kit.ball(Vector3(side * 0.235, 0.22, 0), Vector3(0.035, 0.06, 0.045), skin.darkened(0.06))
		kit.ball(Vector3(side * 0.085, 0.27, -0.195), Vector3(0.052, 0.062, 0.03), Color.WHITE)
		kit.ball(Vector3(side * 0.08, 0.265, -0.222), Vector3(0.023, 0.03, 0.014), Color("17130f"))
		var tilt: float = look.get("brow", 0.0) * -side
		kit.box(Vector3(side * 0.088, 0.36, -0.2), Vector3(0.1, 0.022, 0.03), hair.darkened(0.2), Vector3(0, 0, tilt))
	if look.get("mustache", false):
		kit.ball(Vector3(0, 0.155, -0.225), Vector3(0.09, 0.024, 0.025), hair)
	if look.get("glasses", false):
		for side in SIDES:
			var lens := Vector3(side * 0.09, 0.27, -0.232)
			for part in [[0, 0.06, 0.13, 0.014], [0, -0.06, 0.13, 0.014], [0.06, 0, 0.014, 0.12], [-0.06, 0, 0.014, 0.12]]:
				kit.box(lens + Vector3(part[0], part[1], 0), Vector3(part[2], part[3], 0.014), Color("17130f"))
	match look.hair:
		"topi":
			# The cap is worn backwards, so the brim shows during play.
			kit.ball(Vector3(0, 0.27, 0.05), Vector3(0.235, 0.19, 0.205), hair)
			kit.ball(Vector3(0, 0.34, 0.015), Vector3(0.25, 0.185, 0.235), look.trim_hat)
			kit.ball(Vector3(0, 0.33, 0.24), Vector3(0.17, 0.028, 0.16), look.trim_hat.darkened(0.15), Vector3(0.25, 0, 0))
			kit.ball(Vector3(0, 0.525, 0.015), Vector3(0.03, 0.02, 0.03), Color.WHITE)
		"pendek":
			kit.ball(Vector3(0, 0.31, 0.045), Vector3(0.25, 0.215, 0.225), hair)
		"peci":
			kit.ball(Vector3(0, 0.27, 0.05), Vector3(0.238, 0.19, 0.205), hair)
			kit.tube(Vector3(0, 0.37, 0.01), Vector3(0, 0.53, 0.01), 0.228, 0.205, Color("1c1a22"))
		"rol":
			kit.ball(Vector3(0, 0.31, 0.045), Vector3(0.255, 0.22, 0.235), hair)
			for spot in [[0.0, 0.5, -0.09], [0.0, 0.54, 0.05], [0.0, 0.48, 0.19]]:
				var at := Vector3(spot[0], spot[1], spot[2])
				kit.tube(at - Vector3(0.13, 0, 0), at + Vector3(0.13, 0, 0), 0.055, 0.055, Color("ff7eb0"))
		"kerudung":
			var cloth: Color = look.trim_hat
			kit.ball(Vector3(0, 0.27, 0.055), Vector3(0.272, 0.275, 0.235), cloth)
			kit.tube(Vector3(0, -0.13, 0.01), Vector3(0, 0.12, 0.02), 0.27, 0.2, cloth, 0.85)
	head.add_child(kit.build())
	mouth = _joint(head, Vector3(0, 0.115, -0.205))
	mouth.add_child(MeshKit.new().ball(Vector3.ZERO, Vector3(0.055, 0.014, 0.02), Color("6b1f22")).build())


func _build_arm(look: Dictionary, side: float) -> void:
	var arm := _joint(torso, Vector3(side * 0.25, 0.4, 0))
	var sleeve: Color = look.skin if look.top == "singlet" else look.shirt
	var upper := MeshKit.new()
	upper.ball(Vector3.ZERO, Vector3(0.08, 0.08, 0.08), sleeve)
	upper.tube(Vector3.ZERO, Vector3(0, -UPPER_ARM * 0.75, 0), 0.08, 0.078, sleeve)
	upper.tube(Vector3(0, -UPPER_ARM * 0.7, 0), Vector3(0, -UPPER_ARM, 0), 0.055, 0.052, look.skin)
	arm.add_child(upper.build())
	var forearm := _joint(arm, Vector3(0, -UPPER_ARM, 0))
	var covered: bool = look.get("long_sleeves", false)
	var lower := MeshKit.new()
	lower.ball(Vector3.ZERO, Vector3(0.054, 0.054, 0.054), look.shirt if covered else look.skin)
	lower.tube(Vector3.ZERO, Vector3(0, -FOREARM, 0), 0.054, 0.046, look.shirt if covered else look.skin)
	lower.ball(Vector3(0, -FOREARM, 0), Vector3(0.062, 0.07, 0.062), look.skin)
	forearm.add_child(lower.build())
	arms.append(arm)
	forearms.append(forearm)
	hands.append(_joint(forearm, Vector3(0, -FOREARM, 0)))


func _build_leg(look: Dictionary, side: float) -> void:
	var leg := _joint(hips, Vector3(side * 0.1, 0, 0))
	var long: bool = look.bottom == "panjang"
	var upper := MeshKit.new()
	upper.tube(Vector3.ZERO, Vector3(0, -THIGH * 0.92, 0), 0.1, 0.092, look.pants)
	upper.ball(Vector3(0, -THIGH, 0), Vector3(0.068, 0.068, 0.068), look.pants if long else look.skin)
	leg.add_child(upper.build())
	var shin := _joint(leg, Vector3(0, -THIGH, 0))
	var lower := MeshKit.new()
	lower.tube(Vector3.ZERO, Vector3(0, -SHIN + 0.05, 0), 0.066, 0.056, look.pants if long else look.skin)
	lower.ball(Vector3(0, -SHIN + 0.055, -0.05), Vector3(0.056, 0.042, 0.12), look.skin)
	lower.box(Vector3(0, -SHIN + 0.012, -0.05), Vector3(0.125, 0.026, 0.27), look.feet)
	lower.box(Vector3(0, -SHIN + 0.088, -0.08), Vector3(0.115, 0.02, 0.035), look.feet.darkened(0.25))
	shin.add_child(lower.build())
	legs.append(leg)
	shins.append(shin)
	feet.append(_joint(shin, Vector3(0, -SHIN, 0)))


func _build_prop(prop: String) -> void:
	var kit := MeshKit.new()
	match prop:
		"sapu":
			kit.tube(Vector3(0, 0, 0.35), Vector3(0, 0, -0.75), 0.02, 0.02, Color("b9854a"))
			kit.tube(Vector3(0, 0, -0.72), Vector3(0, 0, -0.84), 0.05, 0.09, Color("c0392b"), 0.6)
			kit.tube(Vector3(0, 0, -0.84), Vector3(0, 0, -1.12), 0.09, 0.17, Color("e3bd6a"), 0.5)
		"sandal":
			kit.box(Vector3(0, 0, -0.17), Vector3(0.13, 0.035, 0.34), Color("2f7fd8"))
			kit.box(Vector3(0, 0.035, -0.22), Vector3(0.12, 0.02, 0.04), Color.WHITE)
		"panci":
			kit.tube(Vector3(0, 0, 0.02), Vector3(0, 0, -0.24), 0.018, 0.018, Color("2b2b30"))
			kit.tube(Vector3(0, -0.08, -0.4), Vector3(0, 0.09, -0.4), 0.17, 0.18, Color("c9ced6"))
			kit.tube(Vector3(0, 0.085, -0.4), Vector3(0, 0.1, -0.4), 0.15, 0.15, Color("6d737d"))
	hands[1].add_child(kit.build())
