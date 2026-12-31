class_name ChunkLibrary
## The hand-made road pieces. Each is 40 m long, with z from its start.
## Difficulty 4 is a tight rhythm that leaves one way through at top speed.
## Those with "from" only join in after that distance. "crossing" is where
## a side street begins.

const K := ObstacleRules.Kind
const CROSSING := 20.0


static func all() -> Array:
	return [
		_chunk("gang_lubang", "gang", 1, 0,
				[_at(K.POTHOLE, 0, 10), _at(K.POTHOLE, -1, 28)], _coins(1, 12)),
		_chunk("gang_becek", "gang", 1, 0,
				[_at(K.PUDDLE, 1, 8), _at(K.PUDDLE, 0, 28)], _coins(-1, 16)),
		_chunk("gang_nanjak", "gang", 1, 1,
				[_at(K.CAR, -1, 10), _at(K.POTHOLE, 1, 30)], _coins(0, 14)),
		_chunk("gang_polisi_tidur", "gang", 1, 0,
				[_at(K.SPEED_BUMP, 0, 20)], _coins(0, 26)),
		_chunk("gang_portal", "gang", 2, 0,
				[_at(K.PORTAL, 0, 20)], _coins(1, 4)),
		_chunk("gang_turun", "gang", 2, -1,
				[_at(K.POTHOLE, 0, 6, true), _at(K.PUDDLE_HOLE, -1, 24), _at(K.PUDDLE, 1, 24)],
				_coins(0, 18)),
		_chunk("gang_sempit", "gang", 3, 0,
				[_at(K.CAR, 0, 8), _at(K.PUDDLE_HOLE, 1, 30), _at(K.POTHOLE, -1, 30, true)],
				_coins(0, 28)),
		_chunk("gang_rusak", "gang", 3, 0,
				[_at(K.POTHOLE, -1, 4, true), _at(K.POTHOLE, 0, 4), _at(K.CAR, 1, 24),
				_at(K.PUDDLE_HOLE, -1, 24)], _coins(0, 20)),
		_chunk("gang_ranjau", "gang", 4, 0,
				_wall(K.POTHOLE, 2, -9) + _wall(K.POTHOLE, 19.5, -9) + _wall(K.POTHOLE, 37, -9),
				_coins(0, 8)),
		_chunk("gang_liku", "gang", 4, 0,
				_wall(K.CAR, 0, -1) + _wall(K.CAR, 17.6, 0) + _wall(K.POTHOLE, 37.8, -9),
				_coins(-1, 4)),
		_chunk("gang_jepit", "gang", 4, 0,
				_wall(K.CAR, 1, 0) + [_at(K.CAR, -1, 22), _at(K.POTHOLE, 0, 22), _at(K.CAR, 1, 22)],
				_coins(0, 6)),
		_chunk("gang_tunduk_lompat", "gang", 4, 0,
				[_at(K.PORTAL, 0, 2), _at(K.SPEED_BUMP, 0, 34)], _coins(0, 14)),
		_moving("gang_palang_atas", K.PORTAL),
		_moving("gang_palang_bawah", K.PORTAL_LOW),
		_crossing("gang_simpang", "gang", K.CROSSING_MOTOR, 0),
		_crossing("gang_simpang_jauh", "gang", K.CROSSING_MOTOR, 1),
		_throwing("gang_lempar_sandal", [_thrown(K.THROWN_SANDAL, 20, 1)], _coins(0, 26)),
		_throwing("gang_lempar_air", [_thrown(K.THROWN_WATER, 20, 1)], _coins(-1, 26)),
		_throwing("gang_lempar_panci", [_thrown(K.THROWN_POT, 20, 1)], _coins(0, 6)),
		_throwing("gang_lempar_dua", [_thrown(K.THROWN_SANDAL, 4, 1), _thrown(K.THROWN_POT, 36, -1)],
				_coins(0, 16)),
		_chunk("jalan_ngetem", "jalan", 1, 0,
				[_at(K.ANGKOT, -1, 10), _at(K.CAR, 1, 32)], _coins(0, 16)),
		_chunk("jalan_padat", "jalan", 1, 0,
				[_at(K.CAR, 0, 10), _at(K.POTHOLE, 1, 30)], _coins(-1, 12)),
		_chunk("jalan_nanjak", "jalan", 1, 1,
				[_at(K.ANGKOT, 1, 8), _at(K.PUDDLE, -1, 30)], _coins(0, 18)),
		_chunk("jalan_celah", "jalan", 2, 0,
				[_at(K.CAR, -1, 10), _at(K.ANGKOT, 1, 10), _at(K.POTHOLE, 0, 32, true)],
				_coins(0, 10)),
		_chunk("jalan_polisi_tidur", "jalan", 2, 0,
				[_at(K.SPEED_BUMP, 0, 20)], _coins(-1, 26)),
		_chunk("jalan_turun", "jalan", 2, -1,
				[_at(K.ANGKOT, 0, 6), _at(K.CAR, -1, 30)], _coins(1, 16)),
		_chunk("jalan_macet", "jalan", 3, 0,
				[_at(K.CAR, 0, 4), _at(K.ANGKOT, 1, 4), _at(K.CAR, -1, 31), _at(K.CAR, 0, 31)],
				_coins(1, 24)),
		_chunk("jalan_macet_lubang", "jalan", 3, 0,
				[_at(K.ANGKOT, -1, 6), _at(K.CAR, 0, 6), _at(K.POTHOLE, 1, 30, true)],
				_coins(1, 10)),
		_chunk("jalan_zigzag", "jalan", 4, 0,
				_wall(K.CAR, 0, -1) + _wall(K.ANGKOT, 17.6, 0) + _wall(K.CAR, 35.2, 1),
				_coins(-1, 4)),
		_chunk("jalan_banting_setir", "jalan", 4, 0,
				_wall(K.CAR, 2, 1) + _wall(K.CAR, 26.2, -1), _coins(1, 6)),
		_chunk("jalan_selip", "jalan", 4, 0,
				_wall(K.ANGKOT, 1, 0) + [_at(K.CAR, -1, 22), _at(K.POTHOLE, 0, 22), _at(K.CAR, 1, 22)],
				_coins(0, 6)),
		_chunk("jalan_lompat_celah", "jalan", 4, 0,
				[_at(K.SPEED_BUMP, 0, 0)] + _wall(K.CAR, 32, 1), _coins(1, 20)),
		_crossing("jalan_simpang_mobil", "jalan", K.CROSSING_CAR, 0),
		_crossing("jalan_simpang_motor", "jalan", K.CROSSING_MOTOR, 1),
	]


## The first road ever: each piece asks for one new move.
static func tutorial() -> Array:
	return [
		_chunk("belajar_pindah", "gang", 1, 0, [_at(K.CAR, 0, 20)], _coins(1, 16)),
		_chunk("belajar_lompat", "gang", 1, 0, [_at(K.SPEED_BUMP, 0, 20)], _coins(0, 26)),
		_chunk("belajar_nunduk", "gang", 1, 0, [_at(K.PORTAL, 0, 20)], _coins(0, 26)),
	]


## A portal whose bar goes up and down until the rider is close.
static func _moving(id: String, kind: K) -> Dictionary:
	var portal := _at(kind, 0, 20)
	portal.moving = true
	var chunk := _chunk(id, "gang", 3, 0, [portal], _coins(0, 26))
	chunk.from = Tuning.MOVING_PORTAL_FROM
	return chunk


## Someone crosses from left to right, in the middle of the side street.
static func _crossing(id: String, setting: String, kind: K, lane: int) -> Dictionary:
	var vehicle := _at(kind, lane, CROSSING + (5.0 - ObstacleRules.length_of(kind)) / 2.0)
	vehicle.way = 1
	var chunk := _chunk(id, setting, 3, 0, [vehicle], _coins(-1, 28))
	chunk.from = Tuning.CROSSING_FROM
	chunk.crossing = CROSSING
	return chunk


## Neighbours beside the road. The lane is where the rider will be.
static func _throwing(id: String, obstacles: Array, pickups: Array) -> Dictionary:
	var is_pair := obstacles.size() > 1
	var chunk := _chunk(id, "gang", 3 if is_pair else 2, 0, obstacles, pickups)
	chunk.from = Tuning.CROWDED_FROM if is_pair else Tuning.THROWS_FROM
	return chunk


static func _thrown(kind: K, z: float, way: int) -> Dictionary:
	var item := _at(kind, 0, z)
	item.way = way
	return item


static func _chunk(id: String, setting: String, difficulty: int, slope: int,
		obstacles: Array, pickups: Array) -> Dictionary:
	return {
		"id": id, "setting": setting, "difficulty": difficulty, "slope": slope,
		"obstacles": obstacles, "pickups": pickups,
	}


static func _at(kind: K, lane: int, z: float, sudden := false) -> Dictionary:
	return {"kind": kind, "lane": lane, "z": z, "sudden": sudden}


## The same thing in every lane but the open one.
static func _wall(kind: K, z: float, open: int) -> Array:
	return Fairness.LANES.filter(func(lane: int) -> bool: return lane != open).map(
			func(lane: int) -> Dictionary: return _at(kind, lane, z))


static func _coins(lane: int, z: float) -> Array:
	return range(4).map(func(i): return {"kind": "coin", "lane": lane, "z": z + i * 2.0})
