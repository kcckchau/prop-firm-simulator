extends PanelContainer
## StrategyPanel — right sidebar displaying available strategy cards.

func _ready() -> void:
	add_theme_stylebox_override("panel", GameData.make_panel_style(
		GameData.C_BG_PANEL, GameData.C_BORDER, 1, 0, 0))

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 8)
	add_child(vbox)

	vbox.add_child(_section_header("STRATEGIES"))
	vbox.add_child(_separator())

	for strat in GameData.STRATEGIES:
		vbox.add_child(_build_strategy_card(strat))

	vbox.add_child(_spacer())

	# Regime legend caption
	var note := Label.new()
	note.text = "Strategy performance depends\non market regime matching."
	note.add_theme_font_size_override("font_size", 9)
	note.add_theme_color_override("font_color", GameData.C_TEXT_MUTED)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(note)

# ---------------------------------------------------------------------------
func _build_strategy_card(strat: Dictionary) -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", GameData.make_panel_style(
		GameData.C_BG_CARD, GameData.C_BORDER, 1, 3, 8))

	var inner := VBoxContainer.new()
	inner.add_theme_constant_override("separation", 4)
	card.add_child(inner)

	# Name
	var name_lbl := Label.new()
	name_lbl.text = strat["name"]
	name_lbl.add_theme_font_size_override("font_size", 12)
	name_lbl.add_theme_color_override("font_color", GameData.C_CYAN)
	inner.add_child(name_lbl)

	# Description
	var desc_lbl := Label.new()
	desc_lbl.text = strat["description"]
	desc_lbl.add_theme_font_size_override("font_size", 9)
	desc_lbl.add_theme_color_override("font_color", GameData.C_TEXT_MUTED)
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inner.add_child(desc_lbl)

	inner.add_child(_mini_separator())

	# Stats grid
	inner.add_child(_stat_row("EV",       "%.2fx"  % strat["base_ev"],    GameData.C_TEXT_PRI))
	inner.add_child(_stat_row("Win Rate", "%d%%"   % int(strat["base_win_rate"] * 100), GameData.C_TEXT_PRI))
	inner.add_child(_stat_row("Risk",     "%d%%"   % int(strat["risk_level"]    * 100), GameData.C_YELLOW))

	# Best regimes
	var regimes_str: String = ", ".join(strat["best_regimes"])
	inner.add_child(_stat_row("Best In", regimes_str, GameData.C_GREEN))

	# Confidence bar
	inner.add_child(_confidence_bar(strat["confidence"]))

	return card

func _stat_row(key: String, value: String, val_col: Color) -> HBoxContainer:
	var row := HBoxContainer.new()
	var k := Label.new()
	k.text = key
	k.custom_minimum_size.x = 56
	k.add_theme_font_size_override("font_size", 10)
	k.add_theme_color_override("font_color", GameData.C_TEXT_SEC)
	row.add_child(k)
	var v := Label.new()
	v.text = value
	v.add_theme_font_size_override("font_size", 10)
	v.add_theme_color_override("font_color", val_col)
	row.add_child(v)
	return row

func _confidence_bar(conf: int) -> VBoxContainer:
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 2)
	var lbl := Label.new()
	lbl.text = "Confidence: %d%%" % conf
	lbl.add_theme_font_size_override("font_size", 9)
	lbl.add_theme_color_override("font_color", GameData.C_TEXT_SEC)
	vb.add_child(lbl)
	var bar := ProgressBar.new()
	bar.value = conf
	bar.custom_minimum_size = Vector2(0, 6)
	bar.show_percentage = false
	_style_progress_bar(bar, GameData.C_CYAN)
	vb.add_child(bar)
	return vb

func _style_progress_bar(bar: ProgressBar, fill_col: Color) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color("#1a2032")
	bg.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("background", bg)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_col
	fill.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("fill", fill)

func _section_header(txt: String) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 9)
	l.add_theme_color_override("font_color", GameData.C_TEXT_MUTED)
	return l

func _separator() -> HSeparator:
	var s := HSeparator.new()
	s.add_theme_color_override("separator_color", GameData.C_BORDER)
	return s

func _mini_separator() -> HSeparator:
	var s := HSeparator.new()
	s.add_theme_color_override("separator_color", Color(GameData.C_BORDER, 0.5))
	return s

func _spacer() -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c
