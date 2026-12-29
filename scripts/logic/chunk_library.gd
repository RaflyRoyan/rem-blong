class_name ChunkLibrary
## The hand-made road pieces. Each is 40 m long, with z from its start.

const K := ObstacleRules.Kind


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
	]


## The first road ever: each piece asks for one new move.
static func tutorial() -> Array:
	return [
		_chunk("belajar_pindah", "gang", 1, 0, [_at(K.CAR, 0, 20)], _coins(1, 16)),
		_chunk("belajar_lompat", "gang", 1, 0, [_at(K.SPEED_BUMP, 0, 20)], _coins(0, 26)),
		_chunk("belajar_nunduk", "gang", 1, 0, [_at(K.PORTAL, 0, 20)], _coins(0, 26)),
		_chunk("belajar_rem", "gang", 1, -1, [], _coins(0, 20)),
	]


static func _chunk(id: String, setting: String, difficulty: int, slope: int,
		obstacles: Array, pickups: Array) -> Dictionary:
	return {
		"id": id, "setting": setting, "difficulty": difficulty, "slope": slope,
		"obstacles": obstacles, "pickups": pickups,
	}


static func _at(kind: K, lane: int, z: float, sudden := false) -> Dictionary:
	return {"kind": kind, "lane": lane, "z": z, "sudden": sudden}


static func _coins(lane: int, z: float) -> Array:
	return range(4).map(func(i): return {"kind": "coin", "lane": lane, "z": z + i * 2.0})
