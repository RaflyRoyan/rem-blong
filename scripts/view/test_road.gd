class_name TestRoad
## Temporary repeating road for trying out the controls.
## Replaced by ChunkPicker once the real road pieces exist.

const LENGTH := 200.0
const LEAD_IN := 20.0
const SLOPE_RATE := 0.12
const UPHILL := Vector2(48, 83)
const DOWNHILL := Vector2(160, 195)

const K := ObstacleRules.Kind
const OBSTACLES := [
	[K.POTHOLE, 0, 15.0],
	[K.ANGKOT, -1, 30.0],
	[K.CAR, 1, 30.0],
	[K.PUDDLE, 0, 46.0],
	[K.PUDDLE_HOLE, 1, 46.0],
	[K.SPEED_BUMP, 0, 80.0],
	[K.PORTAL, 0, 116.0],
	[K.CAR, 0, 152.0],
	[K.ANGKOT, 1, 152.0],
	[K.POTHOLE, -1, 170.0],
	[K.ANGKOT, 0, 188.0],
]
const COIN_ROWS := [[0, 26.0], [0, 60.0], [1, 95.0], [-1, 134.0], [1, 172.0]]
const SANDAL := [0, 105.0]


static func obstacles(lap: int) -> Array:
	var items: Array = []
	for entry in OBSTACLES:
		items.append({"kind": entry[0], "lane": entry[1], "z": _place(lap, entry[2]), "sudden": false})
	return items


static func pickups(lap: int) -> Array:
	var items: Array = []
	for row in COIN_ROWS:
		for i in 4:
			items.append({"kind": "coin", "lane": row[0], "z": _place(lap, row[1] + i * 2.0)})
	items.append({"kind": "sandal", "lane": SANDAL[0], "z": _place(lap, SANDAL[1])})
	return items


static func slope_at(distance: float) -> int:
	var spot := fposmod(distance - LEAD_IN, LENGTH)
	if distance < LEAD_IN:
		return 0
	if spot >= UPHILL.x and spot < UPHILL.y:
		return 1
	if spot >= DOWNHILL.x and spot < DOWNHILL.y:
		return -1
	return 0


## Both slopes are equally long, so every lap ends at height 0.
static func height_at(distance: float) -> float:
	if distance < LEAD_IN:
		return 0.0
	var spot := fposmod(distance - LEAD_IN, LENGTH)
	var climbed := clampf(spot, UPHILL.x, UPHILL.y) - UPHILL.x
	var dropped := clampf(spot, DOWNHILL.x, DOWNHILL.y) - DOWNHILL.x
	return (climbed - dropped) * SLOPE_RATE


static func _place(lap: int, spot: float) -> float:
	return LEAD_IN + lap * LENGTH + spot
