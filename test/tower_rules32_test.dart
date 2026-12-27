// Rules 32, the Descent's update (the study and the four together:
// docs/simulation/descent-study-dec26.md). A descent begun on rules 32 or
// later (TowerRun.descentUpdate):
// - pays its guardians' marks, mastery, favour, tally and perks at its own
//   guardians, 6, 12, 18 and 24, not at the Tower's 5, 10, 15 and 20 (#1810);
//   a card's better rarity stays on the depth before each guardian;
// - meets harder last guardians and softer depths after the gate (#1859);
// - plays its own jungle sky (#1831);
// - tells every Elite on its map (#1860);
// - meets towerEmptyFaceDescentScale32, the counterweight.
// A descent begun before keeps all of it as it was; the Tower plays as on
// rules 31.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun descent({int seed = 7, String calling = 'mage', int? rules}) =>
      descentStart(
        seed: seed,
        raceId: 'human',
        professionId: calling,
        data: data,
        rules: rules ?? towerRulesLive,
      );

  test('live and the newest', () {
    expect(towerRulesLive, 33);
    expect(towerRulesMax, 33);
    expect(towerDescentUpdateRules, 32);
  });

  test(
    'a descent begun now carries the update; before, a save, a climb not',
    () {
      final now = descent();
      expect(now.descentUpdate, isTrue);
      expect(
        now.rules,
        lessThan(towerDescentUpdateRules),
        reason: 'the Descent keeps its own rules; the flag says it',
      );
      expect(descent(rules: 31).descentUpdate, isFalse);
      final again = TowerRun.fromJson(
        jsonDecode(jsonEncode(now.toJson())) as Map<String, dynamic>,
      );
      expect(again.descentUpdate, isTrue);
      final json = now.toJson()..remove('descentUpdate');
      expect(TowerRun.fromJson(json).descentUpdate, isFalse);
      expect(
        towerStart(
          seed: 7,
          raceId: 'human',
          professionId: 'mage',
          data: data,
        ).descentUpdate,
        isFalse,
      );
    },
  );

  test('the guardians pay at their own depths, the same total (#1810)', () {
    final now = descent(), before = descent(rules: 31);
    for (var depth = 1; depth <= descentDepths; depth++) {
      final kind = towerRewardKindOf(now, depth);
      expect(
          kind,
          switch (depth) {
            6 || 18 => TowerFloorKind.warden,
            12 || 24 => TowerFloorKind.boss,
            _ => TowerFloorKind.fight,
          },
          reason: 'depth $depth');
      // Before: the Tower's floors.
      expect(towerRewardKindOf(before, depth), towerBudgetOf(depth).kind);
    }
    int marks(TowerRun run, int cleared) =>
        towerMarksOf(cleared, 0, kindOf: (f) => towerRewardKindOf(run, f));
    // A descent that ends on depth 11 met one guardian, the gate of 6.
    expect(marks(now, 10), 10 + towerMarksPerWarden);
    expect(marks(before, 10), 10 + towerMarksPerWarden + towerMarksPerBoss);
    // A whole descent earns the same.
    expect(marks(now, 24), marks(before, 24));
    // A card's better rarity stays before the guardian (the Tower's kinds).
    expect(towerBudgetOf(5).kind, TowerFloorKind.warden);
  });

  test(
    'the last guardians harder, the depths after the gate softer (#1859)',
    () {
      expect(descentScaleOf(18, update: true), 1.30);
      expect(descentScaleOf(24, update: true), 1.35);
      expect(descentScaleOf(19, update: true), 1.08);
      expect(descentScaleOf(20, update: true), 1.12);
      expect(descentScaleOf(12, update: true), descentFoeScale);
      for (final depth in [18, 19, 20, 24]) {
        expect(descentScaleOf(depth), descentFoeScale, reason: 'before');
      }
    },
  );

  test(
    'its own sky: rain and mist by stretch, storms foretold on guardians',
    () {
      for (var seed = 1; seed <= 300; seed++) {
        final run = descent(seed: seed);
        final kinds = descentSkyKindsOf(seed);
        for (var depth = 1; depth <= descentDepths; depth++) {
          final w = towerRunWeatherAt(run.copyWith(floor: depth), depth)!;
          expect(w.sky.kind, kinds[(depth - 1) ~/ descentSkyStretch]);
          expect(
            w.sky.kind,
            isIn([WeatherKind.clear, WeatherKind.rain, WeatherKind.fog]),
          );
          expect(w.pairs, isTrue);
          if (w.sky.storm) {
            expect(depth % descentSkyStretch, 0, reason: 'seed $seed');
            expect(w.sky.kind, WeatherKind.rain);
          }
          if (w.anomaly != null) expect(w.stormCertain, isTrue);
        }
      }
      // Before: the Tower's rules-16 sky, its sandstorm on depth 15.
      final before = descent(rules: 31);
      expect(
        towerRunWeatherAt(before.copyWith(floor: 15), 15)!.sky.sandstorm,
        isTrue,
      );
    },
  );

  test('about half the stretches clear, never the same weather twice', () {
    var clear = 0, all = 0;
    for (var seed = 1; seed <= 2000; seed++) {
      final kinds = descentSkyKindsOf(seed);
      for (var i = 0; i < kinds.length; i++) {
        all++;
        if (kinds[i] == WeatherKind.clear) clear++;
        if (i > 0 && kinds[i] != WeatherKind.clear) {
          expect(kinds[i], isNot(kinds[i - 1]));
        }
      }
    }
    expect(clear / all, inInclusiveRange(0.45, 0.55));
  });

  test("its map tells every Elite; a descent begun before doesn't (#1860)", () {
    for (final (rules, told) in [(towerRulesLive, true), (31, false)]) {
      final start = descent(rules: rules);
      final node = descentMapOfRun(start)
          .nodes
          .values
          .firstWhere((n) => n.kind == DescentNodeKind.fight && n.depth > 1);
      final run = start.copyWith(
        floor: node.depth,
        path: [for (var d = 1; d < node.depth; d++) '', node.id],
      );
      expect(descentFloorOf(run, data).eliteTold, told, reason: '$rules');
    }
  });

  test('the counterweight by calling past depth 5', () {
    const node = TowerFloor(
      floor: 6,
      kind: TowerFloorKind.fight,
      chapter: 1,
      extra: 1,
      enemyIds: [],
    );
    for (final (calling, scale) in [
      ('warrior', 1.02),
      ('mage', 1.15),
      ('rogue', 1.02),
      ('cleric', 1.08),
      ('ranger', 1.0),
    ]) {
      final d = descent(calling: calling).copyWith(floor: 8);
      expect(
        towerEmptyFaceFloorOf(d, node).foeScale,
        closeTo(scale, 1e-9),
        reason: calling,
      );
    }
  });
}
