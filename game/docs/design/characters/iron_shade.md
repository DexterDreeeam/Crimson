# Iron Shade — Character Archetype

## Pitch

Iron Shade is the heavy, deliberate NPC opponent in Crimson's first PK
demo — a slower bruiser that **hits harder, takes more punishment, and
heals less**. They are the player's foil and the project's first AI test
subject.

## Role

- **Role identity:** NPC enemy. The mechanical / threat side of the matchup.
- **Power budget:** Medium-Heavy.
- **Differentiation:** Slower than Vermillion by ~27%, hits ~50% harder,
  heals less and on a much longer cooldown.

## Fantasy

A weather-beaten enforcer in dark iron grey, masked, broad-shouldered.
Fights with measured weight — each punch is a commitment, each step is
a decision. Reads as patient, dangerous, conservative with their heal.

## Signature Verbs

| Verb | Realized as | Why it matters |
|---|---|---|
| Close the distance | AI approach behaviour | Forces Vermillion to manage spacing |
| Heavy commit punch | Alternating left / right | Bigger damage + bigger knockback than Vermillion's |
| Hard-won breath | AI heal trigger at HP < 35% | Telegraphed; punishable if Vermillion catches the channel |

## Visual Silhouette Intent

- Bulky humanoid, ~32 px tall (final), wider shoulder line than Vermillion.
- **Palette anchor:** iron grey / charcoal; muted red bandana for warm
  accent; black mask covering eyes; deep brown for belt and gloves.
- Silhouette must remain readable when overlapped with Vermillion — the
  wider shoulders and lower head height carry that contrast.
- Animation feel: weighty, longer wind-up frames, both feet often planted.

## AI Behaviour Intent

Implemented by `gameplay-engineer` using the `ai.kind = "aggressive_brawler"`
parameters in `game/data/characters.json`. The intent:

1. **Approach** the player at full speed until within `engage_range_px`.
2. **Punch** alternating left / right when within range, respecting the
   ability cooldown.
3. **Heal** when HP drops below 35% AND stamina is below 20% (so the
   heal feels like a defensive bail-out, not a free top-up).
4. **Retreat** briefly when stamina is below 20% even without low HP, to
   make stamina-out moments visible to the player.

Reaction time of 0.25s is intentional — gives the player a window to
land combos and creates feel-good moments when the AI "reads" them.

## Counterplay (from the player's perspective)

Iron Shade *should* feel beatable when the player:

- Punishes the heal channel — 0.6s window, interruptible.
- Uses Vermillion's superior movement to bait wind-up punches and dart out.
- Manages their own stamina better than the AI manages its own.

## Open Questions for downstream agents

- `prop-designer`: confirm the contrasting silhouette / palette decision.
- `character-animator`: deliver the animation set listed in
  `game/assets/characters/iron_shade/sprite-spec.md`.
- `gameplay-engineer`: implement `aggressive_brawler` AI per the params
  in `characters.json` → `iron_shade.ai`.
- `qa-manager`: first playtest should measure AI heal-interrupt rate —
  if it's near 0% the heal window is too tight; if it's near 100% the
  AI is too greedy.

## Delivery Table

| Concern | Owning Agent |
|---|---|
| Visual reference sheet | prop-designer |
| Animation set | character-animator |
| Stat values | balance-designer (`game/data/characters.json` → `iron_shade`) |
| AI behaviour code | gameplay-engineer |
| HUD bars | ui-engineer |

---

*Last updated: 2026-06-03 — initial archetype for the 1v1 PK demo.*
