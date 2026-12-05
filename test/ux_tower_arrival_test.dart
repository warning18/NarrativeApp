// The floor-arrival pop-in (v2.10.149): a floor with effects opens a pop-in
// with one row each (Core's towerFloorEffectsOf), a plain floor only a short
// banner; a tap closes it and the floor under it keeps its taps; it comes
// once a floor, not again on a resume, and FAST skips it. Pictures with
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

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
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

  testWidgets('FAST rounds skip it', (tester) async {
    await open(tester, busy, prefs: {'tower_fast_rounds': true});
    expect(find.byKey(const Key('tower_arrival')), findsNothing);
  });
}
