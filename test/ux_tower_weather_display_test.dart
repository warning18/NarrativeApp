// The Tower's foreseeable weather on the floor's sheet (rules 29, the user's
// OK of 24 December 2026, Narrative's words): the sky box with its line and
// its effects, the next sky's sign on the route, Vica's warning by the fire
// before a hard sky, and the fight's condition as a red tag.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/screens/tower/tower_sky_view.dart'
    show TowerSkySign, TowerSkyVicaLine;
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
    rules: towerStretchWeatherRules,
  );
  TowerRun at(TowerRun r, int f) =>
      r.copyWith(floor: f, status: TowerStatus.climbing);

  testWidgets('the sky box, the route\'s sign, Vica and the condition tag', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    // A climb raining on floor 2 with another sky next.
    final rainy = [
      for (var s = 1; s < 400; s++)
        if (towerSkiesAhead(at(start(s), 2)) case final sp
            when sp.length > 1 && sp.first.kind == WeatherKind.rain)
          s,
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
          s,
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
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: const MaterialApp(home: TowerFloorScreen()),
        ),
      );
      await settleRounds(tester, rounds: 30, realMs: 30);
      for (final got in ['Got it', 'Compris']) {
        if (find.text(got).evaluate().isNotEmpty) {
          await tester.tap(find.text(got).first, warnIfMissed: false);
          await settleRounds(tester, rounds: 12, realMs: 30);
        }
      }
      final at = '$name $lang ${w.round()}x${h.round()}';
      expect(tester.takeException(), isNull, reason: at);
      // Fire B (2.10.521): by the fire the weather is one chip at the top
      // (the sky now, the one coming when it changes soon); a tap opens the
      // forecast with every effect. The floor's condition stays a red tag.
      final chip = find.byKey(const Key('tower_fire_sky'));
      expect(chip, findsOneWidget, reason: at);
      final signs = find.descendant(
        of: chip,
        matching: find.byType(TowerSkySign),
      );
      expect(signs, findsWidgets, reason: at);
      switch (name) {
        case 'vica':
          // Before the ash: the chip says it is coming.
          expect(
            tester
                .widgetList<TowerSkySign>(signs)
                .any((s) => s.kind == WeatherKind.ash),
            isTrue,
            reason: '$at: the ash coming, on the chip',
          );
        case 'condition':
          final floor = towerFloorOf(run, data);
          final c = towerConditionOf(run, floor)!;
          // By the fire only the foes striking first is a tag (2.10.523).
          expect(
            find.byKey(Key('tower_condition_${c.name}')),
            c == BattlefieldCondition.ambush ? findsOneWidget : findsNothing,
            reason: at,
          );
        default:
          break;
      }
      if (name == 'sheet' || name == 'fog') {
        await tester.tap(
          find.descendant(
            of: chip,
            matching: find.byKey(const Key('tower_sky_chip')),
          ),
        );
        await settleRounds(tester, rounds: 12, realMs: 30);
        expect(
          find.byKey(const Key('tower_forecast')),
          findsOneWidget,
          reason: '$at: the forecast from the chip',
        );
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 80)),
      );
    }

    // Off the fire (a floor page): the sky box with its head and effects,
    // as before fire B.
    towerBonfireOn = false;
    mockTts();
    final page = at(start(rainy), 2);
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      'app_language': 'en',
      ...runPrefs152(page),
      'tower_run_v1': jsonEncode(page.toJson()),
    });
    usePhone(tester, const Size(360, 800));
    final c2 = ProviderContainer();
    addTearDown(c2.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c2,
        child: const MaterialApp(home: TowerFloorScreen()),
      ),
    );
    await settleRounds(tester, rounds: 30, realMs: 30);
    for (final got in ['Got it', 'Compris']) {
      if (find.text(got).evaluate().isNotEmpty) {
        await tester.tap(find.text(got).first, warnIfMissed: false);
        await settleRounds(tester, rounds: 12, realMs: 30);
      }
    }
    expect(find.byKey(const Key('tower_sky_box')), findsOneWidget);
    expect(find.byKey(const Key('tower_sky_head')), findsOneWidget);
    expect(find.byKey(const Key('tower_sky_effects')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('Vica warns of a hard sky ahead, by a fire that keeps its box', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: TowerSkyVicaLine(kind: WeatherKind.ash)),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('tower_sky_vica_ash')), findsOneWidget);
  });
}
