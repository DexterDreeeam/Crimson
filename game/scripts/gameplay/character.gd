extends Node2D
class_name Character

# Base class for both player and NPC. Renders as Sprite2D (single static),
# AnimatedSprite2D (multi-frame from animations.json), or fallback ColorRect.
# On top of whichever visual was created, a puppet-animation layer applies
# state-driven transforms (idle bob, walk bounce, punch lunge, hurt shake,
# heal sway) so the game feels alive even with single static sprites.
# Owned by gameplay-engineer.

signal stats_changed
signal died

@export var body_color: Color = Color(0.86, 0.08, 0.24)
@export var body_size: Vector2 = Vector2(24, 32)
@export_file("*.png") var sprite_texture_path: String = ""

var character_id: String = ""
var display_name: String = ""

var hp: float = 100.0
var hp_max: float = 100.0
var atk: int = 10
var defense: int = 5
var move_speed: float = 200.0
var stamina: float = 100.0
var stamina_max: float = 100.0
var stamina_regen: float = 20.0
var mana: float = 50.0
var mana_max: float = 50.0
var mana_regen: float = 3.0

var cooldowns: Dictionary = {}
var facing: int = 1
var hitstun_left: float = 0.0
var knockback_velocity: float = 0.0
var is_dead: bool = false
var is_channeling: bool = false
var channel_ability_id: String = ""
var channel_left: float = 0.0
var move_intent: float = 0.0

var _visual: CanvasItem = null
var _visual_baseline_pos: Vector2 = Vector2.ZERO
var _arena_min_x: float = 0.0
var _arena_max_x: float = 800.0
var _knockback_decay: float = 6.0

# Animation / state layer.
var _state: String = "idle"
var _anim_time: float = 0.0
var _action_left: float = 0.0
var _action_duration: float = 0.25
var _actual_move_speed: float = 0.0

func setup(id: String) -> void:
	character_id = id
	var data: Dictionary = DataLoader.get_character(id)
	display_name = String(data.get("display_name", id))
	var stats: Dictionary = data.get("stats", {})
	hp_max = float(stats.get("hp", 100))
	hp = hp_max
	atk = int(stats.get("atk", 10))
	defense = int(stats.get("def", 5))
	move_speed = float(stats.get("move_speed_px_s", 200))
	stamina_max = float(stats.get("stamina_max", 100))
	stamina = stamina_max
	stamina_regen = float(stats.get("stamina_regen_per_s", 20))
	mana_max = float(stats.get("mana_max", 50))
	mana = mana_max
	mana_regen = float(stats.get("mana_regen_per_s", 3))
	_knockback_decay = float(DataLoader.combat.get("physics", {}).get("knockback_decay", 6.0))
	_try_upgrade_to_animated_sprite(id)
	stats_changed.emit()

func _ready() -> void:
	# Default visual: either a single-frame Sprite2D (if sprite_texture_path set)
	# or a fallback ColorRect. setup() may later upgrade this to an
	# AnimatedSprite2D if animations.json exists for this character.
	if sprite_texture_path != "" and ResourceLoader.exists(sprite_texture_path):
		var tex: Texture2D = load(sprite_texture_path) as Texture2D
		if tex != null:
			var spr := Sprite2D.new()
			spr.texture = tex
			spr.centered = true
			spr.position = Vector2(0, -float(tex.get_height()) / 2.0)
			spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			add_child(spr)
			_visual = spr
			_visual_baseline_pos = spr.position
			return
	var rect := ColorRect.new()
	rect.color = body_color
	rect.size = body_size
	rect.position = -Vector2(body_size.x / 2.0, body_size.y)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rect)
	_visual = rect
	_visual_baseline_pos = rect.position

func _try_upgrade_to_animated_sprite(id: String) -> void:
	var anim_cfg_path: String = "res://assets/characters/%s/animations.json" % id
	if not ResourceLoader.exists(anim_cfg_path):
		return
	var f := FileAccess.open(anim_cfg_path, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var cfg: Dictionary = parsed
	var frames := SpriteFrames.new()
	var first_height: int = 0
	var added := 0
	for raw_name in cfg.keys():
		var anim_name := String(raw_name)
		if anim_name.begins_with("_"):
			continue
		var entry: Variant = cfg[raw_name]
		if typeof(entry) != TYPE_DICTIONARY:
			continue
		var entry_d: Dictionary = entry
		var sheet_path: String = String(entry_d.get("sheet", ""))
		if sheet_path == "" or not ResourceLoader.exists(sheet_path):
			continue
		var sheet: Texture2D = load(sheet_path) as Texture2D
		if sheet == null:
			continue
		var frame_count: int = maxi(1, int(entry_d.get("frames", 1)))
		var fps_v: float = float(entry_d.get("fps", 4.0))
		var loop: bool = bool(entry_d.get("loop", true))
		var frame_w: int = sheet.get_width() / frame_count
		var frame_h: int = sheet.get_height()
		if first_height == 0:
			first_height = frame_h
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, fps_v)
		frames.set_animation_loop(anim_name, loop)
		for i in range(frame_count):
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2(i * frame_w, 0, frame_w, frame_h)
			frames.add_frame(anim_name, atlas)
		added += 1
	if added == 0:
		return
	# Replace the existing visual.
	if _visual:
		_visual.queue_free()
	var asprite := AnimatedSprite2D.new()
	asprite.sprite_frames = frames
	asprite.centered = true
	asprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	asprite.position = Vector2(0, -float(first_height) / 2.0)
	add_child(asprite)
	_visual = asprite
	_visual_baseline_pos = asprite.position
	if frames.has_animation("idle"):
		asprite.play("idle")
	print("[Character] %s: AnimatedSprite2D with %d animations" % [id, added])

func set_arena_bounds(min_x: float, max_x: float) -> void:
	_arena_min_x = min_x
	_arena_max_x = max_x

func _physics_process(delta: float) -> void:
	_anim_time += delta
	if _action_left > 0.0:
		_action_left = max(0.0, _action_left - delta)
	if is_dead:
		_apply_puppet()
		return
	stamina = min(stamina_max, stamina + stamina_regen * delta)
	mana = min(mana_max, mana + mana_regen * delta)
	for id in cooldowns.keys():
		cooldowns[id] = max(0.0, float(cooldowns[id]) - delta)
	if hitstun_left > 0.0:
		hitstun_left = max(0.0, hitstun_left - delta)
	if absf(knockback_velocity) > 0.5:
		var s: float = signf(knockback_velocity)
		knockback_velocity -= s * _knockback_decay * 60.0 * delta
		if signf(knockback_velocity) != s:
			knockback_velocity = 0.0
	else:
		knockback_velocity = 0.0
	if is_channeling:
		channel_left -= delta
		if channel_left <= 0.0:
			_finish_channel()
	var move_input: float = move_intent if (hitstun_left == 0.0 and not is_channeling) else 0.0
	_actual_move_speed = move_input * move_speed
	var velocity_x: float = _actual_move_speed + knockback_velocity
	position.x += velocity_x * delta
	position.x = clamp(position.x, _arena_min_x, _arena_max_x)
	if move_input > 0.05:
		facing = 1
	elif move_input < -0.05:
		facing = -1
	_apply_facing()
	_update_state_and_animation()
	_apply_puppet()
	stats_changed.emit()

func _apply_facing() -> void:
	if _visual is Sprite2D:
		(_visual as Sprite2D).flip_h = (facing < 0)
	elif _visual is AnimatedSprite2D:
		(_visual as AnimatedSprite2D).flip_h = (facing < 0)

func _derive_state() -> String:
	if is_dead:
		return "death"
	if hitstun_left > 0.0:
		return "hurt"
	if is_channeling:
		return "heal"
	if _action_left > 0.0:
		return "punch"
	if absf(_actual_move_speed) > 5.0:
		return "walk"
	return "idle"

func _update_state_and_animation() -> void:
	var new_state: String = _derive_state()
	if new_state == _state:
		return
	_state = new_state
	if _visual is AnimatedSprite2D:
		var asp: AnimatedSprite2D = _visual as AnimatedSprite2D
		var pick: String = new_state
		if asp.sprite_frames == null or not asp.sprite_frames.has_animation(pick):
			pick = "idle"
		if asp.sprite_frames and asp.sprite_frames.has_animation(pick):
			asp.play(pick)

func _apply_puppet() -> void:
	if _visual == null:
		return
	var offset: Vector2 = Vector2.ZERO
	var scale_y: float = 1.0
	match _state:
		"idle":
			offset.y = sin(_anim_time * 3.0) * 1.0
		"walk":
			offset.y = -absf(sin(_anim_time * 10.0)) * 2.0
		"punch":
			var dur: float = maxf(_action_duration, 0.001)
			var fraction: float = clamp(1.0 - (_action_left / dur), 0.0, 1.0)
			var curve: float = sin(fraction * PI)
			offset.x = float(facing) * 4.0 * curve
			scale_y = 1.0 + 0.08 * curve
		"heal":
			offset.y = sin(_anim_time * 6.0) * 0.5
		"hurt":
			offset.x = (randf() - 0.5) * 2.0
		"death":
			pass
	_visual.position = _visual_baseline_pos + offset
	_visual.scale = Vector2(1.0, scale_y)

func can_cast(ability_id: String) -> bool:
	if is_dead or hitstun_left > 0.0 or is_channeling:
		return false
	var cd: float = float(cooldowns.get(ability_id, 0.0))
	if cd > 0.0:
		return false
	var a: Dictionary = DataLoader.get_merged_ability(character_id, ability_id)
	if stamina < float(a.get("stamina_cost", 0)):
		return false
	if mana < float(a.get("mana_cost", 0)):
		return false
	return true

func try_cast(ability_id: String, target_lookup: Callable) -> bool:
	if not can_cast(ability_id):
		return false
	var a: Dictionary = DataLoader.get_merged_ability(character_id, ability_id)
	stamina -= float(a.get("stamina_cost", 0))
	mana -= float(a.get("mana_cost", 0))
	cooldowns[ability_id] = float(a.get("cooldown_s", 1.0))
	var kind: String = String(a.get("kind", "melee"))
	if kind == "melee":
		var swing_facing: int = 1 if String(a.get("facing", "right")) == "right" else -1
		facing = swing_facing
		_apply_facing()
		_action_duration = 0.25
		_action_left = _action_duration
		_flash_punch()
		await get_tree().create_timer(0.10).timeout
		if is_dead:
			return true
		var target: Character = target_lookup.call() as Character
		if target == null or target.is_dead:
			return true
		var range_px: float = float(a.get("range_px", 60))
		var damage_mult: float = float(a.get("damage_mult", 1.0))
		var hitstun: float = float(a.get("hitstun_s", 0.15))
		var knockback: float = float(a.get("knockback_px", 12))
		var dx: float = target.global_position.x - global_position.x
		var dir_to_target: float = signf(dx)
		if absf(dx) <= range_px and dir_to_target == float(swing_facing):
			var dmg: int = maxi(1, int(round(float(atk) * damage_mult - float(target.defense))))
			target.take_hit(dmg, float(swing_facing) * knockback, hitstun)
	elif kind == "self_heal":
		is_channeling = true
		channel_ability_id = ability_id
		channel_left = float(a.get("channel_s", 0.5))
		_flash_heal_start()
	return true

func _finish_channel() -> void:
	var a: Dictionary = DataLoader.get_merged_ability(character_id, channel_ability_id)
	if String(a.get("kind", "")) == "self_heal":
		hp = min(hp_max, hp + float(a.get("amount", 20)))
	is_channeling = false
	channel_ability_id = ""
	channel_left = 0.0
	stats_changed.emit()

func cancel_channel() -> void:
	if not is_channeling:
		return
	is_channeling = false
	channel_ability_id = ""
	channel_left = 0.0

func take_hit(damage: int, knockback_px: float, hitstun_s: float) -> void:
	if is_dead:
		return
	hp = max(0.0, hp - float(damage))
	knockback_velocity = knockback_px * 8.0
	hitstun_left = max(hitstun_left, hitstun_s)
	if is_channeling:
		cancel_channel()
	_flash_hit()
	stats_changed.emit()
	if hp <= 0.0 and not is_dead:
		is_dead = true
		died.emit()
		if _visual:
			_visual.modulate = Color(0.4, 0.4, 0.4, 1.0)

func _flash_punch() -> void:
	if _visual == null:
		return
	_visual.modulate = Color(1.4, 1.4, 1.4, 1.0)
	var tw := create_tween()
	tw.tween_property(_visual, "modulate", Color(1, 1, 1, 1), 0.15)

func _flash_hit() -> void:
	if _visual == null:
		return
	_visual.modulate = Color(2.5, 1.5, 1.5, 1.0)
	var tw := create_tween()
	tw.tween_property(_visual, "modulate", Color(1, 1, 1, 1), 0.20)

func _flash_heal_start() -> void:
	if _visual == null:
		return
	_visual.modulate = Color(0.6, 1.5, 0.7, 1.0)
	var tw := create_tween()
	tw.tween_property(_visual, "modulate", Color(1, 1, 1, 1), channel_left)
