// The floor-arrival pop-in (v2.10.149): a floor with effects opens a pop-in
// with one row each (Core's towerFloorEffectsOf), a plain floor only a short
// banner; a tap closes it and the floor under it keeps its taps; it comes
// once a floor, not again on a resume. Pictures with
// UX_SHOTS=<folder>.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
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
  final shots = Platform.environment['UX_SHOTS'];
  final data = towerDataFromAssets();

  TowerRun climb(int seed, {int heat = 0}) {
    final start = towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        rules: 4,
        data: data,
        events: 0);
    return TowerRun.fromJson({...start.toJson(), 'heat': heat});
  }

  // A floor with effects (Heat 2 curses it) and a plain one (Heat 0).
  final busy = climb(3, heat: 2);
  final plain = [
    for (var s = 1; s < 80; s++)
      if (towerFloorEffectsOf(climb(s), data).isEmpty) climb(s),
  ].first;

  Future<GlobalKey> open(WidgetTester tester, TowerRun run,
      {Map<String, Object> prefs = const {}}) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({
      'tower_run_v1': jsonEncode(run.toJson()),
      'tutorial_enabled': false,
      ...prefs,
    });
    usePhone(tester, const Size(360, 780));
    final boundary = GlobalKey();
    await tester.pumpWidget(ProviderScope(
        child: RepaintBoundary(
            key: boundary,
            child: const MaterialApp(
                debugShowCheckedModeBanner: false, home: TowerFloorScreen()))));
    await settleRounds(tester, rounds: 8, realMs: 20);
    return boundary;
  }

  Future<void> shot(
      WidgetTester tester, GlobalKey boundary, String name) async {
    if (shots == null) return;
    await tester.runAsync(() async {
      final b =
          boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('a floor with effects: a pop-in, a row each, a tap closes it',
      (tester) async {
    final effects = towerFloorEffectsOf(busy, data);
    expect(effects, isNotEmpty);
    final framed = await open(tester, busy);
    expect(find.byKey(const Key('tower_arrival_panel')), findsOneWidget);
    expect(find.byKey(const Key('tower_arrival_banner')), findsNothing);
    for (var i = 0; i < effects.length; i++) {
      expect(find.byKey(Key('tower_arrival_row_$i')), findsOneWidget);
    }
    await shot(tester, framed, 'arrival_panel_360');
    // A tap closes it (and the floor under it still gets the tap).
    await tester.tapAt(const Offset(180, 700));
    await settleRounds(tester, rounds: 6, realMs: 20);
    expect(find.byKey(const Key('tower_arrival')), findsNothing);
  });

  testWidgets('it fades by itself after its stay', (tester) async {
    await open(tester, busy);
    expect(find.byKey(const Key('tower_arrival')), findsOneWidget);
    await tester.pump(towerArrivalStay + const Duration(milliseconds: 300));
    await settleRounds(tester, rounds: 4, realMs: 20);
    expect(find.byKey(const Key('tower_arrival')), findsNothing);
  });

  // A floor whose weather is announced (v2.10.269): the pop-in stays until a
  // tap, with Art's vignette over its rows.
  TowerRun? weatherRun() {
    for (var seed = 1; seed < 120; seed++) {
      for (final floor in [3, 4, 6, 12, 13, 22]) {
        final run = TowerRun.fromJson({
          ...climb(seed).toJson(),
          'rules': 13,
          'weather': true,
          'floor': floor,
        });
        if (towerFloorEffectsOf(run, data)
            .any((e) => towerArrivalVignetteOf(e) != null)) {
          return run;
        }
      }
    }
    return null;
  }

  test('the weather and the certain storms have a vignette', () {
    const rain = TowerFloorEffect(
        kind: TowerFloorEffectKind.weather,
        nameKey: 'weather_rain',
        lineKey: 'x',
        red: false);
    const cloud = TowerFloorEffect(
        kind: TowerFloorEffectKind.weather,
        nameKey: 'weather_cloud',
        lineKey: 'x',
        red: false);
    const storm = TowerFloorEffect(
        kind: TowerFloorEffectKind.storm,
        nameKey: 'anomaly_thunderstorm',
        lineKey: 'x',
        red: true,
        args: {'name': 'anomaly_thunderstorm'});
    expect(towerArrivalVignetteOf(rain), 'rain');
    expect(towerArrivalVignetteOf(cloud), isNull);
    expect(towerArrivalVignetteOf(storm), 'storm');
    for (final k in [
      'rain',
      'storm',
      'fog',
      'dust',
      'sandstorm',
      'ash',
      'snow'
    ]) {
      expect(File('assets/visuals/tower_arrival/weather_$k.png').existsSync(),
          isTrue,
          reason: k);
    }
  });

  testWidgets('the weather stays until a tap, with its vignette',
      (tester) async {
    towerArrivalWeatherStays = true;
    addTearDown(() => towerArrivalWeatherStays = false);
    final run = weatherRun();
    expect(run, isNotNull, reason: 'a floor with weather in 120 seeds');
    final framed = await open(tester, run!);
    expect(find.byKey(const Key('tower_arrival')), findsOneWidget);
    expect(find.byKey(const Key('tower_arrival_vignette')), findsOneWidget);
    expect(find.byKey(const Key('tower_arrival_tap')), findsOneWidget);
    await shot(tester, framed, 'arrival_weather_vignette');
    await tester.pump(towerArrivalStay + const Duration(seconds: 5));
    await settleRounds(tester, rounds: 4, realMs: 20);
    expect(find.byKey(const Key('tower_arrival')), findsOneWidget,
        reason: 'it does not close by itself');
    await tester.tapAt(const Offset(180, 700));
    await settleRounds(tester, rounds: 6, realMs: 20);
    expect(find.byKey(const Key('tower_arrival')), findsNothing);
  });

  testWidgets('a plain floor: only the banner', (tester) async {
    final framed = await open(tester, plain);
    expect(find.byKey(const Key('tower_arrival_banner')), findsOneWidget);
    expect(find.byKey(const Key('tower_arrival_panel')), findsNothing);
    await shot(tester, framed, 'arrival_banner_360');
    await tester
        .pump(towerArrivalBannerStay + const Duration(milliseconds: 300));
    await settleRounds(tester, rounds: 4, realMs: 20);
    expect(find.byKey(const Key('tower_arrival')), findsNothing);
  });

  testWidgets('once a floor: a resume of the same landing does not repeat it',
      (tester) async {
    await open(tester, busy,
        prefs: {'tower_arrival_seen': '${busy.seed}:${busy.floor}'});
    expect(find.byKey(const Key('tower_arrival')), findsNothing);
  });
}
