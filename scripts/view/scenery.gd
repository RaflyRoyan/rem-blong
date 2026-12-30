class_name Scenery
## The village alley: paving, houses and everything beside and above it.
## Side is -1 for left and 1 for right.

const SLAB := 5.0
const ROAD_EDGE := 3.2
## How far the house fronts stand from the middle of the road.
const FRONT := 4.15
## Nothing over the road hangs lower than this, so the camera passes under.
const CLEAR_HEIGHT := 5.9
const LAMP := Vector3(-2.6, 6.3, 2.45)
const LAMPLIGHT := Color("ffc46a")

## Main wall, lower wall, and woodwork of each house.
const PAINT := [
	[Color("3fae9c"), Color("b8433a"), Color("f4ead0")],
	[Color("f2a33c"), Color("2f5fa8"), Color("2f5fa8")],
	[Color("86b84a"), Color("c14f3c"), Color("d9472f")],
	[Color("8d6cc0"), Color("e6d9b8"), Color("f0b93a")],
	[Color("f3dc8a"), Color("3f8f7a"), Color("2f7a68")],
	[Color("e27a8c"), Color("7a4a8c"), Color("fff3dc")],
	[Color("4f9bd0"), Color("f0e3c4"), Color("e2572f")],
	[Color("f4ecd8"), Color("4a9a5a"), Color("3a7a48")],
]
const FLAGS := [Color("e23b36"), Color("f6c233"), Color("2f7fd0"), Color("3aa655"), Color("e86a9c"), Color("fff6e4")]
const CLOTHES := [Color("e5575a"), Color("f6f3ea"), Color("4a90c8"), Color("f3b63f"), Color("7bb274")]
const CLAY := Color("c9603c")
const WOOD := Color("8a5f3b")
const BAMBOO := Color("d0a958")
const LEAF := Color("56a044")
const CONCRETE := Color("b9b4a6")
const DARK := Color("2f2f33")

## What stands on each slab, from the first slab onwards.
const LEFT: Array[String] = ["house", "warung", "tall", "house", "ronda", "garden", "house", "laundry", "tall", "house", "cart", "house", "garden", "tall", "bengkel"]
const RIGHT: Array[String] = ["tall", "house", "garden", "house", "house", "warung", "tall", "house", "bengkel", "garden", "house", "tall", "laundry", "house", "house"]
const SHOPS := ["WARUNG BU SRI", "WARUNG BAROKAH", "WARUNG MBAK YUL", "WARUNG POJOK"]
const BANNERS := {8: "KERJA BAKTI MINGGU PAGI", 17: "NGEBUT BENJOL!", 25: "LOMBA 17 AGUSTUS RT 05"}
const GATE := 5


## One 5 m slab of the alley, centred on its middle.
static func gang(index: int) -> MeshKit:
	var kit := MeshKit.new()
	kit.light = true
	_road(kit)
	for side: float in [-1.0, 1.0]:
		_verge(kit, side, index)
		var number := index * 2 + (0 if side < 0.0 else 5)
		var plan := LEFT if side < 0.0 else RIGHT
		match plan[index % plan.size()]:
			"house":
				_house(kit, side, number, 3.0)
			"tall":
				_house(kit, side, number, 5.4)
			"warung":
				_warung(kit, side, number)
			"ronda":
				_ronda(kit, side)
			"garden":
				_garden(kit, side, index)
			"laundry":
				_laundry(kit, side, index)
			"cart":
				_cart(kit, side)
			"bengkel":
				_bengkel(kit, side)
	_cables(kit, index)
	if index == GATE:
		_gate(kit)
	elif BANNERS.has(index):
		_banner(kit, BANNERS[index])
	elif index % 2 == 0:
		_flags(kit, index)
	return kit


static func _road(kit: MeshKit) -> void:
	kit.surface = MeshKit.PAVING
	kit.ground = true
	# Red blocks mark where the lanes meet.
	var cuts := [-ROAD_EDGE, -1.125, -0.875, 0.875, 1.125, ROAD_EDGE]
	for i in cuts.size() - 1:
		kit.box(Vector3((cuts[i] + cuts[i + 1]) / 2.0, -0.1, 0), Vector3(cuts[i + 1] - cuts[i], 0.2, SLAB),
				Color("cf7a5c") if i % 2 == 1 else Color("a9a69e"))
	kit.ground = false
	kit.surface = MeshKit.PLAIN


## The gutter with its covers, and the strip of ground before the houses.
static func _verge(kit: MeshKit, side: float, index: int) -> void:
	kit.box(Vector3(side * 3.27, -0.04, 0), Vector3(0.14, 0.2, SLAB), CONCRETE)
	kit.box(Vector3(side * 3.45, -0.2, 0), Vector3(0.24, 0.1, SLAB), Color("4a5148"))
	kit.box(Vector3(side * 3.62, -0.04, 0), Vector3(0.12, 0.2, SLAB), CONCRETE.darkened(0.08))
	kit.box(Vector3(side * 3.45, 0.05, 1.1), Vector3(0.5, 0.07, 1.2), CONCRETE.lightened(0.1))
	kit.surface = MeshKit.EARTH
	kit.box(Vector3(side * 6.8, -0.06, 0), Vector3(6.3, 0.2, SLAB), Color("b89a68"))
	kit.surface = MeshKit.PLAIN
	for i in 5:
		var z := -2.3 + i * 0.95 + 0.3 * sin(index * 3.1 + i * 2.0)
		for turn in 3:
			kit.leaf(Vector3(side * 3.72, 0.14, z), Vector3(0.025, 0.17, 0.05), LEAF.lightened(0.1 * turn), Vector3(0.5 * (turn - 1), turn, 0.3 * (turn - 1)))


## Street lamps stand on these slabs. The light itself is in night.gdshaderinc.
static func has_lamp(index: int) -> bool:
	return index % 3 == 0


## The bulb of a street lamp, hanging where the shader expects it.
static func lamp_head(kit: MeshKit, x := LAMP.x) -> void:
	kit.box(Vector3(x, LAMP.y + 0.12, LAMP.z), Vector3(0.62, 0.12, 0.3), CONCRETE.darkened(0.4))
	kit.lit(1.0).box(Vector3(x, LAMP.y + 0.03, LAMP.z), Vector3(0.5, 0.08, 0.22), Color("ffd9a0"))
	kit.halo(Vector3(x, LAMP.y - 0.05, LAMP.z), 1.9, Color("e8903c"))


## Lettering on the front and the back of a thin board.
static func _both_sides(kit: MeshKit, center: Vector3, words: String, size: float, color: Color) -> void:
	for turn: float in [0.0, PI]:
		kit.lit(0.9).text(center + Vector3(0, 0, 0.06 * cos(turn)), words, size, color, Vector3(0, turn, 0))


## A bare bulb under an awning.
static func _bulb(kit: MeshKit, side: float, y: float, z: float) -> void:
	kit.lit(1.0).leaf(_out(side, 0.5, y, z), Vector3(0.07, 0.09, 0.07), Color("ffdf9a"))
	kit.halo(_out(side, 0.5, y, z), 0.75, Color("c0742c"))


## A spot this far in front of a house, towards the road.
static func _out(side: float, away: float, y: float, z: float) -> Vector3:
	return Vector3(side * (FRONT - away), y, z)


## The turn that makes lettering face the road.
static func _facing(side: float) -> Vector3:
	return Vector3(0, -side * PI / 2.0, 0)


static func _shell(kit: MeshKit, side: float, number: int, height: float) -> void:
	var paint: Array = PAINT[number % PAINT.size()]
	kit.surface = MeshKit.WALL
	kit.box(Vector3(side * 5.8, height / 2.0, 0), Vector3(3.3, height, 4.94), paint[0])
	kit.box(Vector3(side * 5.79, 0.45, 0), Vector3(3.36, 0.9, 4.97), paint[1])
	kit.surface = MeshKit.TILES
	kit.roof(Vector3(side * 5.8, height + 0.7, 0), Vector3(4.5, 1.4, 5.0), CLAY.lerp(Color("9c4a34"), (number % 3) * 0.4))
	kit.surface = MeshKit.PLAIN
	kit.box(_out(side, 0.5, height + 0.0, 0), Vector3(0.06, 0.16, 5.0), paint[2])
	kit.tube(Vector3(side * 5.8, height + 1.4, -2.5), Vector3(side * 5.8, height + 1.4, 2.5), 0.1, 0.1, CLAY.darkened(0.2))


static func _house(kit: MeshKit, side: float, number: int, height: float) -> void:
	var paint: Array = PAINT[number % PAINT.size()]
	var trim: Color = paint[2]
	_shell(kit, side, number, height)
	# Door with a step and a vent above it.
	kit.box(_out(side, 0.25, 0.1, 1.1), Vector3(0.6, 0.16, 1.3), Color("c65b45"))
	kit.box(_out(side, 0.02, 1.18, 1.1), Vector3(0.1, 2.1, 1.1), trim)
	for leaf in 2:
		kit.box(_out(side, 0.06, 1.13, 0.87 + leaf * 0.46), Vector3(0.08, 1.9, 0.42), trim.darkened(0.28))
		kit.box(_out(side, 0.09, 1.45, 0.87 + leaf * 0.46), Vector3(0.06, 0.9, 0.26), trim.darkened(0.12))
	_window(kit, side, 1.55, -1.0, trim, number % 3 != 1)
	if number % 2 == 0:
		_bulb(kit, side, 2.3, 0.4)
	_awning(kit, side, 2.72, -0.05, 4.5, [Color("8fa8a4"), Color("b86a4a"), Color("5f8f86")][number % 3])
	if height > 4.0:
		_window(kit, side, 4.3, -1.1, trim, number % 4 == 0)
		_window(kit, side, 4.3, 1.1, trim, number % 5 < 2)
	match number % 6:
		0:
			_gallons(kit, side, -2.1)
			_pot(kit, side, 0.1, number)
		1:
			_motorbike(kit, side, -1.0, trim)
		2:
			_pot(kit, side, -0.3, number)
			_pot(kit, side, -1.0, number + 1)
			_pot(kit, side, -1.7, number + 2)
		3:
			_bench(kit, side, -1.0)
			_birdcage(kit, side, 0.1)
		4:
			_banana(kit, _out(side, 0.1, 0, -2.0), 0.72)
			_gas(kit, side, 0.15)
		5:
			_pot(kit, side, -0.2, number)
			_chicken(kit, _out(side, 0.35, 0.05, -1.2))
	if number % 4 == 1:
		# An old television aerial.
		var foot := Vector3(side * 5.2, height + 1.0, -1.4)
		kit.tube(foot, foot + Vector3(0, 2.2, 0), 0.03, 0.03, CONCRETE)
		for i in 4:
			kit.box(foot + Vector3(0, 2.15, -0.3 + i * 0.2), Vector3(0.9 - i * 0.15, 0.03, 0.03), CONCRETE)
		kit.box(foot + Vector3(0, 2.15, 0), Vector3(0.03, 0.03, 0.8), CONCRETE)


static func _window(kit: MeshKit, side: float, y: float, z: float, trim: Color, is_lit: bool) -> void:
	kit.box(_out(side, 0.03, y, z), Vector3(0.1, 1.2, 1.2), trim)
	kit.lit(0.8 if is_lit else 0.0).box(_out(side, 0.06, y, z), Vector3(0.08, 1.0, 1.0), LAMPLIGHT if is_lit else Color("3a4a55"))
	kit.box(_out(side, 0.08, y, z), Vector3(0.08, 1.0, 0.07), trim)
	kit.box(_out(side, 0.08, y + 0.2, z), Vector3(0.08, 0.06, 1.0), trim)
	kit.box(_out(side, 0.1, y - 0.65, z), Vector3(0.24, 0.08, 1.35), trim.lightened(0.2))
	for hinge: float in [-1.0, 1.0]:
		kit.box(_out(side, 0.14, y, z + hinge * 0.76), Vector3(0.24, 1.1, 0.34), trim.darkened(0.12), Vector3(0, side * hinge * 0.5, 0))


## An iron sheet on bamboo posts.
static func _awning(kit: MeshKit, side: float, y: float, z: float, long: float, color: Color) -> void:
	kit.surface = MeshKit.IRON
	kit.box(_out(side, 0.45, y - 0.12, z), Vector3(1.05, 0.04, long), color, Vector3(0, 0, side * -0.28))
	kit.surface = MeshKit.PLAIN
	for end: float in [-1.0, 1.0]:
		kit.tube(_out(side, 0.82, 0.0, z + end * (long / 2.0 - 0.15)), _out(side, 0.82, y - 0.24, z + end * (long / 2.0 - 0.15)), 0.045, 0.04, BAMBOO)
	kit.tube(_out(side, 0.82, y - 0.27, z - long / 2.0), _out(side, 0.82, y - 0.27, z + long / 2.0), 0.035, 0.035, BAMBOO)


static func _warung(kit: MeshKit, side: float, number: int) -> void:
	_shell(kit, side, number, 3.0)
	kit.lit(0.6).box(_out(side, 0.04, 1.65, 0), Vector3(0.06, 1.4, 3.9), Color("d08a48"))
	_bulb(kit, side, 2.35, -0.9)
	_bulb(kit, side, 2.35, 0.9)
	kit.surface = MeshKit.BAMBOO
	kit.box(_out(side, 0.25, 0.5, 0), Vector3(0.5, 0.9, 4.1), BAMBOO)
	kit.surface = MeshKit.PLAIN
	kit.box(_out(side, 0.27, 0.98, 0), Vector3(0.62, 0.07, 4.2), WOOD)
	for i in 7:
		var color: Color = CLOTHES[i % CLOTHES.size()]
		var at := _out(side, 0.33, 1.02, -1.75 + i * 0.5)
		kit.tube(at, at + Vector3(0, 0.27, 0), 0.12, 0.12, Color("d6e6e0").lerp(color, 0.55))
		kit.tube(at + Vector3(0, 0.27, 0), at + Vector3(0, 0.33, 0), 0.125, 0.125, FLAGS[i % 3])
	# Strips of sachets, and bananas hanging from the beam.
	for i in 9:
		for row in 3:
			kit.box(_out(side, 0.3, 2.1 - row * 0.19, -1.9 + i * 0.36), Vector3(0.02, 0.17, 0.2), FLAGS[(i + row / 2) % FLAGS.size()])
	for i in 6:
		kit.leaf(_out(side, 0.45, 1.95 - (i % 2) * 0.1, 1.45 + i * 0.09), Vector3(0.05, 0.16, 0.05), Color("f2cf3a"), Vector3(0.3 * (i % 3 - 1), 0, 0.3))
	_awning(kit, side, 2.8, 0, 4.7, Color("d2553c"))
	var name: String = SHOPS[number % SHOPS.size()]
	kit.lit(0.55).box(_out(side, 0.55, 3.25, 0), Vector3(0.06, 0.62, 4.0), Color("f6d23c"))
	kit.text(_out(side, 0.6, 3.25, 0), name, 0.5, Color("c22f2a"), _facing(side))
	# The same name on a board that riders can read.
	kit.lit(0.8).box(_out(side, 0.2, 3.95, 2.42), Vector3(1.6, 0.56, 0.06), Color("d8322c"))
	kit.halo(_out(side, 0.2, 3.95, 2.42), 1.7, Color("701410"))
	_both_sides(kit, _out(side, 0.2, 3.95, 2.42), "KOPI & ES TEH", 0.21, Color("fff3d0"))
	kit.box(_out(side, 0.62, 0.42, -2.2), Vector3(0.3, 0.06, 0.6), Color("2f7fd0"))


## The night watch hut, with its wooden slit drum.
static func _ronda(kit: MeshKit, side: float) -> void:
	kit.surface = MeshKit.BRICK
	kit.box(Vector3(side * 7.0, 1.1, 0), Vector3(0.3, 2.2, 5.0), Color("b4583c"))
	kit.surface = MeshKit.BAMBOO
	kit.box(Vector3(side * 5.9, 1.35, 0), Vector3(0.08, 1.9, 3.4), BAMBOO)
	for end: float in [-1.0, 1.0]:
		kit.box(Vector3(side * 5.0, 0.95, end * 1.7), Vector3(1.8, 0.8, 0.08), BAMBOO)
	kit.surface = MeshKit.PLAIN
	kit.box(Vector3(side * 5.0, 0.5, 0), Vector3(1.9, 0.12, 3.5), WOOD.lightened(0.15))
	for end: float in [-1.0, 1.0]:
		for x: float in [4.15, 5.85]:
			kit.tube(Vector3(side * x, 0, end * 1.7), Vector3(side * x, 2.6, end * 1.7), 0.06, 0.06, BAMBOO)
	kit.surface = MeshKit.TILES
	kit.roof(Vector3(side * 5.0, 3.05, 0), Vector3(2.8, 0.95, 4.3), CLAY)
	kit.surface = MeshKit.PLAIN
	kit.tube(_out(side, 0.0, 1.5, -1.2), _out(side, 0.0, 2.3, -1.2), 0.12, 0.12, WOOD.darkened(0.1))
	kit.box(_out(side, 0.12, 1.9, -1.2), Vector3(0.03, 0.5, 0.04), DARK)
	kit.box(_out(side, 0.1, 2.55, 0.2), Vector3(0.06, 0.42, 2.4), Color("2f7a48"))
	kit.text(_out(side, 0.14, 2.55, 0.2), "POS RONDA RT 05", 0.27, Color.WHITE, _facing(side))
	kit.lit(0.8).box(_out(side, 0.1, 3.3, 2.2), Vector3(1.5, 0.5, 0.05), Color("2f9a55"))
	_bulb(kit, side, 2.3, 0.6)
	kit.halo(_out(side, 0.1, 3.3, 2.2), 1.5, Color("104a24"))
	_both_sides(kit, _out(side, 0.1, 3.3, 2.2), "POS RONDA", 0.27, Color.WHITE)
	_national_flag(kit, _out(side, 0.3, 0, 2.2))
	kit.box(Vector3(side * 5.0, 0.62, 0.6), Vector3(0.7, 0.06, 0.7), Color("e8dcc0"))
	kit.tube(Vector3(side * 4.8, 0.65, 0.4), Vector3(side * 4.8, 0.78, 0.4), 0.05, 0.06, Color("3a2418"))


static func _garden(kit: MeshKit, side: float, index: int) -> void:
	kit.surface = MeshKit.BRICK
	kit.box(Vector3(side * 4.5, 0.6, 0), Vector3(0.2, 1.2, 4.96), Color("b4583c"))
	kit.surface = MeshKit.WALL
	kit.box(Vector3(side * 7.4, 1.7, 0), Vector3(2.0, 3.4, 4.9), PAINT[(index + 4) % PAINT.size()][0])
	kit.surface = MeshKit.TILES
	kit.roof(Vector3(side * 7.4, 3.95, 0), Vector3(3.0, 1.1, 5.0), CLAY)
	kit.surface = MeshKit.PLAIN
	kit.box(Vector3(side * 4.5, 1.24, 0), Vector3(0.3, 0.08, 5.0), CONCRETE)
	_banana(kit, Vector3(side * 5.3, 0, -1.3), 1.25)
	_banana(kit, Vector3(side * 5.7, 0, 0.4), 1.0)
	if index % 2 == 0:
		_coconut(kit, Vector3(side * 6.0, 0, 1.6))
	for i in 3:
		_pot(kit, side, -1.7 + i * 0.8, index + i)
	kit.box(Vector3(side * 4.37, 0.75, 1.5), Vector3(0.04, 0.5, 1.5), Color("f6f0dc"))
	kit.text(Vector3(side * 4.34, 0.83, 1.5), "DILARANG", 0.2, Color("c22f2a"), _facing(side))
	kit.text(Vector3(side * 4.34, 0.63, 1.5), "BUANG SAMPAH", 0.17, Color("c22f2a"), _facing(side))


static func _laundry(kit: MeshKit, side: float, index: int) -> void:
	var paint: Array = PAINT[(index + 3) % PAINT.size()]
	kit.surface = MeshKit.WALL
	kit.box(Vector3(side * 6.6, 1.5, 0), Vector3(1.8, 3.0, 4.94), paint[0])
	kit.box(Vector3(side * 6.59, 0.45, 0), Vector3(1.86, 0.9, 4.97), paint[1])
	kit.surface = MeshKit.TILES
	kit.roof(Vector3(side * 6.6, 3.6, 0), Vector3(3.0, 1.2, 5.0), CLAY)
	kit.surface = MeshKit.PLAIN
	for row in 2:
		var x := side * (4.2 + row * 0.8)
		var high := 1.9 + row * 0.3
		for z: float in [-2.2, 2.2]:
			kit.tube(Vector3(x, 0, z), Vector3(x, high + 0.1, z), 0.045, 0.04, BAMBOO)
		kit.tube(Vector3(x, high, -2.2), Vector3(x, high, 2.2), 0.025, 0.025, BAMBOO)
		for i in 5:
			var color: Color = CLOTHES[(i + row * 2) % CLOTHES.size()]
			var z := -1.7 + i * 0.85
			if (i + row) % 3 == 0:
				# A checked sarong.
				kit.box(Vector3(x, high - 0.55, z), Vector3(0.05, 1.1, 0.7), Color("7d2338"))
				for stripe in 3:
					kit.box(Vector3(x, high - 0.25 - stripe * 0.3, z), Vector3(0.06, 0.05, 0.7), Color("e0b04a"))
					kit.box(Vector3(x, high - 0.55, z - 0.22 + stripe * 0.22), Vector3(0.06, 1.1, 0.04), Color("e0b04a"))
			else:
				kit.box(Vector3(x, high - 0.4, z), Vector3(0.05, 0.75, 0.44), color)
				kit.box(Vector3(x, high - 0.16, z), Vector3(0.05, 0.24, 0.74), color)
	_chicken(kit, _out(side, 0.25, 0.05, 0.3))
	_chicken(kit, _out(side, 0.15, 0.05, 1.0))


## A meatball seller's cart, parked in front of a wall.
static func _cart(kit: MeshKit, side: float) -> void:
	kit.surface = MeshKit.WALL
	kit.box(Vector3(side * 5.6, 1.1, 0), Vector3(0.25, 2.2, 4.98), Color("f0dcae"))
	kit.box(Vector3(side * 5.59, 0.3, 0), Vector3(0.3, 0.6, 5.0), Color("3f8f7a"))
	kit.surface = MeshKit.PLAIN
	kit.box(Vector3(side * 5.6, 2.22, 0), Vector3(0.4, 0.1, 5.0), CLAY)
	kit.text(Vector3(side * 5.45, 1.5, -1.5), "RT 05", 0.6, Color("c8402f"), _facing(side))
	_banana(kit, Vector3(side * 6.5, 0, -1.4), 1.3)
	_banana(kit, Vector3(side * 6.4, 0, 1.7), 1.15)
	var x := side * 4.35
	kit.box(Vector3(x, 0.8, 0.5), Vector3(0.8, 0.75, 1.7), Color("2f7fd0"))
	kit.box(Vector3(x, 1.2, 0.5), Vector3(0.9, 0.06, 1.85), WOOD)
	kit.lit(0.75).box(Vector3(x, 1.55, 0.95), Vector3(0.7, 0.65, 0.75), Color("ffd890"))
	kit.tube(Vector3(x, 1.2, 0.05), Vector3(x, 1.5, 0.05), 0.26, 0.26, Color("c9ced6"))
	for z: float in [-0.3, 1.3]:
		kit.tube(Vector3(x, 1.2, z), Vector3(x, 2.3, z), 0.03, 0.03, WOOD)
	kit.box(Vector3(x, 2.33, 0.5), Vector3(1.1, 0.08, 2.1), Color("d9472f"))
	kit.lit(0.7).box(Vector3(x, 2.1, 1.5), Vector3(1.0, 0.36, 0.05), Color("f6d23c"))
	kit.text(Vector3(x, 2.1, 1.54), "BAKSO", 0.3, Color("c22f2a"))
	kit.text(Vector3(x - side * 0.42, 0.85, 0.5), "BAKSO", 0.4, Color("f6d23c"), _facing(side))
	for edge: float in [-0.44, 0.44]:
		kit.ring(Vector3(x + edge, 0.36, 0.9), 0.36, 0.09, DARK)
	kit.box(Vector3(x, 0.22, -0.2), Vector3(0.6, 0.4, 0.08), WOOD)
	for i in 2:
		var stool := Vector3(side * 4.2, 0, -1.2 - i * 0.6)
		kit.tube(stool, stool + Vector3(0, 0.42, 0), 0.19, 0.14, [Color("d9472f"), Color("2f7fd0")][i])


## A tyre repair shop.
static func _bengkel(kit: MeshKit, side: float) -> void:
	_shell(kit, side, 6, 3.0)
	kit.lit(0.35).box(_out(side, 0.04, 1.2, 0.2), Vector3(0.06, 2.3, 3.4), Color("5a5f68"))
	_awning(kit, side, 2.75, 0, 4.6, Color("5f8f86"))
	for i in 3:
		kit.ring(_out(side, 0.12, 1.75, -1.0 + i * 0.85), 0.36, 0.1, DARK)
	for i in 4:
		kit.tube(_out(side, 0.4, 0.05 + i * 0.16, 1.9), _out(side, 0.4, 0.2 + i * 0.16, 1.9), 0.3, 0.3, DARK.lightened(0.06 * (i % 2)))
	kit.lit(0.75).box(_out(side, 0.2, 3.9, 2.42), Vector3(1.6, 0.6, 0.06), Color("fff3d0"))
	kit.halo(_out(side, 0.2, 3.9, 2.42), 1.5, Color("4a4238"))
	_both_sides(kit, _out(side, 0.2, 3.9, 2.42), "TAMBAL BAN", 0.26, Color("c22f2a"))
	kit.text(_out(side, 0.56, 3.05, 0), "TAMBAL BAN", 0.5, Color("fff3d0"), _facing(side))
	_motorbike(kit, side, -0.6, Color("c22f2a"))


static func _pot(kit: MeshKit, side: float, z: float, number: int) -> void:
	var at := _out(side, 0.32, 0.03, z)
	var pot: Color = [CLAY, Color("f4ead0"), Color("3f8fc0")][number % 3]
	kit.tube(at, at + Vector3(0, 0.3, 0), 0.13, 0.19, pot)
	if number % 2 == 0:
		for i in 7:
			var turn := TAU * i / 7.0
			kit.leaf(at + Vector3(sin(turn) * 0.13, 0.52, cos(turn) * 0.13), Vector3(0.05, 0.28, 0.02), LEAF.lightened(0.15 * (i % 2)), Vector3(cos(turn) * 0.5, 0, -sin(turn) * 0.5))
	else:
		kit.leaf(at + Vector3(0, 0.5, 0), Vector3(0.24, 0.26, 0.24), LEAF)
		for i in 5:
			var turn := TAU * i / 5.0
			kit.leaf(at + Vector3(sin(turn) * 0.19, 0.58 + 0.06 * (i % 2), cos(turn) * 0.19), Vector3(0.05, 0.05, 0.05), Color("e8436a"))


static func _gallons(kit: MeshKit, side: float, z: float) -> void:
	for i in 3:
		var at := _out(side, 0.3, 0.05 + (0.5 if i == 2 else 0.0), z + (0.17 if i == 2 else i * 0.36))
		kit.tube(at, at + Vector3(0, 0.36, 0), 0.165, 0.165, Color("3f86dc"))
		kit.tube(at + Vector3(0, 0.36, 0), at + Vector3(0, 0.45, 0), 0.165, 0.06, Color("5a9ce8"))
		kit.tube(at + Vector3(0, 0.45, 0), at + Vector3(0, 0.51, 0), 0.06, 0.06, Color("e8f2fc"))


static func _gas(kit: MeshKit, side: float, z: float) -> void:
	for i in 2:
		var at := _out(side, 0.3, 0.05, z - i * 0.36)
		kit.ball(at + Vector3(0, 0.2, 0), Vector3(0.16, 0.2, 0.16), Color("7cc24a"))
		kit.tube(at + Vector3(0, 0.36, 0), at + Vector3(0, 0.46, 0), 0.09, 0.09, Color("6aac3e"))


static func _bench(kit: MeshKit, side: float, z: float) -> void:
	kit.box(_out(side, 0.36, 0.45, z), Vector3(0.42, 0.06, 1.5), BAMBOO)
	for end: float in [-0.6, 0.6]:
		kit.box(_out(side, 0.36, 0.22, z + end), Vector3(0.36, 0.42, 0.07), BAMBOO.darkened(0.2))


static func _birdcage(kit: MeshKit, side: float, z: float) -> void:
	var at := _out(side, 0.5, 1.75, z)
	kit.tube(at, at + Vector3(0, 0.04, 0), 0.2, 0.2, WOOD)
	for i in 8:
		var turn := TAU * i / 8.0
		var foot := at + Vector3(sin(turn) * 0.19, 0, cos(turn) * 0.19)
		kit.box(foot + Vector3(0, 0.2, 0), Vector3(0.015, 0.4, 0.015), BAMBOO)
	kit.tube(at + Vector3(0, 0.4, 0), at + Vector3(0, 0.56, 0), 0.2, 0.02, BAMBOO)
	kit.leaf(at + Vector3(0, 0.17, 0), Vector3(0.05, 0.07, 0.1), Color("f2cf3a"))


static func _chicken(kit: MeshKit, at: Vector3) -> void:
	kit.leaf(at + Vector3(0, 0.24, 0), Vector3(0.1, 0.13, 0.18), Color("a8562c"))
	kit.leaf(at + Vector3(0, 0.36, 0.17), Vector3(0.09, 0.15, 0.05), Color("2f4a3a"), Vector3(0.6, 0, 0))
	kit.leaf(at + Vector3(0, 0.4, -0.15), Vector3(0.055, 0.1, 0.06), Color("d08a3c"))
	kit.box(at + Vector3(0, 0.52, -0.16), Vector3(0.02, 0.07, 0.09), Color("d92f2a"))
	kit.box(at + Vector3(0, 0.41, -0.22), Vector3(0.025, 0.03, 0.06), Color("f2b83a"))
	for x: float in [-0.04, 0.04]:
		kit.box(at + Vector3(x, 0.07, 0), Vector3(0.015, 0.14, 0.015), Color("f2b83a"))


## A small moped, parked along the wall.
static func _motorbike(kit: MeshKit, side: float, z: float, color: Color) -> void:
	var at := _out(side, 0.4, 0.05, z)
	for wheel: float in [-0.6, 0.6]:
		kit.ring(at + Vector3(0, 0.27, wheel), 0.27, 0.07, DARK)
		kit.tube(at + Vector3(-0.03, 0.27, wheel), at + Vector3(0.03, 0.27, wheel), 0.1, 0.1, CONCRETE)
	kit.box(at + Vector3(0, 0.42, 0.05), Vector3(0.14, 0.2, 0.8), DARK)
	kit.box(at + Vector3(0, 0.62, 0.42), Vector3(0.2, 0.2, 0.7), color, Vector3(-0.15, 0, 0))
	kit.box(at + Vector3(0, 0.76, 0.3), Vector3(0.22, 0.09, 0.75), DARK)
	kit.box(at + Vector3(0, 0.62, -0.4), Vector3(0.26, 0.6, 0.1), color, Vector3(-0.35, 0, 0))
	kit.leaf(at + Vector3(0, 0.98, -0.42), Vector3(0.12, 0.12, 0.13), color)
	kit.box(at + Vector3(0, 1.02, -0.36), Vector3(0.56, 0.035, 0.035), DARK)
	kit.box(at + Vector3(0, 0.4, -0.6), Vector3(0.12, 0.05, 0.34), color)


static func _banana(kit: MeshKit, at: Vector3, size: float) -> void:
	kit.tube(at, at + Vector3(0, 1.7 * size, 0), 0.13 * size, 0.08 * size, Color("9aa84e"))
	for i in 7:
		var turn := TAU * i / 7.0 + at.z
		var out := Vector3(sin(turn), 0, cos(turn))
		var tint := LEAF.lightened(0.12 * (i % 3))
		kit.leaf(at + Vector3(0, 1.95 * size, 0) + out * 0.35 * size, Vector3(0.17, 0.03, 0.5) * size, tint, Vector3(-0.75, turn, 0))
		kit.leaf(at + Vector3(0, 2.05 * size, 0) + out * 0.95 * size, Vector3(0.16, 0.03, 0.45) * size, tint, Vector3(0.45, turn, 0))


static func _coconut(kit: MeshKit, at: Vector3) -> void:
	var top := at + Vector3(0.4, 6.6, 0)
	kit.tube(at, at + Vector3(0.12, 3.3, 0), 0.17, 0.13, Color("a08a68"))
	kit.tube(at + Vector3(0.12, 3.3, 0), top, 0.13, 0.1, Color("a08a68"))
	for i in 9:
		var turn := TAU * i / 9.0
		var out := Vector3(sin(turn), 0, cos(turn))
		kit.leaf(top + out * 0.6 + Vector3(0, 0.15, 0), Vector3(0.2, 0.03, 0.7), LEAF, Vector3(-0.2, turn, 0))
		kit.leaf(top + out * 1.55 - Vector3(0, 0.2, 0), Vector3(0.17, 0.03, 0.6), LEAF.darkened(0.08), Vector3(0.65, turn, 0))
	for i in 4:
		kit.leaf(top + Vector3(sin(i * 1.6) * 0.2, -0.12, cos(i * 1.6) * 0.2), Vector3(0.13, 0.15, 0.13), Color("8aa83c"))


static func _national_flag(kit: MeshKit, foot: Vector3) -> void:
	kit.tube(foot, foot + Vector3(0, 4.6, 0), 0.035, 0.025, BAMBOO)
	var side := signf(foot.x)
	kit.box(foot + Vector3(side * 0.5, 4.35, 0), Vector3(0.95, 0.3, 0.02), Color("d8232a"))
	kit.box(foot + Vector3(side * 0.5, 4.05, 0), Vector3(0.95, 0.3, 0.02), Color.WHITE)


## Two crossing strings of small flags.
static func _flags(kit: MeshKit, index: int) -> void:
	var lean := 1.4 if index % 4 == 0 else -1.4
	var count := 12
	var before := Vector3.ZERO
	for i in count + 1:
		var t := float(i) / count
		var sag := 4.0 * t * (1.0 - t)
		var at := Vector3(lerpf(-3.7, 3.7, t), 7.4 - 0.85 * sag, lerpf(-lean, lean, t))
		if i > 0:
			kit.box((at + before) / 2.0, Vector3(at.distance_to(before), 0.015, 0.015), Color.WHITE, Vector3(0, -atan2(at.z - before.z, at.x - before.x), atan2(at.y - before.y, at.x - before.x)))
			kit.roof((at + before) / 2.0 - Vector3(0, 0.22, 0), Vector3(0.36, 0.42, 0.012), FLAGS[(i + index) % FLAGS.size()], Vector3(0, 0, PI))
		before = at
	for end: float in [-1.0, 1.0]:
		kit.tube(Vector3(end * 3.72, 0, end * lean), Vector3(end * 3.72, 7.5, end * lean), 0.05, 0.03, BAMBOO)


static func _banner(kit: MeshKit, words: String) -> void:
	for end: float in [-1.0, 1.0]:
		kit.tube(Vector3(end * 3.7, 0, 0), Vector3(end * 3.7, 7.5, 0), 0.06, 0.05, BAMBOO)
	kit.box(Vector3(0, 6.75, 0), Vector3(7.3, 1.1, 0.03), Color("d8332c"))
	kit.lit(0.22).box(Vector3(0, 6.75, 0), Vector3(7.31, 0.9, 0.04), Color("fff3d6"))
	kit.text(Vector3(0, 6.75, 0.04), words, minf(0.8, 10.5 / words.length()), Color("d8332c"))
	kit.text(Vector3(0, 6.75, -0.04), words, minf(0.8, 10.5 / words.length()), Color("d8332c"), Vector3(0, PI, 0))


## The neighbourhood's welcome gate.
static func _gate(kit: MeshKit) -> void:
	for end: float in [-1.0, 1.0]:
		kit.surface = MeshKit.BRICK
		kit.box(Vector3(end * 3.65, 3.0, 0), Vector3(0.62, 6.0, 0.62), Color("b4583c"))
		kit.surface = MeshKit.PLAIN
		kit.box(Vector3(end * 3.65, 0.4, 0), Vector3(0.78, 0.8, 0.78), Color("f4ead0"))
		for step in 3:
			kit.box(Vector3(end * 3.65, 7.2 + step * 0.22, 0), Vector3(0.9 - step * 0.24, 0.22, 0.9 - step * 0.24), CLAY if step % 2 == 0 else Color("f4ead0"))
	kit.lit(0.3).box(Vector3(0, 6.55, 0), Vector3(7.9, 1.2, 0.4), Color("2f7a48"))
	kit.box(Vector3(0, 7.18, 0), Vector3(8.1, 0.12, 0.6), Color("f6d23c"))
	kit.box(Vector3(0, 5.95, 0), Vector3(8.1, 0.08, 0.6), Color("f6d23c"))
	kit.lit(0.9).text(Vector3(0, 6.8, 0.22), "SELAMAT DATANG", 0.6, Color.WHITE)
	kit.lit(0.9).text(Vector3(0, 6.28, 0.22), "GANG MANGGA  RT 05 / RW 02", 0.36, Color("f6d23c"))


static func _cables(kit: MeshKit, index: int) -> void:
	for i in 4:
		var x := -3.75 + (i % 2) * 0.14
		var y := 6.3 + i * 0.22
		var sag := 0.25 + 0.1 * i
		# Poles stand every 15 m; the cables hang between them.
		var from := fposmod(index, 3) / 3.0
		var to := from + 1.0 / 3.0
		kit.tube(Vector3(x, y - sag * 4.0 * from * (1.0 - from), 2.5), Vector3(x, y - sag * 4.0 * to * (1.0 - to), -2.5), 0.018, 0.018, DARK)
	if has_lamp(index):
		kit.tube(Vector3(-3.72, 6.1, LAMP.z), LAMP + Vector3(0, 0.15, 0), 0.05, 0.04, CONCRETE.darkened(0.3))
		lamp_head(kit)
		kit.tube(Vector3(-3.72, 0, 2.45), Vector3(-3.72, 7.3, 2.45), 0.12, 0.09, CONCRETE)
		kit.box(Vector3(-3.72, 6.95, 2.45), Vector3(0.9, 0.09, 0.09), CONCRETE.darkened(0.3))
		kit.box(Vector3(-3.72, 5.6, 2.3), Vector3(0.3, 0.45, 0.25), CONCRETE.darkened(0.15))
		kit.box(Vector3(-3.56, 1.6, 2.45), Vector3(0.02, 0.4, 0.3), Color("f6d23c"))
