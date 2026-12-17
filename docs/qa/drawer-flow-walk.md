# Mage Tower flow walk on main (v2.10.352, rules 22)

Driver: `test/qa_tower_flow_walk_test.dart`, now with `QA_FLOW_FIGHT=1`
(each round before Confirm it logs the Ash Well pool, the spells on the bar,
the stack chips and the Frozen label, and taps one Ice spell if it is
affordable; `QA_FLOW_NOCAST=1` logs only; `QA_FLOW_TEXTS=1` dumps the
screen's texts). Run: `QA_FLOW_OUT=f.txt QA_FLOW_CALLING=mage QA_FLOW_SEED=3
QA_FLOW_FIGHT=1 flutter test test/qa_tower_flow_walk_test.dart`. Traces are in
`drawer-flow-walk/` (m1: floors 1-21, 1-HP foes; h5: real foes from floor 12;
w8: floors 22-23, 999 HP hero; n1: the crash).

## Unlocks arrive on their floor (spell bar, read from the screen)
| floor | spells on the bar |
|---|---|
| 1 | Arcane Bolt |
| 2 | + Cold Snap |
| 3-5 | + Still Air |
| 6 | + Frost Bind (the run's own pick) |
| 7 | + Ice Lance |
| 8-21 | + Glacier (the whole bar) |

This matches `rimeSpellFloors` (2/3/7/8): the fight now plays the trial kit
by floor, as the sweeps do (the earlier mismatch is gone). The four passives
(5/12/16/22) have no text on the fight screen, so this walk cannot see them;
their floors are covered by the unit tests of `rimeSkillsAt`.

## What read right
- Pool: an `Ash Well n/7` line; it starts at 2/7 at the first Confirm
  (a pour), grows 2 -> 5 -> 7 over rounds, caps at 7/7, and resets to 0/7
  on the next fight. No overflow text or odd value in any trace.
- Stack chips `n/3` appear on foes from floor 12 (1/3, 2/3 seen in h5).
- No `Frozen` label and no melt were seen: landings are rare on floors
  1-9 (0.12 per fight in the sweeps), and these walks are short. The
  Frozen/melt readings are covered by `qa_drawer_rime_fight_test`.
- Casting Cold Snap / Still Air left the pool text unchanged in the walk.
  Core checked (Manager, 16 Dec): cost-1 spells are NOT free (a Drawer pays
  full price; a plain mage pays max(1, cost-1)). The unchanged reading was
  most likely a Mana face landing after the cast and refilling the meter,
  so my earlier "free by the Ash Well discount" reading was wrong.

## Crash / soft-lock
- No soft-lock, 0 problems in 6 walks (floors 1-23).
- One debug-mode paint exception, see the issue: `_AboveControls.getClip`
  (`lib/screens/fight/fight_ground.dart:860`) calls `findRenderObject()` on a
  GlobalKey context that is already inactive when a fight screen closes. It
  fails the test; in a release build the asserts are off and the
  `is RenderBox` check absorbs it.

## Not covered
Floors 24-25 were not reached (the walker ends a run when the hero dies or
the step budget ends); the passives; a long Rime fight with a landing.
