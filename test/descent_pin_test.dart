// The Green Descent's pins (v2.10.452, the user's option A + 10%): the bot's
// descents with every unlock at Heat 0, twenty seeds a calling, for a new
// descent (the gate: cores, quiet first depths, the late foes' 10%) and for
// one begun before (no gate: its rules 16 as they were, only the
// lost-reward fixes, which reach every descent). When a change moves them
// ON PURPOSE, the new numbers go here with the reason.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  const callings = ['warrior', 'mage', 'rogue', 'cleric', 'ranger'];

  /// (descents won, sum of the depths reached) per calling.
  Map<String, (int, int)> play() => {
        for (final c in callings)
          c: () {
            var won = 0, depths = 0;
            for (var seed = 1; seed <= 20; seed++) {
              final run = playTowerRun(
                  seed: seed,
                  data: data,
                  professionId: c,
                  progress: towerAllUnlocked,
                  descent: true);
              expect(run.isDescent, isTrue);
              if (run.status == TowerStatus.won) won++;
              depths += run.floorReached;
            }
            return (won, depths);
          }(),
      };

  tearDown(() {
    descentGateOverride = null;
    descentConditionToldOverride = null;
    descentClearStartOverride = null;
    descentOathTermsOverride = null;
    descentPeopleSkillsOverride = null;
  });

  test('a new descent: the gate', () {
    // Main's 439 to 443 (the Steady faces, the plain-face pick, the
    // Kindler's spells) and the rare keepers at the trader's stop: was
    // warrior (2, 324), mage (3, 361), rogue (5, 367), cleric (2, 343),
    // ranger (6, 379).
    // Main 2.10.462 (the Hex, wards, the Descent's events): was warrior
    // (3, 338), mage (4, 373), rogue (4, 354), cleric (5, 328), ranger
    // (7, 376).
    // Option A (Edge and Aim asleep in a gated descent): was rogue
    // (3, 365), ranger (6, 371).
    // Main 2.10.467: was mage (2, 364).
    // 2.10.487 (rules 28's Empty Face with its Descent scales, and the
    // bot's descent meeting the app's foes, towerFloorOf): was warrior
    // (3, 352), mage (3, 367), rogue (2, 335), cleric (3, 331), ranger
    // (5, 369).
    // The simulated hero rolls the Empty Face again, as a player does (Core's
    // correction, ff0b3182b; the Descent has no weather): was warrior
    // (5, 364), mage (3, 356), rogue (5, 343), cleric (5, 347), ranger
    // (3, 337).
    // 2.10.496 (rules 30's Descent scales for new descents: warrior x0.99,
    // cleric x1.065): was warrior (4, 362), cleric (6, 369).
    // 2.10.506, rules 31 (#1917: no anomaly on an ordinary depth, only the
    // storms; on 8,000 seeds every calling within +0.26 points): was warrior
    // (4, 349), mage (2, 362), rogue (5, 333), cleric (6, 365), ranger
    // (3, 337).
    // Rules 32, the Descent's update (rewards at the guardians, the last
    // guardians harder, its own sky, its Elites told, the counterweight by
    // calling; on 8,000 seeds every calling within 1.5 points): was warrior
    // (4, 347), mage (4, 376), rogue (5, 329), cleric (5, 355), ranger
    // (4, 346).
    // 2.10.538, rules 34 (the stun rule and its foes' health by calling, for
    // new descents; the user's yes): was warrior (6, 372), mage (7, 409),
    // rogue (5, 385), cleric (2, 331), ranger (7, 365).
    // 2.10.539, rules 35 (a deep Treasure's step up, the foes x1.035 from
    // depth 7; the user's yes): was warrior (5, 363), mage (6, 413),
    // rogue (5, 387), cleric (1, 336), ranger (8, 378).
    // 2.10.541 (the Descent's condition told before the fight, drawn on the
    // node's own stream: the same odds, other seeds; 23 wins as before):
    // was warrior (6, 358), mage (5, 399), rogue (5, 360), cleric (3, 339),
    // ranger (4, 342).
    // 2.10.543 (the simulator plays the app's fight: momentum, Echo, the
    // shield's ward, Windwalker; the user's yes of 28 December 2026; 23 wins
    // as before): was warrior (5, 368), mage (4, 398), rogue (7, 381),
    // cleric (3, 324), ranger (4, 355).
    // 2.10.544 (#1978: a gear pouch holds what it says late in a climb; QA's OK): was warrior (3, 365), mage (6, 397),
    // rogue (8, 385), cleric (2, 322), ranger (4, 355); 23 wins, now 29.
    // 2.10.550, rules 37 (a new descent's first stretch of sky clear; QA's
    // OK): was warrior (5, 372), mage (9, 406), rogue (9, 392), cleric
    // (2, 322), ranger (4, 355); 29 wins, now 31.
    // 2.10.561, rules 38 (the oaths; with them off, this pin is unchanged;
    // QA's OK; 31 wins, now 36): was warrior (5, 372), mage (8, 401), rogue
    // (10, 393), cleric (3, 325), ranger (5, 357).
    // 2.10.565, rules 39 live (a new descent plays the peoples' skills;
    // QA's sign): was mage (7, 399), rogue (7, 397), cleric (4, 325),
    // ranger (10, 400); the warrior the same.
    // Then the user's changes to the 25: was rogue (6, 390), ranger
    // (9, 406).
    // 2.10.570, rules 40 live (the goblin's machine): was warrior (8, 391),
    // mage (8, 394), rogue (6, 385), cleric (3, 331), ranger (9, 401).
    expect(play(), const {
      'warrior': (7, 394),
      'mage': (9, 403),
      'rogue': (6, 376),
      'cleric': (3, 335),
      'ranger': (9, 413),
    });
  });

  test('a descent begun before: no gate, its old rules', () {
    descentGateOverride = false;
    // Begun before rules 37: its own first sky (QA's call, 550).
    descentClearStartOverride = false;
    // Begun before rules 38: its old oath (the manager's call, 561).
    descentOathTermsOverride = false;
    // Begun before rules 39: no peoples' skills (the manager's call, 39).
    descentPeopleSkillsOverride = false;
    // Main's 439 to 443, which every descent plays (the gate keeps only
    // 452's own numbers): was warrior (3, 291), mage (6, 383), rogue
    // (5, 361), cleric (6, 373), ranger (5, 332).
    // Main 2.10.462: was warrior (8, 370), mage (8, 415), rogue (7, 373),
    // cleric (5, 352), ranger (6, 363).
    // 2.10.487 (rules 28's Empty Face with its Descent scales, and the
    // bot's descent meeting the app's foes, towerFloorOf): was warrior
    // (8, 366), mage (4, 382), rogue (6, 379), cleric (5, 358), ranger
    // (7, 362).
    // The simulated hero rolls the Empty Face again (ff0b3182b): was
    // warrior (4, 352), mage (7, 387), rogue (3, 347), cleric (6, 331),
    // ranger (5, 342).
    // 2.10.496 (rules 30's Descent scales: this test lifts only the gate, so
    // its descents are begun on rules 30: warrior x0.99, cleric x1.065): was
    // warrior (4, 357), cleric (6, 344).
    // 2.10.506, rules 31 (this test lifts only the gate, so its descents
    // are begun on rules 31 and carry descentForetold): was warrior (4, 349),
    // mage (7, 391), rogue (4, 346), cleric (6, 339), ranger (6, 353).
    // Rules 32 (this test lifts only the gate, so its descents are begun on
    // rules 32 and carry descentUpdate): was warrior (6, 348), mage (6, 390),
    // rogue (5, 340), cleric (7, 349), ranger (6, 352).
    // Rules 34 (this test lifts only the gate, so its descents are begun on
    // rules 34 and carry stunRule): was warrior (10, 427), mage (9, 425),
    // rogue (5, 378), cleric (4, 341), ranger (7, 378).
    // 2.10.539 (this test lifts only the gate, so its descents are begun on
    // rules 35 and carry treasureRule): was warrior (9, 413), mage (9, 420),
    // rogue (5, 377), cleric (4, 345), ranger (6, 370).
    // 2.10.541 (this test lifts only the gate, so its descents carry the
    // condition told before the fight: 37 wins, was 35): was warrior
    // (8, 394), mage (9, 407), rogue (5, 364), cleric (6, 354), ranger
    // (7, 350).
    // 2.10.543 (the simulator plays the app's fight; 38 wins, was 37): was
    // warrior (9, 415), mage (9, 418), rogue (5, 383), cleric (6, 347),
    // ranger (8, 366).
    // 2.10.544 (#1978: a gear pouch holds what it says late in a climb; QA's OK): was warrior (10, 412), mage (9, 408),
    // rogue (4, 374), cleric (5, 338), ranger (10, 379); 38 wins, now 41.
    expect(play(), const {
      'warrior': (12, 422),
      'mage': (9, 408),
      'rogue': (5, 375),
      'cleric': (5, 341),
      'ranger': (10, 379),
    });
  });

  test('a descent begun before 2.10.541: no told condition, its exact pin', () {
    // A save from before 541 has no descentConditionTold: its fights roll
    // their condition as they did, so its pin is 539's to the seed.
    descentGateOverride = false;
    descentConditionToldOverride = false;
    descentClearStartOverride = false;
    descentOathTermsOverride = false;
    descentPeopleSkillsOverride = false;
    // 2.10.543 (the simulator plays the app's fight under it; still no told
    // condition, 36 wins, was 35): was warrior (8, 394), mage (9, 407),
    // rogue (5, 364), cleric (6, 354), ranger (7, 350).
    // 2.10.544 (#1978: a gear pouch holds what it says late in a climb; QA's OK); a descent begun before gets full pouches too: was warrior
    // (8, 385); 36 wins, now 39.
    expect(play(), const {
      'warrior': (11, 399),
      'mage': (8, 392),
      'rogue': (5, 377),
      'cleric': (6, 356),
      'ranger': (9, 379),
    });
  });
}
