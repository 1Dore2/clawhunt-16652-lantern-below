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
]

static func all() -> Array:
	return BLESSINGS
