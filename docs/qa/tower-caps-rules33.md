# The Tower's win caps on rules 33 (26 December 2026)

Measured for 2.10.530 on Core's `c14d2dca8`, Heat 0, the same seeds on rules
32 and on rules 33.

| Player | Cap | Seeds | Rules 32 | Rules 33 |
|---|---|---|---|---|
| New player (no unlocks) | 4 % | 1 to 8000 (the guard's) | 3.83 % (306) | 3.76 % (301) |
| | | 8001 to 16000 | 4.03 % (322) | 4.14 % (331) |
| | | all 16,000 | 3.93 % (628) | 3.95 % (632) |
| Careful mage (all unlocks) | 25 % | 1 to 8000 | 22.64 % (1811) | 22.80 % (1824) |
| Careful cleric (all unlocks) | 27 % | 1 to 8000 | 24.41 % (1953) | 24.36 % (1949) |

The careful player is the better of its two card policies, as in
`test/tower_careful_pin_test.dart`.

Rules 33 moves none of them. The new player sits right at its cap (one
standard error on 16,000 seeds is about 0.15 point).

**The Manager's rule from here:** a change that touches a new player's climb
is read on 16,000 seeds (1 to 16000), old against new. The cap and its guard
(`test/qa_tower_new_player_cap_test.dart`, 8,000 seeds) stay as they are.
How: `RC=any RU=none RR=<rules> RS=<first seed> RN=1000 ROUT=<file> flutter
test test/sim_job_elite_told_test.dart` (in the repository from 2.10.530).
