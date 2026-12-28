class_name CombatSystem
extends RefCounted

## Damage resolution, skills, item effects and equipment.
## All functions take the GameState instance as an untyped argument to avoid a
## cyclic class reference between GameState and this helper.

static func player_attack(gs, dir: Vector2i) -> bool:
	var target: Vector2i = gs.player_pos + dir
	var idx: int = gs.floor_state.enemy_index_at(target)
	if idx < 0:
		return false
	var enemy: Dictionary = gs.floor_state.enemies[idx]
	var type_def: Dictionary = EnemyTypes.get_type(String(enemy.get("type", "")))
	var dmg: int = int(gs.attack) - int(type_def.get("def", 0))
	if dmg < 1:
		dmg = 1
	gs.add_event({"type": "player_attack", "dir": [dir.x, dir.y], "uid": int(enemy.get("uid", 0))})
	damage_enemy(gs, enemy, dmg, "attack")
	return true

static func damage_enemy(gs, enemy: Dictionary, amount: int, source: String) -> void:
	if amount <= 0:
		return
	if not gs.floor_state.enemies.has(enemy):
		return
	enemy["hp"] = int(enemy.get("hp", 0)) - amount
	gs.stats["damage_dealt"] = int(gs.stats.get("damage_dealt", 0)) + amount
	var pos: Vector2i = enemy.get("pos", Vector2i.ZERO)
	gs.add_event({
		"type": "hit_enemy",
		"uid": int(enemy.get("uid", 0)),
		"pos": [pos.x, pos.y],
		"amount": amount,
		"source": source,
	})
	if int(enemy.get("hp", 0)) <= 0:
		_kill_enemy(gs, enemy)

static func _kill_enemy(gs, enemy: Dictionary) -> void:
	var type_def: Dictionary = EnemyTypes.get_type(String(enemy.get("type", "")))
	var pos: Vector2i = enemy.get("pos", Vector2i.ZERO)
	gs.stats["kills"] = int(gs.stats.get("kills", 0)) + 1
	gs.xp = int(gs.xp) + int(type_def.get("xp", 0))
	gs.gold = int(gs.gold) + int(type_def.get("gold", 0))
	gs.stats["gold_earned"] = int(gs.stats.get("gold_earned", 0)) + int(type_def.get("gold", 0))
	gs.add_message("击败了 %s。" % EnemyTypes.display_name(String(enemy.get("type", ""))))
	gs.add_event({"type": "enemy_died", "uid": int(enemy.get("uid", 0)), "pos": [pos.x, pos.y]})
	if gs.rng.chance(30.0):
		var drop_id: String = ItemDefs.roll_drop(int(gs.floor_index), gs.rng)
		gs.floor_state.items.append({"id": drop_id, "pos": pos})
		gs.add_event({"type": "drop", "item": drop_id, "pos": [pos.x, pos.y]})
	gs.floor_state.enemies.erase(enemy)
	gs.check_level_up()
	if bool(type_def.get("boss", false)):
		gs.state = "victory"
		gs.add_event({"type": "victory"})
		gs.add_message("灯芯之主倒下了。")

static func damage_player(gs, amount: int, source: String) -> void:
	if gs.state != "playing":
		return
	var dmg: int = maxi(0, amount)
	if int(gs.shield) > 0:
		var absorbed: int = mini(int(gs.shield), dmg)
		gs.shield = int(gs.shield) - absorbed
		dmg -= absorbed
		gs.add_event({"type": "shield_absorb", "amount": absorbed})
	if dmg > 0:
		gs.hp = int(gs.hp) - dmg
	gs.add_event({"type": "hit_player", "amount": dmg, "source": source})
	if int(gs.hp) <= 0:
		gs.hp = 0
		gs.state = "dead"
		gs.add_event({"type": "death"})
		gs.add_message("灯灭了。")

static func use_skill(gs, skill_id: String) -> bool:
	if not SkillDefs.exists(skill_id):
		return false
	var cost: int = SkillDefs.cost(skill_id)
	if int(gs.cooldowns.get(skill_id, 0)) > 0:
		gs.add_message(DialogueData.ON_COOLDOWN)
		return false
	if int(gs.energy) < cost:
		gs.add_message(DialogueData.NO_ENERGY)
		return false
	gs.energy = int(gs.energy) - cost
	gs.cooldowns[skill_id] = SkillDefs.cooldown(skill_id)
	gs.stats["skills_used"] = int(gs.stats.get("skills_used", 0)) + 1
	var uses_before: int = int(gs.skill_uses.get(skill_id, 0))
	var mastery: int = SkillDefs.mastery_level(uses_before)
	gs.skill_uses[skill_id] = uses_before + 1
	gs.add_event({"type": "skill", "id": skill_id, "mastery": mastery})
	match skill_id:
		"dash":
			_skill_dash(gs)
		"burst":
			_skill_burst(gs, 9 + 3 * (mastery - 1))
		"ward":
			gs.shield = int(gs.shield) + 6 + 3 * (mastery - 1)
			gs.add_event({"type": "shield_gain", "amount": int(gs.shield)})
		"flare":
			_skill_flare(gs, mastery)
	return true

static func _skill_dash(gs) -> void:
	var facing: Vector2i = gs.facing
	if facing == Vector2i.ZERO:
		facing = Vector2i(0, 1)
	var pos: Vector2i = gs.player_pos
	var moved := 0
	for step in range(1, 4):
		var nxt: Vector2i = pos + facing
		if not gs.floor_state.in_bounds(nxt):
			break
		if not gs.floor_state.is_walkable(nxt):
			break
		var ei: int = gs.floor_state.enemy_index_at(nxt)
		if ei >= 0:
			damage_enemy(gs, gs.floor_state.enemies[ei], 2, "dash")
			break
		if gs.floor_state.has_npc_at(nxt):
			break
		pos = nxt
		moved += 1
	if moved > 0:
		gs.player_pos = pos
		gs.add_event({"type": "move", "to": [pos.x, pos.y]})
		gs.apply_tile_effect(pos)

static func _skill_burst(gs, damage: int = 9) -> void:
	var targets: Array = []
	for enemy in gs.floor_state.enemies:
		var d: int = GameGrid.chebyshev(enemy.get("pos", Vector2i.ZERO), gs.player_pos)
		if d <= 1:
			targets.append(enemy)
	for enemy in targets:
		damage_enemy(gs, enemy, damage, "burst")

static func _skill_flare(gs, mastery: int = 1) -> void:
	gs.floor_state.revealed = true
	var targets: Array = []
	for enemy in gs.floor_state.enemies:
		if GameGrid.manhattan(enemy.get("pos", Vector2i.ZERO), gs.player_pos) <= 2:
			targets.append(enemy)
	for enemy in targets:
		enemy["stun"] = int(enemy.get("stun", 0)) + mastery
	gs.add_event({"type": "flare", "stunned": targets.size()})

static func use_item(gs, item_id: String) -> bool:
	if not gs.inventory.has(item_id):
		return false
	var def: Dictionary = ItemDefs.get_item(item_id)
	var effect := String(def.get("effect", ""))
	var amount := int(def.get("amount", 0))
	match effect:
		"heal":
			gs.hp = mini(int(gs.max_hp), int(gs.hp) + amount)
		"energy":
			gs.energy = mini(int(gs.max_energy), int(gs.energy) + amount)
		"stun_adjacent":
			for enemy in gs.floor_state.enemies:
				if GameGrid.chebyshev(enemy.get("pos", Vector2i.ZERO), gs.player_pos) <= 1:
					enemy["stun"] = int(enemy.get("stun", 0)) + amount
		"damage_adjacent":
			var targets: Array = []
			for enemy in gs.floor_state.enemies:
				if GameGrid.chebyshev(enemy.get("pos", Vector2i.ZERO), gs.player_pos) <= 1:
					targets.append(enemy)
			for enemy in targets:
				damage_enemy(gs, enemy, amount, "item")
				if gs.floor_state.enemies.has(enemy):
					StatusSystem.apply_burn(enemy, 2)
		"reveal":
			gs.floor_state.revealed = true
		_:
			return false
	gs.inventory.erase(item_id)
	gs.stats["items_used"] = int(gs.stats.get("items_used", 0)) + 1
	gs.add_event({"type": "use_item", "id": item_id})
	gs.add_message("使用了 %s。" % ItemDefs.display_name(item_id))
	return true

static func apply_equipment(gs, item_id: String) -> void:
	var def: Dictionary = ItemDefs.get_item(item_id)
	var amount := int(def.get("amount", 0))
	match String(def.get("effect", "")):
		"atk_up":
			gs.attack = int(gs.attack) + amount
		"def_up":
			gs.defence = int(gs.defence) + amount
		"max_energy_up":
			gs.max_energy = int(gs.max_energy) + amount
			gs.energy = mini(int(gs.max_energy), int(gs.energy) + amount)
		"max_hp_up":
			gs.max_hp = int(gs.max_hp) + amount
			gs.hp = mini(int(gs.max_hp), int(gs.hp) + amount)
		_:
			pass
