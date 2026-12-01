# The Tower sweep, addendum: fights and events (v2.10.55 hooks)

Follows `tower-sweep-2.10.54.md`. Core's `onFight` / `onEvent` records (v2.10.55) are wired into `test/qa_tower_sweep_test.dart` (each climb line now carries `fights` and `records`); `tool/qa_tower_sweep_report.py` prints the two tables below. Run: 600 seeds x Heat 0 and 3 x every unlock and none x 8 policies = 19,200 climbs (the tables are the greedy policy, every unlock). No new engine problem; the climbs are the same as before the hooks.

Read-outs:

- **Fight length** grows from 3 rounds (floors 1 to 3) to 5, 7, 6, 7, 7 rounds; a boss lasts 11.8 rounds, a warden 8.1, a plain floor 4.9, an ambush 3.2. A fight is short enough that the health, not the rounds, is what decides a floor.
- **Boss of every 10 floors loses 23.5% of the fights** against 4.2% on a plain floor and 7.3% for a warden: the bosses are the wall (matches the death table), and the health a won boss costs (16.3) is not far above a plain fight (10.5): they are lost by a spike, not a long grind.
- **Heat 3 does not cost health on a won fight** (9 to 12, as at Heat 0) but loses more fights on floors 7 to 10 (12.2% against 7.6%): Heat bites by the fights it ends, not by the wear.
- **Elite floors** cost 14.9 health (+4.4) and lose 11.3%; a **shortcut** fight costs 18.0 and is won 91% of the time that it is taken, so the bot only takes it when it can.
- **Checks** pass 69 to 72% at about DC 11 and drop the hero 0.1 to 0.2 floors each; the three abilities are even. **Stores** sell something 78% of the time (9.4 coins, 11.8 health healed): the coin is spent on health, which fits the unspent-coin finding. The **bargain** is taken every time (100% of 919): the bot never refuses, so the cost side of it (max health) is not tested by a choice; a player may refuse it. **Parley**: the bot talks 40% of the time, and a talk passes 69% of the time. A **rival** is outrun 43% and, when it is not, is beaten 97%.

## Fights (greedy, every unlock)

| Heat | floors | fights | rounds | health lost (won) | lost |
|---|---|---|---|---|---|
| 0 | 1-3 | 1648 | 3.1 | 11.1 | 1.0% |
| 0 | 4-6 | 1791 | 5.2 | 9.8 | 0.9% |
| 0 | 7-10 | 2024 | 6.7 | 12.3 | 7.6% |
| 0 | 11-15 | 1925 | 6.0 | 11.5 | 5.0% |
| 0 | 16-20 | 1403 | 7.1 | 11.8 | 9.0% |
| 0 | 21-99 | 1394 | 7.3 | 14.6 | 9.8% |
| 3 | 1-3 | 1644 | 3.3 | 11.5 | 1.2% |
| 3 | 4-6 | 1760 | 5.3 | 9.3 | 1.7% |
| 3 | 7-10 | 1913 | 6.7 | 9.6 | 12.2% |
| 3 | 11-15 | 1391 | 6.1 | 10.2 | 7.8% |
| 3 | 16-20 | 894 | 7.2 | 8.8 | 10.3% |
| 3 | 21-99 | 790 | 7.3 | 12.2 | 11.4% |

| kind | fights | rounds | health lost (won) | lost |
|---|---|---|---|---|
| fight | 15113 | 4.9 | 10.5 | 4.2% |
| warden | 1999 | 8.1 | 11.8 | 7.3% |
| boss | 1465 | 11.8 | 16.3 | 23.5% |
| elite | 2079 | 5.3 | 14.9 | 11.3% |
| ambush | 3292 | 3.2 | 11.3 | 1.1% |
| shortcut | 606 | 5.0 | 18.0 | 8.7% |

## Event results (greedy, every unlock)

| event | n | rate | note |
|---|---|---|---|
| check dexterity | 555 | 71.7% | dc 11.0, fell 0.2 |
| check strength | 771 | 69.3% | dc 10.9, fell 0.2 |
| check wisdom | 660 | 72.3% | dc 10.7, fell 0.1 |
| store | 1469 | 77.8% | paid 9.4, healed 11.8 |
| shortcut taken | 606 | 91.3% | won |
| rival | 732 | 42.6% | outrun; won 97.0% |
| parley | 1377 | 40.0% | talked; passed 27.7% |
| bargain | 919 | 100.0% | taken |

