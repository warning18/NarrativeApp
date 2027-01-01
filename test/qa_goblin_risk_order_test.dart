// QA: the goblin's weapon (rules 40) always carries a risk of a backfire, and
// each part more makes it larger (the user's rule of 1 January 2027: 5, 10,
// 15, 25, 35, 45, 55 %), with every Steady Hands a climb can take too. The
// risk drawn when it fires is the risk shown before.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/goblin_machine.dart';
import 'package:narrative_data_app/data/tower/tower_goblin_offers.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

const _asked = [5, 10, 15, 25, 35, 45, 55];
const _callings = ['warrior', 'ranger', 'rogue', 'cleric', 'mage'];

void main() {
  final data = towerDataFromAssets();

  /// The weapon of a climb that took [steady] Steady Hands and every Bigger
  /// Workshop: its kit read from the climb, as the fight reads it.
  GoblinKit kitWith(int steady, String calling) {
    final cards = [
      for (var i = 0; i < steady; i++) goblinSteadyHands,
      for (var i = 0; i < towerGoblinOffers[goblinBiggerWorkshop]!.most; i++)
        goblinBiggerWorkshop,
    ];
    final run = towerStart(
            seed: 1,
            raceId: 'dwarf',
            professionId: calling,
            rules: towerGoblinMachineRules,
            data: data)
        .copyWith(levelUps: {
      for (final (i, id) in cards.indexed)
        i + 1: [TowerReward(TowerRewardKind.goblin, id: id)],
    });
    expect(towerGoblinOffersTaken(run)[goblinSteadyHands] ?? 0, steady);
    return towerGoblinKitOf(run);
  }

  List<int> risks(GoblinKit kit, String calling) => [
        for (var parts = 1; parts <= goblinTopParts; parts++)
          GoblinMachine(calling: calling, parts: parts, kit: kit).riskNow,
      ];

  test('with no card: 5, 10, 15, 25, 35, 45, 55 %', () {
    for (final calling in _callings) {
      expect(risks(kitWith(0, calling), calling), _asked, reason: calling);
    }
    expect(GoblinMachine(calling: 'warrior').riskNow, 0, reason: 'no part');
  });

  test('every part carries a risk, larger than the one before', () {
    final most = towerGoblinOffers[goblinSteadyHands]!.most;
    expect(most, greaterThan(0));
    for (final calling in _callings) {
      var before = <int>[];
      for (var steady = 0; steady <= most; steady++) {
        final kit = kitWith(steady, calling);
        expect(kit.maxParts, goblinTopParts);
        final at = risks(kit, calling);
        final what = '$calling, $steady Steady Hands: $at';
        expect(at.first, greaterThan(0), reason: what);
        expect(at.last, lessThan(100), reason: what);
        for (var i = 1; i < at.length; i++) {
          expect(at[i], greaterThan(at[i - 1]),
              reason: '$what: ${i + 1} parts');
        }
        // A Steady Hands never adds to a risk, and takes some off the whole
        // weapon.
        if (before.isNotEmpty) {
          for (var i = 0; i < at.length; i++) {
            expect(at[i], lessThanOrEqualTo(before[i]), reason: what);
          }
          expect(at.last, lessThan(before.last), reason: what);
        }
        before = at;
      }
    }
  });

  test('the risk drawn is the risk shown', () {
    for (final calling in _callings) {
      for (var steady = 0;
          steady <= towerGoblinOffers[goblinSteadyHands]!.most;
          steady++) {
        final kit = kitWith(steady, calling);
        for (var parts = 1; parts <= goblinTopParts; parts++) {
          GoblinMachine weapon() =>
              GoblinMachine(calling: calling, parts: parts, kit: kit);
          // Too few parts to fire (the cleric's and the mage's one part).
          if (!weapon().canFire) continue;
          // One draw in the middle of each of the hundred points.
          final backfires = [
            for (var i = 0; i < 100; i++)
              if (weapon().fire(() => (i + .5) / 100)!.backfired) i,
          ].length;
          expect(backfires, weapon().riskNow,
              reason: '$calling, $parts parts, $steady Steady Hands');
        }
      }
    }
  });
}
