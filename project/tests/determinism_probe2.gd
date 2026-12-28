extends SceneTree

## After new_game, dump deterministic-looking values to find which part varies.

func _init() -> void:
	for attempt in 4:
		var gs := GameState.new()
		gs.new_game(101)
		var items := []
		for it in gs.floor_state.items:
			items.append("%s@%s" % [it.get("id"), str(it.get("pos"))])
		var enemies := []
		for e in gs.floor_state.enemies:
			enemies.append("%s@%s" % [e.get("type"), str(e.get("pos"))])
		print("try%d rng=%d items=%s" % [attempt, int(gs.rng.snapshot().get("state", 0)), str(items)])
		print("     enemies=%s" % str(enemies))
	quit(0)
