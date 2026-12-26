# The Tower calling pass: ruleset 11 (proposal, numbers first)

**Status: proposal, on branch `claude/core-callings`. No version and no changelog: the manager sets the version.** Ruleset 11 sits on rules 10, the rare-card ruleset from #1290. It sets `towerRulesMax` and `towerRulesLive` to 11. The live bump is needed because a calling pass only reaches new climbs. With R1's three switches off, as they are today, rules 11 plays as rules 9 plus this pass. Climbs begun on rules 1 to 10 keep their numbers. The proof is below: the batches are byte-identical to main.

**Method.** QA's same-seed method (`TOWER_SWEEP_CROSS`, #1286): every calling plays the same seeds 1 to 2,000. The people are drawn by the seed, so each calling also gets the same people. That gives 2,000 climbs per calling and Heat, every unlock, pouches on as live, with the greedy bot (`sweepBotIndex`, the bot's own choice). The harness is a scratch copy of `sweepClimb`'s loop that also records the gift branches. On rules 9 it reproduces QA's #1286 cells exactly: cleric 18.25, rogue 18.15, mage 13.85, warrior 13.60, ranger 12.60. Each cell's 95% half-width is about ±1.5 points at Heat 0, and paired differences on the same seeds are tighter. Results are given twice: **R1 off** (the rare cards, fuse and filler cut off, as live) and **R1 on** (all three switches on).

## What changes on rules 11 (three knobs, nine numbers)

| knob | value | where |
|---|---|---|
| `towerR11ProfessionScale`: the foes on every floor, per calling, on top of the rest | cleric 1.035, ranger 1.018, rogue 1.042, warrior 1.045 (mage 1) | `tower_tables.dart`, read in `towerRulesScaleOf` |
| `towerR11ShopFloors`: landings that always hold a merchant | {10, **19**, 20}; rules 1 to 10 keep {10, 20} | `tower_tables.dart` (`towerShopFloorsOf`), `tower_events.dart` `_storeDrawn` |
| `towerR11GiftHealth`: max health per gift of a weak branch, for the rest of the climb | ranger_wilds, rogue_trickster, warrior_warlord, warrior_bulwark: +10% each | `tower_tables.dart`, `tower_clans.dart` (`towerGiftBranchOf`, `towerGiftHealthOf`), applied in `towerHeroOf` |
| the bot reads it: `towerBotGiftHealthValue` | +4 on a weak gift's value at the pouch step | `tower_bot.dart` `towerBotPouchCardValue` |

No new screen and no new string. The floor-19 merchant is the existing merchant room, shown on one more landing. One thing UX may want to check: a gift's card shows no "+10% max health" line. The pouch card could carry one in a later UX PR (a new string), which I have not added.

## 1. Per-calling tops, same seeds (every unlock)

| set | Heat | all | cleric | mage | ranger | rogue | warrior | spread |
|---|---|---|---|---|---|---|---|---|
| rules 9 (live today) | 0 | 15.29 | 18.25 | 13.85 | 12.60 | 18.15 | 13.60 | **5.7** |
| rules 9 (live today) | 3 | 7.51 | 9.25 | 6.95 | 6.35 | 8.30 | 6.70 | **2.9** |
| rules 10, R1 on | 0 | 16.41 | 19.65 | 14.05 | 14.95 | 18.50 | 14.90 | **5.6** |
| rules 10, R1 on | 3 | 7.85 | 8.85 | 6.75 | 6.95 | 8.70 | 8.00 | **2.1** |
| **rules 11, R1 off** | 0 | 15.92 | 16.00 | 15.45 | 15.30 | 15.75 | 17.10 | **1.8** |
| **rules 11, R1 off** | 3 | 7.07 | 6.85 | 8.00 | 7.60 | 7.35 | 5.55 | **2.5** |
| **rules 11, R1 on** | 0 | 16.76 | 16.85 | 15.35 | 17.10 | 17.20 | 17.30 | **2.0** |
| **rules 11, R1 on** | 3 | 7.12 | 6.85 | 7.95 | 7.90 | 7.10 | 5.80 | **2.2** |

- **Heat 0, R1 off: the spread goes from 5.7 to 1.8 points.** The overall top is 15.92 (rules 9: 15.29, +0.6). The cleric and rogue come down about 2.2 and 2.4 points. The ranger rises 2.7, the warrior 3.5 and the mage 1.6.
- **R1 on: the spread is 2.0** (rules 10 with R1 on: 5.6). In this harness R1 on gives the cleric +0.85, mage −0.1, ranger +1.8, rogue +1.45 and warrior +0.2 over rules 11 R1 off. The spread stays within about 3 points either way, so R1 can be switched on after this pass. (Rules 10 R1 on over rules 9, on these seeds: cleric +1.4, mage +0.2, ranger +2.35, rogue +0.35, warrior +1.3. That is not the "+2 to 2.5, ranger flat, warrior −0.5" quoted from another measurement; mine is the greedy bot, pouches on, same seeds.)
- **Heat 3: the spread is 2.5 (R1 off) and 2.2 (R1 on)**, against 2.9 on rules 9. The overall Heat 3 top drops 0.45, from 7.51 to 7.07. The warrior is lowest at Heat 3 (5.55). The warrior's scale is the steepest knob: 1.03 gives 18.6, 1.045 gives 17.1 and 1.055 gives 13.15. If the warrior should come down at Heat 0, 1.05 is the next step to try, but it costs Heat 3 (variant c3).

## 2. The floor-20 boss: deaths there per calling

Each cell reads: share of all climbs that end on floor 20 (share of those reaching floor 20 that die there, of the share that reaches it).

| set | Heat | cleric | mage | ranger | rogue | warrior |
|---|---|---|---|---|---|---|
| rules 9 | 0 | 11.2 (17% of 65%) | 8.4 (15% of 55%) | 20.2 (38% of 54%) | 19.2 (32% of 60%) | 21.9 (34% of 65%) |
| rules 9 | 3 | 14.3 (30% of 48%) | 7.8 (21% of 38%) | 14.1 (40% of 35%) | 15.6 (37% of 42%) | 16.4 (37% of 44%) |
| rules 10, R1 on | 0 | 11.4 (17% of 67%) | 8.0 (14% of 55%) | 19.6 (36% of 55%) | 19.9 (32% of 62%) | 19.9 (31% of 64%) |
| rules 10, R1 on | 3 | 14.9 (30% of 49%) | 8.2 (21% of 39%) | 13.2 (37% of 36%) | 16.0 (37% of 44%) | 16.4 (36% of 45%) |
| **rules 11, R1 off** | 0 | 8.7 (14% of 62%) | 6.4 (12% of 55%) | 12.7 (24% of 52%) | 13.3 (23% of 57%) | 11.3 (18% of 62%) |
| **rules 11, R1 off** | 3 | 10.4 (24% of 44%) | 6.0 (16% of 39%) | 11.8 (34% of 35%) | 14.8 (39% of 38%) | 9.8 (28% of 36%) |
| **rules 11, R1 on** | 0 | 8.7 (14% of 62%) | 6.0 (11% of 55%) | 12.9 (24% of 54%) | 14.4 (25% of 58%) | 10.6 (17% of 62%) |
| **rules 11, R1 on** | 3 | 11.6 (27% of 44%) | 6.3 (16% of 40%) | 11.8 (34% of 34%) | 14.2 (37% of 39%) | 10.5 (29% of 36%) |

The wall for the rogue, warrior and ranger goes from 19 to 22% of their climbs to 11 to 13% (Heat 0, R1 off). The cleric goes from 11.2 to 8.7 and the mage from 8.4 to 6.4, so the floor is eased for them too, but less, and it does not become trivial: 12 to 14% of the cleric and mage climbs that reach floor 20 still end there. A per-calling floor-20 boss scale (variants w90 and w80 below) eases only the three, but it adds three numbers and does nothing for the coins. The merchant does both.

## 3. The weak gift branches, before and after (Heat 0, R1 off and on)

**pick** is the share of the Level Up pouch steps that dealt the branch's gift (in any pouch shown) where the bot took that gift. **climbs taking** is the share of the calling's climbs that took at least one gift of the branch. **win when taken** is the top of those climbs, and **lift** is that top minus the calling's own top. Win when taken is confounded by the calling and by survival: a climb that lives longer sees more gifts. Lift removes the calling.

| branch | rules 9: pick / climbs taking / win when taken (lift) | rules 11, R1 off: pick / climbs taking / win when taken (lift) | rules 11, R1 on: pick / climbs taking / win when taken (lift) |
|---|---|---|---|
| cleric_devotion | 28.2 / 12.4 / 24.1 (+5.8) | 26.7 / 12.3 / 21.5 (+5.5) | 26.2 / 12.2 / 23.4 (+6.5) |
| cleric_judgment | 30.9 / 9.0 / 25.6 (+7.3) | 30.2 / 8.8 / 27.4 (+11.4) | 31.1 / 9.4 / 26.6 (+9.7) |
| cleric_vigil | 17.7 / 16.3 / 21.8 (+3.5) | 20.4 / 19.9 / 22.4 (+6.4) | 20.2 / 19.8 / 26.3 (+9.4) |
| mage_aegis | 25.3 / 9.1 / 13.7 (-0.1) | 24.7 / 9.5 / 16.8 (+1.4) | 24.6 / 9.8 / 19.9 (+4.5) |
| mage_evocation | 28.8 / 6.3 / 22.8 (+9.0) | 29.2 / 7.2 / 27.1 (+11.6) | 28.6 / 7.0 / 28.4 (+13.0) |
| mage_tempest | 16.6 / 19.1 / 15.5 (+1.6) | 16.6 / 20.1 / 17.7 (+2.2) | 16.8 / 20.4 / 19.3 (+4.0) |
| ranger_marksman | 14.5 / 7.1 / 18.3 (+5.7) | 13.1 / 6.4 / 21.1 (+5.8) | 14.0 / 7.0 / 20.0 (+2.9) |
| ranger_trapper | 11.9 / 18.6 / 19.3 (+6.7) | 11.0 / 17.2 / 23.8 (+8.5) | 11.1 / 17.3 / 26.3 (+9.2) |
| **ranger_wilds** | 19.7 / 31.8 / 12.3 (-0.3) | 37.4 / 57.7 / 16.3 (+1.0) | 37.4 / 57.8 / 17.7 (+0.6) |
| rogue_shadow | 11.7 / 12.7 / 23.7 (+5.6) | 7.4 / 7.8 / 16.6 (+0.8) | 7.9 / 8.4 / 20.8 (+3.6) |
| **rogue_trickster** | 7.4 / 14.8 / 17.3 (-0.9) | 23.2 / 45.8 / 18.1 (+2.4) | 23.4 / 46.2 / 19.2 (+2.0) |
| rogue_venom | 4.9 / 10.4 / 21.5 (+3.4) | 4.2 / 9.1 / 23.6 (+7.9) | 4.3 / 9.4 / 20.7 (+3.5) |
| **warrior_bulwark** | 3.2 / 5.2 / 14.6 (+1.0) | 10.6 / 15.7 / 22.9 (+5.8) | 10.6 / 15.7 / 22.9 (+5.6) |
| warrior_vanguard | 2.8 / 5.0 / 22.0 (+8.4) | 2.6 / 4.7 / 19.4 (+2.3) | 2.7 / 4.8 / 24.0 (+6.7) |
| **warrior_warlord** | 13.8 / 38.5 / 13.6 (+0.0) | 31.8 / 71.8 / 19.2 (+2.1) | 31.8 / 72.0 / 19.7 (+2.4) |
| *median of the 15* | 14.5 / 12.4 / 19.3 (+3.5) | 20.4 / 12.3 / 21.1 (+5.5) | 20.2 / 12.2 / 20.8 (+4.5) |

- **Pick rate:** wilds 19.7 → 37.4, trickster 7.4 → 23.2, warlord 13.8 → 31.8, bulwark 3.2 → 10.6. Against the rules-9 median of 14.5, three are now above it. The bulwark is below even the rules-11 median of 20.4: a pouch holding a damage-stat card or a wanted spell ranks above any skill, so the bot's value only breaks ties. A bot value of +8 (variant c4) moves the bulwark only to 11.1.
- **Win when taken / lift:** wilds 12.3 → 16.3 (lift −0.3 → +1.0), trickster 17.3 → 18.1 (−0.9 → +2.4), warlord 13.6 → 19.2 (0.0 → +2.1), bulwark 14.6 → 22.9 (+1.0 → +5.8). The warrior's two branches reach the median raw win rate (21.1). The ranger's and rogue's do not: wilds 16.3 and trickster 18.1 remain below it, and every lift stays under the median lift (+5.5). The pass makes these gifts worth taking (each lift is now positive) but not the best on their trees. A larger share (+15%) would push them further, but it is the warrior's and ranger's top that moves most (variant gh10), so it would need the calling scales re-tuned.
- **Tried and rejected:** giving the gift skill already ranked (tier 1 or 2, g1 and g2). The pick rate rose, but the top fell for the rogue and the warrior. A ranked skill goes on a die face first (`simSkillAssignments` puts ranked skills ahead) and pushes a better damage skill off.

## 4. Coins spent

| set | Heat | coins earned a climb | left at the end | **spent** | spent, won climbs |
|---|---|---|---|---|---|
| rules 9 | 0 | 76.2 | 43.9 | **42.4%** | 40.3% |
| rules 9 | 3 | 55.1 | 30.9 | **43.9%** | 42.9% |
| rules 10, R1 on | 0 | 76.9 | 44.4 | **42.2%** | 40.2% |
| rules 10, R1 on | 3 | 55.6 | 31.3 | **43.7%** | 42.4% |
| boon 10 coins | 0 | 77.1 | 48.7 | **36.8%** | 33.9% |
| boon 10 coins | 3 | 56.0 | 32.9 | **41.2%** | 37.6% |
| boon 8 coins | 0 | 77.3 | 51.3 | **33.6%** | 30.6% |
| boon 8 coins | 3 | 56.3 | 34.6 | **38.6%** | 34.5% |
| merchant moved from 20 to 19 | 0 | 77.6 | 43.9 | **43.4%** | 38.7% |
| merchant moved from 20 to 19 | 3 | 55.6 | 30.2 | **45.7%** | 40.6% |
| merchant on 19 too | 0 | 79.0 | 38.0 | **51.9%** | 49.6% |
| merchant on 19 too | 3 | 56.5 | 26.6 | **53.0%** | 52.3% |
| merchants on 19 and 29 too | 0 | 79.0 | 34.0 | **57.0%** | 60.4% |
| merchants on 19 and 29 too | 3 | 56.5 | 24.2 | **57.1%** | 65.0% |
| **rules 11, R1 off** | 0 | 76.1 | 36.3 | **52.3%** | 49.6% |
| **rules 11, R1 off** | 3 | 52.5 | 24.9 | **52.5%** | 52.7% |
| **rules 11, R1 on** | 0 | 76.4 | 36.7 | **52.0%** | 49.6% |
| **rules 11, R1 on** | 3 | 52.7 | 25.0 | **52.5%** | 51.6% |

- **The merchant on floor 19's landing is the sink:** 42.4% → 52.3% of the coins earned are spent (Heat 0), and 43.9% → 52.5% at Heat 3. Coins left unspent go from 58% to 48%. The coins a climb would carry into the floor-20 boss and die with are spent on a salve, potions or the boon first.
- **A cheaper boon is not a sink:** at 10 or 8 coins the bot still buys one boon a merchant, so a larger share goes unspent (63%, 66%).
- **Moving the floor-20 merchant to 19** (in place of 20) eases the wall the same way but spends no more (43.4%): the climbs that pass the boss then have no shop.
- **Merchants on 19 and 29 too** spend 57% but add 1.8 points of top on top of floor 19's.

## 5. Every variant measured (Heat 0, R1 off, rules 11 with only the knobs named)

Tops are for cleric / mage / ranger / rogue / warrior. Floor-20 deaths are for ranger / rogue / warrior (cleric / mage). The weak-branch pick rates are for wilds / trickster / warlord / bulwark. Variants from c1 on carry the floor-19 merchant and the +10% gifts (bot value +4).

| variant | what | H0 all | H0 tops c / m / ra / ro / w | spread | H3 all | H3 spread | floor-20 deaths ra / ro / w (c / m) | coins spent | weak pick (wilds / trick / warlord / bulwark) |
|---|---|---|---|---|---|---|---|---|---|
| base | rules 9 (live) | 15.29 | 18.2 / 13.8 / 12.6 / 18.1 / 13.6 | 5.7 | 7.51 | 2.9 | 20.2 / 19.2 / 21.9 (11.2 / 8.4) | 42.4% | 19.7 / 7.4 / 13.8 / 3.2 |
| g1 | gift skill at tier 1 | 14.80 | 18.7 / 13.7 / 12.2 / 16.6 / 12.8 | 6.5 | 7.45 | 3.6 | 19.3 / 19.9 / 21.0 (11.4 / 8.6) | 42.6% | 27.9 / 11.7 / 17.5 / 6.4 |
| g2 | gift skill at tier 2 | 14.65 | 18.6 / 13.4 / 11.9 / 16.4 / 12.9 | 6.7 | 7.53 | 3.5 | 19.4 / 21.5 / 20.2 (11.7 / 8.4) | 42.4% | 31.7 / 21.3 / 28.8 / 8.0 |
| gh05 | gift +5% max health, bot value +2 | 15.96 | 18.4 / 14.0 / 14.2 / 17.9 / 15.2 | 4.4 | 8.06 | 2.8 | 20.1 / 19.4 / 20.8 (11.4 / 8.3) | 42.3% | 30.0 / 17.6 / 23.3 / 7.7 |
| gh10 | gift +10% max health, bot value +4 | 16.76 | 19.1 / 14.1 / 15.2 / 18.5 / 17.0 | 5.0 | 8.15 | 2.7 | 20.4 / 19.9 / 19.8 (11.1 / 8.3) | 42.3% | 37.3 / 23.1 / 32.4 / 10.9 |
| b10 | boon 10 coins (15) | 15.93 | 18.6 / 13.8 / 13.9 / 18.5 / 14.8 | 4.9 | 7.80 | 3.2 | 20.2 / 19.7 / 21.1 (11.6 / 7.8) | 36.8% | 19.8 / 7.3 / 13.8 / 3.1 |
| b8 | boon 8 coins | 15.90 | 18.5 / 13.6 / 14.1 / 18.4 / 15.0 | 4.9 | 7.91 | 2.9 | 20.4 / 20.1 / 20.9 (11.9 / 8.0) | 33.6% | 19.9 / 7.3 / 13.8 / 3.1 |
| s19o | merchant 19 in place of 20 | 16.33 | 18.9 / 14.4 / 14.2 / 18.4 / 15.7 | 4.6 | 7.82 | 2.9 | 13.4 / 14.2 / 13.4 (8.9 / 6.5) | 43.4% | 19.7 / 7.4 / 14.0 / 3.1 |
| s19 | merchant on 19 too | 17.96 | 19.6 / 14.8 / 16.7 / 21.4 / 17.3 | 6.6 | 8.61 | 2.4 | 13.4 / 14.2 / 13.4 (8.9 / 6.5) | 51.9% | 19.7 / 7.4 / 13.9 / 3.1 |
| s1929 | merchants on 19 and 29 too | 19.79 | 21.4 / 15.1 / 18.4 / 23.4 / 20.6 | 8.3 | 9.57 | 2.3 | 13.4 / 14.2 / 13.4 (8.9 / 6.5) | 57.0% | 19.7 / 7.4 / 13.9 / 3.1 |
| w90 | floor-20 boss x.90 for ra/ro/w | 16.01 | 18.2 / 13.8 / 14.2 / 19.2 / 14.5 | 5.4 | 7.95 | 2.5 | 16.6 / 17.1 / 17.4 (11.2 / 8.4) | 42.4% | 19.8 / 7.4 / 13.8 / 3.1 |
| w80 | floor-20 boss x.80 for ra/ro/w | 16.93 | 18.2 / 13.8 / 16.2 / 20.1 / 16.3 | 6.2 | 8.19 | 2.5 | 14.4 / 13.2 / 12.2 (11.2 / 8.4) | 42.4% | 19.7 / 7.4 / 13.8 / 3.1 |
| s19p104 | merchant 19, every calling x1.04 | 13.01 | 13.9 / 10.7 / 11.1 / 14.4 / 14.9 | 4.3 | 5.26 | 2.0 | 14.2 / 14.6 / 13.1 (9.2 / 7.4) | 52.4% | 19.8 / 7.3 / 13.7 / 3.4 |
| s19p108 | merchant 19, every calling x1.08 | 7.93 | 9.7 / 5.4 / 7.5 / 9.0 / 8.1 | 4.3 | 3.95 | 2.0 | 17.8 / 18.1 / 14.2 (9.3 / 6.4) | 53.1% | 19.9 / 7.2 / 13.9 / 3.2 |
| c1 | merchant 19 + gift .10 + c 1.04 ra 1.025 ro 1.045 w 1.03 | 15.60 | 14.5 / 15.4 / 14.4 / 15.0 / 18.6 | 4.2 | 7.01 | 2.0 | 14.5 / 13.5 / 10.2 (9.2 / 6.4) | 52.3% | 37.6 / 23.1 / 31.9 / 10.5 |
| c2 | c 1.045 m 1.005 ra 1.02 ro 1.05 w 1.025 | 15.35 | 13.8 / 14.8 / 15.1 / 14.5 / 18.4 | 4.6 | 7.21 | 2.3 | 12.5 / 13.4 / 10.3 (9.5 / 6.3) | 52.3% | 37.5 / 23.2 / 32.0 / 10.5 |
| c3 | c 1.035 ra 1.018 ro 1.042 w 1.055 | 15.13 | 16.0 / 15.4 / 15.3 / 15.8 / 13.2 | 2.8 | 6.88 | 3.4 | 12.7 / 13.3 / 11.2 (8.7 / 6.4) | 52.3% | 37.4 / 23.2 / 31.8 / 10.4 |
| c4 | c3 with bot value +8 | 15.08 | 16.1 / 15.4 / 15.4 / 15.7 / 12.8 | 3.3 | 6.86 | 3.2 | 12.6 / 13.3 / 11.4 (8.7 / 6.4) | 52.2% | 38.9 / 24.7 / 33.1 / 11.1 |
| c5 | **c 1.035 ra 1.018 ro 1.042 w 1.045 (chosen)** | 15.92 | 16.0 / 15.4 / 15.3 / 15.8 / 17.1 | 1.8 | 7.07 | 2.5 | 12.7 / 13.3 / 11.3 (8.7 / 6.4) | 52.3% | 37.4 / 23.2 / 31.8 / 10.6 |

How sensitive the tops are: every calling ×1.04 takes the overall top from 17.96 to 13.01 (about 1.2 points per 1%). The chosen numbers were set from c1 to c5 by interpolation.

## 6. Proof: rules 1 to 10 unchanged

- **Batches:** `TOWER_RULES=r TOWER_HEAT=h TOWER_SEEDS=1000 TOWER_OUT=… flutter test test/qa_tower_sim_test.dart --plain-name batch`, for r = 1..10 and h = 0, 3. That is 20 JSON files from main `77b474f45` and 20 from this branch, compared with `cmp`: **20 of 20 byte-identical**. Rules 10 with the switches off is as live.
- **Rules 10 with R1 on** (all three switches): the same-seed harness, 1,000 seeds × 5 callings × Heat 0 and 3, gives **an identical file** on main and on the branch.
- **Rules 9 and rules 11 with no knobs** gave identical climbs on the same seeds in the harness. This was checked before the knobs were added.

## Files

- `lib/data/tower/tower_tables.dart`: `towerRulesLive` and `towerRulesMax` 11, `towerCallingRules`, the three knobs, `towerShopFloorsOf`, and `towerRulesScaleOf` reading the calling scale.
- `lib/data/tower/tower_events.dart`: the store draw reads `towerShopFloorsOf(rules)`.
- `lib/data/tower/tower_clans.dart`: `towerGiftBranchOf`, `towerGiftHealthOf`.
- `lib/data/tower/tower_hero.dart`: the gifts' max health in `towerHeroOf`.
- `lib/data/tower/tower_bot.dart`: `towerBotPouchCardValue` reads it (`towerBotGiftHealthValue`).
- Tests: `test/tower_rules11_test.dart` (new); the live and max pins in `tower_rules4/5/6/7/9/10_test.dart` and `tower_levelup_loot_test.dart`.
- QA's files, re-pinned because the live rules moved (another session's area): `test/qa_tower_live_pin_test.dart` (none 3 / 64 / 5576 → 5 / 54 / 5285, all 81 / 296 / 10392 → 82 / 279 / 10276) and `test/qa_tower_heat_ladder_test.dart` (`_knownCheap` {2} → {}: on rules 11 every Heat step costs at least 2.2 points: 3.7 / 3.3 / 2.7 / 2.2 / 5.3).
- `test/tower_rules10_test.dart`: "not live" now reads "rules 11 is live on top of it" (`towerRulesLive >= towerRareRules`).

Tests run: `test/tower_*_test.dart test/qa_tower_*_test.dart test/ux_tower_*_test.dart`, all green after the two re-pins (611 passed, 63 skipped).
