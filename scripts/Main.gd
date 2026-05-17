extends Node2D
## Main — root scene orchestrator.
## Creates and connects all game systems and UI panels.
##
## Layout (1280 × 720):
##   HUD            y=0   h=46  full width
##   RegimePanel    x=0   y=46  w=190  h=464
##   StrategyPanel  x=1090 y=46 w=190  h=464
##   IsometricOffice x=190 y=46 w=900  h=464  (world-space)
##   TraderPanel    x=0   y=510 w=1280 h=136
##   EventLog       x=0   y=646 w=1280 h=74

const ISO_OFFICE_SCENE := preload("res://scenes/IsometricOffice.tscn")

# Layout constants
const HUD_H:          int = 46
const LEFT_W:         int = 190
const RIGHT_W:        int = 190
const BOTTOM_H:       int = 136
const EVENTLOG_H:     int = 74
const WIN_W:          int = 1280
const WIN_H:          int = 720
const MIDDLE_H:       int = WIN_H - HUD_H - BOTTOM_H - EVENTLOG_H  # 464

# Core systems
var simulation_manager: Node

# Game world
var iso_office: Node2D

# UI nodes
var hud:            PanelContainer
var regime_panel:   PanelContainer
var strategy_panel: PanelContainer
var trader_panel:   PanelContainer
var event_log:      PanelContainer
var ui_layer:       CanvasLayer

func _ready() -> void:
	_create_background()
	_create_simulation_manager()
	_create_game_world()
	_create_ui()
	_connect_signals()

# ---------------------------------------------------------------------------
# Scene construction
# ---------------------------------------------------------------------------
func _create_background() -> void:
	# ColorRect is added to Node2D parent — use explicit position+size (no anchors)
	var bg := ColorRect.new()
	bg.color    = GameData.C_BG_DARK
	bg.position = Vector2.ZERO
	bg.size     = Vector2(WIN_W, WIN_H)
	add_child(bg)

	# Subtle tint over the centre office zone
	var office_bg := ColorRect.new()
	office_bg.color    = Color("#0c1220")
	office_bg.position = Vector2(LEFT_W, HUD_H)
	office_bg.size     = Vector2(WIN_W - LEFT_W - RIGHT_W, MIDDLE_H)
	add_child(office_bg)

func _create_simulation_manager() -> void:
	simulation_manager = load("res://scripts/SimulationManager.gd").new()
	simulation_manager.name = "SimulationManager"
	add_child(simulation_manager)

func _create_game_world() -> void:
	iso_office = ISO_OFFICE_SCENE.instantiate()
	# Centre the isometric grid inside the office area
	# The grid's visual centre sits roughly at (-40, 100) from the node origin
	# (see IsometricOffice.gd comment on grid dimensions).
	var office_center_x: float = LEFT_W + (WIN_W - LEFT_W - RIGHT_W) * 0.5
	var office_center_y: float = HUD_H  + MIDDLE_H * 0.42
	iso_office.position = Vector2(office_center_x - 40, office_center_y - 100)
	add_child(iso_office)

func _create_ui() -> void:
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 1
	add_child(ui_layer)

	# Root UI control — full viewport via anchor preset.
	# Direct child of CanvasLayer so anchors reference viewport size.
	var ui_root := Control.new()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.offset_right  = WIN_W
	ui_root.offset_bottom = WIN_H
	ui_layer.add_child(ui_root)

	# ── HUD ──────────────────────────────────────────────────────────────
	hud = load("res://scripts/HUD.gd").new() as PanelContainer
	hud.set_anchor_and_offset(SIDE_LEFT,   0,     0)
	hud.set_anchor_and_offset(SIDE_TOP,    0,     0)
	hud.set_anchor_and_offset(SIDE_RIGHT,  0,     WIN_W)
	hud.set_anchor_and_offset(SIDE_BOTTOM, 0,     HUD_H)
	ui_root.add_child(hud)

	# ── Left: Market Regime Panel ────────────────────────────────────────
	regime_panel = load("res://scripts/MarketRegimePanel.gd").new() as PanelContainer
	regime_panel.set_anchor_and_offset(SIDE_LEFT,   0, 0)
	regime_panel.set_anchor_and_offset(SIDE_TOP,    0, HUD_H)
	regime_panel.set_anchor_and_offset(SIDE_RIGHT,  0, LEFT_W)
	regime_panel.set_anchor_and_offset(SIDE_BOTTOM, 0, HUD_H + MIDDLE_H)
	regime_panel.run_day_pressed.connect(_on_run_day_pressed)
	ui_root.add_child(regime_panel)

	# ── Right: Strategy Panel ────────────────────────────────────────────
	strategy_panel = load("res://scripts/StrategyPanel.gd").new() as PanelContainer
	strategy_panel.set_anchor_and_offset(SIDE_LEFT,   0, WIN_W - RIGHT_W)
	strategy_panel.set_anchor_and_offset(SIDE_TOP,    0, HUD_H)
	strategy_panel.set_anchor_and_offset(SIDE_RIGHT,  0, WIN_W)
	strategy_panel.set_anchor_and_offset(SIDE_BOTTOM, 0, HUD_H + MIDDLE_H)
	ui_root.add_child(strategy_panel)

	# ── Bottom: Trader Panel ─────────────────────────────────────────────
	trader_panel = load("res://scripts/TraderPanel.gd").new() as PanelContainer
	trader_panel.set_anchor_and_offset(SIDE_LEFT,   0, 0)
	trader_panel.set_anchor_and_offset(SIDE_TOP,    0, HUD_H + MIDDLE_H)
	trader_panel.set_anchor_and_offset(SIDE_RIGHT,  0, WIN_W)
	trader_panel.set_anchor_and_offset(SIDE_BOTTOM, 0, HUD_H + MIDDLE_H + BOTTOM_H)
	ui_root.add_child(trader_panel)

	# ── Bottom strip: Event Log ──────────────────────────────────────────
	event_log = load("res://scripts/EventLog.gd").new() as PanelContainer
	event_log.set_anchor_and_offset(SIDE_LEFT,   0, 0)
	event_log.set_anchor_and_offset(SIDE_TOP,    0, HUD_H + MIDDLE_H + BOTTOM_H)
	event_log.set_anchor_and_offset(SIDE_RIGHT,  0, WIN_W)
	event_log.set_anchor_and_offset(SIDE_BOTTOM, 0, WIN_H)
	ui_root.add_child(event_log)

# ---------------------------------------------------------------------------
# Signal wiring
# ---------------------------------------------------------------------------
func _connect_signals() -> void:
	simulation_manager.day_simulated.connect(_on_day_simulated)
	simulation_manager.regime_changed.connect(_on_regime_changed)

# ---------------------------------------------------------------------------
# Handlers
# ---------------------------------------------------------------------------
func _on_run_day_pressed() -> void:
	regime_panel.set_button_enabled(false)
	simulation_manager.run_day()

func _on_regime_changed(new_regime: String) -> void:
	regime_panel.update_regime(new_regime)

func _on_day_simulated(results: Dictionary) -> void:
	# Update HUD
	hud.update_stats(
		results["new_capital"],
		results["total_pnl"],
		results["new_drawdown"],
		results["new_confidence"],
		results["day"]
	)

	# Update regime panel day counter
	regime_panel.update_day(results["day"])

	# Update trader panel cards
	trader_panel.update_traders(simulation_manager.traders)

	# Animate traders in world (celebrate / frustrated / working)
	iso_office.animate_traders(results["trader_results"])

	# Add to event log
	event_log.add_day_results(results)

	# Re-enable Run Day button after a brief pause
	await get_tree().create_timer(3.0).timeout
	regime_panel.set_button_enabled(true)
