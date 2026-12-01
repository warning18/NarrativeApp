# The Tower by calling (v2.10.81, rules 9): is the mage overkill? and every calling, floor by floor and Heat by Heat

The user's questions, through the Manager. No `lib/` edit. Source: 24,000 climbs (2,000 seeds x Heat 0 to 5 x the bot's own run, every unlock; 400 climbs of each calling at each Heat), pouches **off** (the app) and **on**. CSVs to chart, in `tower-calling-2.10.81/`:

- `calling_floor.csv`: a row per pouches x calling x floor 1 to 30 (Heat 0): fights, rounds per fight (median, mean), the share of climbs that reach the floor, the share that die there (and of those who reach it), damage per round dealt (est.) and taken (net).
- `calling_heat.csv`: a row per pouches x calling x Heat 0 to 5: win rate, rounds per won climb, rounds per fight, **minutes per win (ESTIMATED)**, median death floor.
- `calling_summary.csv`: the mage question, a row per pouches x calling. `report.md`: the same as tables.

**Measured**: rounds, fights, who reaches and dies on a floor, the health a won fight cost. **Estimated, flagged**: (1) *damage dealt a round*: the foes' base health x the chapter and floor curve x the calling's own scale, over the rounds of won fights (no Elite, affix or refight scaling, so read it to compare callings, not as an absolute; the engine's fight does not report damage dealt: asking Core for `damageDealt` and `damageTaken` in `SimFightOutcome` and `TowerFightRecord` would make it exact); (2) *damage taken a round* is the health a **won** fight cost, net of heals and potions (a lost fight hands the health back); (3) *minutes per win* use the speed sweep's time model (`tower-speed-2.10.79.md`: 2.7 s a round + one 2.25 s reroll, 0.8 s a tap, tables weighed in 5 s) and are the minutes of play across all the calling's climbs divided by its wins.

## The mage: a glass cannon, not overkill (Heat 0, every unlock)

| pouches | calling | win% | rounds a fight: floors 1-10 / 11-20 / 21-30 / boss+warden | dealt / round (est.) | taken / round (net) | max health (floors 1-3) | median death floor | dies before floor 10 | reaches 20 | deadliest foe |
|---|---|---|---|---|---|---|---|---|---|---|
| off | cleric | 13.8 | 5.2 / 7.0 / 8.1 / 10.1 | 13.2 | 2.1 | 66 | 20 | 11.5% | 58.8% | inquisition soldier (45) |
| off | **mage** | 11.8 | **3.9 / 5.4 / 6.6 / 7.9** | 10.0 | 1.9 | **38** | **17** | **15.8%** | **47.8%** | inquisition soldier (41) |
| off | rogue | 12.0 | 4.7 / 6.3 / 7.0 / 10.0 | 11.1 | 2.2 | 52 | 18 | 11.0% | 50.2% | claimant Morrow (66) |
| off | warrior | 10.8 | 5.6 / 6.8 / 7.0 / 10.4 | 9.8 | 2.4 | 62 | 19 | 14.5% | 55.0% | claimant Morrow (72) |
| off | ranger | 8.8 | 5.3 / 6.7 / 6.9 / 10.6 | 10.4 | 2.0 | 54 | 18 | 13.8% | 49.8% | claimant Morrow (75) |
| on | cleric | 21.0 | 5.1 / 6.7 / 7.6 / 9.9 | 14.0 | 1.4 | 66 | 20 | 9.2% | 64.5% | claimant Morrow (42) |
| on | **mage** | 15.0 | **4.0 / 5.5 / 6.8 / 8.2** | 10.2 | 1.3 | **38** | 19 | 11.2% | 55.0% | void sovereign (44) |
| on | rogue | 18.0 | 4.7 / 6.4 / 7.1 / 10.2 | 11.3 | 1.5 | 52 | 20 | 6.0% | 63.8% | claimant Morrow (80) |
| on | warrior | **8.8** | 5.4 / 6.7 / 7.1 / 10.3 | 10.0 | 1.8 | 62 | 20 | 7.5% | 64.2% | claimant Morrow (105) |
| on | ranger | 12.0 | 5.5 / 6.8 / 7.1 / 10.8 | 10.3 | 1.5 | 54 | 20 | 11.5% | 56.5% | claimant Morrow (92) |

**The mage kills 25 to 30% faster than any other calling** (3.9 rounds a fight on floors 1 to 10 against 4.7 to 5.6; 7.9 against 10.0 to 10.6 on bosses and wardens) **but is the most fragile**: 38 health at the start (the cleric 66, the warrior 62), the **lowest median death floor (17)**, the **most deaths before floor 10 (15.8%)** and the **lowest share reaching floor 20 (47.8%)**. Its win rate is middling (11.8%) only because it gets through the floor-20 boss better than everyone: it dies there in **8.5% of climbs against 16.5 to 18.8%** for the rogue, warrior and ranger (its boss fight is 7.9 rounds, not 10+). It also fights foes with less health: the calling's scale gives its foes about 56% of the cleric's per fight on floors 1 to 10 (dealt per round x rounds: 39 against 69; rogue 52, warrior and ranger 55), which is what the calling scale is for. So: **a glass cannon that the calling pass already balances, not an overkill**; its risk is the early and middle floors, its strength the bosses. With the pouches on, the mage gains less than the cleric and rogue (+3.2 against +7.2 and +6.0) and its death floor rises to 19.

## What else the numbers say

- **The floor-20 boss is the wall of every calling but the mage and the cleric**: 18.8% (ranger), 18.0% (warrior), 16.5% (rogue) of climbs end there with the pouches off; with the pouches on **26.2% of warrior and 23.0% of ranger climbs** (20.0% rogue) end on the floor-20 boss. Floor 30 ends 7 to 13.5%.
- **The warrior is the one calling the pouches make worse at Heat 0**: 10.8% off, **8.8% on** (every other calling gains 3 to 7 points), 26% of its climbs die on the floor-20 boss with them on. The warrior's Gear pouch drops its first piece (`towerGearPouchFirstDropByCalling`, a warrior-only entry): that is the likely cause, QA has not isolated it.
- **Heat by calling** (win rate, pouches off, Heat 0 to 5): cleric 13.8 / 11.8 / 8.2 / 6.2 / 4.5 / 0.2; mage 11.8 / 10.0 / 9.0 / 6.5 / 2.5 / 0.0; rogue 12.0 / 8.0 / 7.5 / 5.0 / 2.8 / 0.0; warrior 10.8 / 6.5 / 7.5 / 4.5 / 3.5 / 0.0; ranger 8.8 / 6.0 / 6.3 / 3.0 / 2.5 / 0.0. **Ash (Heat 5) is out of reach for all five** (0 to 1 wins in 400); minutes per win there are in the thousands (4,977 to 5,399 for the one win each).
- **Minutes per win (estimated, pouches off, Heat 0)**: mage 137, rogue 149, cleric 155, warrior 184, ranger 208; pouches on: cleric 109, rogue 120, mage 125, ranger 168, **warrior 254** (it wins least).
