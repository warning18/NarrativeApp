# The mage plays as the Drawer (v2.10.352, PR #1645): QA's check of the switch-on

QA, 16 December 2026, on PR #1645 (`claude/core-drawer-live`, head `b79b16ef`): the Drawer core, the starters and Rime live for the mage; the other callings unchanged.

## The pins

The live Tower pin (`qa_tower_live_pin_test`, 500 seeds, callings by seed) was split by calling on main and on #1645:

| | none: floor 20 / floor sum | all: wins / floor 20 / floor sum |
|---|---|---|
| cleric, ranger, rogue, warrior | identical on both branches (29 / 1,463; 14 / 1,282; 12 / 1,193; 11 / 1,128) | identical (6 / 70 / 2,015; 18 / 75 / 2,484; 9 / 75 / 2,226; 11 / 72 / 2,217) |
| mage, main | 13 / 1,410 | 9 / 60 / 2,146 |
| mage, #1645 | **27 / 1,527** | **12 / 71 / 2,329** |

The re-pin (none 2/79/6476 to 2/93/6593, all 53/352/11088 to 56/363/11271) is the mage's delta to the unit: **the other callings did not move.** The foes-turn guard's change (a spell tap now reads "any drop") weakens what it checks a little
(a tap that spends the wrong amount, or twice, would pass); the Drawer's Arcane Bolt costs 2, so `before - 2` is the exact check, and Core was asked for it. The Rime play-check now runs with the starters off, which keeps what it
checks (Rime alone) and leaves the live combination to the flow walk. `tower_careful_pin_test` moves 5 / 1216 to 11 / 1482 on 60 seeds: **+4.4 floors a climb** on a sample whose standard error is about 1.4 floors, three of them, against about +1 floor in QA's 6,000-climb sweeps (the same simulator, the schedule below). QA does not explain it: a different bot policy or a lucky seed set; Core should say which (a 300-seed run of that pin would settle it).

## Sweep of the live mage

Other seeds than Core's (2001 to 3500), 1,500 climbs a cell, the mage, all unlocks, `TOWER_SWEEP_SPELLFIRST=1`, the live defaults (no switch): **0 errors and 0 problems in 13,500 climbs.**

| Win % (floor), 95% half-width about 1.8 / 1.2 | Heat 0 greedy | Heat 0 spell | Heat 3 greedy | Heat 3 spell |
|---|---|---|---|---|
| Today's mage (core off) | 14.9 (22.4) | 13.1 (21.7) | 5.8 (19.6) | 4.7 (18.8) |
| **The live mage, default bot** | **17.5** (23.7) | 14.5 (23.0) | **7.1** (20.9) | 5.7 (20.2) |
| Rime lock + spend-down | 15.7 (23.5) | 13.3 (22.8) | 7.0 (20.7) | 5.9 (20.1) |

Fresh account (no unlock, Heat 0, greedy): **1.1% win, floor 16.0** (today 0.6%, 15.1).

The default bot plays the shatter line (the live defaults give the same numbers as `...,rime,shatter,spend` in [drawer-sweep-d.md](drawer-sweep-d.md)). Against Core's targets: careful **17.5 / 7.1** against 15 / 5 +-3 (inside, at the top); the Drawer **+2.6 / +1.3** over today's mage ("a few points"); the fresh mage **floor 16.0** against 14-15: **one floor over.**

## The fight is stronger than the sweep: the kit

The live fight gives a Rime Drawer **the whole first build from floor 1** (`drawerRimeTrialKit`: all four passives, and `_drawerKnownSpellIds` adds all four Rime spells). The simulator hands them out **by floor** (`rimeSpellFloors`: Cold Snap 2, Still Air 3, Ice Lance 7, Glacier 8; `rimeSkillFloors`: Brittle 5, Rime Bite 12, Glass Shards 16, Absolute Zero 22), as the Tower's tables would deal them. So every number above is the **scheduled** Drawer, and the live mage has Still Air, Brittle and Absolute Zero on floor 1: stronger, mostly on floors 1-9 and the early freeze. QA cannot measure the difference (the schedule is a constant of `lib/`).
**Ask (Core):** a sweep switch that grants the whole kit from floor 1 (`kit`), and the careful figures re-run with it, before the live Drawer is called inside the targets. Until then the sweep's 17.5 / 7.1 is a floor under what the player has.

## Next

The mage-only Tower flow walk on main after #1645 merges (`test/qa_tower_flow_walk_test.dart`, `QA_FLOW_CALLING=mage`).
