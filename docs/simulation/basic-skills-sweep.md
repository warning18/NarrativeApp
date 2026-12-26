# Basic faces as skills: the sweep (v2.10.217)

The rule is in v2.10.216 (`tower_basic_skills.dart`). Each rank of
`basic_strike`, `basic_guard`, `basic_mend` or `basic_focus` adds one to every
face of its kind, on every die the hero holds.

How it was measured: bot, greedy, Heat 0, 2,000 seeds per calling
(`TOWER_SWEEP_BASIC=on`). Wins are given, and in brackets the share dead by
floor 10.

| | switch off (today) | on, basic rank-ups after the die's own skills | on, basic rank-ups first |
|---|---|---|---|
| no unlocks, all | 2.52% (28.1%) | 2.52% (28.1%) | 1.88% (26.3%) |
| no unlocks, mage | 3.50% | 3.65% | 2.30% |
| no unlocks, rogue | 2.45% | 2.50% | 2.40% |
| no unlocks, warrior | 1.60% | 1.40% | 0.95% |
| all unlocks, all | 23.66% (5.1%) | 23.95% (5.1%) | 20.98% (5.1%) |
| all unlocks, cleric | 22.45% | 22.85% | 16.35% |
| all unlocks, mage | 23.90% | 24.90% | 23.05% |
| all unlocks, ranger | 22.90% | 22.85% | 19.05% |
| all unlocks, rogue | 22.70% | 22.90% | 19.85% |
| all unlocks, warrior | 26.35% | 26.25% | 26.60% |

**Kept: basic rank-ups after the die's own skills** (as in v2.10.216). Every
calling stays within ±1 of today, so no number needs a retune. A 300-climb
probe shows how little they are drawn: 25 of 559 rank-ups taken were basic
skills. They come into play once the die's own skills reach their last rank,
or when the die has none.

Rejected: basic rank-ups first. A rank of a basic skill is worth less than a
rank of the die's own skills, so the climb gets harder: −2.7 points overall,
and the cleric drops 6.1 points.

The switch (`basicSkillsLive`) stays off until UX has a picture of the basic
faces as skills that the user has seen. Turning it on is that one line.
