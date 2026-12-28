class_name AchievementSystem
extends RefCounted

## Evaluated on demand (no saved state): a list of unlocked achievement ids
## derived from the current GameState stats.

static func stat_value(gs, stat_name: String) -> int:
	match stat_name:
		"kills":
			return int(gs.stats.get("kills", 0))
		"gold_earned":
			return int(gs.stats.get("gold_earned", 0))
		"damage_dealt":
			return int(gs.stats.get("damage_dealt", 0))
		"skills_used":
			return int(gs.stats.get("skills_used", 0))
		"items_used":
			return int(gs.stats.get("items_used", 0))
		"floor":
			return gs.floor_index
		"level":
			return gs.level
		_:
			return 0

static func unlocked(gs) -> Array:
	var out: Array = []
	for ach in AchievementData.all():
		if stat_value(gs, String(ach.get("stat", ""))) >= int(ach.get("target", 1)):
			out.append(String(ach.get("id", "")))
	return out

static func is_unlocked(gs, achievement_id: String) -> bool:
	return unlocked(gs).has(achievement_id)

static func new_since(gs, previous: Array) -> Array:
	var fresh: Array = []
	for id in unlocked(gs):
		if not previous.has(id):
			fresh.append(id)
	return fresh
