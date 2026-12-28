class_name WorldView
extends Node2D

## Draws the floor grid, entities and transient effects with CanvasItem.draw_*.
## No texture assets are used: everything is procedural.

const TS := GameConst.TILE_SIZE

const THEME_PALETTE := {
	"tide": {"wall": "#16323a", "floor_a": "#0b171a", "floor_b": "#0e1c20", "accent": "#6ad0a8", "grid": "#1b2c30"},
	"rust": {"wall": "#3a2a1c", "floor_a": "#1a120c", "floor_b": "#20160f", "accent": "#b38b5d", "grid": "#33261a"},
	"mirror": {"wall": "#2a2340", "floor_a": "#141020", "floor_b": "#181327", "accent": "#c7a6ff", "grid": "#2b2444"},
	"ember": {"wall": "#3a1c14", "floor_a": "#1a0d0a", "floor_b": "#22120d", "accent": "#ff9c6e", "grid": "#3a221a"},
	"well": {"wall": "#16283a", "floor_a": "#0a121c", "floor_b": "#0d1723", "accent": "#8fd3ff", "grid": "#1d3348"},
	"wick": {"wall": "#3a3013", "floor_a": "#1a1508", "floor_b": "#221b0b", "accent": "#ffd166", "grid": "#453a1a"},
}

var gs: GameState
var floaters: Array = []
var flashes: Array = []
var shake_time: float = 0.0
var time_accum: float = 0.0

func bind(state: GameState) -> void:
	gs = state
	floaters.clear()
	flashes.clear()
	queue_redraw()

func add_floater(text: String, world_pos: Vector2, color: Color, size: int = 15) -> void:
	floaters.append({"text": text, "pos": world_pos, "life": 0.7, "color": color, "size": size})

func add_flash(world_pos: Vector2, color: Color, radius: float = 22.0) -> void:
	flashes.append({"pos": world_pos, "life": 0.28, "color": color, "radius": radius})

func add_shake(seconds: float) -> void:
	shake_time = maxf(shake_time, seconds)

func cell_to_world(cell: Vector2i) -> Vector2:
	return Vector2(cell.x * TS + TS * 0.5, cell.y * TS + TS * 0.5)

func _process(delta: float) -> void:
	time_accum += delta
	var dirty := false
	if not floaters.is_empty():
		dirty = true
		for f in floaters:
			f["life"] = float(f["life"]) - delta
			f["pos"] = f["pos"] + Vector2(0.0, -22.0 * delta)
		floaters = floaters.filter(func(item): return float(item["life"]) > 0.0)
	if not flashes.is_empty():
		dirty = true
		for fl in flashes:
			fl["life"] = float(fl["life"]) - delta
		flashes = flashes.filter(func(item): return float(item["life"]) > 0.0)
	if shake_time > 0.0:
		shake_time = maxf(0.0, shake_time - delta)
		dirty = true
	if dirty or gs != null:
		queue_redraw()

func _draw() -> void:
	if gs == null or gs.floor_state == null:
		return
	var fs: FloorState = gs.floor_state
	var palette: Dictionary = THEME_PALETTE.get(LevelData.theme(fs.index), THEME_PALETTE["tide"])
	var origin := Vector2.ZERO
	if shake_time > 0.0:
		origin = Vector2(sin(time_accum * 60.0) * 2.0, cos(time_accum * 53.0) * 2.0)
	_draw_tiles(fs, palette, origin)
	_draw_items(fs, origin)
	_draw_npc(fs, origin)
	_draw_enemies(fs, origin)
	_draw_player(origin)
	_draw_flashes(origin)
	_draw_floaters(origin)
	_draw_minimap(fs, origin)

func _draw_tiles(fs: FloorState, palette: Dictionary, origin: Vector2) -> void:
	var font := ThemeDB.fallback_font
	for y in fs.height:
		for x in fs.width:
			var pos := Vector2i(x, y)
			var tile: int = fs.tile_at(pos)
			var rect := Rect2(origin + Vector2(x * TS, y * TS), Vector2(TS, TS))
			match tile:
				GameConst.TILE_WALL:
					draw_rect(rect, Color(String(palette["wall"])))
					draw_rect(Rect2(rect.position, Vector2(TS, 2)), Color(1, 1, 1, 0.05))
				GameConst.TILE_FLOOR:
					var base := String(palette["floor_a"]) if (x + y) % 2 == 0 else String(palette["floor_b"])
					draw_rect(rect, Color(base))
				GameConst.TILE_STAIR:
					draw_rect(rect, Color(String(palette["floor_b"])))
					draw_rect(rect.grow(-4), Color(String(palette["accent"]), 0.25))
					draw_string(font, rect.position + Vector2(9, 23), ">", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(String(palette["accent"])))
				GameConst.TILE_SPIKE:
					draw_rect(rect, Color(String(palette["floor_a"])))
					draw_colored_polygon(PackedVector2Array([
						rect.position + Vector2(6, 26), rect.position + Vector2(11, 12), rect.position + Vector2(16, 26),
					]), Color(0.9, 0.4, 0.35, 0.8))
					draw_colored_polygon(PackedVector2Array([
						rect.position + Vector2(17, 26), rect.position + Vector2(22, 14), rect.position + Vector2(27, 26),
					]), Color(0.9, 0.4, 0.35, 0.6))
				GameConst.TILE_WATER:
					draw_rect(rect, Color("#123246"))
					draw_rect(Rect2(rect.position + Vector2(4, 14), Vector2(TS - 8, 2)), Color(0.4, 0.8, 1.0, 0.25 + 0.1 * sin(time_accum * 3.0 + x)))
				GameConst.TILE_LANTERN:
					draw_rect(rect, Color(String(palette["floor_b"])))
					draw_circle(rect.position + Vector2(16, 16), 9.0, Color("#ffd166", 0.35))
					draw_circle(rect.position + Vector2(16, 16), 4.0, Color("#ffd166", 0.95))
				_:
					draw_rect(rect, Color(String(palette["floor_a"])))
			draw_rect(rect, Color(String(palette["grid"]), 0.35), false, 1.0)
			if fs.revealed and tile == GameConst.TILE_STAIR:
				draw_rect(rect.grow(-1), Color("#ffe08a"), false, 2.0)

func _draw_items(fs: FloorState, origin: Vector2) -> void:
	for it in fs.items:
		var pos: Vector2i = it.get("pos", Vector2i.ZERO)
		var center := origin + cell_to_world(pos)
		var col := Color(ItemDefs.color(String(it.get("id", ""))))
		var pts := PackedVector2Array([
			center + Vector2(0, -8), center + Vector2(7, 0), center + Vector2(0, 8), center + Vector2(-7, 0),
		])
		draw_colored_polygon(pts, col)
		draw_string(ThemeDB.fallback_font, center + Vector2(-4, 4), ItemDefs.glyph(String(it.get("id", ""))), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0, 0, 0, 0.8))

func _draw_npc(fs: FloorState, origin: Vector2) -> void:
	if fs.npc.is_empty():
		return
	var npc_pos: Vector2i = fs.npc.get("pos", Vector2i.ZERO)
	var center := origin + cell_to_world(npc_pos)
	var col := Color(String(DialogueData.npc(String(fs.npc.get("id", ""))).get("color", "#ffffff")))
	draw_rect(Rect2(center - Vector2(11, 11), Vector2(22, 22)), Color(col, 0.9))
	draw_rect(Rect2(center - Vector2(11, 11), Vector2(22, 22)), Color(0, 0, 0, 0.8), false, 2.0)
	draw_string(ThemeDB.fallback_font, center + Vector2(-5, 5), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0, 0, 0, 0.9))

func _draw_enemies(fs: FloorState, origin: Vector2) -> void:
	var font := ThemeDB.fallback_font
	for enemy in fs.enemies:
		var pos: Vector2i = enemy.get("pos", Vector2i.ZERO)
		var center := origin + cell_to_world(pos)
		var type_id := String(enemy.get("type", ""))
		var col := Color(EnemyTypes.color(type_id))
		draw_circle(center, 12.0, Color(col, 0.92))
		if int(enemy.get("stun", 0)) > 0:
			draw_arc(center, 14.0, 0.0, TAU, 20, Color("#ffe08a"), 2.0)
		var hp: int = int(enemy.get("hp", 0))
		var max_hp: int = maxi(1, int(enemy.get("max_hp", 1)))
		var bar_w := 24.0
		var bar_x: float = center.x - bar_w * 0.5
		var bar_y: float = center.y - 19.0
		draw_rect(Rect2(bar_x, bar_y, bar_w, 3.0), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(bar_x, bar_y, bar_w * clampf(float(hp) / float(max_hp), 0.0, 1.0), 3.0), Color("#ff6b6b"))
		draw_string(font, center + Vector2(-5, 5), EnemyTypes.glyph(type_id), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.05, 0.05, 0.05, 0.9))

func _draw_player(origin: Vector2) -> void:
	var center := origin + cell_to_world(gs.player_pos)
	draw_circle(center, 13.0, Color("#f2c14e"))
	draw_circle(center, 7.5, Color("#fff3c4"))
	var dir: Vector2 = Vector2(gs.facing)
	if dir != Vector2.ZERO:
		draw_line(center, center + dir.normalized() * 17.0, Color("#fff3c4"), 3.0)
	if gs.shield > 0:
		draw_arc(center, 17.0, 0.0, TAU, 24, Color("#7fe8a0"), 2.0)

func _draw_flashes(origin: Vector2) -> void:
	for fl in flashes:
		var pos: Vector2 = fl.get("pos", Vector2.ZERO) + origin
		var life: float = float(fl.get("life", 0.0)) / 0.28
		var col: Color = fl.get("color", Color.WHITE)
		draw_circle(pos, float(fl.get("radius", 22.0)) * (0.6 + 0.4 * life), Color(col, 0.35 * life))

func _draw_floaters(origin: Vector2) -> void:
	var font := ThemeDB.fallback_font
	for f in floaters:
		var pos: Vector2 = f.get("pos", Vector2.ZERO) + origin
		var life: float = clampf(float(f.get("life", 0.0)) / 0.7, 0.0, 1.0)
		var col: Color = f.get("color", Color.WHITE)
		draw_string(font, pos, String(f.get("text", "")), HORIZONTAL_ALIGNMENT_CENTER, -1, int(f.get("size", 15)), Color(col, life))

func _draw_minimap(fs: FloorState, origin: Vector2) -> void:
	## Tiny 4 px-per-tile overview in the top-right corner of the map area.
	var cell := 4.0
	var map_w: float = float(fs.width) * cell
	var map_h: float = float(fs.height) * cell
	var base := origin + Vector2(float(fs.width) * TS - map_w - 6.0, 6.0)
	draw_rect(Rect2(base - Vector2(3, 3), Vector2(map_w + 6, map_h + 6)), Color(0, 0, 0, 0.55))
	for y in fs.height:
		for x in fs.width:
			var pos := Vector2i(x, y)
			var tile: int = fs.tile_at(pos)
			if tile == GameConst.TILE_WALL:
				continue
			var col := Color(0.45, 0.55, 0.55, 0.55)
			if tile == GameConst.TILE_STAIR:
				col = Color("#7fe8d0")
			elif tile == GameConst.TILE_LANTERN:
				col = Color("#ffd166")
			elif tile == GameConst.TILE_SPIKE:
				col = Color(0.9, 0.4, 0.35, 0.7)
			elif tile == GameConst.TILE_WATER:
				col = Color(0.2, 0.5, 0.7, 0.7)
			draw_rect(Rect2(base + Vector2(x * cell, y * cell), Vector2(cell, cell)), col)
	for enemy in fs.enemies:
		var epos: Vector2i = enemy.get("pos", Vector2i.ZERO)
		draw_rect(Rect2(base + Vector2(epos.x * cell, epos.y * cell), Vector2(cell, cell)), Color("#ff6b6b"))
	if not fs.npc.is_empty():
		var npos: Vector2i = fs.npc.get("pos", Vector2i.ZERO)
		draw_rect(Rect2(base + Vector2(npos.x * cell, npos.y * cell), Vector2(cell, cell)), Color("#ffd166"))
	for it in fs.items:
		var ipos: Vector2i = it.get("pos", Vector2i.ZERO)
		draw_rect(Rect2(base + Vector2(ipos.x * cell, ipos.y * cell), Vector2(cell, cell)), Color("#7fe8a0"))
	draw_rect(Rect2(base + Vector2(gs.player_pos.x * cell, gs.player_pos.y * cell), Vector2(cell, cell)), Color("#fff3c4"))
