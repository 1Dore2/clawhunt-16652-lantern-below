class_name GameConst
extends RefCounted

## Shared constants for Lantern Below.
## Everything that both the rules layer and the presentation layer need lives here.

const GAME_VERSION := "1.0.0"

const TILE_SIZE := 32
const GRID_W := 25
const GRID_H := 14

## Tile ids used inside FloorMap.cells.
const TILE_WALL := 0
const TILE_FLOOR := 1
const TILE_STAIR := 2
const TILE_SPIKE := 3
const TILE_WATER := 4
const TILE_LANTERN := 5

## 4-neighbour order: up, right, down, left.
const DIRS: Array[Vector2i] = [
	Vector2i(0, -1),
	Vector2i(1, 0),
	Vector2i(0, 1),
	Vector2i(-1, 0),
]

const PLAYER_MAX_HP := 60
const PLAYER_START_ENERGY := 3
const PLAYER_MAX_ENERGY := 5
const PLAYER_START_ATTACK := 6
const PLAYER_START_DEFENCE := 1
const PLAYER_START_LUCK := 0

## Energy refills by one every N turns of free movement.
const ENERGY_REGEN_EVERY_TURNS := 4

## Water slows movement (costs an extra turn) and spikes hurt on enter.
const SPIKE_DAMAGE := 4
const WATER_TURN_COST := 2
const LANTERN_ENERGY_GAIN := 2
const LANTERN_HEAL := 5

const MAX_MESSAGES := 60
const MAX_TURNS_PER_FLOOR := 400

const SAVE_PATH := "user://lantern_below_save.json"
const SETTINGS_PATH := "user://lantern_below_settings.json"

const GAME_TITLE := "Lantern Below"
const GAME_TITLE_ZH := "灯下六层"

const FLOOR_COUNT := 6

const FLOOR_THEMES := {
	1: "tide",
	2: "rust",
	3: "mirror",
	4: "ember",
	5: "well",
	6: "wick",
}

static func floor_theme(floor_index: int) -> String:
	return FLOOR_THEMES.get(floor_index, "tide")

static func is_walkable_tile(tile: int) -> bool:
	return tile != TILE_WALL

static func is_hazard(tile: int) -> bool:
	return tile == TILE_SPIKE or tile == TILE_WATER
