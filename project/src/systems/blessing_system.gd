class_name BlessingSystem
extends RefCounted

## Applies one random "灯愿" boon (deterministic through gs.rng).

static func grant(gs) -> Dictionary:
	var pool: Array = BlessingData.all()
	var pick: Dictionary = gs.rng.pick(pool)
	var amount: int = int(pick.get("amount", 0))
	match String(pick.get("effect", "")):
		"attack":
			gs.attack = int(gs.attack) + amount
		"defence":
			gs.defence = int(gs.defence) + amount
		"max_hp":
			gs.max_hp = int(gs.max_hp) + amount
			gs.hp = mini(int(gs.max_hp), int(gs.hp) + amount)
		"max_energy":
			gs.max_energy = int(gs.max_energy) + amount
			gs.energy = mini(int(gs.max_energy), int(gs.energy) + amount)
		"gold":
			gs.gold = int(gs.gold) + amount
			gs.stats["gold_earned"] = int(gs.stats.get("gold_earned", 0)) + amount
		"light":
			gs.hp = mini(int(gs.max_hp), int(gs.hp) + amount)
			gs.floor_state.revealed = true
		_:
			pass
	gs.add_message("灯愿 · %s：%s" % [String(pick.get("title", "")), String(pick.get("text", ""))])
	gs.add_event({"type": "blessing", "id": String(pick.get("id", ""))})
	return pick
