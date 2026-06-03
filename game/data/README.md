# game/data/

All numerical balance lives here as JSON data tables. The `balance-designer`
agent edits **values** in these files; the `systems-engineer` /
`gameplay-engineer` agents own the **schemas** and the loader code that
parses them.

## File Index

| File | Owns | Consumed by |
|---|---|---|
| `characters.json` | Per-character base stats, ability overrides, AI tuning | Player controller, NPC AI, character spawner |
| `abilities.json` | Ability templates (kind, cooldown, cost, hitbox params, damage formula) | Combat resolution, gesture-to-action dispatcher |
| `gestures.json` | Touch input zones + gesture-recognition thresholds + gesture → ability mappings | Input system (right-side recognizer) |
| `combat.json` | Arena dimensions, global combat formulas, round rules, win conditions | Match flow, damage resolution, round timer |

## Format Choice — JSON for Now

JSON over `.tres` so any agent (including non-Godot tools) can parse and
diff cleanly. Once `systems-engineer` defines first-class Godot `Resource`
schemas, we can migrate the loader to read JSON into typed Resources at
boot. The on-disk format may evolve to `.tres` later — the data shape will
stay backward-compatible.

## Tuning Conventions

- `balance-designer` edits **values only** — never adds new fields without
  asking `systems-engineer` to extend the schema.
- Every value change is accompanied by a one-line reason in the relevant
  doc or in the file's `_meta.notes` field.
- Whenever possible, change one axis at a time so playtest deltas are
  attributable.

## Schemas (summary)

### `characters.json`
```jsonc
{
  "<char_id>": {
    "display_name": "...",
    "role": "player" | "npc_enemy" | "npc_ally",
    "stats":             { "hp": Int, "atk": Int, "def": Int,
                            "move_speed_px_s": Int,
                            "stamina_max": Int, "stamina_regen_per_s": Number,
                            "mana_max": Int, "mana_regen_per_s": Number },
    "ability_overrides": { "<ability_id>": { ...partial override... } },
    "ai":                { "kind": String, ...kind-specific params... }   // only for NPCs
  }
}
```

### `abilities.json`
```jsonc
{
  "<ability_id>": {
    "kind": "melee" | "self_heal" | ...,
    "facing":       "left" | "right" | "self",    // melee only
    "range_px":     Int,                          // melee only
    "damage_mult":  Number,                       // melee only; final dmg = max(1, atk * mult - def)
    "hitstun_s":    Number,                       // melee only
    "knockback_px": Int,                          // melee only
    "amount":       Int,                          // self_heal only
    "channel_s":    Number,                       // self_heal only; interruptible if true
    "interruptible": Bool,                        // self_heal only
    "cooldown_s":   Number,
    "stamina_cost": Int,                          // 0 for non-stamina abilities
    "mana_cost":    Int                           // 0 for non-mana abilities
  }
}
```

### `gestures.json`
```jsonc
{
  "input_zones":         { "joystick": {...}, "gestures": {...} },
  "gesture_recognizer":  { "min_distance_px": Int, "max_duration_s": Number, "axis_lock_ratio": Number },
  "mappings":            { "swipe_up": "<ability_id>", "swipe_left": "<ability_id>", "swipe_right": "<ability_id>" }
}
```

### `combat.json`
```jsonc
{
  "arena":          { "width_px": Int, "ground_y_px": Int, "wall_padding_px": Int },
  "physics":        { ... },
  "damage_formula": "string description for humans; the engine implements this",
  "round":          { "max_duration_s": Number, "win_on_timeout": "higher_hp_pct" | ... },
  "win_conditions": [ { "kind": "first_to_zero_hp" }, ... ]
}
```
