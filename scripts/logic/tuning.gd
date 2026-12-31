class_name Tuning
## Every number that shapes how the game feels.
## Distances are in meters, times in seconds, speeds in meters per second.

const START_SPEED := 12.0
## Speed rises quickly to the brisk one, then slowly to the top.
const BRISK_SPEED := 20.0
const BRISK_SPEED_AT := 800.0
const TOP_SPEED := 26.0
const TOP_SPEED_AT := 2500.0
const SLOPE_FACTOR := 0.25

const GAP_NORMAL := 12.0
const GAP_RECOVERY := 1.0
## The crowd falls back ever more slowly between these distances.
const GRUDGE_FROM := 500.0
const GRUDGE_FULL := 2500.0
const GRUDGE_RECOVERY := 0.5
const STUMBLE_COST := 8.0
const GAP_DRAG := 1.0
const GAP_DRAG_FLOOR := 9.0

const LANE_WIDTH := 2.0
const LANE_TIME := 0.25
const JUMP_TIME := 0.6
const JUMP_HEIGHT := 1.2
const DUCK_TIME := 0.6

## A swipe is a movement of at least this fraction of the screen width.
const SWIPE_FRACTION := 0.05

const CHUNK_LENGTH := 40.0
const SETTING_LENGTH := 600.0
const REACT_TIME := 0.25
const FULL_WIDTH_GAP := 1.2
## Items lie halfway between the kites, so none is wasted during a flight.
const POWER_UP_FROM := 250.0
const POWER_UP_EVERY := 500.0
const KITE_EVERY := 1000.0

## Distances where harder road pieces join in.
const MEDIUM_FROM := 150.0
const HARD_FROM := 400.0
const BRUTAL_FROM := 1200.0
## Distances where the easier ones drop out.
const EASY_UNTIL := 700.0
const MEDIUM_UNTIL := 1800.0
const HARD_UNTIL := 3000.0

const LEAD_IN := 20.0
const ROAD_AHEAD := 120.0
## Long enough for the crowd to get past what the rider has passed.
const ROAD_BEHIND := 15.0
## Road shape is remembered this far back, for looking behind.
const SCENERY_BEHIND := 130.0
const SLOPE_RATE := 0.12

## The tutorial slows time this long before a hint is needed. It has to be
## shorter than a jump and a duck, so an answer never ends too early.
const TUTORIAL_WINDOW := 0.55
const TUTORIAL_SLOWDOWN := 0.1

## Counting down after a pause.
const RESUME_TIME := 1.8
## Longer frames, such as after leaving the app, count as this.
const LONGEST_FRAME := 0.1

## A car in the rider's lane honks this many seconds ahead, but not more
## often than once in this many meters.
const HORN_TIME := 1.1
const HORN_EVERY := 60.0

## Distances where these join in, and where they become common.
const MOVING_PORTAL_FROM := 600.0
const CROSSING_FROM := 800.0
const CROWDED_FROM := 1200.0
## The bar of a moving portal comes to rest this many seconds ahead.
const PORTAL_RESTS_AT := 1.0
## Whoever comes out of a side street honks this many seconds ahead.
const CROSSING_WARNING := 1.6

## Throwing neighbours join in here. They shout and let go this many
## seconds ahead, and what they throw does not follow the rider after that.
const THROWS_FROM := 300.0
const SHOUT_TIME := 2.0
const THROW_TIME := 1.1

## A sudden pothole breaks open this many seconds before the bike arrives.
const HOLE_OPENS_AT := 0.8
