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
	{"id": "e_whisper", "title": "低语", "text": "墙缝里传出一句低语，火苗跟着抖了一下。", "effect": "energy", "amount": 1},
	{"id": "e_scratch", "title": "抓痕", "text": "地上多了几道新抓痕。", "effect": "hurt", "amount": 3},
	{"id": "e_drip2", "title": "潮气", "text": "后颈一凉。", "effect": "hurt", "amount": 2},
	{"id": "e_tide", "title": "潮涨", "text": "水漫上来一点，灯油也浮起一点。", "effect": "heal", "amount": 4},
	{"id": "e_trade", "title": "以物易物", "text": "不知谁留下一枚旧钱。", "effect": "gold", "amount": 7},
	{"id": "e_span", "title": "缝隙", "text": "墙缝里透出一点光。", "effect": "energy", "amount": 2},
	{"id": "e_web", "title": "蛛网", "text": "一层薄网被风揭开，露出后面的路。", "effect": "reveal", "amount": 0},
	{"id": "e_lamp2", "title": "新灯", "text": "角落里少见的亮。", "effect": "lantern", "amount": 0},
	{"id": "e_hum", "title": "哼唱", "text": "有人哼着走调的灯歌。", "effect": "heal", "amount": 2},
	{"id": "e_dust", "title": "落灰", "text": "顶上落下一层灰。", "effect": "hurt", "amount": 1},
	{"id": "e_gift", "title": "小包裹", "text": "谁把一个小布包塞在墙根。", "effect": "gold", "amount": 4},
	{"id": "e_echo2", "title": "回声", "text": "你的脚步在远处又响了一遍。", "effect": "energy", "amount": 1},
]

static func all() -> Array:
	return EVENTS

static func pick(rng: GameRng) -> Dictionary:
	return rng.pick(EVENTS)
