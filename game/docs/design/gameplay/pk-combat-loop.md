# PK Combat Loop — 1v1 Side-View Brawler

## Player Experience Target

> The player should feel a tight 30-second decision loop: **read the
> opponent's animation tell → choose punch direction or heal → react
> to the result**. Heals should feel earned, not free. Stamina-out
> should be a visible "uh-oh" moment.

## Match Flow

```
              ┌────────────────┐
              │   Title / UI   │
              └────────┬───────┘
                       ▼
              ┌────────────────┐
   ┌──────────│ Match: Round 1 │──────────┐
   │          └────────┬───────┘          │
   │                   ▼                  │
   │       ┌───────────────────────┐      │
   │       │ Intro freeze (1.0 s)  │      │
   │       └───────────┬───────────┘      │
   │                   ▼                  │
   │  ┌─────────────────────────────────┐ │
   │  │  Active combat (≤ 90 s)         │ │
   │  │  - Joystick movement            │ │
   │  │  - Gesture skills               │ │
   │  │  - HP / stamina / mana ticking  │ │
   │  └────────────────┬────────────────┘ │
   │                   ▼                  │
   │     ┌─────────────────────────┐      │
   │     │ Win check on every hit  │      │
   │     │ Win check on timeout    │      │
   │     └─────────────┬───────────┘      │
   │                   ▼                  │
   │       ┌───────────────────────┐      │
   │       │ Outro freeze (2.0 s)  │      │
   │       └───────────┬───────────┘      │
   │                   ▼                  │
   │       ┌───────────────────────┐      │
   │       │ Round result screen   │      │
   │       └───────────┬───────────┘      │
   │                   ▼                  │
   └─────────► Replay / Quit ◄────────────┘
```

## Verbs

| Verb            | Owner       | Input                |
|-----------------|-------------|----------------------|
| Move L / R      | Player      | Left-half joystick   |
| Punch left      | Player + AI | Right-half swipe ←   |
| Punch right     | Player + AI | Right-half swipe →   |
| Heal (channel)  | Player + AI | Right-half swipe ↑   |
| Approach / retreat | AI       | AI behaviour script  |

## Damage Resolution

Per [`game/data/combat.json`](../../../data/combat.json):

```
damage = max(1, attacker.atk * ability.damage_mult - defender.def)
```

Hits apply `hitstun_s` (input lockout for the defender) and
`knockback_px` (instantaneous velocity impulse) from the ability.

## Heal Resolution

- 0.6 s channel; interruptible (any hit on the channeller cancels the
  channel and refunds **no** mana — punishing greedy heals).
- Restores `amount` HP on completion.
- Costs `mana_cost`; mana regenerates at `mana_regen_per_s`.

## Required Systems (engineer dependencies)

| System | Owner |
|---|---|
| Touch input + gesture recognizer | systems-engineer |
| Joystick virtual control | systems-engineer (or `ui-engineer` if widget-flavoured) |
| Combat resolution (damage / hitstun / knockback) | gameplay-engineer |
| Ability cooldown / cost bookkeeping | gameplay-engineer |
| NPC AI (`aggressive_brawler`) | gameplay-engineer |
| HUD (HP / stamina / mana bars) | ui-engineer |
| Match flow + round timer + result screen | gameplay-engineer + ui-engineer |
| Event bus to decouple combat events from HUD | systems-engineer |

## Required Data Fields

All present in `game/data/`:

- `characters.json`: per-character stats + ability overrides + AI tuning.
- `abilities.json`: ability templates (punch_left / punch_right / heal).
- `gestures.json`: input zones + gesture-recognizer + gesture→ability mapping.
- `combat.json`: arena dims, physics, damage formula, round rules.

## Failure Modes & Defenses

| Failure mode | Defense |
|---|---|
| AI feels random / unreadable | `reaction_time_s` of 0.25s + explicit telegraph in animations |
| Heal is the optimal mash strategy | High mana cost (66% of pool) + interruptible channel |
| Stamina runs out and the player feels punished without warning | UI stamina bar + audio cue at 20% (ui-engineer + systems-engineer) |
| Both characters trade endlessly (timeout dominant) | Damage floor 1; tune knockback so combos can be extended; 90s cap with HP% tiebreak |

## Win Conditions

1. `first_to_zero_hp` — instant.
2. `higher_hp_pct_on_timeout` — at 90s.
3. (Future) draw if both at 0 in same frame — treat as Iron Shade win
   for now to keep the player honest.

## Open Questions for downstream agents

- `gameplay-engineer`: confirm whether knockback can push past
  `wall_padding_px` walls (decision: walls are hard — knockback clamps).
- `ui-engineer`: heal channel needs a visible cast bar above the
  channelling character — confirm widget.
- `qa-manager`: first playtest target is a 25-45s average round; flag if
  it's consistently >60s or <15s.

## Delivery Table

| Concern | Owning Agent |
|---|---|
| Match flow scenes | gameplay-engineer |
| Combat resolution code | gameplay-engineer |
| AI code | gameplay-engineer |
| Input + gesture systems | systems-engineer |
| HUD + cast bar | ui-engineer |
| Stat tuning | balance-designer |
| Audio cues (stamina low, heal complete) | systems-engineer (audio manager) |

---

*Last updated: 2026-06-03 — initial PK loop design for the 1v1 demo.*
