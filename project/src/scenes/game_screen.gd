class_name GameScreen
extends Control

## Owns the world view, HUD and the overlay panels (pause / inventory / result).
## Keyboard input is translated into GameState actions; everything visual reacts
## to the event stream produced by the rules layer.

signal exit_to_title
signal restart_requested(seed_value)

const WORLD_POS := Vector2(16, 84)

var gs: GameState
var world_view: WorldView
var hud: Hud
var audio: AudioSynth
var overlay_canvas: Control
var overlay: String = "none"
var pause_index: int = 0
var codex_index: int = 0
var inventory_lines: Array = []
var current_seed: int = 20261228
var _event_cursor: int = 0
var _history_recorded: bool = false
var history_lines: Array = []
var bestiary_ids: Array = []
var bestiary_index: int = 0

const PAUSE_OPTIONS := ["继续", "保存进度", "返回标题"]

class OverlayCanvas:
	extends Control
	var screen
	func _draw() -> void:
		if screen != null:
			screen.draw_overlay(self)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	world_view = WorldView.new()
	world_view.position = WORLD_POS
	add_child(world_view)
	hud = Hud.new()
	hud.position = Vector2.ZERO
	hud.size = Vector2(1280, 720)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud)
	overlay_canvas = OverlayCanvas.new()
	overlay_canvas.screen = self
	overlay_canvas.size = Vector2(1280, 720)
	overlay_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay_canvas)

func start_new(seed_value: int) -> void:
	gs = GameState.new()
	gs.new_game(seed_value)
	current_seed = seed_value
	_event_cursor = 0
	_history_recorded = false
	overlay = "none"
	world_view.bind(gs)
	hud.bind(gs)
	_consume_events()

func start_continue() -> bool:
	var loaded := GameState.new()
	if not SaveManager.load_game(loaded):
		return false
	gs = loaded
	current_seed = gs.seed_value
	_event_cursor = gs.events.size()
	overlay = "none"
	world_view.bind(gs)
	hud.bind(gs)
	return true

func _play(sfx_id: String) -> void:
	if audio != null:
		audio.play(sfx_id)

func _cell_world(cell: Vector2i) -> Vector2:
	return world_view.cell_to_world(cell)

func _vec_to_world(value: Variant) -> Vector2:
	if value is Array and value.size() >= 2:
		return _cell_world(Vector2i(int(value[0]), int(value[1])))
	return Vector2.ZERO

func apply_action(action: Dictionary) -> bool:
	if gs == null or overlay != "none":
		return false
	var ok: bool = gs.perform(action)
	_consume_events()
	if gs.state == "dead" or gs.state == "victory":
		overlay = "result"
		if not _history_recorded:
			_history_recorded = true
			RunHistory.append(gs)
		_play("victory" if gs.state == "victory" else "defeat")
	overlay_canvas.queue_redraw()
	return ok

func _consume_events() -> void:
	if gs == null:
		return
	while _event_cursor < gs.events.size():
		var ev: Dictionary = gs.events[_event_cursor]
		_event_cursor += 1
		_handle_event(ev)

func _handle_event(ev: Dictionary) -> void:
	var kind := String(ev.get("type", ""))
	match kind:
		"hit_enemy":
			var pos := _vec_to_world(ev.get("pos", [0, 0]))
			world_view.add_floater("-%d" % int(ev.get("amount", 0)), pos, Color("#ff8a7a"), 16)
			world_view.add_flash(pos, Color("#ff8a7a"), 16.0)
			world_view.add_shake(0.08)
			_play("hit")
		"hit_player":
			world_view.add_floater("-%d" % int(ev.get("amount", 0)), _cell_world(gs.player_pos), Color("#ff6b6b"), 17)
			world_view.add_shake(0.15)
			_play("hurt")
		"enemy_died":
			var dpos := _vec_to_world(ev.get("pos", [0, 0]))
			world_view.add_flash(dpos, Color("#ffe08a"), 26.0)
			world_view.add_floater("击杀", dpos + Vector2(0, -14), Color("#ffe08a"), 14)
		"pickup":
			world_view.add_floater("拾取", _vec_to_world(ev.get("pos", [0, 0])) + Vector2(0, -10), Color("#7fe8a0"), 13)
			_play("pickup")
		"drop":
			world_view.add_flash(_vec_to_world(ev.get("pos", [0, 0])), Color("#7fe8a0"), 14.0)
		"skill":
			_play("skill")
		"level_up":
			world_view.add_floater("升级！", _cell_world(gs.player_pos) + Vector2(0, -18), Color("#ffd166"), 18)
			_play("level_up")
		"shield_gain":
			world_view.add_floater("+%d 护盾" % int(ev.get("amount", 0)), _cell_world(gs.player_pos) + Vector2(0, -12), Color("#7fe8a0"), 13)
		"shield_absorb":
			world_view.add_floater("格挡 %d" % int(ev.get("amount", 0)), _cell_world(gs.player_pos) + Vector2(0, -12), Color("#7fe8a0"), 12)
		"talk":
			_play("talk")
		"move":
			_play("step")
		"floor":
			world_view.bind(gs)
			_play("stairs")
			SaveManager.save_game(gs)
		"boss_burst":
			world_view.add_shake(0.25)
			_play("boss")
		"enemy_skill":
			_play("skill")
			world_view.add_shake(0.12)
		"mimic_wake":
			_play("boss")
		"use_item":
			_play("pickup")
		"floor_event":
			_play("select")
		"blessing":
			_play("level_up")
			world_view.add_floater("灯愿", _cell_world(gs.player_pos) + Vector2(0, -20), Color("#ffd166"), 16)
		"lantern_spawn":
			world_view.add_flash(_vec_to_world(ev.get("pos", [0, 0])), Color("#ffd166"), 18.0)
		"wait":
			pass
		_:
			pass

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	var key := key_event.keycode
	if key == KEY_NONE:
		key = key_event.physical_keycode
	if overlay == "none":
		_handle_play_key(key)
	elif overlay == "pause":
		_handle_pause_key(key)
	elif overlay == "inventory":
		_handle_inventory_key(key)
	elif overlay == "result":
		_handle_result_key(key)
	elif overlay == "codex":
		_handle_codex_key(key)
	elif overlay == "help":
		_handle_help_key(key)
	elif overlay == "stats":
		_handle_stats_key(key)
	elif overlay == "bestiary":
		_handle_bestiary_key(key)
	get_viewport().set_input_as_handled()

func _handle_play_key(key: int) -> void:
	match key:
		KEY_W, KEY_UP:
			apply_action({"type": "move", "dir": Vector2i(0, -1)})
		KEY_S, KEY_DOWN:
			apply_action({"type": "move", "dir": Vector2i(0, 1)})
		KEY_A, KEY_LEFT:
			apply_action({"type": "move", "dir": Vector2i(-1, 0)})
		KEY_D, KEY_RIGHT:
			apply_action({"type": "move", "dir": Vector2i(1, 0)})
		KEY_SPACE, KEY_PERIOD:
			apply_action({"type": "wait"})
		KEY_E, KEY_ENTER:
			apply_action({"type": "interact"})
		KEY_1:
			apply_action({"type": "skill", "id": "dash"})
		KEY_2:
			apply_action({"type": "skill", "id": "burst"})
		KEY_3:
			apply_action({"type": "skill", "id": "ward"})
		KEY_4:
			apply_action({"type": "skill", "id": "flare"})
		KEY_I:
			_open_inventory()
		KEY_C:
			codex_index = 0
			overlay = "codex"
			overlay_canvas.queue_redraw()
		KEY_H, KEY_F1:
			overlay = "help"
			overlay_canvas.queue_redraw()
		KEY_T:
			history_lines = RunHistory.summary_lines(12)
			overlay = "stats"
			overlay_canvas.queue_redraw()
		KEY_B:
			bestiary_ids = EnemyTypes.ids()
			bestiary_index = 0
			overlay = "bestiary"
			overlay_canvas.queue_redraw()
		KEY_ESCAPE:
			overlay = "pause"
			pause_index = 0
			overlay_canvas.queue_redraw()

func _handle_codex_key(key: int) -> void:
	var total: int = LoreData.count()
	match key:
		KEY_ESCAPE, KEY_C:
			overlay = "none"
		KEY_W, KEY_UP:
			codex_index = (codex_index - 1 + total) % total
		KEY_S, KEY_DOWN:
			codex_index = (codex_index + 1) % total
	overlay_canvas.queue_redraw()

func _handle_help_key(key: int) -> void:
	if key == KEY_ESCAPE or key == KEY_H or key == KEY_F1:
		overlay = "none"
		overlay_canvas.queue_redraw()

func _handle_stats_key(key: int) -> void:
	if key == KEY_ESCAPE or key == KEY_T:
		overlay = "none"
		overlay_canvas.queue_redraw()

func _handle_bestiary_key(key: int) -> void:
	var total: int = bestiary_ids.size()
	if total <= 0:
		overlay = "none"
		return
	match key:
		KEY_ESCAPE, KEY_B:
			overlay = "none"
		KEY_W, KEY_UP:
			bestiary_index = (bestiary_index - 1 + total) % total
		KEY_S, KEY_DOWN:
			bestiary_index = (bestiary_index + 1) % total
	overlay_canvas.queue_redraw()

func _open_inventory() -> void:
	inventory_lines = []
	for item_id in gs.inventory:
		if ItemDefs.is_consumable(String(item_id)):
			inventory_lines.append(String(item_id))
	overlay = "inventory"
	overlay_canvas.queue_redraw()

func _handle_pause_key(key: int) -> void:
	match key:
		KEY_ESCAPE:
			overlay = "none"
			overlay_canvas.queue_redraw()
		KEY_W, KEY_UP:
			pause_index = (pause_index - 1 + PAUSE_OPTIONS.size()) % PAUSE_OPTIONS.size()
			overlay_canvas.queue_redraw()
		KEY_S, KEY_DOWN:
			pause_index = (pause_index + 1) % PAUSE_OPTIONS.size()
			overlay_canvas.queue_redraw()
		KEY_ENTER, KEY_SPACE, KEY_E:
			_pause_confirm()

func _pause_confirm() -> void:
	match pause_index:
		0:
			overlay = "none"
		1:
			SaveManager.save_game(gs)
			gs.add_message("进度已保存。")
			overlay = "none"
		2:
			exit_to_title.emit()
	overlay_canvas.queue_redraw()

func _handle_inventory_key(key: int) -> void:
	if key == KEY_ESCAPE or key == KEY_I:
		overlay = "none"
		overlay_canvas.queue_redraw()
		return
	var digit: int = key - KEY_0
	if digit >= 1 and digit <= 9:
		_use_inventory_index(digit - 1)

func _use_inventory_index(index: int) -> void:
	if index < 0 or index >= inventory_lines.size():
		return
	var item_id := String(inventory_lines[index])
	var ok := apply_action({"type": "use_item", "id": item_id})
	if ok:
		_open_inventory()
	else:
		_play("error")

func _handle_result_key(key: int) -> void:
	if key == KEY_R:
		restart_requested.emit(current_seed + 1)
	elif key == KEY_C and gs.state == "victory" and gs.floor_index == GameConst.FLOOR_COUNT:
		if gs.continue_deep():
			overlay = "none"
			world_view.bind(gs)
			hud.bind(gs)
			_consume_events()
			overlay_canvas.queue_redraw()
	elif key == KEY_ESCAPE:
		exit_to_title.emit()

func draw_overlay(canvas: Control) -> void:
	if overlay == "none" or gs == null:
		return
	var font := UiFonts.sans()
	canvas.draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.62))
	if overlay == "pause":
		canvas.draw_rect(Rect2(430, 220, 420, 280), Color(0.05, 0.07, 0.09, 0.98))
		canvas.draw_rect(Rect2(430, 220, 420, 280), Color(0.9, 0.93, 0.95, 0.2), false, 1.0)
		canvas.draw_string(font, Vector2(450, 262), "暂停", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#f0f4f2"))
		var y := 306.0
		for i in PAUSE_OPTIONS.size():
			var col := Color("#ffd166") if i == pause_index else Color("#93a1a1")
			canvas.draw_string(font, Vector2(470, y), ("▶ " if i == pause_index else "   ") + String(PAUSE_OPTIONS[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, col)
			y += 32.0
		canvas.draw_string(font, Vector2(450, 470), "W/S 选择 · Enter 确认 · Esc 关闭", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#93a1a1"))
	elif overlay == "inventory":
		canvas.draw_rect(Rect2(380, 180, 520, 360), Color(0.05, 0.07, 0.09, 0.98))
		canvas.draw_rect(Rect2(380, 180, 520, 360), Color(0.9, 0.93, 0.95, 0.2), false, 1.0)
		canvas.draw_string(font, Vector2(400, 220), "背包（消耗品）", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f0f4f2"))
		var y := 260.0
		if inventory_lines.is_empty():
			canvas.draw_string(font, Vector2(410, y), "（没有可用的消耗品）", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#93a1a1"))
			y += 28.0
		for i in inventory_lines.size():
			if i >= 9:
				break
			var item_id := String(inventory_lines[i])
			canvas.draw_string(font, Vector2(410, y), "%d. %s — %s" % [i + 1, ItemDefs.display_name(item_id), String(ItemDefs.get_item(item_id).get("desc", ""))], HORIZONTAL_ALIGNMENT_LEFT, 470, 15, Color("#f0f4f2"))
			y += 28.0
		canvas.draw_string(font, Vector2(400, 520), "数字键 1-9 使用 · Esc / I 关闭", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#93a1a1"))
	elif overlay == "result":
		var won: bool = gs.state == "victory"
		canvas.draw_rect(Rect2(400, 200, 480, 320), Color(0.05, 0.07, 0.09, 0.98))
		canvas.draw_rect(Rect2(400, 200, 480, 320), Color(0.9, 0.93, 0.95, 0.2), false, 1.0)
		canvas.draw_string(font, Vector2(430, 250), "通关！" if won else "灯灭了", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("#ffd166") if won else Color("#ff6b6b"))
		var stats := "回合 %d　击杀 %d　金币 %d　等级 %d" % [gs.turn, int(gs.stats.get("kills", 0)), gs.gold, gs.level]
		canvas.draw_string(font, Vector2(430, 300), stats, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#f0f4f2"))
		canvas.draw_string(font, Vector2(430, 334), "层数 %d / %d　受伤总计 %d" % [gs.floor_index, GameConst.FLOOR_COUNT, int(gs.stats.get("damage_dealt", 0))], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#93a1a1"))
		canvas.draw_string(font, Vector2(430, 440), "R 重新开始　　Esc 返回标题", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#93a1a1"))
		if won and gs.floor_index == GameConst.FLOOR_COUNT:
			canvas.draw_string(font, Vector2(430, 474), "C 继续下潜（深井 · 无尽层）", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#ffd166"))
	elif overlay == "codex":
		var entries: Array = LoreData.all()
		canvas.draw_rect(Rect2(300, 96, 680, 540), Color(0.05, 0.07, 0.09, 0.98))
		canvas.draw_rect(Rect2(300, 96, 680, 540), Color(0.9, 0.93, 0.95, 0.2), false, 1.0)
		var found := CodexSystem.found_count(gs)
		canvas.draw_string(font, Vector2(330, 132), "残卷  %d / %d" % [found, LoreData.count()], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f0f4f2"))
		var list_y := 176.0
		var start_idx: int = maxi(0, codex_index - 4)
		for i in range(start_idx, mini(entries.size(), start_idx + 9)):
			var entry: Dictionary = entries[i]
			var unlocked: bool = gs.lore_found.has(String(entry.get("id", "")))
			var label := String(entry.get("title", "")) if unlocked else "？？？"
			var col := Color("#ffd166") if i == codex_index else (Color("#c7d0d0") if unlocked else Color("#5c6a6a"))
			canvas.draw_string(font, Vector2(330, list_y), ("▶ " if i == codex_index else "   ") + label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, col)
			list_y += 22.0
		var selected: Dictionary = entries[clampi(codex_index, 0, entries.size() - 1)]
		var selected_unlocked: bool = gs.lore_found.has(String(selected.get("id", "")))
		canvas.draw_string(font, Vector2(560, 190), String(selected.get("title", "")) if selected_unlocked else "尚未找到", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#f0f4f2"))
		var body := String(selected.get("body", "")) if selected_unlocked else "继续往下走，这一卷会自己出现。"
		canvas.draw_multiline_string(font, Vector2(560, 226), body, HORIZONTAL_ALIGNMENT_LEFT, 390, 15, -1, Color("#c7d0d0"))
		canvas.draw_string(font, Vector2(330, 610), "W/S 翻看 · Esc / C 关闭", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#93a1a1"))
	elif overlay == "help":
		canvas.draw_rect(Rect2(380, 150, 520, 400), Color(0.05, 0.07, 0.09, 0.98))
		canvas.draw_rect(Rect2(380, 150, 520, 400), Color(0.9, 0.93, 0.95, 0.2), false, 1.0)
		canvas.draw_string(font, Vector2(410, 194), "操作说明", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f0f4f2"))
		var help_y := 232.0
		for line in DialogueData.help_lines():
			canvas.draw_string(font, Vector2(410, help_y), String(line), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#c7d0d0"))
			help_y += 26.0
		canvas.draw_string(font, Vector2(410, 500), "按 Esc / H 关闭", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#93a1a1"))
	elif overlay == "stats":
		canvas.draw_rect(Rect2(360, 130, 560, 460), Color(0.05, 0.07, 0.09, 0.98))
		canvas.draw_rect(Rect2(360, 130, 560, 460), Color(0.9, 0.93, 0.95, 0.2), false, 1.0)
		canvas.draw_string(font, Vector2(390, 170), "战绩（最近 %d 局）" % history_lines.size(), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#f0f4f2"))
		var sy := 210.0
		if history_lines.is_empty():
			canvas.draw_string(font, Vector2(400, sy), "（还没有记录。打完一局会自动记下。）", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#93a1a1"))
			sy += 26.0
		for line in history_lines:
			canvas.draw_string(font, Vector2(400, sy), String(line), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#c7d0d0"))
			sy += 22.0
		canvas.draw_string(font, Vector2(390, 570), "按 Esc / T 关闭", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#93a1a1"))
	elif overlay == "bestiary":
		canvas.draw_rect(Rect2(300, 96, 680, 540), Color(0.05, 0.07, 0.09, 0.98))
		canvas.draw_rect(Rect2(300, 96, 680, 540), Color(0.9, 0.93, 0.95, 0.2), false, 1.0)
		if bestiary_ids.is_empty():
			bestiary_ids = EnemyTypes.ids()
		var enemy_id: String = String(bestiary_ids[clampi(bestiary_index, 0, bestiary_ids.size() - 1)])
		var type_def: Dictionary = EnemyTypes.get_type(enemy_id)
		var entry: Dictionary = BestiaryData.get_entry(enemy_id)
		canvas.draw_string(font, Vector2(330, 136), "图鉴  %d / %d" % [bestiary_index + 1, bestiary_ids.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#93a1a1"))
		canvas.draw_string(font, Vector2(330, 180), String(type_def.get("name", enemy_id)), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(EnemyTypes.color(enemy_id)))
		canvas.draw_string(font, Vector2(330, 216), "HP %d  攻 %d  防 %d  速 %d  经验 %d" % [int(type_def.get("hp", 0)), int(type_def.get("atk", 0)), int(type_def.get("def", 0)), int(type_def.get("speed", 1)), int(type_def.get("xp", 0))], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#c7d0d0"))
		canvas.draw_multiline_string(font, Vector2(330, 252), String(type_def.get("desc", "")), HORIZONTAL_ALIGNMENT_LEFT, 620, 16, -1, Color("#f0f4f2"))
		canvas.draw_string(font, Vector2(330, 320), "弱点：" + String(entry.get("weakness", "—")), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#ffd166"))
		canvas.draw_string(font, Vector2(330, 350), "打法：" + String(entry.get("tip", "—")), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#c7d0d0"))
		canvas.draw_multiline_string(font, Vector2(330, 386), String(entry.get("lore", "")), HORIZONTAL_ALIGNMENT_LEFT, 620, 14, -1, Color("#93a1a1"))
		canvas.draw_string(font, Vector2(330, 610), "W/S 翻页 · Esc / B 关闭", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#93a1a1"))
