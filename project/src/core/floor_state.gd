class_name FloorState
extends RefCounted

## Mutable runtime state of one floor: tiles, enemies, ground items, NPC.

var index: int = 1
var scene_id: String = ""
var name: String = ""
var width: int = GameConst.GRID_W
var height: int = GameConst.GRID_H
var cells: PackedByteArray = PackedByteArray()
var start_pos: Vector2i = Vector2i.ZERO
var stair_pos: Vector2i = Vector2i(-1, -1)
var enemies: Array = []
var items: Array = []
var npc: Dictionary = {}
var next_uid: int = 1
var revealed: bool = false

func tile_index(pos: Vector2i) -> int:
	return pos.y * width + pos.x

func in_bounds(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.y >= 0 and pos.x < width and pos.y < height

func tile_at(pos: Vector2i) -> int:
	if not in_bounds(pos):
		return GameConst.TILE_WALL
	return int(cells[tile_index(pos)])

func set_tile(pos: Vector2i, value: int) -> void:
	if in_bounds(pos):
		cells[tile_index(pos)] = value

func is_walkable(pos: Vector2i) -> bool:
	if not in_bounds(pos):
		return false
	return GameConst.is_walkable_tile(tile_at(pos))

func enemy_index_at(pos: Vector2i) -> int:
	for i in enemies.size():
		var enemy: Dictionary = enemies[i]
		if enemy.get("pos", Vector2i(-9, -9)) == pos:
			return i
	return -1

func enemy_at(pos: Vector2i) -> Dictionary:
	var idx := enemy_index_at(pos)
	if idx >= 0:
		return enemies[idx]
	return {}

func item_index_at(pos: Vector2i) -> int:
	for i in items.size():
		if items[i].get("pos", Vector2i(-9, -9)) == pos:
			return i
	return -1

func has_npc_at(pos: Vector2i) -> bool:
	return not npc.is_empty() and npc.get("pos", Vector2i(-9, -9)) == pos

func is_blocked(pos: Vector2i) -> bool:
	if not is_walkable(pos):
		return true
	if enemy_index_at(pos) >= 0:
		return true
	if has_npc_at(pos):
		return true
	return false

func remove_enemy_at(pos: Vector2i) -> bool:
	var idx := enemy_index_at(pos)
	if idx < 0:
		return false
	enemies.remove_at(idx)
	return true

func remove_item_at(pos: Vector2i) -> String:
	var idx := item_index_at(pos)
	if idx < 0:
		return ""
	var item_id := String(items[idx].get("id", ""))
	items.remove_at(idx)
	return item_id

func free_floor_tiles() -> Array:
	## Floor tiles (plain floor or lantern) that are not occupied.
	var out: Array = []
	for y in height:
		for x in width:
			var pos := Vector2i(x, y)
			var tile := tile_at(pos)
			if tile != GameConst.TILE_FLOOR and tile != GameConst.TILE_LANTERN:
				continue
			if pos == start_pos:
				continue
			if enemy_index_at(pos) >= 0:
				continue
			if item_index_at(pos) >= 0:
				continue
			if has_npc_at(pos):
				continue
			out.append(pos)
	return out

func snapshot() -> Dictionary:
	## Presentation friendly summary written into state.jsonl.
	var enemy_rows: Array = []
	for enemy in enemies:
		enemy_rows.append({
			"uid": int(enemy.get("uid", 0)),
			"type": String(enemy.get("type", "")),
			"pos": [int(enemy["pos"].x), int(enemy["pos"].y)],
			"hp": int(enemy.get("hp", 0)),
			"stun": int(enemy.get("stun", 0)),
		})
	var item_rows: Array = []
	for item in items:
		item_rows.append({
			"id": String(item.get("id", "")),
			"pos": [int(item["pos"].x), int(item["pos"].y)],
		})
	return {
		"floor": index,
		"scene_id": scene_id,
		"enemies": enemy_rows,
		"items": item_rows,
		"stair": [int(stair_pos.x), int(stair_pos.y)],
	}
