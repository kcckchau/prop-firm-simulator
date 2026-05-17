extends PanelContainer
## TraderPanel — bottom bar showing all three trader cards.
## Rebuilt on every update_traders() call for simplicity.

var _cards_container: HBoxContainer

func _ready() -> void:
	add_theme_stylebox_override("panel", GameData.make_panel_style(
		GameData.C_BG_PANEL, GameData.C_BORDER, 1, 0, 0))

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 4)
	add_child(vbox)

	vbox.add_child(_section_header("TRADERS"))

	_cards_container = HBoxContainer.new()
	_cards_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cards_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cards_container.add_theme_constant_override("separation", 8)
	vbox.add_child(_cards_container)

	# Build initial cards from templates
	update_traders(GameData.TRADER_TEMPLATES)

# ---------------------------------------------------------------------------
func update_traders(traders: Array) -> void:
	for child in _cards_container.get_children():
		child.queue_free()
	for i in range(traders.size()):
		var card := _build_trader_card(traders[i])
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_cards_container.add_child(card)

# ---------------------------------------------------------------------------
func _build_trader_card(t: Dictionary) -> PanelContainer:
	var state: String = t.get("current_state", "idle")
	# Highlight border color based on state
	var border_col: Color = GameData.C_BORDER
	match state:
		"celebrate":  border_col = GameData.C_GREEN
		"frustrated": border_col = GameData.C_RED
		"working":    border_col = GameData.C_CYAN.darkened(0.3)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel",
		GameData.make_panel_style(GameData.C_BG_CARD, border_col, 1, 3, 8))

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 3)
	card.add_child(vbox)

	# Name + role
	var name_lbl := Label.new()
	name_lbl.text = t["name"]
	name_lbl.add_theme_font_size_override("font_size", 12)
	name_lbl.add_theme_color_override("font_color", Color(t.get("color", "#00d4ff")))
	vbox.add_child(name_lbl)

	var role_lbl := Label.new()
	role_lbl.text = t["role"]
	role_lbl.add_theme_font_size_override("font_size", 9)
	role_lbl.add_theme_color_override("font_color", GameData.C_TEXT_MUTED)
	vbox.add_child(role_lbl)

	vbox.add_child(_mini_sep())

	# Stat bars
	vbox.add_child(_stat_bar("Skill",       t["skill"],       GameData.C_CYAN))
	vbox.add_child(_stat_bar("Consistency", t["consistency"], GameData.C_GREEN))
	vbox.add_child(_stat_bar("Risk",        t["risk"],        GameData.C_YELLOW))
	vbox.add_child(_stat_bar("Burnout",     t["burnout"],
		GameData.C_RED if t["burnout"] > 60 else GameData.C_ORANGE))

	vbox.add_child(_mini_sep())

	# Strategy assignment
	vbox.add_child(_info_row("Strategy", t.get("assigned_strategy", "—")))

	# State indicator
	var state_col: Color
	match state:
		"celebrate":  state_col = GameData.C_GREEN
		"frustrated": state_col = GameData.C_RED
		"working":    state_col = GameData.C_CYAN
		_:            state_col = GameData.C_TEXT_MUTED
	vbox.add_child(_info_row_col("State", "● " + state, state_col))

	return card

# ---------------------------------------------------------------------------
func _stat_bar(key: String, value: int, fill_col: Color) -> VBoxContainer:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 1)

	var row := HBoxContainer.new()
	var k := Label.new()
	k.text = key
	k.custom_minimum_size.x = 76
	k.add_theme_font_size_override("font_size", 9)
	k.add_theme_color_override("font_color", GameData.C_TEXT_SEC)
	row.add_child(k)
	var v := Label.new()
	v.text = str(value)
	v.add_theme_font_size_override("font_size", 9)
	v.add_theme_color_override("font_color", GameData.C_TEXT_PRI)
	row.add_child(v)
	vb.add_child(row)

	var bar := ProgressBar.new()
	bar.value = value
	bar.custom_minimum_size = Vector2(0, 5)
	bar.show_percentage = false
	_style_bar(bar, fill_col)
	vb.add_child(bar)
	return vb

func _style_bar(bar: ProgressBar, col: Color) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#1a2032")
	bg.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("background", bg)
	var fill := StyleBoxFlat.new()
	fill.bg_color = col
	fill.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("fill", fill)

func _info_row(key: String, value: String) -> HBoxContainer:
	return _info_row_col(key, value, GameData.C_TEXT_PRI)

func _info_row_col(key: String, value: String, val_col: Color) -> HBoxContainer:
	var row := HBoxContainer.new()
	var k := Label.new()
	k.text = key + ":"
	k.custom_minimum_size.x = 64
	k.add_theme_font_size_override("font_size", 9)
	k.add_theme_color_override("font_color", GameData.C_TEXT_SEC)
	row.add_child(k)
	var v := Label.new()
	v.text = value
	v.add_theme_font_size_override("font_size", 9)
	v.add_theme_color_override("font_color", val_col)
	row.add_child(v)
	return row

func _mini_sep() -> HSeparator:
	var s := HSeparator.new()
	s.add_theme_color_override("separator_color", Color(GameData.C_BORDER, 0.5))
	return s

func _section_header(txt: String) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 9)
	l.add_theme_color_override("font_color", GameData.C_TEXT_MUTED)
	return l
