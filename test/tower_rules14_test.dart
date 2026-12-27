// The Tower's rules 14, the late walls (tower_doors.dart's
// towerLateWallScale; the user's go of 3 December 2026, option a, all four):
// each calling's deadliest late floor eased (×0.93), the floors before it
// harder (warrior ×1.04 and mage ×1.02 on 21 to 29, under their wall on 30;
// rogue ×1.04 and ranger ×1.02 on 11 to 19, under their wall on 20); the
// cleric untouched; a climb begun on rules 13 keeps its numbers.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun start(String calling, int rules) => towerStart(
        seed: 7,
        raceId: 'human',
        professionId: calling,
        rules: rules,
        data: data,
      );

  /// The late wall's share of [calling]'s foes on [floor]: rules 14's
  /// band scale over rules 13's, the same floor.
  double wallOn(String calling, int floor) {
    final r14 = start(calling, 14).copyWith(floor: floor);
    final r13 = start(calling, 13).copyWith(floor: floor);
    final base = towerFloorsFor(
      r14.seed,
      data.enemies,
      events: r14.events,
      heat: r14.heat,
      rules: r14.rules,
    )[floor - 1];
    return towerCallingBandFloorOf(r14, base).foeScale /
        towerCallingBandFloorOf(r13, base).foeScale;
  }

  test('rules 14 built (15 live since the Heat ease)', () {
    expect(towerRulesLive, 33);
    expect(towerRulesMax, 33);
    expect(towerLateWallRules, 14);
  });

  test('each wall eased, the floors before it harder, the rest as before', () {
    const cases = {
      'warrior': (30, 21, 1.04),
      'mage': (30, 21, 1.02),
      'rogue': (20, 11, 1.04),
      'ranger': (20, 11, 1.02),
    };
    for (final MapEntry(key: calling, value: (wall, from, before))
        in cases.entries) {
      for (var floor = 1; floor <= 30; floor++) {
        final expected = floor == wall
            ? 0.93
            : floor >= from && floor < wall
                ? before
                : 1.0;
        expect(
          wallOn(calling, floor),
          closeTo(expected, 1e-9),
          reason: '$calling floor $floor',
        );
      }
    }
    for (var floor = 1; floor <= 30; floor++) {
      expect(
        wallOn('cleric', floor),
        closeTo(1.0, 1e-9),
        reason: 'cleric floor $floor',
      );
    }
  });

  test('a climb begun on rules 13 keeps its numbers', () {
    for (final calling in ['warrior', 'mage', 'rogue', 'ranger', 'cleric']) {
      for (var floor = 1; floor <= 30; floor++) {
        expect(
          towerLateWallScaleOf(start(calling, 13).copyWith(floor: floor)),
          1.0,
          reason: '$calling floor $floor',
        );
      }
    }
  });
}
