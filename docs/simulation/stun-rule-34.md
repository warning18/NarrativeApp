# Rules 34: the stun rule and its counterweight (#1842)

On a climb or a descent begun on rules 34, a round lost to a stun or a freeze
is never followed by another: what would cost the next one falls off as it
opens. From floor or depth 6 every foe has more health, by calling
(`lib/data/tower/tower_stun_rule.dart`), so that wins stay where they were.

| Calling | Tower | Descent |
|---|---|---|
| Warrior | x1.02 | x1.02 |
| Mage | x1.03 | x1.03 |
| Rogue | x1.01 | x1.01 |
| Cleric | x1.03 | x1.01 |
| Ranger | x1.01 | x1.01 |

Wins, in %, on the same seeds. "Rule alone" has no counterweight.

| Player | Before | Rule alone | Rules 34 |
|---|---|---|---|
| New, any calling, 16,000 climbs | 3.95 | 4.42 | 3.93 |
| Every unlock, warrior, 8,000 | 25.98 | | 26.14 |
| Every unlock, mage | 22.45 | | 22.48 |
| Every unlock, rogue | 28.40 | | 28.69 |
| Every unlock, cleric | 19.69 | | 19.86 |
| Every unlock, ranger | 25.05 | | 25.51 |
| Descent, warrior, 4,000 | 32.17 | 34.17 | 33.00 |
| Descent, mage | 42.00 | 43.15 | 41.00 |
| Descent, rogue | 25.27 | 25.75 | 25.50 |
| Descent, cleric (measured at x1.03) | 27.30 | 27.62 | 26.62 |
| Descent, ranger | 30.93 | 32.10 | 31.23 |

The cleric's Descent number was then set to x1.01.

## The player who casts every spell

The careful caps (`tower_careful_cleric_cap_test.dart`,
`tower_careful_pin_test.dart`) read a player who casts every spell their mana
pays. The cleric then loses more to x1.03 than the table above shows
(3,600 climbs; rule alone 4,800; paired, 95%):

| Foes' health | Change in wins, casting cleric | Every unlock, cleric (was 19.69) | New player (cap 4.0) |
|---|---|---|---|
| x1.00 | +1.00 ± 0.44 | | |
| x1.01 | -0.28 ± 0.66 | 21.10 | 4.01 |
| x1.03 (shipped) | -1.64 ± 0.83 | 19.86 | 3.93 |

The casting mage at x1.03: -0.28 ± 0.99.

Run it again: `test/sim_job_stun_rule_test.dart` (RC, RU, RDESC, RHEAT, RS,
RN, ROUT).
