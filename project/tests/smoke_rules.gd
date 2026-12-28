extends SceneTree

## Headless smoke test for the rules layer only (no rendering).
## Run: godot --headless --path project --script res://tests/smoke_rules.gd

func _init() -> void:
	var problems: Array = LevelData.validate()
	print("LEVEL_PROBLEMS=%d" % problems.size())
	for problem in problems:
		print("  - ", problem)

	var gs := GameState.new()
	gs.new_game(12345)
	print("FLOOR=%d SCENE=%s ENEMIES=%d HP=%d ENERGY=%d" % [
		gs.floor_index, gs.floor_state.scene_id, gs.floor_state.enemies.size(), gs.hp, gs.energy
	])
	print("PLAYER_START=%s STAIR=%s" % [str(gs.player_pos), str(gs.floor_state.stair_pos)])

	var moved := 0
	for i in 40:
		var ok := gs.perform({"type": "move", "dir": GameConst.DIRS[i % 4]})
		if ok:
			moved += 1
	print("MOVED=%d TURN=%d HP=%d STATE=%s" % [moved, gs.turn, gs.hp, gs.state])
	print("SNAPSHOT_KEYS=%s" % str(gs.snapshot().keys()))

	var saved := gs.to_dict()
	var restored := GameState.new()
	restored.from_dict(saved)
	print("SAVE_ROUNDTRIP=%s" % str(restored.player_pos == gs.player_pos and restored.hp == gs.hp and restored.turn == gs.turn))
	quit(0)
