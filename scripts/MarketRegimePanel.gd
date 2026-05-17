extends PanelContainer
## MarketRegimePanel — left sidebar showing current market regime and Run Day button.

signal run_day_pressed

var _lbl_regime_name:  Label
var _lbl_regime_desc:  Label
var _lbl_day_counter:  Label
var _regime_indicator: ColorRect
var _run_button:       Button

func _ready() -> void:
	add_theme_stylebox_override("panel", GameData.make_panel_style(
		GameData.C_BG_PANEL, GameData.C_BORDER, 1, 0, 0))

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 6)
	add_child(vbox)

	# ── Header ──────────────────────────────────────────────────────────
	vbox.add_child(_section_header("MARKET REGIME"))

	# Regime colour bar
	_regime_indicator = ColorRect.new()
	_regime_indicator.color = GameData.C_GREEN
	_regime_indicator.custom_minimum_size = Vector2(0, 4)
	vbox.add_child(_regime_indicator)

	# Regime name (big)
	_lbl_regime_name = _make_label("TRENDING", GameData.C_GREEN, 16, true)
	vbox.add_child(_lbl_regime_name)

	# Regime description
	_lbl_regime_desc = _make_label(
		GameData.REGIMES["Trending"]["description"],
		GameData.C_TEXT_SEC, 10, false)
	_lbl_regime_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_lbl_regime_desc)

	vbox.add_child(_separator())

	# ── Regime legend ───────────────────────────────────────────────────
	vbox.add_child(_section_header("REGIME GUIDE"))
	for rname in GameData.REGIME_NAMES:
		var col: Color = GameData.REGIMES[rname]["color"]
		vbox.add_child(_regime_row(rname, col))

	vbox.add_child(_separator())

	# ── Day counter ─────────────────────────────────────────────────────
	var day_row := HBoxContainer.new()
	vbox.add_child(day_row)
	day_row.add_child(_make_label("DAY", GameData.C_TEXT_MUTED, 10, false))
	day_row.add_child(_spacer())
	_lbl_day_counter = _make_label("0", GameData.C_TEXT_PRI, 14, true)
	day_row.add_child(_lbl_day_counter)

	vbox.add_child(_spacer_node())

	# ── Run Day button ──────────────────────────────────────────────────
	_run_button = Button.new()
	_run_button.text = "▶  RUN DAY"
	_run_button.custom_minimum_size = Vector2(0, 40)
	_run_button.add_theme_color_override("font_color", Color("#0d1117"))
	_run_button.add_theme_font_size_override("font_size", 13)
	_run_button.add_theme_stylebox_override("normal",   _btn_style(GameData.C_GREEN))
	_run_button.add_theme_stylebox_override("hover",    _btn_style(GameData.C_GREEN.lightened(0.2)))
	_run_button.add_theme_stylebox_override("pressed",  _btn_style(GameData.C_GREEN.darkened(0.2)))
	_run_button.pressed.connect(_on_run_day)
	vbox.add_child(_run_button)

# ---------------------------------------------------------------------------
func update_regime(regime: String) -> void:
	if not GameData.REGIMES.has(regime):
		return
	var rdata: Dictionary = GameData.REGIMES[regime]
	var col: Color = rdata["color"]
	_lbl_regime_name.text = regime.to_upper()
	_lbl_regime_name.add_theme_color_override("font_color", col)
	_lbl_regime_desc.text = rdata["description"]
	_regime_indicator.color = col

func update_day(day: int) -> void:
	_lbl_day_counter.text = str(day)

func set_button_enabled(en: bool) -> void:
	_run_button.disabled = not en

# ---------------------------------------------------------------------------
func _on_run_day() -> void:
	run_day_pressed.emit()

# ---------------------------------------------------------------------------
# Builder helpers
# ---------------------------------------------------------------------------
func _regime_row(name: String, col: Color) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var dot := ColorRect.new()
	dot.color = col
	dot.custom_minimum_size = Vector2(8, 8)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(dot)
	row.add_child(_make_label(name, GameData.C_TEXT_SEC, 10, false))
	return row

func _section_header(txt: String) -> Label:
	var l := _make_label(txt, GameData.C_TEXT_MUTED, 9, false)
	return l

func _separator() -> HSeparator:
	var s := HSeparator.new()
	s.add_theme_color_override("separator_color", GameData.C_BORDER)
	return s

func _spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c

func _spacer_node() -> Control:
	var c := Control.new()
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c

func _make_label(txt: String, col: Color, size: int, bold: bool) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l

func _btn_style(col: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(4)
	s.set_content_margin_all(8)
	return s
