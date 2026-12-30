class_name ObstacleModels
## The things on the road. Obstacles start at z = 0 and extend away from
## the rider (-z), as long as ObstacleRules says and one lane wide.

const K := ObstacleRules.Kind
const DARK := Color("26262b")
const GLASS := Color("35505e")
const CHROME := Color("c9ced6")
const CARS := ["mobil_merah", "mobil_bak", "mobil_perak"]
## A sudden hole takes this long to break open.
const OPENING_TIME := 0.18


## Which model to use. The same place always gets the same one.
## Heights of the bar of a moving portal, and the seconds it needs to go
## down and up again.
const BAR_UP := 1.95
const BAR_DOWN := 0.45
const BAR_SWING := 1.6
## The warning lamp of a side street blinks from this many seconds ahead.
const WARNED := 2.4


static func name_of(item: Dictionary) -> String:
	match item.kind:
		K.POTHOLE:
			return "lubang_mendadak" if item.sudden else "lubang"
		K.PUDDLE:
			return "genangan"
		K.PUDDLE_HOLE:
			return "genangan_ranting"
		K.SPEED_BUMP:
			return "polisi_tidur"
		K.ANGKOT:
			return ["angkot_hijau", "angkot_biru"][int(item.z) % 2]
		K.PORTAL, K.PORTAL_LOW:
			return "portal_gerak" if item.has("moving") or item.kind == K.PORTAL_LOW else "portal"
		K.CROSSING_CAR:
			return "mobil_lintas"
		K.CROSSING_MOTOR:
			return "motor_lintas"
		K.THROWN_SANDAL:
			return "lempar_sandal"
		K.THROWN_WATER:
			return "lempar_air"
		K.THROWN_POT:
			return "lempar_panci"
	return CARS[int(item.z * 1.7) % CARS.size()]


static func build(model: String) -> Node3D:
	var node := Node3D.new()
	var kit := MeshKit.new()
	match model:
		"lubang":
			_hole(kit)
		"lubang_mendadak":
			# First the cracks, then the hole.
			_cracks(kit)
			var hole := MeshKit.new()
			_hole(hole)
			node.add_child(kit.build())
			node.add_child(hole.build())
			return node
		"genangan":
			_puddle(kit)
		"genangan_ranting":
			_puddle(kit)
			_warning_stick(kit)
		"polisi_tidur":
			_speed_bump(kit)
		"angkot_hijau":
			angkot(kit, Color("2f9e58"), "05")
		"angkot_biru":
			angkot(kit, Color("2f7fd0"), "11")
		"mobil_merah":
			car(kit, Color("d0392f"))
		"mobil_perak":
			car(kit, Color("bcc4cc"))
		"mobil_bak":
			pickup_truck(kit)
		"portal":
			_portal(kit)
		"portal_gerak":
			return _moving_portal()
		"mobil_lintas", "motor_lintas":
			return _crossing(model)
		"lempar_sandal", "lempar_air", "lempar_panci":
			return ThrowerModel.build(model)
		"coin":
			kit.glow = 0.5
			_coin(kit)
		"helm", "magnet", "gorengan", "jamu", Flight.KIND:
			kit.glow = 0.35
			kit.lit(1.0).ring(Vector3(0, 0.95, 0), 0.66, 0.05, Color("ffd84a"))
			kit.place = Transform3D(Basis().scaled(Vector3.ONE * 1.35), Vector3(0, 0.95, 0))
			_power_up(kit, model)
	node.add_child(kit.build())
	return node


## An item without its place on the road, for Bejo to carry.
static func worn(kind: String) -> Node3D:
	var kit := MeshKit.new()
	_power_up(kit, kind)
	return kit.build()


static func _power_up(kit: MeshKit, kind: String) -> void:
	match kind:
		"helm":
			_helmet(kit)
		"magnet":
			_magnet(kit)
		"gorengan":
			_snacks(kit)
		"jamu":
			_bottle(kit)
		Flight.KIND:
			_kite(kit)


## Four coloured panes on two sticks, with a tail of bows.
static func _kite(kit: MeshKit) -> void:
	var panes := [Color("d8332c"), Color("ffc83a"), Color("2f7fd0"), Color("fff6e4")]
	for i in 4:
		var side := -1.0 if i % 2 == 0 else 1.0
		var corner := Vector3(side * 0.42, 0.12, 0)
		var tip := Vector3(0, 0.5 if i < 2 else -0.5, 0)
		kit.pane(Vector3(0, 0.12, 0), corner, tip, 0.012, panes[i])
	kit.tube(Vector3(0, 0.52, 0.02), Vector3(0, -0.52, 0.02), 0.014, 0.014, Color("b9854a"))
	kit.tube(Vector3(-0.44, 0.12, 0.02), Vector3(0.44, 0.12, 0.02), 0.014, 0.014, Color("b9854a"))
	var last := Vector3(0, -0.5, 0)
	for i in 4:
		var next := Vector3(0.07 if i % 2 == 0 else -0.07, -0.62 - i * 0.12, 0.03 * i)
		kit.tube(last, next, 0.01, 0.01, Color.WHITE)
		for side: float in [-1.0, 1.0]:
			kit.ball(next + Vector3(side * 0.05, 0, 0), Vector3(0.05, 0.03, 0.012), panes[i % 3])
		last = next


static func _helmet(kit: MeshKit) -> void:
	var red := Color("e2463a")
	kit.dome(Vector3(0, -0.12, 0.03), Vector3(0.38, 0.42, 0.4), red)
	kit.dome(Vector3(0, -0.12, 0.03), Vector3(0.07, 0.435, 0.415), Color("fff6e4"))
	kit.tube(Vector3(0, -0.15, 0.03), Vector3(0, -0.1, 0.03), 0.39, 0.4, Color("a82c24"))
	kit.box(Vector3(0, -0.1, -0.42), Vector3(0.44, 0.04, 0.2), Color("a82c24"), Vector3(-0.2, 0, 0))


static func _magnet(kit: MeshKit) -> void:
	var red := Color("e2463a")
	var last := Vector3(-0.2, 0.02, 0)
	for i in range(1, 9):
		var turn := PI * i / 8.0
		var next := Vector3(-cos(turn) * 0.2, 0.02 + sin(turn) * 0.2, 0)
		kit.tube(last, next, 0.08, 0.08, red)
		last = next
	for side: float in [-0.2, 0.2]:
		kit.tube(Vector3(side, 0.03, 0), Vector3(side, -0.15, 0), 0.08, 0.08, red)
		kit.tube(Vector3(side, -0.15, 0), Vector3(side, -0.28, 0), 0.08, 0.08, Color("e8ecf0"))


## Fried snacks in a paper cone.
static func _snacks(kit: MeshKit) -> void:
	kit.tube(Vector3(0, -0.34, 0), Vector3(0, 0.02, 0), 0.05, 0.25, Color("f4ead2"))
	kit.tube(Vector3(0, -0.12, 0), Vector3(0, -0.05, 0), 0.175, 0.21, Color("d0392f"))
	for i in 7:
		var turn := TAU * i / 6.0
		var out := 0.0 if i == 6 else 0.14
		kit.ball(Vector3(cos(turn) * out, 0.07 + (0.12 if i == 6 else 0.0), sin(turn) * out), Vector3(0.12, 0.1, 0.11),
				[Color("e09a35"), Color("c97a22"), Color("eeb04e")][i % 3], Vector3(0, turn, 0.4))
	kit.tube(Vector3(0.05, 0.1, 0.05), Vector3(0.12, 0.34, 0.08), 0.025, 0.01, Color("4f9440"))


static func _bottle(kit: MeshKit) -> void:
	kit.tube(Vector3(0, -0.34, 0), Vector3(0, 0.08, 0), 0.16, 0.16, Color("8fb83a"))
	kit.tube(Vector3(0, 0.08, 0), Vector3(0, 0.2, 0), 0.16, 0.06, Color("8fb83a"))
	kit.tube(Vector3(0, 0.2, 0), Vector3(0, 0.32, 0), 0.06, 0.06, Color("8fb83a"))
	kit.tube(Vector3(0, 0.3, 0), Vector3(0, 0.38, 0), 0.075, 0.075, Color("d0392f"))
	kit.tube(Vector3(0, -0.25, 0), Vector3(0, 0.0, 0), 0.168, 0.168, Color("fff6e4"))
	for turn: float in [0.0, PI]:
		kit.text(Vector3(0, -0.125, 0.18).rotated(Vector3.UP, turn), "JAMU", 0.12, Color("2f7a3a"), Vector3(0, turn, 0))


## Brings what moves by itself to where it is this many seconds before the
## bike arrives.
static func move(node: Node3D, item: Dictionary, time: float) -> void:
	if item.has("moving"):
		move_bar(node, item, time)
	elif item.kind in ObstacleRules.THROWN:
		ThrowerModel.move(node, item, time)
	elif item.kind in ObstacleRules.CROSSING:
		var body := node.get_node("body") as Node3D
		var x := ObstacleRules.crossing_x(item, time)
		body.visible = absf(x) < Street.REACH - 1.0
		body.position = Vector3(x, 0, -ObstacleRules.length_of(item.kind) / 2.0)
		body.rotation.y = item.way * -PI / 2.0
		var lamp := node.get_node("lamp") as Node3D
		lamp.position = Vector3(item.way * -3.7, 3.25, 3.0)
		lamp.visible = time > 0.0 and time < WARNED and fmod(time, 0.24) < 0.14


## The bar swings between up and down and stops smoothly where it has to be.
static func move_bar(node: Node3D, item: Dictionary, time: float) -> void:
	var rest := BAR_UP if item.kind == K.PORTAL else BAR_DOWN
	var other := BAR_DOWN if item.kind == K.PORTAL else BAR_UP
	var left := maxf(time - Tuning.PORTAL_RESTS_AT, 0.0)
	(node.get_node("bar") as Node3D).position.y = lerpf(rest, other, 0.5 - 0.5 * cos(TAU * left / BAR_SWING))
	var rests := left == 0.0
	(node.get_node("wait") as Node3D).visible = not rests
	(node.get_node("duck") as Node3D).visible = rests and item.kind == K.PORTAL
	(node.get_node("jump") as Node3D).visible = rests and item.kind != K.PORTAL


## Time is in seconds until the bike arrives.
static func open_hole(node: Node3D, time: float) -> void:
	var open := clampf((Tuning.HOLE_OPENS_AT - time) / OPENING_TIME, 0.0, 1.0)
	var hole := node.get_child(1) as Node3D
	hole.visible = open > 0.0
	var middle := -ObstacleRules.length_of(K.POTHOLE) / 2.0
	var size := maxf(open, 0.05)
	hole.scale = Vector3(size, 1.0, size)
	hole.position.z = middle * (1.0 - size)


static func _hole(kit: MeshKit) -> void:
	kit.ground = true
	var middle := Vector3(0, 0, -0.75)
	kit.patch(middle + Vector3(0, 0.012, 0), Vector2(1.0, 0.86), Color("c9b48c"), 1)
	kit.patch(middle + Vector3(0, 0.02, 0), Vector2(0.88, 0.72), Color("4a3b2e"), 2)
	kit.patch(middle + Vector3(0.03, 0.028, 0.08), Vector2(0.74, 0.55), Color("1d1613"), 3)
	kit.patch(middle + Vector3(0.12, 0.034, 0.22), Vector2(0.36, 0.2), Color("4d6470"), 4)
	kit.ground = false
	for i in 11:
		var turn := TAU * i / 11.0 + 0.3 * sin(i * 5.0)
		var size := 0.07 + 0.045 * absf(sin(i * 3.7))
		var at := middle + Vector3(cos(turn) * 0.86, size * 0.4, sin(turn) * 0.68)
		kit.box(at, Vector3(size * 1.7, size, size * 1.3), Color("aaa396").darkened(0.12 * (i % 3)), Vector3(0.3 * sin(i), turn, 0.25))


static func _cracks(kit: MeshKit) -> void:
	kit.patch(Vector3(0, 0.01, -0.75), Vector2(0.95, 0.8), Color("8d8578"), 1)
	for i in 8:
		var turn := TAU * i / 8.0 + 0.4 * sin(i * 3.0)
		var knee := Vector3(cos(turn) * 0.45, 0.016, -0.75 + sin(turn) * 0.36)
		var bend := turn + 0.5 * sin(i * 7.0)
		var end := knee + Vector3(cos(bend) * 0.42, 0, sin(bend) * 0.32)
		for part: Array in [[Vector3(0, 0.016, -0.75), knee, 0.075], [knee, end, 0.045]]:
			var along: Vector3 = part[1] - part[0]
			kit.box((part[0] + part[1]) / 2.0, Vector3(along.length(), 0.012, part[2]), Color("2b2420"), Vector3(0, -atan2(along.z, along.x), 0))


static func _puddle(kit: MeshKit) -> void:
	kit.ground = true
	kit.patch(Vector3(0, 0.01, -0.75), Vector2(1.04, 0.92), Color("6f624f"), 5)
	kit.surface = MeshKit.WATER
	kit.patch(Vector3(0, 0.02, -0.75), Vector2(0.95, 0.8), Color("7a8f92"), 6)
	kit.surface = MeshKit.PLAIN
	kit.ground = false


## What people do in every kampung: plant a branch in the hole.
static func _warning_stick(kit: MeshKit) -> void:
	var foot := Vector3(0.05, 0, -0.7)
	kit.tube(foot, foot + Vector3(0.1, 1.5, 0), 0.045, 0.03, Color("7a5432"))
	kit.tube(foot + Vector3(0.06, 0.8, 0), foot + Vector3(-0.35, 1.25, 0.05), 0.028, 0.015, Color("7a5432"))
	kit.tube(foot + Vector3(0.08, 1.05, 0), foot + Vector3(0.45, 1.4, -0.05), 0.026, 0.014, Color("7a5432"))
	for i in 9:
		var at := foot + Vector3(-0.35 + (i % 3) * 0.4, 1.25 + 0.12 * (i / 3), 0.08 * sin(i * 4.0))
		kit.leaf(at, Vector3(0.12, 0.05, 0.07), Color("56a044").lightened(0.1 * (i % 2)), Vector3(0.4 * sin(i), i, 0.6))
	kit.box(foot + Vector3(0.24, 0.95, 0.02), Vector3(0.36, 0.26, 0.02), Color("e5332b"), Vector3(0, 0.2, -0.12))


static func _speed_bump(kit: MeshKit) -> void:
	# Fresh reflecting paint.
	kit.glow = 0.22
	kit.place = Transform3D(Basis.from_scale(Vector3(1, 0.62, 1)), Vector3(0, -0.01, -0.3))
	for i in 10:
		var from := -3.15 + i * 0.63
		kit.tube(Vector3(from, 0, 0), Vector3(from + 0.63, 0, 0), 0.31, 0.31, Color("f6c62f") if i % 2 == 0 else DARK)
	kit.place = Transform3D()


## The frame, the bar, and a board that tells what to do once it rests.
static func _moving_portal() -> Node3D:
	var node := Node3D.new()
	var frame := MeshKit.new()
	frame.glow = 0.25
	for side: float in [-1.0, 1.0]:
		frame.box(Vector3(side * 3.15, 0.2, -0.15), Vector3(0.44, 0.4, 0.44), Color("f6c62f"))
		frame.box(Vector3(side * 3.15, 1.35, -0.15), Vector3(0.2, 2.7, 0.2), Color("3a3d45"))
	frame.box(Vector3(0, 2.72, -0.15), Vector3(6.5, 0.12, 0.16), Color("3a3d45"))
	var bar := MeshKit.new()
	bar.glow = 0.3
	for i in 8:
		bar.box(Vector3(-2.71 + i * 0.775, 0, -0.15), Vector3(0.775, 0.32, 0.16), Color("dc2f28") if i % 2 == 0 else Color("fafafa"))
	for side: float in [-1.0, 1.0]:
		bar.box(Vector3(side * 3.15, 0, -0.15), Vector3(0.3, 0.42, 0.28), Color("f6c62f"))
	var boards := {
		"wait": ["PORTAL OTOMATIS", 0.42, Color("f6c62f"), DARK],
		"duck": ["NUNDUK!", 0.62, Color("d8332c"), Color("fffaf0")],
		"jump": ["LOMPAT!", 0.62, Color("2f7fd0"), Color("fffaf0")],
	}
	var parts := {"frame": frame, "bar": bar}
	for board: String in boards:
		var look: Array = boards[board]
		var kit := MeshKit.new()
		kit.box(Vector3(0, 3.2, -0.16), Vector3(3.9, 0.92, 0.05), DARK)
		kit.lit(0.6).box(Vector3(0, 3.2, -0.15), Vector3(3.76, 0.78, 0.06), look[2])
		kit.lit(0.8).text(Vector3(0, 3.2, -0.11), look[0], look[1], look[3])
		parts[board] = kit
	for part: String in parts:
		var built: Node3D = parts[part].build()
		built.name = part
		node.add_child(built)
	node.get_node("bar").position.y = BAR_UP
	node.get_node("duck").visible = false
	node.get_node("jump").visible = false
	return node


## A vehicle around the origin, facing -Z, and the lamp that warns of it.
static func _crossing(model: String) -> Node3D:
	var node := Node3D.new()
	var kit := MeshKit.new()
	if model == "mobil_lintas":
		kit.place = Transform3D(Basis(), Vector3(0, 0, 2.25))
		car(kit, Color("f2a33c"))
	else:
		kit.place = Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
		Highway._rider(kit, Vector3.ZERO, 0)
	var body := kit.build()
	body.name = "body"
	node.add_child(body)
	var glow := MeshKit.new()
	glow.lit(1.0).ball(Vector3.ZERO, Vector3(0.24, 0.24, 0.16), Color("ff5a1c"))
	glow.halo(Vector3(0, 0, 0.1), 2.4, Color("e0561c"))
	var lamp := glow.build()
	lamp.name = "lamp"
	node.add_child(lamp)
	return node


static func _portal(kit: MeshKit) -> void:
	kit.glow = 0.25
	for side: float in [-1.0, 1.0]:
		kit.box(Vector3(side * 3.15, 0.2, -0.15), Vector3(0.4, 0.4, 0.4), Color("b9b4a6"))
		kit.box(Vector3(side * 3.15, 1.2, -0.15), Vector3(0.18, 2.4, 0.18), Color("f0f0ee"))
	for i in 8:
		kit.box(Vector3(-2.71 + i * 0.775, 1.95, -0.15), Vector3(0.775, 0.32, 0.16), Color("dc2f28") if i % 2 == 0 else Color("fafafa"))
	kit.box(Vector3(0, 2.5, -0.15), Vector3(2.5, 0.7, 0.06), Color("f6c62f"))
	kit.box(Vector3(0, 2.5, -0.152), Vector3(2.62, 0.82, 0.05), DARK)
	kit.text(Vector3(0, 2.62, -0.11), "PORTAL RT 05", 0.34, DARK)
	kit.text(Vector3(0, 2.31, -0.11), "AWAS KEPALA!", 0.27, Color("c22f2a"))


## A public minibus, waiting for passengers with its nose away from us.
static func angkot(kit: MeshKit, color: Color, route: String) -> void:
	var pale := Color("f6f0dc")
	_wheels(kit, [-0.85, -3.6], 0.31)
	kit.hull([Vector2(-0.03, 0.34), Vector2(-0.03, 1.12), Vector2(-3.7, 1.12), Vector2(-4.47, 0.86), Vector2(-4.47, 0.34)], 0, 1.7, 0.07, color)
	kit.hull([Vector2(-0.05, 1.08), Vector2(-0.16, 1.98), Vector2(-0.35, 2.06), Vector2(-3.0, 2.06), Vector2(-3.22, 1.96), Vector2(-3.85, 1.08)], 0, 1.62, 0.08, color)
	kit.box(Vector3(0, 0.98, -1.95), Vector3(1.72, 0.14, 3.6), pale)
	# Rear window with its proud lettering.
	kit.lit(0.3).box(Vector3(0, 1.55, -0.1), Vector3(1.26, 0.56, 0.06), Color("8a6a40"), Vector3(-0.12, 0, 0))
	kit.lit(0.8).text(Vector3(0, 1.56, -0.055), "DOA IBU", 0.27, pale, Vector3(-0.12, 0, 0))
	kit.lit(0.8).box(Vector3(0, 2.17, -0.5), Vector3(0.95, 0.24, 0.12), pale)
	kit.text(Vector3(0, 2.17, -0.43), "%s  PASAR" % route, 0.19, Color("c22f2a"))
	for side: float in [-1.0, 1.0]:
		for i in 3:
			kit.box(Vector3(side * 0.8, 1.52, -0.75 - i * 0.82), Vector3(0.04, 0.46, 0.66), GLASS)
		kit.lit(1.0).box(Vector3(side * 0.68, 0.72, -0.02), Vector3(0.2, 0.3, 0.05), Color("ff2416"))
		_lamps(kit, side, 0.68, 0.72)
		kit.box(Vector3(side * 0.68, 0.92, -0.02), Vector3(0.2, 0.1, 0.05), Color("ffb53a"))
		kit.lit(1.0).box(Vector3(side * 0.6, 0.7, -4.46), Vector3(0.26, 0.2, 0.05), Color("fff4cf"))
		kit.tube(Vector3(side * 0.6, 2.13, -0.9), Vector3(side * 0.6, 2.13, -2.8), 0.025, 0.025, CHROME)
	# The side door stands open.
	kit.box(Vector3(-0.83, 1.18, -2.45), Vector3(0.05, 1.5, 0.85), DARK)
	kit.box(Vector3(0, 0.38, -0.02), Vector3(1.66, 0.16, 0.12), DARK)
	kit.box(Vector3(0, 1.45, -3.6), Vector3(1.3, 0.6, 0.05), GLASS, Vector3(0.62, 0, 0))
	_plate(kit, "RT 05 RW", 0.62)


static func car(kit: MeshKit, color: Color) -> void:
	_wheels(kit, [-0.85, -3.55], 0.32)
	kit.hull([Vector2(-0.02, 0.36), Vector2(-0.05, 0.92), Vector2(-3.0, 0.96), Vector2(-4.4, 0.8), Vector2(-4.48, 0.36)], 0, 1.7, 0.09, color)
	kit.hull([Vector2(-0.12, 0.9), Vector2(-0.55, 1.5), Vector2(-0.8, 1.56), Vector2(-2.4, 1.56), Vector2(-2.65, 1.5), Vector2(-3.4, 0.9)], 0, 1.5, 0.12, color)
	kit.box(Vector3(0, 1.22, -0.28), Vector3(1.2, 0.5, 0.05), GLASS, Vector3(-0.62, 0, 0))
	kit.box(Vector3(0, 1.22, -3.05), Vector3(1.22, 0.62, 0.05), GLASS, Vector3(0.9, 0, 0))
	for side: float in [-1.0, 1.0]:
		kit.box(Vector3(side * 0.745, 1.22, -1.1), Vector3(0.04, 0.36, 0.8), GLASS)
		kit.box(Vector3(side * 0.745, 1.22, -2.05), Vector3(0.04, 0.36, 0.85), GLASS)
		kit.lit(1.0).box(Vector3(side * 0.64, 0.74, -0.02), Vector3(0.3, 0.17, 0.05), Color("ff2416"))
		_lamps(kit, side, 0.64, 0.74)
		kit.lit(1.0).box(Vector3(side * 0.6, 0.66, -4.45), Vector3(0.3, 0.16, 0.05), Color("fff4cf"))
		kit.box(Vector3(side * 0.82, 1.02, -2.75), Vector3(0.12, 0.13, 0.08), color)
	kit.box(Vector3(0, 0.42, -0.0), Vector3(1.6, 0.16, 0.1), DARK)
	_plate(kit, "B 05 RT", 0.62)


## A small truck loaded with vegetables and a tin of crackers.
static func pickup_truck(kit: MeshKit) -> void:
	var color := Color("3a4048")
	_wheels(kit, [-0.8, -3.6], 0.33)
	kit.hull([Vector2(-2.5, 0.4), Vector2(-2.5, 1.0), Vector2(-3.8, 1.0), Vector2(-4.45, 0.85), Vector2(-4.47, 0.4)], 0, 1.68, 0.08, color)
	kit.hull([Vector2(-2.52, 0.95), Vector2(-2.6, 1.66), Vector2(-2.8, 1.72), Vector2(-3.3, 1.72), Vector2(-3.9, 0.95)], 0, 1.56, 0.1, color)
	kit.box(Vector3(0, 1.36, -2.53), Vector3(1.1, 0.4, 0.04), GLASS)
	kit.box(Vector3(0, 0.56, -1.25), Vector3(1.66, 0.12, 2.44), DARK)
	for side: float in [-1.0, 1.0]:
		kit.box(Vector3(side * 0.82, 0.82, -1.25), Vector3(0.06, 0.44, 2.44), color)
		kit.lit(1.0).box(Vector3(side * 0.66, 0.5, -0.0), Vector3(0.22, 0.14, 0.05), Color("ff2416"))
		_lamps(kit, side, 0.66, 0.5)
		kit.box(Vector3(side * 0.79, 1.32, -3.1), Vector3(0.04, 0.4, 0.6), GLASS)
	kit.box(Vector3(0, 0.82, -0.04), Vector3(1.66, 0.44, 0.06), Color("f6c62f"))
	kit.text(Vector3(0, 0.82, -0.005), "SAYUR SEGAR", 0.24, Color("c22f2a"))
	for i in 12:
		var at := Vector3(-0.55 + (i % 4) * 0.37, 1.08 + 0.2 * (i / 8), -0.45 - (i / 4) * 0.5)
		kit.leaf(at, Vector3(0.24, 0.2, 0.25), [Color("6cb04a"), Color("8cc558"), Color("4f9440")][i % 3])
	for i in 4:
		kit.leaf(Vector3(-0.5 + i * 0.33, 1.28, -0.35), Vector3(0.09, 0.09, 0.2), Color("ee7a2c"))
	kit.box(Vector3(0.35, 1.2, -2.05), Vector3(0.6, 0.62, 0.6), CHROME)
	kit.text(Vector3(0.35, 1.22, -1.74), "KERUPUK", 0.13, Color("c22f2a"))
	_plate(kit, "AD 1 TR", 0.42)


## The glow of a tail light and of the headlight at the other end.
static func _lamps(kit: MeshKit, side: float, x: float, y: float) -> void:
	kit.halo(Vector3(side * x, y, 0.05), 0.8, Color("a01408"))
	kit.halo(Vector3(side * 0.6, y, -4.55), 1.3, Color("b8a888"))


static func _wheels(kit: MeshKit, at: Array, radius: float) -> void:
	for z: float in at:
		for side: float in [-1.0, 1.0]:
			kit.tube(Vector3(side * 0.6, radius, z), Vector3(side * 0.84, radius, z), radius, radius, DARK)
			kit.tube(Vector3(side * 0.82, radius, z), Vector3(side * 0.86, radius, z), radius * 0.55, radius * 0.5, CHROME)


static func _plate(kit: MeshKit, words: String, y: float) -> void:
	kit.box(Vector3(0, y, 0.0), Vector3(0.5, 0.17, 0.05), DARK)
	kit.text(Vector3(0, y, 0.03), words, 0.13, Color.WHITE)


static func _coin(kit: MeshKit) -> void:
	kit.tube(Vector3(0, 0.8, -0.045), Vector3(0, 0.8, 0.045), 0.36, 0.36, Color("eba61f"))
	for side: float in [-1.0, 1.0]:
		kit.tube(Vector3(0, 0.8, side * 0.04), Vector3(0, 0.8, side * 0.052), 0.29, 0.29, Color("ffd84a"))
		kit.text(Vector3(0, 0.8, side * 0.056), "Rp", 0.34, Color("b06f0c"), Vector3(0, 0.0 if side > 0.0 else PI, 0))
