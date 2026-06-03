# game/

The Godot project root. When Godot is installed and the engine project is
initialized, `project.godot` lives here.

## Subfolder Map

| Folder | Owner Agent(s) | Contents |
|---|---|---|
| `scenes/characters/` | gameplay-engineer | Per-character `.tscn` scenes that wire scripts + animations |
| `scenes/gameplay/` | gameplay-engineer | Arena, match flow, encounter scenes |
| `scenes/ui/` | ui-engineer | Menus, HUD, dialog scenes |
| `scripts/systems/` | systems-engineer | Save/load, event bus, audio, input, scene loader |
| `scripts/gameplay/` | gameplay-engineer | Player controller, NPC AI, ability scripts, combat resolution |
| `scripts/ui/` | ui-engineer | UI controller scripts |
| `assets/characters/{archetype}/` | prop-designer + character-animator | Reference art + animation sheets per character |
| `assets/items/` | prop-designer | Item / prop sprites |
| `assets/ui/` | ui-engineer (icons from prop-designer) | UI themes + icons |
| `assets/style-reference/` | character-archetype-designer (sourced) | Project palette + reference art board |
| `data/` | balance-designer (values) + systems-engineer (schemas) | JSON data tables; see `data/README.md` |
| `docs/design/` | designers | Character / gameplay / UI design documents |
| `test/` | engineering-programmer (harness) + each engineer (tests) | gdUnit4 test suites |

## Conventions

- GDScript only. Godot 4 idioms (`CharacterBody2D`, `await`, `@export`,
  `TileMapLayer`). Never Godot 3 patterns.
- Stat values are **never** hard-coded in scripts — read them from `data/`.
- Every generated asset under `assets/` carries a sibling `*.source.md`
  recording the prompt, tool, model version, and date used to produce it
  (per `.copilot/instructions.md` §6, required for Steam AI disclosure).
- Every non-trivial script gets a gdUnit4 test under the matching
  `test/{systems|gameplay|ui}/` subfolder.
