Assumptions (seconds): tap 0.8, round_anim 2.7, reroll_anim 2.25, rerolls 1, floor_read 1.5, transition 0.4, think 5, think_fast 1.5, pouch_read 1, stat_read 2, gear_read 2, gamble_read 1.5, reroll_table 1.2, check 1.5, rival 1.5, shortcut 2, parley 3, bargain 3, store 3

## pouches live, all unlocks

| policy | n | win% | floor | rounds | taps | screens | min median (p10-p90) | min a win (median) | min a death (median) | min r=0 (median) | min per win |
|---|---|---|---|---|---|---|---|---|---|---|---|
| base | 2000 | 11.4 | 19.3 | 108 | 452 | 50 | 17.8 (7.3-30.7) | 29.7 | 16.7 | 12.8 | 163.7 |
| nore | 2000 | 8.1 | 18.9 | 107 | 442 | 49 | 17.6 (7.3-29.9) | 29.5 | 16.8 | 12.5 | 227.5 |
| skip_purse | 2000 | 8.1 | 18.9 | 107 | 438 | 49 | 17.6 (7.3-29.8) | 29.4 | 16.8 | 12.4 | 226.8 |
| skip_gamble | 2000 | 7.3 | 18.5 | 104 | 427 | 48 | 17.0 (7.1-29.6) | 29.6 | 16.3 | 12.1 | 241.5 |
| skip_purse+gamble | 2000 | 7.3 | 18.5 | 104 | 424 | 48 | 17.0 (7.0-29.5) | 29.5 | 16.2 | 12.1 | 240.8 |
| skip_purse+gamble+statPick | 2000 | 5.0 | 17.4 | 99 | 401 | 44 | 15.9 (6.8-28.6) | 30.5 | 15.4 | 11.3 | 339.1 |
| skip_statPick | 2000 | 5.5 | 17.9 | 102 | 419 | 45 | 16.7 (7.0-29.4) | 30.9 | 16.0 | 11.8 | 316.2 |
| skip_spell | 2000 | 5.0 | 17.0 | 97 | 398 | 44 | 15.4 (6.9-28.2) | 29.5 | 14.9 | 10.9 | 327.3 |
| skip_bundle | 2000 | 5.0 | 16.7 | 91 | 375 | 43 | 14.7 (6.3-28.1) | 28.5 | 14.1 | 10.4 | 316.6 |
| skip_gear | 2000 | 0.0 | 13.4 | 66 | 274 | 34 | 10.9 (6.1-17.6) | - | 10.9 | 7.8 | 22974.9 |
| speed | 2000 | 1.0 | 15.2 | 83 | 349 | 39 | 12.3 (5.9-23.0) | 28.8 | 12.2 | 8.5 | 1333.6 |
| first | 2000 | 1.8 | 15.4 | 84 | 350 | 39 | 12.5 (5.8-23.3) | 29.5 | 12.3 | 8.6 | 747.2 |
| refuse | 2000 | 0.0 | 9.7 | 46 | 181 | 24 | 6.8 (4.4-10.3) | - | 6.8 | 4.6 | 14308.1 |

## pouches live, none unlocks

| policy | n | win% | floor | rounds | taps | screens | min median (p10-p90) | min a win (median) | min a death (median) | min r=0 (median) | min per win |
|---|---|---|---|---|---|---|---|---|---|---|---|
| base | 2000 | 0.4 | 9.4 | 44 | 192 | 23 | 7.1 (3.0-13.7) | 26.3 | 7.1 | 5.1 | 1993.7 |
| nore | 2000 | 0.1 | 9.3 | 44 | 190 | 23 | 7.1 (3.0-13.4) | 23.8 | 7.1 | 5.1 | 15745.8 |
| skip_purse | 2000 | 0.1 | 9.3 | 44 | 189 | 23 | 7.1 (3.0-13.4) | 23.7 | 7.1 | 5.1 | 15721.2 |
| skip_gamble | 2000 | 0.0 | 9.1 | 43 | 184 | 23 | 6.9 (2.9-12.9) | - | 6.9 | 5.0 | 15260.8 |
| skip_purse+gamble | 2000 | 0.0 | 9.1 | 43 | 183 | 23 | 6.9 (2.9-12.9) | - | 6.9 | 5.0 | 15236.1 |
| skip_purse+gamble+statPick | 2000 | 0.0 | 8.8 | 42 | 177 | 21 | 6.8 (2.9-12.2) | - | 6.8 | 4.9 | 14756.2 |
| skip_statPick | 2000 | 0.0 | 9.0 | 43 | 184 | 22 | 7.0 (3.0-13.0) | - | 7.0 | 5.0 | 15274.2 |
| skip_spell | 2000 | 0.1 | 8.8 | 42 | 178 | 22 | 6.8 (3.0-12.3) | 25.8 | 6.8 | 4.9 | 7419.4 |
| skip_bundle | 2000 | 0.0 | 7.7 | 34 | 146 | 19 | 5.8 (2.6-9.6) | - | 5.8 | 4.2 | 12258.5 |
| skip_gear | 2000 | 0.0 | 5.6 | 25 | 102 | 13 | 4.2 (1.9-6.8) | - | 4.2 | 2.9 | 8623.1 |
| speed | 2000 | 0.0 | 7.7 | 36 | 154 | 19 | 5.6 (2.6-9.4) | - | 5.6 | 3.9 | 11802.6 |
| first | 2000 | 0.0 | 7.7 | 36 | 154 | 18 | 5.6 (2.5-9.4) | - | 5.6 | 3.9 | 11761.2 |
| refuse | 2000 | 0.0 | 4.9 | 22 | 86 | 11 | 3.3 (1.6-5.2) | - | 3.3 | 2.2 | 6785.5 |

## pouches on, all unlocks

| policy | n | win% | floor | rounds | taps | screens | min median (p10-p90) | min a win (median) | min a death (median) | min r=0 (median) | min per win |
|---|---|---|---|---|---|---|---|---|---|---|---|
| base | 2000 | 14.2 | 20.8 | 116 | 517 | 81 | 20.2 (9.4-32.8) | 31.4 | 18.8 | 14.5 | 147.1 |
| nore | 2000 | 10.2 | 20.6 | 118 | 514 | 81 | 20.2 (9.5-32.9) | 31.8 | 19.1 | 14.5 | 206.4 |
| skip_purse | 2000 | 10.8 | 20.8 | 120 | 515 | 82 | 20.7 (9.8-33.0) | 31.3 | 19.4 | 14.7 | 197.4 |
| skip_gamble | 2000 | 8.6 | 20.3 | 115 | 501 | 79 | 19.9 (9.3-32.2) | 31.9 | 18.9 | 14.2 | 239.4 |
| skip_purse+gamble | 2000 | 10.2 | 20.6 | 118 | 505 | 81 | 20.2 (9.7-32.5) | 31.2 | 19.0 | 14.5 | 205.2 |
| skip_purse+gamble+statPick | 2000 | 6.3 | 18.6 | 110 | 461 | 71 | 18.4 (8.2-31.1) | 31.0 | 17.8 | 13.1 | 303.1 |
| skip_statPick | 2000 | 5.5 | 18.4 | 108 | 464 | 71 | 18.3 (8.1-30.8) | 30.9 | 17.8 | 13.1 | 348.4 |
| skip_spell | 2000 | 7.0 | 19.6 | 113 | 490 | 77 | 19.4 (8.9-31.5) | 31.3 | 18.7 | 13.9 | 287.9 |
| skip_bundle | 2000 | 8.2 | 19.8 | 112 | 487 | 78 | 19.5 (8.3-31.9) | 30.8 | 18.6 | 14.0 | 243.8 |
| skip_gear | 2000 | 0.0 | 12.1 | 57 | 249 | 46 | 9.1 (5.9-16.7) | - | 9.1 | 6.6 | 20708.2 |
| speed | 2000 | 3.8 | 15.4 | 83 | 379 | 61 | 11.9 (6.0-25.9) | 28.4 | 11.3 | 8.4 | 374.9 |
| first | 2000 | 4.7 | 15.4 | 83 | 375 | 59 | 11.9 (6.0-25.7) | 28.0 | 11.2 | 8.4 | 301.4 |
| refuse | 2000 | 0.0 | 9.7 | 46 | 193 | 35 | 7.0 (4.6-10.5) | - | 7.0 | 4.8 | 14738.3 |

## pouches on, none unlocks

| policy | n | win% | floor | rounds | taps | screens | min median (p10-p90) | min a win (median) | min a death (median) | min r=0 (median) | min per win |
|---|---|---|---|---|---|---|---|---|---|---|---|
| base | 2000 | 0.3 | 10.7 | 52 | 243 | 41 | 8.6 (3.3-18.4) | 30.9 | 8.5 | 6.3 | 2821.3 |
| nore | 2000 | 0.3 | 10.7 | 53 | 243 | 41 | 8.7 (3.3-18.0) | 27.1 | 8.7 | 6.4 | 3296.3 |
| skip_purse | 2000 | 0.4 | 10.8 | 53 | 244 | 42 | 8.7 (3.3-18.1) | 29.0 | 8.7 | 6.4 | 2491.6 |
| skip_gamble | 2000 | 0.3 | 10.6 | 52 | 237 | 41 | 8.5 (3.2-17.6) | 31.0 | 8.5 | 6.3 | 3230.0 |
| skip_purse+gamble | 2000 | 0.5 | 10.7 | 52 | 239 | 41 | 8.6 (3.2-17.9) | 28.9 | 8.5 | 6.3 | 2175.1 |
| skip_purse+gamble+statPick | 2000 | 0.1 | 9.3 | 47 | 206 | 34 | 7.7 (3.1-14.8) | 30.4 | 7.7 | 5.7 | 8511.4 |
| skip_statPick | 2000 | 0.1 | 9.4 | 47 | 211 | 35 | 7.8 (3.2-15.3) | 29.2 | 7.8 | 5.7 | 17355.6 |
| skip_spell | 2000 | 0.3 | 10.2 | 49 | 227 | 39 | 8.3 (3.2-16.8) | 28.6 | 8.3 | 6.1 | 3094.2 |
| skip_bundle | 2000 | 0.0 | 9.2 | 42 | 197 | 35 | 7.3 (3.2-13.9) | - | 7.3 | 5.5 | 16136.2 |
| skip_gear | 2000 | 0.0 | 5.3 | 23 | 100 | 18 | 4.1 (1.9-6.5) | - | 4.1 | 2.9 | 8344.5 |
| speed | 2000 | 0.0 | 7.3 | 32 | 151 | 26 | 5.2 (2.5-8.8) | - | 5.2 | 3.7 | 11237.8 |
| first | 2000 | 0.0 | 7.3 | 32 | 151 | 26 | 5.2 (2.5-8.7) | - | 5.2 | 3.7 | 11190.8 |
| refuse | 2000 | 0.0 | 4.9 | 22 | 91 | 16 | 3.4 (1.7-5.3) | - | 3.4 | 2.3 | 6968.6 |

## Where the minutes of a won climb go (base policy, every unlock)

| pouches | dice rounds | fight screens | card tables | pouch steps | stat/gear/gamble | table rerolls | events | stall | total min (mean) |
|---|---|---|---|---|---|---|---|---|---|
| live | 21.4 min (72%) | 2.5 min (8%) | 4.6 min (15%) | 0.0 min (0%) | 0.6 min (2%) | 0.1 min (0%) | 0.4 min (1%) | 0.3 min (1%) | 29.9 |
| on | 21.6 min (69%) | 2.5 min (8%) | 4.6 min (15%) | 1.2 min (4%) | 0.7 min (2%) | 0.2 min (1%) | 0.4 min (1%) | 0.3 min (1%) | 31.4 |

## Who wins fastest (base policy, every unlock): minutes of play for one win

| pouches | calling | climbs | win% | median min of a win | p10 | min of play per win (all climbs) |
|---|---|---|---|---|---|---|
| live | cleric | 400 | 13.8 | 32.5 | 28.6 | 154.7 |
| live | mage | 400 | 11.8 | 27.0 | 24.1 | 137.4 |
| live | ranger | 400 | 8.8 | 30.2 | 25.8 | 208.3 |
| live | rogue | 400 | 12.0 | 28.7 | 24.7 | 149.1 |
| live | warrior | 400 | 10.8 | 30.7 | 26.8 | 183.9 |
| on | cleric | 400 | 20.8 | 32.1 | 25.7 | 108.3 |
| on | mage | 400 | 14.2 | 28.3 | 25.8 | 127.7 |
| on | ranger | 400 | 7.0 | 31.7 | 26.9 | 284.9 |
| on | rogue | 400 | 14.2 | 31.2 | 26.8 | 147.8 |
| on | warrior | 400 | 15.0 | 33.1 | 29.1 | 154.4 |

## What a player can still save: the time spent weighing the tables

The same won climbs of the base policy, with the tables read in 1.5 s instead of 5.0 s (taking the bot-like pick at a glance) and, as a lower bound, no dice reroll at all (the headless fight does not change: it is time only, not a simulated outcome).

| pouches | median min of a win | at a glance (think 1.5 s) | at a glance, no reroll |
|---|---|---|---|
| live | 29.7 | 27.5 | 18.7 |
| on | 31.4 | 28.9 | 19.8 |

## Shortcuts taken and the minutes of a win (base policy, every unlock)

| shortcuts taken in the climb | wins | median fights | median rounds | median minutes |
|---|---|---|---|---|
| 0 | 207 | 30 | 183 | 31.7 |
| 1 | 202 | 29 | 169 | 29.8 |
| 2 | 78 | 28 | 174 | 30.2 |
| 3+ | 26 | 27 | 156 | 28.6 |

## The fastest winning climbs (every unlock)

| seed | pouches | policy | calling | race | minutes | rounds | fights | taps | screens | tables taken/refused | rerolls |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1605 | on | base | cleric | voidkin | 20.0 | 92 | 23 | 491 | 105 | 34/0 | 6 |
| 1210 | on | first | cleric | voidkin | 20.2 | 101 | 32 | 560 | 121 | 37/5 | 0 |
| 776 | live | skip_bundle | mage | orc | 20.2 | 105 | 24 | 475 | 69 | 22/13 | 0 |
| 776 | live | skip_purse | mage | orc | 20.3 | 105 | 24 | 480 | 69 | 31/4 | 0 |
| 776 | live | nore | mage | orc | 20.3 | 105 | 24 | 484 | 69 | 35/0 | 0 |
| 776 | live | skip_spell | mage | orc | 20.3 | 105 | 24 | 484 | 69 | 35/0 | 0 |
| 640 | on | first | cleric | dwarf | 20.5 | 109 | 29 | 558 | 114 | 32/6 | 0 |
| 790 | on | first | cleric | voidkin | 20.6 | 112 | 25 | 560 | 106 | 33/2 | 0 |
| 1015 | on | first | cleric | elf | 20.6 | 104 | 31 | 569 | 120 | 39/1 | 0 |
| 790 | on | speed | cleric | voidkin | 20.9 | 112 | 25 | 580 | 117 | 32/14 | 0 |

## Won climbs by calling (every unlock, base policy)

| pouches | calling | wins | win% of climbs | minutes median (p10-p90) | rounds median |
|---|---|---|---|---|---|
| live | cleric | 55 | 13.8 | 32.5 (28.6-37.3) | 196 |
| live | mage | 47 | 11.8 | 27.0 (24.1-31.5) | 151 |
| live | ranger | 35 | 8.8 | 30.2 (25.8-32.9) | 175 |
| live | rogue | 48 | 12.0 | 28.7 (24.7-34.0) | 166 |
| live | warrior | 43 | 10.8 | 30.7 (26.8-34.6) | 183 |
| on | cleric | 83 | 20.8 | 32.1 (25.7-36.9) | 182 |
| on | mage | 57 | 14.2 | 28.3 (25.8-33.1) | 152 |
| on | ranger | 28 | 7.0 | 31.7 (26.9-39.3) | 180 |
| on | rogue | 57 | 14.2 | 31.2 (26.8-36.7) | 175 |
| on | warrior | 60 | 15.0 | 33.1 (29.1-36.1) | 189 |

