extends SceneTree

## Plays the same seed several times in one process to find nondeterminism.

func _play(seed_value: int) -> String:
	var gs := GameState.new()
	gs.new_game(seed_value)
	var bot := AutoplayBot.new(gs)
	var steps := 0
	while gs.state == "playing" and steps < 800:
		gs.perform(bot.next_action())
		steps += 1
	return "steps=%d state=%s floor=%d turn=%d hp=%d kills=%d gold=%d" % [
		steps, gs.state, gs.floor_index, gs.turn, gs.hp, int(gs.stats.get("kills", 0)), gs.gold,
	]

func _init() -> void:
	print("A ", _play(101))
	print("A ", _play(101))
	print("B ", _play(202))
	print("A ", _play(101))
	quit(0)
