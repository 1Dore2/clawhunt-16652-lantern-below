class_name LevelData
extends RefCounted

## Static floor definitions: maps, legend, loot lists, NPC placement.
## Map legend: #=wall .=floor >=stair ^=spike ~=water *=lantern P=player start,
## letters resolve through each floor's `legend` dict into EnemyTypes ids.

const FLOORS := {
	1: {
		"index": 1,
		"scene_id": "level_01",
		"name": "潮汐门厅",
		"theme": "tide",
		"legend": { "a": "slime" },
		"items": ["potion_small", "energy_cell", "tide_pearl"],
		"npc": {"id": "keeper", "pos": Vector2i(5, 2)},
		"map": [
			"#########################",
			"#.......................#",
			"#..P....#.........#.....#",
			"#.......#.........#.....#",
			"#.......#....a....#.....#",
			"#.......#.........#.....#",
			"#.......#.........#..a..#",
			"#.......#.........#.....#",
			"#.......#.........#.....#",
			"#.......#.........#.....#",
			"#..*....#....a....#..*..#",
			"#.......#.........#.....#",
			"#.......#.........#..>..#",
			"#########################",
		],
	},
	2: {
		"index": 2,
		"scene_id": "level_02",
		"name": "锈径",
		"theme": "rust",
		"legend": { "a": "slime", "b": "bat", "c": "crawler", "k": "skeleton" },
		"items": ["potion_small", "weapon_shard", "scroll_reveal"],
		"npc": {"id": "scavenger", "pos": Vector2i(2, 11)},
		"map": [
			"#########################",
			"#P....#..........#......#",
			"#.....#....b.....#..b...#",
			"#..a..#..........#......#",
			"#.....#..........#......#",
			"#.....#..........#......#",
			"#.......................#",
			"#....k..........a.......#",
			"#.......................#",
			"#....*....c.............#",
			"#.......................#",
			"#.......................#",
			"#.....................>.#",
			"#########################",
		],
	},
	3: {
		"index": 3,
		"scene_id": "level_03",
		"name": "镜厅",
		"theme": "mirror",
		"legend": { "a": "archer", "g": "ghost", "M": "mimic" },
		"items": ["potion_small", "shield_plate", "mirror_shard"],
		"npc": {"id": "mirror_guest", "pos": Vector2i(3, 11)},
		"map": [
			"#########################",
			"#.....#.........#.......#",
			"#..P..#....a....#...a...#",
			"#.....#.........#.......#",
			"#.....#.........#.......#",
			"#..*...........*........#",
			"#.....#.........#.......#",
			"#.....#....g....#...g...#",
			"#.....#.........#.......#",
			"#...........M...........#",
			"#.....#.........#.......#",
			"#.....#.........#...a...#",
			"#.....#.........#.....>.#",
			"#########################",
		],
	},
	4: {
		"index": 4,
		"scene_id": "level_04",
		"name": "灰烬回廊",
		"theme": "ember",
		"legend": { "G": "golem", "w": "wisp", "i": "imp", "t": "turret" },
		"items": ["potion_large", "fire_flask", "ember_core"],
		"npc": {"id": "ash_child", "pos": Vector2i(2, 11)},
		"map": [
			"#########################",
			"#..P....#......^........#",
			"#.......#...^^...^^.....#",
			"#...*...#..^.....^..t...#",
			"#.......#....G......^...#",
			"#.......#......w........#",
			"#...^..............i....#",
			"#.......#...^^^.........#",
			"#.......#..^.....^..t...#",
			"#.......#.....G.........#",
			"#.......#...^^..^^......#",
			"#.......#..............>#",
			"#....i..#.......G.......#",
			"#########################",
		],
	},
	5: {
		"index": 5,
		"scene_id": "level_05",
		"name": "无名井",
		"theme": "well",
		"legend": { "Q": "guardian", "S": "sentinel", "w": "wisp", "h": "shade" },
		"items": ["potion_large", "energy_cell", "well_coin"],
		"npc": {"id": "well_speaker", "pos": Vector2i(2, 1)},
		"map": [
			"#########################",
			"#....P..................#",
			"#...........Q...........#",
			"#....*..............*...#",
			"#.......................#",
			"#....S.......w.....S....#",
			"#.......................#",
			"#...........h...........#",
			"#.......................#",
			"#....S.............S....#",
			"#.......................#",
			"#...........>...........#",
			"#.......................#",
			"#########################",
		],
	},
	6: {
		"index": 6,
		"scene_id": "level_06",
		"name": "灯芯王座",
		"theme": "wick",
		"legend": { "W": "wick_lord", "h": "shade" },
		"items": ["potion_large", "heart_lantern", "wick_ash"],
		"npc": {"id": "wick_echo", "pos": Vector2i(2, 10)},
		"map": [
			"#########################",
			"#...#...............#...#",
			"#.P.#......W........#...#",
			"#...#...............#...#",
			"#...#...............#...#",
			"#.......................#",
			"#...#...............#...#",
			"#...#...............#...#",
			"#...#...............#...#",
			"#...#....h.....h....#...#",
			"#...#...............#...#",
			"#...#...............#...#",
			"#...#...............#...#",
			"#########################",
		],
	},
}

static func floor_count() -> int:
	return FLOORS.size()

static func get_floor(index: int) -> Dictionary:
	return FLOORS.get(index, {})

static func exists(index: int) -> bool:
	return FLOORS.has(index)

static func scene_id(index: int) -> String:
	return String(FLOORS.get(index, {}).get("scene_id", ""))

static func scene_ids() -> Array:
	var out: Array = []
	for i in FLOORS:
		out.append(String(FLOORS[i]["scene_id"]))
	return out

static func floor_of_scene(scene_name: String) -> int:
	for i in FLOORS:
		if String(FLOORS[i].get("scene_id", "")) == scene_name:
			return i
	return 0

static func floor_name(index: int) -> String:
	return String(FLOORS.get(index, {}).get("name", ""))

static func theme(index: int) -> String:
	return String(FLOORS.get(index, {}).get("theme", "tide"))

static func map_rows(index: int) -> Array:
	return FLOORS.get(index, {}).get("map", [])

static func legend(index: int) -> Dictionary:
	return FLOORS.get(index, {}).get("legend", {})

static func item_ids(index: int) -> Array:
	return FLOORS.get(index, {}).get("items", [])

static func npc_info(index: int) -> Dictionary:
	return FLOORS.get(index, {}).get("npc", {})

## Returns a list of human-readable problems, empty when the tables are coherent.
static func validate() -> Array:
	var problems: Array = []
	for i in FLOORS:
		var floor_def: Dictionary = FLOORS[i]
		var rows: Array = floor_def.get("map", [])
		if rows.size() != GameConst.GRID_H:
			problems.append("floor %d row count %d" % [i, rows.size()])
		var start_count := 0
		var stair_count := 0
		var legend_dict: Dictionary = floor_def.get("legend", {})
		for y in rows.size():
			var row: String = rows[y]
			if row.length() != GameConst.GRID_W:
				problems.append("floor %d row %d width %d" % [i, y, row.length()])
			for x in row.length():
				var ch := row[x]
				if ch == "P":
					start_count += 1
				elif ch == ">":
					stair_count += 1
				elif ch != "#" and ch != "." and ch != "^" and ch != "~" and ch != "*":
					if not legend_dict.has(ch):
						problems.append("floor %d unknown map char %s at %d,%d" % [i, ch, x, y])
					elif not EnemyTypes.exists(String(legend_dict[ch])):
						problems.append("floor %d legend %s -> unknown enemy %s" % [i, ch, legend_dict[ch]])
		if start_count != 1:
			problems.append("floor %d start count %d" % [i, start_count])
		if i < 6 and stair_count < 1:
			problems.append("floor %d has no stair" % i)
		for item_id in floor_def.get("items", []):
			if not ItemDefs.exists(String(item_id)):
				problems.append("floor %d unknown item %s" % [i, item_id])
	return problems
