# Crimson — Development Instructions

Crimson is a **2D pixel-art game built on Godot 4** with heavy AI-assisted development.

All contributors (human and AI) must follow the requirements listed below.

---

## 1. Communication Language

- **Chinese-only conversations.** All chat replies, progress updates, explanations, decisions, and task summaries between the user and contributors (human or AI) must be in **Chinese**.
- **All files are English.** Every file in the repo — code, comments, file names, folder names, Markdown docs, agent definitions, experience files, configuration, commit messages, log content — must be written in **English**. Chinese is forbidden inside any file regardless of file type or location.
- **Proper nouns stay in English** in both conversation and files — project / module / library / tool names, file paths, identifiers, code symbols, command names, and technical terms without an established Chinese equivalent.

## 2. Code Language

- Gameplay and editor code is written in **GDScript** (Godot 4 syntax — `CharacterBody2D`, `await`, `@export`, `TileMapLayer`, etc. — never Godot 3 patterns like `KinematicBody2D` or `yield()`).
- Build / tooling / asset-pipeline scripts may be written in **Python** when shell scripting is insufficient.
- Do not introduce C# unless the user explicitly requests it.

## 3. Repository Layout

- Game source lives under `game/` (Godot project root: `game/project.godot`, scenes under `game/scenes/`, scripts under `game/scripts/`, resources under `game/assets/`).
- Asset-generation pipelines, build helpers, and developer tooling live under `tools/`.
- Generated artefacts, model files, large binaries, and caches must be git-ignored.
- Logs and any unavoidable temporary scripts live under `.temp/` (git-ignored, except `.temp/README.md`). Never write them at the repo root or inside `game/`.
- Do **not** create new files or folders at the repo root without an explicit instruction from the user.

## 4. Naming

- Use `_` only to join top-level identifier parts.
- Normalize internal `_` to `-` when embedding in larger identifiers.
- GDScript files, classes, and node names follow Godot 4 community conventions: `snake_case.gd` for files, `PascalCase` for classes and nodes, `snake_case` for variables and functions.
- Scene files (`.tscn`) and resource files (`.tres`) use `snake_case`.

## 5. Testing

- Unit tests use **gdUnit4**; tests live under `game/test/`.
- Every test file maps 1:1 to the script under test and asserts on real behaviour — no mocks, fakes, or synthetic stand-ins for engine APIs.
- Headless E2E playtests use Godot's `--headless` mode driven from `tools/playtest/`.
- Test only public API of a script or scene. Cross-scene tests belong at the closest common parent folder.

## 6. Asset Pipeline

- Generated assets (sprites, tilesets, music) must include a sibling `*.source.md` recording the prompt, tool, model version, and date used to produce them — required for Steam AI disclosure compliance and reproducibility.
- Original prompt / workflow files (e.g. ComfyUI JSON, Aseprite scripts, generation commands) live under `tools/asset_gen/`.
- Final game-ready assets go under `game/assets/`; do **not** commit raw intermediate generations.

## 7. Execution Entry Point

- Default play scene is set in `game/project.godot` (`application/run/main_scene`); changing the entry scene is a deliberate, reviewed action.
- For one-off developer scripts (e.g. asset regeneration, data conversion), add a function in `tools/cli.py` and invoke through `if __name__ == "__main__":` dispatch — do not scatter ad-hoc scripts.

## 8. Module / Folder Development

- Focus only on the target folder for the requested change — do not modify files outside it.
- If the requested change requires structural refactoring across folders, **stop and ask** the user before proceeding.

## 9. Git Workflow

- Do **not** run `git commit` or `git push` unless the user explicitly says "commit".
- All other work proceeds without committing.

## 10. AI Tooling

- Primary AI coding workflow: **Cursor** (or any LSP-capable editor) + **Claude Code** / **Copilot CLI** + a **Godot MCP server** for editor introspection.
- When generating GDScript, agents must default to Godot 4 idioms (training data is Godot-3-heavy; verify every API call against the running editor or LSP before committing).
- Agents must run gdUnit4 locally before declaring a code change complete.

## 11. Agent Experience Files

- Each agent has a single experience file at `.github/experience/{agent-name}.agent.md` recording lessons learned and skills.
- Domain knowledge from research / analysis tasks is organized **by aspect**, not by date, under a subfolder named after the knowledge domain — e.g. `.github/experience/godot/scene-tree.md`, `.github/experience/art-pipeline/pixellab.md`.
- Aspect filenames are lowercase kebab-case nouns describing the topic.
- Always **update the existing aspect file in place**; do **not** create new dated files (e.g. never `research-2026-06-03-*.md`). If no fitting aspect exists, add a new aspect file and link it from the domain's `README.md` index.
- Each aspect file ends with a `*Last updated: <date> — <one-line summary>.*` footer for traceability.
