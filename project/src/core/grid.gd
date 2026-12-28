class_name GameGrid
extends RefCounted

## Grid helpers shared by AI, combat and the renderer.

static func in_bounds(pos: Vector2i, width: int, height: int) -> bool:
	return pos.x >= 0 and pos.y >= 0 and pos.x < width and pos.y < height

static func manhattan(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)

static func chebyshev(a: Vector2i, b: Vector2i) -> int:
	return maxi(absi(a.x - b.x), absi(a.y - b.y))

static func neighbours(pos: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for d in GameConst.DIRS:
		out.append(pos + d)
	return out

static func neighbours_in_bounds(pos: Vector2i, width: int, height: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for d in GameConst.DIRS:
		var next := pos + d
		if in_bounds(next, width, height):
			out.append(next)
	return out

static func diag_neighbours(pos: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for dx in [-1, 0, 1]:
		for dy in [-1, 0, 1]:
			if dx == 0 and dy == 0:
				continue
			out.append(pos + Vector2i(dx, dy))
	return out

## Breadth-first search that returns the first step from `start` toward `goal`.
## `walkable` is a Callable(Vector2i) -> bool.
## Returns Vector2i.ZERO when no path exists (or when start == goal).
static func next_step(walkable: Callable, start: Vector2i, goal: Vector2i, width: int, height: int) -> Vector2i:
	if start == goal:
		return Vector2i.ZERO
	var queue: Array[Vector2i] = [start]
	var came_from: Dictionary = {start: start}
	var head := 0
	var found := false
	while head < queue.size():
		var current: Vector2i = queue[head]
		head += 1
		if current == goal:
			found = true
			break
		for next in neighbours(current):
			if not in_bounds(next, width, height):
				continue
			if came_from.has(next):
				continue
			if next != goal and not walkable.call(next):
				continue
			came_from[next] = current
			queue.append(next)
	if not found:
		return Vector2i.ZERO
	# Walk back from goal to the first step after start.
	var cursor := goal
	while came_from[cursor] != start:
		cursor = came_from[cursor]
	return cursor - start

## Distance map from `origin` using 4-neighbour flood fill (walkable only).
static func flood_distances(walkable: Callable, origin: Vector2i, width: int, height: int, max_steps: int = 99) -> Dictionary:
	var dist: Dictionary = {origin: 0}
	var queue: Array[Vector2i] = [origin]
	var head := 0
	while head < queue.size():
		var current: Vector2i = queue[head]
		head += 1
		var d: int = dist[current]
		if d >= max_steps:
			continue
		for next in neighbours(current):
			if not in_bounds(next, width, height):
				continue
			if dist.has(next):
				continue
			if not walkable.call(next):
				continue
			dist[next] = d + 1
			queue.append(next)
	return dist

static func positions_in_radius(center: Vector2i, radius: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for dx in range(-radius, radius + 1):
		for dy in range(-radius, radius + 1):
			if absi(dx) + absi(dy) <= radius and (dx != 0 or dy != 0):
				out.append(center + Vector2i(dx, dy))
	return out

static func direction_between(from: Vector2i, to: Vector2i) -> Vector2i:
	var diff := to - from
	if absi(diff.x) >= absi(diff.y):
		return Vector2i(signi(diff.x), 0)
	return Vector2i(0, signi(diff.y))

static func clamp_to_grid(pos: Vector2i, width: int, height: int) -> Vector2i:
	return Vector2i(clampi(pos.x, 0, width - 1), clampi(pos.y, 0, height - 1))
