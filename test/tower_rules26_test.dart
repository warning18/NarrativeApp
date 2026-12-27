// Rules 26, the giants (the user's go of 24 December 2026): floors 15 and
// 25's guardian is the floor's giant in place of the drawn warden, with the
// pool's average warden's strength; a climb on rules 25 keeps its warden;
// the giants are met only in the Tower.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/combat_engine.dart';
import 'package:narrative_data_app/data/sub_node_engine.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

void main() {
  final enemies = jsonDecode(
    File('assets/gamedata/enemies.json').readAsStringSync(),
  ) as Map<String, dynamic>;

  test('rules 26 holds the giants; 29 is live', () {
    expect(towerRulesLive, 33);
    expect(towerRulesMax, 33);
    expect(towerGiantWardensRules, 26);
  });

  test(
      "floors 15 and 25: the giant on rules 26, the drawn warden on 25, "
      "every other floor the same", () {
    for (var seed = 1; seed <= 20; seed++) {
      final now = towerFloorsFor(seed, enemies, rules: 26);
      final before = towerFloorsFor(seed, enemies, rules: 25);
      for (var i = 0; i < now.length; i++) {
        final floor = i + 1;
        if (towerGiantWardens[floor] case final giant?) {
          expect(now[i].enemyIds, [giant], reason: 'seed $seed floor $floor');
          expect(towerWardens[floor], contains(before[i].enemyIds.single));
        } else if (towerOldWardenPoolOf(floor) != null &&
            (now[i].elite || before[i].elite)) {
          // A lone Elite here may be an old warden (the test below).
          expect(now[i].elite, isTrue);
        } else {
          expect(
            now[i].enemyIds,
            before[i].enemyIds,
            reason: 'seed $seed floor $floor',
          );
        }
      }
    }
  });

  test(
      "a giant's strength: its pool's average warden's, fitted on the "
      "climbs", () {
    for (final MapEntry(key: floor, value: id) in towerGiantWardens.entries) {
      final giant = enemies[id] as Map<String, dynamic>;
      num avg(String k) =>
          towerWardens[floor]!
              .map((w) => (enemies[w] as Map)[k] as num)
              .reduce((a, b) => a + b) /
          towerWardens[floor]!.length;
      final power = (giant['maxHealth'] as num) * (giant['damage'] as num);
      // Fitted on 1,000 climbs a calling (every average within 0.3 of rules
      // 25): health x damage within a fifth of the pool's average.
      expect(
        power / (avg('maxHealth') * avg('damage')),
        closeTo(1, .2),
        reason: id,
      );
      expect(giant['guile'], avg('guile').round(), reason: id);
      // A boss on the boss curve as the wardens are (its phase).
      expect(isBossEnemy(id, giant), isTrue, reason: id);
      expect(isTowerOnlyEnemy(giant), isTrue, reason: id);
    }
  });

  test('the giants are never a story draw nor an ordinary Tower foe', () {
    final story = SubNodeEngine.filterEnemyPool(
      enemies: enemies,
      unlockedEnemyIds: const [],
      chapter: 99,
    );
    for (final id in towerGiantWardens.values) {
      expect(story, isNot(contains(id)));
      for (var chapter = 1; chapter <= 8; chapter++) {
        expect(towerPoolOf(chapter, enemies), isNot(contains(id)));
      }
    }
  });

  test(
    "the replaced wardens: each met as a lone Elite of the floors before "
    "its giant, never on 15 or 25, the floors' other fights as on rules 25",
    () {
      final met = <String, Set<int>>{};
      for (var seed = 1; seed <= 400; seed++) {
        final now = towerFloorsFor(seed, enemies, rules: 26);
        final before = towerFloorsFor(seed, enemies, rules: 25);
        for (var i = 0; i < now.length; i++) {
          final floor = i + 1;
          final pool = towerOldWardenPoolOf(floor);
          for (final id in now[i].enemyIds) {
            final old = [...towerWardens[15]!, ...towerWardens[25]!];
            if (old.contains(id)) {
              expect(pool, isNotNull, reason: 'seed $seed: $id on $floor');
              expect(pool, contains(id), reason: 'seed $seed floor $floor');
              expect(now[i].elite, isTrue);
              expect(now[i].enemyIds, hasLength(1));
              (met[id] ??= {}).add(floor);
            }
          }
          // A floor that is no Elite on rules 26 is the same fight as on 25.
          if (pool == null || !now[i].elite) {
            if (towerGiantWardens[floor] == null) {
              expect(
                now[i].enemyIds,
                before[i].enemyIds,
                reason: 'seed $seed floor $floor',
              );
            }
          }
        }
      }
      for (final id in [...towerWardens[15]!, ...towerWardens[25]!]) {
        expect(met[id], isNotNull, reason: '$id never met');
        expect(met[id]!.any((f) => f == 15 || f == 25), isFalse);
      }
    },
  );

  test('the story is unchanged: the replaced wardens keep their records', () {
    for (final id in [...towerWardens[15]!, ...towerWardens[25]!]) {
      final e = enemies[id] as Map<String, dynamic>;
      expect(isTowerOnlyEnemy(e), isFalse, reason: id);
      expect(isBossEnemy(id, e), isTrue, reason: id);
    }
    expect(towerOldWardenEliteScale, 1.0);
    expect(towerOldWardenLateScale, 0.8);
  });
}
