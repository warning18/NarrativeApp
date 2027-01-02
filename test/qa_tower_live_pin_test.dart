// QA pin of the LIVE Tower (Core's floor events, v1.944): the Tower players
// get is the floor events' version `towerEventsLive` (1 since v1.944: the
// setback, the rival and the shortcut, at the events-on foe scale). The
// balance guard of qa_tower_sim_test.dart holds it inside wide bands; this
// test pins it as numbers, on the same first 500 seeds, so any later drift of
// the live curve (a foe's scale, a floor's extras, the heal between floors)
// shows here even when the bands still hold.
//
// The bot plays the LIVE version (towerEventsLive, and towerRulesLive since
// Core's rules PR), so it moves only on the
// day that constant does (2 adds the quiet floors): the test then asks for
// the new numbers, on purpose. (It was named qa_tower_events_off_pin_test.dart
// while the events were off.)
//
// The numbers are the bot's (playTowerRun) on seeds 1 to 500, once
// with no unlocks and once with all of them. When the live curve is changed
// ON PURPOSE, the new numbers go in this file in the same PR (the test prints
// them in its failure message), with the reason.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_calm_first.dart';
import 'package:narrative_data_app/data/tower/tower_clan_rank.dart';
import 'package:narrative_data_app/data/tower/tower_clans_open.dart';
import 'package:narrative_data_app/data/tower/tower_coin_sink.dart';
import 'package:narrative_data_app/data/tower/tower_presence.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'support/tower_data.dart';

/// (won the top, reached floor 20, sum of the floors reached) over seeds 1..500.
typedef _Pin = ({int top, int floor20, int floorSum});

_Pin _measure(TowerProgress progress) {
  final data = towerDataFromAssets();
  var top = 0, floor20 = 0, floorSum = 0;
  for (var seed = 1; seed <= 500; seed++) {
    final run = playTowerRun(
        seed: seed,
        data: data,
        progress: progress,
        events: towerEventsLive,
        rules: towerRulesLive);
    if (run.status == TowerStatus.won) top++;
    if (run.floorReached >= 20) floor20++;
    floorSum += run.floorReached;
  }
  return (top: top, floor20: floor20, floorSum: floorSum);
}

void main() {
  // v1.944: the floor events switched on (towerEventsLive 1, the user's
  // call); events off, these were 55 / 242 / 9522 and 145 / 335 / 11294.
  // A pack's shortcut an Elite pack, no foe added, the events' foes 1.16
  // (Core's events-on review): these were 58 / 231 / 9358 and
  // 129 / 334 / 11203.
  // v1.963: the floors without a fight switched on (towerEventsLive 2, the
  // user's option 2: their foes 1.17, floors 25 and 30 .42 and .34): these
  // were 55 / 220 / 9247 and 126 / 320 / 10963.
  // v1.993: the clan gift dice's new faces (the Tower deals them too):
  // these were 66 / 240 / 9609 and 144 / 323 / 11140.
  // Wave 5 (simulator truth): the bot values a die with its keywords and
  // its fights play Growth (docs/simulation/sim-truth.md): these were
  // 65 / 240 / 9623 and 144 / 323 / 11175.
  // v2.4.0 (the Tower briefs 1 to 3, docs/simulation/
  // tower-roguelike-briefs.md): floors 11 to 29 harder (towerClimbScale),
  // a dead skill card a rank-up, three more boon floors: these were
  // 65 / 239 / 9607 and 143 / 323 / 11169.
  // Held variant (claude/core-tower-boss106): the floor-30 boss ×1.06 (was
  // ×1.0, towerClimbScale): these were 57 / 208 / 9160 and
  // 127 / 309 / 10750.
  // The clans' offers (docs/simulation/tower-clan-offers.md, Core's PR,
  // the user's calls): up to three clans' skill gifts on the oath's
  // floors, the oath at standing 6, one a run; no Tower number moved,
  // the bot takes 3 to 4 more skills a run: these were 50 / 208 / 9160 and
  // 122 / 309 / 10750.
  // The user's payback B (the Tower's foes 1.17 to 1.23,
  // towerPeacefulFoeScale): these were 70 / 235 / 9545 and
  // 161 / 333 / 11240.
  // The floor-15 oath (#1153, towerPityOathFloor): these were
  // 49 / 207 / 9088 and 125 / 302 / 10775.
  // #1147 (a skill ranked up keeps its face): these were
  // 49 / 208 / 9111 and 128 / 305 / 10799.
  // The cleric's peak scale (towerProfessionPeakScale 1.08 on the
  // wardens' and bosses' floors, was 1.28; docs/simulation/
  // tower-cleric-retune.md; the cleric is an unlock, so no unlocks is
  // unchanged): all unlocks were 116 / 302 / 10758.
  // The race trim (towerPeopleHealthPerUnlock: the dwarf .015 and the elf
  // .01 of health an unlock, was .03; docs/simulation/tower-race-trim.md;
  // health from the unlocks only, so no unlocks is unchanged): all
  // unlocks were 124 / 308 / 10862.
  // v2.10.0 (Tower coins, docs/simulation/tower-coins.md, the user's call):
  // the stall takes coins, not marks, and the bot spends them
  // (TowerBotCoins.full: the stall's boon at 15, a reroll of a boon table
  // with no skill); no perk worn. On top of v2.9.4 (race trim, Pyre) these
  // were 51 / 205 / 9083 and 106 / 294 / 10548; before the race trim,
  // 59 / 209 / 9208 and 140 / 317 / 11037.
  // Distinct cards on a table (the user's "3 times the same reward"): a
  // clan's rank-up names the next best skill on the die when the best is
  // on the table already; the bot takes the clan card of the highest
  // standing, now and then a lesser rank-up: these were 59 / 209 / 9208
  // and 128 / 309 / 10812. Always three (a short table filled: a clan's
  // other gift, else a die or a spell): 53 / 209 / 9174 and
  // 121 / 305 / 10771 before.
  // Rules 2 (Core's rules PR, docs/simulation/tower-levelup-loot.md, the
  // user's calls): the live Tower plays Tower XP and the Level Up card
  // table (a clan's gift, a skill or rank-up, a die or spell; +1 to a
  // skill's stat, at most +4 a stat and +10 a climb), the loot table in
  // place of the spoils chest, no boon floors nor clans' tables, the foes
  // ×0.85 and the calling pass (towerLootFoeScale,
  // towerLootProfessionScale). On rules 1 these were 53 / 210 / 9176 and
  // 119 / 305 / 10754.
  // Rules 3 (Core's PR, docs/simulation/tower-difficulty-survival.md, the
  // user's call: a survival climb, for new climbs only): no Tower XP at the
  // start and a level costing 5, 6, 6, 7 ..., the nudges at most +3 a stat
  // and +6 a climb, the loot's tier shift 0 / 0 / +1, 10% health back
  // after a floor, the foes' survival curve by floor (towerSurvivalScale)
  // and a new calling pass, 5.33 times the health an unlock. On rules 2
  // these were 66 / 253 / 10117 and 109 / 307 / 11127.
  // The oath its own step on rules 3 (Core's PR, the user's call: "Its own
  // Yes/No screen"; never on a Level Up table, never a level spent): with
  // every unlock 51 / 217 / 8991 before.
  // Rules 4 live (the gamble card, the stat pick, the redesigned perks; the
  // foes of floors 11 to 30 3% more): Core's #1214 numbers.
  // Rules 5 live (docs/simulation/tower-early-floors.md, the user's call:
  // on floors 1 to 3 the foes strike first, their damage times the unlock
  // health factor to the power .9, their health ×.85, 25% health back):
  // on rules 4 these were 1 / 19 / 3983 and 43 / 214 / 9013.
  // Rules 6 live (docs/proposals/tower-plan-rules6.md "Now", N1 to N6, the
  // user's yes: the peoples' health an unlock, floor 4 2.4 and the mage's
  // and rogue's floors 1 to 4, the callings' peaks, the Heat ladder, a
  // spell in the Level Up table's third place, marks ×1.25): on rules 5
  // these were 0 / 15 / 4144 and 40 / 210 / 8889.
  // Rules 7 live (docs/proposals/tower-clan-pouches.md "The knobs", Core's
  // PR: K1 floors 6 to 10 at 2.05 / 2.05 / 2.0 / 1.95 / 1.85, K2 the
  // rogue's and ranger's floor-10 boss ×.90 and ×.84, K3 an elf's floors 1
  // to 4 ×.85 damage, the bot's K4 spell first and K5 bargain refused; the
  // pouches off): on rules 6 these were 1 / 21 / 4587 and 55 / 237 / 9361.
  // The clan pouches on (towerPouchLive, v2.10.82, the user's call after
  // QA's sweep, docs/qa/tower-pouch-2.10.81.md): with them off these were
  // 0 / 27 / 4742 and 55 / 242 / 9488.
  // Rules 11 live (docs/proposals/tower-callings.md, the calling pass: the
  // callings' foe scales, a merchant before the floor-20 boss, the weak
  // gift branches' max health): on rules 9 these were 3 / 64 / 5576 and
  // 81 / 296 / 10392.
  // Rules 10's R1 on for new climbs (docs/proposals/tower-rare-cards.md, the
  // user's go of 2 December 2026: the rare rule cards, the fuse card, the
  // filler cut B): on rules 11 with them off these were 5 / 54 / 5285 and
  // 82 / 279 / 10276. On these 500 seeds the top with every unlock falls
  // 10 climbs; on 2,000 seeds a calling, every calling on the same seeds,
  // it rises from 15.92% to 17.42% (Heat 0): the 500-seed move is noise.
  // R1's calling touch-up (towerRareCallingScale, on the climbs dealing the
  // rare cards): 3 / 55 / 5334 and 72 / 280 / 10214 became the pins below.
  // Rules 12 live, the doors on for new climbs (docs/proposals/tower-doors.md,
  // the user's go of 2 December 2026, the doors' lift kept): 5 / 55 / 5346
  // and 73 / 282 / 10309 became the pins below, with the ranger's band
  // (towerCallingBandScale) and no Elite door at the Stairs' forks
  // (towerDoorFirstEliteFork, QA's #1317, option A). On 4,000 seeds a
  // calling, every calling on the same seeds, the top rises 16.50 -> 18.56%
  // (Heat 0) and 7.47 -> 8.90% (Heat 3), the mean floor 20.93 -> 21.21.
  // Rules 13 live, the weather on (the user's decisions; QA's sweep
  // docs/qa/tower-weather-2.10.101.md: about even on wins, +0.2 to +0.55
  // floors): 4 / 57 / 5513 and 109 / 309 / 10883 became the pins below.
  // Rules 14 live, the late walls (towerLateWallScale, the user's go of 3
  // December 2026, option a): 3 / 60 / 5551 and 103 / 334 / 11021 became
  // the pins below. On 4,000 seeds a calling, every calling on the same
  // seeds, the top rises 18.94 -> 19.61% (Heat 0) and 9.72 -> 10.12%
  // (Heat 3); each wall floor's deaths fall 1.2 to 5.2 points.
  // v2.10.151, Fresher doors and Bargains on for new climbs (the user's
  // decision; the Tally-Clerk alone on floors 1 to 5): 5 / 58 / 5541 and
  // 102 / 325 / 10980 became the pins below. On 7,500 and 12,500 climbs
  // (Heat 0, every calling), wins 0.89 -> 0.85% without unlocks and
  // 20.02 -> 20.62% with all of them (the v2.10.151 changelog).
  // v2.10.162, a gentler start (the user's "all recommended"): the six
  // new-player trials on, the blow cap on floors 1 to 10 (30% of max
  // health) and calling mastery on (no points in this pin: no effect).
  // 3 / 56 / 5519 and 99 / 313 / 10855 became the pins below. On 7,500 and
  // 12,500 climbs (Heat 0, every calling): wins 0.85 -> 2.24% and
  // 20.62 -> 23.46%; deaths by floor 10 57.6 -> 27.5% and 9.8 -> 5.6%.
  // v2.10.200 to v2.10.204, the seven trials made rules (the user's "all
  // yellow become integrated in the game": a new skill on a face the player
  // chooses, the riskier gamble, Presence, the coin sink, the calm first
  // fight, the clans from the hero, clan rank; then the mage's rank-ups and
  // Channel kept with the skill face, v2.10.204). This pin played them off
  // until now (test/support/tower_old_rules.dart): 5 / 98 / 7112 and
  // 108 / 349 / 11440 became the pins below, on the same 500 seeds. On
  // 2,000 seeds (1 to 2000, Heat 0, the same seeds both ways): wins
  // 2.2 -> 2.6% without unlocks and 24.0 -> 23.9% with all of them, floor 20
  // 19.9 -> 20.8% and 68.9 -> 69.2%, the mean floor 14.33 -> 14.25 and
  // 22.99 -> 22.83. The 500-seed top without unlocks (5 -> 15 climbs) is
  // mostly these seeds: 44 -> 52 climbs on the 2,000.
  // v2.10.221 (Core, the user's 2% cap kept, #1471): the mage's foes 1.00
  // (was .96) and its health an unlock 1.45 (was 1.15). On 4,000 seeds a
  // calling the top with no unlocks 2.29 -> 1.85% (the mage 3.10 -> 1.77%),
  // with every unlock unchanged (the mage 22.07%). Here: the top 15 -> 12
  // climbs without unlocks, 117 -> 113 with all.
  // v2.10.238 (Core, the user's call: every calling open for good, the 2%
  // cap kept): the cleric and the ranger now climb with no unlocks; their
  // foes 1.00 and 1.03 (were .95 and 1.00), their health an unlock 1.32
  // and 1.24. On 4,000 seeds a calling the top with no unlocks 1.83% for
  // the five (2.38% before the fix), every unlock within 0.6 of #1476.
  // Here: the top stays 12 without unlocks (floor 20 95 -> 117: the cleric
  // and the ranger reach it), 113 -> 114 with all.
  // v2.10.250 (rules 17, the user's "too much loot: fewer, richer"): one
  // loot table every 3 floors, two chest tiers richer, the foes retuned
  // (tower_tables.dart, towerLootEveryRules). On these 500 seeds: no
  // unlocks 12 / 117 / 7131 -> 7 / 95 / 6727, every unlock 114 / 351 /
  // 11471 -> 101 / 363 / 11652. On 1,000 seeds a calling (Heat 0) the top
  // with no unlocks 1.72% (was 1.83), with every unlock 23.48% (about 23).
  // v2.10.256 (the armour meter live, the user's go): on these 500 seeds no
  // unlocks 7 / 95 / 6727 -> 6 / 107 / 6925, every unlock 101 / 363 /
  // 11652 -> 121 / 379 / 11902. On 1,000 seeds a calling (Heat 0) the top
  // with no unlocks 1.90% (meter off 1.72), with every unlock 22.3% (23.5);
  // the meter-on ranger's health an unlock 1.50 (was 1.36).
  // v2.10.266 (rules 18, the weather in spells): no unlocks 6 / 107 / 6925
  // -> 11 / 104 / 6827, every unlock 121 / 379 / 11902 -> 118 / 382 / 11864.
  // On 1,000 seeds a calling, Heats 0 and 3: every cell within 0.4 of rules
  // 17, every calling within 1.7.
  // v2.10.272 (rules 19, the Hooded Stranger): no unlocks 11 / 104 / 6827
  // -> 13 / 97 / 6734, every unlock 118 / 382 / 11864 -> 123 / 377 / 11826.
  // On 1,000 seeds a calling, Heats 0 and 3: every cell within 0.34 of
  // rules 18 (the blood price at 5% of max health).
  // v2.10.275 (the Stranger by the bonfire only, off the Market doors): no
  // unlocks 13 / 97 / 6734 -> 13 / 102 / 6831, every unlock 123 / 377 /
  // 11826 -> 117 / 383 / 11890; on 1,000 seeds a calling every cell within
  // 0.9 of rules 18.
  // v2.10.279 (the basic faces as skills on, the user's "Turn on and
  // build"): no unlocks 13 / 102 / 6831 -> 15 / 102 / 6842, every unlock
  // 117 / 383 / 11890 -> 116 / 383 / 11887; on 1,000 seeds a calling, off
  // against on, every cell within 0.6.
  // v2.10.321, rules 21 (the user's harder Tower: the foes +8 % damage from
  // floor 11 and +8 % health from floor 21) and Smite the Wicked 4 mana
  // ×1.25: these were 15 / 102 / 6842 and 116 / 383 / 11887.
  // v2.10.326 (the user's proposal A: Burn both ways and the storm's douse,
  // Chill, Shock and chains live, foe crits off; Smite ×1.15): these were
  // 8 / 73 / 6484 and 53 / 350 / 11035. The careful player's sweep (600
  // climbs a calling) puts the top at 14.8 % max, 12.4 % mean (Heat 0).
  // v2.10.335, rules 22 (no ambush on floors 1 to 3, the bot's calm first
  // floor, rivals with a reason from floor 4, the merchant by the fire at
  // .15): these were 5 / 70 / 6320 and 42 / 348 / 11023. The careful
  // player's sweep: the top 15.7 % max, 12.7 % mean (Heat 0).
  // v2.10.344 (#1617, the warrior's floor-10 boss ×0.90): these were
  // 2 / 74 / 6400 and 52 / 348 / 11047.
  // v2.10.352 (the Drawer live for the mage: mana pours as it lands, the
  // three starters, Rime; the other callings unchanged): these were
  // 2 / 79 / 6476 and 53 / 352 / 11088.
  // v2.10.362 (the Carver live for the warrior: Fury carved as the die
  // lands, the three starters, the Bastion kit by floor; the other callings
  // unchanged): these were 2 / 93 / 6593 and 56 / 363 / 11271.
  // v2.10.373 (the starters unlock by floor, 1 / 5 / 10, for the mage and
  // the warrior; balance-neutral in the sweep): these were 3 / 98 / 6729 and
  // 58 / 361 / 11273.
  // v2.10.375 (the Inker, the Kindler and the Tracker live for the rogue,
  // the cleric and the ranger in new Tower climbs): these were
  // 2 / 100 / 6765 and 58 / 366 / 11305.
  // v2.10.382 (the skill pools no longer deal a foe's skill, a clan's
  // secret, a sub-clan's, a fusion, an ascension or a merge-only legendary;
  // the cleric's foes ×1.10 on rules 11 and up, was 1.035): these were
  // 6 / 116 / 7131 and 79 / 374 / 11714.
  // v2.10.393 (the foes roll their own dice in new climbs, the user's
  // "enemy die like the player's", their blow matched per calling,
  // foe_real_dice.dart): these were 6 / 106 / 7098 and 75 / 372 / 11533.
  // On 3,000 seeds a calling, Heats 0 and 3, the top is within 0.8 of the
  // move lists' for every calling (the PR's table).
  // v2.10.399 (the foe's die shows the face of the move it plays, a label
  // only; the person bosses throw the tempest die, the tally die had no
  // Skill face): these were 5 / 89 / 6942 and 70 / 358 / 11376. On 3,000
  // seeds a calling, Heats 0 and 3, every cell within 0.5 of v2.10.393.
  // v2.10.406, rules 23 (three rare merchants at the bonfire, each 4% of
  // the chance merchants in his band, out of the Stranger's half): these
  // were 5 / 90 / 6952 and 71 / 363 / 11562. On 3,000 seeds a calling,
  // Heats 0 and 3, every cell within 0.2 of rules 22 (the PR's table).
  // v2.10.426: the first Legate (tower_first_legate.dart, the floor-10
  // boss at 0.85 health until a player goes past floor 10 once) softens the
  // no-unlocks climbs only; these were 4 / 90 / 6937.
  // v2.10.430: floor 21 as a slope (tower_upper_slope.dart, the upper foes'
  // extra health over floors 21 to 24), on top of 426: these were
  // 3 / 87 / 7075 and 72 / 361 / 11545.
  // v2.10.439 (the Carver's Tower Face no longer keeps itself: a Guard of 2,
  // not Steady; the sim never applied the self-keep, so only a Hex, which
  // now may roll that face again, moves the bot): these were 3 / 87 / 7076
  // and 73 / 361 / 11559.
  // v2.10.440 (the preselected face rates a skill on a plain face as the
  // fight plays it, so the bot sets new skills on a plain Guard or Strike
  // instead of overwriting one it holds; the sweep: +3.2 at Heat 0 and +1.7
  // at Heat 3 on average, docs/proposals/tower-complexity-by-floor.md
  // section 4): these were 3 / 92 / 7171 and 72 / 366 / 11613.
  // v2.10.443, rules 24 (the Kindler's spells feed the Watchfire, the bot
  // wants four for it, its foes 1.11; the PR's table): these were
  // 8 / 103 / 7475 and 92 / 386 / 12007.
  // v2.10.447 (the clans by oath: each clan's cards after its oath only,
  // a fourth clan): these were 10 / 131 / 7847 and 100 / 389 / 12075.
  // v2.10.450 (the Drawer's Intelligence on the Dominion's stat card, a
  // clan's stat card honouring the stat chosen): these were 11 / 128 / 7794
  // and 97 / 385 / 12112.
  // v2.10.454 (the merged skills' rules, new climbs): was 9 / 126 / 7757.
  // The December review's climb fixes (#1801 to #1838: a skipped floor pays
  // when fought, no salve at full health, a fixed shop after a talk): was
  // 5 / 132 / 7814.
  // The December review's low entries (#1842: Low Blow, the Pack Leader): was
  // 5 / 131 / 7804. Rules 25 (a failed test replays one floor): was
  // 7 / 133 / 7827 with those, 5 / 131 / 7810 without.
  // The December review's rule fixes (#1791, #1792, #1797, #1800): was
  // 7 / 133 / 7833.
  // Rules 26 (the giants on floors 15 and 25, the old wardens as Elites of
  // 11-14 and 21-24; on 2.10.465, every average within 0.5): was 5 / 133 / 7820.
  // The giants on 2.10.474 (with #1884's five Tower fixes): was 5 / 138 / 7913.
  // Rules 27 (#1854: no spell dealt to the Carver): was 4 / 140 / 7887.
  // 2.10.487 (rules 28's Empty Face, the first skill set on it, its late
  // foes; the simulator placing a skill as the app's offer does): was 8 / 153 / 8080.
  // 2.10.494 (rules 29: the weather in stretches of five floors, the fight's
  // condition told before it; and the simulated hero rolling the Empty Face
  // again as a player does, QA's find): was
  // 18 / 138 / 7921.
  // 25 December 2026, rules 31 (#1917: no untold anomaly on an ordinary
  // floor): was 15 / 145 / 8074.
  // The simulator plays the skills' extras (#1798, QA's OK): was
  // 17 / 143 / 8056.
  // Whirlwind's half splash (#1879) and the merchant of floor 9 (#1241,
  // tower_floor9_stall.dart): was 17 / 142 / 8052.
  // 2.10.530, rules 33 live (the Elite told before its fight, its XP
  // unpaid; every rank gains at least one; QA's OK; on rules 32 the bot
  // still gives the old pin): was 19 / 157 / 8347.
  // 2.10.538, rules 34 live (the stun rule and its foes' health by calling,
  // the user's yes; QA's OK; on rules 33 the bot still gives the old pin):
  // was 20 / 157 / 8383.
  // 2.10.543, the simulator plays the app's fight (momentum, Echo, the
  // shield's ward, Windwalker; the user's yes of 28 December 2026; QA's OK):
  // was 16 / 158 / 8441.
  // 2.10.544 (#1978: a gear pouch holds what it says late in a climb; QA's OK): was 19 / 162 / 8591.
  // 2.10.550, rules 37 (floors 1 to 5 under a clear sky; QA's OK): was
  // 20 / 161 / 8586.
  // 2.10.561, rules 38 (the oaths' second version, the user's yes of 30
  // December 2026; QA's OK; on rules 37 the bot still gives the old pin): was
  // 19 / 162 / 8576.
  // 2.10.564, rules 38's counterweight (the foes' health by calling from
  // floor 6 on new climbs, the user's option 1; QA's OK): was 31 / 174 / 8824.
  // 2.10.565 (rules 39 live, the peoples' skills; QA's sign): was 22 /
  // 156 / 8527.
  // Then the user's changes to the 25: was 21 / 179 / 8637.
  // 2.10.570, rules 40 live (the goblin's machine; on rules 39 the
  // bot still gives the old pin): was 21 / 179 / 8648.
  const none = (top: 23, floor20: 186, floorSum: 8813);
  // v2.10.454: was 90 / 380 / 12012; the December review's climb fixes: was
  // 94 / 388 / 12120.
  // The December review's low entries (#1842: Low Blow, the Pack Leader): was
  // 95 / 388 / 12122. Rules 25: was 96 / 387 / 12112 with those,
  // 96 / 392 / 12165 without.
  // The December review's rule fixes (#1791, #1792, #1797, #1800): was
  // 98 / 391 / 12153.
  // Rules 26 (the giants on floors 15 and 25, the old wardens as Elites of
  // 11-14 and 21-24; on 2.10.465, every average within 0.5): was 100 / 391 / 12155.
  // Rules 27 (#1854: no spell dealt to the Carver): was 88 / 390 / 12109.
  // 2.10.487 (rules 28's Empty Face, the first skill set on it, its late
  // foes; the simulator placing a skill as the app's offer does): was 97 / 392 / 12190.
  // 2.10.494 (rules 29: the weather in stretches of five floors, the fight's
  // condition told before it; and the simulated hero rolling the Empty Face
  // again as a player does, QA's find): was
  // 113 / 380 / 12076.
  // Rules 31 (#1917): was 115 / 385 / 12121.
  // The simulator plays the skills' extras (#1798, QA's OK): was
  // 120 / 390 / 12202.
  // Whirlwind's half splash (#1879) and the merchant of floor 9 (#1241): was
  // 121 / 391 / 12212.
  // 2.10.530, rules 33 live (QA's OK; on rules 32 the bot still gives the
  // old pin): was 114 / 391 / 12171.
  // 2.10.538, rules 34 live (QA's OK; on rules 33 the bot still gives the
  // old pin): was 124 / 398 / 12301.
  // 2.10.543, the simulator plays the app's fight (QA's OK): was
  // 115 / 397 / 12289.
  // 2.10.544 (#1978: a gear pouch holds what it says late in a climb; QA's OK): was 135 / 398 / 12401.
  // 2.10.550, rules 37 (floors 1 to 5 under a clear sky; QA's OK): was
  // 135 / 398 / 12383.
  // 2.10.561, rules 38 (the oaths' second version; QA's OK; on rules 37 the
  // bot still gives the old pin): was 133 / 395 / 12339.
  // 2.10.564, rules 38's counterweight (the user's option 1; QA's OK): was
  // 140 / 402 / 12426.
  // 2.10.565 (rules 39 live; QA's sign): was 126 / 405 / 12397.
  // Then the user's changes to the 25: was 143 / 398 / 12469.
  // 2.10.570, rules 40 live (the goblin's machine; on rules 39 the
  // bot still gives the old pin): was 143 / 400 / 12515.
  const all = (top: 152, floor20: 416, floorSum: 12721);

  // The pins above are the game's only while the bot plays what a new climb
  // plays: the seven rules on, with no test switch set.
  test('the live Tower plays the rules of v2.10.200', () {
    expect(towerSkillFaceOverride, isNull);
    expect(towerRiskyGambleOverride, isNull);
    expect(towerPresenceOverride, isNull);
    expect(towerCoinSinkOverride, isNull);
    expect(towerCalmFirstOverride, isNull);
    expect(towerClansOpenOverride, isNull);
    expect(towerClanRankOverride, isNull);
    expect([
      towerSkillFaceOn,
      towerRiskyGambleOn,
      towerPresenceOn,
      towerCoinSinkOn,
      towerCalmFirstOn,
      towerClansOpenOn,
      towerClanRankOn,
    ], everyElement(isTrue),
        reason: 'a rule of v2.10.200 is off for new climbs');
    final run = playTowerRun(
        seed: 1,
        data: towerDataFromAssets(),
        events: towerEventsLive,
        rules: towerRulesLive);
    expect([
      run.skillFace,
      run.riskyGamble,
      run.presence,
      run.coinSink,
      run.calmFirst
    ], everyElement(isTrue),
        reason: 'the bot\'s climb does not play a rule of v2.10.200');
  });

  // #1795 (a placed skill takes its face alone, for new climbs): no unlocks
  // was 17 / 143 / 8058; all unlocks unchanged.
  test('the live Tower, no unlocks, is the pinned curve', () {
    final m = _measure(const TowerProgress());
    expect(m, none,
        reason: 'live Tower, no unlocks: top ${m.top}, floor 20 ${m.floor20}, '
            'floor sum ${m.floorSum} (mean ${m.floorSum / 500})');
  });

  test('the live Tower, all unlocks, is the pinned curve', () {
    final m = _measure(towerAllUnlocked);
    expect(m, all,
        reason: 'live Tower, all unlocks: top ${m.top}, floor 20 ${m.floor20}, '
            'floor sum ${m.floorSum} (mean ${m.floorSum / 500})');
  });
}
