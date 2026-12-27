// The Green Descent's own foes (Descent PR 3, tower_descent.dart's pools,
// enemies.json's `descentOnly`): drawn on a descent only, never by the
// Tower or the story.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/combat_engine.dart'
    show isDescentOnlyEnemy;
import 'package:narrative_data_app/data/sub_node_engine.dart';
import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final roster = {
    for (final pool in descentFoePools) ...pool,
    for (final ids in descentGuardians.values) ...ids,
  };

  test('the 14 foes are in enemies.json, named in both languages', () {
    expect(roster.length, 14);
    const kinds = {'beast', 'construct', 'person', 'giant'};
    for (final id in roster) {
      final foe = data.enemies[id] as Map<String, dynamic>?;
      expect(foe, isNotNull, reason: id);
      expect(isDescentOnlyEnemy(foe), isTrue, reason: id);
      for (final key in [
        'enemyName',
        'enemyName_fr',
        'description',
        'description_fr',
      ]) {
        expect(foe![key].toString(), isNotEmpty, reason: '$id $key');
      }
      expect(kinds, contains(foe!['kind']), reason: id);
      expect((foe['maxHealth'] as num) > 0, isTrue);
    }
    // And no other foe is one.
    expect({
      for (final MapEntry(:key, :value) in data.enemies.entries)
        if (isDescentOnlyEnemy(value)) key,
    }, roster);
  });

  TowerRun on(int seed, DescentNode node) =>
      descentStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      ).copyWith(
        floor: node.depth,
        path: [for (var d = 1; d < node.depth; d++) 'd${d}l1', node.id],
      );

  test('a descent fights its own foes: the pools, the guardians', () {
    for (final seed in [1, 2, 3, 4, 5, 6, 7, 8]) {
      final map = descentMapOf(seed);
      for (final node in map.nodes.values) {
        final floor = towerFloorOf(on(seed, node), data);
        expect(floor.enemyIds, isNotEmpty);
        for (final id in floor.enemyIds) {
          expect(roster, contains(id), reason: 'seed $seed ${node.id}');
        }
        final guardians = node.depth > 1 ? descentGuardians[node.depth] : null;
        if (guardians != null) {
          expect(floor.enemyIds.single, isIn(guardians));
        } else {
          final pool = descentFoePools[descentStretchOf(node.depth)];
          expect(
            floor.enemyIds.every(pool.contains),
            isTrue,
            reason: 'seed $seed ${node.id}',
          );
          // A pack is one pack foe, as many as the stand-in's.
          if (floor.enemyIds.length > 1) {
            expect(floor.enemyIds.toSet().length, 1);
            expect(
              (data.enemies[floor.enemyIds.first] as Map)['packEligible'],
              isTrue,
            );
          }
        }
        if (node.kind == DescentNodeKind.elite) {
          expect(floor.elite || floor.elitePack, isTrue);
        }
      }
    }
  });

  test('the Tower and the story never draw them', () {
    for (var seed = 1; seed <= 60; seed++) {
      for (final heat in [0, 3]) {
        for (final floor in towerFloorsFor(
          seed,
          data.enemies,
          events: towerEventsLive,
          heat: heat,
          rules: towerRulesLive,
        )) {
          for (final id in floor.enemyIds) {
            expect(roster, isNot(contains(id)), reason: 'seed $seed');
          }
        }
      }
    }
    for (var chapter = 1; chapter <= 8; chapter++) {
      expect(
        towerPoolOf(chapter, data.enemies).toSet().intersection(roster),
        isEmpty,
      );
      expect(
        SubNodeEngine.filterEnemyPool(
          enemies: data.enemies,
          unlockedEnemyIds: const [],
          chapter: chapter,
        ).toSet().intersection(roster),
        isEmpty,
      );
    }
  });
}
