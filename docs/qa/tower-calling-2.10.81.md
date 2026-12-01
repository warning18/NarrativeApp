# The Tower by calling (v2.10.81, rules 9): the callings on the same seeds

**Corrected 1 December 2026.** The first version of this note (#1284) had each calling play a *different* slice of the seeds (calling = seed % 5), so every per-calling cell carried the noise of its slice (about ±1.6 points at 400 climbs): its "warrior is worse with the pouches" was that noise. This version has **every calling play the same 2,000 seeds** (`TOWER_SWEEP_CROSS=1`; the people are drawn by the seed, so it is the same people too), at each Heat, pouches off and on: **10,000 climbs a calling, 120,000 in all**, and every win rate carries its 95% half-width (about ±1.3 to ±1.7 points at Heat 0). No `lib/` edit.

CSVs to chart, in `tower-calling-2.10.81/`: `calling_floor.csv` (a row per pouches x calling x floor 1-30, Heat 0: fights, rounds per fight median and mean, share reaching the floor, share dying there, dying given reached, damage dealt per round (est.) and taken (net)); `calling_heat.csv` (a row per pouches x calling x Heat 0-5: win rate and its 95% half-width, rounds per won climb, rounds per fight, **minutes per win (est.)**, median death floor); `calling_summary.csv` (a row per pouches x calling, with the win and reach-20 half-widths); `report.md` (tables).

**Measured**: rounds, fights, who reaches and dies on a floor, the health a won fight cost. **Estimated**: *damage dealt a round* (the foes' base health x the chapter and floor curve x the calling's scale, over the rounds of won fights: no Elite, affix or refight scaling, so compare callings, do not read it as an absolute; the engine does not report damage dealt: Core adding `damageDealt` and `damageTaken` to `SimFightOutcome` and `TowerFightRecord` would make it exact), *damage taken a round* is the health a **won** fight cost, net of heals and potions, and *minutes per win* use the speed sweep's time model (`tower-speed-2.10.79.md`).

## The five callings, Heat 0, every unlock

| pouches | calling | win% (±95%) | rounds a fight: floors 1-10 / 11-20 / 21-30 / boss+warden | dealt / round (est.) | taken / round (net) | max health (floors 1-3) | median death floor | dies before 10 | reaches 20 (±) | deadliest foe (deaths in 2,000) |
|---|---|---|---|---|---|---|---|---|---|---|
| off | cleric | **15.2 ±1.6** | 5.1 / 7.0 / 8.0 / 10.1 | 13.2 | 2.2 | 66 | 20 | 9.3% | 59.0 ±2.2 | claimant Morrow (216) |
| off | rogue | 12.8 ±1.5 | 4.7 / 6.3 / 7.2 / 10.0 | 11.1 | 2.2 | 52 | 18 | 12.1% | 50.6 ±2.2 | claimant Morrow (302) |
| off | warrior | 11.2 ±1.4 | 5.5 / 6.8 / 7.2 / 10.3 | 9.8 | 2.4 | 62 | 19 | 13.7% | 52.2 ±2.2 | claimant Morrow (315) |
| off | **mage** | 10.5 ±1.3 | **4.0 / 5.5 / 6.7 / 8.0** | 10.1 | 1.9 | **38** | 17 | 13.8% | 47.5 ±2.2 | void sovereign (194) |
| off | ranger | 10.5 ±1.3 | 5.3 / 6.6 / 7.0 / 10.6 | 10.4 | 2.0 | 54 | **16** | **16.2%** | 48.0 ±2.2 | claimant Morrow (351) |
| on | cleric | **18.2 ±1.7** | 5.1 / 6.7 / 7.7 / 10.0 | 13.8 | 1.5 | 66 | 20 | 7.2% | 65.2 ±2.1 | claimant Morrow (225) |
| on | rogue | **18.1 ±1.7** | 4.7 / 6.3 / 7.2 / 10.1 | 11.3 | 1.6 | 52 | 20 | 6.8% | 60.5 ±2.1 | claimant Morrow (385) |
| on | **mage** | 13.8 ±1.5 | **4.1 / 5.5 / 6.7 / 8.2** | 10.1 | 1.3 | **38** | 19 | 9.2% | 54.9 ±2.2 | void sovereign (202) |
| on | warrior | 13.6 ±1.5 | 5.4 / 6.7 / 7.2 / 10.3 | 10.2 | 1.8 | 62 | 20 | 6.6% | 64.8 ±2.1 | claimant Morrow (438) |
| on | ranger | 12.6 ±1.5 | 5.5 / 6.7 / 7.1 / 10.8 | 10.3 | 1.5 | 54 | 19 | 14.4% | 53.8 ±2.2 | claimant Morrow (405) |

## Is the mage overkill? No: a glass cannon whose win rate is at the bottom, not the middle

- **It kills 15 to 25% faster than the others** (4.0 rounds a fight on floors 1 to 10 against 4.7 to 5.5; 8.0 against 10.0 to 10.6 on bosses and wardens) **with 38 health** (the cleric 66, the warrior 62, the rogue 52, the ranger 54).
- **Its win rate is the lowest (10.5% ±1.3), tied with the ranger**, with the pouches off, and joint third (13.8%) with them on. With the corrected slices it is not "middling": the earlier 11.8% was a kind slice.
- **It is not the most fragile any more**: the ranger dies before floor 10 more often (16.2% off, 14.4% on) and has the lowest median death floor (16); the mage is 13.8% and floor 17, level with the warrior (13.7%). The mage's weakness is reaching floor 20 (47.5%, the lowest, the ranger 48.0%); its strength is the **floor-20 boss** (6.4% of its climbs end there against 10.8% cleric, 15.1% rogue, 15.8% warrior, 17.6% ranger) and its fault the **top**: it dies on floor 30 in **9.7% of climbs off, 10.1% on**, the most of any calling, to the void sovereign.
- It faces foes with about 56% of the cleric's health per fight on floors 1 to 10 (dealt per round x rounds: 40 against 67): the calling scale already pays for its speed. **Verdict: a fast glass cannon, balanced; not overkill.** The strong calling is the cleric (15.2% off) and, with the pouches on, the rogue (18.1%).

## What else the same-seed numbers say

- **The pouches help every calling** (off to on: cleric +3.0, rogue **+5.3**, mage +3.3, warrior **+2.4**, ranger +2.1; the warrior is not worse, as the first version said). The ranger gains least and is last on (12.6 ±1.5).
- **The floor-20 boss is the wall of the rogue, warrior and ranger**: 15.1 / 15.8 / 17.6% of their climbs end there off, **19.2 / 21.9 / 20.2%** on (the pouches carry more of them to it). The cleric and the mage lose 6 to 11% there.
- **Win rate by Heat** (pouches off, Heat 0 to 5): cleric 15.2 / 12.6 / 8.0 / 6.5 / 4.1 / 0.2; rogue 12.7 / 8.8 / 7.2 / 4.4 / 2.5 / 0.1; warrior 11.2 / 8.7 / 7.0 / 5.1 / 2.9 / 0.1; mage 10.5 / 8.9 / 7.7 / 5.6 / 3.4 / 0.05; ranger 10.5 / 7.5 / 6.5 / 4.5 / 2.7 / 0.25. **Ash (Heat 5) is out of reach for all five** (1 to 7 wins in 2,000). With the pouches on: cleric 18.2 / 15.8 / 10.2 / 9.3 / 6.1 / 0.35; rogue 18.1 / 14.0 / 11.7 / 8.3 / 5.2 / 0.15; mage 13.8 / 11.9 / 9.5 / 7.0 / 3.9 / 0.35; warrior 13.6 / 11.9 / 10.7 / 6.7 / 4.6 / 0.3; ranger 12.6 / 10.6 / 8.8 / 6.4 / 5.1 / 0.3.
- **Minutes of play per win (estimated, Heat 0)**: off: cleric 141, rogue 142, mage 157, ranger 170, warrior 177; on: rogue 116, cleric 127, mage 135, ranger 159, warrior 167.

## How to compare callings from now on

Use the same seeds for every calling (`TOWER_SWEEP_CROSS=1`), 1,500+ climbs a calling, and read a difference under about 2 points as noise at Heat 0 (the half-width of one cell is 1.3 to 1.7; a paired difference on the same seeds is somewhat tighter). The default sweep (one calling a seed) is for the totals, not for comparing callings.
