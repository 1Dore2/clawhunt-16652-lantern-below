class_name QuestData
extends RefCounted

## Objectives shown in the HUD. They are derived from GameState values
## (stats / floor / level) and never stored separately.

const QUESTS := [
	{"id": "q_kill_1", "title": "第一滴灯油", "stat": "kills", "target": 1},
	{"id": "q_kill_5", "title": "清掉一层", "stat": "kills", "target": 5},
	{"id": "q_kill_12", "title": "门厅的尽头", "stat": "kills", "target": 12},
	{"id": "q_floor_3", "title": "镜厅的回声", "stat": "floors_cleared", "target": 2},
	{"id": "q_floor_5", "title": "无名井", "stat": "floors_cleared", "target": 4},
	{"id": "q_floor_6", "title": "灯芯王座", "stat": "floors_cleared", "target": 5},
	{"id": "q_skills_3", "title": "灯的三次呼吸", "stat": "skills_used", "target": 3},
	{"id": "q_gold_50", "title": "拾够灯油钱", "stat": "gold_earned", "target": 50},
	{"id": "q_damage_100", "title": "一寸一寸", "stat": "damage_dealt", "target": 100},
	{"id": "q_kill_20", "title": "猎灯者", "stat": "kills", "target": 20},
	{"id": "q_kill_30", "title": "更深的名声", "stat": "kills", "target": 30},
	{"id": "q_skill_8", "title": "八次呼吸", "stat": "skills_used", "target": 8},
	{"id": "q_skill_15", "title": "灯的手艺", "stat": "skills_used", "target": 15},
	{"id": "q_items_10", "title": "十件旧物", "stat": "items_used", "target": 10},
	{"id": "q_gold_120", "title": "一整袋", "stat": "gold_earned", "target": 120},
	{"id": "q_dmg_200", "title": "两百点", "stat": "damage_dealt", "target": 200},
	{"id": "q_dmg_400", "title": "四百点", "stat": "damage_dealt", "target": 400},
	{"id": "q_floor_7", "title": "深井", "stat": "floors_cleared", "target": 6},
]

static func all() -> Array:
	return QUESTS

static func get_quest(quest_id: String) -> Dictionary:
	for quest in QUESTS:
		if String(quest.get("id", "")) == quest_id:
			return quest
	return {}
