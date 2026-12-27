// The weather tag before a fight (rules 13, switched on): under the foes, the
// floor's sky and what it does to the hits, a tap reading the sentence; a
// storm floor's certain storm in a red tag; nothing when the climb plays no
// weather. PICTURES (UX_SHOTS=<folder>): a rain, a snow and a storm floor at
// 412 in English and 360 in French.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_doors.dart'
    show towerDoorsOverride;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/fonts.dart';
import 'support/tower_data.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final key = GlobalKey();
  final data = towerDataFromAssets();

  /// A seed whose [floor] has the sky [kind] (a storm or not).
  int seedFor(WeatherKind kind, int floor, {bool storm = false}) {
    for (var seed = 1; seed < 500; seed++) {
      final sky = towerSkyFor(seed, floor, rules: towerWeatherRules);
      if (sky.kind == kind && sky.storm == storm) return seed;
    }
    throw StateError('no seed for $kind on floor $floor');
  }

  Future<void> boot(
    WidgetTester t,
    int seed,
    int floor, {
    required String lang,
    required double width,
    bool weather = true,
  }) async {
    await t.runAsync(loadAppFonts);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (c) async => 1,
        );
    towerWeatherOverride = weather;
    // The fight's tags, not a fork's door step (rules 12's doors, on).
    towerDoorsOverride = false;
    final run = towerStart(
      seed: seed,
      raceId: 'human',
      professionId: 'warrior',
      rules: towerWeatherRules,
      data: data,
    ).copyWith(floor: floor, coins: 12);
    final json = jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>;
    SharedPreferences.setMockInitialValues({
      'app_language': lang,
      'tutorial_enabled': false,
      towerRunPrefsKey: jsonEncode(json),
      // The arrival pop-in has its own test: here the tag is read alone.
      'tower_arrival_seen': '${run.seed}:${run.floor}',
    });
    rootBundle.clear();
    InkSprites.reset();
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 860);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
      ProviderScope(
        child: RepaintBoundary(
          key: key,
          child: const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: TowerFloorScreen(),
          ),
        ),
      ),
    );
    for (var i = 0; i < 8; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester t, String name) async {
    if (shots == null) return;
    await t.runAsync(() async {
      final b =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  testWidgets('the weather tag before the fight', (t) async {
    addTearDown(() {
      towerWeatherOverride = null;
      towerDoorsOverride = null;
      t.view.reset();
    });
    final scenes = [
      ('rain', WeatherKind.rain, 3, false),
      ('snow', WeatherKind.snow, 23, false),
      ('storm', WeatherKind.rain, 5, true),
    ];
    for (final (lang, width) in [('en', 412.0), ('fr', 360.0)]) {
      for (final (name, kind, floor, storm) in scenes) {
        await boot(
          t,
          seedFor(kind, floor, storm: storm),
          floor,
          lang: lang,
          width: width,
        );
        expect(
          find.byKey(const Key('tower_weather_tag')),
          findsOneWidget,
          reason: '$name $lang',
        );
        expect(
          find.byKey(const Key('tower_storm_tag')),
          storm ? findsOneWidget : findsNothing,
          reason: '$name $lang',
        );
        if (lang == 'en') {
          final tag = t.widget<Tooltip>(
            find.descendant(
              of: find.byKey(const Key('tower_weather_tag')),
              matching: find.byType(Tooltip),
            ),
          );
          expect(tag.message, isNotEmpty);
          await t.tap(find.byKey(const Key('tower_weather_tag')));
          await t.pump(const Duration(milliseconds: 300));
          expect(find.text(tag.message!), findsWidgets);
        }
        await shot(t, 'weather-tag-$name-$lang-${width.round()}');
      }
    }
    // The text, as it reads.
    await boot(t, seedFor(WeatherKind.rain, 3), 3, lang: 'en', width: 412);
    expect(find.textContaining('Rain · '), findsOneWidget);
    expect(find.textContaining('Fire −30%'), findsOneWidget);

    // No weather on the climb: no tag, whatever the sky.
    await boot(
      t,
      seedFor(WeatherKind.rain, 3),
      3,
      lang: 'en',
      width: 412,
      weather: false,
    );
    expect(find.byKey(const Key('tower_weather_tag')), findsNothing);
    expect(find.byKey(const Key('tower_storm_tag')), findsNothing);
  });
}
