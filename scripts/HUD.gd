extends PanelContainer
## HUD — top bar showing firm-level metrics.

var _lbl_capital:    Label
var _lbl_daily_pnl:  Label
var _lbl_drawdown:   Label
var _lbl_confidence: Label
var _lbl_day:        Label

func _ready() -> void:
	add_theme_stylebox_override("panel", _make_hud_style())
	custom_minimum_size = Vector2(0, 46)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	hbox.add_theme_constant_override("separation", 0)
	add_child(hbox)

	# Firm logo / title
	var title := _make_label("◈ PROP FIRM SIM", GameData.C_CYAN, 13, true)
	title.custom_minimum_size.x = 180
	hbox.add_child(title)
	hbox.add_child(_spacer())

	_lbl_day        = _stat_block(hbox, "DAY",         "1")
	hbox.add_child(_divider())
	_lbl_capital    = _stat_block(hbox, "CAPITAL",     GameData.format_money(GameData.INITIAL_CAPITAL))
	hbox.add_child(_divider())
	_lbl_daily_pnl  = _stat_block(hbox, "DAILY PnL",   "$0")
	hbox.add_child(_divider())
	_lbl_drawdown   = _stat_block(hbox, "MAX DD",      "$0")
	hbox.add_child(_divider())
	_lbl_confidence = _stat_block(hbox, "INVESTOR CONF", "100.0%")
	hbox.add_child(_spacer())

func update_stats(capital: float, daily_pnl: float, drawdown: float,
		confidence: float, day: int) -> void:
	_lbl_day.text        = str(day)
	_lbl_capital.text    = GameData.format_money(capital)

	var sign: String = "+" if daily_pnl >= 0 else ""
	_lbl_daily_pnl.text  = sign + GameData.format_money(daily_pnl)
	_lbl_daily_pnl.add_theme_color_override("font_color",
		GameData.C_GREEN if daily_pnl >= 0 else GameData.C_RED)

	_lbl_drawdown.text = GameData.format_money(drawdown)
	_lbl_drawdown.add_theme_color_override("font_color",
		GameData.C_RED if drawdown > 0 else GameData.C_TEXT_PRI)

	_lbl_confidence.text = "%.1f%%" % confidence
	var conf_col := GameData.C_GREEN if confidence >= 70 else \
	               (GameData.C_YELLOW if confidence >= 40 else GameData.C_RED)
	_lbl_confidence.add_theme_color_override("font_color", conf_col)

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
func _stat_block(parent: HBoxContainer, label_text: String, value_text: String) -> Label:
	var vbox := VBoxContainer.new()
	vbox.custom_minimum_size.x = 130
	vbox.add_theme_constant_override("separation", 1)
	parent.add_child(vbox)

	var lbl := _make_label(label_text, GameData.C_TEXT_MUTED, 9, false)
	vbox.add_child(lbl)

	var val := _make_label(value_text, GameData.C_TEXT_PRI, 13, true)
	vbox.add_child(val)
	return val

func _make_label(txt: String, col: Color, size: int, bold: bool) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l

func _divider() -> VSeparator:
	var sep := VSeparator.new()
	sep.add_theme_color_override("separator_color", GameData.C_BORDER)
	sep.custom_minimum_size.x = 1
	return sep

func _spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c

func _make_hud_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color     = Color("#0a0f1a")
	s.border_color = GameData.C_BORDER
	s.border_width_bottom = 2
	s.set_content_margin_all(8)
	return s
