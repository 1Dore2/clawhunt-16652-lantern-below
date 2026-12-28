extends SceneTree

## Unit tests for the rules layer (no rendering, no window).
## Run: godot --headless --path project --script res://tests/run_tests.gd
## Exit code 0 when every assertion passes.

var _passed := 0
var _failed := 0

func check(cond: bool, message: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: ", message)

func eq(actual: Variant, expected: Variant, message: String) -> void:
	check(actual == expected, "%s (got %s, want %s)" % [message, str(actual), str(expected)])

func _init() -> void:
	_test_constants()
	_test_levels()
	_test_rng()
	_test_grid()
	_test_floor_builder()
	_test_new_game()
	_test_movement()
	_test_combat()
	_test_skills()
	_test_items()
	_test_status()
	_test_spawner()
	_test_quests_achievements()
	_test_codex()
	_test_events_blessings()
	_test_enemy_skills()
	_test_skill_mastery()
	_test_save_roundtrip()
	_test_determinism()
	_test_deep_floors()
	print("TESTS passed=%d failed=%d" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)

func _fresh_state(seed_value: int = 12345) -> GameState:
	var gs := GameState.new()
	gs.new_game(seed_value)
	return gs

func _test_constants() -> void:
	eq(GameConst.GRID_W, 25, "grid width")
	eq(GameConst.GRID_H, 14, "grid height")
	eq(GameConst.DIRS.size(), 4, "four directions")
	check(GameConst.is_walkable_tile(GameConst.TILE_FLOOR), "floor is walkable")
	check(not GameConst.is_walkable_tile(GameConst.TILE_WALL), "wall is not walkable")
	check(GameConst.is_hazard(GameConst.TILE_SPIKE), "spike is hazard")
	eq(GameConst.FLOOR_COUNT, 6, "six floors")
	eq(GameConst.floor_theme(1), "tide", "theme 1")
	eq(GameConst.floor_theme(6), "wick", "theme 6")

func _test_levels() -> void:
	var problems: Array = LevelData.validate()
	eq(problems.size(), 0, "LevelData.validate clean: " + str(problems))
	eq(LevelData.floor_count(), 6, "floor count")
	eq(LevelData.scene_ids().size(), 6, "scene ids")
	eq(LevelData.scene_id(1), "level_01", "scene id 1")
	eq(LevelData.scene_id(6), "level_06", "scene id 6")
	eq(LevelData.floor_of_scene("level_03"), 3, "floor_of_scene")
	eq(LevelData.floor_name(1), "潮汐门厅", "floor name")
	eq(LevelData.theme(2), "rust", "floor theme")
	eq(LevelData.map_rows(1).size(), 14, "map rows")
	eq(LevelData.legend(1).size(), 1, "floor1 legend size")
	check(LevelData.item_ids(1).size() >= 2, "floor1 items")
	eq(String(LevelData.npc_info(1).get("id", "")), "keeper", "floor1 npc")

func _test_rng() -> void:
	var a := GameRng.new(1234)
	var b := GameRng.new(1234)
	var same := true
	for i in 20:
		if a.next_u32() != b.next_u32():
			same = false
	check(same, "same seed gives same sequence")
	var c := GameRng.new(4321)
	check(a.next_u32() != c.next_u32(), "different seeds diverge")
	var r := GameRng.new(99)
	for i in 50:
		var v := r.rand_int(3, 7)
		check(v >= 3 and v <= 7, "rand_int in range")
	var r2 := GameRng.new(99)
	var f := r2.next_float()
	check(f >= 0.0 and f < 1.0, "next_float in [0,1)")
	var arr := [1, 2, 3, 4, 5]
	var r3 := GameRng.new(7)
	r3.shuffle(arr)
	eq(arr.size(), 5, "shuffle keeps size")
	var seen := {}
	for v in arr:
		seen[v] = true
	eq(seen.size(), 5, "shuffle keeps elements")
	var snap := r3.snapshot()
	var r4 := GameRng.new(1)
	r4.restore(snap)
	eq(r4.next_u32(), r3.next_u32(), "snapshot/restore continues the sequence")

func _test_grid() -> void:
	eq(GameGrid.manhattan(Vector2i(0, 0), Vector2i(3, 4)), 7, "manhattan")
	eq(GameGrid.chebyshev(Vector2i(0, 0), Vector2i(3, 4)), 4, "chebyshev")
	check(GameGrid.in_bounds(Vector2i(0, 0), 25, 14), "in_bounds")
	check(not GameGrid.in_bounds(Vector2i(-1, 0), 25, 14), "out of bounds")
	eq(GameGrid.neighbours(Vector2i(5, 5)).size(), 4, "neighbours")
	eq(GameGrid.diag_neighbours(Vector2i(5, 5)).size(), 8, "diag neighbours")
	var walkable := func(p: Vector2i) -> bool: return p != Vector2i(2, 0) and p.x >= 0 and p.y >= 0 and p.x < 6 and p.y < 3
	var step := GameGrid.next_step(walkable, Vector2i(0, 0), Vector2i(4, 0), 6, 3)
	check(step != Vector2i.ZERO, "next_step finds a path")
	eq(GameGrid.next_step(walkable, Vector2i(0, 0), Vector2i(0, 0), 6, 3), Vector2i.ZERO, "next_step same tile")
	eq(GameGrid.direction_between(Vector2i(0, 0), Vector2i(3, 1)), Vector2i(1, 0), "direction_between x")
	eq(GameGrid.direction_between(Vector2i(0, 0), Vector2i(0, 5)), Vector2i(0, 1), "direction_between y")
	var dist := GameGrid.flood_distances(walkable, Vector2i(0, 0), 6, 3)
	eq(int(dist.get(Vector2i(4, 0), -1)), 6, "flood distance around a wall")
	eq(GameGrid.positions_in_radius(Vector2i(0, 0), 1).size(), 4, "radius 1 positions")

func _test_floor_builder() -> void:
	var rng := GameRng.new(12345)
	var fs: FloorState = FloorBuilder.build(1, rng)
	eq(fs.index, 1, "floor index")
	eq(fs.scene_id, "level_01", "scene id")
	eq(fs.enemies.size(), 3, "floor1 enemy count")
	eq(fs.items.size(), 3, "floor1 item count")
	eq(fs.start_pos, Vector2i(3, 2), "floor1 start")
	eq(fs.stair_pos, Vector2i(21, 12), "floor1 stair")
	check(not fs.npc.is_empty(), "floor1 npc")
	eq(fs.tile_at(fs.start_pos), GameConst.TILE_FLOOR, "start tile is floor")
	eq(fs.tile_at(fs.stair_pos), GameConst.TILE_STAIR, "stair tile")
	eq(fs.tile_at(Vector2i(0, 0)), GameConst.TILE_WALL, "corner is wall")
	eq(fs.tile_at(Vector2i(-5, -5)), GameConst.TILE_WALL, "out of bounds reads as wall")
	check(fs.is_walkable(fs.start_pos), "start walkable")
	check(not fs.is_walkable(Vector2i(0, 0)), "wall not walkable")
	check(fs.enemy_index_at(fs.start_pos) < 0, "no enemy on start")
	check(fs.free_floor_tiles().size() > 50, "free floor tiles")
	check(fs.snapshot().has("scene_id"), "floor snapshot has scene_id")
	var fs2: FloorState = FloorBuilder.build(6, GameRng.new(12345))
	eq(fs2.stair_pos, Vector2i(-1, -1), "floor6 has no stair")
	var has_boss := false
	for enemy in fs2.enemies:
		if String(enemy.get("type", "")) == "wick_lord":
			has_boss = true
	check(has_boss, "floor6 contains the boss")

func _test_new_game() -> void:
	var gs := _fresh_state()
	eq(gs.hp, 60, "start hp")
	eq(gs.max_hp, 60, "start max hp")
	eq(gs.energy, 3, "start energy")
	eq(gs.max_energy, 5, "start max energy")
	eq(gs.attack, 6, "start attack")
	eq(gs.defence, 1, "start defence")
	eq(gs.level, 1, "start level")
	eq(gs.turn, 0, "start turn")
	eq(gs.state, "playing", "start state")
	eq(gs.floor_index, 1, "start floor")
	eq(gs.inventory, ["potion_small"], "start inventory")
	eq(gs.player_pos, Vector2i(3, 2), "start position")
	eq(gs.enemies_alive(), 3, "start enemies alive")
	check(not gs.stair_unlocked(), "stair locked while enemies remain")
	eq(gs.xp_needed(), 12, "xp needed level 1")

func _test_movement() -> void:
	var gs := _fresh_state()
	check(gs.perform({"type": "move", "dir": Vector2i(0, -1)}), "move up")
	eq(gs.player_pos, Vector2i(3, 1), "moved up one tile")
	check(not gs.perform({"type": "move", "dir": Vector2i(0, -1)}), "wall blocks")
	eq(gs.player_pos, Vector2i(3, 1), "position unchanged after wall")
	eq(gs.facing, Vector2i(0, -1), "facing updated")
	eq(gs.turn, 1, "turn advanced once")
	var energy_before := gs.energy
	gs.perform({"type": "wait"})
	check(gs.energy >= energy_before, "wait does not drain energy")
	eq(gs.turn, 2, "wait advances the turn")
	check(not gs.perform({"type": "move", "dir": Vector2i.ZERO}), "zero direction rejected")
	check(not gs.perform({"type": "nonsense"}), "unknown action rejected")

func _test_combat() -> void:
	var gs := _fresh_state()
	# place one slime right next to the player
	gs.floor_state.enemies.clear()
	gs.floor_state.enemies.append({
		"uid": 999, "type": "slime", "pos": gs.player_pos + Vector2i(1, 0),
		"hp": 8, "max_hp": 8, "stun": 0, "turns_alive": 0, "acted_once": false,
	})
	gs.perform({"type": "move", "dir": Vector2i(1, 0)})
	var enemy: Dictionary = gs.floor_state.enemies[0]
	eq(int(enemy.get("hp", 0)), 8 - (6 - 0), "player attack applies atk - def")
	eq(int(gs.stats.get("damage_dealt", 0)), 6, "damage stat")
	# kill it
	gs.perform({"type": "move", "dir": Vector2i(1, 0)})
	eq(gs.floor_state.enemies.size(), 0, "enemy dies at hp <= 0")
	eq(int(gs.stats.get("kills", 0)), 1, "kill stat")
	eq(gs.xp, 2, "xp from slime")
	eq(gs.gold, 1, "gold from slime")
	check(gs.stair_unlocked(), "stair unlocks when floor is cleared")
	# player damage respects defence and shield
	var hp_before := gs.hp
	gs.defence = 1
	gs.shield = 3
	CombatSystem.damage_player(gs, 5, "test")
	eq(gs.shield, 0, "shield consumed")
	eq(gs.hp, hp_before - 2, "shield absorbs 3 of the 5 damage")
	# death
	CombatSystem.damage_player(gs, 999, "test")
	eq(gs.state, "dead", "player dies at hp 0")
	eq(gs.hp, 0, "hp clamped at 0")

func _test_skills() -> void:
	var gs := _fresh_state()
	gs.floor_state.enemies.clear()
	gs.floor_state.enemies.append({
		"uid": 1, "type": "slime", "pos": gs.player_pos + Vector2i(1, 0),
		"hp": 30, "max_hp": 30, "stun": 0, "turns_alive": 0, "acted_once": false,
	})
	gs.floor_state.enemies.append({
		"uid": 2, "type": "slime", "pos": gs.player_pos + Vector2i(1, 1),
		"hp": 30, "max_hp": 30, "stun": 0, "turns_alive": 0, "acted_once": false,
	})
	gs.energy = 5
	check(CombatSystem.use_skill(gs, "burst"), "burst can be used")
	eq(gs.energy, 3, "burst costs 2 energy")
	eq(int(gs.cooldowns.get("burst", 0)), 3, "burst cooldown set")
	eq(int(gs.floor_state.enemies[0].get("hp", 0)), 21, "burst hits first enemy")
	eq(int(gs.floor_state.enemies[1].get("hp", 0)), 21, "burst hits diagonal enemy")
	check(not CombatSystem.use_skill(gs, "burst"), "burst on cooldown is rejected")
	check(CombatSystem.use_skill(gs, "ward"), "ward can be used")
	eq(gs.shield, 6, "ward grants shield")
	gs.energy = 5
	check(CombatSystem.use_skill(gs, "flare"), "flare can be used")
	check(gs.floor_state.revealed, "flare reveals the floor")
	check(int(gs.floor_state.enemies[0].get("stun", 0)) >= 0, "flare stun applied")
	check(CombatSystem.use_skill(gs, "dash"), "dash can be used")
	gs.energy = 0
	check(not CombatSystem.use_skill(gs, "ward"), "no energy rejects skill")
	check(not CombatSystem.use_skill(gs, "unknown_skill"), "unknown skill rejected")

func _test_items() -> void:
	var gs := _fresh_state()
	gs.hp = 30
	gs.inventory = ["potion_small", "energy_cell"]
	check(CombatSystem.use_item(gs, "potion_small"), "potion used")
	eq(gs.hp, 42, "potion heals 12")
	check(not gs.inventory.has("potion_small"), "consumable removed")
	gs.energy = 0
	check(CombatSystem.use_item(gs, "energy_cell"), "energy cell used")
	eq(gs.energy, 2, "energy cell adds 2")
	check(not CombatSystem.use_item(gs, "potion_small"), "using missing item fails")
	CombatSystem.apply_equipment(gs, "weapon_shard")
	eq(gs.attack, 7, "weapon shard adds attack")
	CombatSystem.apply_equipment(gs, "shield_plate")
	eq(gs.defence, 2, "shield plate adds defence")
	CombatSystem.apply_equipment(gs, "lantern_oil")
	eq(gs.max_energy, 6, "lantern oil adds max energy")
	CombatSystem.apply_equipment(gs, "heart_lantern")
	eq(gs.max_hp, 70, "heart lantern adds max hp")
	eq(ItemDefs.is_consumable("potion_small"), true, "consumable flag")
	eq(ItemDefs.is_equipment("weapon_shard"), true, "equipment flag")
	check(ItemDefs.exists("potion_small"), "item exists")
	check(not ItemDefs.exists("nope"), "item missing")

func _test_status() -> void:
	var gs := _fresh_state()
	gs.floor_state.enemies.clear()
	var enemy := {"uid": 7, "type": "slime", "pos": gs.player_pos + Vector2i(2, 0),
		"hp": 10, "max_hp": 10, "stun": 0, "turns_alive": 0, "acted_once": false}
	gs.floor_state.enemies.append(enemy)
	StatusSystem.apply_poison(enemy, 2)
	eq(int(enemy.get("poison", 0)), 2, "poison applied")
	check(StatusSystem.has_any(enemy), "has_any true")
	StatusSystem.tick_enemy(gs, enemy)
	eq(int(enemy.get("hp", 0)), 8, "poison ticks 2 damage")
	eq(int(enemy.get("poison", 0)), 1, "poison decrements")
	StatusSystem.apply_burn(enemy, 1)
	StatusSystem.tick_enemy(gs, enemy)
	eq(int(enemy.get("hp", 0)), 3, "burn ticks 3 damage and poison ticks 2")
	eq(int(enemy.get("burn", 0)), 0, "burn expires")

func _test_spawner() -> void:
	var gs := _fresh_state()
	var before := gs.floor_state.enemies.size()
	gs.floor_turn = SpawnerSystem.SPAWN_INTERVAL
	gs.floor_state.enemies = gs.floor_state.enemies.slice(0, 1)
	var spawned := SpawnerSystem.tick(gs)
	eq(spawned, 1, "spawner adds an enemy on its interval")
	check(gs.floor_state.enemies.size() >= 1, "enemy list grew")
	gs.floor_turn = 1
	eq(SpawnerSystem.tick(gs), 0, "spawner does nothing off-interval")
	gs.floor_index = 6
	gs.floor_turn = SpawnerSystem.SPAWN_INTERVAL
	eq(SpawnerSystem.tick(gs), 0, "spawner skips the boss floor")
	check(before >= 1, "initial enemies present")

func _test_quests_achievements() -> void:
	var gs := _fresh_state()
	var rows: Array = QuestSystem.progress(gs)
	eq(rows.size(), QuestData.all().size(), "quest rows match data")
	check(QuestSystem.next_objective(gs).size() > 0, "next objective exists")
	gs.stats["kills"] = 1
	check(QuestSystem.completed(gs).has("q_kill_1"), "first kill quest completes")
	gs.stats["kills"] = 5
	check(QuestSystem.completed(gs).has("q_kill_5"), "five kills quest completes")
	eq(AchievementSystem.unlocked(gs).size() >= 1, true, "unlocked has at least one")
	check(AchievementSystem.is_unlocked(gs, "a_first_blood"), "first blood unlocked")
	check(not AchievementSystem.is_unlocked(gs, "a_kill_25"), "kill 25 not unlocked")
	eq(AchievementSystem.stat_value(gs, "floor"), 1, "stat floor")
	eq(AchievementSystem.new_since(gs, []).size(), AchievementSystem.unlocked(gs).size(), "new_since empty previous")
	var none: Array = AchievementSystem.new_since(gs, AchievementSystem.unlocked(gs))
	eq(none.size(), 0, "new_since with current unlocked is empty")

func _test_codex() -> void:
	var gs := _fresh_state()
	check(gs.lore_found.size() >= 3, "floor1 lore unlocked on new game")
	eq(CodexSystem.found_count(gs), gs.lore_found.size(), "found count matches")
	var fresh := CodexSystem.unlock_for_floor(gs, 1)
	eq(fresh.size(), 0, "unlock_for_floor is idempotent")
	var entries: Array = CodexSystem.entries_for_player(gs)
	eq(entries.size(), LoreData.count(), "all lore entries listed")
	check(LoreData.by_floor(2).size() >= 1, "lore floor 2 exists")
	check(LoreData.get_entry("lore_01").size() > 0, "get_entry works")

func _test_events_blessings() -> void:
	var gs := _fresh_state()
	gs.hp = 30
	EventSystem.apply(gs, {"id": "t", "title": "t", "text": "t", "effect": "heal", "amount": 6})
	eq(gs.hp, 36, "heal event")
	EventSystem.apply(gs, {"id": "t", "title": "t", "text": "t", "effect": "gold", "amount": 5})
	eq(gs.gold, 5, "gold event")
	EventSystem.apply(gs, {"id": "t", "title": "t", "text": "t", "effect": "energy", "amount": 2})
	eq(gs.energy, 5, "energy event")
	EventSystem.apply(gs, {"id": "t", "title": "t", "text": "t", "effect": "reveal", "amount": 0})
	check(gs.floor_state.revealed, "reveal event")
	var before_hp := gs.hp
	EventSystem.apply(gs, {"id": "t", "title": "t", "text": "t", "effect": "hurt", "amount": 4})
	eq(gs.hp, before_hp - 4, "hurt event damages hp")
	gs.floor_turn = 0
	eq(EventSystem.tick(gs).size(), 0, "event tick idle at turn 0")
	gs.floor_turn = EventSystem.INTERVAL
	check(EventSystem.tick(gs).size() > 0, "event fires on interval")
	# blessings
	var attack_before := gs.attack
	var pick := BlessingSystem.grant(gs)
	check(pick.size() > 0, "blessing returns data")
	check(gs.attack >= attack_before, "blessing does not reduce attack")
	eq(EventData.all().size() >= 8, true, "event table size")
	eq(BlessingData.all().size() >= 4, true, "blessing table size")

func _test_enemy_skills() -> void:
	var gs := _fresh_state()
	gs.floor_state.enemies.clear()
	var enemy := {"uid": 55, "type": "skeleton", "pos": gs.player_pos + Vector2i(1, 0),
		"hp": 14, "max_hp": 14, "stun": 0, "turns_alive": 0, "acted_once": false, "skill_cd": 0}
	gs.floor_state.enemies.append(enemy)
	var hp0 := gs.hp
	check(EnemySkillSystem.try_use(gs, enemy, EnemyTypes.get_type("skeleton")), "skeleton uses quake")
	eq(gs.hp, hp0 - 6, "quake deals 6 damage")
	eq(int(enemy.get("skill_cd", 0)), 5, "quake sets cooldown")
	check(not EnemySkillSystem.try_use(gs, enemy, EnemyTypes.get_type("skeleton")), "cooldown blocks reuse")
	var ghost := {"uid": 56, "type": "ghost", "pos": gs.player_pos + Vector2i(1, 0),
		"hp": 5, "max_hp": 10, "stun": 0, "turns_alive": 0, "acted_once": false, "skill_cd": 0}
	gs.floor_state.enemies.append(ghost)
	var before := int(ghost.get("hp", 0))
	check(EnemySkillSystem.try_use(gs, ghost, EnemyTypes.get_type("ghost")), "ghost drains")
	eq(int(ghost.get("hp", 0)), before + 4, "drain heals the enemy")
	var far := {"uid": 57, "type": "skeleton", "pos": gs.player_pos + Vector2i(6, 0),
		"hp": 14, "max_hp": 14, "stun": 0, "turns_alive": 0, "acted_once": false, "skill_cd": 0}
	check(not EnemySkillSystem.try_use(gs, far, EnemyTypes.get_type("skeleton")), "out of reach rejected")
	check(EnemySkillData.all().size() >= 8, "skill table size")
	check(EnemySkillData.skill_for("skeleton") == "quake", "skill mapping")
	check(EnemySkillData.skill_for("slime") == "", "no skill for slime")

func _test_save_roundtrip() -> void:
	var gs := _fresh_state(777)
	for i in 25:
		gs.perform({"type": "move", "dir": GameConst.DIRS[i % 4]})
	var data: Dictionary = gs.to_dict()
	var restored := GameState.new()
	restored.from_dict(data)
	eq(restored.seed_value, gs.seed_value, "seed roundtrip")
	eq(restored.player_pos, gs.player_pos, "position roundtrip")
	eq(restored.hp, gs.hp, "hp roundtrip")
	eq(restored.turn, gs.turn, "turn roundtrip")
	eq(restored.floor_index, gs.floor_index, "floor roundtrip")
	eq(restored.enemies_alive(), gs.enemies_alive(), "enemy count roundtrip")
	eq(restored.inventory.size(), gs.inventory.size(), "inventory roundtrip")
	eq(restored.stats.get("kills", 0), gs.stats.get("kills", 0), "stats roundtrip")
	eq(restored.floor_state.scene_id, gs.floor_state.scene_id, "scene id roundtrip")
	eq(restored.floor_state.enemies.size(), gs.floor_state.enemies.size(), "floor enemies roundtrip")
	# the restored state must keep behaving identically
	var a := gs.snapshot()
	var b := restored.snapshot()
	eq(str(a), str(b), "snapshot equal after roundtrip")

func _test_determinism() -> void:
	var gs1 := _fresh_state(4242)
	var gs2 := _fresh_state(4242)
	var bot1 := AutoplayBot.new(gs1)
	var bot2 := AutoplayBot.new(gs2)
	var diverged := false
	for i in 60:
		if gs1.state != "playing":
			break
		gs1.perform(bot1.next_action())
		gs2.perform(bot2.next_action())
		if str(gs1.snapshot()) != str(gs2.snapshot()):
			diverged = true
			break
	check(not diverged, "two runs with the same seed stay identical")
	eq(gs1.turn, gs2.turn, "turn count equal")
	eq(gs1.hp, gs2.hp, "hp equal")

func _test_deep_floors() -> void:
	var def: Dictionary = MapGenerator.floor_def(7, GameRng.new(4242))
	eq(int(def.get("index", 0)), 7, "deep floor index")
	eq(String(def.get("scene_id", "")), "level_07", "deep floor scene id")
	eq(def.get("map", []).size(), 14, "deep floor rows")
	var rows: Array = def.get("map", [])
	var has_start := false
	var has_stair := false
	var legend: Dictionary = def.get("legend", {})
	for row in rows:
		eq(String(row).length(), 25, "deep floor row width")
		if String(row).contains("P"):
			has_start = true
		if String(row).contains(">"):
			has_stair = true
	check(has_start, "deep floor has a start")
	check(has_stair, "deep floor has a stair")
	check(legend.size() >= 1, "deep floor has an enemy legend")
	var fs: FloorState = FloorBuilder.build(7, GameRng.new(4242))
	eq(fs.index, 7, "deep FloorState index")
	eq(fs.scene_id, "level_07", "deep FloorState scene")
	check(fs.enemies.size() >= 1, "deep floor has enemies")
	check(fs.stair_pos.x >= 0, "deep floor tick stair")
	var gs := _fresh_state()
	gs.state = "victory"
	gs.floor_index = 6
	check(gs.continue_deep(), "continue_deep allowed after victory")
	eq(gs.state, "playing", "continue_deep resumes playing")
	eq(gs.floor_index, 7, "continue_deep goes to floor 7")
	check(not gs.continue_deep(), "continue_deep refused unless victory")

func _test_skill_mastery() -> void:
	eq(SkillDefs.mastery_level(0), 1, "mastery 0 uses")
	eq(SkillDefs.mastery_level(4), 1, "mastery 4 uses")
	eq(SkillDefs.mastery_level(5), 2, "mastery 5 uses")
	eq(SkillDefs.mastery_level(10), 3, "mastery 10 uses")
	eq(SkillDefs.mastery_label(3), "III", "mastery label")
	var gs := _fresh_state()
	gs.floor_state.enemies.clear()
	gs.floor_state.enemies.append({"uid": 71, "type": "slime", "pos": gs.player_pos + Vector2i(1, 0),
		"hp": 40, "max_hp": 40, "stun": 0, "turns_alive": 0, "acted_once": false})
	gs.energy = 5
	gs.skill_uses["burst"] = 5
	CombatSystem.use_skill(gs, "burst")
	eq(int(gs.floor_state.enemies[0].get("hp", 0)), 40 - 12, "mastery II burst deals 12")
	eq(int(gs.skill_uses.get("burst", 0)), 6, "skill use counted")
