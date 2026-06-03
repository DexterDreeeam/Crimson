# Iron Shade — Sprite Spec

Reference doc for `prop-designer` (initial reference art) and
`character-animator` (animation frames). Design intent lives in
[`game/docs/design/characters/iron_shade.md`](../../../docs/design/characters/iron_shade.md).

## Style Anchors

| Param | Value |
|---|---|
| Final pixel height | ~32 px (4 px taller than Vermillion) |
| Pixel-art zoom in game | 4× |
| Palette focus | iron grey / charcoal armor, muted-red bandana, black eye mask, deep brown belt + gloves |
| Filter mode | Nearest (no anti-alias) |
| Pivot | Bottom-center of feet bounding box |
| Shoulder width | Visibly broader than Vermillion at the same zoom level |

## Required Animations

| Animation ID | Frames | FPS | Notes |
|---|---|---|---|
| `idle`        | 4    | 3   | Heavy breathing; both feet planted; very slow. |
| `walk`        | 6    | 8   | Slower cadence than Vermillion; never both feet off ground. |
| `punch_left`  | 7    | 12  | Bigger wind-up (1–3) → active (4–5) → recovery (6–7). Slower and more committed than Vermillion. |
| `punch_right` | 7    | 12  | Mirror of `punch_left`. |
| `heal`        | 10   | 10  | Longer channel pose; clear visual telegraph (e.g. glowing bandana). |
| `hurt`        | 3    | 18  | Recoil with less knockback than Vermillion visually. |
| `death`       | 8    | 10  | Heavier collapse; lingers a frame on knees before falling. |

## Files Expected

Same layout as Vermillion. Each animation as a horizontal PNG sprite
sheet under `game/assets/characters/iron_shade/animations/{animation_id}/sheet.png`
plus mandatory sibling `sheet.source.md`.

## Reference Pose (to be supplied first)

Single idle-frame reference (`reference/idle_frame_0.png`) plus a side
profile (`reference/side_profile.png`) — produced by `prop-designer`
before any animations are generated.

## Silhouette Test

Place Iron Shade and Vermillion at the same scale side-by-side; the
silhouette difference must be readable at game zoom (4×) within the
first 0.5 seconds of viewing. If a playtester confuses the two during
QA, escalate to `prop-designer` and `character-archetype-designer` to
revisit the silhouette intent.
