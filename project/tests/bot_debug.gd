extends SceneTree

## Prints why the autoplay bot got stuck on a given seed.
## Run: godot --headless --path project --script res://tests/bot_debug.gd

func _init() -> void:
	for seed_value in [12345, 303]:
		var gs := GameState.new()
		gs.new_game(seed_value)
		var bot := AutoplayBot.new(gs)
		var steps := 0
		var wait_streak := 0
		while gs.state == "playing" and steps < 800:
			var action: Dictionary = bot.next_action()
			if String(action.get("type", "")) == "wait":
				wait_streak += 1
			else:
				wait_streak = 0
			gs.perform(action)
			steps += 1
			if wait_streak > 8:
				print("STUCK seed=%d step=%d floor=%d player=%s turn=%d" % [seed_value, steps, gs.floor_index, str(gs.player_pos), gs.turn])
				for enemy in gs.floor_state.enemies:
					print("  enemy ", enemy.get("type"), " at ", enemy.get("pos"), " hp=", enemy.get("hp"))
				print("  stair=", gs.floor_state.stair_pos, " npc=", gs.floor_state.npc)
				break
		print("END seed=%d steps=%d state=%s floor=%d" % [seed_value, steps, gs.state, gs.floor_index])
	quit(0)
