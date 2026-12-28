class_name EnemySkillSystem
extends RefCounted

## Lets an enemy take its special action when the cooldown is ready and the
## player is inside the skill's reach.

static func try_use(gs, enemy: Dictionary, type_def: Dictionary) -> bool:
	var skill_id: String = EnemySkillData.skill_for(String(enemy.get("type", "")))
	if skill_id == "":
		return false
	if int(enemy.get("skill_cd", 0)) > 0:
		return false
	var skill: Dictionary = EnemySkillData.get_skill(skill_id)
	if skill.is_empty():
		return false
	var reach: int = int(skill.get("reach", 1))
	var dist: int = GameGrid.manhattan(enemy.get("pos", Vector2i.ZERO), gs.player_pos)
	if reach > 0 and dist > reach:
		return false
	if not _apply(gs, enemy, skill):
		return false
	enemy["skill_cd"] = int(skill.get("cooldown", 5))
	gs.add_message("%s：%s" % [EnemyTypes.display_name(String(enemy.get("type", ""))), String(skill.get("text", ""))])
	gs.add_event({"type": "enemy_skill", "uid": int(enemy.get("uid", 0)), "skill": skill_id})
	return true

static func _apply(gs, enemy: Dictionary, skill: Dictionary) -> bool:
	var amount: int = int(skill.get("amount", 0))
	match String(skill.get("effect", "")):
		"damage":
			CombatSystem.damage_player(gs, amount, "enemy_skill")
			return true
		"drain":
			CombatSystem.damage_player(gs, amount, "enemy_skill")
			enemy["hp"] = mini(int(enemy.get("max_hp", 1)), int(enemy.get("hp", 0)) + amount)
			return true
		"heal_self":
			if int(enemy.get("hp", 0)) >= int(enemy.get("max_hp", 1)):
				return false
			enemy["hp"] = mini(int(enemy.get("max_hp", 1)), int(enemy.get("hp", 0)) + amount)
			return true
		"drain_energy":
			if int(gs.energy) <= 0:
				return false
			gs.energy = maxi(0, int(gs.energy) - amount)
			return true
		"steal_gold":
			if int(gs.gold) <= 0:
				return false
			var taken: int = mini(amount, int(gs.gold))
			gs.gold = int(gs.gold) - taken
			return true
		"summon":
			return _summon(gs, enemy)
		"blink":
			return _blink(gs, enemy)
		_:
			return false

static func _summon(gs, enemy: Dictionary) -> bool:
	var spots: Array = []
	var pos: Vector2i = enemy.get("pos", Vector2i.ZERO)
	for d in GameConst.DIRS:
		var nxt: Vector2i = pos + d
		if not gs.floor_state.in_bounds(nxt):
			continue
		if not gs.floor_state.is_walkable(nxt):
			continue
		if gs.floor_state.enemy_index_at(nxt) >= 0 or gs.floor_state.has_npc_at(nxt) or nxt == gs.player_pos:
			continue
		if gs.floor_state.item_index_at(nxt) >= 0:
			continue
		spots.append(nxt)
	if spots.is_empty():
		return false
	var spot: Vector2i = gs.rng.pick(spots)
	var new_enemy: Dictionary = FloorBuilder.make_enemy("imp", spot, gs.floor_state.next_uid)
	gs.floor_state.next_uid += 1
	gs.floor_state.enemies.append(new_enemy)
	gs.add_event({"type": "spawn", "uid": int(new_enemy.uid), "pos": [spot.x, spot.y], "enemy": "imp"})
	return true

static func _blink(gs, enemy: Dictionary) -> bool:
	var spots: Array = []
	for d in GameConst.DIRS:
		var nxt: Vector2i = gs.player_pos + d
		if not gs.floor_state.in_bounds(nxt):
			continue
		if not gs.floor_state.is_walkable(nxt):
			continue
		if gs.floor_state.enemy_index_at(nxt) >= 0 or gs.floor_state.has_npc_at(nxt):
			continue
		spots.append(nxt)
	if spots.is_empty():
		return false
	var dest: Vector2i = gs.rng.pick(spots)
	enemy["pos"] = dest
	gs.add_event({"type": "enemy_move", "uid": int(enemy.get("uid", 0)), "to": [dest.x, dest.y]})
	return true
