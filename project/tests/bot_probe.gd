extends SceneTree

## Runs the autoplay bot on several seeds and prints the outcome
## (used to tune the bot before recording trajectories).

func _init() -> void:
	for seed_value in [101, 202, 303, 404, 12345]:
		var gs := GameState.new()
		gs.new_game(seed_value)
		var bot := AutoplayBot.new(gs)
		var steps := 0
		while gs.state == "playing" and steps < 800:
			var action: Dictionary = bot.next_action()
			gs.perform(action)
			steps += 1
		print("SEED=%d steps=%d state=%s floor=%d turn=%d hp=%d kills=%d level=%d gold=%d xp=%d" % [
			seed_value, steps, gs.state, gs.floor_index, gs.turn, gs.hp,
			int(gs.stats.get("kills", 0)), gs.level, gs.gold, gs.xp,
		])
	quit(0)
