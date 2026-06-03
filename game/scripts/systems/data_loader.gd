extends Node

# Autoload singleton. Loads all JSON data tables once at startup.
# Owned by systems-engineer (schema); values owned by balance-designer.

var characters: Dictionary = {}
var abilities: Dictionary = {}
var gestures: Dictionary = {}
var combat: Dictionary = {}

func _ready() -> void:
	characters = _load_json("res://data/characters.json")
	abilities = _load_json("res://data/abilities.json")
	gestures = _load_json("res://data/gestures.json")
	combat = _load_json("res://data/combat.json")
	var char_count: int = characters.size() - (1 if characters.has("_meta") else 0)
	var ab_count: int = abilities.size() - (1 if abilities.has("_meta") else 0)
	print("[DataLoader] Loaded %d characters, %d abilities" % [char_count, ab_count])

func _load_json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("[DataLoader] Cannot open %s" % path)
		return {}
	var text := f.get_as_text()
	var result: Variant = JSON.parse_string(text)
	if typeof(result) != TYPE_DICTIONARY:
		push_error("[DataLoader] JSON parse failed for %s" % path)
		return {}
	return result

func get_character(id: String) -> Dictionary:
	var v: Variant = characters.get(id, {})
	return v if typeof(v) == TYPE_DICTIONARY else {}

func get_ability(id: String) -> Dictionary:
	var v: Variant = abilities.get(id, {})
	return v if typeof(v) == TYPE_DICTIONARY else {}

# Merge an ability template with a character's per-ability overrides.
func get_merged_ability(char_id: String, ability_id: String) -> Dictionary:
	var base: Dictionary = get_ability(ability_id).duplicate(true)
	var char_data: Dictionary = get_character(char_id)
	var overrides_root: Variant = char_data.get("ability_overrides", {})
	if typeof(overrides_root) != TYPE_DICTIONARY:
		return base
	var overrides: Variant = overrides_root.get(ability_id, {})
	if typeof(overrides) != TYPE_DICTIONARY:
		return base
	for k in overrides:
		base[k] = overrides[k]
	return base
