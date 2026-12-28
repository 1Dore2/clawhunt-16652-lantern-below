class_name SpawnerSystem
extends RefCounted

## Keeps a floor populated while it is still being fought over.
## Every SPAWN_INTERVAL floor turns, if enemies remain and there are fewer than
## MAX_ALIVE, one new enemy appears on a free tile at least 5 steps from the player.

const SPAWN_INTERVAL := 15
const MAX_ALIVE := 4
const MIN_DISTANCE := 5

static func tick(gs) -> int:
	## Returns the number of enemies spawned (0 or 1).
	if gs.floor_index >= 6:
		return 0
	if gs.floor_turn % SPAWN_INTERVAL != 0:
		return 0
	var alive: int = gs.floor_state.enemies.size()
	if alive == 0 or alive >= MAX_ALIVE:
		return 0
	var pos: Variant = _pick_spawn_tile(gs)
	if pos == null:
		return 0
	var type_id: String = _pick_type(gs)
	var enemy: Dictionary = FloorBuilder.make_enemy(type_id, pos, gs.floor_state.next_uid)
	gs.floor_state.next_uid += 1
	gs.floor_state.enemies.append(enemy)
	gs.add_event({"type": "spawn", "uid": int(enemy.get("uid", 0)), "pos": [pos.x, pos.y], "enemy": type_id})
	gs.add_message("暗处又爬出来一只 %s。" % EnemyTypes.display_name(type_id))
	return 1

static func _pick_spawn_tile(gs) -> Variant:
	var candidates: Array = []
	var fs: FloorState = gs.floor_state
	for y in fs.height:
		for x in fs.width:
			var pos := Vector2i(x, y)
			var tile: int = fs.tile_at(pos)
			if tile != GameConst.TILE_FLOOR and tile != GameConst.TILE_LANTERN:
				continue
			if fs.enemy_index_at(pos) >= 0 or fs.item_index_at(pos) >= 0:
				continue
			if fs.has_npc_at(pos):
				continue
			if GameGrid.manhattan(pos, gs.player_pos) < MIN_DISTANCE:
				continue
			candidates.append(pos)
	if candidates.is_empty():
		return null
	return gs.rng.pick(candidates)

static func _pick_type(gs) -> String:
	var pool: Array = []
	var legend: Dictionary = LevelData.legend(gs.floor_index)
	for key in legend:
		pool.append(String(legend[key]))
	if pool.is_empty():
		pool = ["slime"]
	return String(gs.rng.pick(pool))
