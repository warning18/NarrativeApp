# Rules 34 (stun) and 35 (Descent Treasure): the built rules against the study

27 December 2026. Heads: `claude/core-2-stun-rule` @0a6ae2f62 (2.10.538) and
`claude/core-treasure` @bc1b5878d (2.10.539, on top of it). Job:
`test/sim_job_stun_rule_test.dart`, same seeds as the studies.

## Rules 35, the Descent (4,000 a calling)

All 40 blocks of 1,000 give the wins of round seven exactly.

| Wins, % | Warrior | Mage | Rogue | Cleric | Ranger | Average |
|---|---|---|---|---|---|---|
| Every unlock | 32.65 | 42.02 | 25.68 | 26.80 | 31.52 | 31.74 |
| No unlock | 4.22 | 7.53 | 2.05 | 5.45 | 2.38 | 4.33 |

The Tower is unchanged by rules 35 (4 blocks of 1,000 equal to rules 34's).

## Rules 34, the Tower

| Player | Climbs | Wins | Cap |
|---|---|---|---|
| New, any calling | 16,000 | 629 (3.93 %) | 4 % |
| Every unlock, cleric | 8,000 | 1,589 (19.86 %) | |
| Every unlock, mage | 4,000 | 902 (22.55 %) | |
| Casts every spell, cleric | 2,400 | 555 (23.13 %) | 27 % |

The Descent on rules 34 alone: seeds 1 to 1,000 equal to the study (335, 408,
284, 338 for the warrior, mage, rogue and ranger). The cleric at x1.01 without
rules 35 was not measured.

Guards: `qa_stun_rule_test`, `qa_descent_treasure_test`, `qa_vica_tip_tap_test`.
