class_name Shop
## What the saved coins can buy: longer lasting items and other bikes.

const ITEMS := ["magnet", "gorengan", "jamu", Flight.KIND, "helm"]
## For each next level of an item.
const PRICES := [75, 150, 300]
## Seconds an item works at each level. For the helmet it is how long
## nothing can hurt the rider after a blow.
const TIMES := {
	"magnet": [PowerUps.TIMES.magnet, 10.0, 12.0, 15.0],
	"gorengan": [PowerUps.TIMES.gorengan, 8.0, 10.0, 12.0],
	"jamu": [PowerUps.TIMES.jamu, 5.0, 6.0, 7.0],
	Flight.KIND: [Flight.TIME, 7.0, 7.5, 8.0],
	"helm": [PowerUps.GRACE, 1.5, 2.0, 2.0],
}
## From this level on a helmet takes two blows.
const STRONG_HELMET := 3
const BIKES := {"lama": 0, "mini": 200, "bmx": 500, "gunung": 1000}

## One more coin for every so many with the basket.
const BASKET_EVERY := 5
const BMX_LANE_TIME := 0.8
const GUNUNG_RECOVERY := 1.5


## 0 when there is nothing left to buy.
static func price(save: SaveStore, thing: String) -> int:
	if BIKES.has(thing):
		return 0 if thing in save.bikes else BIKES[thing]
	var level := save.level(thing)
	return PRICES[level] if level < PRICES.size() else 0


## Returns false, and changes nothing, when it cannot be bought.
static func buy(save: SaveStore, thing: String) -> bool:
	var cost := price(save, thing)
	if cost == 0 or save.coins < cost:
		return false
	save.coins -= cost
	if BIKES.has(thing):
		save.bikes.append(thing)
		save.bike = thing
	else:
		save.levels[thing] = save.level(thing) + 1
	return true


static func ride(save: SaveStore, bike: String) -> bool:
	if bike not in save.bikes:
		return false
	save.bike = bike
	return true


## Gives a new run everything that was bought.
static func equip(save: SaveStore, run: RunState) -> void:
	for kind: String in PowerUps.TIMES:
		run.powers.times[kind] = TIMES[kind][save.level(kind)]
	run.powers.helmet_grace = TIMES.helm[save.level("helm")]
	run.powers.blows = 2 if save.level("helm") >= STRONG_HELMET else 1
	run.flight.time = TIMES[Flight.KIND][save.level(Flight.KIND)]
	match save.bike:
		"mini":
			run.bonus_every = BASKET_EVERY
		"bmx":
			run.motor.lane_time = Tuning.LANE_TIME * BMX_LANE_TIME
		"gunung":
			run.chase.recovery = Tuning.GAP_RECOVERY * GUNUNG_RECOVERY
