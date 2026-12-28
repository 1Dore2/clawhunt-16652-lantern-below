class_name TitleScreen
extends Control

## Main menu: new game, continue, settings, quit.

signal start_new_game
signal continue_game
signal settings_changed(settings: Dictionary)
signal quit_game

var settings: Dictionary = {}
var options: Array = []
var index: int = 0
var submenu: String = ""
var settings_row: int = 0
var save_header: Dictionary = {}

const SETTINGS_ROWS := ["音量", "音效", "提示", "返回"]

func _ready() -> void:
	size = Vector2(1280, 720)
	save_header = SaveManager.read_save_header()
	rebuild()

func rebuild() -> void:
	options = [{"id": "new", "label": "开始新游戏"}]
	if not save_header.is_empty():
		options.append({"id": "continue", "label": "继续上次进度"})
	options.append({"id": "settings", "label": "设置"})
	options.append({"id": "quit", "label": "退出"})
	index = clampi(index, 0, options.size() - 1)
	queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	var key := key_event.keycode
	if key == KEY_NONE:
		key = key_event.physical_keycode
	if submenu == "":
		_handle_main_key(key)
	else:
		_handle_settings_key(key)
	get_viewport().set_input_as_handled()

func _handle_main_key(key: int) -> void:
	match key:
		KEY_W, KEY_UP:
			index = (index - 1 + options.size()) % options.size()
			queue_redraw()
		KEY_S, KEY_DOWN:
			index = (index + 1) % options.size()
			queue_redraw()
		KEY_ENTER, KEY_SPACE, KEY_E:
			_confirm_main()

func _confirm_main() -> void:
	var option_id := String(options[index].get("id", "new"))
	match option_id:
		"new":
			start_new_game.emit()
		"continue":
			continue_game.emit()
		"settings":
			submenu = "settings"
			settings_row = 0
			queue_redraw()
		"quit":
			quit_game.emit()

func _handle_settings_key(key: int) -> void:
	match key:
		KEY_W, KEY_UP:
			settings_row = (settings_row - 1 + SETTINGS_ROWS.size()) % SETTINGS_ROWS.size()
			queue_redraw()
		KEY_S, KEY_DOWN:
			settings_row = (settings_row + 1) % SETTINGS_ROWS.size()
			queue_redraw()
		KEY_A, KEY_LEFT:
			_adjust_setting(-1)
		KEY_D, KEY_RIGHT:
			_adjust_setting(1)
		KEY_ENTER, KEY_SPACE:
			if settings_row == 1:
				settings["sfx"] = not bool(settings.get("sfx", true))
				_emit_settings()
			elif settings_row == 2:
				settings["hints"] = not bool(settings.get("hints", true))
				_emit_settings()
			elif settings_row == 3:
				submenu = ""
				queue_redraw()
		KEY_ESCAPE:
			submenu = ""
			queue_redraw()

func _adjust_setting(direction: int) -> void:
	if settings_row == 0:
		var vol: int = int(settings.get("volume", 70)) + direction * 10
		settings["volume"] = clampi(vol, 0, 100)
		_emit_settings()
	elif settings_row == 1:
		settings["sfx"] = not bool(settings.get("sfx", true))
		_emit_settings()
	elif settings_row == 2:
		settings["hints"] = not bool(settings.get("hints", true))
		_emit_settings()

func _emit_settings() -> void:
	settings_changed.emit(settings.duplicate())
	queue_redraw()

func _draw() -> void:
	var font := UiFonts.sans()
	var mono := UiFonts.mono()
	draw_rect(Rect2(0, 0, 1280, 720), Color("#0b0f14"))
	draw_rect(Rect2(0, 0, 1280, 720), Color(1, 1, 1, 0.02))
	draw_string(font, Vector2(120, 210), GameConst.GAME_TITLE_ZH, HORIZONTAL_ALIGNMENT_LEFT, -1, 72, Color("#ffd166"))
	draw_string(mono, Vector2(124, 252), GameConst.GAME_TITLE, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#93a1a1"))
	draw_string(font, Vector2(124, 300), "六层，一盏灯，一个还在等你的东西。", HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color("#c7d0d0"))
	if submenu == "":
		var y := 400.0
		for i in options.size():
			var selected: bool = i == index
			var col := Color("#ffd166") if selected else Color("#93a1a1")
			draw_string(font, Vector2(140, y), ("▶ " if selected else "   ") + String(options[i].get("label", "")), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, col)
			y += 44.0
		if not save_header.is_empty():
			var info := "存档：第 %d 层 · 等级 %d · 回合 %d" % [int(save_header.get("floor_index", 1)), int(save_header.get("level", 1)), int(save_header.get("turn", 0))]
			draw_string(font, Vector2(140, 610), info, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#93a1a1"))
		draw_string(font, Vector2(140, 680), "W/S 选择 · Enter 确认", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#5c6a6a"))
	else:
		draw_string(font, Vector2(140, 390), "设置", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#f0f4f2"))
		var y := 440.0
		var values := [
			"音量  %d%%" % int(settings.get("volume", 70)),
			"音效  %s" % ("开" if bool(settings.get("sfx", true)) else "关"),
			"提示  %s" % ("开" if bool(settings.get("hints", true)) else "关"),
			"返回",
		]
		for i in SETTINGS_ROWS.size():
			var selected: bool = i == settings_row
			var col := Color("#ffd166") if selected else Color("#93a1a1")
			draw_string(font, Vector2(160, y), ("▶ " if selected else "   ") + String(SETTINGS_ROWS[i]) + "    " + String(values[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 19, col)
			y += 40.0
		draw_string(font, Vector2(140, 680), "W/S 选择 · A/D 调整 · Enter 切换 · Esc 返回", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#5c6a6a"))
