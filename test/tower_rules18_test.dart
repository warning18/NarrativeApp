// The Tower's weather in spells (rules 18, v2.10.266, tower_weather.dart):
// clear is the usual sky, a spell of one kind lasts 2 or 3 floors, a climb
// sees one or two kinds a band, and the storms of floors 5, 10, 15 and 20
// come only inside a spell. A climb begun on rules 17 keeps its floor-by-
// floor sky.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  tearDown(() => towerWeatherOverride = null);

  test('rules 18 plays the spells; 17 keeps the floor-by-floor sky', () {
    expect(towerRulesLive, 33);
    expect(towerWeatherSpellRules, 18);
    for (var seed = 1; seed <= 200; seed++) {
      for (var floor = 1; floor <= towerTop; floor++) {
        final spell = towerSpellSkyFor(seed, floor);
        final old = towerFloorSkyFor(seed, floor);
        final now = towerSkyFor(seed, floor, rules: 18);
        final kept = towerSkyFor(seed, floor, rules: 17);
        expect(
          (now.kind, now.storm, now.fall),
          (spell.kind, spell.storm, spell.fall),
        );
        expect(
          (kept.kind, kept.storm, kept.fall),
          (old.kind, old.storm, old.fall),
        );
      }
    }
  });

  test('a climb plays the sky of its own rules', () {
    towerWeatherOverride = true;
    TowerRun start(int seed, int rules) => towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'mage',
          rules: rules,
          data: data,
        );
    var differ = 0;
    for (var seed = 1; seed <= 60; seed++) {
      for (final at in [3, 5, 12, 15, 24]) {
        final spells = start(seed, 18).copyWith(floor: at);
        final kept = start(seed, 17).copyWith(floor: at);
        final a = towerFightWeatherOf(spells, towerFloorOf(spells, data))!;
        final b = towerFightWeatherOf(kept, towerFloorOf(kept, data))!;
        expect(a.sky.kind, towerSpellSkyFor(seed, at).kind);
        expect(b.sky.kind, towerFloorSkyFor(seed, at).kind);
        if (a.sky.kind != b.sky.kind) differ++;
      }
    }
    expect(differ, greaterThan(0));
  });

  test('the same seed and floor give the same sky', () {
    for (final seed in [0, 1, 7, -977, 1 << 20, 0x7fffffff]) {
      for (var floor = 1; floor <= towerTop; floor++) {
        final a = towerSpellSkyFor(seed, floor);
        final b = towerSpellSkyFor(seed, floor);
        expect((a.kind, a.storm, a.fall), (b.kind, b.storm, b.fall));
      }
    }
  });

  test('a spell lasts 2 or 3 floors, of one kind of its band, then clears', () {
    for (var seed = 1; seed <= 2000; seed++) {
      for (var band = 0; band < 3; band++) {
        final floors = towerSpellBandOf(seed, band);
        expect(floors, hasLength(10));
        final kinds = floors.where((k) => k != WeatherKind.clear).toSet();
        expect(
          kinds.length,
          lessThanOrEqualTo(2),
          reason: 'seed $seed band $band',
        );
        for (final k in kinds) {
          expect(towerSpellPalettes[band].keys, contains(k));
        }
        var at = 0;
        while (at < 10) {
          if (floors[at] == WeatherKind.clear) {
            at++;
            continue;
          }
          var end = at;
          while (end < 10 && floors[end] == floors[at]) {
            end++;
          }
          // Two spells of one kind meet only across a clear floor, so a run
          // of one kind is one spell: 2 or 3 floors.
          expect(
            end - at,
            inInclusiveRange(2, 3),
            reason: 'seed $seed band $band floor ${band * 10 + at + 1}',
          );
          if (end < 10) {
            expect(
              floors[end],
              WeatherKind.clear,
              reason: 'a spell is followed by a clear floor',
            );
          }
          at = end;
        }
      }
    }
  });

  test('the storms come only inside a spell, on 5, 10, 15 and 20', () {
    for (var seed = 1; seed <= 2000; seed++) {
      for (var floor = 1; floor <= towerTop; floor++) {
        final sky = towerSpellSkyFor(seed, floor);
        final stormFloor = floor <= 20 && floor % 5 == 0;
        final stormKind =
            sky.kind == WeatherKind.rain || sky.kind == WeatherKind.dust;
        expect(
          sky.storm,
          stormFloor && stormKind,
          reason: 'seed $seed floor $floor',
        );
        if (sky.storm) expect(sky.fall, 1.0);
        expect(sky.sandstorm, sky.storm && floor > 10);
      }
    }
  });

  test('clear is the usual sky; a climb sees few kinds', () {
    const seeds = 4000;
    var clear = 0, kindsSum = 0, fewKinds = 0;
    final bandClear = [0, 0, 0];
    var storms = 0, sandstorms = 0;
    for (var seed = 1; seed <= seeds; seed++) {
      final kinds = <WeatherKind>{};
      for (var band = 0; band < 3; band++) {
        final floors = towerSpellBandOf(seed, band);
        if (floors.every((k) => k == WeatherKind.clear)) bandClear[band]++;
        for (final k in floors) {
          if (k == WeatherKind.clear) {
            clear++;
          } else {
            kinds.add(k);
          }
        }
      }
      kindsSum += kinds.length;
      if (kinds.length <= 2) fewKinds++;
      for (final f in [5, 10]) {
        if (towerSpellSkyFor(seed, f).storm) storms++;
      }
      for (final f in [15, 20]) {
        if (towerSpellSkyFor(seed, f).sandstorm) sandstorms++;
      }
    }
    // Measured: 59.5% clear, 2.35 kinds a climb (55% one or two), each band
    // clear in 25%, a storm on 5 and 10 in 20%, a sandstorm on 15 and 20 in
    // 14%.
    expect(clear / (30 * seeds), inInclusiveRange(0.55, 0.65));
    expect(kindsSum / seeds, inInclusiveRange(2.1, 2.6));
    expect(fewKinds / seeds, greaterThan(0.45));
    for (final b in bandClear) {
      expect(b / seeds, inInclusiveRange(0.2, 0.3));
    }
    expect(storms / (2 * seeds), inInclusiveRange(0.15, 0.25));
    expect(sandstorms / (2 * seeds), inInclusiveRange(0.1, 0.2));
  });
}
