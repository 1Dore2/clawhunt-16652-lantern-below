class_name CodexSystem
extends RefCounted

## Lore entries unlock automatically when a floor is first entered.

static func unlock_for_floor(gs, floor_index: int) -> Array:
	var fresh: Array = []
	for entry in LoreData.by_floor(floor_index):
		var entry_id := String(entry.get("id", ""))
		if entry_id == "":
			continue
		if not gs.lore_found.has(entry_id):
			gs.lore_found.append(entry_id)
			fresh.append(entry_id)
	if not fresh.is_empty():
		gs.add_event({"type": "lore_unlocked", "entries": fresh})
	return fresh

static func entries_for_player(gs) -> Array:
	var out: Array = []
	for entry in LoreData.all():
		var entry_id := String(entry.get("id", ""))
		out.append({
			"id": entry_id,
			"title": String(entry.get("title", "")),
			"body": String(entry.get("body", "")),
			"floor": int(entry.get("floor", 0)),
			"found": gs.lore_found.has(entry_id),
		})
	return out

static func found_count(gs) -> int:
	return gs.lore_found.size()

static func total_count() -> int:
	return LoreData.count()
