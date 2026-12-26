# Drawer PR (d), Rime in the fight, trigger (a) one foe (v2.10.350): QA's independent sweep and play-check

QA, 16 December 2026, on PR #1637 (`claude/core-rime-fight`, head `4a44d283`): Rime's fight wiring with the user's picks (trigger (a), one foe; hold-a-pour with an auto-hold), all off by default.
Other seeds than Core's (2001 to 3500), 1,500 climbs a cell, the mage, all unlocks, `TOWER_SWEEP_SPELLFIRST=1`, Heat 0 and 3, the greedy and spell policies; fresh account: no unlock, Heat 0, greedy.
Switches `TOWER_SWEEP_DRAWER=on,starters,fish` (base) and `...,rime,lock,spend` / `...,rime,shatter,spend` (the live trigger is (a) one foe). **0 errors and 0 problems in 19,500 climbs.**

## Sweep

Win % (95% half-width about 1.8 at Heat 0, 1.2 to 1.3 at Heat 3), mean floor in brackets:

| | Heat 0 greedy | Heat 0 spell | Heat 3 greedy | Heat 3 spell |
|---|---|---|---|---|
| Base (core + starters re-tuned), QA | 14.0 (22.9) | 11.9 (22.0) | 5.7 (19.7) | 5.1 (18.9) |
| **Rime (a) one foe, lock + spend-down, QA** | **15.7** (23.5) | 13.3 (22.8) | **6.9** (20.7) | 5.9 (20.1) |
| Rime (a) one foe, lock, Core | 15.7 | — | 6.9 | — |
| Rime (a) one foe, shatter + spend-down, QA | 17.5 (23.7) | 14.5 (23.1) | 7.1 (20.9) | 5.7 (20.2) |

Fresh mage, lock: **1.1% win, floor 15.9** (Core: 15.9). **Core's lock figures reproduce to the digit** (15.7 / 6.9) and the fresh floor too. Rime's lift over the base is **+1.7 at Heat 0 and +1.2 at Heat 3** for
lock (the same as Core's), **+3.5 and +1.4 for shatter**. Both lines are inside the targets (15% and 5%, +-3: 12 to 18 and 2 to 8). The shatter line comes out ahead of the lock line by 1.8 points at Heat 0, which is
inside the noise of two cells (+-2.6) but the opposite order to Core's (lock a little better): worth a longer run before the choice of line is fixed. The spell policy lifts too (+1.4 and +0.8).

## The engine rate: the trigger is felt now

Per Rime fight, from the sweep's own `DRAWER` tally:

| | floors 1-9 | floors 10+ |
|---|---|---|
| landings (the pour equal to an Ice spell's cost) | **0.121** | **0.887** |
| freezes | **0.300** | **0.625** |
| pours held (over the top) | 0.0002 | 0.002 |

All of Core's figures (0.12 and 0.89; 0.30 and 0.62) reproduce. On floors 10 and up a landing comes almost every fight (0.89, against 0.056 for the old trigger) and a freeze twice in three fights (0.33 before);
on floors 1-9 the Ice spells come one by one, so the landing fires once in 8 fights, as Core says. The **held pours are almost nil** (0.002 a fight): under trigger (a) the bot never needs the hold to
protect a landing, and the pool seldom reaches its top. Hold-a-pour is therefore nearly unused in the sweep and has to be tested on the screen (below).

## Play-check on the real fight screen

`test/qa_drawer_rime_fight_test.dart` (written against the PR; it joins the tests when #1637 is on main): the real fight, a mage with a one-face Mana die of value 2 (a pool of 5, empty at the start), `drawerCoreOverride` and Rime on:

1. a pour that lands the pool on an Ice spell's cost (2 = Glacier's) chills the foe: its plate shows Chill 1/3;
2. the Chill holds across the foe's turn, and a pour that is not a landing (pool 4) leaves it;
3. a reroll lands the same face again: the pour would pass the top, so it auto-holds on its die (`heldOf` 2), the pool stays at 4, the **Chill is still there** (the melt waits for the release) and `previewRelease` says (pool 5, overflow 1);
4. Confirm releases it: the pool is at its top, **the excess is lost, the Chill melts**;
5. the next face at a full pool holds at once; the hold hook's release (the long-press UX-2 plugs in) lets it go, the pool unchanged;
6. a reroll releases a held drop and the new face holds again; Confirm lets it go.

Both mutations of the rules (the trigger back to 'top', the Chill not holding) make it fail. Not covered: the long-press gesture itself (the PR ships the hooks only; UX-2 plugs the gesture in), the exact landing against **two** foes (the harness has one), the freeze itself on the foe's turn, and Brittle and Rime Bite (Core notes they are added after the hit in the fight, before it in the simulator: QA's read of that difference is below).

## Brittle and Rime Bite after the hit

In the fight the Brittle and Rime Bite bonuses are added after the hit lands, as their own blow past the foe's shield; in the simulator before it. A shield (armour, block) therefore does not reduce them in the fight and
does in the sweep: the fight is a little stronger than the sweep for Rime. The size is small at the numbers of the first build (Brittle +50% on a Frozen foe, Rime Bite +1 per Chill) but it adds to a line that is already
+1.7 to +3.5 over the base: re-measure when the fight's rate can be read (the fight's own logging).

## Addendum: how trigger (a) reads, and the cost-1 skew (16 December)

The Manager clarified that the rule reads **the pool after the pour**, not the pour's own value: a pool that lands on 3 triggers a 3-cost spell whatever the face was. That is what the code does (`rimeLandingOf(pool, maxMana, overflow, iceCosts)`),
so QA's sweep above ran under that reading already, and the first version of QA's bot spec (a pour equal to the cost) was the one to correct, done in `drawer-rime-bot-spec.md`. The mage's Mana faces are 1 or 2: from an empty pool the
pool passes 1, 2, 3 on the way up, so each landing is a cost reached on the climb, and **Cold Snap and Still Air (1) are reached first and most often**. Core's log puts 95% of the landings on cost 1 (0.52 landings and 0.47 freezes a fight);
QA's sweep tally does not split by cost, so QA does not confirm the 95% independently (its totals match Core's: 0.89 landings a fight on floors 10+ with all four Ice spells known). What it means for the design: Rime reads as "pour to 1 after a spend", which is a
**spend-down habit** (spend the pool to 0 or to a cost-1 gap, then pour) more than a measuring of the dearer spells; Ice Lance (3) and Glacier (2) contribute the other 5%. The planned "dearest Ice spell only" variant would turn that around and is the real test of whether the
trigger asks anything of the player. QA asks that the sweep's tally log the cost each landing was measured against.

## Addendum, 16 December: no hold-a-pour (v2.10.351, PR #1643), re-sweep and the cost split

The user dropped hold-a-pour; every Mana face pours as it lands and a pour past the top melts Rime's Chill. QA re-swept #1643 (head `2d727213`), the same seeds, cells and switches as above, **0 errors and 0 problems in 19,500 climbs**:

| | Heat 0 greedy | Heat 0 spell | Heat 3 greedy | Heat 3 spell |
|---|---|---|---|---|
| Base | 14.0 | 11.9 | 5.7 | 5.1 |
| Rime lock + spend-down | **15.7** | 13.3 | **7.0** | 5.9 |
| Rime shatter + spend-down | 17.5 | 14.4 | 7.1 | 5.7 |
| Fresh mage, lock | 1.1% win, floor 15.9 | | | |

No change from the version with the hold (15.7 / 6.9, 17.5 / 7.1): Core's re-sweep (15.7 / 7.0 against 14.0 / 5.7) reproduces.

**The melt rate** (a pour past the top that clears a foe's Chill): **271 melts in 255,512 Rime fights, 0.001 a fight** (0.0018 on floors 10+, 244 of 133,130); the hold is gone and the melt is almost as rare as the held pours were. The bot's timing and the spend-down keep the pool under its top.

**The cost split QA asked for is in the tally now** (`land@N`), and **Core's 95% on cost 1 reproduces**: of 132,770 landings, **126,862 (95.6%) are on cost 1** (Cold Snap, Still Air), 3,692 (2.8%) on cost 2 (Glacier) and 2,216 (1.7%) on cost 3 (Ice Lance); on floors 10+ 113,356 of 117,992 (96.1%). The missed landings (the pool lands off a cost, no Ice spell known, a landing already used this round) are tallied too: on floors 10+ the largest is **"already used this round" at 0.21 a fight**, ahead of "off a cost" (0.018): once a round caps the engine more than the pool does.
What this says for the design: Rime's trigger is "pour to 1", as the skew predicted; the dearer Ice spells add 4%. The "dearest Ice spell only" variant would test the trigger; with it the 126,862 would be a small fraction.
