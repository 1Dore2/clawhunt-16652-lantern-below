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
	{"id": "a_kill_60", "title": "六十盏", "desc": "击败 60 个敌人", "stat": "kills", "target": 60},
	{"id": "a_floor_7", "title": "深井之底", "desc": "到达第七层", "stat": "floor", "target": 7},
	{"id": "a_level_8", "title": "灯芯很稳", "desc": "达到 8 级", "stat": "level", "target": 8},
	{"id": "a_skill_12", "title": "熟练的提灯人", "desc": "使用 12 次技能", "stat": "skills_used", "target": 12},
	{"id": "a_item_10", "title": "行囊半满", "desc": "使用 10 件物品", "stat": "items_used", "target": 10},
	{"id": "a_gold_150", "title": "钱袋鼓了", "desc": "累计获得 150 金币", "stat": "gold_earned", "target": 150},
	{"id": "a_dmg_300", "title": "长夜", "desc": "累计造成 300 点伤害", "stat": "damage_dealt", "target": 300},
	{"id": "a_dmg_600", "title": "不止一点", "desc": "累计造成 600 点伤害", "stat": "damage_dealt", "target": 600},
	{"id": "a_kill_100", "title": "百盏之外", "desc": "击败 100 个敌人", "stat": "kills", "target": 100},
	{"id": "a_gold_300", "title": "满载", "desc": "累计获得 300 金币", "stat": "gold_earned", "target": 300},
	{"id": "a_level_12", "title": "不灭", "desc": "达到 12 级", "stat": "level", "target": 12},
]

static func all() -> Array:
	return ACHIEVEMENTS
