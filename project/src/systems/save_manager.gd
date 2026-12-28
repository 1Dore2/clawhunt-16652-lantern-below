class_name SaveManager
extends RefCounted

## JSON save files on user:// (never on the project folder).
## save_game() writes the full GameState dictionary; load_game() restores it.

const SAVE_PATH := "user://lantern_below_save.json"
const SETTINGS_PATH := "user://lantern_below_settings.json"

const DEFAULT_SETTINGS := {
	"volume": 70,
	"sfx": true,
	"hints": true,
	"text_speed": 1,
}

static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

static func save_game(gs) -> bool:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(gs.to_dict(), "", false))
	f.close()
	return true

static func load_game(gs) -> bool:
	if not has_save():
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var text := f.get_as_text()
	f.close()
	var data: Variant = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY:
		return false
	gs.from_dict(data)
	return true

static func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))

static func read_save_header() -> Dictionary:
	## Quick peek used by the title screen (floor / level / turns).
	if not has_save():
		return {}
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return {}
	var text := f.get_as_text()
	f.close()
	var data: Variant = JSON.parse_string(text)
	if typeof(data) != TYPE_DICTIONARY:
		return {}
	var player: Dictionary = data.get("player", {})
	return {
		"floor_index": int(data.get("floor_index", 1)),
		"turn": int(data.get("turn", 0)),
		"level": int(player.get("level", 1)),
		"hp": int(player.get("hp", 0)),
	}

static func load_settings() -> Dictionary:
	var out: Dictionary = DEFAULT_SETTINGS.duplicate()
	if not FileAccess.file_exists(SETTINGS_PATH):
		return out
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if f == null:
		return out
	var data: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(data) == TYPE_DICTIONARY:
		for key in out:
			if data.has(key):
				out[key] = data[key]
	return out

static func save_settings(settings: Dictionary) -> void:
	var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(settings, "", false))
	f.close()
