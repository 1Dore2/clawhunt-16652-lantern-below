class_name AiSystem
extends RefCounted

## Enemy decision making. Deterministic: all randomness goes through gs.rng.
## Every enemy gets `speed` actions per player turn (usually 1).

static func run_enemy_phase(gs) -> void:
	var snapshot: Array = gs.floor_state.enemies.duplicate()
	for enemy in snapshot:
		if gs.state != "playing":
			return
		if not gs.floor_state.enemies.has(enemy):
			continue
		_act_enemy(gs, enemy)

static func _act_enemy(gs, enemy: Dictionary) -> void:
	var type_def: Dictionary = EnemyTypes.get_type(String(enemy.get("type", "")))
	enemy["turns_alive"] = int(enemy.get("turns_alive", 0)) + 1
	var stun: int = int(enemy.get("stun", 0))
	if stun > 0:
		enemy["stun"] = stun - 1
		return
	enemy["skill_cd"] = maxi(0, int(enemy.get("skill_cd", 0)) - 1)
	if bool(type_def.get("slow", false)):
		if int(enemy["turns_alive"]) % 2 == 1:
			return
	var actions: int = int(type_def.get("speed", 1))
	for i in actions:
		if gs.state != "playing":
			return
		if not gs.floor_state.enemies.has(enemy):
			return
		_one_action(gs, enemy, type_def)

static func _one_action(gs, enemy: Dictionary, type_def: Dictionary) -> void:
	if EnemySkillSystem.try_use(gs, enemy, type_def):
		return
	var ai := String(type_def.get("ai", "chase"))
	var reach: int = int(type_def.get("reach", 1))
	var pos: Vector2i = enemy.get("pos", Vector2i.ZERO)
	var dist: int = GameGrid.manhattan(pos, gs.player_pos)
	match ai:
		"chase":
			if dist <= reach:
				_enemy_attack(gs, enemy, type_def)
			else:
				_step_toward(gs, enemy)
		"erratic":
			if dist <= reach and gs.rng.chance(55.0):
				_enemy_attack(gs, enemy, type_def)
			elif gs.rng.chance(55.0):
				_step_toward(gs, enemy)
			else:
				_step_random(gs, enemy)
		"ranged":
			if dist <= reach:
				_enemy_attack(gs, enemy, type_def)
			elif dist < 2:
				_step_away(gs, enemy)
			else:
				_step_toward(gs, enemy)
		"guard":
			if dist <= 4:
				if dist <= reach:
					_enemy_attack(gs, enemy, type_def)
				else:
					_step_toward(gs, enemy)
		"mimic":
			if not bool(enemy.get("acted_once", false)):
				if dist <= 1:
					enemy["acted_once"] = true
					gs.add_message("箱子张开了嘴——是伪箱！")
					gs.add_event({"type": "mimic_wake", "uid": int(enemy.get("uid", 0))})
			else:
				if dist <= reach:
					_enemy_attack(gs, enemy, type_def)
				else:
					_step_toward(gs, enemy)
		"stationary":
			if dist <= reach and gs.rng.chance(65.0):
				_enemy_attack(gs, enemy, type_def)
		"boss":
			_boss_action(gs, enemy, type_def, dist, reach)
		"skirmish":
			var flee := bool(type_def.get("flee_below_half", false)) and int(enemy.get("hp", 0)) * 2 < int(enemy.get("max_hp", 1))
			if dist <= reach and not flee:
				_enemy_attack(gs, enemy, type_def)
			elif flee:
				_step_away(gs, enemy)
			else:
				_step_toward(gs, enemy)
		_:
			if dist <= reach:
				_enemy_attack(gs, enemy, type_def)
			else:
				_step_toward(gs, enemy)

static func _boss_action(gs, enemy: Dictionary, type_def: Dictionary, dist: int, reach: int) -> void:
	if int(enemy.get("turns_alive", 0)) % 3 == 0:
		gs.add_message("灯芯之主喷出一圈烛火。")
		gs.add_event({"type": "boss_burst", "pos": [gs.player_pos.x, gs.player_pos.y]})
		if GameGrid.manhattan(enemy.get("pos", Vector2i.ZERO), gs.player_pos) <= 2:
			CombatSystem.damage_player(gs, 6, "boss_burst")
		return
	if dist <= reach:
		_enemy_attack(gs, enemy, type_def)
	else:
		_step_toward(gs, enemy)

static func _enemy_attack(gs, enemy: Dictionary, type_def: Dictionary) -> void:
	var atk: int = int(type_def.get("atk", 1))
	var dmg: int = atk - int(gs.defence)
	if dmg < 1:
		dmg = 1
	gs.add_event({"type": "enemy_attack", "uid": int(enemy.get("uid", 0))})
	CombatSystem.damage_player(gs, dmg, String(enemy.get("type", "")))

static func _can_stand(gs, pos: Vector2i) -> bool:
	if not gs.floor_state.in_bounds(pos):
		return false
	if not gs.floor_state.is_walkable(pos):
		return false
	if pos == gs.player_pos:
		return false
	if gs.floor_state.enemy_index_at(pos) >= 0:
		return false
	if gs.floor_state.has_npc_at(pos):
		return false
	return true

static func _step_toward(gs, enemy: Dictionary) -> void:
	var pos: Vector2i = enemy.get("pos", Vector2i.ZERO)
	var walkable := func(p: Vector2i) -> bool: return _can_stand(gs, p)
	var step: Vector2i = GameGrid.next_step(walkable, pos, gs.player_pos, gs.floor_state.width, gs.floor_state.height)
	if step == Vector2i.ZERO:
		return
	var nxt: Vector2i = pos + step
	if _can_stand(gs, nxt):
		enemy["pos"] = nxt
		gs.add_event({"type": "enemy_move", "uid": int(enemy.get("uid", 0)), "to": [nxt.x, nxt.y]})

static func _step_random(gs, enemy: Dictionary) -> void:
	var pos: Vector2i = enemy.get("pos", Vector2i.ZERO)
	var options: Array = []
	for d in GameConst.DIRS:
		if _can_stand(gs, pos + d):
			options.append(pos + d)
	if options.is_empty():
		return
	var nxt: Vector2i = gs.rng.pick(options)
	enemy["pos"] = nxt
	gs.add_event({"type": "enemy_move", "uid": int(enemy.get("uid", 0)), "to": [nxt.x, nxt.y]})

static func _step_away(gs, enemy: Dictionary) -> void:
	var pos: Vector2i = enemy.get("pos", Vector2i.ZERO)
	var best: Vector2i = pos
	var best_dist := GameGrid.manhattan(pos, gs.player_pos)
	for d in GameConst.DIRS:
		var cand: Vector2i = pos + d
		if not _can_stand(gs, cand):
			continue
		var d2: int = GameGrid.manhattan(cand, gs.player_pos)
		if d2 > best_dist:
			best_dist = d2
			best = cand
	if best != pos:
		enemy["pos"] = best
		gs.add_event({"type": "enemy_move", "uid": int(enemy.get("uid", 0)), "to": [best.x, best.y]})
