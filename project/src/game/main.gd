extends Node

## Root scene controller: title screen, game screen, settings plumbing.

const DEFAULT_SEED := 20261228

var audio: AudioSynth
var settings: Dictionary = {}
var screen: Node = null

func _ready() -> void:
	settings = SaveManager.load_settings()
	audio = AudioSynth.new()
	audio.name = "AudioSynth"
	add_child(audio)
	_apply_settings()
	_show_title()

func _apply_settings() -> void:
	audio.set_volume(int(settings.get("volume", 70)))
	audio.sfx_enabled = bool(settings.get("sfx", true))

func _clear_screen() -> void:
	if screen != null:
		screen.queue_free()
		screen = null

func _show_title() -> void:
	_clear_screen()
	var title := TitleScreen.new()
	title.settings = settings
	add_child(title)
	title.start_new_game.connect(_on_start_new)
	title.continue_game.connect(_on_continue)
	title.settings_changed.connect(_on_settings_changed)
	title.quit_game.connect(_on_quit)
	screen = title

func _on_start_new() -> void:
	_start_game(DEFAULT_SEED)

func _on_continue() -> void:
	var game := _make_game_screen()
	if not game.start_continue():
		_show_title()

func _make_game_screen() -> GameScreen:
	_clear_screen()
	var game := GameScreen.new()
	game.audio = audio
	add_child(game)
	game.exit_to_title.connect(_show_title)
	game.restart_requested.connect(_on_restart)
	screen = game
	return game

func _start_game(seed_value: int) -> void:
	var game := _make_game_screen()
	game.start_new(seed_value)

func _on_restart(seed_value: int) -> void:
	_start_game(seed_value)

func _on_settings_changed(new_settings: Dictionary) -> void:
	settings = new_settings.duplicate()
	_apply_settings()
	SaveManager.save_settings(settings)

func _on_quit() -> void:
	get_tree().quit()
