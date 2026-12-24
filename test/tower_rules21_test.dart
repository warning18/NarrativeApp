// The Tower's rules 21 (v2.10.321, tower_floors.dart, towerUpperFoeRules):
// the user's harder Tower, "a careful player wins sometimes, not always".
// The foes strike 8 % harder from floor 11 and have 8 % more health from
// floor 21. A climb begun on rules 20 keeps the foes as they were.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerFloor floorOf(int seed, int floor, int rules) => towerFloorOf(
      towerStart(
              seed: seed,
              raceId: 'human',
              professionId: 'warrior',
              rules: rules,
              data: data)
          .copyWith(floor: floor),
      data);

  test('rules 21 was live; 22 is now the newest', () {
    expect(towerRulesLive, 25);
    expect(towerRulesMax, 28);
    expect(towerUpperFoeRules, 21);
    expect([towerUpperFoeDamage, towerUpperFoeHealth], [1.08, 1.08]);
  });

  test('the foes strike 8 % harder from floor 11, more alive from 21', () {
    for (final f in [1, 10, 11, 20, 21, 30]) {
      final before = floorOf(7, f, 20);
      final now = floorOf(7, f, 21);
      final damage = now.damageFor('human', 'warrior', 0) /
          before.damageFor('human', 'warrior', 0);
      expect(damage, closeTo(f >= 11 ? 1.08 : 1.0, 1e-9), reason: 'floor $f');
      expect(now.topHealthScale, f >= 21 ? 1.08 : 1.0, reason: 'floor $f');
      expect(before.topHealthScale, 1.0, reason: 'floor $f');
      final health =
          now.modifiersFor('warrior', raceId: 'human').healthMultiplier;
      expect(health, f >= 21 ? 1.08 : 1.0, reason: 'floor $f');
    }
  });
}
