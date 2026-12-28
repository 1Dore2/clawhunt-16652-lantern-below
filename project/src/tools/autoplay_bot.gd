class_name AutoplayBot
extends RefCounted

## Deterministic scripted player used to record trajectories.
## It reads only GameState (no UI), so the same seed always yields the same run.

var gs: GameState

func _init(state: GameState = null) -> void:
	gs = state

func next_action() -> Dictionary:
	if gs == null or gs.state != "playing":
		return {"type": "wait"}
	var adjacent: Array = []
	var neighbours8: Array = []
	for enemy in gs.floor_state.enemies:
		var enemy_pos: Vector2i = enemy.get("pos", Vector2i.ZERO)
		if GameGrid.chebyshev(enemy_pos, gs.player_pos) <= 1:
			neighbours8.append(enemy)
		if GameGrid.manhattan(enemy_pos, gs.player_pos) <= 1:
			adjacent.append(enemy)
	if not neighbours8.is_empty() and _can_skill("burst") and (neighbours8.size() >= 2 or gs.hp * 2 < gs.max_hp):
		return {"type": "skill", "id": "burst"}
	if not adjacent.is_empty():
		if gs.hp * 3 < gs.max_hp and _can_skill("ward"):
			return {"type": "skill", "id": "ward"}
		var target: Dictionary = adjacent[0]
		var dir: Vector2i = GameGrid.direction_between(gs.player_pos, target.get("pos", gs.player_pos))
		return {"type": "move", "dir": dir}
	if gs.hp * 2 <= gs.max_hp:
		var potion := _find_item("potion_large")
		if potion == "":
			potion = _find_item("potion_small")
		if potion != "":
			return {"type": "use_item", "id": potion}
	if _can_skill("flare") and _nearest_distance() <= 2:
		return {"type": "skill", "id": "flare"}
	if not gs.floor_state.enemies.is_empty():
		var nearest: Dictionary = _nearest_enemy()
		var step: Vector2i = _step_toward(nearest.get("pos", gs.player_pos))
		if step != Vector2i.ZERO:
			return {"type": "move", "dir": step}
		return {"type": "wait"}
	if gs.floor_state.stair_pos.x >= 0:
		var step2: Vector2i = _step_toward(gs.floor_state.stair_pos)
		if step2 != Vector2i.ZERO:
			return {"type": "move", "dir": step2}
		return {"type": "wait"}
	return {"type": "wait"}

func _can_skill(skill_id: String) -> bool:
	if int(gs.cooldowns.get(skill_id, 0)) > 0:
		return false
	return int(gs.energy) >= SkillDefs.cost(skill_id)

func _find_item(item_id: String) -> String:
	if gs.inventory.has(item_id):
		return item_id
	return ""

func _nearest_enemy() -> Dictionary:
	var best: Dictionary = {}
	var best_dist := 999999
	for enemy in gs.floor_state.enemies:
		var d: int = GameGrid.manhattan(enemy.get("pos", Vector2i.ZERO), gs.player_pos)
		if d < best_dist:
			best_dist = d
			best = enemy
	return best

func _nearest_distance() -> int:
	var best := 999999
	for enemy in gs.floor_state.enemies:
		best = mini(best, GameGrid.manhattan(enemy.get("pos", Vector2i.ZERO), gs.player_pos))
	return best

func _step_toward(target: Vector2i) -> Vector2i:
	var fs: FloorState = gs.floor_state
	var walkable := func(p: Vector2i) -> bool:
		return fs.is_walkable(p) and fs.enemy_index_at(p) < 0 and not fs.has_npc_at(p)
	return GameGrid.next_step(walkable, gs.player_pos, target, fs.width, fs.height)
