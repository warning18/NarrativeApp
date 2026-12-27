// Tower rules 9: a Heat ladder whose every step costs about two points of
// top or more (QA's re-sweep, docs/qa/tower-pouch-2.10.72.md: Smoke, Pyre
// and Ash were cheap on rules 8). Embers' foes ×towerR9HeatFoeScale (1.022,
// rules 8 1.035), Flame's Elites +towerR9HeatEliteBonus (.25, rules 8 .60),
// Pyre's foes ×towerR9HeatPyreFoeScale (1.03, as rules 6 to 8), Ash's
// ×towerR9HeatAshFoeScale (1.30, rules 6 to 8 1.09), on a climb begun on
// rules 9; rules 1 to 8 keep their ladder, and Heat 0 is rules 8's.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  test(
    'rules 9 was live; a climb begun on rules 8 or older keeps its rules',
    () {
      expect(towerRulesLive, 33);
      expect(towerRulesMax, 33);
      expect(towerHeatRules9, 9);
      for (final rules in [1, 6, 7, 8, 9]) {
        expect(
          towerStart(
            seed: 3,
            raceId: 'human',
            professionId: 'warrior',
            clanPool: towerStartClanPool,
            rules: rules,
            data: data,
          ).rules,
          rules,
        );
      }
    },
  );

  test(
    'Embers, Pyre and Ash: the foes\' factors on rules 9, rules 8 as it was',
    () {
      expect(towerR9HeatFoeScale, 1.022);
      expect(towerR9HeatPyreFoeScale, 1.03);
      expect(towerR9HeatAshFoeScale, 1.30);
      for (final floor in [1, 10, 11, 30]) {
        expect(towerHeatScaleOf(0, floor, rules: 9), 1.0);
        expect(towerHeatScaleOf(1, floor, rules: 9), towerR9HeatFoeScale);
        expect(towerHeatScaleOf(1, floor, rules: 8), towerR8HeatFoeScale);
      }
      // Pyre up high, on Embers'.
      expect(
        towerHeatScaleOf(4, 12, rules: 9),
        closeTo(towerR9HeatFoeScale * towerR9HeatPyreFoeScale, 1e-12),
      );
      expect(towerHeatScaleOf(4, 5, rules: 9), towerR9HeatFoeScale);
      // Ash in Embers' place up high, with Pyre's.
      expect(
        towerHeatScaleOf(5, 12, rules: 9),
        closeTo(towerR9HeatAshFoeScale * towerR9HeatPyreFoeScale, 1e-12),
      );
      expect(towerHeatScaleOf(5, 5, rules: 9), towerR9HeatFoeScale);
      // Rules 8 keeps its numbers.
      expect(
        towerHeatScaleOf(5, 12, rules: 8),
        closeTo(
          towerRetuneHeatAshFoeScale * towerRetuneHeatPyreFoeScale,
          1e-12,
        ),
      );
      expect(
        towerHeatScaleOf(4, 12, rules: 8),
        closeTo(towerR8HeatFoeScale * towerRetuneHeatPyreFoeScale, 1e-12),
      );
    },
  );

  test('Flame: Elites +.25 on rules 9, +.60 on rules 8', () {
    expect(towerEliteChanceOf(3, 12, .12, rules: 9), closeTo(.37, 1e-12));
    expect(towerEliteChanceOf(3, 12, .12, rules: 8), closeTo(.72, 1e-12));
    expect(towerEliteChanceOf(2, 12, .12, rules: 9), .12);
    expect(towerEliteChanceOf(3, 10, .12, rules: 9), .12);
    expect(towerEliteChanceOf(3, towerTop, .12, rules: 9), .12);
    // Smoke's affixes and Flame's healing as rules 8's.
    for (final kind in TowerFloorKind.values) {
      expect(
        towerHeatAffixesOf(2, kind, rules: 9),
        towerHeatAffixesOf(2, kind, rules: 8),
      );
    }
    expect(
      towerRecoveryShareFor(3, rules: 9, floor: 12),
      towerRecoveryShareFor(3, rules: 8, floor: 12),
    );
  });

  test('the floors: rules 8\'s at Heat 0 to 2, fewer Elites at Flame', () {
    List<TowerFloor> of(int seed, int heat, int rules) => towerFloorsFor(
          seed,
          data.enemies,
          events: towerEventsLive,
          heat: heat,
          rules: rules,
        );
    var eight = 0, nine = 0;
    for (var seed = 1; seed <= 100; seed++) {
      for (final heat in [0, 2]) {
        expect(
          [for (final f in of(seed, heat, 9)) f.elite],
          [for (final f in of(seed, heat, 8)) f.elite],
        );
      }
      eight += of(seed, 3, 8).where((f) => f.elite).length;
      nine += of(seed, 3, 9).where((f) => f.elite).length;
    }
    expect(nine, lessThan(eight));
  });

  test('a climb at Heat 0 plays rules 8\'s, but for its rules', () {
    for (var seed = 1; seed <= 12; seed++) {
      TowerRun play(int rules) => playTowerRun(
            seed: seed,
            data: data,
            progress: seed.isEven ? towerAllUnlocked : const TowerProgress(),
            rules: rules,
          );
      final eight = play(8).toJson()..remove('rules');
      final nine = play(9).toJson()..remove('rules');
      expect(nine, eight, reason: 'seed $seed');
    }
  });
}
