// QA guard (the user's note of 29 December 2026 on 2.10.548): the first floor
// is always a plain one, and the first five floors are clear, in the Tower and
// in the Green Descent. The user's own climb (seed 1851774021, a Human
// Kindler) opened under rain, "Fire and Burn do 30% less", for a calling that
// lives off its fire.
// - Floor 1 (depth 1, on every way): no weather, no ambush, no Elite, no
//   affix, no Hex, no battlefield condition (the Dark and the others), no
//   event. Heat is not one of them: the player picks it before the climb.
// - Floors 1 to 5: a clear sky, no storm, no anomaly.
// Read on climbs begun as the app begins them (towerBeginRun), so a rule left
// off for new climbs shows here.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_begin.dart';
import 'package:narrative_data_app/data/tower/tower_condition.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';

import 'support/tower_data.dart';

/// The user's climb, then plain seeds.
final _seeds = [1851774021, for (var s = 1; s <= 300; s++) s];

const _clearFloors = 5;

void main() {
  final data = towerDataFromAssets();

  TowerRun begin(int seed, {required bool descent}) => towerBeginRun(
      seed: seed,
      raceId: 'human',
      professionId: 'cleric',
      progress: const TowerProgress(),
      data: data,
      descent: descent);

  /// [run] on [floor]; in a descent on each of the depth's fights, by the
  /// path that leads to it.
  Iterable<TowerRun> standing(TowerRun run, int floor) sync* {
    if (!run.isDescent) {
      yield run.copyWith(floor: floor);
      return;
    }
    final map = descentMapOfRun(run);
    for (final node in map.atDepth(floor)) {
      if (descentStopKindOf(node) != null) continue;
      final path = <String>[node.id];
      var up = node;
      while (up.depth > 1) {
        up = map.nodes.values.firstWhere(
            (p) => p.depth == up.depth - 1 && p.next.contains(up.id));
        path.insert(0, up.id);
      }
      yield run.copyWith(
          floor: floor, path: path, status: TowerStatus.climbing);
    }
  }

  String told(List<String> wrong) =>
      '${wrong.length} cases, the first: ${wrong.take(5).join('; ')}';

  for (final descent in [false, true]) {
    final where = descent ? 'the Descent' : 'the Tower';

    test('$where: the first floor is plain', () {
      final wrong = <String>[];
      var fights = 0;
      for (final seed in _seeds) {
        for (final run in standing(begin(seed, descent: descent), 1)) {
          fights++;
          final floor = towerFloorOf(run, data);
          final found = [
            for (final e in towerFloorEffectsOf(run, data))
              if (e.kind != TowerFloorEffectKind.heat) e.kind.name,
            if (floor.ambush) 'ambush',
            if (floor.elite || floor.elitePack) 'elite',
            if (floor.affixes.isNotEmpty) 'affix',
            if (towerConditionOf(run, floor) case final c?) c.name,
            if (towerEventKindOf(run) case final e?) 'event ${e.name}',
            if (towerFightWeatherOf(run, floor)?.anomaly != null) 'anomaly',
          ];
          if (found.isNotEmpty) {
            wrong.add('seed $seed: ${found.toSet().join(', ')}');
          }
        }
      }
      expect(fights, greaterThanOrEqualTo(_seeds.length));
      expect(wrong, isEmpty, reason: told(wrong));
    });

    test('$where: floors 1 to $_clearFloors are under a clear sky', () {
      final wrong = <String>[];
      for (final seed in _seeds) {
        final start = begin(seed, descent: descent);
        for (var floor = 1; floor <= _clearFloors; floor++) {
          // What the page before the fight and the forecast read.
          final sky = towerRunWeatherAt(start, floor);
          expect(sky, isNotNull, reason: 'a new climb plays the weather');
          if (sky!.sky.kind != WeatherKind.clear ||
              sky.sky.storm ||
              sky.anomaly != null) {
            wrong.add('seed $seed floor $floor: ${sky.sky.kind.name}');
          }
        }
      }
      expect(wrong, isEmpty, reason: told(wrong));
    });

    test('$where: the weather still comes later in the climb', () {
      final later = <WeatherKind>{
        for (final seed in _seeds.take(60))
          for (var floor = _clearFloors + 1; floor <= 24; floor++)
            towerRunWeatherAt(begin(seed, descent: descent), floor)!.sky.kind,
      };
      // The Descent has rain, fog and clear depths; the Tower more.
      expect(later.length, greaterThanOrEqualTo(3), reason: '$later');
    });
  }
}
