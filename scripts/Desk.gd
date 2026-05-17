extends Node2D
## Desk — isometric pixel-art desk drawn procedurally.
##
## SPRITESHEET INTEGRATION POINT:
##   Replace _draw() with a Sprite2D using:
##     res://assets/sprites/desk_iso.png

# Desk surface half-dimensions
const DW: float = 38.0   # half-width  (iso X span)
const DH: float = 19.0   # half-height (iso Y span, = DW/2 for standard iso)
const DD: float = 14.0   # depth (vertical face height in screen pixels)

# Slot for a label showing the trader name above the desk
var trader_name: String = "":
	set(v):
		trader_name = v
		queue_redraw()

func _draw() -> void:
	# ── Top surface (rhombus) ─────────────────────────────────────────────
	var top_col  := Color("#2d4f7c")
	var top_pts  := PackedVector2Array([
		Vector2(   0, -DH),   # north
		Vector2( +DW,   0),   # east
		Vector2(   0, +DH),   # south
		Vector2( -DW,   0)    # west
	])
	draw_polygon(top_pts, PackedColorArray([top_col, top_col, top_col, top_col]))
	# Subtle highlight strip on top surface
	var hi_pts := PackedVector2Array([
		Vector2(-DW * 0.5, -DH * 0.5),
		Vector2(       0,        -DH),
		Vector2(+DW * 0.4, -DH * 0.4)
	])
	draw_polyline(hi_pts, Color(1, 1, 1, 0.08), 1.5)

	# ── Left face (darker) ────────────────────────────────────────────────
	var lf_col := Color("#1e3552")
	var lf_pts := PackedVector2Array([
		Vector2(-DW,    0),
		Vector2(  0,  +DH),
		Vector2(  0,  +DH + DD),
		Vector2(-DW,   +DD)
	])
	draw_polygon(lf_pts, PackedColorArray([lf_col, lf_col, lf_col, lf_col]))

	# ── Right face (darkest) ──────────────────────────────────────────────
	var rf_col := Color("#152740")
	var rf_pts := PackedVector2Array([
		Vector2(  0,  +DH),
		Vector2(+DW,    0),
		Vector2(+DW,   +DD),
		Vector2(  0,  +DH + DD)
	])
	draw_polygon(rf_pts, PackedColorArray([rf_col, rf_col, rf_col, rf_col]))

	# ── Outline ───────────────────────────────────────────────────────────
	var outline_col := Color("#0d1117", 0.8)
	draw_polyline(PackedVector2Array([top_pts[0], top_pts[1], top_pts[2], top_pts[3], top_pts[0]]),
		outline_col, 1.0)
	draw_line(Vector2(-DW,     0), Vector2(-DW,    +DD), outline_col, 1.0)
	draw_line(Vector2(  0,  +DH), Vector2(  0,  +DH + DD), outline_col, 1.0)
	draw_line(Vector2(+DW,     0), Vector2(+DW,    +DD), outline_col, 1.0)
	draw_line(Vector2(-DW,   +DD), Vector2(  0, +DH + DD), outline_col, 1.0)
	draw_line(Vector2(  0, +DH + DD), Vector2(+DW, +DD), outline_col, 1.0)

	# ── Monitor ───────────────────────────────────────────────────────────
	# Screen body
	var mon_x: float = 6.0
	var mon_y: float = -DH - 14.0
	draw_rect(Rect2(mon_x - 10, mon_y,     20, 13), Color("#0d1117"))
	draw_rect(Rect2(mon_x - 10, mon_y,     20, 13), Color("#1e3a5f"), false, 1.0)
	# Screen glow (teal terminal look)
	draw_rect(Rect2(mon_x - 8,  mon_y + 1, 16, 10), Color("#0a2a40"))
	# Blinking cursor line
	draw_rect(Rect2(mon_x - 6,  mon_y + 4,  8,  1), Color(GameData.C_CYAN, 0.6))
	draw_rect(Rect2(mon_x - 6,  mon_y + 6,  5,  1), Color(GameData.C_CYAN, 0.4))
	# Monitor stand
	draw_rect(Rect2(mon_x - 2,  mon_y + 13, 4,  3), Color("#0d1117"))

	# ── Keyboard (small rect on desk top) ────────────────────────────────
	var kb_pts := PackedVector2Array([
		Vector2(-10, -4),
		Vector2(  2, -9),
		Vector2( 12, -4),
		Vector2(  0,  1)
	])
	var kb_col := Color("#1a2a3a")
	draw_polygon(kb_pts, PackedColorArray([kb_col, kb_col, kb_col, kb_col]))
	draw_polyline(PackedVector2Array([kb_pts[0], kb_pts[1], kb_pts[2], kb_pts[3], kb_pts[0]]),
		Color("#0d1117", 0.7), 1.0)
