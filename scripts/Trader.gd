extends Node2D
## Trader — pixel-art placeholder character.
## Each trader draws itself via _draw() using Godot's immediate-mode draw API.
##
## SPRITESHEET INTEGRATION POINT:
##   Replace _draw() with an AnimatedSprite2D child and load:
##     res://assets/sprites/trader_spritesheet.png
##   Expected animations: idle, working, thinking, celebrate,
##                        frustrated, walking, sitting, phone_call, stretch

signal state_changed(new_state: String)

# ---------------------------------------------------------------------------
# State enum
# ---------------------------------------------------------------------------
enum State { IDLE, WORKING, THINKING, CELEBRATE, FRUSTRATED, WALKING, SITTING }

var trader_state: State = State.IDLE
var trader_data: Dictionary = {}

# Body color driven by role
var body_color: Color = GameData.C_CYAN

# Animation clock and state timer
var _t: float = 0.0
var _state_timer: float = 0.0
const AUTO_RESET_SECS: float = 2.8  # time before celebrate/frustrated resets to working

# Name label child
var _name_label: Label

# ---------------------------------------------------------------------------
func _ready() -> void:
	_name_label = Label.new()
	_name_label.position = Vector2(-28, 18)
	_name_label.custom_minimum_size = Vector2(56, 0)
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.add_theme_font_size_override("font_size", 9)
	_name_label.add_theme_color_override("font_color", GameData.C_TEXT_SEC)
	add_child(_name_label)

func _process(delta: float) -> void:
	_t += delta
	if trader_state in [State.CELEBRATE, State.FRUSTRATED]:
		_state_timer += delta
		if _state_timer >= AUTO_RESET_SECS:
			set_state(State.WORKING)
	queue_redraw()

# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------
func set_trader_data(data: Dictionary) -> void:
	trader_data = data
	body_color = Color(data.get("color", "#00d4ff"))
	if _name_label:
		# Show shortened first name only
		var parts: Array = data["name"].split(" ")
		_name_label.text = parts[0] if parts.size() > 0 else data["name"]

func set_state(new_state: State) -> void:
	trader_state = new_state
	_state_timer = 0.0
	state_changed.emit(_state_name(new_state))
	queue_redraw()

func set_state_from_string(s: String) -> void:
	match s:
		"idle":       set_state(State.IDLE)
		"working":    set_state(State.WORKING)
		"thinking":   set_state(State.THINKING)
		"celebrate":  set_state(State.CELEBRATE)
		"frustrated": set_state(State.FRUSTRATED)
		"walking":    set_state(State.WALKING)
		"sitting":    set_state(State.SITTING)
		_:            set_state(State.IDLE)

# ---------------------------------------------------------------------------
# Drawing — placeholder pixel-art character (2px scale)
# ---------------------------------------------------------------------------
const S: float = 2.0  # pixel scale

func _draw() -> void:
	var bob: float       = sin(_t * 2.8) * 1.2
	var bounce: float    = 0.0
	var slump: float     = 0.0
	var lean_x: float    = 0.0

	match trader_state:
		State.CELEBRATE:
			bounce = absf(sin(_t * 9.0)) * 5.0
			bob    = -bounce
		State.FRUSTRATED:
			slump  = 2.5
		State.THINKING:
			lean_x = sin(_t * 1.5) * 1.5
		State.WORKING:
			lean_x = -1.0

	var by: float = bob - slump  # base Y offset

	# Resolve draw colors by state
	var col_body: Color = body_color
	var col_skin: Color = Color("#f5c5a3")
	var col_outline: Color = body_color.darkened(0.35)

	match trader_state:
		State.CELEBRATE:
			col_body = body_color.lightened(0.35)
		State.FRUSTRATED:
			col_body = Color("#c0392b")
		State.THINKING:
			col_body = body_color.darkened(0.1)

	# Shadow ellipse (approximated with a thin filled circle)
	draw_circle(Vector2(0.0, 16.0 * S), 6.0 * S, Color(0.0, 0.0, 0.0, 0.22))

	# Body  (8×6 px)
	var body := Rect2(Vector2((-4.0 + lean_x) * S, (by - 2.0) * S), Vector2(8.0 * S, 6.0 * S))
	draw_rect(body, col_body)
	draw_rect(body, col_outline, false, 1.0)

	# Head (6×5 px)
	var head := Rect2(Vector2((-3.0 + lean_x) * S, (by - 8.0) * S), Vector2(6.0 * S, 5.0 * S))
	draw_rect(head, col_skin)
	draw_rect(head, col_outline.darkened(0.2), false, 1.0)

	# Eyes
	draw_rect(Rect2(Vector2((-2.0 + lean_x) * S, (by - 7.0) * S), Vector2(S, S)), Color("#1a202c"))
	draw_rect(Rect2(Vector2(( 0.5 + lean_x) * S, (by - 7.0) * S), Vector2(S, S)), Color("#1a202c"))

	# State-specific extras
	match trader_state:
		State.CELEBRATE:
			# Arms up
			draw_rect(Rect2(Vector2((-8.0) * S, (by - 7.0) * S), Vector2(3.0 * S, S)), col_body)
			draw_rect(Rect2(Vector2(( 5.0) * S, (by - 7.0) * S), Vector2(3.0 * S, S)), col_body)
			# Gold star above head
			draw_circle(Vector2(0.0, (by - 15.0) * S), 3.0 * S, Color("#ffd700"))
			draw_circle(Vector2(0.0, (by - 15.0) * S), 1.5 * S, Color("#fff8dc"))

		State.FRUSTRATED:
			# Arms drooped
			draw_rect(Rect2(Vector2(-8.0 * S, (by + 1.0) * S), Vector2(3.0 * S, S)), Color("#c0392b").lightened(0.2))
			draw_rect(Rect2(Vector2( 5.0 * S, (by + 1.0) * S), Vector2(3.0 * S, S)), Color("#c0392b").lightened(0.2))
			# Red X above head
			draw_line(Vector2(-3.0 * S, (by - 14.0) * S), Vector2( 3.0 * S, (by - 10.0) * S), GameData.C_RED, 1.5)
			draw_line(Vector2( 3.0 * S, (by - 14.0) * S), Vector2(-3.0 * S, (by - 10.0) * S), GameData.C_RED, 1.5)

		State.WORKING:
			# Arms forward (typing)
			draw_rect(Rect2(Vector2(-8.0 * S, (by - 0.5) * S), Vector2(3.0 * S, S)), col_body)
			draw_rect(Rect2(Vector2( 5.0 * S, (by - 0.5) * S), Vector2(3.0 * S, S)), col_body)
			# Cyan activity dot (blinking)
			if int(_t * 4.0) % 2 == 0:
				draw_circle(Vector2(0.0, (by - 13.0) * S), 2.0 * S, Color(GameData.C_CYAN, 0.85))

		State.THINKING:
			# Hand on chin
			draw_rect(Rect2(Vector2(-8.0 * S, (by - 1.0) * S), Vector2(3.0 * S, S)), col_body)
			draw_rect(Rect2(Vector2( 5.0 * S, (by - 4.0) * S), Vector2(3.0 * S, S)), col_body)
			# Thought bubble
			if int(_t * 2.0) % 2 == 0:
				draw_circle(Vector2(6.0 * S, (by - 12.0) * S), 1.5 * S, GameData.C_TEXT_SEC)
			draw_circle(Vector2(8.0 * S, (by - 15.0) * S), 2.5 * S, GameData.C_TEXT_SEC)

		State.IDLE, _:
			# Arms at sides
			draw_rect(Rect2(Vector2(-8.0 * S, (by + 1.0) * S), Vector2(3.0 * S, S)), col_body.darkened(0.1))
			draw_rect(Rect2(Vector2( 5.0 * S, (by + 1.0) * S), Vector2(3.0 * S, S)), col_body.darkened(0.1))

# ---------------------------------------------------------------------------
func _state_name(s: State) -> String:
	match s:
		State.IDLE:       return "idle"
		State.WORKING:    return "working"
		State.THINKING:   return "thinking"
		State.CELEBRATE:  return "celebrate"
		State.FRUSTRATED: return "frustrated"
		State.WALKING:    return "walking"
		State.SITTING:    return "sitting"
	return "idle"
