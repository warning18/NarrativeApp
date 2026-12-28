// The Green Descent's battlefield condition told before the fight
// (v2.10.541, the user's yes): drawn from the node's own seed
// (descentNodeConditionOf), by the odds the fight rolled with until now, and
// played as told, with no second draw. New descents only.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_condition.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_fight_launcher.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun start(int seed) => descentStart(
      seed: seed, raceId: 'human', professionId: 'warrior', data: data);

  /// [run] standing on [node] (its path to it), before its fight.
  TowerRun at(TowerRun run, DescentNode node) {
    final map = descentMapOfRun(run);
    final path = <String>[node.id];
    var up = node;
    while (up.depth > 1) {
      up = map.nodes.values
          .firstWhere((p) => p.depth == up.depth - 1 && p.next.contains(up.id));
      path.insert(0, up.id);
    }
    return run.copyWith(
        floor: node.depth, path: path, status: TowerStatus.climbing);
  }

  Iterable<DescentNode> fights(TowerRun run) => descentMapOfRun(run)
      .nodes
      .values
      .where((n) => descentStopKindOf(n) == null);

  test('a new descent tells its conditions; one begun before does not', () {
    final run = start(3);
    expect(run.descentConditionTold, isTrue);
    expect(towerConditionTold(run), isTrue);
    expect(TowerRun.fromJson(run.toJson()).descentConditionTold, isTrue);
    final old = TowerRun.fromJson(run.toJson()..remove('descentConditionTold'));
    expect(old.descentConditionTold, isFalse);
    for (final n in fights(old)) {
      expect(descentNodeConditionOf(old, n, data), isNull);
    }
    // Its fight rolls its own as it opens, as before.
    final node = fights(old).firstWhere((n) => n.depth == 5);
    final here = at(old, node);
    final floor = descentFloorOf(here, data);
    final modifiers = towerFightScreen(here, floor, {
      for (final id in floor.enemyIds)
        id: data.enemies[id] as Map<String, dynamic>,
    }).modifiers;
    expect(modifiers.conditionTold, isFalse);
  });

  test('the fight plays the told condition, no second draw', () {
    var told = 0;
    for (var seed = 1; seed <= 40; seed++) {
      final run = start(seed);
      for (final node in fights(run)) {
        final here = at(run, node);
        final floor = descentFloorOf(here, data);
        final want = descentNodeConditionOf(run, node, data);
        expect(towerConditionOf(here, floor), want,
            reason: 'seed $seed ${node.id}');
        final modifiers = towerFightScreen(here, floor, {
          for (final id in floor.enemyIds)
            id: data.enemies[id] as Map<String, dynamic>,
        }).modifiers;
        expect(modifiers.conditionTold, isTrue);
        expect(modifiers.forcedCondition, want,
            reason: 'seed $seed ${node.id}');
        if (want != null) told++;
        // Saved and resumed: the same.
        expect(
            descentNodeConditionOf(TowerRun.fromJson(run.toJson()), node, data),
            want);
      }
    }
    expect(told, greaterThan(50));
  });

  test('none on a stop, the calm first fight or with the conditions shut', () {
    for (var seed = 1; seed <= 60; seed++) {
      final run = start(seed);
      for (final node in descentMapOfRun(run).nodes.values) {
        if (descentStopKindOf(node) != null ||
            (run.calmFirst && node.depth == 1)) {
          expect(descentNodeConditionOf(run, node, data), isNull,
              reason: 'seed $seed ${node.id}');
        }
        expect(descentNodeConditionOf(run, node, data, conditionsOpen: false),
            isNull);
      }
    }
  });

  test('no ambush rolled on the quiet first depths; two ways drawn apart', () {
    var apart = 0;
    for (var seed = 1; seed <= 300; seed++) {
      final run = start(seed);
      final byDepth = <int, List<BattlefieldCondition?>>{};
      for (final node in fights(run)) {
        final c = descentNodeConditionOf(run, node, data);
        final floor = descentFloorOf(at(run, node), data);
        if (node.depth <= 3 && !floor.ambush) {
          expect(c, isNot(BattlefieldCondition.ambush),
              reason: 'seed $seed ${node.id}');
        }
        byDepth.putIfAbsent(node.depth, () => []).add(c);
      }
      for (final cs in byDepth.values) {
        if (cs.length > 1 && cs.toSet().length > 1) apart++;
      }
    }
    expect(apart, greaterThan(20), reason: 'two ways at one depth apart');
  });

  test('the odds as the fight rolled them', () {
    // The told draw against the fight's own roll (rollBattlefieldCondition on
    // a fresh random), over the same fights.
    final told = <BattlefieldCondition?, int>{};
    final rolled = <BattlefieldCondition?, int>{};
    final r = Random(7);
    var n = 0;
    for (var seed = 1; seed <= 400; seed++) {
      final run = start(seed);
      for (final node in fights(run)) {
        final floor = descentFloorOf(at(run, node), data);
        if (floor.calm || floor.ambush) continue;
        n++;
        final c = descentNodeConditionOf(run, node, data);
        told[c] = (told[c] ?? 0) + 1;
        final d = rollBattlefieldCondition(
            enemyCount: floor.enemyIds.length,
            random: r,
            ambush: !floor.modifiersFor(run.professionId).noAmbush);
        rolled[d] = (rolled[d] ?? 0) + 1;
      }
    }
    for (final c in [null, ...BattlefieldCondition.values]) {
      final a = (told[c] ?? 0) / n, b = (rolled[c] ?? 0) / n;
      // Within 4 standard errors of a share of n.
      final se = sqrt(max(a * (1 - a), 0.001) / n) * 4 + 0.004;
      expect((a - b).abs(), lessThan(se),
          reason: '$c: told ${(100 * a).toStringAsFixed(1)} %, '
              'rolled ${(100 * b).toStringAsFixed(1)} % of $n');
    }
  });
}
