# The Descent's gear: a deep Treasure's step up (rules 35, 2.10.539)

The complaint (#1842): after 12 depths the gear is still mostly +1. Core-2's
gear job (docs/qa/data/descent-gear-534/ on claude/qa-gear-data): at depth 24,
52 % of the pieces worn are still +1, every hero's helmet among them.

## Why

- A hero sees three or four loot tables a descent, each from a pool of about
  50 pieces; the deep chests are gold or void already (the tier is not it).
- The game has no plain +2 helmet: its one +2 head is a chapter 6 Relic that
  also gives +2 attack, and its one +2 boots a Rare.
- New pieces left to the draw are almost never seen (one offer in seven
  descents), and a rule that fills the weakest slot gave +1 pieces to empty
  slots (QA's finding, two upgrades in three).

## The rule

From depth 7 a Treasure's gear pouch holds the step up for the slot worn
least (an empty slot read as a +1): the smallest piece above it, never below
+2, the Descent's own plain pieces first on a tie, never in place of a piece
as good. The Delver's Helm and Boots (+2 armour, nothing else) are the
Descent's own: no chest, shop or Tower table draws them. The foes are x1.035
from depth 7. New descents only (TowerRun.treasureRule, rules 35).

## Measured (QA, 4,000 descents a cell, with the stun rule of rules 34)

| | today | rules 34 + 35 |
|---|---|---|
| wins, all unlocks (average) | 31.54 % | 31.74 % |
| range by calling | | cleric -0.50 / ranger +0.60 |
| new player (no unlocks) | 4.30 % | 4.33 % |
| worst new-player loss | | cleric -0.42 |
| +1 worn at depth 12 / 16 / 24 | 58 / 58 / 52 % | 52 / 43 / 29 % |
| Treasure pieces at depths 7 to 12, +1 / +2 | 546 / 1,548 | 2 / 9,221 |

The live code gives these wins on the same seeds (QA, all 40 blocks). The
Tower plays as on rules 34. The upgrade as its own card on the Treasure's
table (no pouch) was measured too: the same gear, its new player over 4.5 %.
