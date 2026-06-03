# tools/

Developer-side tooling owned by `engineering-programmer`.

Expected future contents:

- `cli.py` — single Python entrypoint for one-off developer scripts
  (asset regeneration, data conversion). Per `.copilot/instructions.md`
  §7, all developer scripts dispatch from here.
- `asset_gen/` — asset-generation pipelines: PixelLab API wrappers,
  ComfyUI workflow JSON, Aseprite scripts, composable sprite builder.
- `playtest/` — Godot headless playtest harness driven from Python.
- `mcp/` — Godot MCP server configuration files (recommended:
  `Coding-Solo/godot-mcp`).

The folder is empty for now — populate as concrete tooling needs emerge.
