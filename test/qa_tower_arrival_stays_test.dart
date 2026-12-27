// QA guard (the user's in-app note of 8 December 2026: the Tower's weather
// pop-in "must not close by itself", built by UX in v2.10.269): the weather
// row of the floor-arrival pop-in (tower_arrival.dart) closes on a tap and on
// nothing else. UX's ux_tower_arrival_test holds it for one floor; this runs
// it for EVERY weather the Tower announces, and adds:
// - it stays far beyond the old 1.5 s (a full minute of the pop-in's own
//   clock, in steps, so a timer of any length under it is caught);
// - the tap closes it for good (it does not come back by itself) and is the
//   pop-in's own: it does not go on to the floor under it (a tap right on
//   the Fight button closes the pop-in and starts no fight).
// The tests keep the old auto-close through towerArrivalWeatherStays = false
// (test/flutter_test_config.dart); this guard turns it on, as UX's does.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_arrival.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  freshBundlePerTest();
  final data = towerDataFromAssets();

  /// One climb per weather the pop-in can announce, by the row's name key
  /// (weather_rain, weather_snow ...), found over seeds and floors from the
  /// fourth (the first three are ambushes: their banner comes instead). The
  /// sky is a new one there, another than on the floor below: since rules 29
  /// a sky lasts five floors, and it is told as it comes (#1863).
  final byWeather = <String, TowerRun>{};
  for (var seed = 1; seed < 400; seed++) {
    final start = towerStart(
      seed: seed,
      raceId: 'human',
      professionId: 'warrior',
      rules: towerRulesLive,
      data: data,
      events: 0,
    );
    TowerRun on(int floor) => TowerRun.fromJson({
          ...start.toJson(),
          'rules': towerRulesLive,
          'weather': true,
          'floor': floor,
        });
    String? skyOf(TowerRun run) => towerFloorEffectsOf(
          run,
          data,
        )
            .where((e) => e.kind == TowerFloorEffectKind.weather)
            .firstOrNull
            ?.nameKey;
    for (var floor = 4; floor <= 29; floor++) {
      final run = on(floor);
      final sky = skyOf(run);
      if (sky != null &&
          !byWeather.containsKey(sky) &&
          sky != skyOf(on(floor - 1))) {
        byWeather[sky] = run;
      }
    }
  }

  test('the Tower announces several weathers, so the guard has cases', () {
    expect(
      byWeather.length,
      greaterThanOrEqualTo(4),
      reason: 'weathers found: ${byWeather.keys.toList()}',
    );
  });

  for (final entry in byWeather.entries) {
    testWidgets('${entry.key}: the pop-in stays until a tap, then is gone', (
      tester,
    ) async {
      towerArrivalWeatherStays = true;
      addTearDown(() => towerArrivalWeatherStays = false);
      await tester.runAsync(loadAppFonts);
      mockTts();
      SharedPreferences.setMockInitialValues({
        'tower_run_v1': jsonEncode(entry.value.toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, const Size(360, 780));
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            home: TowerFloorScreen(),
          ),
        ),
      );
      await settleRounds(tester, rounds: 8, realMs: 20);
      final pop = find.byKey(const Key('tower_arrival'));
      expect(
        pop,
        findsOneWidget,
        reason: '${entry.key}: no pop-in on floor ${entry.value.floor}',
      );

      // A minute on, in steps: no timer of any length below it closes it.
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(seconds: 5));
        await settleRounds(tester, rounds: 1, realMs: 5);
        expect(
          pop,
          findsOneWidget,
          reason: '${entry.key}: the pop-in closed by itself after '
              '${(i + 1) * 5} s (the old stay was '
              '${towerArrivalStay.inMilliseconds} ms)',
        );
      }

      // A tap right on the floor's Fight button (under the pop-in) is the
      // pop-in's own: it closes, and no fight starts.
      final fight = find.byKey(const Key('tower_fight'));
      final at = fight.evaluate().isNotEmpty
          ? tester.getCenter(fight.first)
          : const Offset(180, 700);
      await tester.tapAt(at);
      await settleRounds(tester, rounds: 8, realMs: 20);
      expect(
        pop,
        findsNothing,
        reason: '${entry.key}: a tap did not close the pop-in',
      );
      expect(
        find.byType(FightScreen),
        findsNothing,
        reason: '${entry.key}: the tap went through to the Fight button',
      );

      // And it does not come back by itself.
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(seconds: 5));
        await settleRounds(tester, rounds: 1, realMs: 5);
      }
      expect(
        pop,
        findsNothing,
        reason: '${entry.key}: the pop-in came back after its tap',
      );
    }, timeout: const Timeout(Duration(minutes: 2)));
  }
}
