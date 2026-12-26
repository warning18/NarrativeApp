# The Tower on the bot, ruleset 6 (v2.10.56): what moved since v2.10.54

Same matrix as `tower-sweep-2.10.54.md`: 57,600 climbs (seeds 1 to 600 x Heat 0 to 5 x no unlocks / every unlock x 8 ways to take cards), the same invariant checks and save-and-read-back on every 8th seed, plus 120 careers, now with Core's fight and event records. Full tables: `tower-sweep-2.10.56/report.md`, careers `tower-sweep-2.10.56/careers.json`. No `lib/` edit. The four Tower guards (`qa_tower_live_pin`, `heat`, `boss_win`, `coins`) pass on main 40eb1af4.

## Bugs

**None.** 57,600 climbs, 0 errors, no stuck or impossible state, no repeated gift, resume identical, gambles reveal what they drew; every floor event is held. The spell-only Level Up slot and the new callings produce no state the bot cannot finish.

## What moved (greedy, 600 seeds a cell; 2.10.54 -> 2.10.56)

| | 2.10.54 | 2.10.56 |
|---|---|---|
| Heat 0, every unlock: top / reach 20 / median floor | 9.3% / 43.0% / 17 | **10.8% / 46.5% / 18** |
| Heat 1 Embers | 4.2% / 32.0% | **10.2% / 45.5%** |
| Heat 2 Smoke | 4.2% / 29.3% | **9.3% / 41.5%** |
| Heat 3 Flame | 4.3% / 27.0% | **6.0% / 34.7%** |
| Heat 4 Pyre | 1.7% / 24.7% | **4.0% / 30.5%** |
| Heat 5 Ash | 1.3% / 20.5% | **1.8% / 26.0%** |
| no unlocks, Heat 0: top / reach 20 | 0.2% / 3.5% | 0.2% / 3.8% |
| no unlocks, ends before floor 5 / before floor 10 | 23% / 72% | **10.5% / 67%** |
| marks a climb (Heat 0 / 5, every unlock) | 26 / 41 | **35 / 59** |
| shop (665 marks) on climb, Heat 0 / climbing the Heat | 31 / 29 | **22 / 21** |
| tree of ten on climb / first top win on climb | 14 / 19 | **10 / 13** |

Elf, every unlock (top / reach 20): 0.4% / 14% -> **5.7% / 32%**. Callings (every unlock, all Heats, top / reach 20): cleric 11.8 / 49.6, mage 6.9 / 36.0, warrior 6.9 / 34.7, ranger 5.8 / 31.0, rogue 3.6 / 36.0 (was 5.6 / 4.9 / 4.6 / 4.6 / 1.2 top).

## Do the earlier findings hold?

1. **Elf (#1240): fixed on top.** Top 5.7% against 6.5 to 8.0% for the other people (orc 6.5, human and voidkin 7.5, dwarf 8.0), reach 20 32% against 35 to 43%. One thing remains with no unlocks: the elf ends before floor 5 in **18.2%** of climbs against 6.7 to 11.2% for the others (the thin elf is still the early victim).
2. **Heat is now a ladder (the finding is closed).** Top 10.8 / 10.2 / 9.3 / 6.0 / 4.0 / 1.8%, reach 20 46.5 / 45.5 / 41.5 / 34.7 / 30.5 / 26.0%: each step costs something, no cliff. Embers is nearly free (-0.6 top), which may be the intent; Ash costs most (a 6x drop in top from Smoke).
3. **The opening (#1242): floor 4 is no longer the wall, floors 8 to 10 are.** With no unlocks floor 4 ends 4.2% of climbs (13.7% before), floors 1 to 3 together 6.4%; but floor 8 ends 17.7%, floor 9 15.7% and the boss of floor 10 14.3%: 67% still end before floor 10 (72% before). The mage's first floors are healed (floors 1 to 3: 9.2% -> 1.7% with every unlock; before floor 5 with no unlocks 17.5%, rogue 6.3%, warrior 9.2%, from 30 / 25 / 14%).
4. **Rogue and ranger on the floor-10 boss (#1241): not fixed.** The boss of 10 ends 16.4% of rogue and 19.2% of ranger climbs (warrior 13.1, mage 14.6, cleric 5.7), against 14.6 and 17.9 before. The rogue is the weakest top (3.6%, a third of the cleric's); the cleric is the strongest on every number (top 11.8%, reach 20 49.6%), 3x the rogue.
5. **Level Up cards.** The die card is gone (the `die` policy now equals greedy). The **spell card is now worth taking**: forced, top 14.3% against 10.8% (+3.5 points, about 2.6 sigma at 600 seeds) and reach 20 49.2% against 46.5%; the bot's greedy rule takes it **0 of 25,036 deals**. Either the bot's choice rule should take it (a Core change to `towerBotChoice`; it would raise every bot number by a few points) or the card is under-offered to the player. Gamble policy: 9.0% (-1.8).
6. **Coins: unchanged.** 55% of the coins earned are still never spent (25.7 of 47.1 a climb; 51.6 of 94.5 in a won climb). Stores sell something 78% of the time and heal 12.6; the bargain is still taken 100% of 2,894 offers (the bot never refuses, so its cost is never tested by a choice).

## Fights and events (hooks, every unlock, greedy)

Rounds by floor band at Heat 0: 3.0, 4.9, 6.8, 6.0, 7.1, 7.4. Boss 11.3 rounds and **21.8%** of boss fights lost (23.5% before), warden 7.7 rounds / 6.4% lost, plain floor 4.9 / 4.0%, ambush 3.1 / 0.5%, **elite 9.9% lost (11.3%)**, shortcut fights 6.8% lost and 19.4 health. Floors 7 to 10 lose 6.3% at Heat 0 (7.6%) and 9.4% at Heat 3 (12.2%). The three checks pass 69 to 71%; a rival is outrun 39% and beaten 98% when not; a parley is talked 41% and passes 28%.

## Top findings for ruleset 6

1. **Floors 8 to 10 are the new opening wall** (floor 8: 17.7%, 9: 15.7%, boss 10: 14.3% of no-unlock climbs; 67% die before 10). It replaced floor 4; the early health work was spent where the player was already safe.
2. **Rogue and ranger are the weak callings, and the floor-10 boss is why** (16.4% / 19.2% of their climbs end on it); rogue's top is 3.6%, cleric's 11.8%.
3. **The spell card should be taken by the bot's rule** (+3.5 points of top forced); today it is dealt 25,036 times and taken never.
4. **Coin sinks unchanged**: 55% unspent; the bargain is always taken by the bot.
5. **The elf is fixed at the top but still the early victim with no unlocks** (18.2% end before floor 5, double the rest).

Good news worth keeping: the Heat ladder is smooth, the elf no longer an outlier, progression 30% faster (shop on climb 22, first top win on climb 13), the floor-4 wall and the mage's opening are gone.

## Repeat

`TOWER_SWEEP_OUT=sweep.jsonl TOWER_SWEEP_COUNT=600 TOWER_SWEEP_HEATS=0,1,2,3,4,5 flutter test test/qa_tower_sweep_test.dart --plain-name "the Tower sweep"` (about 9 minutes), `TOWER_CAREER_OUT=careers.json ... --plain-name "the Tower careers"`, then `python3 tool/qa_tower_sweep_report.py sweep.jsonl`. The pouch (ruleset 7) is swept the same way before its flip.
