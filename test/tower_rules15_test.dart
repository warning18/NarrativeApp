// The Tower's rules 15, the Heat eased (the user's answer to Core's deep
// review, 3 December 2026): Smoke's floor-10 boss takes one more affix, not
// two (the wardens and the later bosses keep two); Ash's upper Tower foes
// ×1.18 in place of ×1.30, and Ash's own rule on floors 1 to 10 (their foes
// ×1.05). A climb begun on rules 14 or before keeps its ladder.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_tables.dart';

void main() {
  test('rules 15 was live; 20 is now the newest', () {
    expect(towerRulesLive, 33);
    expect(towerRulesMax, 33);
    expect(towerHeatRules15, 15);
  });

  test('Smoke: the floor-10 boss one affix, the other peaks two', () {
    for (var heat = 2; heat <= 5; heat++) {
      expect(
        towerHeatAffixesOf(heat, TowerFloorKind.boss, rules: 15, floor: 10),
        1,
      );
      expect(
        towerHeatAffixesOf(heat, TowerFloorKind.boss, rules: 14, floor: 10),
        2,
      );
      for (final floor in [20, 30]) {
        expect(
          towerHeatAffixesOf(
            heat,
            TowerFloorKind.boss,
            rules: 15,
            floor: floor,
          ),
          2,
        );
      }
      for (final floor in [5, 15, 25]) {
        expect(
          towerHeatAffixesOf(
            heat,
            TowerFloorKind.warden,
            rules: 15,
            floor: floor,
          ),
          2,
        );
      }
    }
    // Under Smoke, none; an ordinary floor, none.
    expect(towerHeatAffixesOf(1, TowerFloorKind.boss, rules: 15, floor: 10), 0);
    expect(
      towerHeatAffixesOf(3, TowerFloorKind.fight, rules: 15, floor: 10),
      0,
    );
  });

  test('Ash: the upper Tower ×1.18, floors 1 to 10 ×1.05 on top', () {
    for (var floor = 1; floor <= 30; floor++) {
      final now = towerHeatScaleOf(5, floor, rules: 15);
      final before = towerHeatScaleOf(5, floor, rules: 14);
      if (floor < towerHeatUpperFloor) {
        expect(now, closeTo(before * 1.05, 1e-9), reason: 'floor $floor');
      } else {
        expect(
          now / before,
          closeTo(1.18 / 1.30, 1e-9),
          reason: 'floor $floor',
        );
      }
      // Below Ash, the ladder is rules 14's.
      for (var heat = 0; heat <= 4; heat++) {
        expect(
          towerHeatScaleOf(heat, floor, rules: 15),
          towerHeatScaleOf(heat, floor, rules: 14),
          reason: 'heat $heat floor $floor',
        );
      }
    }
  });
}
