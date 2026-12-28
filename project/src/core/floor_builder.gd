class_name FloorBuilder
extends RefCounted

## Turns the static LevelData tables into a playable FloorState.
## Everything random here uses the shared seeded GameRng so replays stay identical.

static func build(index: int, rng: GameRng) -> FloorState:
	var def: Dictionary = LevelData.get_floor(index)
	if def.is_empty():
		def = MapGenerator.floor_def(index, rng)
	var floor_state := FloorState.new()
	floor_state.index = index
	floor_state.scene_id = String(def.get("scene_id", "level_%02d" % index))
	floor_state.name = String(def.get("name", ""))
	floor_state.width = GameConst.GRID_W
	floor_state.height = GameConst.GRID_H
	floor_state.cells = PackedByteArray()
	floor_state.cells.resize(floor_state.width * floor_state.height)

	var rows: Array = def.get("map", [])
	var legend: Dictionary = def.get("legend", {})
	var spawn_points: Array = []
	for y in floor_state.height:
		var row: String = rows[y] if y < rows.size() else ""
		for x in floor_state.width:
			var ch := row[x] if x < row.length() else "#"
			var pos := Vector2i(x, y)
			var tile := GameConst.TILE_FLOOR
			match ch:
				"#":
					tile = GameConst.TILE_WALL
				".":
					tile = GameConst.TILE_FLOOR
				">":
					tile = GameConst.TILE_STAIR
					floor_state.stair_pos = pos
				"^":
					tile = GameConst.TILE_SPIKE
				"~":
					tile = GameConst.TILE_WATER
				"*":
					tile = GameConst.TILE_LANTERN
				"P":
					tile = GameConst.TILE_FLOOR
					floor_state.start_pos = pos
				_:
					if legend.has(ch):
						tile = GameConst.TILE_FLOOR
						spawn_points.append({"pos": pos, "type": String(legend[ch])})
					else:
						tile = GameConst.TILE_FLOOR
			floor_state.cells[floor_state.tile_index(pos)] = tile

	for spawn in spawn_points:
		floor_state.enemies.append(make_enemy(spawn["type"], spawn["pos"], floor_state.next_uid))
		floor_state.next_uid += 1

	var npc_def: Dictionary = def.get("npc", {})
	if not npc_def.is_empty():
		floor_state.npc = {
			"id": String(npc_def.get("id", "")),
			"pos": npc_def.get("pos", Vector2i.ZERO),
			"dialogue_index": 0,
		}

	_place_items(floor_state, def.get("items", []), rng)
	return floor_state

static func make_enemy(type_id: String, pos: Vector2i, uid: int) -> Dictionary:
	var type_def: Dictionary = EnemyTypes.get_type(type_id)
	var hp := int(type_def.get("hp", 5))
	return {
		"uid": uid,
		"type": type_id,
		"pos": pos,
		"hp": hp,
		"max_hp": hp,
		"stun": 0,
		"turns_alive": 0,
		"acted_once": false,
	}

static func _place_items(floor_state: FloorState, item_ids: Array, rng: GameRng) -> void:
	var slots: Array = floor_state.free_floor_tiles()
	if slots.is_empty():
		return
	rng.shuffle(slots)
	var cursor := 0
	for item_id in item_ids:
		if cursor >= slots.size():
			break
		var pos: Vector2i = slots[cursor]
		cursor += 1
		floor_state.items.append({"id": String(item_id), "pos": pos})
