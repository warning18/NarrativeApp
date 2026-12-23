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

  tearDown(() => descentGateOverride = null);

  test('a new descent: the gate', () {
    expect(play(), const {
      'warrior': (2, 324),
      'mage': (3, 361),
      'rogue': (5, 367),
      'cleric': (2, 343),
      'ranger': (6, 379),
    });
  });

  test('a descent begun before: no gate, its old rules', () {
    descentGateOverride = false;
    expect(play(), const {
      'warrior': (3, 291),
      'mage': (6, 383),
      'rogue': (5, 361),
      'cleric': (6, 373),
      'ranger': (5, 332),
    });
  });
}
