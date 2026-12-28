class_name RunHistory
extends RefCounted

## Append-only JSONL log of finished runs (user://), shown in the stats panel.

const PATH := "user://lantern_below_history.jsonl"
const MAX_READ := 50

static func append(gs) -> bool:
	var file := FileAccess.open(PATH, FileAccess.READ_WRITE)
	if file == null:
		file = FileAccess.open(PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.seek_end()
	var row: Dictionary = {
		"ts": Time.get_datetime_string_from_system(),
		"seed": gs.seed_value,
		"state": gs.state,
		"floor": gs.floor_index,
		"turn": gs.turn,
		"kills": int(gs.stats.get("kills", 0)),
		"gold": gs.gold,
		"level": gs.level,
		"hp": gs.hp,
	}
	file.store_line(JSON.stringify(row))
	file.close()
	return true

static func read_all() -> Array:
	var out: Array = []
	if not FileAccess.file_exists(PATH):
		return out
	var file := FileAccess.open(PATH, FileAccess.READ)
	if file == null:
		return out
	while not file.eof_reached():
		var line := file.get_line().strip_edges()
		if line == "":
			continue
		var parsed: Variant = JSON.parse_string(line)
		if typeof(parsed) == TYPE_DICTIONARY:
			out.append(parsed)
	file.close()
	if out.size() > MAX_READ:
		out = out.slice(out.size() - MAX_READ)
	return out

static func summary_lines(limit: int = 10) -> Array:
	var rows: Array = read_all()
	var lines: Array = []
	var start: int = maxi(0, rows.size() - limit)
	for i in range(start, rows.size()):
		var row: Dictionary = rows[i]
		lines.append("%s  seed=%s  %s  第%s层  回合%s  击杀%s  金币%s" % [
			String(row.get("ts", "")),
			str(row.get("seed", "")),
			String(row.get("state", "")),
			str(row.get("floor", "")),
			str(row.get("turn", "")),
			str(row.get("kills", "")),
			str(row.get("gold", "")),
		])
	return lines

static func best_kills() -> int:
	var best := 0
	for row in read_all():
		best = maxi(best, int(row.get("kills", 0)))
	return best

static func total_runs() -> int:
	return read_all().size()

static func clear() -> void:
	if FileAccess.file_exists(PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PATH))
