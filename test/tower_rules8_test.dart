// Tower rules 8 (v2.10.72): Heat bites from its first steps. Embers' foes
// ×towerR8HeatFoeScale (1.035, was 1.02) and Flame's Elites
// +towerR8HeatEliteBonus (.60, was .10), on a climb begun on rules 8; rules
// 1 to 7 keep their ladder (a climb keeps the rules it began on).
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  // Rules 8 (towerHeatRules, the user's call): Embers and Flame bite
  // harder on a climb begun on rules 8; rules 1 to 7 keep their ladder.
  group('rules 8: Embers and Flame bite', () {
    test('Embers: every foe ×1.035 on rules 8, ×1.02 on rules 6 and 7', () {
      expect(towerHeatRules, 8);
      for (final floor in [1, 10, 11, 30]) {
        expect(towerHeatScaleOf(1, floor, rules: 8), towerR8HeatFoeScale);
        expect(towerHeatScaleOf(1, floor, rules: 7), towerRetuneHeatFoeScale);
        expect(towerHeatScaleOf(0, floor, rules: 8), 1.0);
      }
      expect(towerR8HeatFoeScale, 1.035);
      // Pyre and Ash keep their factors; Ash's still replaces Embers' up
      // high.
      expect(
        towerHeatScaleOf(4, 12, rules: 8),
        closeTo(towerR8HeatFoeScale * towerRetuneHeatPyreFoeScale, 1e-12),
      );
      expect(
        towerHeatScaleOf(5, 12, rules: 8),
        closeTo(
          towerRetuneHeatAshFoeScale * towerRetuneHeatPyreFoeScale,
          1e-12,
        ),
      );
      expect(towerHeatScaleOf(5, 5, rules: 8), towerR8HeatFoeScale);
    });

    test('Flame: Elites +.60 on rules 8, +.10 on rules 6 and 7', () {
      expect(towerEliteChanceOf(3, 12, .12, rules: 8), closeTo(.72, 1e-12));
      expect(towerEliteChanceOf(3, 12, .12, rules: 7), closeTo(.22, 1e-12));
      expect(towerEliteChanceOf(2, 12, .12, rules: 8), .12);
      expect(towerEliteChanceOf(3, 10, .12, rules: 8), .12);
      expect(towerEliteChanceOf(3, towerTop, .12, rules: 8), .12);
      // Flame's healing is the same on every rules.
      expect(
        towerRecoveryShareFor(3, rules: 8, floor: 12),
        towerRecoveryShareFor(3, rules: 7, floor: 12),
      );
    });

    test(
        'the floors of a climb on rules 8: more Elites at Flame, the same '
        'below', () {
      List<TowerFloor> of(int seed, int heat, int rules) => towerFloorsFor(
            seed,
            data.enemies,
            events: towerEventsLive,
            heat: heat,
            rules: rules,
          );
      var seven = 0, eight = 0;
      for (var seed = 1; seed <= 100; seed++) {
        expect(
          [for (final f in of(seed, 2, 8)) f.elite],
          [for (final f in of(seed, 2, 7)) f.elite],
        );
        seven += of(seed, 3, 7).where((f) => f.elite).length;
        eight += of(seed, 3, 8).where((f) => f.elite).length;
      }
      expect(eight, greaterThan(seven));
    });
  });
}
