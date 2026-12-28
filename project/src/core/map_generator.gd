class_name MapGenerator
extends RefCounted

## Procedural floors for the "deep" (endless) part of the game, floor 7 and below.
## Everything is driven by the shared seeded GameRng, so a seed always produces
## the same layout.
##
## Layout: a few rectangular rooms joined by L-shaped corridors, then the stair,
## the player start, a handful of enemies from a per-depth legend and some loot.

const W := GameConst.GRID_W
const H := GameConst.GRID_H

const DEEP_NAMES := [
	"深井七层", "深井八层", "深井九层", "深井十层",
	"深井十一层", "深井十二层", "深井十三层", "深井十四层",
]

const DEEP_THEMES := ["tide", "rust", "mirror", "ember", "well", "wick"]

const DEEP_POOLS := {
	1: ["slime", "bat", "moth"],
	2: ["slime", "bat", "crawler", "skeleton", "moth"],
	3: ["archer", "ghost", "mimic", "brute"],
	4: ["golem", "wisp", "imp", "turret"],
	5: ["guardian", "sentinel", "wisp", "shade"],
	6: ["wick_lord", "shade", "sentinel", "ember_hound"],
}

static func floor_def(index: int, rng: GameRng) -> Dictionary:
	## Returns a LevelData-shaped dictionary for floor `index` (index >= 7).
	var grid: Array = _blank_grid()
	var rooms: Array = []
	var room_count: int = 4 + (index % 3)
	for i in room_count:
		var room: Dictionary = _random_room(rng)
		if room.is_empty():
			continue
		rooms.append(room)
		_carve_room(grid, room)
	for i in range(1, rooms.size()):
		_connect(grid, _room_center(rooms[i - 1]), _room_center(rooms[i]), rng)

	var start: Vector2i = _room_center(rooms[0])
	grid[start.y][start.x] = "P"
	var stair: Vector2i = _room_center(rooms[rooms.size() - 1])
	if stair != start:
		grid[stair.y][stair.x] = ">"

	var legend: Dictionary = {}
	var letters := ["a", "b", "c", "d", "e", "f", "g", "h"]
	var pool: Array = DEEP_POOLS.get(((index - 1) % 6) + 1, ["slime"])
	for i in letters.size():
		if i < pool.size():
			legend[letters[i]] = String(pool[i])

	var enemy_budget: int = 4 + (index - 7) / 2
	var placed := 0
	var attempts := 0
	while placed < enemy_budget and attempts < 200:
		attempts += 1
		var pos := Vector2i(rng.rand_int(1, W - 2), rng.rand_int(1, H - 2))
		if grid[pos.y][pos.x] != ".":
			continue
		if GameGrid.manhattan(pos, start) < 5:
			continue
		var letter: String = String(letters[placed % letters.size()])
		grid[pos.y][pos.x] = letter
		placed += 1

	# a few lanterns on random floor tiles
	for i in 2:
		var lpos := Vector2i(rng.rand_int(1, W - 2), rng.rand_int(1, H - 2))
		if grid[lpos.y][lpos.x] == ".":
			grid[lpos.y][lpos.x] = "*"

	var rows: Array = []
	for y in H:
		rows.append(_row_to_string(grid[y]))

	var items: Array = []
	for i in 2:
		items.append(String(ItemDefs.roll_drop(min(index, 6), rng)))

	var name_index: int = clampi(index - 7, 0, DEEP_NAMES.size() - 1)
	return {
		"index": index,
		"scene_id": "level_%02d" % index,
		"name": DEEP_NAMES[name_index],
		"theme": DEEP_THEMES[(index - 7) % DEEP_THEMES.size()],
		"legend": legend,
		"items": items,
		"npc": {},
		"map": rows,
		"deep": true,
	}

static func _blank_grid() -> Array:
	var grid: Array = []
	for y in H:
		var row: Array = []
		for x in W:
			row.append("#")
		grid.append(row)
	return grid

static func _row_to_string(row: Array) -> String:
	var out := ""
	for cell in row:
		out += String(cell)
	return out

static func _random_room(rng: GameRng) -> Dictionary:
	var w: int = rng.rand_int(4, 7)
	var h: int = rng.rand_int(3, 5)
	var x: int = rng.rand_int(1, W - w - 2)
	var y: int = rng.rand_int(1, H - h - 2)
	if x < 1 or y < 1 or x + w > W - 1 or y + h > H - 1:
		return {}
	return {"x": x, "y": y, "w": w, "h": h}

static func _carve_room(grid: Array, room: Dictionary) -> void:
	for y in range(int(room.y), int(room.y) + int(room.h)):
		for x in range(int(room.x), int(room.x) + int(room.w)):
			if y > 0 and y < H - 1 and x > 0 and x < W - 1:
				grid[y][x] = "."

static func _room_center(room: Dictionary) -> Vector2i:
	return Vector2i(int(room.x) + int(room.w) / 2, int(room.y) + int(room.h) / 2)

static func _connect(grid: Array, a: Vector2i, b: Vector2i, rng: GameRng) -> void:
	## L-shaped corridor: horizontal first or vertical first, chosen by rng.
	var horizontal_first: bool = rng.chance(50.0)
	if horizontal_first:
		_carve_h(grid, a.x, b.x, a.y)
		_carve_v(grid, a.y, b.y, b.x)
	else:
		_carve_v(grid, a.y, b.y, a.x)
		_carve_h(grid, a.x, b.x, b.y)

static func _carve_h(grid: Array, x1: int, x2: int, y: int) -> void:
	var lo: int = mini(x1, x2)
	var hi: int = maxi(x1, x2)
	for x in range(lo, hi + 1):
		if y > 0 and y < H - 1 and x > 0 and x < W - 1:
			if grid[y][x] == "#":
				grid[y][x] = "."

static func _carve_v(grid: Array, y1: int, y2: int, x: int) -> void:
	var lo: int = mini(y1, y2)
	var hi: int = maxi(y1, y2)
	for y in range(lo, hi + 1):
		if y > 0 and y < H - 1 and x > 0 and x < W - 1:
			if grid[y][x] == "#":
				grid[y][x] = "."
