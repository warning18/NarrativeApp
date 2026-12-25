// The Tower's foreseeable weather on the floor's sheet (rules 29, the user's
// OK of 24 December 2026, Narrative's words): the sky box with its line and
// its effects, the next sky's sign on the route, Vica's warning by the fire
// before a hard sky, and the fight's condition as a red tag.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/climate.dart';
import 'package:narrative_data_app/data/tower/tower_condition.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_sky_news.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart'
    show towerBonfireOn;

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() {
    towerDiscoveryOn = false;
    towerBonfireOn = true;
  });
  tearDown(() => towerBonfireOn = false);
  final data = towerDataFromAssets();
  TowerRun start(int seed) => towerStart(
      seed: seed,
      data: data,
      raceId: 'human',
      professionId: 'warrior',
      rules: towerStretchWeatherRules);
  TowerRun at(TowerRun r, int f) =>
      r.copyWith(floor: f, status: TowerStatus.climbing);

  testWidgets('the sky box, the route\'s sign, Vica and the condition tag',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    // A climb raining on floor 2 with another sky next.
    final rainy = [
      for (var s = 1; s < 400; s++)
        if (towerSkiesAhead(at(start(s), 2)) case final sp
            when sp.length > 1 && sp.first.kind == WeatherKind.rain)
          s
    ].first;
    // A floor with a told condition.
    late int cSeed, cFloor;
    outer:
    for (var s = 1; s < 400; s++) {
      for (var f = 4; f < 10; f++) {
        final r = at(start(s), f);
        if (towerConditionOf(r, towerFloorOf(r, data)) != null &&
            !towerFloorOf(r, data).ambush) {
          cSeed = s;
          cFloor = f;
          break outer;
        }
      }
    }
    // A fog floor (one figure in its row).
    late int fSeed;
    fSeed = [
      for (var s = 1; s < 600; s++)
        if (towerSkiesAhead(at(start(s), 2)) case final sp
            when sp.isNotEmpty && sp.first.kind == WeatherKind.fog)
          s
    ].first;
    for (final (name, run, lang, w, h)
        in <(String, TowerRun, String, double, double)>[
      ('sheet', at(start(rainy), 2), 'en', 360, 800),
      ('sheet', at(start(rainy), 2), 'en', 360, 640),
      ('sheet', at(start(rainy), 2), 'fr', 360, 640),
      ('vica', at(start(cSeed), cFloor), 'en', 360, 800),
      ('vica', at(start(cSeed), cFloor), 'fr', 360, 640),
      ('fog', at(start(fSeed), 2), 'fr', 360, 800),
      ('condition', at(start(cSeed), cFloor), 'fr', 360, 800),
    ]) {
      mockTts();
      SharedPreferences.setMockInitialValues({
        'tutorial_enabled': false,
        'app_language': lang,
        ...runPrefs152(run),
        'tower_run_v1': jsonEncode(run.toJson()),
      });
      usePhone(tester, Size(w, h));
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
          container: c, child: const MaterialApp(home: TowerFloorScreen())));
      await settleRounds(tester, rounds: 30, realMs: 30);
      for (final got in ['Got it', 'Compris']) {
        if (find.text(got).evaluate().isNotEmpty) {
          await tester.tap(find.text(got).first, warnIfMissed: false);
          await settleRounds(tester, rounds: 12, realMs: 30);
        }
      }
      final at = '$name $lang ${w.round()}x${h.round()}';
      expect(tester.takeException(), isNull, reason: at);
      expect(find.byKey(const Key('tower_sky_box')), findsOneWidget,
          reason: at);
      expect(find.byKey(const Key('tower_sky_head')), findsOneWidget,
          reason: at);
      // The coming sky's sign on the route.
      expect(find.byKey(const Key('tower_ladder_sky_next')), findsWidgets,
          reason: at);
      final vica =
          find.byWidgetPredicate((x) => '${x.key}'.contains('tower_sky_vica_'));
      switch (name) {
        case 'sheet' || 'fog':
          expect(find.byKey(const Key('tower_sky_effects')), findsOneWidget,
              reason: at);
          expect(vica, findsNothing, reason: at);
        case 'vica':
          // By the fire, before the ash: Vica's warning.
          expect(find.byKey(const Key('tower_sky_vica_ash')), findsOneWidget,
              reason: at);
        case 'condition':
          final floor = towerFloorOf(run, data);
          final c = towerConditionOf(run, floor)!;
          expect(find.byKey(Key('tower_condition_${c.name}')), findsOneWidget,
              reason: at);
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)));
    }
  });
}
