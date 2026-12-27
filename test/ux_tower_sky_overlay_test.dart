// The Tower's sky overlay (tower_sky_overlay.dart): a sky eases in over the
// one before it, a fall drifts, a storm builds. Frames for the GIF board with
// UX_SHOTS=<folder> (a sequence of numbered frames per case).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/screens/tower/ink/ink_storm.dart';
import 'package:narrative_data_app/screens/tower/tower_backdrop.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';
import 'package:narrative_data_app/screens/tower/tower_sky_overlay.dart';

import 'support/pump.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];

  test(
    'the fall drifts smoothly between its low and 1, the same every time',
    () {
      var lo = 2.0, hi = 0.0, prev = towerFallDrift(7, 0);
      for (var s = 0.0; s <= 240; s += 0.1) {
        final v = towerFallDrift(7, s);
        expect(v, inInclusiveRange(towerFallLow, 1.0));
        expect((v - prev).abs(), lessThan(0.03), reason: 'no jump at $s s');
        expect(v, towerFallDrift(7, s), reason: 'a pure function');
        lo = v < lo ? v : lo;
        hi = v > hi ? v : hi;
        prev = v;
      }
      expect(hi - lo, greaterThan(0.2), reason: 'it swells and eases');
      // Another run drifts on another course.
      expect([
        for (var s = 0.0; s < 120; s += 5) towerFallDrift(8, s),
      ], isNot([for (var s = 0.0; s < 120; s += 5) towerFallDrift(7, s)]));
    },
  );

  test('a storm builds from nothing to full, never backwards', () {
    expect(towerStormBuild(0), 0);
    expect(towerStormBuild(towerStormBuildSeconds), 1);
    expect(towerStormBuild(99), 1);
    var prev = 0.0;
    for (var s = 0.0; s <= towerStormBuildSeconds; s += 0.1) {
      final v = towerStormBuild(s);
      expect(v, greaterThanOrEqualTo(prev));
      prev = v;
    }
  });

  Future<void> overlay(WidgetTester t, TowerSky? sky, int floor) =>
      t.pumpWidget(
        MaterialApp(
          home: TowerBackdrop(
            floor: floor,
            child: TowerSkyOverlay(sky: sky, seed: 3, floor: floor),
          ),
        ),
      );

  // One test for every widget case (a second one in a file leaks state).
  testWidgets('a sky eases in over the one before it, and goes when done', (
    t,
  ) async {
    usePhone(t, const Size(360, 640));
    const rain = TowerSky(WeatherKind.rain, fall: 0.5);
    const ash = TowerSky(WeatherKind.ash, fall: 0.75);
    await overlay(t, rain, 9);
    await t.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('tower_drift_rain')), findsOneWidget);
    expect(find.byKey(const Key('tower_drift_ash')), findsNothing);

    // Rain to ash: for the ease both are drawn, the new one growing.
    await overlay(t, ash, 11);
    await t.pump(const Duration(milliseconds: 400));
    expect(
      find.byKey(const Key('tower_drift_rain')),
      findsOneWidget,
      reason: 'the old sky is still easing out',
    );
    expect(find.byKey(const Key('tower_drift_ash')), findsOneWidget);
    double opacityOf(Key k) => t
        .widget<Opacity>(
          find
              .ancestor(of: find.byKey(k), matching: find.byType(Opacity))
              .first,
        )
        .opacity;
    final rainEarly = opacityOf(const Key('tower_drift_rain'));
    final ashEarly = opacityOf(const Key('tower_drift_ash'));
    await t.pump(const Duration(milliseconds: 600));
    expect(opacityOf(const Key('tower_drift_rain')), lessThan(rainEarly));
    expect(opacityOf(const Key('tower_drift_ash')), greaterThan(ashEarly));
    await t.pump(const Duration(seconds: 2));
    expect(
      find.byKey(const Key('tower_drift_rain')),
      findsNothing,
      reason: 'the old sky is gone',
    );
    expect(find.byKey(const Key('tower_drift_ash')), findsOneWidget);

    // A floor of the same sky carries on, no ease.
    await overlay(t, ash, 12);
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('tower_drift_ash')), findsOneWidget);

    // A foggy or clear floor has no layer once the old one is gone.
    await overlay(t, const TowerSky(WeatherKind.fog), 13);
    await t.pump(const Duration(seconds: 3));
    expect(find.byType(InkDriftLayer), findsNothing);
    expect(find.byType(InkStormLayer), findsNothing);

    // A storm builds up on entry: thin at first, full after the build.
    await overlay(
      t,
      const TowerSky(WeatherKind.rain, storm: true, fall: 1),
      10,
    );
    await t.pump(const Duration(milliseconds: 300));
    final early = opacityOf(const Key('tower_storm'));
    expect(early, lessThan(0.5));
    expect(
      t.widget<InkStormLayer>(find.byType(InkStormLayer)).intensity,
      lessThan(0.2),
    );
    await t.pump(const Duration(seconds: 6));
    expect(opacityOf(const Key('tower_storm')), closeTo(1, 0.01));
    expect(
      t.widget<InkStormLayer>(find.byType(InkStormLayer)).intensity,
      closeTo(1, 0.01),
    );
    await overlay(t, null, 10);
    await t.pump(const Duration(seconds: 3));
    expect(find.byType(InkStormLayer), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('frames for the GIF board', (t) async {
    if (shots == null) return;
    usePhone(t, const Size(360, 640));
    Directory(shots).createSync(recursive: true);
    final key = GlobalKey();
    Future<void> frame(String case_, int i) async {
      await t.runAsync(() async {
        final b =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await b.toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/${case_}_${i.toString().padLeft(3, '0')}.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }

    Future<void> show(TowerSky? sky, int floor) async {
      await t.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: RepaintBoundary(
            key: key,
            child: TowerBackdrop(
              floor: floor,
              child: TowerSkyOverlay(sky: sky, seed: 3, floor: floor),
            ),
          ),
        ),
      );
      // The floor's plate decodes in real time.
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 250)));
    }

    Future<void> run(
      String name,
      TowerSky from,
      int ff,
      TowerSky to,
      int tf, {
      double before = 1.5,
      double after = 3.5,
    }) async {
      await show(from, ff);
      var n = 0;
      for (var s = 0.0; s < before; s += 0.1) {
        await t.pump(const Duration(milliseconds: 100));
        await frame(name, n++);
      }
      await show(to, tf);
      for (var s = 0.0; s < after; s += 0.1) {
        await t.pump(const Duration(milliseconds: 100));
        await frame(name, n++);
      }
    }

    // Rain easing into ash across the band's edge (floors 10 to 11 look).
    await run(
      'rain_to_ash',
      const TowerSky(WeatherKind.rain, fall: 0.5),
      9,
      const TowerSky(WeatherKind.ash, fall: 0.75),
      11,
    );
    // Dust settling before ash.
    await run(
      'dust_to_ash',
      const TowerSky(WeatherKind.dust, fall: 0.75),
      12,
      const TowerSky(WeatherKind.ash, fall: 0.75),
      13,
    );
    // The rain storm and the sandstorm building on entry.
    await run(
      'storm_build',
      const TowerSky(WeatherKind.rain, fall: 0.5),
      9,
      const TowerSky(WeatherKind.rain, storm: true, fall: 1),
      10,
      before: 0.5,
      after: 6.5,
    );
    await run(
      'sandstorm_build',
      const TowerSky(WeatherKind.dust, fall: 0.75),
      14,
      const TowerSky(WeatherKind.dust, storm: true, fall: 1),
      15,
      before: 0.5,
      after: 6.5,
    );
    // A drizzle that swells and eases (a minute, a frame every 1.5 s).
    await show(const TowerSky(WeatherKind.rain, fall: 0.5), 4);
    for (var i = 0; i < 40; i++) {
      await t.pump(const Duration(milliseconds: 1500));
      await frame('drizzle_drift', i);
    }
    expect(t.takeException(), isNull);
  });
}
