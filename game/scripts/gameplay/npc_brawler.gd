extends Character
class_name NpcBrawler

# Aggressive-brawler AI. Parameters come from
# characters.json -> <id>.ai. Owned by gameplay-engineer.

var target: Character
var _ai_params: Dictionary = {}
var _reaction_left: float = 0.0
var _retreat_left: float = 0.0

func setup(id: String) -> void:
	super(id)
	var data: Dictionary = DataLoader.get_character(id)
	var ai: Variant = data.get("ai", {})
	_ai_params = ai if typeof(ai) == TYPE_DICTIONARY else {}

func _physics_process(delta: float) -> void:
	super(delta)
	if is_dead:
		return
	if target == null or target.is_dead:
		move_intent = 0.0
		return
	if _retreat_left > 0.0:
		_retreat_left -= delta
	if _reaction_left > 0.0:
		_reaction_left -= delta
		return
	_decide()

func _decide() -> void:
	var distance: float = target.global_position.x - global_position.x
	var abs_distance: float = absf(distance)
	var engage_range: float = float(_ai_params.get("engage_range_px", 70))
	var heal_hp_pct: float = float(_ai_params.get("heal_hp_threshold_pct", 0.35))
	var retreat_stamina_pct: float = float(_ai_params.get("retreat_on_low_stamina_pct", 0.20))
	var reaction: float = float(_ai_params.get("reaction_time_s", 0.25))
	var approach_factor: float = float(_ai_params.get("approach_speed_factor", 1.0))

	# Heal when low.
	if hp / hp_max < heal_hp_pct and can_cast("heal"):
		move_intent = 0.0
		try_cast("heal", func() -> Character: return target)
		_reaction_left = reaction
		return

	# Brief retreat if stamina gets low.
	if stamina / stamina_max < retreat_stamina_pct and _retreat_left <= 0.0:
		_retreat_left = 0.7
	if _retreat_left > 0.0:
		move_intent = -signf(distance)
		return

	# Within engagement range — try to punch toward the target.
	if abs_distance <= engage_range:
		move_intent = 0.0
		var swing_facing: int = int(signf(distance))
		if swing_facing == 0:
			swing_facing = 1
		var ability_id: String = "punch_right" if swing_facing > 0 else "punch_left"
		if can_cast(ability_id):
			try_cast(ability_id, func() -> Character: return target)
			_reaction_left = reaction * 0.5
		return

	# Otherwise approach.
	move_intent = signf(distance) * approach_factor
