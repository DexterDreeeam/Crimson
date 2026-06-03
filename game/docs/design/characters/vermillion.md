# Vermillion — Character Archetype

## Pitch

Vermillion is an agile crimson-clad brawler — the player's avatar in
Crimson's first PK demo. They trade defensive bulk for **fast cooldowns
and a strong self-heal**, rewarding aggressive footwork punctuated by
well-timed recoveries.

## Role

- **Role identity:** Player character. The skill-expressive side of the matchup.
- **Power budget:** Medium.
- **Differentiation:** Faster than Iron Shade by ~38%, hits less hard,
  but heals more and on a shorter cooldown.

## Fantasy

A street-tested ember-monk in vermilion robes who fights with bare fists
and rapid breath-controlled meditation that knits flesh back together
mid-fight. Reads as nimble, focused, slightly cocky.

## Signature Verbs

| Verb | Realized as | Why it matters |
|---|---|---|
| Dart in / dart out | Joystick (left half) | Pressure the opponent without committing |
| Snap punch | Right swipe / left swipe | Cheap, fast, alternating jabs |
| Catch a breath | Up swipe (heal) | Rewards reading the opponent's recovery windows |

## Visual Silhouette Intent

- Slim humanoid, ~28 px tall (final), longer ratio than Iron Shade.
- **Palette anchor:** vermillion / crimson on robe; pale skin; black sash;
  one neutral grey for boots / wraps.
- Silhouette must remain readable when overlapped with Iron Shade — keep
  the head shape distinct (consider a topknot or hair tail).
- Animation feel: bouncy, light recovery frames, never plants both feet
  for more than a frame.

## Counterplay

Vermillion *should* feel punishable when:

- The player swipes heal mid-range without checking Iron Shade's range —
  the 0.6s channel is interruptible.
- The player spams punches and runs out of stamina (100 max, 25 regen/s
  = ~5 unanswered punches before drying up).
- The player heals greedily — short cooldown is tempting but the mana
  cost is 40 of 60, so a single greedy heal locks out the next one for
  ~10s of regen.

## Open Questions for downstream agents

- `prop-designer`: confirm palette and provide the project's first style
  reference under `game/assets/style-reference/`.
- `character-animator`: deliver the animation set listed in
  `game/assets/characters/vermillion/sprite-spec.md`.
- `gameplay-engineer`: implement player controller against the joystick
  + gesture mapping in `gestures.json`.
- `qa-manager`: first playtest should measure average round duration —
  target 25-45s.

## Delivery Table

| Concern | Owning Agent |
|---|---|
| Visual reference sheet | prop-designer |
| Animation set | character-animator |
| Stat values | balance-designer (`game/data/characters.json` → `vermillion`) |
| Controller code | gameplay-engineer |
| HUD bars | ui-engineer |

---

*Last updated: 2026-06-03 — initial archetype for the 1v1 PK demo.*
