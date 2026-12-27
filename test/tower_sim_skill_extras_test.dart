// #1798: the simulated hero plays a skill's extras as the app's fight does
// (a pierce, a splash on the other foes, a status on every foe, a second
// status, a cleanse), so the sweeps no longer count those cards as plain
// hits. Measured on 8,000 climbs a calling: our figures moved by at most
// 0.11 point (docs/simulation/descent-study-dec26.md).
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/sim_combat.dart'
    show debugSimExtras, simSkillExtras;
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  /// The extras played over [seeds] climbs of [calling], every unlock.
  Map<String, int> played(String calling, int seeds) {
    debugSimExtras.clear();
    for (var seed = 1; seed <= seeds; seed++) {
      playTowerRun(
        seed: seed,
        data: data,
        professionId: calling,
        progress: towerAllUnlocked,
      );
    }
    return Map.of(debugSimExtras);
  }

  tearDown(() => simSkillExtras = true);

  test('on: the cleric pierces, the mage and the ranger splash', () {
    expect(simSkillExtras, isTrue);
    expect(
      played('cleric', 40)['pierce'] ?? 0,
      greaterThan(0),
      reason: 'Dawn Lance goes through guard and armour',
    );
    expect(
      played('mage', 60)['splash'] ?? 0,
      greaterThan(0),
      reason: 'Chain Lightning and Stormcaller reach the pack',
    );
    expect(
      played('ranger', 60)['splash'] ?? 0,
      greaterThan(0),
      reason: 'Rain of Arrows falls on every foe',
    );
  });

  test('off: none is played, as before', () {
    simSkillExtras = false;
    expect(played('cleric', 40), isEmpty);
    expect(played('mage', 60), isEmpty);
  });
}
