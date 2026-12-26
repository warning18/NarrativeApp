# The Tracker (the ranger): Aim, read with the Trail

The user's go of 18 December 2026 (through the manager): *"go ahead with the
other mechanics so that I can test a maximum"*. The ranger's rework, the last of
the five callings, by the Carver's method: one core the player feels every round,
three starters, Tower only, new climbs only, behind its own switch. Numbers:
`docs/simulation/tracker-sweeps.md`.

## The core: Aim

- **A striking face carves 1 Aim the moment it lands**, on the roll and on every
  reroll; a face rolled away keeps its notch.
- **At 5 Aim, the next strike is a Called Shot**: it hits 1.5 times as hard and
  Pierces, and spends the Aim.
- **A notch carved at 5 scatters the Aim to 0.** The ranger is the one calling who
  sees the next face before it comes (the live Trail: the die is a deck, five of its
  six faces a run, the next one shown), so the ranger can stop rerolling in time.
  Where the Carver and the Inker lose a notch past the top, the Tracker loses the
  whole Aim: it is the calling of the measured shot.
- Aim is kept from round to round, and gone when the fight ends.

What the player does each round: roll (draw); a Slash lands, +1 Aim. At 4, look at
the next face the Trail shows: a strike makes 5 and the Called Shot, a Guard lets
you wait. At 5, rerolling into a strike scatters everything.

## The three starters

| Starter | Effect |
|---|---|
| **Steady Breath** | Once a round, a face that lands and does not strike carves 1 Aim too |
| **Hobble** | A Called Shot slows its target (the Pitch Hand's short Weaken: 15 % for a turn) |
| **Patience** | Once a fight, a scatter keeps half the Aim (2) instead of none |

All three are passive: the Aim bar needs no button.

## The numbers

Targets: careful about 15 % / 5 % at Heat 0 / 3 (±3), fresh floor 14 to 15. Today's
ranger (QA's seeds): 13.2 % / 3.9 %, fresh floor 11.6. The Tracker (top 5, the shot
×1.5, the three starters): 18.0 % / 6.5 %, fresh floor 12.7 at 1,500 climbs (the
4,000-seed confirmation is in the sweep doc). As with the rogue, the fresh floor
stays about a floor short: what lifts it lifts the careful ranger more.

## For UX-2: the Aim bar

`trackerAimApi` (`lib/combat/tracker_core.dart`): `aim()`, `top` (5), `changes` (fires
on a carve, a scatter, Steady Breath and a Called Shot). The bar shows 5 pips that
fill as the die lands, a "CALLED SHOT ×1.5" mark at 5, and, while it is full, a
warning on the Trail's next face when that face strikes ("a reroll scatters your
Aim"). No buttons.

## Choices for the user

1. **Past the top.** (a) **The Aim scatters to 0** *(recommended: it is the ranger's
   own risk, and the Trail shows it coming)*; (b) the notch is lost, as the Carver's
   and the Inker's (a calmer ranger, +3 points careful in the sweep).
2. **The warning on the next face at 5.** (a) **Shown** *(recommended: the Trail's
   sight is what makes the scatter fair)*; (b) not shown, the player reads the Trail.
