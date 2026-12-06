# The callings' spread with the rules of v2.10.200 (issue #1471)

QA measured a spread on about 400 climbs per calling: cleric +5, ranger −5.
This is the check QA asked for, at 4,000 seeds per calling. Setup: bot,
greedy, Heat 0, the live game of v2.10.216, every calling playing every seed
(`TOWER_SWEEP_CROSS=1`). The share dead by floor 10 is in brackets.

| All unlocks | Wins | vs the average |
|---|---|---|
| all | 23.29% (4.9%) | |
| cleric | 21.85% (4.4%) | −1.4 |
| mage | 22.07% (0.6%) | −1.2 |
| ranger | 23.82% (7.2%) | +0.5 |
| rogue | 23.00% (5.6%) | −0.3 |
| warrior | 25.68% (6.7%) | +2.4 |

| No unlocks | Wins |
|---|---|
| all | 2.29% (28.8%) |
| mage | 3.10% |
| rogue | 2.17% |
| warrior | 1.60% |

At 4,000 climbs the standard error of a calling's rate is about 0.7 points.

- **The cleric and the ranger:** QA's +5 and −5 do not hold. At this size
  they are −1.4 and +0.5. The 400-climb cells were noise (sd about 2 points).
- **The warrior:** +2.4, just past ±2 and within the ±3 the earlier passes
  used. No change is proposed until a rule moves the warrior again.
- **No unlocks:** 2.29% (standard error about 0.14), just over the 2% cap
  the sim guard's v2.10.162 note set. QA's guard band is re-centred to 2–4%.
  Whether 2% stays the target is the user's call. Lowering it needs a rule
  change (for example the first floors' foes), not a number in this PR.

## The sweep helper's false "not granted" (fixed here)

`test/support/tower_sweep.dart` checks that every card taken is the hero's.
It now accepts a skill lost on its face by design (`towerLostSkillsOf`), and
the ranks it loses with it.

A rules-1 climb with the skill face on (150 seeds × 3 callings) shows the
change:
- before the fix: 4,135 false "granted" problems;
- the skill check alone: 325, all rank-ups of a skill lost later;
- both checks: 0.
