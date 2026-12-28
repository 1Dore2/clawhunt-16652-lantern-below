class_name EnemySkillData
extends RefCounted

## Special actions some enemy archetypes can use once their cooldown is ready.
## Effects: damage / drain / heal_self / drain_energy / steal_gold / summon / blink.

const SKILLS := {
	"quake": {"name": "震地", "reach": 2, "cooldown": 5, "effect": "damage", "amount": 6,
		"text": "重重砸了一下地面。"},
	"drain": {"name": "吸取", "reach": 3, "cooldown": 4, "effect": "drain", "amount": 4,
		"text": "吸走你一点灯油。"},
	"charge": {"name": "冲撞", "reach": 4, "cooldown": 4, "effect": "damage", "amount": 5,
		"text": "低头冲了过来。"},
	"roar": {"name": "咆哮", "reach": 2, "cooldown": 5, "effect": "drain_energy", "amount": 1,
		"text": "发出一声低吼，灯火被压得矮了一截。"},
	"heal": {"name": "回火", "reach": 0, "cooldown": 6, "effect": "heal_self", "amount": 6,
		"text": "把散出去的火收了回来。"},
	"summon": {"name": "唤伴", "reach": 0, "cooldown": 8, "effect": "summon", "amount": 1,
		"text": "朝暗处叫了一声。"},
	"curse": {"name": "摸钱包", "reach": 5, "cooldown": 6, "effect": "steal_gold", "amount": 5,
		"text": "擦过你的衣角，钱袋轻了一点。"},
	"venom": {"name": "喷毒", "reach": 3, "cooldown": 4, "effect": "damage", "amount": 3,
		"text": "喷出一口毒雾。"},
	"stun_shot": {"name": "定身弹", "reach": 4, "cooldown": 7, "effect": "drain_energy", "amount": 2,
		"text": "打出一发冷光，你的手慢了半拍。"},
	"blink": {"name": "闪现", "reach": 6, "cooldown": 6, "effect": "blink", "amount": 0,
		"text": "在灯影里晃了一下，人已到了近前。"},
}

const BY_TYPE := {
	"skeleton": "quake",
	"ghost": "drain",
	"imp": "charge",
	"golem": "quake",
	"guardian": "roar",
	"sentinel": "stun_shot",
	"shade": "curse",
	"wick_lord": "heal",
	"archer": "venom",
	"turret": "venom",
	"brute": "charge",
	"spitter": "venom",
	"ember_hound": "charge",
	"shade_hound": "blink",
	"crawler": "venom",
}

static func get_skill(skill_id: String) -> Dictionary:
	return SKILLS.get(skill_id, {})

static func skill_for(enemy_type: String) -> String:
	return String(BY_TYPE.get(enemy_type, ""))

static func all() -> Array:
	return SKILLS.keys()
