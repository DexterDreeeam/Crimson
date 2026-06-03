# game/scripts/

GDScript code only. Owned by three engineering agents — strict boundary.

## Folder Ownership

| Folder | Owner | What lives here |
|---|---|---|
| `systems/` | `systems-engineer` | Save / load, event bus, audio manager, scene loader, multi-touch input dispatcher, gesture recognizer, autoloads. Foundational code other gameplay relies on. |
| `gameplay/` | `gameplay-engineer` | Player controller, NPC AI (`aggressive_brawler`), ability execution, combat resolution, match flow. Game-specific behaviour. |
| `ui/` | `ui-engineer` | Menus, HUD (HP / stamina / mana / cast bar), result screen, joystick widget rendering. |

## Cross-Folder Rules

- `gameplay/` reads stat values from `game/data/` — never hard-codes.
- `gameplay/` and `ui/` communicate **only** through the event bus
  defined in `systems/`. No direct cross-folder `get_node` reaches.
- `systems/` defines schemas; `balance-designer` fills the values into
  `game/data/`.
- Every non-trivial script gets a paired gdUnit4 test under the matching
  `game/test/{systems|gameplay|ui}/` folder.

## Godot 4 Defaults (do not regress)

- `CharacterBody2D` not `KinematicBody2D`.
- `await` not `yield()`.
- `@export` not `export`.
- `TileMapLayer` not `TileMap`.
- Verify every Godot API call against the running editor / LSP before
  committing — LLM training data skews Godot-3-heavy.
