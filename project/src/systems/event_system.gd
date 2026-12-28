class_name EventSystem
extends RefCounted

## Floor ambience events: every INTERVAL floor turns one event fires.

const INTERVAL := 18

static func tick(gs) -> Dictionary:
	if gs.floor_turn <= 0 or gs.floor_turn % INTERVAL != 0:
		return {}
	var ev: Dictionary = EventData.pick(gs.rng)
	apply(gs, ev)
	return ev

static func apply(gs, ev: Dictionary) -> void:
	var amount: int = int(ev.get("amount", 0))
	gs.add_message("—— %s：%s" % [String(ev.get("title", "")), String(ev.get("text", ""))])
	gs.add_event({"type": "floor_event", "id": String(ev.get("id", ""))})
	match String(ev.get("effect", "")):
		"heal":
			gs.hp = mini(int(gs.max_hp), int(gs.hp) + amount)
		"hurt":
			CombatSystem.damage_player(gs, amount, "event")
		"gold":
			gs.gold = int(gs.gold) + amount
			gs.stats["gold_earned"] = int(gs.stats.get("gold_earned", 0)) + amount
		"energy":
			gs.energy = mini(int(gs.max_energy), int(gs.energy) + amount)
		"reveal":
			gs.floor_state.revealed = true
		"lantern":
			_light_a_lantern(gs)
		_:
			pass

static func _light_a_lantern(gs) -> void:
	## Converts one plain floor tile into a lantern tile when possible.
	var slots: Array = gs.floor_state.free_floor_tiles()
	for pos in slots:
		if gs.floor_state.tile_at(pos) == GameConst.TILE_FLOOR:
			gs.floor_state.set_tile(pos, GameConst.TILE_LANTERN)
			gs.add_event({"type": "lantern_spawn", "pos": [pos.x, pos.y]})
			return
