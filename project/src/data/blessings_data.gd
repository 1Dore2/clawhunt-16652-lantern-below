class_name BlessingData
extends RefCounted

## "灯愿" — a small permanent boon granted whenever a floor is fully cleared
## and the player takes the stairs.

const BLESSINGS := [
	{"id": "b_blade", "title": "锋利之愿", "text": "攻击 +1", "effect": "attack", "amount": 1},
	{"id": "b_shell", "title": "坚壳之愿", "text": "防御 +1", "effect": "defence", "amount": 1},
	{"id": "b_life", "title": "长夜之愿", "text": "生命上限 +6", "effect": "max_hp", "amount": 6},
	{"id": "b_spark", "title": "余烬之愿", "text": "能量上限 +1", "effect": "max_energy", "amount": 1},
	{"id": "b_purse", "title": "丰足之愿", "text": "金币 +12", "effect": "gold", "amount": 12},
	{"id": "b_light", "title": "明灯之愿", "text": "点亮本层的灯芯并回复 8 点生命", "effect": "light", "amount": 8},
	{"id": "b_power", "title": "力之愿", "text": "攻击 +2", "effect": "attack", "amount": 2},
	{"id": "b_guard", "title": "甲之愿", "text": "防御 +2", "effect": "defence", "amount": 2},
	{"id": "b_well", "title": "深愿", "text": "生命上限 +12", "effect": "max_hp", "amount": 12},
	{"id": "b_flame", "title": "焰愿", "text": "能量上限 +2", "effect": "max_energy", "amount": 2},
	{"id": "b_rich", "title": "金愿", "text": "金币 +25", "effect": "gold", "amount": 25},
	{"id": "b_dawn", "title": "晨愿", "text": "回复 20 点生命并揭示本层", "effect": "light", "amount": 20},
]

static func all() -> Array:
	return BLESSINGS
