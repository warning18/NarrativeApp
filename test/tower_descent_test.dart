// The Green Descent's run (tower_descent.dart, Descent PR 2): a TowerRun in
// descent mode, its path down the map, its save, its records; the Tower
// as it was.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart'
    show towerFirstWinMarks;
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_discovery.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun start(int seed) => descentStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      );

  /// [run] at a table: its pouch opened, else its first card taken (its gear
  /// worn if better, as the bot does).
  TowerRun take(TowerRun run) => run.atPouchStep
      ? towerBotOpenPouch(run, data)
      : towerBotGear(
          towerPick(
            run,
            data,
            run.offer.isEmpty ? null : 0,
            hero: towerHeroOf(run, data),
          ),
          data,
        );

  /// [run] played down to its end: every fight won with the health it has,
  /// the first card of every table, the way down drawn by [pickWay].
  TowerRun walk(TowerRun run, {int Function(TowerRun run, int ways)? pickWay}) {
    for (var guard = 0; guard < 400 && !run.isOver; guard++) {
      final before = run;
      if (descentNeedsRoute(run)) {
        final ways = descentWaysOf(run);
        run = descentStep(
          run,
          ways[(pickWay ?? (_, __) => 0)(run, ways.length)].id,
        );
      } else if (run.status == TowerStatus.climbing) {
        run = towerAfterFight(run, data, won: true, healthLeft: run.health);
      } else if (run.status == TowerStatus.choosing) {
        run = take(run);
      }
      expect(
        identical(run, before),
        isFalse,
        reason: 'stuck at depth ${run.floor} (${run.status.name})',
      );
    }
    return run;
  }

  test('a descent starts on its map\'s way in, off the floor events', () {
    final run = start(3);
    expect(run.isDescent, isTrue);
    expect(run.floor, 1);
    expect(run.path, [descentMapOf(3).entry.id]);
    expect(run.descentRules, descentRulesLive);
    expect(run.events, 0);
    expect(run.doorsOn, isFalse);
    expect(descentNodeOf(run)!.depth, 1);
    expect(descentNeedsRoute(run), isFalse);
    expect(towerTopOf(run), descentDepths);
    // The Tower's start, as it was.
    final tower = towerStart(
      seed: 3,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    expect(tower.isDescent, isFalse);
    expect(tower.path, isEmpty);
    expect(towerTopOf(tower), towerTop);
    expect(jsonEncode(tower.toJson()), isNot(contains('"mode"')));
  });

  test('a descent walks its map down to the heart and wins', () {
    for (final seed in [1, 2, 3, 11]) {
      final map = descentMapOf(seed);
      final run = walk(
        start(seed),
        pickWay: (run, ways) => (run.seed + run.floor) % ways,
      );
      expect(run.status, TowerStatus.won, reason: 'seed $seed');
      expect(run.path.length, descentDepths);
      expect(descentPathValid(map, run.path), isTrue);
      expect(map.nodes[run.path.last]!.kind, DescentNodeKind.heart);
      expect(run.floorsCleared, descentDepths);
      expect(run.floorReached, descentDepths);
      expect(run.marks, greaterThan(0));
    }
  });

  test('the way down is one of the edges; anything else changes nothing', () {
    var run = start(5);
    run = towerAfterFight(run, data, won: true, healthLeft: run.health);
    for (var i = 0; i < 10 && run.status == TowerStatus.choosing; i++) {
      run = take(run);
    }
    expect(run.floor, 2);
    expect(descentNeedsRoute(run), isTrue);
    expect(descentNodeOf(run), isNull);
    final ways = descentWaysOf(run);
    expect(ways, isNotEmpty);
    expect(ways.every((n) => n.depth == 2), isTrue);
    // Not a way down: refused.
    expect(identical(descentStep(run, 'd3l1'), run), isTrue);
    expect(identical(descentStep(run, run.path.first), run), isTrue);
    final stepped = descentStep(run, ways.last.id);
    expect(stepped.path, [...run.path, ways.last.id]);
    expect(descentNeedsRoute(stepped), isFalse);
    expect(descentNodeOf(stepped)!.id, ways.last.id);
    // Standing on a node: no way down to take.
    expect(descentWaysOf(stepped), isEmpty);
    expect(identical(descentStep(stepped, ways.first.id), stepped), isTrue);
  });

  test('a node fights the same whichever path reaches it; lanes differ', () {
    final map = descentMapOf(7);
    var shared = 0;
    var differ = 0;
    for (var depth = 2; depth < descentDepths; depth++) {
      final nodes = map.atDepth(depth);
      if (nodes.length < 2) continue;
      final fights = {
        for (final n in nodes)
          n.id: towerFloorOf(
            start(7).copyWith(
              floor: depth,
              path: [for (var d = 1; d < depth; d++) 'd${d}l1', n.id],
            ),
            data,
          ),
      };
      // The same node from two runs: the same foes.
      final again = towerFloorOf(
        start(7).copyWith(
          floor: depth,
          path: [for (var d = 1; d < depth; d++) 'd${d}l0', nodes.first.id],
        ),
        data,
      );
      expect(again.enemyIds, fights[nodes.first.id]!.enemyIds);
      shared++;
      if (fights.values.map((f) => f.enemyIds.join()).toSet().length > 1) {
        differ++;
      }
    }
    expect(shared, greaterThan(10));
    expect(differ, greaterThan(shared ~/ 2));
  });

  test('stand-in floors: singles on the Tower\'s wardens and bosses', () {
    expect(descentStandInFloor(1), 1);
    expect(descentStandInFloor(6), 5);
    expect(descentStandInFloor(12), 10);
    expect(descentStandInFloor(18), 15);
    expect(descentStandInFloor(24), 20);
    for (var d = 1; d <= descentDepths; d++) {
      if (descentSingleDepths.containsKey(d)) continue;
      expect(
        towerBudgetOf(descentStandInFloor(d)).kind,
        TowerFloorKind.fight,
        reason: 'depth $d',
      );
    }
    // An elite node fights tougher than an ordinary one of its depth.
    final map = descentMapOf(9);
    final elite = map.nodes.values.firstWhere(
      (n) => n.kind == DescentNodeKind.elite,
    );
    final run = start(9).copyWith(
      floor: elite.depth,
      path: [for (var d = 1; d < elite.depth; d++) 'd${d}l1', elite.id],
    );
    expect(towerFloorOf(run, data).elite, isTrue);
  });

  test('saved and read back: the path, the mode, the map rules', () {
    var run = start(4);
    run = walk(run.copyWith());
    final mid = start(4).copyWith(floor: 3, path: ['d1l1', 'x', 'y']);
    for (final r in [start(4), mid, run]) {
      final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(r.toJson())) as Map<String, dynamic>,
      );
      expect(back.isDescent, isTrue);
      expect(back.path, r.path);
      expect(back.descentRules, r.descentRules);
      expect(jsonEncode(back.toJson()), jsonEncode(r.toJson()));
    }
  });

  test(
    'records: a descent counts its own, Heat opens both, the Tower stays',
    () {
      final won = walk(start(1));
      expect(won.status, TowerStatus.won);
      final dead = towerFightLost(start(2));
      var progress = const TowerProgress(
        bestFloor: 12,
        runs: 4,
        wins: 1,
        heatWon: 0,
      );
      progress = progress.afterRun(dead);
      expect(progress.bestFloor, 12);
      expect(progress.bestDepth, 1);
      expect(progress.descentRuns, 1);
      expect(progress.descentWins, 0);
      expect(progress.runs, 5);
      // A first descent win pays its first-win bonus, though the Tower's
      // heat 0 is won already.
      expect(progress.firstWinBonusOf(won), towerFirstWinMarks);
      final after = progress.afterRun(won);
      expect(after.marks - progress.marks, won.marks + towerFirstWinMarks);
      expect(after.bestDepth, descentDepths);
      expect(after.bestFloor, 12);
      expect(after.descentWins, 1);
      expect(after.wins, 2);
      expect(after.descentHeatWon, 0);
      expect(after.heatWon, 0);
      expect(after.firstWinBonusOf(won), 0);
      // Saved and read back.
      final back = TowerProgress.fromJson(
        jsonDecode(jsonEncode(after.toJson())) as Map<String, dynamic>,
      );
      expect(back.bestDepth, descentDepths);
      expect(back.descentRuns, 2);
      expect(back.descentWins, 1);
      expect(back.descentHeatWon, 0);
      // A save from before holds none.
      final old = TowerProgress.fromJson(
        jsonDecode(jsonEncode(const TowerProgress(runs: 3).toJson()))
            as Map<String, dynamic>,
      );
      expect(old.bestDepth, 0);
      expect(old.descentRuns, 0);
      expect(old.descentHeatWon, -1);
      expect(
        jsonEncode(const TowerProgress().toJson()),
        isNot(contains('descent')),
      );
    },
  );

  test('the switch is on (v2.10.256), behind the first win', () {
    expect(descentLive, isTrue);
    // The tests' config holds it off (flutter_test_config.dart); the game's:
    final held = descentOverride;
    descentOverride = null;
    addTearDown(() => descentOverride = held);
    expect(descentOn, isTrue);
    // The start screen shows it only once the discovery opens it.
    expect(
      towerFeatureUnlocked(TowerFeature.descent, const TowerProgress()),
      isFalse,
    );
    expect(
      towerFeatureUnlocked(
        TowerFeature.descent,
        const TowerProgress(runs: 1, wins: 1),
      ),
      isTrue,
    );
  });
}
