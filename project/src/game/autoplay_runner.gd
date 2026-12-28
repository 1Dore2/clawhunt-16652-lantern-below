class_name AutoplayRunner
extends Node

## Runs the scripted bot against the real GameScreen, captures one PNG per step
## and writes input.jsonl / state.jsonl / align.csv into the given folder.

var screen: GameScreen
var gs: GameState
var bot: AutoplayBot
var out_dir: String = ""
var frames_dir: String = ""
var max_steps: int = 240
var fps: int = 30
var commit_short: String = ""
var started: bool = false

func start(screen_ref: GameScreen, config: Dictionary) -> void:
	screen = screen_ref
	gs = screen.gs
	bot = AutoplayBot.new(gs)
	out_dir = String(config.get("out", ""))
	max_steps = int(config.get("steps", 240))
	commit_short = String(config.get("commit", ""))
	started = true
	if out_dir == "":
		push_error("AutoplayRunner: no out dir")
		return
	frames_dir = out_dir.path_join("frames")
	DirAccess.make_dir_recursive_absolute(frames_dir)
	_run.call_deferred()

func _run() -> void:
	var input_lines: Array = []
	var state_lines: Array = []
	var align_rows: Array = ["t_ms,frame,input_event,state_snapshot,scene_id,commit"]

	# Frame 0: initial state before any input.
	await _capture(0)
	var snap0: Dictionary = gs.snapshot()
	state_lines.append({"frame": 0, "t_ms": 0, "scene_id": gs.floor_state.scene_id, "snapshot": snap0})
	align_rows.append("0,0,start,state.jsonl#%d,%s,%s" % [state_lines.size(), gs.floor_state.scene_id, commit_short])

	var frame := 0
	input_lines.append({"frame": 0, "t_ms": 0, "action": {"type": "start"}})
	while gs.state == "playing" and frame < max_steps:
		var action: Dictionary = bot.next_action()
		screen.apply_action(action)
		frame += 1
		var t_ms: int = int(round(float(frame) * 1000.0 / float(fps)))
		var plain_action: Dictionary = _plain_action(action)
		input_lines.append({"frame": frame, "t_ms": t_ms, "action": plain_action})
		var snap: Dictionary = gs.snapshot()
		state_lines.append({"frame": frame, "t_ms": t_ms, "scene_id": gs.floor_state.scene_id, "snapshot": snap})
		align_rows.append("%d,%d,%s,state.jsonl#%d,%s,%s" % [
			t_ms, frame, _event_label(action), state_lines.size(), gs.floor_state.scene_id, commit_short,
		])
		await _capture(frame)

	_write_lines(out_dir.path_join("input.jsonl"), input_lines)
	_write_lines(out_dir.path_join("state.jsonl"), state_lines)
	_write_text(out_dir.path_join("align.csv"), "\n".join(align_rows) + "\n")
	_write_text(out_dir.path_join("result.json"), JSON.stringify({
		"seed": gs.seed_value,
		"steps": frame,
		"final_state": gs.state,
		"final_floor": gs.floor_index,
		"turn": gs.turn,
		"hp": gs.hp,
		"gold": gs.gold,
		"level": gs.level,
		"kills": int(gs.stats.get("kills", 0)),
		"commit": commit_short,
		"fps": fps,
	}, "  ") + "\n")
	print("AUTOPLAY_DONE steps=%d state=%s floor=%d hp=%d" % [frame, gs.state, gs.floor_index, gs.hp])
	get_tree().quit(0)

func _capture(frame_index: int) -> void:
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.save_png(frames_dir.path_join("frame_%05d.png" % frame_index))

func _plain_action(action: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for key in action:
		var value: Variant = action[key]
		if value is Vector2i:
			out[key] = [value.x, value.y]
		else:
			out[key] = value
	return out

func _event_label(action: Dictionary) -> String:
	match String(action.get("type", "")):
		"move":
			var dir: Vector2i = action.get("dir", Vector2i.ZERO)
			return "move(%d/%d)" % [dir.x, dir.y]
		"skill":
			return "skill:%s" % String(action.get("id", ""))
		"use_item":
			return "item:%s" % String(action.get("id", ""))
		"interact":
			return "interact"
		_:
			return String(action.get("type", ""))

func _write_lines(file_path: String, lines: Array) -> void:
	var text := ""
	for line in lines:
		text += JSON.stringify(line) + "\n"
	_write_text(file_path, text)

func _write_text(file_path: String, text: String) -> void:
	var f := FileAccess.open(file_path, FileAccess.WRITE)
	if f == null:
		push_error("AutoplayRunner: cannot write " + file_path)
		return
	f.store_string(text)
	f.close()
