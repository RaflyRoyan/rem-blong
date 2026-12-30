class_name Street
## A side street that cuts through the houses: the crossing itself, and the
## open lot before it, so that riders can see who is coming.

const SLAB := Scenery.SLAB
## How far the side street goes, from the middle of the road.
const REACH := 18.0


## The slab of the crossing, or the one before it.
static func slab(setting: String, is_crossing: bool) -> MeshKit:
	var kit := MeshKit.new()
	kit.light = true
	if setting == "gang":
		Scenery._road(kit)
	else:
		Highway._road(kit)
	if is_crossing:
		_side_street(kit, setting)
	elif setting == "gang":
		for side: float in [-1.0, 1.0]:
			Scenery._verge(kit, side, 1)
			_lot(kit, side, 3.95)
	else:
		Highway._divider(kit, 1)
		Highway._oncoming(kit, 3)
		Highway._pavement(kit, 7, false)
		_lot(kit, 1.0, 5.3)
	if setting == "gang":
		Scenery._cables(kit, 2 if is_crossing else 1)
	return kit


static func _side_street(kit: MeshKit, setting: String) -> void:
	var edge := Scenery.ROAD_EDGE
	kit.surface = MeshKit.PAVING if setting == "gang" else MeshKit.ASPHALT
	kit.ground = true
	for side: float in [-1.0, 1.0]:
		var from := edge if setting == "gang" or side > 0.0 else 8.7
		kit.box(Vector3(side * (from + REACH) / 2.0, -0.1, 0), Vector3(REACH - from, 0.2, SLAB), Color("a9a69e") if setting == "gang" else Highway.ASPHALT)
		if from == edge and setting != "gang":
			kit.box(Vector3(-3.7, -0.1, 0), Vector3(1.0, 0.2, SLAB), Highway.ASPHALT)
	kit.ground = false
	for side: float in [-1.0, 1.0]:
		for z: float in [-2.35, 2.35]:
			var foot := Vector3(side * 3.5, 0, z)
			kit.tube(foot, foot + Vector3(0, 0.6, 0), 0.11, 0.11, Color("d8332c"))
			kit.tube(foot + Vector3(0, 0.6, 0), foot + Vector3(0, 0.85, 0), 0.11, 0.11, Color("fafafa"))
	kit.ground = true
	# A zebra crossing for the people who are brave enough.
	kit.surface = MeshKit.PLAIN
	for i in 7:
		kit.box(Vector3(-2.7 + i * 0.9, 0.0, 1.75), Vector3(0.5, 0.03, 1.1), Color("f2f0e8"))
	kit.ground = false


## Grass behind a low wall, and a sign that warns of the crossing.
static func _lot(kit: MeshKit, side: float, x: float) -> void:
	kit.surface = MeshKit.BRICK
	kit.box(Vector3(side * x, 0.4, 0), Vector3(0.16, 0.8, SLAB), Color("b4583c"))
	kit.surface = MeshKit.PLAIN
	kit.box(Vector3(side * x, 0.83, 0), Vector3(0.24, 0.07, SLAB), Scenery.CONCRETE)
	for i in 6:
		kit.leaf(Vector3(side * (x + 0.6 + (i % 3) * 0.9), 0.35, -2.0 + i * 0.8), Vector3(0.5, 0.45, 0.5), Scenery.LEAF.lightened(0.08 * (i % 3)))
	var foot := Vector3(side * 3.7, 0, 0.6)
	kit.tube(foot, foot + Vector3(0, 2.3, 0), 0.05, 0.05, Scenery.CONCRETE)
	kit.box(foot + Vector3(0, 2.45, 0.02), Vector3(0.74, 0.74, 0.04), Scenery.DARK, Vector3(0, 0, PI / 4.0))
	kit.lit(0.5).box(foot + Vector3(0, 2.45, 0.04), Vector3(0.64, 0.64, 0.04), Color("f6c62f"), Vector3(0, 0, PI / 4.0))
	kit.box(foot + Vector3(0, 2.45, 0.07), Vector3(0.09, 0.52, 0.02), Scenery.DARK)
	kit.box(foot + Vector3(0, 2.45, 0.07), Vector3(0.52, 0.09, 0.02), Scenery.DARK)
