class_name SkillDefs
extends RefCounted

## Active skills bound to keys 1-4. Energy costs come from here,
## the actual resolution lives in SkillSystem.

const ORDER := ["dash", "burst", "ward", "flare"]

const SKILLS := {
	"dash": {
		"name": "冲刺",
		"key": 1,
		"cost": 1,
		"cooldown": 2,
		"range": 3,
		"color": "#9ab7ff",
		"desc": "沿面朝方向穿过空格，最多 3 格；撞到敌人则停下并造成 2 点伤害。",
	},
	"burst": {
		"name": "灯爆",
		"key": 2,
		"cost": 2,
		"cooldown": 3,
		"range": 1,
		"color": "#ffb45f",
		"desc": "对相邻 8 格内的敌人造成 9 点伤害。",
	},
	"ward": {
		"name": "灯罩",
		"key": 3,
		"cost": 1,
		"cooldown": 3,
		"range": 0,
		"color": "#7fe8a0",
		"desc": "获得 6 点护盾，持续到你的下个回合开始。",
	},
	"flare": {
		"name": "照明",
		"key": 4,
		"cost": 1,
		"cooldown": 4,
		"range": 2,
		"color": "#ffd166",
		"desc": "两格内敌人眩晕 1 回合，并揭示本层地图。",
	},
}

static func get_skill(id: String) -> Dictionary:
	return SKILLS.get(id, {})

static func exists(id: String) -> bool:
	return SKILLS.has(id)

static func display_name(id: String) -> String:
	return String(SKILLS.get(id, {}).get("name", id))

static func cost(id: String) -> int:
	return int(SKILLS.get(id, {}).get("cost", 0))

static func cooldown(id: String) -> int:
	return int(SKILLS.get(id, {}).get("cooldown", 0))

static func by_key(key_number: int) -> String:
	for id in ORDER:
		if int(SKILLS[id].get("key", 0)) == key_number:
			return id
	return ""

static func mastery_level(uses: int) -> int:
	## 1 at 0-4 uses, 2 at 5-9, 3 at 10+.
	return clampi(1 + uses / 5, 1, 3)

static func mastery_label(level: int) -> String:
	match level:
		3:
			return "III"
		2:
			return "II"
		_:
			return "I"
