# Gesture Input — Touch-Screen Control Scheme

## Player Experience Target

> The player should never look at a button. The left thumb moves the
> character with **continuous analog control**; the right thumb fires
> abilities with **directional flicks** that feel like *throwing* the
> motion at the opponent.

## Screen Layout

```
┌─────────────────────────┬─────────────────────────┐
│                         │                         │
│      LEFT HALF          │      RIGHT HALF         │
│                         │                         │
│   ╭───────────╮         │      ↑                  │
│   │  joystick │         │   ←  ·  →   = punches   │
│   ╰───────────╯         │      ↓                  │
│                         │                         │
│   movement (analog)     │   skills (gestures)     │
│                         │                         │
└─────────────────────────┴─────────────────────────┘
```

## Left Half — Virtual Joystick

Configured in `game/data/gestures.json` → `input_zones.joystick`:

| Param | Value | Why |
|---|---|---|
| `follow_finger` | true | The joystick origin moves to wherever the player first touches in the left half. Removes thumb-anchoring stress. |
| `deadzone_px` | 18 | Below this radius the character does not move — prevents jitter. |
| `max_radius_px` | 110 | Beyond this the character moves at full `move_speed_px_s`; intermediate radii scale linearly. |
| `snap_to_axis` | false | Analog only — no 8-way snapping. Side-view arena means vertical input is currently ignored. |

## Right Half — Gesture Pad

Configured in `game/data/gestures.json` → `gesture_recognizer` and
`mappings`:

| Param | Value | Why |
|---|---|---|
| `min_distance_px` | 80 | Below this it's a tap, not a swipe. Tap cancels any active heal channel. |
| `max_duration_s` | 0.30 | Slow drags do not count — gestures must feel *thrown*. |
| `axis_lock_ratio` | 1.5 | The dominant axis must beat the other by 1.5× to register a directional swipe. Otherwise the swipe is rejected as "diagonal noise". |
| `min_velocity_px_s` | 300 | Lazy slow swipes do not fire skills. |

Mapping:

| Gesture | Action |
|---|---|
| Swipe ↑ | `heal` (channel) |
| Swipe ← | `punch_left` |
| Swipe → | `punch_right` |
| Swipe ↓ | (reserved — currently unmapped) |
| Tap | Cancels the active heal channel; otherwise no-op |

## Why This Layout

- **No buttons** — every pixel of the right half is a gesture target,
  so the player never misses by aiming.
- **Direction-as-meaning** — swipe left = punch left literally. The
  hand action mirrors the in-world action; minimal cognitive load.
- **Heal is the up swipe** — distinct axis from punches; up = "lift /
  restore" maps cleanly to healing.
- **Fast-only swipes** — rejecting slow drags means the player can rest
  their thumb on the right side without accidental skill firing.

## Reserved Future Extensions

- Swipe ↓ → block / dodge (not in v1).
- Two-finger gesture → ultimate (not in v1).
- Long-press on left half → run (not in v1; analog already covers it).

## Required Systems

| System | Owner |
|---|---|
| Multi-touch input dispatcher (split left / right halves cleanly) | systems-engineer |
| Joystick widget rendering + position-follow | ui-engineer |
| Gesture recognizer (state machine) | systems-engineer |
| Gesture → ability dispatcher (reads `mappings`) | gameplay-engineer |

## Failure Modes & Defenses

| Failure mode | Defense |
|---|---|
| Player accidentally fires heal when their thumb drifts up | `min_velocity_px_s` 300 + `max_duration_s` 0.30 |
| Player can't tell which side fired | Animation + sound feedback (audio cue per swipe direction) |
| Diagonal swipes misfire as wrong direction | `axis_lock_ratio` 1.5 rejects ambiguous swipes |
| Joystick thumb covers character | Joystick is virtual / position-relative; player learns to anchor low-left |

## Open Questions

- `ui-engineer`: do we render a visible joystick ring, or invisible?
  (Recommendation: visible for first 3 touches, then fade — needs UX call.)
- `systems-engineer`: in landscape vs portrait, does the screen split
  stay at 50/50 or shift? (Recommendation: 50/50 in both for v1.)
- `qa-manager`: first playtest target — gesture misfire rate < 5%.
  Specifically: heal accidentally fired when the player meant a punch.

## Delivery Table

| Concern | Owning Agent |
|---|---|
| Input dispatcher + recognizer | systems-engineer |
| Joystick widget | ui-engineer |
| Gesture → ability mapping execution | gameplay-engineer |
| Tunable thresholds | balance-designer (`gestures.json`) |
| Audio feedback on swipe fire | systems-engineer |

---

*Last updated: 2026-06-03 — initial input scheme for the 1v1 PK demo.*
