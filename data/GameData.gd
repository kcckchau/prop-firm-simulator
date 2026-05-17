extends Node
## GameData — Autoload singleton containing all static game data.
## Traders, strategies, regimes, and starting constants live here.
## Future: load from JSON files in data/ for easy balancing.

const INITIAL_CAPITAL: float = 100_000.0

# ---------------------------------------------------------------------------
# Color palette (dark fintech theme)
# ---------------------------------------------------------------------------
const C_BG_DARK    := Color("#0d1117")
const C_BG_PANEL   := Color("#111827")
const C_BG_CARD    := Color("#1a2032")
const C_BORDER     := Color("#1e3a5f")
const C_TEXT_PRI   := Color("#e2e8f0")
const C_TEXT_SEC   := Color("#718096")
const C_TEXT_MUTED := Color("#4a5568")
const C_CYAN       := Color("#00d4ff")
const C_GREEN      := Color("#00d97e")
const C_RED        := Color("#ef4444")
const C_YELLOW     := Color("#fbbf24")
const C_PURPLE     := Color("#a78bfa")
const C_ORANGE     := Color("#fb923c")

# ---------------------------------------------------------------------------
# Trader templates — duplicated into SimulationManager at game start
# ---------------------------------------------------------------------------
const TRADER_TEMPLATES: Array = [
	{
		"name": "Alex Chen",
		"role": "Momentum Trader",
		"skill": 78,
		"consistency": 65,
		"risk": 70,
		"burnout": 20,
		"morale": 85,
		"assigned_strategy": "VWAP Reclaim",
		"current_state": "idle",
		"color": "#00d4ff"
	},
	{
		"name": "Jordan Park",
		"role": "Breakout Specialist",
		"skill": 85,
		"consistency": 72,
		"risk": 80,
		"burnout": 35,
		"morale": 70,
		"assigned_strategy": "ORB Breakout",
		"current_state": "idle",
		"color": "#a78bfa"
	},
	{
		"name": "Sam Rivers",
		"role": "Liquidity Hunter",
		"skill": 90,
		"consistency": 55,
		"risk": 90,
		"burnout": 50,
		"morale": 60,
		"assigned_strategy": "Liquidity Sweep",
		"current_state": "idle",
		"color": "#fb923c"
	}
]

# ---------------------------------------------------------------------------
# Strategy definitions
# ---------------------------------------------------------------------------
const STRATEGIES: Array = [
	{
		"name": "VWAP Reclaim",
		"base_ev": 0.65,
		"base_win_rate": 0.58,
		"risk_level": 0.50,
		"best_regimes": ["Trending", "Low Liquidity"],
		"capacity": 2,
		"confidence": 72,
		"description": "Trade reclaims of VWAP. Consistent, modest upside. Thrives in trends."
	},
	{
		"name": "ORB Breakout",
		"base_ev": 0.80,
		"base_win_rate": 0.52,
		"risk_level": 0.75,
		"best_regimes": ["Trending"],
		"capacity": 2,
		"confidence": 68,
		"description": "Opening Range Breakout. High reward in trends, fails badly in chop."
	},
	{
		"name": "Liquidity Sweep",
		"base_ev": 1.20,
		"base_win_rate": 0.45,
		"risk_level": 0.90,
		"best_regimes": ["Chop", "Panic"],
		"capacity": 1,
		"confidence": 55,
		"description": "Fade stop-loss hunts. Explosive in volatile/choppy markets. Very risky."
	}
]

# ---------------------------------------------------------------------------
# Market regimes
# ---------------------------------------------------------------------------
const REGIMES: Dictionary = {
	"Trending": {
		"description": "Strong directional move. Momentum strategies thrive.",
		"vwap_bonus":  0.30,
		"orb_bonus":   0.25,
		"sweep_bonus": -0.20,
		"risk_multiplier": 1.0,
		"color": Color("#00d97e")
	},
	"Chop": {
		"description": "Sideways noise. Breakouts fade. Sweeps catch stops.",
		"vwap_bonus":  -0.15,
		"orb_bonus":   -0.25,
		"sweep_bonus":  0.20,
		"risk_multiplier": 1.2,
		"color": Color("#fbbf24")
	},
	"Panic": {
		"description": "Fear-driven chaos. Enormous risk and reward.",
		"vwap_bonus":  -0.10,
		"orb_bonus":    0.10,
		"sweep_bonus":  0.35,
		"risk_multiplier": 2.0,
		"color": Color("#ef4444")
	},
	"Low Liquidity": {
		"description": "Thin market. Execution slippage. VWAP navigates best.",
		"vwap_bonus":  0.15,
		"orb_bonus":  -0.30,
		"sweep_bonus": -0.10,
		"risk_multiplier": 1.5,
		"execution_penalty": 0.82,
		"color": Color("#818cf8")
	}
}

const REGIME_NAMES: Array = ["Trending", "Chop", "Panic", "Low Liquidity"]

# Regime Markov chain: weighted transitions [Trending, Chop, Panic, Low Liquidity]
const REGIME_TRANSITIONS: Dictionary = {
	"Trending":      [50, 25, 15, 10],
	"Chop":          [25, 45, 20, 10],
	"Panic":         [35, 30, 20, 15],
	"Low Liquidity": [30, 35, 10, 25]
}

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
func get_strategy_by_name(sname: String) -> Dictionary:
	for s in STRATEGIES:
		if s["name"] == sname:
			return s
	return {}

func format_money(amount: float) -> String:
	var abs_amount = abs(amount)
	if abs_amount >= 1_000_000.0:
		return "$%.2fM" % (amount / 1_000_000.0)
	elif abs_amount >= 1000.0:
		return "$%.1fK" % (amount / 1000.0)
	return "$%.0f" % amount

func make_panel_style(bg: Color = C_BG_PANEL, border: Color = C_BORDER,
		border_w: int = 1, radius: int = 4, padding: int = 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(padding)
	return s
