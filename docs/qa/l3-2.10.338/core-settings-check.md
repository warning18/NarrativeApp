# Core's Heat 0 / Heat 3 figures, reproduced (L3 2.10.338)

`TOWER_SWEEP_SPELLFIRST=1 TOWER_SWEEP_COUNT=600 TOWER_SWEEP_FIRST=1 TOWER_SWEEP_HEATS=0,3 TOWER_SWEEP_POLICIES=greedy,spell TOWER_SWEEP_UNLOCKS=all TOWER_SWEEP_CROSS=1`,
one calling a process, main v2.10.338 (12,000 climbs). Win %, 600 seeds a cell:

| calling | H0 greedy | H0 spell | H0 better | H3 greedy | H3 spell | H3 better |
|---|---|---|---|---|---|---|
| cleric | 11.7 | 15.7 | 15.7 | 4.0 | 5.2 | 5.2 |
| mage | 13.5 | 11.2 | 13.5 | 6.8 | 5.0 | 6.8 |
| ranger | 12.5 | 8.5 | 12.5 | 4.7 | 3.8 | 4.7 |
| rogue | 11.3 | 10.7 | 11.3 | 2.3 | 2.5 | 2.5 |
| warrior | 10.5 | 9.7 | 10.5 | 1.8 | 2.0 | 2.0 |
| **max / mean of the better** | | | **15.7 / 12.7** | | | **6.8 / 4.2** |

Core's figures (15.7 / 12.7 and 6.8 / 4.2) are these, to the digit. Pooled over both policies: 11.5% at Heat 0, 3.8% at Heat 3.
