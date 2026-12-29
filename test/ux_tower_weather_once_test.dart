// The weather's pop-in on reaching a floor (#1863, QA's finding 8): it opens
// by itself only on the first floor, when the sky changes from the floor
// below, or when a guardian's storm is certain on this floor. On a floor whose
// sky has not changed its row is left out, and the sky box under the floor's
// name keeps it: a tap on the box (tower_sky_open) opens the weather's
// pop-in, without the line about the foes' dice, and a tap closes it.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';
import 'package:narrative_data_app/screens/tower/tower_arrival.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/widgets/tap_notice.dart'
    show noticesWaitForTap;

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  // The notices close by themselves here, as before 2.10.551 (QA's choice B).
  setUp(() => noticesWaitForTap = false);
  tearDown(() => noticesWaitForTap = true);
  freshBundlePerTest();
  final data = towerDataFromAssets();

  TowerRun runAt(int seed, int floor) {
    final start = towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        rules: towerRulesLive,
        data: data,
        events: 0);
    return TowerRun.fromJson({
      ...start.toJson(),
      'rules': towerRulesLive,
      'weather': true,
      'floor': floor,
    });
  }

  bool hasKind(List<TowerFloorEffect> rows, TowerFloorEffectKind kind) =>
      rows.any((e) => e.kind == kind);

  // A floor with a weather row and no storm whose sky is the floor below's,
  // and one whose sky has changed, from the fourth floor (the first three are
  // ambushes).
  TowerRun? same;
  TowerRun? changed;
  for (var seed = 1; seed < 300 && (same == null || changed == null); seed++) {
    for (var floor = 4; floor <= 29; floor++) {
      final run = runAt(seed, floor);
      final rows = towerFloorEffectsOf(run, data);
      if (!hasKind(rows, TowerFloorEffectKind.weather) ||
          hasKind(rows, TowerFloorEffectKind.storm)) {
        continue;
      }
      final here = towerRunWeatherAt(run, floor)?.sky.kind;
      final below = towerRunWeatherAt(run, floor - 1)?.sky.kind;
      if (here == below) {
        same ??= run;
      } else {
        changed ??= run;
      }
    }
  }

  test('the pop-in tells the weather only when the sky changes', () {
    expect(same, isNotNull);
    expect(changed, isNotNull);
    final kept =
        towerArrivalEffectsOf(changed!, towerFloorEffectsOf(changed, data));
    expect(hasKind(kept, TowerFloorEffectKind.weather), isTrue,
        reason: 'a new sky is announced');
    final left = towerArrivalEffectsOf(same!, towerFloorEffectsOf(same, data));
    expect(hasKind(left, TowerFloorEffectKind.weather), isFalse,
        reason: 'the same sky as the floor below is not announced again');
    expect(towerArrivalSkyOnly(towerSkyRowsOf(same, data)), isTrue);
    expect(towerArrivalSkyOnly(const []), isFalse,
        reason: 'a plain floor keeps its banner and its dice line');
    // What a tap on the sky box opens: the weather's row.
    expect(hasKind(towerSkyRowsOf(same, data), TowerFloorEffectKind.weather),
        isTrue);
  });

  test('a certain storm keeps the weather row, whatever the sky below', () {
    for (var seed = 1; seed < 300; seed++) {
      for (var floor = 4; floor <= 29; floor++) {
        final run = runAt(seed, floor);
        final rows = towerFloorEffectsOf(run, data);
        if (!hasKind(rows, TowerFloorEffectKind.storm)) continue;
        expect(towerArrivalEffectsOf(run, rows), rows,
            reason: 'seed $seed floor $floor: a storm is always told');
      }
    }
  });

  testWidgets('same sky: no pop-in; a tap on the sky box opens it',
      (tester) async {
    towerArrivalWeatherStays = true;
    addTearDown(() => towerArrivalWeatherStays = false);
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({
      'tower_run_v1': jsonEncode(same!.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(360, 640), bars: (24, 48));
    await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(
            debugShowCheckedModeBanner: false, home: TowerFloorScreen())));
    await settleRounds(tester, rounds: 8, realMs: 20);
    // The floor's own pop-in, if any (an Elite, an affix), closes by itself:
    // the weather does not hold it.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(seconds: 1));
      await settleRounds(tester, rounds: 2, realMs: 10);
    }
    final pop = find.byKey(const Key('tower_arrival'));
    expect(pop, findsNothing, reason: 'the same sky is not announced');

    final open = find.byKey(const Key('tower_sky_open'));
    await tester.ensureVisible(open);
    await settleRounds(tester, rounds: 2, realMs: 10);
    await tester.tap(open);
    await settleRounds(tester, rounds: 8, realMs: 20);
    expect(pop, findsOneWidget, reason: 'a tap on the sky box opens it');
    // The sky alone says nothing of the foes' dice (the user's fix of 505).
    expect(find.byKey(const Key('tower_arrival_perception_hint')), findsNothing,
        reason: 'the dice line is not the weather\'s');
    // It stays until a tap.
    await tester.pump(const Duration(seconds: 5));
    await settleRounds(tester, rounds: 2, realMs: 10);
    expect(pop, findsOneWidget);
    await tester.tapAt(tester.getCenter(pop));
    await settleRounds(tester, rounds: 8, realMs: 20);
    expect(pop, findsNothing);
  });
}
