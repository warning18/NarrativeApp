// The Tower's weather layers share one clock (UX-2): the drift, the storm, the
// embers and the seasons take their time from the weather scope's frame clock,
// ONE vsync ticker that runs only while a layer holds it, not a ticker or timer
// each. The guards below; and, with UX_BENCH=1, the cost of each painter (the
// microseconds one paint takes to record).
// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/screens/tower/ink/ink_seasons.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_snowfall.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_storm.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_weather.dart';

void main() {
  final bench = Platform.environment['UX_BENCH'] != null;
  const size = Size(412, 860);

  Widget scoped(WeatherKind k, Widget child) => WeatherScope(
        id: 'guard${k.name}',
        kind: k,
        fall: 0.7,
        child: Stack(children: [child]),
      );

  testWidgets('every layer of a floor shares one frame ticker', (t) async {
    expect(InkWeatherClock.frameTimers, 0);
    await t.pumpWidget(
      MaterialApp(
        home: scoped(
          WeatherKind.rain,
          const Stack(
            children: [
              InkDriftLayer(kind: WeatherKind.rain),
              InkEmberLayer(count: 12),
              InkSeasonLayer(season: TowerSeason.winter),
            ],
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('tower_drift_rain')), findsOneWidget);
    expect(find.byKey(const Key('tower_embers')), findsOneWidget);
    expect(find.byKey(const Key('tower_season_winter')), findsOneWidget);
    expect(InkWeatherClock.frameTimers, 1);
    // The layers go: the ticker stops.
    await t.pumpWidget(
      MaterialApp(home: scoped(WeatherKind.rain, const SizedBox())),
    );
    expect(InkWeatherClock.frameTimers, 0);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('a screen with no moving layer runs no frame ticker', (t) async {
    await t.pumpWidget(
      MaterialApp(home: scoped(WeatherKind.clear, const SizedBox.expand())),
    );
    await t.pump(const Duration(milliseconds: 100));
    expect(InkWeatherClock.frameTimers, 0);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('on a snow floor the layers use the snow clock', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: scoped(WeatherKind.snow, const InkEmberLayer(count: 6)),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    expect(InkWeatherClock.frameTimers, 0);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('a slow layer moves thirty times a second on a 60 Hz clock', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: scoped(WeatherKind.clear, const InkEmberLayer(count: 6)),
      ),
    );
    var paints = 0;
    // Count how often the layer's time moves.
    final state = t.state<State>(find.byType(InkEmberLayer));
    final time = (state as dynamic).time as ValueNotifier<double>;
    time.addListener(() => paints++);
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(microseconds: 16667));
    }
    expect(paints, inInclusiveRange(28, 32));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('reduce motion holds no clock', (t) async {
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          home: scoped(
            WeatherKind.rain,
            const InkDriftLayer(kind: WeatherKind.rain),
          ),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 100));
    expect(InkWeatherClock.frameTimers, 0);
    await t.pumpWidget(const SizedBox());
  });

  Future<double> cost(
    WidgetTester t,
    Widget w,
    Finder paintFinder, {
    bool assets = false,
  }) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: Scaffold(body: w)));
    if (assets) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 400)),
      );
    }
    await t.pump(const Duration(milliseconds: 100));
    final painter = t.widget<CustomPaint>(paintFinder.first).painter!;
    var best = double.infinity;
    for (var rep = 0; rep < 5; rep++) {
      const n = 1500;
      final sw = Stopwatch();
      for (var i = 0; i < n; i++) {
        final rec = ui.PictureRecorder();
        final canvas = Canvas(rec);
        sw.start();
        painter.paint(canvas, size);
        sw.stop();
        rec.endRecording().dispose();
      }
      final us = sw.elapsedMicroseconds / n;
      if (us < best) best = us;
    }
    await t.pumpWidget(const SizedBox());
    return best;
  }

  testWidgets('painter cost, microseconds per paint', skip: !bench, (t) async {
    final rows = <String, double>{};
    final field = SnowField(fall: 1, reduceMotion: false, start: 10);
    rows['snow flakes (140, the whole screen)'] = await cost(
      t,
      SnowFlakesLayer(field: field),
      find.descendant(
        of: find.byType(SnowFlakesLayer),
        matching: find.byType(CustomPaint),
      ),
    );
    rows['rain drizzle'] = await cost(
      t,
      const InkDriftLayer(kind: WeatherKind.rain),
      find.byKey(const Key('tower_drift_rain')),
    );
    rows['ash flakes'] = await cost(
      t,
      const InkDriftLayer(kind: WeatherKind.ash),
      find.byKey(const Key('tower_drift_ash')),
    );
    rows['dust motes'] = await cost(
      t,
      const InkDriftLayer(kind: WeatherKind.dust),
      find.byKey(const Key('tower_drift_dust')),
    );
    rows['storm'] = await cost(
      t,
      const InkStormLayer(startAt: 12),
      find.byKey(const Key('tower_storm')),
    );
    rows['embers x26'] = await cost(
      t,
      const InkEmberLayer(count: 26, startAt: 3),
      find.byKey(const Key('tower_embers')),
    );
    rows['season autumn'] = await cost(
      t,
      const InkSeasonLayer(season: TowerSeason.autumn, startAt: 5),
      find.byKey(const Key('tower_season_autumn')),
      assets: true,
    );
    rows['season summer'] = await cost(
      t,
      const InkSeasonLayer(season: TowerSeason.summer, startAt: 5),
      find.byKey(const Key('tower_season_summer')),
      assets: true,
    );
    rows['season winter'] = await cost(
      t,
      const InkSeasonLayer(season: TowerSeason.winter, startAt: 5),
      find.byKey(const Key('tower_season_winter')),
    );
    rows.forEach(
      (k, v) => print('COST ${k.padRight(40)} ${v.toStringAsFixed(1)} us'),
    );
  });
}
