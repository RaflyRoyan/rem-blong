class_name ThrowerModel
## A neighbour beside the alley, and what they throw at the rider.
## The origin is the middle of the road where it lands.

const K := ObstacleRules.Kind
## Where they stand: beside the road, and further on so they stay in view.
const BESIDE := 3.1
const AHEAD := 2.0
## Everyone and everything is a bit large, to be seen from far away.
const BIG := 1.3
const THING := 1.7
## They step aside for a street lamp.
const LAMP_ROOM := 0.9
const HAND := 2.0
## How high it is when it reaches the rider.
const LANDS_AT := {K.THROWN_SANDAL: 1.3, K.THROWN_WATER: 0.7, K.THROWN_POT: 0.3}
const ARC := {K.THROWN_SANDAL: 0.7, K.THROWN_WATER: 0.8, K.THROWN_POT: 0.6}
const ON_GROUND := 0.06
## The pan hits the road after this part of its way and rolls on.
const POT_LANDS := 0.55
const FALL := 9.0


static func build(model: String) -> Node3D:
	var node := Node3D.new()
	var person := Cast.pelempar(model)
	person.name = "person"
	person.scale *= BIG
	node.add_child(person)
	var kit := MeshKit.new()
	kit.glow = 0.45
	kit.place = Transform3D(Basis.from_scale(Vector3.ONE * (1.0 if model == "lempar_air" else THING)), Vector3.ZERO)
	match model:
		"lempar_sandal":
			kit.ball(Vector3.ZERO, Vector3(0.15, 0.045, 0.34), Color("ff5a2c"))
			kit.box(Vector3(0, 0.06, -0.08), Vector3(0.24, 0.05, 0.06), Color.WHITE)
		"lempar_air":
			for i in 11:
				var turn := i * 2.4
				var out := 0.13 * sqrt(i)
				kit.leaf(Vector3(cos(turn) * out, sin(turn) * out * 0.8, 0.1 * sin(i * 3.0)),
						Vector3.ONE * (0.26 - 0.014 * i), Color("8fcfe8").lightened(0.12 * (i % 3)))
		"lempar_panci":
			kit.tube(Vector3(0, -0.1, 0), Vector3(0, 0.12, 0), 0.26, 0.28, Color("9aa3b0"))
			kit.tube(Vector3(0, 0.115, 0), Vector3(0, 0.13, 0), 0.24, 0.24, Color("454b55"))
			kit.tube(Vector3(0, 0.08, 0.26), Vector3(0, 0.1, 0.62), 0.03, 0.03, Color("2b2b30"))
	var thing := kit.build()
	thing.name = "thing"
	MeshKit.cast_shadows(thing)
	node.add_child(thing)
	var shout := MeshKit.new()
	shout.lit(0.8).ball(Vector3.ZERO, Vector3(0.78, 0.42, 0.05), Color("fffaf0"))
	shout.lit(0.8).ball(Vector3(0, -0.45, 0), Vector3(0.12, 0.2, 0.04), Color("fffaf0"))
	shout.lit(0.8).text(Vector3(0, 0, 0.07), "WOI!", 0.52, Color("d8332c"))
	var bubble := shout.build()
	bubble.name = "shout"
	node.add_child(bubble)
	if model == "lempar_air":
		var wet := MeshKit.new()
		wet.ground = true
		wet.surface = MeshKit.WATER
		wet.patch(Vector3(0, 0.02, 0), Vector2(0.9, 0.75), Color("7a8f92"), 6)
		var patch := wet.build()
		patch.name = "wet"
		node.add_child(patch)
	return node


## Time is in seconds until the rider arrives.
static func move(node: Node3D, item: Dictionary, time: float) -> void:
	var person := node.get_node("person") as Person
	var thing := node.get_node("thing") as Node3D
	var stand := feet(item)
	person.position = stand
	var is_thrown := item.has("heard")
	var towards := Vector3(item.way * BESIDE, 0, 9.0)
	if is_thrown:
		towards = Vector3(item.lane * Tuning.LANE_WIDTH, 0, 0) - stand
	person.rotation.y = atan2(-towards.x, -towards.z)
	if is_thrown or time > Tuning.THROW_TIME - 0.15:
		person.toss(minf(Tuning.THROW_TIME - time, INF if is_thrown else 0.0), item.kind == K.THROWN_WATER)
	else:
		# Nobody throws at a man under a kite.
		person.stand(time)
		person.head.rotation.x = 0.6
		person.gasp()
	person.prop.visible = not is_thrown or item.kind == K.THROWN_WATER
	thing.visible = is_thrown
	var bubble := node.get_node("shout") as Node3D
	bubble.position = stand + Vector3(0, 2.85, 0)
	bubble.scale = Vector3.ONE * (1.0 + 0.08 * sin(time * 25.0))
	bubble.visible = item.has("shouted") and not item.has("met") and time > 0.3
	if not is_thrown:
		if node.has_node("wet"):
			node.get_node("wet").visible = false
		return
	var at := spot(item, time)
	var flown := Tuning.THROW_TIME - time
	thing.position = at
	match item.kind:
		K.THROWN_SANDAL:
			var spin := flown if at.y > ON_GROUND else 0.0
			thing.rotation = Vector3(0.9, spin * 11.0, 0)
		K.THROWN_WATER:
			thing.scale = Vector3.ONE * lerpf(0.7, 1.7, clampf(flown / Tuning.THROW_TIME, 0.0, 1.0))
			thing.rotation.z = flown * 3.0
			thing.visible = time > 0.0
			var wet := node.get_node("wet") as Node3D
			wet.visible = time <= 0.0 and not item.has("met")
			wet.position = Vector3(at.x, 0, at.z)
		K.THROWN_POT:
			# On its side it rolls, and it falls flat at the end.
			var rolls := 1.0 - smoothstep(0.25, 0.0, time)
			thing.rotation = Vector3(0, 0, item.way * -flown * 9.0) if item.has("met") or rolls == 0.0 else Vector3(0, 0, item.way * -(Tuning.THROW_TIME - 0.25) * 9.0 * (1.0 - rolls))


static func feet(item: Dictionary) -> Vector3:
	var ahead := AHEAD
	if item.way > 0:
		var lamp := fposmod(item.z + ahead + ChunkPicker.LAMP_EVERY / 2.0, ChunkPicker.LAMP_EVERY) - ChunkPicker.LAMP_EVERY / 2.0
		if absf(lamp) < LAMP_ROOM:
			ahead += LAMP_ROOM - lamp
	return Vector3(-item.way * BESIDE, 0.06, -ahead)


## Where the thing is, this many seconds before the rider arrives. After a
## hit it bounces off him.
static func spot(item: Dictionary, time: float) -> Vector3:
	var from := feet(item) + Vector3(item.way * 0.3, HAND, 0)
	var to := Vector3(item.lane * Tuning.LANE_WIDTH, LANDS_AT[item.kind], -ObstacleRules.length_of(item.kind) / 2.0)
	if time >= 0.0:
		var part := clampf(1.0 - time / Tuning.THROW_TIME, 0.0, 1.0)
		var at := from.lerp(to, part)
		if item.kind == K.THROWN_POT:
			var air := part / POT_LANDS
			if air < 1.0:
				at.y = lerpf(from.y, to.y, air * air) + ARC[item.kind] * 4.0 * air * (1.0 - air)
			else:
				var hops := (part - POT_LANDS) / (1.0 - POT_LANDS)
				at.y = to.y + 0.3 * absf(sin(hops * TAU)) * (1.0 - hops)
		else:
			at.y += ARC[item.kind] * 4.0 * part * (1.0 - part)
		return at
	var past := -time
	if item.has("met"):
		return Vector3(to.x + item.way * 2.5 * past, maxf(to.y + 5.0 * past - FALL * past * past, ON_GROUND), to.z - 13.0 * past)
	if item.kind == K.THROWN_SANDAL:
		var falling := minf(past, sqrt((to.y - ON_GROUND) / FALL))
		var pace := (to - from) / Tuning.THROW_TIME
		return Vector3(to.x + pace.x * falling, to.y - FALL * falling * falling, to.z + pace.z * falling)
	return to
