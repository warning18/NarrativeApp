// The guardian's storm in the forecast (rules 29, the user's yes of 25
// December): a line of its own under the forecast while the storm is in this
// stretch ("Orage à l'étage 5, dès la 2e manche"), its words on the long press;
// a storm in the next stretch is only marked on the rail; on the guardian's
// floor itself the line stays and the rail's mark goes. At 360 x 640 in French the
// floor's main button stays on screen. UX_SHOTS=<folder> saves the pictures.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_sky_news.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_ladder.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/screens/tower/tower_sky_view.dart'
    show TowerSkyBox, towerStormSignFloor;

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() {
    towerDiscoveryOn = false;
    // Each test loads its own data and pictures (else only the first one's
    // sheet comes up).
    rootBundle.clear();
    InkSprites.reset();
  });
  final shots = Platform.environment['UX_SHOTS'];
  final shotKey = GlobalKey();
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

  // A storm in this stretch, seen from floor 2; and a clear stretch now with
  // the storm in the next one.
  final inThis = [
    for (var s = 1; s < 400; s++)
      if (towerSkiesAhead(at(start(s), 2)) case final sp
          when sp.isNotEmpty &&
              sp.first.storm != null &&
              towerEventKindOf(at(start(s), 2)) == null)
        s,
  ].first;
  final inNext = [
    for (var s = 1; s < 600; s++)
      if (towerSkiesAhead(at(start(s), 2)) case final sp
          when sp.length > 1 &&
              sp.first.storm == null &&
              sp[1].storm != null &&
              towerEventKindOf(at(start(s), 2)) == null)
        s,
  ].first;
  final guardian = towerSkiesAhead(at(start(inThis), 2)).first.storm!.floor;

  for (final (name, run, line, mark) in <(String, TowerRun, bool, bool)>[
    ('this-stretch', at(start(inThis), 2), true, true),
    ('next-stretch', at(start(inNext), 2), false, true),
  ]) {
    testWidgets('$name: line $line, rail mark $mark', (tester) async {
      await tester.runAsync(loadAppFonts);
      mockTts();
      SharedPreferences.setMockInitialValues({
        'tutorial_enabled': false,
        'app_language': 'fr',
        ...runPrefs152(run),
        'tower_run_v1': jsonEncode(run.toJson()),
      });
      usePhone(tester, const Size(360, 640));
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: c,
          child: RepaintBoundary(
            key: shotKey,
            child: const MaterialApp(
              debugShowCheckedModeBanner: false,
              home: TowerFloorScreen(),
            ),
          ),
        ),
      );
      await settleRounds(tester, rounds: 30, realMs: 30);
      // The floor's sheet up (its intro done): its main button or its box.
      for (
        var i = 0;
        i < 120 &&
            find.byKey(const Key('tower_fight')).evaluate().isEmpty &&
            find.byKey(const Key('tower_sky_box')).evaluate().isEmpty;
        i++
      ) {
        await settleRounds(tester, rounds: 2, realMs: 30);
      }
      if (find.text('Compris').evaluate().isNotEmpty) {
        await tester.tap(find.text('Compris').first, warnIfMissed: false);
        await settleRounds(tester, rounds: 12, realMs: 30);
      }
      if (shots != null) {
        await tester.runAsync(() async {
          final b =
              shotKey.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = await b.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/storm-$name.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
      expect(tester.takeException(), isNull);
      expect(
        find.byKey(const Key('tower_sky_storm')),
        line ? findsOneWidget : findsNothing,
      );
      expect(
        find.byKey(const Key('tower_ladder_sky_storm')),
        mark ? findsOneWidget : findsNothing,
      );
      if (line) {
        final words = tester
            .widget<Text>(find.byKey(const Key('tower_sky_storm')))
            .data!;
        expect(words, contains('${towerSkiesAhead(run).first.storm!.floor}'));
        expect(words, isNot(contains('{')));
      }
      // The storm's sign is drawn whole, inside the rail (never clipped at
      // its edge), and never on the next sky's sign.
      final storm = find.byKey(const Key('tower_ladder_sky_storm'));
      if (storm.evaluate().isNotEmpty) {
        final rail = tester.getRect(find.byKey(const Key('tower_ladder')));
        final r = tester.getRect(storm);
        expect(rail.intersect(r), r, reason: 'storm $r leaves the rail $rail');
      }
      final nextSky = find.byKey(const Key('tower_ladder_sky_next'));
      if (storm.evaluate().isNotEmpty && nextSky.evaluate().isNotEmpty) {
        expect(
          tester.getRect(storm).overlaps(tester.getRect(nextSky)),
          isFalse,
          reason:
              'storm ${tester.getRect(storm)} next '
              '${tester.getRect(nextSky)}',
        );
      }
      // The floor's main button is still on screen.
      final fight = find.byKey(const Key('tower_fight'));
      expect(fight, findsOneWidget);
      expect(tester.getRect(fight).bottom, lessThanOrEqualTo(640));
    });
  }

  // The floor before the guardian (a door or an event there in these climbs,
  // so no sheet to read): the storm is still ahead, its sign on the rail; on
  // the guardian's floor, none.
  test('the rail marks the storm up to the floor before it, not on it', () {
    final run = start(inThis);
    expect(towerStormSignFloor(at(run, guardian - 1)), guardian);
    expect(towerStormSignFloor(at(run, guardian)), isNull);
  });

  testWidgets('the box says the storm on the guardian\'s own floor too', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    SharedPreferences.setMockInitialValues({'app_language': 'fr'});
    usePhone(tester, const Size(360, 640));
    for (final f in [2, guardian]) {
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey(f),
          child: MaterialApp(
            home: Scaffold(body: TowerSkyBox(run: at(start(inThis), f))),
          ),
        ),
      );
      await settleRounds(tester, rounds: 6, realMs: 30);
      expect(
        find.byKey(const Key('tower_sky_storm')),
        findsOneWidget,
        reason: 'floor $f',
      );
    }
  });

  // Every floor and both rail heights: the storm stays inside the rail; on
  // the next sky's own floor it rides that sign's corner, still inside.
  testWidgets('the storm\'s sign is never clipped by the rail', (tester) async {
    for (final h in [420.0, 640.0]) {
      for (final (storm, sky) in [
        (5, 6),
        (6, 6),
        (10, 12),
        (20, 20),
        (29, 30),
      ]) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(
                  height: h,
                  child: ClipRect(
                    child: TowerLadder(
                      key: ValueKey('$h $storm $sky'),
                      floor: 2,
                      skies: [(WeatherKind.clear, sky, false)],
                      storm: storm,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        final why = 'height $h storm $storm sky $sky';
        final mark = find.byKey(const Key('tower_ladder_sky_storm'));
        expect(mark, findsOneWidget, reason: why);
        final rail = tester.getRect(find.byKey(const Key('tower_ladder')));
        final r = tester.getRect(mark);
        expect(rail.intersect(r), r, reason: '$why: $r leaves $rail');
        // Rows under 18 px leave no room beside a neighbouring sign: the
        // storm rides its corner, towards the storm's floor.
        final rides = storm == sky || (storm - sky).abs() == 1 && h / 30 < 18;
        final next = tester.getRect(
          find.byKey(const Key('tower_ladder_sky_next')),
        );
        if (rides) {
          expect(
            storm < sky ? r.bottom > next.bottom : r.top < next.top,
            isTrue,
            reason: '$why: $r on the wrong side of $next',
          );
        } else {
          final next = tester.getRect(
            find.byKey(const Key('tower_ladder_sky_next')),
          );
          expect(r.overlaps(next), isFalse, reason: '$why: on the sign $next');
        }
      }
    }
  });
}
