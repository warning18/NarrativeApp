# Drawer PR (a), the core (v2.10.347): QA's independent sweep

QA, 15 December 2026, on main `76dd636e` (the Drawer core, off by default, `drawerCoreOn`; its chosen levers are the live values: the pour replaces the Ash Well's double
(`single`) and its -1 on spells (`nodisc`), the Wisdom bonus pours with the face). Core's figures are in `docs/simulation/drawer-sweeps.md`. This is a second run, **other seeds** (2001 to 3500,
Core's rows are 1,000 or 1,500 climbs from the first seeds), the same settings, the mage only, the five checks the sweep reports (an exception, a stuck climb, an impossible number, a repeated gift,
a save that does not read back): **0 errors and 0 problems in 15,000 climbs**.

## Result: the numbers reproduce

Win % (95% half-width), 1,500 climbs a cell, all unlocks, `TOWER_SWEEP_SPELLFIRST=1`, the careful player being the better of the two policies:

| | Heat 0 greedy | Heat 0 spell | Heat 3 greedy | Heat 3 spell |
|---|---|---|---|---|
| Today (core off), QA | 14.9 +-1.8 | 13.1 +-1.7 | 5.8 +-1.2 | 4.7 +-1.1 |
| Today, Core | 15.9 | 12.9 | 6.7 | 5.8 |
| Core on (chosen), QA | 12.1 +-1.7 | 10.6 +-1.6 | 4.9 +-1.1 | 4.0 +-1.0 |
| Core on (chosen), Core | 12.7 | 10.4 | 6.1 | 3.6 |

Mean floor reached (QA): today 22.4 / 21.7 at Heat 0, 19.6 / 18.8 at Heat 3; core on 21.9 / 21.1 and 19.1 / 18.1.

Fresh account (no unlock, Heat 0, greedy, 1,500 climbs):

| | win % | mean floor (median) |
|---|---|---|
| Today, QA | 0.6 +-0.4 | 15.1 (14) |
| Today, Core | 0.7 | 15.2 |
| Core on, QA | 1.2 +-0.6 | 14.3 (13) |
| Core on, Core | 0.9 | 14.5 |

Every one of Core's figures lies inside QA's interval. **The core alone sits 2-3 points under today's mage at Heat 0 (careful 12.1 against 14.9) and about 1 point under at Heat 3; the fresh mage
reaches floor 14.3 (target 14-15).** The same difference as Core's (12.7 against 15.9), so the room Core wants for the orientations is there.

## Not covered

The simulator's mage is a bot with two policies; it rerolls weak faces (`rerollWeakFaces`) and does not hold a pour (there is no hold yet). A real player who fishes on purpose may do better than the bot,
which is why review 3 asks for the income to be watched on the screen too. Heat 1, 2, 4, 5, the other callings (the core is the mage's only) and the orientations (none yet) were not run.

## How to repeat

```
export PATH=/root/flutter/bin:$PATH
# careful, core on (drop TOWER_SWEEP_DRAWER=on for today)
TOWER_SWEEP_DRAWER=on TOWER_SWEEP_SPELLFIRST=1 TOWER_SWEEP_OUT=/tmp/dr.jsonl TOWER_SWEEP_FIRST=2001 TOWER_SWEEP_COUNT=1500 TOWER_SWEEP_HEATS=0,3 \
  TOWER_SWEEP_POLICIES=greedy,spell TOWER_SWEEP_UNLOCKS=all TOWER_SWEEP_CALLINGS=mage TOWER_SWEEP_CROSS=1 flutter test --timeout none test/qa_tower_sweep_test.dart
# fresh: TOWER_SWEEP_HEATS=0 TOWER_SWEEP_POLICIES=greedy TOWER_SWEEP_UNLOCKS=none (no SPELLFIRST)
```
