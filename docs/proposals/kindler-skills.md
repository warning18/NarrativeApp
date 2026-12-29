# The Kindler (the cleric): the Watchfire kindled as the die lands

The user's go of 18 December 2026 (through the manager): *"go ahead with the
other mechanics so that I can test a maximum"*. The cleric's rework, after the
Carver (warrior) and the Inker (rogue), by the same method: one core the player
feels every round, three starters, Tower only, new climbs only, behind its own
switch. Numbers: `docs/simulation/kindler-sweeps.md`.

## The core: Kindle

- **A kindling face adds 1 fire to the Watchfire the moment it lands**, on the
  roll and on every reroll; a face rolled away keeps its fire. A kindling face: a
  Mana face (Focus), a Heal face, or a skill face that heals or gives mana (the
  Prayer). Holy Light strikes, so it does not kindle.
- **The fire is the live Watchfire's**: it takes the foes' blows first (up to half
  of max health), and what is left burns the foe at the round's end for twice
  itself.
- **In exchange, a heal from the die burns the foe once** for its amount, not twice:
  the fire now comes from the dice, not only from overhealing.

What the player does each round: roll; a Focus lands, the fire takes a flame. Keep
it or reroll for a better face: the flame stays. The cleric's fire, which used to
grow only from healing past full, now grows every round from the dice, and the
cleric is the Drawer's and the Carver's cousin: the meter fills as the die lands.

## The three starters

| Starter | Effect |
|---|---|
| **Ember Ward** | Once a round, a Ward (Defend face) you reroll away kindles 1 too |
| **Sanctuary** | When the fire burns at the round's end, you heal 1 |
| **Bank the Coals** | A quarter of the fire stays after the round's burn (it does not all burn out) |

All three are passive: the fire bar needs no button.

## The numbers

Targets: careful about 15 % / 5 % at Heat 0 / 3 (±3), fresh floor 14 to 15.
**Today's cleric already sits on them** (QA's seeds: 13.5 % / 4.5 %, fresh floor
14.8), so the Kindler is a new way to play at about the same strength, not a lift.
Kindle 1, the heal's burn once, the three starters: 16.1 % / 5.5 %, fresh floor 16.4
(1,500 climbs; the 4,000-seed confirmation is in the sweep doc). The fresh floor runs
about a floor over its target, as the Drawer's did (16): anything that kindles from
the first floor helps a fresh cleric most.

## For UX-2: the fire bar

`kindlerFireApi` (`lib/combat/kindler_core.dart`): `fire()`, `cap()` (half of max
health), `changes` (fires on a kindle, Ember Ward, and the round's burn). The bar
shows the Watchfire as a flame gauge that grows as a kindling face lands, and at the
round's end the burn (and Bank the Coals' quarter left). No buttons.

## Choices for the user

1. **The heal's burn.** (a) **Once** (the Kindler pays for its fire) *(recommended:
   twice put the careful cleric at 18 % and the fresh one at floor 16.7)*; (b) twice,
   as today.
2. **What kindles.** (a) **Mana and healing faces** *(recommended: the cleric's die
   has a Focus and a Prayer, so about one in three faces kindles)*; (b) every face
   that is not a strike (the Ward too, every time).
