class_name QuestSystem
extends RefCounted

## Turns QuestData rows into progress rows for the HUD.

static func progress(gs) -> Array:
	var rows: Array = []
	for quest in QuestData.all():
		var stat_name := String(quest.get("stat", ""))
		var current := 0
		if stat_name == "floors_cleared":
			current = int(gs.stats.get("floors_cleared", 0))
		else:
			current = int(gs.stats.get(stat_name, 0))
		var target: int = int(quest.get("target", 1))
		rows.append({
			"id": String(quest.get("id", "")),
			"title": String(quest.get("title", "")),
			"current": mini(current, target),
			"target": target,
			"done": current >= target,
		})
	return rows

static func completed(gs) -> Array:
	var out: Array = []
	for row in progress(gs):
		if bool(row.get("done", false)):
			out.append(String(row.get("id", "")))
	return out

static func next_objective(gs) -> Dictionary:
	for row in progress(gs):
		if not bool(row.get("done", false)):
			return row
	return {}
