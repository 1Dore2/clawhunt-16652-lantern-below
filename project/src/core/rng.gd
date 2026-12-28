class_name GameRng
extends RefCounted

## Small deterministic xorshift32 generator.
## Used instead of RandomNumberGenerator so that a seed always replays the same
## sequence on every platform and Godot build.

var _state: int = 1

func _init(seed_value: int = 20261228) -> void:
	seed_value = seed_value & 0xFFFFFFFF
	if seed_value == 0:
		seed_value = 0x9E3779B9
	_state = seed_value

func next_u32() -> int:
	var x := _state
	x ^= (x << 13) & 0xFFFFFFFF
	x ^= x >> 17
	x ^= (x << 5) & 0xFFFFFFFF
	_state = x & 0xFFFFFFFF
	return _state

func next_float() -> float:
	return float(next_u32() & 0xFFFFFF) / float(0x1000000)

func rand_int(low: int, high: int) -> int:
	## Inclusive on both ends.
	if high <= low:
		return low
	var span := high - low + 1
	return low + (next_u32() % span)

func pick(items: Array) -> Variant:
	if items.is_empty():
		return null
	return items[rand_int(0, items.size() - 1)]

func chance(percent: float) -> bool:
	return next_float() * 100.0 < percent

func shuffle(items: Array) -> void:
	for i in range(items.size() - 1, 0, -1):
		var j := rand_int(0, i)
		var tmp: Variant = items[i]
		items[i] = items[j]
		items[j] = tmp

func snapshot() -> Dictionary:
	return {"state": _state}

func restore(data: Dictionary) -> void:
	_state = int(data.get("state", _state)) & 0xFFFFFFFF
	if _state == 0:
		_state = 0x9E3779B9
