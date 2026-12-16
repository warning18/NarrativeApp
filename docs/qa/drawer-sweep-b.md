# Drawer PR (b), the starters (v2.10.348): QA's independent sweep

QA, 15 December 2026, on PR #1631 (`claude/core-starters`, head `d10b8544`), the starters on the core of v2.10.347, off by default. Other seeds than Core's (2001 to 3500), 1,500 climbs a cell,
the mage, all unlocks, `TOWER_SWEEP_SPELLFIRST=1`, Heat 0 and 3, the greedy and spell policies; fresh account: no unlock, Heat 0, greedy. **0 errors and 0 problems in 33,000 climbs** (the
sweep's five checks). With the switches `TOWER_SWEEP_DRAWER=on,starters[,fish|fishall]`.

## Result: Core's numbers reproduce

Win % (95% half-width about 1.8 at Heat 0, 1.2 at Heat 3), mean floor in brackets:

| | Heat 0 greedy | Heat 0 spell | Heat 3 greedy | Heat 3 spell |
|---|---|---|---|---|
| Today (core off), QA | 14.9 (22.4) | 13.1 (21.7) | 5.8 (19.6) | 4.7 (18.8) |
| Core alone, QA | 12.1 (21.9) | 10.6 (21.1) | 4.9 (19.1) | 4.0 (18.1) |
| **Core + starters, QA** | **15.3** (22.9) | **13.9** (22.3) | **7.5** (19.9) | **4.9** (18.9) |
| Core + starters, Core | 15.7 | 14.6 | 7.4 | 3.9 |
| + `fish`, QA | 15.2 | 13.9 | 7.5 | 4.9 |
| + `fish`, Core | 15.6 | 14.6 | 7.4 | 3.9 |
| + `fishall`, QA | 13.1 | 11.4 | 5.8 | 5.2 |
| + `fishall`, Core | 14.5 | 11.9 | 6.0 | 5.7 |

Fresh account (win %, mean floor): today 0.6, 15.1; core alone 1.2, 14.3; **core + starters 1.1, 15.0** (Core: 15.0). Every one of Core's figures is inside QA's interval.
Verdict: core + starters is today's mage within a point at Heat 0 and 1.7 above it at Heat 3 (greedy), the fresh mage at floor 15.0 (target 14-15), and fishing does not pay
(`fish` equals the plain bot; `fishall` loses 2 points). The orientations start from today's mage, as Core wants.

## What the sweep cannot see

- **The bot casts one spell.** Counted over the climbs: 45 to 51 Arcane Bolts a climb (2.3 to 2.6 a fight, 19.5 fights a climb) and no Frost Bind and no Ember Wave, with or without the starters. The fusions
  (Confluence), the rising chain (Echo) and the exact-landing set-up (Rime) are never exercised by this bot: each orientation needs its own bot policy before a sweep means anything. Two Hands and Brimming
  Hand can only help a mage that mixes spells and watches the pool; the +1.5 points the starters give come from Open Vein, as Core found.
- The bot does not hold a pour (there is no hold yet).

## Note added 16 December (Core's cast-after fix)

Core found that the simulator had the Drawer **cast before its die**, while in a real fight the Drawer casts **after its pours**; that held the Drawer about 6 points low in every sweep of the core and
the starters, QA's included: the table above reproduced the old model (the same flaw, so the numbers agree with each other and with Core's at the time). v2.10.349 puts it right (`simDrawerCastsAfter`; the old
way is `TOWER_SWEEP_DRAWER=...,castfirst`) and Core re-tuned the starters (Open Vein 6 health, Brimming Hand fills a pour 1 or 2 short, the Wisdom bonus once at confirm). The figures to quote
are the re-tuned ones, in [drawer-sweep-c.md](drawer-sweep-c.md).
