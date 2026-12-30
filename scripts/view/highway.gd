class_name Highway
## The jammed main road. Oncoming cars stand still behind a divider on the
## left; shophouses line the pavement on the right.

const SLAB := Scenery.SLAB
const FRONT := 5.6
const FAR_FRONT := 10.4

const SHOPS := ["TOKO MAJU JAYA", "NASI PADANG", "APOTEK", "KONTER PULSA", "FOTOKOPI", "BAKMI JAWA", "TOKO EMAS", "LAUNDRY KILOAN", "SERVIS AC", "TOKO BANGUNAN"]
const BOARDS := [Color("d8332c"), Color("f6c62f"), Color("2f8a4a"), Color("2f6fc0"), Color("e86a2c"), Color("7a4a9c")]
const WALLS := [Color("f0e4c8"), Color("cfdde0"), Color("f2cfae"), Color("d8e0b8"), Color("e8c4bc")]
const BANNERS := {4: "PASAR MURAH MINGGU INI", 22: "HATI-HATI  RAWAN MACET"}
const SIGN := 12
const BRIDGE := 17
const ASPHALT := Color("66676d")


## One 5 m slab, centred on its middle.
static func slab(index: int) -> MeshKit:
	var kit := MeshKit.new()
	kit.light = true
	_road(kit)
	_divider(kit, index)
	_oncoming(kit, index)
	_pavement(kit, index)
	_shophouse(kit, FRONT, 1.0, index * 3 + 1)
	_shophouse(kit, FAR_FRONT, -1.0, index * 5 + 2)
	if index == SIGN:
		_road_sign(kit)
	elif index == BRIDGE:
		_footbridge(kit)
	elif BANNERS.has(index):
		Scenery._banner(kit, BANNERS[index])
	return kit


static func _road(kit: MeshKit) -> void:
	kit.surface = MeshKit.ASPHALT
	kit.ground = true
	kit.box(Vector3(0, -0.1, 0), Vector3(6.4, 0.2, SLAB), ASPHALT)
	kit.box(Vector3(-6.4, -0.1, 0), Vector3(4.6, 0.2, SLAB), ASPHALT)
	kit.surface = MeshKit.PLAIN
	for x: float in [-1.0, 1.0]:
		kit.box(Vector3(x, 0.0, 0), Vector3(0.13, 0.03, 2.6), Color("f2f0e8"))
	kit.box(Vector3(-3.02, 0.0, 0), Vector3(0.1, 0.03, SLAB), Color("f2c83a"))
	kit.box(Vector3(3.02, 0.0, 0), Vector3(0.1, 0.03, SLAB), Color("f2c83a"))
	kit.box(Vector3(-6.4, 0.0, 0), Vector3(0.12, 0.03, 2.6), Color("f2f0e8"))
	kit.ground = false


## Black and white kerb, plants, and a street lamp now and then.
static func _divider(kit: MeshKit, index: int) -> void:
	for i in 5:
		kit.box(Vector3(-3.65, 0.13, i - 2.0), Vector3(0.9, 0.3, 1.0), Color("f4f2ea") if i % 2 == 0 else Color("2b2b30"))
	kit.box(Vector3(-3.65, 0.3, 0), Vector3(0.62, 0.06, SLAB), Color("7a5a3c"))
	for i in 5:
		kit.leaf(Vector3(-3.65, 0.55, i - 2.0), Vector3(0.3, 0.34, 0.42), Scenery.LEAF.lightened(0.1 * (i % 2)))
		if i % 2 == 0:
			for bud in 2:
				kit.leaf(Vector3(-3.5 - bud * 0.14, 0.86, i - 2.2 + bud * 0.2), Vector3(0.07, 0.07, 0.07), Color("e8436a"))
	if Scenery.has_lamp(index):
		var top := Vector3(-3.65, Scenery.LAMP.y + 0.15, Scenery.LAMP.z)
		kit.tube(Vector3(-3.65, 0.3, Scenery.LAMP.z), top, 0.09, 0.06, Scenery.CONCRETE)
		for x: float in [Scenery.LAMP.x, -7.3 - Scenery.LAMP.x]:
			kit.tube(top, Vector3(x, top.y, top.z), 0.05, 0.04, Scenery.CONCRETE)
			Scenery.lamp_head(kit, x)
	elif index % 4 == 2:
		# A row of party-coloured pennants, as at every big event.
		kit.tube(Vector3(-3.65, 0.3, 0), Vector3(-3.65, 4.6, 0), 0.035, 0.03, Scenery.BAMBOO)
		kit.hull([Vector2(-0.02, 1.4), Vector2(-0.02, 4.4), Vector2(-0.7, 4.0), Vector2(-0.45, 2.2)], -3.65, 0.03, 0.005, Scenery.FLAGS[index % Scenery.FLAGS.size()])


## Traffic the other way, nose to tail. Nothing moves today.
static func _oncoming(kit: MeshKit, index: int) -> void:
	for lane in 2:
		var x := -5.25 - lane * 2.15
		var pick := (index * 7 + lane * 4) % 9
		# Turned round, so its nose points at us.
		kit.place = Transform3D(Basis(Vector3.UP, PI), Vector3(x, 0, -2.25))
		match pick:
			0, 5:
				ObstacleModels.angkot(kit, [Color("2f9e58"), Color("e07a2c")][pick % 2], "09")
			1, 6:
				ObstacleModels.car(kit, [Color("f2f2ee"), Color("2f5fa8")][pick % 2])
			2:
				ObstacleModels.pickup_truck(kit)
			3, 7:
				ObstacleModels.car(kit, [Color("8f2f2a"), Color("50565e")][pick % 2])
			_:
				kit.place = Transform3D()
				for i in 2:
					_rider(kit, Vector3(x + 0.5 - i * 0.9, 0, 0.9 - i * 1.6), index + i)
	kit.place = Transform3D()


## A moped rider seen from the front, helmet and all.
static func _rider(kit: MeshKit, at: Vector3, number: int) -> void:
	var color: Color = BOARDS[number % BOARDS.size()]
	for wheel: float in [-0.6, 0.6]:
		kit.ring(at + Vector3(0, 0.28, wheel), 0.28, 0.08, ObstacleModels.DARK)
	kit.box(at + Vector3(0, 0.55, -0.1), Vector3(0.24, 0.34, 1.0), color)
	kit.box(at + Vector3(0, 0.75, 0.45), Vector3(0.36, 0.6, 0.12), color, Vector3(0.3, 0, 0))
	kit.box(at + Vector3(0, 1.08, 0.42), Vector3(0.62, 0.05, 0.05), ObstacleModels.DARK)
	kit.lit(1.0).leaf(at + Vector3(0, 0.98, 0.52), Vector3(0.12, 0.12, 0.06), Color("fff4cf"))
	kit.halo(at + Vector3(0, 0.98, 0.6), 0.9, Color("a89468"))
	kit.hull([Vector2(at.z - 0.35, 0.8), Vector2(at.z - 0.3, 1.38), Vector2(at.z - 0.02, 1.38), Vector2(at.z + 0.05, 0.8)], at.x, 0.44, 0.08, BOARDS[(number + 2) % BOARDS.size()].darkened(0.1))
	for side: float in [-1.0, 1.0]:
		kit.tube(at + Vector3(side * 0.22, 1.28, -0.12), at + Vector3(side * 0.28, 1.1, 0.38), 0.065, 0.05, Color("b87f55"))
		kit.tube(at + Vector3(side * 0.16, 0.8, 0.0), at + Vector3(side * 0.17, 0.35, 0.25), 0.075, 0.06, Color("3f5470"))
	kit.leaf(at + Vector3(0, 1.6, -0.14), Vector3(0.21, 0.23, 0.23), BOARDS[(number + 4) % BOARDS.size()])
	kit.leaf(at + Vector3(0, 1.57, 0.02), Vector3(0.15, 0.11, 0.08), Color("b87f55"))


static func _pavement(kit: MeshKit, index: int, is_used := true) -> void:
	for i in 5:
		kit.box(Vector3(3.3, 0.06, i - 2.0), Vector3(0.24, 0.24, 1.0), Color("d8d4c8") if i % 2 == 0 else Color("3a3a40"))
	kit.surface = MeshKit.PAVING
	kit.ground = true
	kit.box(Vector3(4.6, 0.03, 0), Vector3(2.4, 0.24, SLAB), Color("b98a72"))
	kit.box(Vector3(-9.6, 0.03, 0), Vector3(1.9, 0.24, SLAB), Color("b9a08c"))
	kit.ground = false
	kit.surface = MeshKit.PLAIN
	if not is_used:
		return
	match index % 6:
		0:
			_tree(kit, Vector3(4.15, 0.15, 0.6))
		1:
			_stall(kit, index)
		2:
			for i in 3:
				kit.place = Transform3D(Basis(Vector3.UP, 1.25), Vector3(4.3, 0.1, -1.4 + i * 1.1))
				_parked_moped(kit, BOARDS[(index + i) % BOARDS.size()])
			kit.place = Transform3D()
		3:
			_bus_stop(kit)
		4:
			_tree(kit, Vector3(4.15, 0.15, -1.0))
			for i in 2:
				var bin := Vector3(4.0, 0.15, 1.2 + i * 0.5)
				kit.tube(bin, bin + Vector3(0, 0.6, 0), 0.17, 0.21, [Color("2f8a4a"), Color("f6c62f")][i])
		5:
			# No stopping. Everyone stops here.
			kit.tube(Vector3(3.75, 0.1, 0.8), Vector3(3.75, 2.6, 0.8), 0.04, 0.04, Scenery.CONCRETE)
			kit.tube(Vector3(3.75, 2.7, 0.8), Vector3(3.75, 2.7, 0.84), 0.36, 0.36, Color("d8332c"))
			kit.tube(Vector3(3.75, 2.7, 0.84), Vector3(3.75, 2.7, 0.86), 0.29, 0.29, Color("fafafa"))
			kit.text(Vector3(3.75, 2.7, 0.87), "S", 0.42, ObstacleModels.DARK)
			kit.box(Vector3(3.75, 2.7, 0.88), Vector3(0.66, 0.07, 0.01), Color("d8332c"), Vector3(0, 0, -0.8))
			_stall(kit, index)


static func _tree(kit: MeshKit, at: Vector3) -> void:
	kit.box(at, Vector3(0.9, 0.16, 0.9), Scenery.CONCRETE)
	kit.tube(at, at + Vector3(0.1, 2.7, 0), 0.14, 0.09, Scenery.WOOD)
	for i in 7:
		var turn := TAU * i / 7.0
		var out := Vector3(sin(turn) * 0.42, 3.2 + 0.35 * (i % 3), cos(turn) * 0.75)
		kit.leaf(at + out + Vector3(0.35, 0, 0), Vector3(0.55, 0.5, 0.75), Scenery.LEAF.lightened(0.09 * (i % 3)))


## A tarpaulin stall with stools.
static func _stall(kit: MeshKit, index: int) -> void:
	var color: Color = BOARDS[(index + 3) % BOARDS.size()]
	kit.box(Vector3(4.6, 0.6, -0.4), Vector3(0.8, 0.9, 2.0), Color("e8dcc0"))
	kit.lit(0.6).text(Vector3(4.18, 0.62, -0.4), "ES CENDOL", 0.34, Color("2f8a4a"), Vector3(0, -PI / 2.0, 0))
	for z: float in [-1.6, 0.8]:
		kit.tube(Vector3(4.05, 0.1, z), Vector3(4.05, 2.2, z), 0.035, 0.035, Scenery.BAMBOO)
	kit.lit(1.0).leaf(Vector3(4.3, 2.15, -0.4), Vector3(0.08, 0.1, 0.08), Color("fff0c8"))
	kit.halo(Vector3(4.3, 2.15, -0.4), 1.0, Color("a8803c"))
	kit.lit(0.25).box(Vector3(4.6, 2.4, -0.4), Vector3(1.6, 0.05, 2.7), color, Vector3(0, 0, 0.25))
	for i in 4:
		kit.tube(Vector3(4.5, 1.05, -1.1 + i * 0.42), Vector3(4.5, 1.4, -1.1 + i * 0.42), 0.12, 0.12, [Color("8cc558"), Color("f2b0c4"), Color("fff6e4"), Color("a8562c")][i])
	for i in 2:
		kit.tube(Vector3(3.8, 0.12, -0.9 + i * 0.7), Vector3(3.8, 0.5, -0.9 + i * 0.7), 0.17, 0.13, Color("2f6fc0"))


static func _parked_moped(kit: MeshKit, color: Color) -> void:
	for wheel: float in [-0.6, 0.6]:
		kit.ring(Vector3(0, 0.28, wheel), 0.28, 0.08, ObstacleModels.DARK)
	kit.box(Vector3(0, 0.52, 0.1), Vector3(0.2, 0.3, 1.0), color)
	kit.box(Vector3(0, 0.74, 0.25), Vector3(0.24, 0.1, 0.75), ObstacleModels.DARK)
	kit.box(Vector3(0, 0.7, -0.45), Vector3(0.28, 0.65, 0.1), color, Vector3(-0.3, 0, 0))
	kit.box(Vector3(0, 1.05, -0.42), Vector3(0.58, 0.05, 0.05), ObstacleModels.DARK)


static func _bus_stop(kit: MeshKit) -> void:
	for z: float in [-1.7, 1.7]:
		kit.tube(Vector3(4.9, 0.1, z), Vector3(4.9, 2.6, z), 0.05, 0.05, Color("2f6fc0"))
	kit.box(Vector3(4.55, 2.65, 0), Vector3(1.5, 0.1, 4.0), Color("2f6fc0"), Vector3(0, 0, 0.08))
	kit.lit(0.7).box(Vector3(4.95, 1.5, 0), Vector3(0.05, 1.2, 3.3), Color("9fd8ea"))
	kit.box(Vector3(4.6, 0.6, 0), Vector3(0.45, 0.07, 3.0), Scenery.CONCRETE)
	for z: float in [-1.2, 1.2]:
		kit.box(Vector3(4.6, 0.35, z), Vector3(0.35, 0.45, 0.08), Scenery.CONCRETE)
	kit.lit(0.8).box(Vector3(4.3, 2.95, 1.95), Vector3(1.6, 0.42, 0.06), Color("2f7fe0"))
	kit.lit(1.0).text(Vector3(4.3, 2.95, 1.99), "HALTE PASAR", 0.24, Color.WHITE)


static func _shophouse(kit: MeshKit, front: float, side: float, number: int) -> void:
	var floors := 2 + (number / 2) % 2
	var height := 1.0 + floors * 2.9
	var wall: Color = WALLS[number % WALLS.size()]
	var board: Color = BOARDS[(number * 5) % BOARDS.size()]
	var letters := ObstacleModels.DARK if board == Color("f6c62f") else Color("fffaf0")
	var face := Vector3(0, -side * PI / 2.0, 0)
	var x := func(away: float) -> float: return side * (front - away)
	kit.surface = MeshKit.WALL
	kit.box(Vector3(side * (front + 2.0), height / 2.0, 0), Vector3(4.0, height, 4.98), wall)
	kit.surface = MeshKit.PLAIN
	kit.box(Vector3(side * (front + 2.0), height + 0.1, 0), Vector3(4.2, 0.2, 5.0), wall.darkened(0.2))
	# Rolling shutter, half open on some shops.
	var open := number % 3 != 0
	kit.lit(0.85 if open else 0.0).box(Vector3(x.call(0.01), 1.35, 0), Vector3(0.06, 2.5, 4.3), [Color("ffd79a"), Color("dff0ff")][number % 2] if open else Color("8a9598"))
	# The far side needs less detail.
	for i in (3 if open or side < 0.0 else 8):
		kit.box(Vector3(x.call(0.05), 2.5 - i * 0.29, 0), Vector3(0.05, 0.2, 4.3), Color("a8b2b4"))
	if open and side > 0.0:
		for i in 4:
			kit.box(Vector3(x.call(0.12), 0.55, -1.6 + i * 1.05), Vector3(0.3, 0.75, 0.85), BOARDS[(number + i) % BOARDS.size()].lightened(0.15))
	# Most boards are light boxes; a few have broken down.
	var shine := 0.0 if number % 7 == 3 else 0.8
	kit.lit(shine).box(Vector3(x.call(0.16), 3.25, 0), Vector3(0.24, 0.95, 4.7), board)
	var words: String = SHOPS[number % SHOPS.size()]
	kit.lit(shine).text(Vector3(x.call(0.29), 3.25, 0), words, minf(0.72, 7.4 / words.length()), letters, face)
	if shine > 0.0:
		kit.halo(Vector3(x.call(0.5), 3.25, 0), 2.8, board * 0.28)
	if side > 0.0 and number % 2 == 0:
		# A board that sticks out, so riders can read it.
		kit.lit(0.9).box(Vector3(front - 0.95, 4.9, 1.6), Vector3(1.7, 0.75, 0.1), board)
		kit.halo(Vector3(front - 0.95, 4.9, 1.6), 1.9, board * 0.42)
		Scenery._both_sides(kit, Vector3(front - 0.95, 4.9, 1.6), words, minf(0.4, 2.9 / words.length()), letters)
	for level in range(1, floors):
		var y := 1.0 + level * 2.9 + 1.55
		for i in 3:
			kit.box(Vector3(x.call(0.02), y, -1.5 + i * 1.5), Vector3(0.08, 1.35, 1.05), wall.darkened(0.3))
			var is_lit := (number * 5 + level * 3 + i * 7) % 5 < 2
			kit.lit(0.7 if is_lit else 0.0).box(Vector3(x.call(0.05), y, -1.5 + i * 1.5), Vector3(0.08, 1.15, 0.85), [Scenery.LAMPLIGHT, Color("cfe6f4")][i % 2] if is_lit else Color("2c3a45"))
		if side > 0.0:
			kit.box(Vector3(x.call(0.25), y - 0.95, 1.5), Vector3(0.4, 0.4, 0.7), Color("e4e6e4"))
	if number % 3 == 1:
		kit.tube(Vector3(side * (front + 1.6), height, 0.8), Vector3(side * (front + 1.6), height + 1.3, 0.8), 0.6, 0.6, Color("e8842c"))


static func _road_sign(kit: MeshKit) -> void:
	for side: float in [-1.0, 1.0]:
		kit.tube(Vector3(side * 3.6, 0, 0), Vector3(side * 3.6, 7.9, 0), 0.12, 0.1, CHROME_POST)
	kit.tube(Vector3(-3.6, 7.8, 0), Vector3(3.6, 7.8, 0), 0.09, 0.09, CHROME_POST)
	kit.box(Vector3(0, 6.95, 0.1), Vector3(5.4, 1.7, 0.08), Color("fafafa"))
	kit.lit(0.35).box(Vector3(0, 6.95, 0.12), Vector3(5.24, 1.54, 0.08), Color("1f7a48"))
	kit.lit(0.9).text(Vector3(0, 7.32, 0.17), "PASAR INDUK    2 KM", 0.46, Color.WHITE)
	kit.lit(0.9).text(Vector3(0, 6.6, 0.17), "RUMAH BEJO    MASIH JAUH", 0.38, Color("ffe07a"))


const CHROME_POST := Color("a9b0b4")


static func _footbridge(kit: MeshKit) -> void:
	kit.box(Vector3(-3.0, 6.2, 0), Vector3(16.0, 0.3, 2.0), Scenery.CONCRETE)
	for x: float in [-3.65, 4.1]:
		kit.box(Vector3(x, 3.0, 0), Vector3(0.5, 6.2, 0.9), Scenery.CONCRETE.darkened(0.1))
	for z: float in [-0.95, 0.95]:
		kit.box(Vector3(-3.0, 7.3, z), Vector3(16.0, 0.08, 0.08), Color("2f6fc0"))
		for i in 17:
			kit.box(Vector3(-10.8 + i, 6.8, z), Vector3(0.06, 1.0, 0.06), Color("2f6fc0"))
	kit.lit(0.6).box(Vector3(0, 6.85, 1.02), Vector3(5.6, 0.95, 0.05), Color("f6c62f"))
	kit.text(Vector3(0, 6.85, 1.06), "SABAR, SEMUA JUGA MACET", 0.42, ObstacleModels.DARK)
