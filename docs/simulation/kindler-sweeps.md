# The Kindler's sweeps (the cleric)

The numbers behind `docs/proposals/kindler-skills.md`. Every cell: QA's seeds (2001
on), the Tower with every unlock, cleric only; **careful** = greedy cards at Heat 0 /
Heat 3, 1,500 climbs; **fresh** = no unlock, 1,000 climbs. Sweep switch:
`TOWER_SWEEP_KINDLE` (`N` fire a kindling face, `st=ward+sanctuary+coals`, `hb=` the
heal's burn, `burn=` the round's burn; `on` the built Kindler).

**Targets:** careful about 15 % / 5 % (±3); fresh floor 14 to 15. Today's cleric
already sits on them.

| Cell | Careful H0 | H3 | Fresh floor |
|---|---|---|---|
| **Today's cleric** | 13.5 % | 4.5 % | 14.8 |
| Kindle 1 | 15.4 % | 6.7 % | 16.0 |
| Kindle 2 | 19.4 % | 7.1 % | 17.0 |
| Kindle 1 + the three starters | 18.1 % | 6.3 % | 16.7 |
| the same, the round's burn ×1.5 | 17.6 % | 6.5 % | 16.6 |
| **Kindle 1 + the starters, the heal's burn ×1** (built) | **16.1 %** | **5.5 %** | **16.4** |
| Kindle 2 + the starters, the heal's burn ×1 | 20.0 % | 6.9 % | 17.6 |
| Kindle 1, Ember Ward and Bank the Coals only, heal's burn ×1 | 15.0 % | 5.9 % | 16.2 |
| Kindle 1, no starters, heal's burn ×1 | 13.8 % | 5.4 % | 15.7 |

**Confirmed at 4,000 seeds** (fresh 2,500), the build (`TOWER_SWEEP_KINDLE=on`, the
live numbers of `kindler_core.dart`):

| | Careful H0 | H3 | Fresh floor |
|---|---|---|---|
| Today's cleric | 12.6 % | 4.4 % | 14.9 |
| **The Kindler** | **15.2 %** | **5.8 %** | **16.4** |

The careful cleric lands on 15 %. The fresh one runs about a floor over its target,
as the Drawer's did: every kindle from the first floor helps the fresh cleric most,
and even the core alone (no starter) gives 15.7.
