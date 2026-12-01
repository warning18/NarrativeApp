// PICTURES (UX_SHOTS=<folder>) of the Tower's seasons: leaves, petals and
// flakes falling over a floor, next to the plain sky.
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
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_seasons.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';

import 'support/fonts.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final key = GlobalKey();
  final data = towerDataFromAssets();

  Future<void> pumpFor(WidgetTester t, double seconds,
      [double step = 0.5]) async {
    for (var s = 0.0; s < seconds; s += step) {
      await t.pump(Duration(milliseconds: (step * 1000).round()));
    }
  }

  Future<void> boot(WidgetTester t, TowerSky sky,
      {int heat = 0, int floor = 5, bool fight = false}) async {
    towerSkyOverride = sky;
    addTearDown(() => towerSkyOverride = null);
    await t.runAsync(loadAppFonts);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('flutter_tts'), (c) async => 1);
    final run = towerStart(
            seed: 3,
            raceId: 'human',
            professionId: 'warrior',
            rules: 4,
            data: data)
        .copyWith(floor: floor, coins: 12);
    final json = jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>;
    json['heat'] = heat;
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tutorial_enabled': false,
      towerRunPrefsKey: jsonEncode(json),
    });
    rootBundle.clear();
    InkSprites.reset();
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(412, 860);
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(ProviderScope(
        child: RepaintBoundary(
            key: key,
            child: const MaterialApp(
                debugShowCheckedModeBanner: false, home: TowerFloorScreen()))));
    for (var i = 0; i < 8; i++) {
      await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)));
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester t, String name, {double ratio = 1.5}) async {
    if (shots == null) return;
    await t.runAsync(() async {
      final b =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: ratio);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  Future<void> still(WidgetTester t, String name) async {
    await pumpFor(t, 8, 0.1);
    await shot(t, '$name-8');
    await pumpFor(t, 6, 0.1);
    await shot(t, '$name-14');
    for (var i = 0; i < 16; i++) {
      await t.pump(const Duration(milliseconds: 100));
      await shot(t, '$name-gif/${i.toString().padLeft(2, '0')}', ratio: 1);
    }
  }

  // The four floors of the board, in the season the climb gives them (no
  // override): 3 spring, 13 summer, 18 autumn, 24 winter.
  for (final (name, sky, floor) in <(String, TowerSky, int)>[
    ('f3-spring', const TowerSky(WeatherKind.rain, fall: 0.5), 3),
    ('f13-summer', const TowerSky(WeatherKind.dust, fall: 0.75), 13),
    ('f18-autumn', const TowerSky(WeatherKind.fog, fall: 0.75), 18),
    ('f24-winter', const TowerSky(WeatherKind.clear), 24),
  ]) {
    testWidgets('floor $name', skip: shots == null, (t) async {
      towerSeasonsLive = true;
      towerSeasonOverride = null;
      await t.runAsync(() async {
        for (final s in TowerSeason.values) {
          await InkSeasonLayer.preload(s);
        }
      });
      await boot(t, sky, floor: floor);
      await still(t, 'season-$name');
    });
  }
}
