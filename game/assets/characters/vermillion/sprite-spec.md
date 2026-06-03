# Vermillion — Sprite Spec

Reference doc for `prop-designer` (initial reference art) and
`character-animator` (animation frames). Design intent lives in
[`game/docs/design/characters/vermillion.md`](../../../docs/design/characters/vermillion.md).

## Style Anchors

| Param | Value |
|---|---|
| Final pixel height | ~28 px |
| Pixel-art zoom in game | 4× (so render at 1× and let the camera scale) |
| Palette focus | vermillion / crimson robe, pale skin, black sash, neutral grey wraps |
| Filter mode | Nearest (no anti-alias) |
| Pivot | Bottom-center of feet bounding box |

## Required Animations

| Animation ID | Frames | FPS | Notes |
|---|---|---|---|
| `idle`        | 4–6  | 4   | Slight bounce; left-foot lead. |
| `walk`        | 6–8  | 10  | Loops; both feet leave the ground briefly. |
| `punch_left`  | 6    | 15  | Wind-up (1–2) → active hit (3–5, marked in `abilities.json.hit_active_frames`) → recovery (6). |
| `punch_right` | 6    | 15  | Mirror of `punch_left`. |
| `heal`        | 8    | 12  | Channel pose; loops while `channel_s` is active; non-interruptible visually means it freezes mid-frame on cancel. |
| `hurt`        | 3    | 20  | Snap-back recoil; one-shot. |
| `death`       | 6    | 12  | Collapse to ground; final frame stays on screen until outro_freeze ends. |

## Files Expected

Each animation as a horizontal PNG sprite sheet under
`game/assets/characters/vermillion/animations/{animation_id}/sheet.png`,
plus a sibling `sheet.source.md` recording:

```
- prompt:        "<the exact prompt used>"
- tool:          "<PixelLab | ComfyUI | Aseprite | composite_builder>"
- model:         "<model name + version, or N/A>"
- date:          "YYYY-MM-DD"
- frame_count:   <int>
- frame_size_px: <w>x<h>
- fps:           <int>
- notes:         "<any cleanup steps performed in Aseprite>"
```

This `.source.md` is **mandatory** per `.copilot/instructions.md` §6
(Steam AI disclosure compliance + reproducibility).

## Reference Pose (to be supplied first)

A single idle-frame reference (`reference/idle_frame_0.png`) plus a side
profile (`reference/side_profile.png`) — produced by `prop-designer`
before any animations are generated. `character-animator` should refuse
to start animation work until both reference frames exist and have a
sibling `.source.md`.
