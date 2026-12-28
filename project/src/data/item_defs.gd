class_name ItemDefs
extends RefCounted

## Items are split into consumables (used from the inventory panel),
## equipment (applied immediately on pickup) and valuables (score only).

const ITEMS := {
	"potion_small": {
		"name": "微光药水", "kind": "consumable", "glyph": "+", "color": "#7fe8a0",
		"effect": "heal", "amount": 12, "value": 4,
		"desc": "恢复 12 点生命。",
	},
	"potion_large": {
		"name": "月光药水", "kind": "consumable", "glyph": "+", "color": "#b6ffd0",
		"effect": "heal", "amount": 26, "value": 9,
		"desc": "恢复 26 点生命。",
	},
	"energy_cell": {
		"name": "灯芯电池", "kind": "consumable", "glyph": "*", "color": "#ffd166",
		"effect": "energy", "amount": 2, "value": 6,
		"desc": "立刻获得 2 点能量。",
	},
	"smoke_bomb": {
		"name": "雾弹", "kind": "consumable", "glyph": "o", "color": "#c2c9d6",
		"effect": "stun_adjacent", "amount": 2, "value": 7,
		"desc": "眩晕相邻敌人 2 回合。",
	},
	"fire_flask": {
		"name": "烛火瓶", "kind": "consumable", "glyph": "f", "color": "#ff9c6e",
		"effect": "damage_adjacent", "amount": 8, "value": 7,
		"desc": "对相邻所有敌人造成 8 点伤害。",
	},
	"scroll_reveal": {
		"name": "勘图卷", "kind": "consumable", "glyph": "?", "color": "#9ab7ff",
		"effect": "reveal", "amount": 0, "value": 5,
		"desc": "标出本层所有敌人与楼梯的位置。",
	},
	"weapon_shard": {
		"name": "锐片", "kind": "equipment", "glyph": "/", "color": "#ffb45f",
		"effect": "atk_up", "amount": 1, "value": 10,
		"desc": "攻击 +1（永久）。",
	},
	"shield_plate": {
		"name": "护板", "kind": "equipment", "glyph": "]", "color": "#8fd3ff",
		"effect": "def_up", "amount": 1, "value": 10,
		"desc": "防御 +1（永久）。",
	},
	"lantern_oil": {
		"name": "灯油", "kind": "equipment", "glyph": "%", "color": "#ffd166",
		"effect": "max_energy_up", "amount": 1, "value": 12,
		"desc": "能量上限 +1（永久）。",
	},
	"heart_lantern": {
		"name": "心灯", "kind": "equipment", "glyph": "&", "color": "#ff8fa3",
		"effect": "max_hp_up", "amount": 10, "value": 12,
		"desc": "生命上限 +10 并回复 10 点。",
	},
	"brass_key": {
		"name": "铜钥匙", "kind": "valuable", "glyph": "k", "color": "#c9a227",
		"effect": "none", "amount": 0, "value": 6,
		"desc": "沉甸甸的旧钥匙。",
	},
	"tide_pearl": {
		"name": "潮珠", "kind": "valuable", "glyph": "o", "color": "#7fe8f0",
		"effect": "none", "amount": 0, "value": 15,
		"desc": "门厅深处的珠子。",
	},
	"mirror_shard": {
		"name": "镜片", "kind": "valuable", "glyph": "o", "color": "#c7a6ff",
		"effect": "none", "amount": 0, "value": 12,
		"desc": "映不出自己的镜片。",
	},
	"ember_core": {
		"name": "余烬核", "kind": "valuable", "glyph": "o", "color": "#ff9c6e",
		"effect": "none", "amount": 0, "value": 18,
		"desc": "还在发烫的灰烬核心。",
	},
	"well_coin": {
		"name": "井底钱", "kind": "valuable", "glyph": "o", "color": "#c2c9d6",
		"effect": "none", "amount": 0, "value": 20,
		"desc": "不知是谁投下井的旧钱。",
	},
	"wick_ash": {
		"name": "灯芯灰", "kind": "valuable", "glyph": "o", "color": "#ffd166",
		"effect": "none", "amount": 0, "value": 30,
		"desc": "灯芯之主燃尽后的灰。",
	},

	"potion_mega": {
		"name": "灯油大瓶", "kind": "consumable", "glyph": "+", "color": "#d0ffe0",
		"effect": "heal", "amount": 40, "value": 16,
		"desc": "恢复 40 点生命。",
	},
	"energy_flask": {
		"name": "满盏灯油", "kind": "consumable", "glyph": "*", "color": "#ffe08a",
		"effect": "energy", "amount": 4, "value": 14,
		"desc": "立刻获得 4 点能量。",
	},
	"big_bomb": {
		"name": "大烛火瓶", "kind": "consumable", "glyph": "f", "color": "#ff7a4d",
		"effect": "damage_adjacent", "amount": 14, "value": 14,
		"desc": "对相邻所有敌人造成 14 点伤害并点燃。",
	},
	"flash_bomb": {
		"name": "闪爆弹", "kind": "consumable", "glyph": "o", "color": "#fff3c4",
		"effect": "stun_adjacent", "amount": 3, "value": 12,
		"desc": "眩晕相邻敌人 3 回合。",
	},
	"weapon_shard_big": {
		"name": "锐片·大", "kind": "equipment", "glyph": "/", "color": "#ffb45f",
		"effect": "atk_up", "amount": 2, "value": 20,
		"desc": "攻击 +2（永久）。",
	},
	"shield_plate_big": {
		"name": "护板·大", "kind": "equipment", "glyph": "]", "color": "#8fd3ff",
		"effect": "def_up", "amount": 2, "value": 20,
		"desc": "防御 +2（永久）。",
	},
	"lantern_oil_big": {
		"name": "灯油·满", "kind": "equipment", "glyph": "%", "color": "#ffd166",
		"effect": "max_energy_up", "amount": 2, "value": 22,
		"desc": "能量上限 +2（永久）。",
	},
	"heart_lantern_big": {
		"name": "心灯·大", "kind": "equipment", "glyph": "&", "color": "#ff8fa3",
		"effect": "max_hp_up", "amount": 20, "value": 22,
		"desc": "生命上限 +20 并回复 20 点。",
	},
	"gold_idol": {
		"name": "小金像", "kind": "valuable", "glyph": "o", "color": "#ffd166",
		"effect": "none", "amount": 0, "value": 25,
		"desc": "不知道拜的是谁。",
	},
	"ruby": {
		"name": "红石", "kind": "valuable", "glyph": "o", "color": "#ff6b6b",
		"effect": "none", "amount": 0, "value": 22,
		"desc": "在灯下会发热的石头。",
	},
	"amber": {
		"name": "琥珀", "kind": "valuable", "glyph": "o", "color": "#ffb45f",
		"effect": "none", "amount": 0, "value": 18,
		"desc": "里面封着一只很小的蛾。",
	},
	"ink_stone": {
		"name": "墨石", "kind": "valuable", "glyph": "o", "color": "#7a6bd6",
		"effect": "none", "amount": 0, "value": 24,
		"desc": "写过的字会慢慢浮出来。",
	},
}

static func get_item(id: String) -> Dictionary:
	return ITEMS.get(id, {})

static func exists(id: String) -> bool:
	return ITEMS.has(id)

static func ids() -> Array:
	return ITEMS.keys()

static func display_name(id: String) -> String:
	return String(ITEMS.get(id, {}).get("name", id))

static func color(id: String) -> String:
	return String(ITEMS.get(id, {}).get("color", "#ffffff"))

static func glyph(id: String) -> String:
	return String(ITEMS.get(id, {}).get("glyph", "?"))

static func is_consumable(id: String) -> bool:
	return String(ITEMS.get(id, {}).get("kind", "")) == "consumable"

static func is_equipment(id: String) -> bool:
	return String(ITEMS.get(id, {}).get("kind", "")) == "equipment"

static func roll_drop(floor_index: int, rng: GameRng) -> String:
	## Weighted loot table that shifts toward better items on deeper floors.
	var common: Array = ["potion_small", "potion_small", "energy_cell", "smoke_bomb"]
	var rare: Array = ["potion_large", "fire_flask", "scroll_reveal", "weapon_shard", "shield_plate"]
	var epic: Array = ["lantern_oil", "heart_lantern"]
	var roll := rng.next_float()
	if floor_index >= 4 and roll < 0.18:
		return String(rng.pick(epic))
	if floor_index >= 2 and roll < 0.45:
		return String(rng.pick(rare))
	return String(rng.pick(common))
