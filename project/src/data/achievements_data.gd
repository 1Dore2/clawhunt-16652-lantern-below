class_name AchievementData
extends RefCounted

## Stateless achievements: each row names a stat and a threshold.
## (plus two special rules evaluated in AchievementSystem)

const ACHIEVEMENTS := [
	{"id": "a_first_blood", "title": "第一次熄灭", "desc": "击败第一个敌人", "stat": "kills", "target": 1},
	{"id": "a_kill_10", "title": "十盏", "desc": "击败 10 个敌人", "stat": "kills", "target": 10},
	{"id": "a_kill_25", "title": "长廊尽头", "desc": "击败 25 个敌人", "stat": "kills", "target": 25},
	{"id": "a_gold_50", "title": "半个钱袋", "desc": "累计获得 50 金币", "stat": "gold_earned", "target": 50},
	{"id": "a_damage_100", "title": "一寸一寸", "desc": "累计造成 100 点伤害", "stat": "damage_dealt", "target": 100},
	{"id": "a_skills_5", "title": "灯的四次呼吸", "desc": "使用 5 次技能", "stat": "skills_used", "target": 5},
	{"id": "a_items_5", "title": "口袋很满", "desc": "使用 5 件物品", "stat": "items_used", "target": 5},
	{"id": "a_floor_3", "title": "镜子里的你", "desc": "到达第三层", "stat": "floor", "target": 3},
	{"id": "a_floor_5", "title": "井口", "desc": "到达第五层", "stat": "floor", "target": 5},
	{"id": "a_floor_6", "title": "王座之下", "desc": "到达第六层", "stat": "floor", "target": 6},
	{"id": "a_level_5", "title": "灯芯更稳", "desc": "达到 5 级", "stat": "level", "target": 5},
]

static func all() -> Array:
	return ACHIEVEMENTS
