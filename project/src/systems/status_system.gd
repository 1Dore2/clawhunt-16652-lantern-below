class_name StatusSystem
extends RefCounted

## Per-enemy damage-over-time statuses stored as integer turn counters:
##   enemy["poison"] -> damage at the start of that enemy's action
##   enemy["burn"]   -> stronger but shorter
## They tick before the enemy moves, and can kill (which removes the enemy).

const POISON_DAMAGE := 2
const BURN_DAMAGE := 3
const POISON_NAME := "中毒"
const BURN_NAME := "灼烧"

static func apply_poison(enemy: Dictionary, turns: int) -> void:
	enemy["poison"] = maxi(int(enemy.get("poison", 0)), turns)

static func apply_burn(enemy: Dictionary, turns: int) -> void:
	enemy["burn"] = maxi(int(enemy.get("burn", 0)), turns)

static func has_any(enemy: Dictionary) -> bool:
	return int(enemy.get("poison", 0)) > 0 or int(enemy.get("burn", 0)) > 0

static func summary(enemy: Dictionary) -> String:
	var parts: Array = []
	if int(enemy.get("poison", 0)) > 0:
		parts.append("%s %d" % [POISON_NAME, int(enemy.get("poison", 0))])
	if int(enemy.get("burn", 0)) > 0:
		parts.append("%s %d" % [BURN_NAME, int(enemy.get("burn", 0))])
	return " / ".join(parts)

## Called once per enemy per player turn, before AI decides its action.
static func tick_enemy(gs, enemy: Dictionary) -> void:
	if not gs.floor_state.enemies.has(enemy):
		return
	if int(enemy.get("burn", 0)) > 0:
		enemy["burn"] = int(enemy["burn"]) - 1
		gs.add_event({"type": "status_tick", "uid": int(enemy.get("uid", 0)), "kind": "burn"})
		CombatSystem.damage_enemy(gs, enemy, BURN_DAMAGE, "burn")
		if not gs.floor_state.enemies.has(enemy):
			return
	if int(enemy.get("poison", 0)) > 0:
		enemy["poison"] = int(enemy["poison"]) - 1
		gs.add_event({"type": "status_tick", "uid": int(enemy.get("uid", 0)), "kind": "poison"})
		CombatSystem.damage_enemy(gs, enemy, POISON_DAMAGE, "poison")

static func tick_all(gs) -> void:
	var snapshot: Array = gs.floor_state.enemies.duplicate()
	for enemy in snapshot:
		if gs.state != "playing":
			return
		tick_enemy(gs, enemy)
