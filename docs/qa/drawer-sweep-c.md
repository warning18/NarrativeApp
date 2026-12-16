# Drawer PR (c), Rime in the simulator (v2.10.349): QA's independent sweep

QA, 16 December 2026, on PR #1634 (`claude/core-rime`, head `f3e59035`): Rime's rules and simulator with the bot built from QA's spec ([drawer-rime-bot-spec.md](drawer-rime-bot-spec.md)),
the cast-after fix and the starters' re-tune, all off by default. Other seeds than Core's (2001 to 3500), 1,500 climbs a cell, the mage, all unlocks, `TOWER_SWEEP_SPELLFIRST=1`, Heat 0 and 3, the greedy and spell
policies; fresh account: no unlock, Heat 0, greedy. Switches: `TOWER_SWEEP_DRAWER=on,starters,fish` (the base), `...,rime,lock,spend` and `...,rime,shatter,spend`. **0 errors and 0 problems in 25,500 climbs.**

## Result

Win % (95% half-width about 1.8 at Heat 0, 1.2 at Heat 3), mean floor in brackets:

| | Heat 0 greedy | Heat 0 spell | Heat 3 greedy | Heat 3 spell |
|---|---|---|---|---|
| Today's mage (core off), QA | 14.9 (22.4) | 13.1 (21.7) | 5.8 (19.6) | 4.7 (18.8) |
| **Base, core + starters re-tuned, QA** | 14.0 (22.9) | 11.9 (22.0) | 5.7 (19.7) | 5.1 (18.9) |
| Base, Core | 13.8 | 13.2 | 5.8 | 4.5 |
| **Rime lock + spend-down, QA** | 15.1 (22.9) | 12.1 (22.2) | 6.1 (20.1) | 5.1 (19.2) |
| Rime lock + spend-down, Core | 16.0 | — | 7.2 | — |
| Rime shatter + spend-down, QA | 14.8 | 11.9 | 6.0 | 4.5 |

Fresh account (win %, mean floor): Rime lock + spend-down **0.7%, 15.4** (Core: about 15.2). Today 0.6%, 15.1.

**The base reproduces Core's** (14.0 / 5.7 against 13.8 / 5.8). **Rime's lift is real in sign but not in size**: +1.1 at Heat 0 and +0.4 at Heat 3 (greedy) against Core's +2.2 / +1.4; the difference of two
cells of 1,500 climbs is about +-2.5, so QA cannot tell Rime from the base, and Core's 16.0 sits at the top of QA's interval (15.1 +-1.8). The spell policy shows no lift (11.9 to 12.1). Lock is a little
better than shatter, as Core found. The orientation is at least not worse than the plain Drawer, and the fresh mage reaches floor 15.4 (target 14-15).

## The engine rate (the finding to look at)

Per Rime fight, from the sweep's own `DRAWER` tally (25,500 climbs): 

| | floors 1-9 | floors 10+ |
|---|---|---|
| exact landings | **0.152** (18,594 of 122,356 fights) | **0.056** (7,123 of 126,168) |
| freezes | **0.278** | **0.330** |
| pours held (over the top) | 0.034 | 0.006 |

Core's rates (0.15, 0.06; 0.28, 0.33) reproduce to the digit. What they say: **an exact landing comes once in 7 fights on floors 1-9 and once in 18 on floors 10+; a freeze once in 3 or 4 fights.** The engine the
design is named after (the exact landing) fires least where the fights are long and the climb is decided; most of the freezes do not come from landings but from the spells (Cold Snap, Still Air). Held pours are
rare, so the hold rule is almost never used: the pool rarely sits near its top, because spells spend it every round and the pool is bigger than a pour as Wisdom grows. A player's Rime is a freeze-spell build with a rare landing bonus.
Core's own conclusion (the trigger, not the power, has to change) is right; QA adds that a bot cannot fix it by spending down (the bot already does).

## Revision 3 §9, briefly

The recount is fixed (QA counted by the tables: **10 standard, 6 high, 3 huge for each of the five orientations**). The Rime answers match the swept build (Chill holds in a Rime fight, ice holds against the Drawer's
own shatter). Still open:
1. **"Rime's freezes come as often on floors 1-9 as on 10+" is true of freezes, not of landings** (0.28 against 0.33; 0.15 against 0.06): the engine and the payoff are not the same thing.
2. **Winter's Heart** (overflow becomes Chill on a chosen foe) and the **Human Rime cell** (the first exact landing lays 2 Chill) both need an overflow or a landing; with 0.006 held pours and 0.06 landings a fight on floors 10+ they fire about never. Dead by the engine rate.
3. **Chill that holds** is a Rime-only exception to the live Chill ("Fire, a freeze and overflow clear it"); on a boss the live cap applies and it stays at the cap: a permanent -10% a stack on the boss's hits for the whole fight. Check it is intended.
4. Lightning Ward and Bleed Out (the recount's new standard skills) have no numbers yet.

## How to repeat

```
# base; add ,rime,lock,spend (or ,rime,shatter,spend) for Rime
TOWER_SWEEP_DRAWER=on,starters,fish TOWER_SWEEP_SPELLFIRST=1 TOWER_SWEEP_OUT=/tmp/c.jsonl TOWER_SWEEP_FIRST=2001 TOWER_SWEEP_COUNT=1500 TOWER_SWEEP_HEATS=0,3 \
  TOWER_SWEEP_POLICIES=greedy,spell TOWER_SWEEP_UNLOCKS=all TOWER_SWEEP_CALLINGS=mage TOWER_SWEEP_CROSS=1 flutter test --timeout none test/qa_tower_sweep_test.dart
# the engine rates are the DRAWER {...} line the sweep prints
```
