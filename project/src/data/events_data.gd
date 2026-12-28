class_name EventData
extends RefCounted

## Random floor events triggered by EventSystem every few turns.
## effect grammar: heal / hurt / gold / energy / reveal / lantern

const EVENTS := [
	{"id": "e_spring", "title": "渗水的墙角", "text": "墙缝里渗出一滴灯油。", "effect": "heal", "amount": 6},
	{"id": "e_swarm", "title": "潮气反涌", "text": "一股潮气顶上来，你的胸口一痛。", "effect": "hurt", "amount": 4},
	{"id": "e_coin", "title": "井边旧钱", "text": "脚下的缝隙里卡着一枚旧钱。", "effect": "gold", "amount": 5},
	{"id": "e_charge", "title": "灯芯回响", "text": "灯芯自己亮了一下。", "effect": "energy", "amount": 2},
	{"id": "e_insight", "title": "残卷低语", "text": "灯下浮出一段旧字，整层的地形在脑中亮起。", "effect": "reveal", "amount": 0},
	{"id": "e_lantern", "title": "无风自燃", "text": "角落里的灯芯被点着了。", "effect": "lantern", "amount": 0},
	{"id": "e_echo", "title": "回声", "text": "有人在你身后轻声说了一句什么，你听不清。", "effect": "heal", "amount": 3},
	{"id": "e_drip", "title": "滴水穿石", "text": "一滴水落在灯罩上，火光晃了晃。", "effect": "energy", "amount": 1},
]

static func all() -> Array:
	return EVENTS

static func pick(rng: GameRng) -> Dictionary:
	return rng.pick(EVENTS)
