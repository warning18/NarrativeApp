# The Tower's pouches again, after the tone-down (v2.10.72, rules 8): top vs off, the Gear pouch alone, clans, the calling spread

QA, asked by the Manager after Core's #1270 (Heat ruleset 8: Embers and Flame bite, the pouches toned down and still off in the app, QA's two hooks `pouchChoice` and `towerGearPouchOverride`). No `lib/` edit. Method as in `tower-pouch-sweep-2.10.62.md`: the sweep forces the switches (`TOWER_SWEEP_POUCH`, new `TOWER_SWEEP_GEAR=off` and `TOWER_SWEEP_FORCE=<gear|supplies|purse|gamble|clan id|never_gear>`), greedy bot, every unlock, Heat 0, **2,000 seeds** a variant (the noise is about 0.8 points of top); the matrix is 600 seeds x Heat 0 to 5 x no unlocks / every unlock, once with the pouches off (the app) and once on. No problem found in any of the 33,000 climbs.

## Top won, and what a pouch is worth (2,000 seeds, Heat 0, every unlock)

| variant | top | reach 20 | median floor |
|---|---|---|---|
| pouches off (the app today) | 11.40% | 52.3% | 20 |
| pouches on (clans and loot, as toned down) | **14.25%** | 60.2% | 20 |
| clans' pouches only (no loot pouches) | 13.80% | 53.9% | 20 |
| on, **without the Gear pouch** (`towerGearPouchOverride = false`) | **0.65%** | 20.6% | 15 |
| on, the bot always opens **Gear** | 12.85% | 54.5% | 20 |
| on, the bot always opens **Gamble** (it holds gear too) | 13.25% | 59.4% | 20 |
| on, always opens **Supplies** | 0.55% | 28.1% | 15 |
| on, always opens **Purse** | 0.25% | 10.9% | 10 |
| on, **never** opens Gear | 0.45% | 25.6% | 15 |

(Rules 7's 23.05% is 14.25% now: the tone-down took 8.8 points off; the pouches are now worth **+2.85 points** over off.)

Reading: **the Gear pouch is the load-bearing one, not an overpowered one**: without it the climb finds almost no gear and the top is 0.65%, and a bot that opens Supplies or Purse instead of Gear (or Gamble, which holds gear) is at 0.25 to 0.55%. Supplies and Purse are real choices only in that they cost the hero its gear that floor; opened every floor they lose the climb, so a player who loves coins loses. That is a trade-off by design if Core means it so; it is not a dead pouch in the sense of an unwanted card, but the bot's rule (`gear` first) is the only winning policy, which is a choice with one answer (the roguelike checklist's "skill over luck": the pouch step asks the player to find that answer once). The **gain over off is small (+2.85)** now, so the pouches' screen buys variety, not power.

## The clans' pouches

Forced (the bot opens that clan's pouch whenever dealt): dominion 13.40%, compact 13.45%, vigil 13.35%, penitents 12.90%, mire 12.15%, crows 12.10%, against the bot's own mix 14.25%. **No clan is dead or dominant** (the spread, 1.3 points, is inside the noise of 2,000 seeds). Opened shares (all open): dominion 26.8% of clan pouches opened against 17.5% of those dealt (it was 49% against 24% on rules 7: the tone-down evened it), mire 18.5 / 16.4, crows 16.8 / 17.6, compact 13.3 / 17.3, vigil 13.1 / 15.9, penitents 11.6 / 15.3. Of the loot pouches Gear is 36.8% of those opened (31.7% dealt), Purse 40.2% (31.7), Supplies 14.1% (31.6; opened 14.9% of the time dealt), Gamble 8.9% (5.0).

## The Heat ladder on rules 8 (600 seeds, every unlock; D5)

| top won (points) at Heat 0 / 1 / 2 / 3 / 4 / 5 | steps |
|---|---|
| pouches off (the app), the sweep's hero mix | 12.2 / 7.8 / 8.0 / 4.7 / 2.3 / 1.7 | 4.3, **-0.2**, 3.3, 2.3, 0.7 |
| pouches off, the bot's own hero (`qa_tower_heat_ladder_test`) | 11.3 / 7.3 / 6.8 / 2.8 / 1.7 / 0.8 | 4.0, **0.5**, 4.0, **1.2**, 0.8 |
| pouches on | 13.3 / 9.8 / 7.2 / 4.7 / 2.3 / 1.2 | 3.5, 2.7, 2.5, 2.3, 1.2 |

Core's retune worked: **Embers (-4.0 to -4.3) and Flame (-3.3 to -4.0) now cost what they should**. Still under 2 points: **Smoke (Heat 2: -0.2 to +0.5, free), Pyre (1.2 to 2.3) and Ash (0.7 to 1.2)**; and the top at Heat 3 to 5 is 1 to 5%, so the bottom of the ladder is cheap because there is little left to lose. With the pouches on, the ladder is smoother (every step 2.3 to 3.5 except Ash 1.2). A guard, `qa_tower_heat_ladder_test`, pins the live-rules steps (it holds Embers and Flame at 2 points or more, Smoke, Pyre and Ash listed as known cheap and never inverted); it takes 20 s.

## The calling and people spread (every unlock, all Heats, top / reach 20): the baseline for Core's calling pass

| | pouches off (the app) | pouches on |
|---|---|---|
| cleric | 9.3 / 43.1 | 10.4 / 49.4 |
| warrior | 5.0 / 33.8 | 6.5 / 47.1 |
| mage | 6.4 / 29.4 | 6.2 / 35.3 |
| rogue | 6.1 / 27.8 | 5.7 / 43.8 |
| ranger | **3.8 / 29.0** | **3.2 / 39.2** |
| dwarf / elf / human / orc / voidkin (top) | 7.3 / 5.6 / 6.3 / 4.5 / 7.4 | 5.8 / 5.6 / 6.7 / 6.6 / 7.5 |

The **cleric leads and the ranger trails** on both (the ranger's top is a third of the cleric's), as in every sweep since 2.10.56; the people are close (4.5 to 7.5). A new player, no unlocks, Heat 0: ends before floor 5 in 8.7% of climbs (off) / 9.2% (on), before floor 10 in 59.7% / 49.5%, top 0.2%, reach 20 3.8% / 8.7%.

## What QA changed in the tests

`test/support/tower_sweep.dart`: `sweepPouchChoice` / `sweepPouchForce` (the forced pouch through Core's hook). `test/qa_tower_sweep_test.dart`: `TOWER_SWEEP_GEAR`, `TOWER_SWEEP_FORCE`. `test/qa_tower_heat_ladder_test.dart` (new, D5, 20 s). Repeat: `TOWER_SWEEP_OUT=x.jsonl TOWER_SWEEP_POUCH=on TOWER_SWEEP_FORCE=gear TOWER_SWEEP_COUNT=2000 TOWER_SWEEP_HEATS=0 TOWER_SWEEP_POLICIES=greedy TOWER_SWEEP_UNLOCKS=all TOWER_SWEEP_RESUME=0 flutter test test/qa_tower_sweep_test.dart --plain-name "the Tower sweep"`.
