extends Node
## SimulationManager — controls the day simulation loop.
## Calculates each trader's PnL, updates firm metrics, emits results.

signal day_simulated(results: Dictionary)
signal regime_changed(new_regime: String)

var current_day: int = 0
var capital: float = GameData.INITIAL_CAPITAL
var peak_capital: float = GameData.INITIAL_CAPITAL
var max_drawdown: float = 0.0
var investor_confidence: float = 100.0
var current_regime: String = "Trending"

# Live mutable copies of trader data
var traders: Array = []

func _ready() -> void:
	randomize()
	_init_traders()

func _init_traders() -> void:
	traders.clear()
	for tmpl in GameData.TRADER_TEMPLATES:
		traders.append(tmpl.duplicate(true))

# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------
func run_day() -> void:
	current_day += 1

	current_regime = _roll_regime()
	regime_changed.emit(current_regime)

	var trader_results: Array = []
	var total_pnl: float = 0.0
	var events: Array = []

	for i in range(traders.size()):
		var trader: Dictionary = traders[i]
		var strategy: Dictionary = GameData.get_strategy_by_name(trader["assigned_strategy"])
		if strategy.is_empty():
			continue

		var result: Dictionary = _calculate_pnl(trader, strategy, current_regime)

		# Mutate live trader stats
		trader["burnout"]      = clampf(trader["burnout"] + result["burnout_delta"], 0.0, 100.0)
		trader["morale"]       = clampf(trader["morale"]  + result["morale_delta"],  0.0, 100.0)
		trader["current_state"] = result["new_state"]

		trader_results.append({
			"trader_index":    i,
			"trader_name":     trader["name"],
			"strategy":        trader["assigned_strategy"],
			"pnl":             result["pnl"],
			"new_state":       result["new_state"],
			"burnout_delta":   result["burnout_delta"],
			"reason":          result["reason"],
			"perf_score":      result["perf_score"]
		})

		total_pnl += result["pnl"]

		var sign_str: String = "+" if result["pnl"] >= 0 else ""
		events.append(
			"%s [%s]: %s%s  (%s)" % [
				trader["name"],
				trader["assigned_strategy"],
				sign_str,
				GameData.format_money(result["pnl"]),
				result["reason"]
			]
		)

	# Update firm metrics
	capital += total_pnl
	if capital > peak_capital:
		peak_capital = capital
	var current_dd: float = peak_capital - capital
	if current_dd > max_drawdown:
		max_drawdown = current_dd

	# Investor confidence: +5 per $10K profit, -5 per $10K loss, clamped
	var conf_delta: float = clampf((total_pnl / 10_000.0) * 5.0, -15.0, 15.0)
	investor_confidence = clampf(investor_confidence + conf_delta, 0.0, 100.0)

	var results: Dictionary = {
		"day":              current_day,
		"regime":           current_regime,
		"trader_results":   trader_results,
		"total_pnl":        total_pnl,
		"new_capital":      capital,
		"new_drawdown":     max_drawdown,
		"new_confidence":   investor_confidence,
		"events":           events
	}

	day_simulated.emit(results)

# ---------------------------------------------------------------------------
# Internal helpers
# ---------------------------------------------------------------------------
func _roll_regime() -> String:
	var weights: Array = GameData.REGIME_TRANSITIONS[current_regime]
	var total: int = 0
	for w in weights:
		total += w
	var roll: int = randi() % total
	var cumul: int = 0
	for i in range(weights.size()):
		cumul += weights[i]
		if roll < cumul:
			return GameData.REGIME_NAMES[i]
	return GameData.REGIME_NAMES[0]

## Core PnL formula.
## performance_score = skill*0.35 + consistency*0.25 - risk*0.15 - burnout*0.20
##                   + strategy_confidence*0.25 + regime_bonus + noise
## PnL = (perf - 0.5) * base_scale * risk_volatility_multiplier
func _calculate_pnl(trader: Dictionary, strategy: Dictionary, regime: String) -> Dictionary:
	var skill:       float = trader["skill"]       / 100.0
	var consistency: float = trader["consistency"] / 100.0
	var risk:        float = trader["risk"]        / 100.0
	var burnout:     float = trader["burnout"]     / 100.0
	var strat_conf:  float = strategy["confidence"] / 100.0

	var perf: float = (skill * 0.35) + (consistency * 0.25) \
	                - (risk * 0.15)  - (burnout * 0.20) \
	                + (strat_conf * 0.25)

	# Regime match bonus (scaled by 0.35 to blend into perf)
	var rdata: Dictionary = GameData.REGIMES[regime]
	var regime_bonus: float = 0.0
	match strategy["name"]:
		"VWAP Reclaim":   regime_bonus = rdata.get("vwap_bonus",  0.0)
		"ORB Breakout":   regime_bonus = rdata.get("orb_bonus",   0.0)
		"Liquidity Sweep": regime_bonus = rdata.get("sweep_bonus", 0.0)
	perf += regime_bonus * 0.35

	# Noise — higher risk = higher variance
	var noise_range: float = 0.07 + risk * 0.13
	perf += randf_range(-noise_range, noise_range)
	perf  = clampf(perf, -0.35, 1.35)

	# Convert performance to PnL
	# Breakeven at perf = 0.50; max ~$15K/day per trader at high perf+risk
	var risk_vol: float = 0.6 + risk * 2.0          # [0.6 … 2.6]
	var base_scale: float = 12_000.0
	var pnl: float = (perf - 0.5) * base_scale * risk_vol

	# Low-liquidity execution slippage
	if regime == "Low Liquidity":
		pnl *= rdata.get("execution_penalty", 1.0)

	pnl = roundf(pnl / 50.0) * 50.0  # round to nearest $50

	# Emotional state
	var new_state: String = "working"
	if pnl >= 1000.0:
		new_state = "celebrate"
	elif pnl <= -800.0:
		new_state = "frustrated"

	# Burnout — losses and low-consistency traders burn out faster
	var burnout_delta: float = randf_range(2.0, 5.5) * (1.1 - consistency * 0.55)
	if pnl < 0.0:
		burnout_delta *= 1.4

	# Morale
	var morale_delta: float = randf_range(1.5, 4.0) if pnl > 0.0 else randf_range(-5.0, -1.0)

	# Human-readable reason string
	var reasons: Array = []
	if abs(regime_bonus) > 0.10:
		if regime_bonus > 0.0:
			reasons.append("regime match +%d%%" % int(abs(regime_bonus) * 100))
		else:
			reasons.append("regime mismatch -%d%%" % int(abs(regime_bonus) * 100))
	if skill > 0.80 and pnl > 0.0:
		reasons.append("skill edge")
	if burnout > 0.60:
		reasons.append("burnout drag")
	if risk > 0.75 and pnl > 1500.0:
		reasons.append("risk paid off")
	elif risk > 0.75 and pnl < -1000.0:
		reasons.append("risk backfired")
	if consistency > 0.70:
		reasons.append("consistent execution")
	if reasons.is_empty():
		reasons.append("steady trading")

	return {
		"pnl":           pnl,
		"new_state":     new_state,
		"burnout_delta": burnout_delta,
		"morale_delta":  morale_delta,
		"reason":        ", ".join(reasons),
		"perf_score":    perf
	}
