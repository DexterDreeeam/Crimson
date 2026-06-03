extends Node2D

# MVP orchestrator: input dispatch (joystick + gesture recognizer),
# match flow (intro freeze, timer, win check, restart), and HUD updates.
# Owned by systems-engineer (input dispatch) + gameplay-engineer (match flow).

const VIEWPORT_WIDTH: float = 800.0
const VIEWPORT_HEIGHT: float = 480.0
const SPLIT_X: float = VIEWPORT_WIDTH / 2.0

@onready var vermillion: PlayerController = $Vermillion
@onready var iron_shade: NpcBrawler = $IronShade
@onready var background: ColorRect = $Background
@onready var ground: ColorRect = $Ground
@onready var hud_player_hp: ProgressBar = $HUD/PlayerHPBar
@onready var hud_npc_hp: ProgressBar = $HUD/NpcHPBar
@onready var hud_player_stats: Label = $HUD/PlayerStats
@onready var hud_npc_stats: Label = $HUD/NpcStats
@onready var hud_timer: Label = $HUD/TimerLabel
@onready var hud_result: Label = $HUD/ResultLabel
@onready var hud_help: Label = $HUD/HelpLabel

var joystick_active: bool = false
var joystick_touch_id: int = -1
var joystick_origin: Vector2 = Vector2.ZERO
var joystick_current: Vector2 = Vector2.ZERO

var gesture_active: bool = false
var gesture_touch_id: int = -1
var gesture_start: Vector2 = Vector2.ZERO
var gesture_start_time: float = 0.0

var round_time_left: float = 90.0
var round_intro_left: float = 1.0
var match_over: bool = false

var min_swipe_distance: float = 80.0
var max_swipe_duration: float = 0.30
var axis_lock_ratio: float = 1.5
var min_swipe_velocity: float = 300.0
var joystick_deadzone: float = 18.0
var joystick_max_radius: float = 110.0
var gesture_mappings: Dictionary = {}

func _ready() -> void:
	var arena: Dictionary = DataLoader.combat.get("arena", {})
	var width: float = float(arena.get("width_px", 800))
	var ground_y: float = float(arena.get("ground_y_px", 380))
	var wall_padding: float = float(arena.get("wall_padding_px", 40))
	var spawn_distance: float = float(arena.get("spawn_distance_px", 280))

	background.size = Vector2(VIEWPORT_WIDTH, VIEWPORT_HEIGHT)
	ground.position = Vector2(0, ground_y)
	ground.size = Vector2(VIEWPORT_WIDTH, 4)

	vermillion.setup("vermillion")
	iron_shade.setup("iron_shade")
	vermillion.set_arena_bounds(wall_padding, width - wall_padding)
	iron_shade.set_arena_bounds(wall_padding, width - wall_padding)
	var mid_x: float = width / 2.0
	vermillion.position = Vector2(mid_x - spawn_distance / 2.0, ground_y)
	iron_shade.position = Vector2(mid_x + spawn_distance / 2.0, ground_y)
	vermillion.facing = 1
	iron_shade.facing = -1
	iron_shade.target = vermillion

	var round_cfg: Dictionary = DataLoader.combat.get("round", {})
	round_time_left = float(round_cfg.get("max_duration_s", 90.0))
	round_intro_left = float(round_cfg.get("intro_freeze_s", 1.0))

	var rec: Dictionary = DataLoader.gestures.get("gesture_recognizer", {})
	min_swipe_distance = float(rec.get("min_distance_px", 80))
	max_swipe_duration = float(rec.get("max_duration_s", 0.30))
	axis_lock_ratio = float(rec.get("axis_lock_ratio", 1.5))
	min_swipe_velocity = float(rec.get("min_velocity_px_s", 300))
	var jcfg: Dictionary = DataLoader.gestures.get("input_zones", {}).get("joystick", {})
	joystick_deadzone = float(jcfg.get("deadzone_px", 18))
	joystick_max_radius = float(jcfg.get("max_radius_px", 110))
	var maps: Variant = DataLoader.gestures.get("mappings", {})
	gesture_mappings = maps if typeof(maps) == TYPE_DICTIONARY else {}

	hud_player_hp.max_value = vermillion.hp_max
	hud_player_hp.value = vermillion.hp
	hud_npc_hp.max_value = iron_shade.hp_max
	hud_npc_hp.value = iron_shade.hp
	hud_result.visible = false
	hud_help.text = "Left half = drag to move    Right half: swipe < punch left   > punch right   ^ heal"

	vermillion.died.connect(_on_died.bind("Iron Shade"))
	iron_shade.died.connect(_on_died.bind("Vermillion"))

func _physics_process(delta: float) -> void:
	if round_intro_left > 0.0:
		round_intro_left -= delta
		vermillion.input_dir = 0.0
		iron_shade.move_intent = 0.0
		queue_redraw()
		return
	if match_over:
		vermillion.input_dir = 0.0
		iron_shade.move_intent = 0.0
		queue_redraw()
		return

	if joystick_active:
		var dv: Vector2 = joystick_current - joystick_origin
		var dist: float = dv.length()
		if dist < joystick_deadzone:
			vermillion.input_dir = 0.0
		else:
			var normalized: float = clamp(dist / joystick_max_radius, 0.0, 1.0)
			vermillion.input_dir = signf(dv.x) * normalized
	else:
		vermillion.input_dir = 0.0

	round_time_left = max(0.0, round_time_left - delta)
	hud_timer.text = "%05.1fs" % round_time_left
	if round_time_left <= 0.0 and not match_over:
		_resolve_timeout()

	hud_player_hp.value = vermillion.hp
	hud_npc_hp.value = iron_shade.hp
	hud_player_stats.text = "Vermillion\nSTM %3d/%-3d\nMP  %3d/%-3d" % [int(vermillion.stamina), int(vermillion.stamina_max), int(vermillion.mana), int(vermillion.mana_max)]
	hud_npc_stats.text = "Iron Shade\nSTM %3d/%-3d\nMP  %3d/%-3d" % [int(iron_shade.stamina), int(iron_shade.stamina_max), int(iron_shade.mana), int(iron_shade.mana_max)]

	queue_redraw()

func _draw() -> void:
	if joystick_active:
		draw_circle(joystick_origin, joystick_max_radius, Color(1, 1, 1, 0.10))
		draw_arc(joystick_origin, joystick_max_radius, 0.0, TAU, 64, Color(1, 1, 1, 0.35), 2.0)
		draw_circle(joystick_current, 20.0, Color(0.86, 0.08, 0.24, 0.55))

func _input(event: InputEvent) -> void:
	if match_over:
		if (event is InputEventScreenTouch and event.pressed) or (event is InputEventMouseButton and event.pressed):
			get_tree().reload_current_scene()
		return
	if round_intro_left > 0.0:
		return

	if event is InputEventScreenTouch:
		var pos: Vector2 = event.position
		if event.pressed:
			if pos.x < SPLIT_X and not joystick_active:
				joystick_active = true
				joystick_touch_id = event.index
				joystick_origin = pos
				joystick_current = pos
			elif pos.x >= SPLIT_X and not gesture_active:
				gesture_active = true
				gesture_touch_id = event.index
				gesture_start = pos
				gesture_start_time = float(Time.get_ticks_msec()) / 1000.0
		else:
			if event.index == joystick_touch_id:
				joystick_active = false
				joystick_touch_id = -1
				vermillion.input_dir = 0.0
			elif event.index == gesture_touch_id:
				_finish_gesture(pos)
				gesture_active = false
				gesture_touch_id = -1
	elif event is InputEventScreenDrag:
		if event.index == joystick_touch_id:
			joystick_current = event.position

func _finish_gesture(end_pos: Vector2) -> void:
	var dv: Vector2 = end_pos - gesture_start
	var dist: float = dv.length()
	var dur: float = float(Time.get_ticks_msec()) / 1000.0 - gesture_start_time
	if dur <= 0.001:
		return
	var velocity: float = dist / dur
	if dist < min_swipe_distance or dur > max_swipe_duration or velocity < min_swipe_velocity:
		vermillion.cancel_channel()
		return
	var ax: float = absf(dv.x)
	var ay: float = absf(dv.y)
	var direction: String = ""
	if ax > ay * axis_lock_ratio:
		direction = "swipe_right" if dv.x > 0 else "swipe_left"
	elif ay > ax * axis_lock_ratio:
		direction = "swipe_down" if dv.y > 0 else "swipe_up"
	else:
		return
	var ability_id_v: Variant = gesture_mappings.get(direction, null)
	if typeof(ability_id_v) != TYPE_STRING:
		return
	vermillion.try_cast(String(ability_id_v), func() -> Character: return iron_shade)

func _on_died(winner_name: String) -> void:
	if match_over:
		return
	match_over = true
	hud_result.text = "%s WINS\n\nTap to restart" % winner_name
	hud_result.visible = true

func _resolve_timeout() -> void:
	if match_over:
		return
	match_over = true
	var p_pct: float = vermillion.hp / vermillion.hp_max
	var n_pct: float = iron_shade.hp / iron_shade.hp_max
	var winner: String = "Draw"
	if p_pct > n_pct:
		winner = "Vermillion"
	elif n_pct > p_pct:
		winner = "Iron Shade"
	hud_result.text = "%s WINS (timeout)\n\nTap to restart" % winner
	hud_result.visible = true
