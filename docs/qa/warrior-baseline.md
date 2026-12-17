# Warrior baseline in the Tower (main a1d9bb63, rules 22, before the Carver)

Simulator sweep (`test/qa_tower_sweep_test.dart`), seeds 2001-3500 (1,500
climbs per cell), warrior, policies greedy and spell, one pass per Heat.
"Careful" = the better of the two policies on each seed, all unlocks.
"Fresh" = no unlocks. Script: `warrior-baseline-run.sh <all|none> <heat>`.
No sweep problems in any of the 6,000 climbs.

| cell | win % | median floor | mean floor | reach 10 | 15 | 20 | 25 |
|---|---|---|---|---|---|---|---|
| careful H0 | 12.7 | 23 | 22.6 | 97% | 89% | 72% | 43% |
| careful H3 | 3.9 | 19 | 18.4 | 95% | 72% | 45% | 17% |
| fresh H0 | 0.3 | 10 | 11.4 | 62% | 22% | 9% | 2% |
| fresh H3 | 0.0 | 9 | 9.2 | 47% | 6% | 2% | 0% |

Single policies (win % / mean floor), all unlocks: H0 greedy 10.4 / 22.0,
spell 9.9 / 21.9; H3 greedy 2.9 / 18.0, spell 2.5 / 17.7. The spell policy
adds nothing for a warrior: the two are within noise, as expected.

Where careful warriors die: H0 floors 30 (138), 25 (133), 20 (120), 22 (90),
24 (81), 21 (80); H3 floor 20 (225), 10 (106), 16 (102), 15 (92), 17 (84).
Fresh warriors hit the floor 10 wall (400 of 1,500 at H0, 461 at H3), then 9.

For comparison, the mage on the same seeds (Drawer live, v2.10.352): careful
win 17.5 % (H0) / 7.1 % (H3), fresh floor about 16. So the warrior is about
5 points of win % behind the mage at H0 and 3 behind at H3, and a fresh
warrior (floor 11) is far behind a fresh mage (floor 16).

What the Carver has to sit near: careful H0 win 12.7 % / H3 3.9 %, mean floor
22.6 / 18.4, and a fresh run that dies at floor 10-11. A Carver that lifts a
fresh warrior toward the mage's floor 15-16 is a rebalance, not a rework; say
which is meant before the first sweep.
