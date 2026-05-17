extends PanelContainer
## EventLog — scrollable day-result log at the bottom of the screen.

var _rtl: RichTextLabel

func _ready() -> void:
	add_theme_stylebox_override("panel", GameData.make_panel_style(
		Color("#080d14"), GameData.C_BORDER, 1, 0, 0))

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.add_theme_constant_override("separation", 2)
	add_child(vbox)

	var header_row := HBoxContainer.new()
	vbox.add_child(header_row)
	var hdr := Label.new()
	hdr.text = "EVENT LOG"
	hdr.add_theme_font_size_override("font_size", 9)
	hdr.add_theme_color_override("font_color", GameData.C_TEXT_MUTED)
	header_row.add_child(hdr)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vbox.add_child(scroll)

	_rtl = RichTextLabel.new()
	_rtl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rtl.bbcode_enabled    = true
	_rtl.scroll_following  = true
	_rtl.fit_content       = true
	_rtl.add_theme_font_size_override("normal_font_size", 10)
	_rtl.add_theme_color_override("default_color", GameData.C_TEXT_SEC)
	scroll.add_child(_rtl)

	# Starter message
	_rtl.append_text("[color=#4a5568]Press [b]▶ RUN DAY[/b] to begin simulation...[/color]")

# ---------------------------------------------------------------------------
func add_day_results(results: Dictionary) -> void:
	var regime: String   = results["regime"]
	var rdata: Dictionary = GameData.REGIMES[regime]
	var rc: Color        = rdata["color"]
	var rhex: String     = _col_hex(rc)

	var total: float = results["total_pnl"]
	var total_col: String = _col_hex(GameData.C_GREEN if total >= 0 else GameData.C_RED)
	var total_sign: String = "+" if total >= 0 else ""

	_rtl.append_text("\n[color=#2d3748]─────────────────────────────────────────[/color]")
	_rtl.append_text(
		"\n[b][color=#e2e8f0]Day %d[/color]  [color=%s]%s[/color][/b]" % [
			results["day"], rhex, regime.to_upper()
		]
	)

	for event in results["events"]:
		# Colour the PnL segment inside each event line
		var parts: PackedStringArray = event.split(": ", false, 1)
		if parts.size() == 2:
			var name_strat: String = parts[0]
			var rest: String       = parts[1]
			# Detect profit or loss from the sign character
			var pnl_col: String
			if "+" in rest.substr(0, rest.find(" ")):
				pnl_col = _col_hex(GameData.C_GREEN)
			else:
				pnl_col = _col_hex(GameData.C_RED)
			_rtl.append_text(
				"\n  [color=#718096]%s:[/color] [color=%s]%s[/color]" % [name_strat, pnl_col, rest]
			)
		else:
			_rtl.append_text("\n  " + event)

	_rtl.append_text(
		"\n[color=%s]Total: %s%s[/color]  Capital: [color=#e2e8f0]%s[/color]  DD: [color=#ef4444]%s[/color]  Conf: [color=#e2e8f0]%.1f%%[/color]" % [
			total_col,
			total_sign,
			GameData.format_money(total),
			GameData.format_money(results["new_capital"]),
			GameData.format_money(results["new_drawdown"]),
			results["new_confidence"]
		]
	)

# ---------------------------------------------------------------------------
func _col_hex(c: Color) -> String:
	return "#%02x%02x%02x" % [int(c.r * 255), int(c.g * 255), int(c.b * 255)]
