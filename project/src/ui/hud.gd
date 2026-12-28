class_name Hud
extends Control

## Right-hand status panel, top bar and the message log.
## Purely drawn in _draw(); the GameScreen owns input.

const PANEL_BG := Color(0.05, 0.07, 0.09, 0.92)
const PANEL_LINE := Color(0.9, 0.93, 0.95, 0.14)
const INK := Color("#f0f4f2")
const MUTED := Color("#93a1a1")
const ACCENT := Color("#ffd166")
const HP_COLOR := Color("#ff6b6b")
const ENERGY_COLOR := Color("#7fd3ff")
const GOLD := Color("#ffd166")

var gs: GameState
var hint_text: String = ""

func bind(state: GameState) -> void:
	gs = state
	queue_redraw()

func _process(_delta: float) -> void:
	if gs != null:
		queue_redraw()

func _draw() -> void:
	if gs == null:
		return
	_draw_top_bar()
	_draw_right_panel()
	_draw_message_log()
	_draw_bottom_bar()

func _draw_top_bar() -> void:
	var font := UiFonts.sans()
	draw_rect(Rect2(0, 0, 1280, 72), Color(0.03, 0.05, 0.06, 0.9))
	draw_line(Vector2(0, 72), Vector2(1280, 72), PANEL_LINE, 1.0)
	draw_string(font, Vector2(20, 30), GameConst.GAME_TITLE_ZH, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, INK)
	draw_string(font, Vector2(20, 54), GameConst.GAME_TITLE, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, MUTED)
	var floor_label := "第 %d 层 · %s" % [gs.floor_index, gs.floor_state.name]
	draw_string(font, Vector2(430, 32), floor_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, ACCENT)
	var meta := "回合 %d    种子 %d    敌人 %d" % [gs.turn, gs.seed_value, gs.floor_state.enemies.size()]
	draw_string(font, Vector2(430, 56), meta, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, MUTED)
	var state_text := ""
	match gs.state:
		"dead":
			state_text = "灯灭了"
		"victory":
			state_text = "通关"
		_:
			state_text = "探索中"
	draw_string(font, Vector2(1150, 40), state_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, MUTED)

func _draw_right_panel() -> void:
	var font := UiFonts.sans()
	var panel := Rect2(832, 84, 432, 620)
	draw_rect(panel, PANEL_BG)
	draw_rect(panel, PANEL_LINE, false, 1.0)
	var x := 848.0
	var y := 104.0
	# HP
	draw_string(font, Vector2(x, y), "生命", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, MUTED)
	draw_string(font, Vector2(x + 310, y), "%d / %d" % [gs.hp, gs.max_hp], HORIZONTAL_ALIGNMENT_RIGHT, 70, 14, INK)
	y += 8.0
	var hp_ratio: float = clampf(float(gs.hp) / float(maxi(1, gs.max_hp)), 0.0, 1.0)
	draw_rect(Rect2(x, y, 400, 12), Color(1, 1, 1, 0.08))
	draw_rect(Rect2(x, y, 400 * hp_ratio, 12), HP_COLOR)
	y += 30.0
	# Energy
	draw_string(font, Vector2(x, y), "能量", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, MUTED)
	draw_string(font, Vector2(x + 310, y), "%d / %d" % [gs.energy, gs.max_energy], HORIZONTAL_ALIGNMENT_RIGHT, 70, 14, INK)
	y += 8.0
	draw_rect(Rect2(x, y, 400, 12), Color(1, 1, 1, 0.08))
	var energy_ratio: float = clampf(float(gs.energy) / float(maxi(1, gs.max_energy)), 0.0, 1.0)
	draw_rect(Rect2(x, y, 400 * energy_ratio, 12), ENERGY_COLOR)
	y += 32.0
	# Level / XP / gold / shield
	draw_string(font, Vector2(x, y), "等级 %d    经验 %d / %d    金币 %d" % [gs.level, gs.xp, gs.xp_needed(), gs.gold], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)
	y += 22.0
	if gs.shield > 0:
		draw_string(font, Vector2(x, y), "护盾 %d" % gs.shield, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#7fe8a0"))
		y += 22.0
	draw_string(font, Vector2(x, y), "攻击 %d    防御 %d" % [gs.attack, gs.defence], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)
	y += 30.0
	draw_line(Vector2(x, y), Vector2(x + 400, y), PANEL_LINE, 1.0)
	y += 26.0
	# Skills
	draw_string(font, Vector2(x, y), "技能", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, ACCENT)
	y += 26.0
	for skill_id in SkillDefs.ORDER:
		var def: Dictionary = SkillDefs.get_skill(skill_id)
		var remaining: int = int(gs.cooldowns.get(skill_id, 0))
		var cost: int = int(def.get("cost", 0))
		var state_text := ""
		var state_col := MUTED
		if remaining > 0:
			state_text = "冷却 %d" % remaining
			state_col = Color("#ff9c6e")
		elif gs.energy < cost:
			state_text = "能量不足"
			state_col = Color("#ff9c6e")
		else:
			state_text = "可用"
			state_col = Color("#7fe8a0")
		var label := "[%d] %s  耗 %d" % [int(def.get("key", 0)), String(def.get("name", "")), cost]
		draw_string(font, Vector2(x, y), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, INK)
		draw_string(font, Vector2(x + 330, y), state_text, HORIZONTAL_ALIGNMENT_RIGHT, 70, 13, state_col)
		y += 22.0
		draw_string(font, Vector2(x, y), String(def.get("desc", "")), HORIZONTAL_ALIGNMENT_LEFT, 400, 11, MUTED)
		y += 30.0
	draw_line(Vector2(x, y), Vector2(x + 400, y), PANEL_LINE, 1.0)
	y += 26.0
	# Inventory summary
	var consumables: Array = []
	for item_id in gs.inventory:
		if ItemDefs.is_consumable(String(item_id)):
			consumables.append(String(item_id))
	draw_string(font, Vector2(x, y), "背包（按 I 打开）  消耗品 %d 件  金币 %d" % [consumables.size(), gs.gold], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, INK)
	y += 24.0
	var counts: Dictionary = {}
	for item_id in consumables:
		counts[item_id] = int(counts.get(item_id, 0)) + 1
	var line_parts: Array = []
	for item_id in counts:
		line_parts.append("%s x%d" % [ItemDefs.display_name(item_id), int(counts[item_id])])
	var summary: String = "、".join(line_parts) if not line_parts.is_empty() else "（空）"
	draw_string(font, Vector2(x, y), summary, HORIZONTAL_ALIGNMENT_LEFT, 400, 13, MUTED)
	y += 30.0
	draw_line(Vector2(x, y), Vector2(x + 400, y), PANEL_LINE, 1.0)
	y += 26.0
	var objective: Dictionary = QuestSystem.next_objective(gs)
	if not objective.is_empty():
		draw_string(font, Vector2(x, y), "目标：%s（%d / %d）" % [String(objective.get("title", "")), int(objective.get("current", 0)), int(objective.get("target", 1))], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, ACCENT)
		y += 22.0
	draw_string(font, Vector2(x, y), "残卷 %d / %d    成就 %d / %d" % [CodexSystem.found_count(gs), LoreData.count(), AchievementSystem.unlocked(gs).size(), AchievementData.all().size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, MUTED)

func _draw_message_log() -> void:
	var font := UiFonts.sans()
	var panel := Rect2(16, 544, 800, 160)
	draw_rect(panel, PANEL_BG)
	draw_rect(panel, PANEL_LINE, false, 1.0)
	var y := 568.0
	var start: int = maxi(0, gs.messages.size() - 6)
	for i in range(start, gs.messages.size()):
		var line := String(gs.messages[i])
		var alpha: float = 0.55 + 0.45 * float(i - start + 1) / float(maxi(1, gs.messages.size() - start))
		draw_string(font, Vector2(30, y), line, HORIZONTAL_ALIGNMENT_LEFT, 770, 14, Color(INK, alpha))
		y += 21.0

func _draw_bottom_bar() -> void:
	var font := UiFonts.sans()
	var hint := hint_text if hint_text != "" else "WASD/方向键 移动 · 空格 等待 · E 交谈 · 1-4 技能 · I 背包 · C 残卷 · H 帮助 · T 战绩 · B 图鉴 · Esc 菜单"
	draw_string(font, Vector2(20, 710), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, MUTED)
