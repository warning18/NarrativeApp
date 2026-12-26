# The callings after R1 (v2.10.100: rare cards, fuse, filler refill, the calling touch-up), on the same seeds

Same method as the corrected `tower-calling-2.10.81.md`: **every calling plays the same 2,000 seeds** at every Heat (`TOWER_SWEEP_CROSS=1`; 10,000 climbs a calling, 120,000 in all), the bot's own rule, every unlock, with the **app's switches ("live": the clan and loot pouches on)** and, as a reference, the pouches forced off; win rates carry their 95% half-width. No `lib/` edit. CSVs in `tower-rare-2.10.100/`: `calling_floor.csv`, `calling_heat.csv` (win rate and ±, rounds, estimated minutes per win), `calling_summary.csv`, `report.md`.

**The harness check first**: the sweep's greedy (`sweepBotIndex`, with #1303's rare and fuse branch) and `playTowerRun`'s own rule agree on all **300 climbs** (Heat 0 and 3, every unlock) with no divergence, on rules 11 where 132 tables carried rare cards; one copy of the rare branch, no double-take. The ladder guard, the sweep slice, dead cards, the rules flip and the live pin pass on main. **No problem found in 120,000 climbs.**

## The spread: met, by a wide margin, with the pouches on (the app)

| win% (±95%) | cleric | mage | rogue | warrior | ranger | spread (max - min) | mean |
|---|---|---|---|---|---|---|---|
| **live, Heat 0** | 16.4 ±1.6 | 17.5 ±1.7 | 17.4 ±1.7 | 17.7 ±1.7 | 16.2 ±1.6 | **1.5** | 17.0 |
| live, Heat 1 | 14.6 ±1.5 | 15.3 ±1.6 | 12.9 ±1.5 | 12.9 ±1.5 | 14.2 ±1.5 | 2.4 | 14.0 |
| live, Heat 2 | 8.9 ±1.2 | 10.9 ±1.4 | 10.8 ±1.4 | 9.9 ±1.3 | 11.3 ±1.4 | 2.4 | 10.4 |
| **live, Heat 3** | 7.5 ±1.2 | 8.1 ±1.2 | 7.5 ±1.2 | 7.0 ±1.1 | 8.4 ±1.2 | **1.4** | 7.7 |
| live, Heat 4 | 5.2 ±1.0 | 4.6 ±0.9 | 4.7 ±0.9 | 4.6 ±0.9 | 6.7 ±1.1 | 2.1 | 5.2 |
| live, Heat 5 | 0.2 | 0.2 | 0.0 | 0.1 | 0.3 | 0.3 | 0.2 |
| pouches off, Heat 0 | 11.9 ±1.4 | 13.6 ±1.5 | 11.6 ±1.4 | 15.9 ±1.6 | 13.7 ±1.5 | 4.3 | 13.3 |
| pouches off, Heat 3 | 6.5 ±1.1 | 8.2 ±1.2 | 4.3 ±0.9 | 6.0 ±1.0 | 6.8 ±1.1 | 3.9 | 6.4 |

Core's target (a spread of 3 or less at Heat 0 and 3) is **met with the pouches on, the app as it ships: 1.5 and 1.4 points, inside the noise of one cell (±1.6)**: no calling is distinguishable from another at Heat 0 or 3. With the pouches forced off (not what the app runs) it is 4.3 and 3.9, the warrior ahead at Heat 0 and the rogue behind at Heat 3. (Before R1, with the pouches on and the same method, the spread at Heat 0 was cleric 18.2, rogue 18.1, warrior 13.6, mage 13.8, ranger 12.6: 5.6.)

## The Heat steps (mean win rate of the five callings, live)

| Heat | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| mean win % | 17.0 | 14.0 | 10.4 | 7.7 | 5.2 | **0.16** |
| step (points) | | 3.0 | 3.6 | 2.7 | 2.5 | **5.0** |

(Pouches off: 13.3 / 10.2 / 8.1 / 6.4 / 3.8 / 0.14, steps 3.1, 2.1, 1.8, 2.6, 3.7.) **Every step costs 2.5 points or more with the app's switches**, Embers, Smoke, Flame and Pyre included (Flame at Heat 3 is 2.7 on the five callings' mean on 10,000 climbs: the 1.7 that Core pinned in the ladder guard is the bot's-own-hero slice of 600 seeds and its noise); the last step, **Ash, takes the whole remaining top** (5.2% to 0.16%): it is still out of reach for all five callings (0 to 6 wins in 2,000 each), unchanged by R1.

## What is left of the calling differences (Heat 0, live)

- **Wins are level, the paths are not.** The **ranger is the one that dies early**: before floor 10 in 14.4% of its climbs against 7.0 to 9.1% for the others, median death floor 18 (cleric and warrior 20), and the lowest share reaching floor 20 (53.5%, the warrior 63.6%, the cleric 62.6%); it makes up for it in the later floors (its win rate 16.2%). The **mage** is still the glass cannon (38 health, 4.1 rounds a fight on floors 1 to 10 against 4.9 to 5.6, 8.2 on bosses and wardens against 10.1 to 11.0) and dies most on **floor 30 (11.8%) to the void sovereign**; the warrior loses 15.9% of its climbs on floor 30 (the void sovereign: 319 deaths) and the rogue and ranger on the **floor-20 boss** (15.2 and 13.3%).
- **Pouches off, the warrior led (15.9%) and the rogue trailed (11.6%)**; with them on neither stands out. Minutes per win (estimated) are in `calling_heat.csv`.
