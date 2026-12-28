class_name GameState
extends RefCounted

## Rules layer: everything that changes during a run lives here.
## The scene tree only reads this object and forwards player input to perform().

var seed_value: int = 20261228
var rng: GameRng
var floor_index: int = 1
var floor_state: FloorState
var state: String = "playing"  # playing | dead | victory
var turn: int = 0
var floor_turn: int = 0

var player_pos: Vector2i = Vector2i.ZERO
var facing: Vector2i = Vector2i(0, 1)
var hp: int = GameConst.PLAYER_MAX_HP
var max_hp: int = GameConst.PLAYER_MAX_HP
var energy: int = GameConst.PLAYER_START_ENERGY
var max_energy: int = GameConst.PLAYER_MAX_ENERGY
var attack: int = GameConst.PLAYER_START_ATTACK
var defence: int = GameConst.PLAYER_START_DEFENCE
var gold: int = 0
var xp: int = 0
var level: int = 1
var shield: int = 0

var inventory: Array = []
var cooldowns: Dictionary = {}
var skill_uses: Dictionary = {}
var messages: Array = []
var events: Array = []
var stats: Dictionary = {}
var lore_found: Array = []
var talked: Dictionary = {}
var extra_enemy_turn: bool = false
var _skip_advance: bool = false

func new_game(p_seed: int) -> void:
	seed_value = p_seed
	rng = GameRng.new(p_seed)
	state = "playing"
	turn = 0
	floor_turn = 0
	hp = GameConst.PLAYER_MAX_HP
	max_hp = GameConst.PLAYER_MAX_HP
	energy = GameConst.PLAYER_START_ENERGY
	max_energy = GameConst.PLAYER_MAX_ENERGY
	attack = GameConst.PLAYER_START_ATTACK
	defence = GameConst.PLAYER_START_DEFENCE
	gold = 0
	xp = 0
	level = 1
	shield = 0
	facing = Vector2i(0, 1)
	inventory = ["potion_small"]
	cooldowns = {}
	skill_uses = {}
	messages = []
	events = []
	stats = {
		"kills": 0, "damage_dealt": 0, "turns": 0, "floors_cleared": 0,
		"gold_earned": 0, "items_used": 0, "skills_used": 0,
	}
	lore_found = []
	talked = {}
	extra_enemy_turn = false
	_skip_advance = false
	load_floor(1)

func load_floor(index: int) -> void:
	floor_index = index
	floor_turn = 0
	floor_state = FloorBuilder.build(index, rng)
	player_pos = floor_state.start_pos
	shield = 0
	add_event({"type": "floor", "index": index, "scene_id": floor_state.scene_id})
	for line in DialogueData.floor_intro(index):
		add_message(String(line))
	CodexSystem.unlock_for_floor(self, index)

func perform(action: Dictionary) -> bool:
	if state != "playing":
		return false
	var ok := false
	match String(action.get("type", "")):
		"move":
			ok = _do_move(action.get("dir", Vector2i.ZERO))
		"wait":
			ok = _do_wait()
		"skill":
			ok = _do_skill(String(action.get("id", "")))
		"interact":
			ok = _do_interact()
		"use_item":
			ok = _do_use_item(String(action.get("id", "")))
		_:
			ok = false
	if not ok:
		return false
	if state != "playing":
		return true
	if _skip_advance:
		_skip_advance = false
		return true
	_advance_world()
	return true

func _do_move(dir: Vector2i) -> bool:
	if dir == Vector2i.ZERO:
		return false
	facing = dir
	var target: Vector2i = player_pos + dir
	if not floor_state.in_bounds(target):
		return false
	var ei: int = floor_state.enemy_index_at(target)
	if ei >= 0:
		return CombatSystem.player_attack(self, dir)
	var tile: int = floor_state.tile_at(target)
	if tile == GameConst.TILE_WALL:
		return false
	if floor_state.has_npc_at(target):
		add_message("%s 没有让路。" % DialogueData.npc_name(String(floor_state.npc.get("id", ""))))
		return false
	if tile == GameConst.TILE_STAIR:
		if floor_state.enemies.size() > 0:
			add_message(DialogueData.STAIR_LOCKED)
			return false
		player_pos = target
		add_event({"type": "move", "to": [target.x, target.y]})
		_descend()
		return true
	player_pos = target
	add_event({"type": "move", "to": [target.x, target.y]})
	apply_tile_effect(target)
	return true

func _descend() -> void:
	stats["floors_cleared"] = int(stats.get("floors_cleared", 0)) + 1
	var next_index: int = floor_index + 1
	if next_index > GameConst.FLOOR_COUNT:
		state = "victory"
		add_event({"type": "victory"})
		return
	load_floor(next_index)
	_skip_advance = true
	add_message("走下了楼梯。")
	BlessingSystem.grant(self)

func apply_tile_effect(pos: Vector2i) -> void:
	var tile: int = floor_state.tile_at(pos)
	match tile:
		GameConst.TILE_SPIKE:
			CombatSystem.damage_player(self, GameConst.SPIKE_DAMAGE, "spike")
			add_message("踩到了尖刺。")
		GameConst.TILE_WATER:
			energy = maxi(0, energy - 1)
			extra_enemy_turn = true
			add_message("水很凉，动作慢了半拍。")
		GameConst.TILE_LANTERN:
			energy = mini(max_energy, energy + GameConst.LANTERN_ENERGY_GAIN)
			hp = mini(max_hp, hp + GameConst.LANTERN_HEAL)
			floor_state.set_tile(pos, GameConst.TILE_FLOOR)
			add_message("灯芯亮了一下。")
		_:
			pass
	_pickup_at(pos)

func _pickup_at(pos: Vector2i) -> void:
	var idx: int = floor_state.item_index_at(pos)
	while idx >= 0:
		var item_id := String(floor_state.items[idx].get("id", ""))
		floor_state.items.remove_at(idx)
		if ItemDefs.is_equipment(item_id):
			CombatSystem.apply_equipment(self, item_id)
			add_message("装上了 %s。" % ItemDefs.display_name(item_id))
		else:
			inventory.append(item_id)
			add_message("拾取 %s。" % ItemDefs.display_name(item_id))
		add_event({"type": "pickup", "item": item_id, "pos": [pos.x, pos.y]})
		idx = floor_state.item_index_at(pos)

func _do_wait() -> bool:
	energy = mini(max_energy, energy + 1)
	add_event({"type": "wait"})
	return true

func _do_skill(skill_id: String) -> bool:
	return CombatSystem.use_skill(self, skill_id)

func _do_interact() -> bool:
	var npc: Dictionary = floor_state.npc
	if npc.is_empty():
		add_message(DialogueData.NOTHING_HERE)
		return false
	var npc_pos: Vector2i = npc.get("pos", Vector2i.ZERO)
	if GameGrid.manhattan(npc_pos, player_pos) > 1:
		add_message(DialogueData.NOTHING_HERE)
		return false
	var npc_id := String(npc.get("id", ""))
	var lines: Array = DialogueData.npc_lines(npc_id)
	if lines.is_empty():
		return false
	var idx: int = int(npc.get("dialogue_index", 0)) % lines.size()
	add_message("%s：%s" % [DialogueData.npc_name(npc_id), String(lines[idx])])
	npc["dialogue_index"] = idx + 1
	talked[npc_id] = int(talked.get(npc_id, 0)) + 1
	add_event({"type": "talk", "npc": npc_id, "line": idx})
	return false

func _do_use_item(item_id: String) -> bool:
	return CombatSystem.use_item(self, item_id)

func xp_needed() -> int:
	return 12 + (level - 1) * 9

func check_level_up() -> void:
	while xp >= xp_needed():
		xp -= xp_needed()
		level += 1
		max_hp += 6
		hp = mini(max_hp, hp + 6)
		add_message("灯芯更稳了（等级 %d）。" % level)
		add_event({"type": "level_up", "level": level})

func _advance_world() -> void:
	turn += 1
	floor_turn += 1
	stats["turns"] = turn
	var ids: Array = cooldowns.keys()
	for id in ids:
		var remaining: int = int(cooldowns[id]) - 1
		if remaining <= 0:
			cooldowns.erase(id)
		else:
			cooldowns[id] = remaining
	if turn % GameConst.ENERGY_REGEN_EVERY_TURNS == 0:
		energy = mini(max_energy, energy + 1)
	StatusSystem.tick_all(self)
	if state != "playing":
		return
	AiSystem.run_enemy_phase(self)
	if extra_enemy_turn and state == "playing":
		extra_enemy_turn = false
		AiSystem.run_enemy_phase(self)
	shield = 0
	if state == "playing":
		SpawnerSystem.tick(self)
	if state == "playing":
		EventSystem.tick(self)

func stair_unlocked() -> bool:
	return floor_state.enemies.size() == 0 and floor_state.stair_pos.x >= 0

func enemies_alive() -> int:
	return floor_state.enemies.size()

func continue_deep() -> bool:
	## After beating the boss the player may keep going into procedural floors 7+.
	if state != "victory":
		return false
	state = "playing"
	load_floor(floor_index + 1)
	add_message("你提着灯，继续往更深处走。")
	return true

func add_message(text: String) -> void:
	messages.append(text)
	if messages.size() > GameConst.MAX_MESSAGES:
		messages = messages.slice(messages.size() - GameConst.MAX_MESSAGES)

func add_event(event: Dictionary) -> void:
	event["turn"] = turn
	events.append(event)
	if events.size() > 240:
		events = events.slice(events.size() - 240)

func snapshot() -> Dictionary:
	var enemy_rows: Array = []
	for enemy in floor_state.enemies:
		var pos: Vector2i = enemy.get("pos", Vector2i.ZERO)
		enemy_rows.append({
			"uid": int(enemy.get("uid", 0)),
			"type": String(enemy.get("type", "")),
			"pos": [pos.x, pos.y],
			"hp": int(enemy.get("hp", 0)),
			"stun": int(enemy.get("stun", 0)),
		})
	return {
		"turn": turn,
		"floor": floor_index,
		"scene_id": floor_state.scene_id,
		"state": state,
		"player": {
			"pos": [player_pos.x, player_pos.y],
			"hp": hp, "max_hp": max_hp, "energy": energy, "max_energy": max_energy,
			"shield": shield, "level": level, "gold": gold, "xp": xp, "attack": attack,
			"defence": defence,
		},
		"enemies": enemy_rows,
		"enemies_alive": floor_state.enemies.size(),
		"items": floor_state.items.size(),
	}

func to_dict() -> Dictionary:
	var fs: FloorState = floor_state
	var enemies: Array = []
	for enemy in fs.enemies:
		var pos: Vector2i = enemy.get("pos", Vector2i.ZERO)
		enemies.append({
			"uid": int(enemy.get("uid", 0)),
			"type": String(enemy.get("type", "")),
			"pos": [pos.x, pos.y],
			"hp": int(enemy.get("hp", 0)),
			"max_hp": int(enemy.get("max_hp", 0)),
			"stun": int(enemy.get("stun", 0)),
			"turns_alive": int(enemy.get("turns_alive", 0)),
			"acted_once": bool(enemy.get("acted_once", false)),
			"poison": int(enemy.get("poison", 0)),
			"burn": int(enemy.get("burn", 0)),
			"skill_cd": int(enemy.get("skill_cd", 0)),
		})
	var items: Array = []
	for it in fs.items:
		var ipos: Vector2i = it.get("pos", Vector2i.ZERO)
		items.append({"id": String(it.get("id", "")), "pos": [ipos.x, ipos.y]})
	var npc_out: Dictionary = {}
	if not fs.npc.is_empty():
		var npos: Vector2i = fs.npc.get("pos", Vector2i.ZERO)
		npc_out = {
			"id": String(fs.npc.get("id", "")),
			"pos": [npos.x, npos.y],
			"dialogue_index": int(fs.npc.get("dialogue_index", 0)),
		}
	return {
		"version": GameConst.GAME_VERSION,
		"seed": seed_value,
		"rng": rng.snapshot(),
		"state": state,
		"turn": turn,
		"floor_turn": floor_turn,
		"floor_index": floor_index,
		"player": {
			"pos": [player_pos.x, player_pos.y],
			"facing": [facing.x, facing.y],
			"hp": hp, "max_hp": max_hp, "energy": energy, "max_energy": max_energy,
			"attack": attack, "defence": defence, "gold": gold, "xp": xp,
			"level": level, "shield": shield,
		},
		"inventory": inventory.duplicate(),
		"cooldowns": cooldowns.duplicate(),
		"skill_uses": skill_uses.duplicate(),
		"messages": messages.slice(maxi(0, messages.size() - 20)),
		"stats": stats.duplicate(),
		"lore_found": lore_found.duplicate(),
		"talked": talked.duplicate(),
		"floor": {
			"index": fs.index,
			"scene_id": fs.scene_id,
			"name": fs.name,
			"cells": Array(fs.cells),
			"start_pos": [fs.start_pos.x, fs.start_pos.y],
			"stair_pos": [fs.stair_pos.x, fs.stair_pos.y],
			"enemies": enemies,
			"items": items,
			"npc": npc_out,
			"next_uid": fs.next_uid,
			"revealed": fs.revealed,
		},
	}

func from_dict(data: Dictionary) -> void:
	seed_value = int(data.get("seed", 20261228))
	rng = GameRng.new(seed_value)
	rng.restore(data.get("rng", {}))
	state = String(data.get("state", "playing"))
	turn = int(data.get("turn", 0))
	floor_turn = int(data.get("floor_turn", 0))
	floor_index = int(data.get("floor_index", 1))
	var p: Dictionary = data.get("player", {})
	player_pos = _vec(p.get("pos", [0, 0]))
	facing = _vec(p.get("facing", [0, 1]))
	hp = int(p.get("hp", GameConst.PLAYER_MAX_HP))
	max_hp = int(p.get("max_hp", GameConst.PLAYER_MAX_HP))
	energy = int(p.get("energy", GameConst.PLAYER_START_ENERGY))
	max_energy = int(p.get("max_energy", GameConst.PLAYER_MAX_ENERGY))
	attack = int(p.get("attack", GameConst.PLAYER_START_ATTACK))
	defence = int(p.get("defence", GameConst.PLAYER_START_DEFENCE))
	gold = int(p.get("gold", 0))
	xp = int(p.get("xp", 0))
	level = int(p.get("level", 1))
	shield = int(p.get("shield", 0))
	inventory = []
	for item_id in data.get("inventory", []):
		inventory.append(String(item_id))
	cooldowns = {}
	var cd: Dictionary = data.get("cooldowns", {})
	for key in cd:
		cooldowns[String(key)] = int(cd[key])
	skill_uses = {}
	var su: Dictionary = data.get("skill_uses", {})
	for key in su:
		skill_uses[String(key)] = int(su[key])
	messages = []
	for line in data.get("messages", []):
		messages.append(String(line))
	stats = {}
	var st: Dictionary = data.get("stats", {})
	for key in st:
		stats[String(key)] = int(st[key])
	lore_found = []
	for entry in data.get("lore_found", []):
		lore_found.append(String(entry))
	talked = {}
	var tk: Dictionary = data.get("talked", {})
	for key in tk:
		talked[String(key)] = int(tk[key])
	extra_enemy_turn = false
	_skip_advance = false
	events = []
	var f: Dictionary = data.get("floor", {})
	var fs := FloorState.new()
	fs.index = int(f.get("index", floor_index))
	fs.scene_id = String(f.get("scene_id", ""))
	fs.name = String(f.get("name", ""))
	fs.width = GameConst.GRID_W
	fs.height = GameConst.GRID_H
	fs.cells = PackedByteArray()
	var cells_raw: Array = f.get("cells", [])
	fs.cells.resize(cells_raw.size())
	for i in cells_raw.size():
		fs.cells[i] = int(cells_raw[i])
	fs.start_pos = _vec(f.get("start_pos", [0, 0]))
	fs.stair_pos = _vec(f.get("stair_pos", [-1, -1]))
	fs.revealed = bool(f.get("revealed", false))
	fs.next_uid = int(f.get("next_uid", 1))
	for e in f.get("enemies", []):
		fs.enemies.append({
			"uid": int(e.get("uid", 0)),
			"type": String(e.get("type", "")),
			"pos": _vec(e.get("pos", [0, 0])),
			"hp": int(e.get("hp", 1)),
			"max_hp": int(e.get("max_hp", 1)),
			"stun": int(e.get("stun", 0)),
			"turns_alive": int(e.get("turns_alive", 0)),
			"acted_once": bool(e.get("acted_once", false)),
			"poison": int(e.get("poison", 0)),
			"burn": int(e.get("burn", 0)),
			"skill_cd": int(e.get("skill_cd", 0)),
		})
	for it in f.get("items", []):
		fs.items.append({"id": String(it.get("id", "")), "pos": _vec(it.get("pos", [0, 0]))})
	var npc_data: Dictionary = f.get("npc", {})
	if not npc_data.is_empty():
		fs.npc = {
			"id": String(npc_data.get("id", "")),
			"pos": _vec(npc_data.get("pos", [0, 0])),
			"dialogue_index": int(npc_data.get("dialogue_index", 0)),
		}
	floor_state = fs

static func _vec(value: Variant) -> Vector2i:
	if value is Vector2i:
		return value
	if value is Array and value.size() >= 2:
		return Vector2i(int(value[0]), int(value[1]))
	return Vector2i.ZERO
