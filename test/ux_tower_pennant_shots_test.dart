// PICTURES (UX_SHOTS=<folder>) of the best-floor pennant on the rail (best 14).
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
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';

import 'support/fonts.dart';
import 'support/tower_data.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final key = GlobalKey();
  final data = towerDataFromAssets();

  Future<void> boot(
    WidgetTester t,
    TowerSky sky, {
    int heat = 0,
    int floor = 5,
    bool fight = false,
  }) async {
    towerSkyOverride = sky;
    addTearDown(() => towerSkyOverride = null);
    await t.runAsync(loadAppFonts);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (c) async => 1,
        );
    final run = towerStart(
      seed: 3,
      raceId: 'human',
      professionId: 'warrior',
      rules: 4,
      data: data,
    ).copyWith(floor: floor, coins: 12);
    final json = jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>;
    json['heat'] = heat;
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tutorial_enabled': false,
      towerRunPrefsKey: jsonEncode(json),
      towerMarksPrefsKey: jsonEncode(
        const TowerProgress(bestFloor: 14).toJson(),
      ),
    });
    rootBundle.clear();
    InkSprites.reset();
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(412, 860);
    addTearDown(t.view.reset);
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

  // The board: the sandstorm of floor 15, then leaves, petals and frost
  // settled on the pieces after a while on screen.
  for (final (name, floor) in [('floor7', 7), ('floor23', 23)]) {
    testWidgets('best 14, $name', skip: shots == null, (t) async {
      await boot(t, const TowerSky(WeatherKind.clear), floor: floor);
      await t.pump(const Duration(milliseconds: 600));
      await shot(t, 'pennant-$name', ratio: 2);
    });
  }
}
