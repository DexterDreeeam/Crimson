# tools/asset_gen/

Asset-generation pipelines and helpers. Owned by `engineering-programmer`
for the harness; `prop-designer` and `character-animator` own the prompts
and spec files.

---

## What's here today

| File | Status | Purpose |
|---|---|---|
| `build_chars.py` | active | Composable ASCII sprite builder — fast, deterministic, low-quality placeholders. Useful while iterating gameplay; **not for shipping art**. |
| `import_sprite.py` | active | Universal validator + importer: take any PNG (from any external tool) → drop it into `game/assets/characters/<id>/<action>/sheet.png` + auto-write the mandatory `.source.md`. |
| `pixellab_client.py` | **planned** | PixelLab.ai API client. Awaiting user tool decision (see below). |
| `retrodiffusion_client.py` | planned | RetroDiffusion API client. Awaiting decision. |
| `comfyui_pixel_workflow.json` | planned | Local ComfyUI workflow for pixel art. Awaiting decision. |

---

## Animation pipeline (already wired)

`character.gd` looks for a per-character `animations.json` at
`game/assets/characters/<id>/animations.json`. If present, it builds an
`AnimatedSprite2D` + `SpriteFrames` resource on the fly:

```jsonc
{
  "idle":  { "sheet": "res://.../idle/sheet.png",  "frames": 1, "fps": 4,  "loop": true },
  "walk":  { "sheet": "res://.../walk/sheet.png",  "frames": 6, "fps": 10, "loop": true },
  "punch": { "sheet": "res://.../punch/sheet.png", "frames": 5, "fps": 15, "loop": false },
  "heal":  { "sheet": "res://.../heal/sheet.png",  "frames": 4, "fps": 12, "loop": true },
  "hurt":  { "sheet": "res://.../hurt/sheet.png",  "frames": 3, "fps": 20, "loop": false },
  "death": { "sheet": "res://.../death/sheet.png", "frames": 6, "fps": 12, "loop": false }
}
```

Missing sheets are silently skipped — `Character._update_state_and_animation`
falls back to the `"idle"` animation, then to single-frame `Sprite2D`,
then to `ColorRect`. So you can populate animations one action at a time.

A **puppet-animation layer** runs on top of whichever visual exists,
adding state-driven transforms (idle bob, walk bounce, punch lunge,
hurt shake, heal sway) so the game feels alive even with a single
static frame.

---

## Workflow — adding a new animation

1. Get the frames (PixelLab.ai animation feature, or hand-drawn in
   Aseprite, or composed via your tool of choice).
2. If you have separate frame PNGs:
   ```shell
   python tools/asset_gen/compose_sheet.py \\
       --char vermillion --action walk \\
       --frames f0.png f1.png f2.png f3.png \\
       --fps 10 --tool PixelLab.ai
   ```
3. If you already have a packed sheet PNG:
   ```shell
   python tools/asset_gen/import_sprite.py \\
       --char vermillion --action walk \\
       --src walk_sheet.png --frame-count 4 --fps 10
   ```
4. Update `game/assets/characters/<id>/animations.json` so the matching
   `frames` count reflects what you imported.
5. Re-open Godot — `AnimatedSprite2D` rebuilds at startup.

---

## Tool comparison — pick one

The hand-coded `build_chars.py` caps at hobbyist quality. Real Stardew-/
Brawl-Stars-tier sprites need either an artist or a trained model.

### A. Cloud SaaS (no GPU needed)

| Tool | Site | Price | Pixel-art specialty | Notes |
|---|---|---|---|---|
| **PixelLab.ai** ⭐ | https://pixellab.ai | Free 40 / $12 / $50 / mo | ★★★★★ | Industry leader. Animation tools. REST API + MCP server. |
| **Retro Diffusion** | https://retrodiffusion.ai | $5 – $20 / mo | ★★★★ | Stable-Diffusion fine-tune dedicated to pixel art. API. |
| **Scenario.com** | https://scenario.com | $30 + / mo | ★★★★ (★★★★★ if trained) | Train a LoRA on your art style. 15k+ studios. |
| **Layer.ai** | https://layer.ai | Contact | ★★★★ | Game-asset SaaS. |

### B. Local (free, needs GPU)

- **ComfyUI** + a pixel-art SD model — e.g. `PublicPrompts/All-In-One-Pixel-Model` or a custom LoRA.
- Free, but needs ~6 GB VRAM and ~10 GB of model downloads.

### C. Manual / hybrid

- **Aseprite** ($20 one-time) — industry-standard manual pixel art editor.
  Best used to clean up AI-generated initial frames.
- **Piskel / Pixilart** — free, web-based, manual.

---

## Recommended workflows

### Workflow 1 — "PixelLab + Aseprite cleanup" (recommended)

```
PixelLab.ai (web or API)  ──► raw PNG
        │
        ▼
Aseprite manual cleanup (optional)  ──► final PNG
        │
        ▼
python tools/asset_gen/import_sprite.py \
    --char vermillion --action idle --src path/to/sheet.png
        │
        ▼
game/assets/characters/vermillion/idle/sheet.png + sheet.png.source.md
```

### Workflow 2 — "Fully automated" (after a tool is chosen)

```
python tools/asset_gen/pixellab_generate.py \
    --char vermillion --action idle
    (reads prompt + size from sprite-spec.md, calls PixelLab API,
     saves PNG + source.md in one shot)
```

### Workflow 3 — "Local ComfyUI"

```
ComfyUI server (localhost:8188)
    + workflow JSON from tools/asset_gen/comfyui_pixel_workflow.json
    + prompt from sprite-spec.md
        │
        ▼
python tools/asset_gen/comfyui_generate.py --char vermillion --action idle
        │
        ▼
imports as Workflow 1
```

---

## Steam AI disclosure compliance

Per `.copilot/instructions.md` §6, every asset under `game/assets/` must
carry a sibling `.source.md` recording the prompt, tool, model version,
and date. `import_sprite.py` writes this automatically when you specify
the `--prompt`, `--tool`, and `--model` flags. Don't skip it.

---

## Why not ChatGPT / Gemini / DALL·E for pixel art?

General image models produce "pixel-like" images (blurry, anti-aliased,
inconsistent palette) that look pixel-art at thumbnail size but break at
1× zoom because individual pixels are not crisp. Use dedicated pixel-art
models (PixelLab, Retro Diffusion, pixel-art LoRAs) for ship-quality
work. The hand-coded `build_chars.py` is also acceptable for greyboxing
even though it's coarse.
