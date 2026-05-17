extends Node2D
## IsometricOffice — draws the office floor grid and manages Desk + Trader nodes.
##
## Coordinate system:
##   iso_x = (col - row) * TILE_W * 0.5
##   iso_y = (col + row) * TILE_H * 0.5
## Draw order: row-major (row 0 = back wall) so painter's algorithm is correct.

const TRADER_SCENE := preload("res://scenes/Trader.tscn")
const DESK_SCENE   := preload("res://scenes/Desk.tscn")

# Grid dimensions
const COLS:   int   = 7
const ROWS:   int   = 5
const TILE_W: float = 80.0   # screen pixels per tile (x span)
const TILE_H: float = 40.0   # screen pixels per tile (y span)

# Desk slot definitions: each entry is { col, row, trader_index }
const DESK_SLOTS: Array = [
	{ "col": 1, "row": 1, "trader_index": 0 },
	{ "col": 3, "row": 2, "trader_index": 1 },
	{ "col": 5, "row": 1, "trader_index": 2 }
]

# Live references
var _desk_nodes:   Array[Node2D] = []
var _trader_nodes: Array[Node2D] = []

# Floating PnL labels live in this node so they move with the world
var _float_container: Node2D

func _ready() -> void:
	_float_container = Node2D.new()
	add_child(_float_container)
	_spawn_desks_and_traders()

# ---------------------------------------------------------------------------
# Floor drawing (isometric tiles)
# ---------------------------------------------------------------------------
func _draw() -> void:
	# Back wall
	_draw_back_wall()
	# Floor tiles (painter's order: row ascending)
	for row in range(ROWS):
		for col in range(COLS):
			_draw_tile(col, row)

func _draw_back_wall() -> void:
	# Vertical back wall along col=0 edge
	var wall_col := Color("#141c28")
	for row in range(ROWS):
		var top    := _grid_to_screen(0, row)
		var left   := _grid_to_screen(0, row + 1)
		var bl     := left + Vector2(0, 30)
		var tr     := top  + Vector2(0, 30)
		var pts := PackedVector2Array([top, left, bl, tr])
		draw_polygon(pts, PackedColorArray([wall_col, wall_col, wall_col, wall_col]))

func _draw_tile(col: int, row: int) -> void:
	var center := _grid_to_screen(col, row)
	var hw := TILE_W * 0.5
	var hh := TILE_H * 0.5

	# Alternate two floor shades for a subtle checkerboard
	var base_col: Color
	if (col + row) % 2 == 0:
		base_col = Color("#1a2236")
	else:
		base_col = Color("#1c2540")

	# Edge highlight for border tiles
	var is_edge := (col == 0 or row == 0 or col == COLS - 1 or row == ROWS - 1)
	if is_edge:
		base_col = base_col.darkened(0.15)

	var pts := PackedVector2Array([
		center + Vector2(    0, -hh),  # N
		center + Vector2(  +hw,   0),  # E
		center + Vector2(    0, +hh),  # S
		center + Vector2(  -hw,   0)   # W
	])
	draw_polygon(pts, PackedColorArray([base_col, base_col, base_col, base_col]))

	# Grid lines
	var line_col := Color("#0d1117", 0.55)
	draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), line_col, 0.8)

# ---------------------------------------------------------------------------
# Spawn desks and traders
# ---------------------------------------------------------------------------
func _spawn_desks_and_traders() -> void:
	for slot in DESK_SLOTS:
		var col: int = slot["col"]
		var row: int = slot["row"]
		var ti:  int = slot["trader_index"]

		# Desk
		var desk: Node2D = DESK_SCENE.instantiate()
		desk.position = _grid_to_screen(col, row)
		desk.z_index  = col + row
		add_child(desk)
		_desk_nodes.append(desk)

		# Trader (positioned slightly above/behind the desk center)
		var trader: Node2D = TRADER_SCENE.instantiate()
		trader.position = _grid_to_screen(col, row) + Vector2(-6, -22)
		trader.z_index  = col + row + 1
		add_child(trader)
		_trader_nodes.append(trader)

		if ti < GameData.TRADER_TEMPLATES.size():
			trader.set_trader_data(GameData.TRADER_TEMPLATES[ti])

# ---------------------------------------------------------------------------
# Called by Main after SimulationManager emits day_simulated
# ---------------------------------------------------------------------------
func animate_traders(trader_results: Array) -> void:
	for res in trader_results:
		var idx: int = res["trader_index"]
		if idx < _trader_nodes.size():
			_trader_nodes[idx].set_state_from_string(res["new_state"])
			_spawn_floating_pnl(idx, res["pnl"])

func get_trader_screen_pos(trader_index: int) -> Vector2:
	if trader_index < _trader_nodes.size():
		return _trader_nodes[trader_index].global_position
	return Vector2.ZERO

# ---------------------------------------------------------------------------
# Floating PnL label
# ---------------------------------------------------------------------------
func _spawn_floating_pnl(trader_index: int, pnl: float) -> void:
	if trader_index >= _trader_nodes.size():
		return

	var local_pos: Vector2 = _trader_nodes[trader_index].position + Vector2(0, -30)

	var lbl := Label.new()
	lbl.text = ("+%s" if pnl >= 0 else "%s") % GameData.format_money(pnl)
	lbl.add_theme_font_size_override("font_size", 13)
	var col := GameData.C_GREEN if pnl >= 0 else GameData.C_RED
	lbl.add_theme_color_override("font_color", col)
	lbl.position = local_pos

	_float_container.add_child(lbl)

	# Animate: drift up and fade out
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(lbl, "position", local_pos + Vector2(0, -55), 1.6)
	tween.tween_property(lbl, "modulate:a", 0.0, 1.6)
	tween.chain().tween_callback(lbl.queue_free)

# ---------------------------------------------------------------------------
# Coordinate helpers
# ---------------------------------------------------------------------------
func _grid_to_screen(col: int, row: int) -> Vector2:
	return Vector2(
		(col - row) * TILE_W * 0.5,
		(col + row) * TILE_H * 0.5
	)
