class_name EnemyTypes
extends RefCounted

## Enemy archetypes. Every field here is read by AiSystem / CombatSystem.
## speed = number of actions an enemy takes per player turn (1 = normal, 2 = fast).
## reach = maximum attack distance in Manhattan steps (1 = melee).
## ai modes: chase, erratic, ranged, guard, mimic, stationary, boss, skirmish.

const TYPES := {
	"slime": {
		"name": "潮泥",
		"glyph": "s",
		"color": "#6ad0a8",
		"hp": 8, "atk": 3, "def": 0, "speed": 1, "xp": 2, "gold": 1,
		"reach": 1, "ai": "chase", "min_floor": 1,
		"desc": "门厅里最常见的潮泥。走得慢，但成群出现。",
	},
	"bat": {
		"name": "岩蝠",
		"glyph": "b",
		"color": "#9ab7ff",
		"hp": 6, "atk": 2, "def": 0, "speed": 2, "xp": 3, "gold": 1,
		"reach": 1, "ai": "erratic", "min_floor": 1,
		"desc": "每回合能行动两次，路线不规则。",
	},
	"crawler": {
		"name": "掘地虫",
		"glyph": "c",
		"color": "#b38b5d",
		"hp": 10, "atk": 4, "def": 0, "speed": 1, "xp": 4, "gold": 2,
		"reach": 1, "ai": "chase", "min_floor": 2,
		"desc": "锈径里钻行的虫子，被打中会缩成一团。",
	},
	"skeleton": {
		"name": "锈卒",
		"glyph": "k",
		"color": "#d9d2c0",
		"hp": 14, "atk": 5, "def": 1, "speed": 1, "xp": 5, "gold": 3,
		"reach": 1, "ai": "chase", "min_floor": 2,
		"desc": "披着锈甲的旧日守卫，防高一档。",
	},
	"archer": {
		"name": "镜偶",
		"glyph": "a",
		"color": "#c7a6ff",
		"hp": 9, "atk": 4, "def": 0, "speed": 1, "xp": 5, "gold": 3,
		"reach": 4, "ai": "ranged", "min_floor": 3,
		"desc": "隔着四格放镜片，靠近会后退。",
	},
	"ghost": {
		"name": "潮灵",
		"glyph": "g",
		"color": "#7fe8f0",
		"hp": 10, "atk": 4, "def": 0, "speed": 1, "xp": 4, "gold": 2,
		"reach": 1, "ai": "erratic", "min_floor": 3,
		"desc": "时隐时现的影子，忽远忽近。",
	},
	"imp": {
		"name": "灯芯小鬼",
		"glyph": "i",
		"color": "#ffb45f",
		"hp": 7, "atk": 3, "def": 0, "speed": 2, "xp": 4, "gold": 2,
		"reach": 1, "ai": "chase", "min_floor": 4,
		"desc": "快、脆、烦。专挑残血追。",
	},
	"wisp": {
		"name": "游灯",
		"glyph": "w",
		"color": "#ffe08a",
		"hp": 8, "atk": 4, "def": 0, "speed": 1, "xp": 4, "gold": 2,
		"reach": 2, "ai": "skirmish", "min_floor": 4,
		"desc": "只在你两格内才出手，其余时间绕着走。",
	},
	"golem": {
		"name": "灰烬魔像",
		"glyph": "G",
		"color": "#a8a29a",
		"hp": 22, "atk": 7, "def": 2, "speed": 1, "xp": 8, "gold": 5,
		"reach": 1, "ai": "chase", "min_floor": 4,
		"desc": "厚甲重拳。每两回合才动一次。",
		"slow": true,
	},
	"mimic": {
		"name": "伪箱",
		"glyph": "M",
		"color": "#ff866e",
		"hp": 12, "atk": 6, "def": 1, "speed": 1, "xp": 6, "gold": 8,
		"reach": 1, "ai": "mimic", "min_floor": 3,
		"desc": "装成补给箱，靠近才露出牙齿。",
	},
	"turret": {
		"name": "烛台哨兵",
		"glyph": "t",
		"color": "#ff9c6e",
		"hp": 12, "atk": 5, "def": 1, "speed": 1, "xp": 5, "gold": 3,
		"reach": 5, "ai": "stationary", "min_floor": 4,
		"desc": "不会动，五格内每两回合射一束烛火。",
		"slow": true,
	},
	"guardian": {
		"name": "守井者",
		"glyph": "Q",
		"color": "#8fd3ff",
		"hp": 30, "atk": 8, "def": 2, "speed": 1, "xp": 12, "gold": 8,
		"reach": 2, "ai": "guard", "min_floor": 5,
		"desc": "守在井口的石像，只有靠近井才会动。",
	},
	"sentinel": {
		"name": "铁哨",
		"glyph": "S",
		"color": "#c2c9d6",
		"hp": 16, "atk": 6, "def": 1, "speed": 1, "xp": 7, "gold": 4,
		"reach": 1, "ai": "chase", "min_floor": 5,
		"desc": "井壁上的哨兵，和灯芯之主同层出现。",
	},
	"shade": {
		"name": "灯影",
		"glyph": "h",
		"color": "#6b5cff",
		"hp": 14, "atk": 6, "def": 0, "speed": 1, "xp": 6, "gold": 2,
		"reach": 1, "ai": "skirmish", "min_floor": 5,
		"desc": "半血后开始逃跑，逃两回合又回来。",
		"flee_below_half": true,
	},
	"wick_lord": {
		"name": "灯芯之主",
		"glyph": "W",
		"color": "#ffd166",
		"hp": 60, "atk": 10, "def": 2, "speed": 1, "xp": 30, "gold": 30,
		"reach": 2, "ai": "boss", "min_floor": 6,
		"desc": "六层的尽头。每三回合喷一圈烛火。",
		"boss": true,
	},
	"moth": {
		"name": "灯蛾",
		"glyph": "m",
		"color": "#f6e7a8",
		"hp": 5, "atk": 2, "def": 0, "speed": 2, "xp": 3, "gold": 1,
		"reach": 1, "ai": "erratic", "min_floor": 2,
		"desc": "扑火的蛾子。快、轻，烦人。",
	},
	"brute": {
		"name": "锈墩",
		"glyph": "B",
		"color": "#c98f5a",
		"hp": 20, "atk": 6, "def": 1, "speed": 1, "xp": 7, "gold": 4,
		"reach": 1, "ai": "chase", "min_floor": 3,
		"desc": "锈径里长胖的守卫。走得直，打得重。",
	},
	"spitter": {
		"name": "吐镜者",
		"glyph": "p",
		"color": "#b892ff",
		"hp": 10, "atk": 4, "def": 0, "speed": 1, "xp": 6, "gold": 3,
		"reach": 3, "ai": "ranged", "min_floor": 4,
		"desc": "三格之内会往你身上吐碎镜片。",
	},
	"ember_hound": {
		"name": "余烬犬",
		"glyph": "d",
		"color": "#ff7a4d",
		"hp": 12, "atk": 5, "def": 0, "speed": 2, "xp": 8, "gold": 4,
		"reach": 1, "ai": "chase", "min_floor": 4,
		"desc": "灰烬回廊的看门狗，一次扑两下。",
	},
	"shade_hound": {
		"name": "井影犬",
		"glyph": "D",
		"color": "#6b8cff",
		"hp": 14, "atk": 6, "def": 1, "speed": 1, "xp": 9, "gold": 5,
		"reach": 1, "ai": "skirmish", "min_floor": 5,
		"desc": "半血后会退回井边的影子里。",
		"flee_below_half": true,
	},
}

static func get_type(id: String) -> Dictionary:
	return TYPES.get(id, {})

static func exists(id: String) -> bool:
	return TYPES.has(id)

static func ids() -> Array:
	return TYPES.keys()

static func display_name(id: String) -> String:
	return String(TYPES.get(id, {}).get("name", id))

static func glyph(id: String) -> String:
	return String(TYPES.get(id, {}).get("glyph", "?"))

static func color(id: String) -> String:
	return String(TYPES.get(id, {}).get("color", "#ffffff"))

static func boss_ids() -> Array:
	var out: Array = []
	for id in TYPES:
		if bool(TYPES[id].get("boss", false)):
			out.append(id)
	return out

static func for_floor(floor_index: int) -> Array:
	var out: Array = []
	for id in TYPES:
		if int(TYPES[id].get("min_floor", 1)) <= floor_index:
			out.append(id)
	return out
