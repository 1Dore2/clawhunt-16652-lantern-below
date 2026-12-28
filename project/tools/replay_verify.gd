extends SceneTree

## Replays a recorded trajectory against the current rules layer and compares
## every frame's snapshot with state.jsonl.
##
## Usage:
##   godot --headless --path project --script res://tools/replay_verify.gd -- <trajectory dir>
##
## Exit code 0 when every frame matches.

func _init() -> void:
	var args: Array = OS.get_cmdline_user_args()
	if args.is_empty():
		print("usage: godot --headless --path project --script res://tools/replay_verify.gd -- <trajectory dir>")
		quit(2)
		return
	var dir: String = String(args[0])
	var result: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join("result.json")))
	if typeof(result) != TYPE_DICTIONARY:
		print("ERROR: cannot read result.json in ", dir)
		quit(1)
		return
	var stored: Array = []
	for line in FileAccess.get_file_as_string(dir.path_join("state.jsonl")).split("\n"):
		if line.strip_edges() != "":
			stored.append(JSON.parse_string(line))
	var inputs: Array = []
	for line in FileAccess.get_file_as_string(dir.path_join("input.jsonl")).split("\n"):
		if line.strip_edges() != "":
			inputs.append(JSON.parse_string(line))
	if stored.size() != inputs.size():
		print("ERROR: state rows (%d) != input rows (%d)" % [stored.size(), inputs.size()])
		quit(1)
		return

	var gs := GameState.new()
	gs.new_game(int(result.get("seed", 0)))
	var mismatches := 0
	if _canon(gs.snapshot()) != _canon(stored[0].get("snapshot", {})):
		mismatches += 1
		print("MISMATCH frame 0")
	# input.jsonl frame 0 is the "start" marker; state.jsonl row i is the
	# snapshot right after input row i, so replay continues from frame 1.
	for i in range(1, inputs.size()):
		var row: Dictionary = inputs[i]
		gs.perform(_action_from(row.get("action", {})))
		var want: Dictionary = stored[i].get("snapshot", {})
		var got := _canon(gs.snapshot())
		var exp := _canon(want)
		if got != exp:
			mismatches += 1
			if mismatches <= 5:
				print("MISMATCH frame %d" % i)
			if mismatches == 1:
				print("  got: ", got)
				print("  exp: ", exp)
	print("REPLAY %s: %d frames, %d mismatch" % ["OK" if mismatches == 0 else "FAILED", stored.size(), mismatches])
	quit(0 if mismatches == 0 else 1)

func _action_from(raw: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for key in raw:
		var value: Variant = raw[key]
		if key == "dir" and value is Array and value.size() >= 2:
			out["dir"] = Vector2i(int(value[0]), int(value[1]))
		else:
			out[key] = value
	return out

func _canon(s: Dictionary) -> String:
	if s.is_empty():
		return "<empty>"
	var p: Dictionary = s.get("player", {})
	var pos: Array = p.get("pos", [0, 0])
	var enemies: Array = s.get("enemies", [])
	var parts: Array = []
	for e in enemies:
		var ep: Array = e.get("pos", [0, 0])
		parts.append("%d:%s:%d:%d:%d:%d" % [
			int(e.get("uid", 0)), String(e.get("type", "")),
			int(ep[0]), int(ep[1]), int(e.get("hp", 0)), int(e.get("stun", 0)),
		])
	var head := "%s|%s|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d" % [
		String(s.get("scene_id", "")), String(s.get("state", "")),
		int(s.get("turn", 0)), int(s.get("floor", 0)),
		int(pos[0]), int(pos[1]),
		int(p.get("hp", 0)), int(p.get("energy", 0)), int(p.get("shield", 0)),
		int(p.get("level", 0)), int(p.get("gold", 0)), int(p.get("xp", 0)),
		int(s.get("enemies_alive", 0)),
	]
	return head + "|" + ",".join(parts)
