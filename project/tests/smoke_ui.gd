extends SceneTree

## Headless smoke test for GameScreen wiring (no drawing happens in headless).
## Run: godot --headless --path project --script res://tests/smoke_ui.gd

func _init() -> void:
	_run.call_deferred()

func _run() -> void:
	await process_frame
	var screen := GameScreen.new()
	root.add_child(screen)
	await process_frame
	screen.start_new(777)
	print("STARTED floor=%d enemies=%d" % [screen.gs.floor_index, screen.gs.floor_state.enemies.size()])
	var ok_count := 0
	for i in 30:
		if screen.apply_action({"type": "move", "dir": GameConst.DIRS[i % 4]}):
			ok_count += 1
	print("ACTIONS_OK=%d turn=%d hp=%d" % [ok_count, screen.gs.turn, screen.gs.hp])
	screen.apply_action({"type": "wait"})
	screen.apply_action({"type": "skill", "id": "ward"})
	print("AFTER_SKILL energy=%d shield=%d cooldowns=%s" % [screen.gs.energy, screen.gs.shield, str(screen.gs.cooldowns)])
	print("OVERLAY=%s" % screen.overlay)
	screen.queue_free()
	quit(0)
