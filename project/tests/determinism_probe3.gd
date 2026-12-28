extends SceneTree

func _state_line(gs: GameState, action: Dictionary) -> String:
	var enemies := []
	for e in gs.floor_state.enemies:
		enemies.append("%s:%s:%d" % [e.get("type"), str(e.get("pos")), int(e.get("hp", 0))])
	return "act=%s pos=%s hp=%d en=%d turn=%d rng=%d floor=%d kills=%d xp=%d gold=%d items=%d enemies=%s" % [
		str(action), str(gs.player_pos), gs.hp, gs.energy, gs.turn,
		int(gs.rng.snapshot().get("state", 0)), gs.floor_index,
		int(gs.stats.get("kills", 0)), gs.xp, gs.gold, gs.floor_state.items.size(), ",".join(enemies),
	]

func _trace(seed_value: int) -> Array:
	var out: Array = []
	var gs := GameState.new()
	gs.new_game(seed_value)
	var bot := AutoplayBot.new(gs)
	var steps := 0
	while gs.state == "playing" and steps < 800:
		var action: Dictionary = bot.next_action()
		gs.perform(action)
		out.append(_state_line(gs, action))
		steps += 1
	return out

func _init() -> void:
	var a := _trace(101)
	var b := _trace(101)
	var n: int = mini(a.size(), b.size())
	var shown := 0
	for i in n:
		if a[i] != b[i]:
			print("DIFF at step ", i)
			for k in range(maxi(0, i - 2), i + 1):
				print("  A[%d]: %s" % [k, a[k]])
				print("  B[%d]: %s" % [k, b[k]])
			shown += 1
			if shown >= 3:
				break
	print("lenA=%d lenB=%d" % [a.size(), b.size()])
	quit(0)
